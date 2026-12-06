import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities


public final class BlackForestLabsImageModel: ImageModel, @unchecked Sendable {
    public let providerID = "black-forest-labs.image"
    public let modelID: String
    private let config: BlackForestLabsModelConfiguration

    public init(modelID: String, config: BlackForestLabsModelConfiguration) {
        self.modelID = modelID
        self.config = config
    }

    public func generateImage(_ request: ImageGenerationRequest) async throws -> ImageGenerationResult {
        let options = try blackForestLabsProviderOptions(from: request, modelID: modelID)
        let modelAPI = blackForestLabsImageAPI(for: modelID)
        var warnings = modelAPI.acceptsDimensions ? [] : blackForestLabsWarnings(for: request)
        var body: [String: JSONValue] = ["prompt": .string(request.prompt)]
        if let aspectRatio = request.aspectRatio {
            body["aspect_ratio"] = .string(aspectRatio)
        } else if let aspectRatio = options["aspectRatio"] ?? options["aspect_ratio"] {
            body["aspect_ratio"] = aspectRatio
        } else if let size = request.size, let aspectRatio = bflAspectRatio(from: size) {
            body["aspect_ratio"] = .string(aspectRatio)
        }
        if let dimensions = bflDimensions(from: request.size) {
            body["width"] = options["width"] ?? .number(Double(dimensions.width))
            body["height"] = options["height"] ?? .number(Double(dimensions.height))
        }
        body.merge(blackForestLabsOptions(from: options)) { _, new in new }
        if let seed = request.seed {
            body["seed"] = .number(Double(seed))
        }
        body.merge(try blackForestLabsImageInputs(files: request.files, mask: request.mask, modelID: modelID)) { _, new in new }
        if modelAPI != .legacy {
            if request.mask != nil { throw AIError.invalidArgument(argument: "mask", message: "FLUX 3 image masks are unsupported.") }
            if request.size != nil && !modelAPI.acceptsDimensions {
                warnings = [AIWarning(type: "unsupported", feature: "size", message: request.aspectRatio == nil
                    ? "Deriving aspect_ratio from size. FLUX 3 uses the resolution provider option to select output resolution."
                    : "FLUX 3 ignores size when aspectRatio is provided. Use the resolution provider option to select output resolution.")]
            }
            let hasDimensions = modelAPI.acceptsDimensions && options["width"] != nil
            let original = hasDimensions ? nil : body["aspect_ratio"]?.stringValue
            var aspectRatio = original == "7:3" ? "21:9" : original == "3:7" ? "9:21" : original
            if let ratio = aspectRatio, !["21:9", "2:1", "16:9", "3:2", "7:5", "4:3", "5:4", "1:1", "4:5", "3:4", "5:7", "2:3", "9:16", "1:2", "9:21"].contains(ratio) {
                warnings.append(AIWarning(type: "unsupported", feature: "aspectRatio", message: "FLUX 3 does not support aspect ratio \(original ?? ratio). Using the endpoint's default auto aspect ratio."))
                aspectRatio = nil
            }
            if request.seed != nil && modelAPI != .klein { warnings.append(AIWarning(type: "unsupported", feature: "seed")) }
            var supportedOptions: Set<String> = ["pollIntervalMillis", "pollTimeoutMillis", "resolution", "safetyTolerance"]
            switch modelAPI {
            case .latest: supportedOptions.formUnion(["height", "width", "outputFormat", "mode"])
            case .klein: supportedOptions.formUnion(["height", "width", "outputFormat", "steps"])
            case .flux3Image, .legacy: supportedOptions.formUnion(["grounding", "version"])
            }
            for key in options.keys.sorted() where !supportedOptions.contains(key) && options[key] != .null {
                warnings.append(AIWarning(type: "unsupported", feature: "blackForestLabs.\(key)"))
            }
            body = ["prompt": .string(request.prompt)]
            body["aspect_ratio"] = aspectRatio.map(JSONValue.string)
            if !request.files.isEmpty { body["images"] = .array(request.files.map { .string(blackForestLabsImageString($0)) }) }
            body["resolution"] = hasDimensions ? nil : options["resolution"]
            body["safety_tolerance"] = options["safetyTolerance"]
            if modelAPI.acceptsDimensions {
                body["width"] = options["width"]
                body["height"] = options["height"]
                body["output_format"] = options["outputFormat"]
                if modelAPI == .klein {
                    body["seed"] = request.seed.map { .number(Double($0)) }
                    body["steps"] = options["steps"]
                } else {
                    body["mode"] = options["mode"]
                }
            } else {
                body["grounding"] = options["grounding"]
                body["version"] = options["version"]
            }
        }
        let submitResponse = try await config.transport.send(config.request(path: "/\(modelID)", modelID: modelID, body: .object(body), headers: request.headers, abortSignal: request.abortSignal))
        guard (200..<300).contains(submitResponse.statusCode) else {
            throw blackForestLabsHTTPStatusError(provider: providerID, response: submitResponse)
        }
        let submitted = (json: try submitResponse.jsonValue(), response: submitResponse)
        guard let requestID = submitted.json["id"]?.stringValue else {
            throw AIError.invalidResponse(provider: providerID, message: "Black Forest Labs submit response did not contain id.")
        }
        if let value = submitted.json["polling_url"], value != .null, value.stringValue == nil {
            throw AIError.invalidResponse(provider: providerID, message: "Black Forest Labs polling_url must be a string or null.")
        }
        let pollURL = submitted.json["polling_url"]?.stringValue
        let raw = try await pollBFL(
            url: pollURL ?? "\(withoutTrailingSlash(config.baseURL))/get_result",
            id: requestID,
            allowTaskNotFound: pollURL == nil,
            headers: request.headers,
            intervalNanoseconds: bflPollInterval(options),
            timeoutNanoseconds: bflPollTimeout(options),
            abortSignal: request.abortSignal
        )
        guard let url = raw["result"]?["sample"]?.stringValue else {
            throw AIError.invalidResponse(provider: providerID, message: "Black Forest Labs poll response is Ready but missing result.sample")
        }
        let imageHeaders = blackForestLabsDownloadHeaders(for: url, baseURL: config.baseURL, headers: config.headers.mergingHeaders(request.headers))
        let image = try await downloadURL(url, transport: config.transport, headers: imageHeaders, abortSignal: request.abortSignal, trustedOrigin: config.baseURL,
                                          credentialedOrigin: blackForestLabsUsesCustomDownloadHeaders(for: url, baseURL: config.baseURL) ? config.baseURL : nil)
        guard (200..<300).contains(image.statusCode) else {
            throw apiCallError(provider: providerID, response: image)
        }
        return ImageGenerationResult(
            urls: [url],
            base64Images: [image.body.base64EncodedString()],
            rawValue: raw,
            warnings: warnings,
            providerMetadata: blackForestLabsProviderMetadata(submit: submitted.json, poll: raw),
            requestMetadata: imageGenerationRequestMetadata(request, body: .object(body)),
            responseMetadata: AIResponseMetadata(timestamp: Date(), modelID: modelID, headers: image.headers)
        )
    }

    private func pollBFL(url: String, id: String, allowTaskNotFound: Bool = false, headers: [String: String], intervalNanoseconds: UInt64, timeoutNanoseconds: UInt64, abortSignal: AIAbortSignal?) async throws -> JSONValue {
        let pollURL = appendQueryItemIfMissing(url: url, name: "id", value: id)
        let timeoutController = AIAbortController()
        let timeoutMilliseconds = Int(min(timeoutNanoseconds / 1_000_000, UInt64(Int.max)))
        let timeoutTask = setAbortTimeout(
            abortController: timeoutController,
            label: "Black Forest Labs image polling",
            timeoutMilliseconds: timeoutMilliseconds
        )
        defer { timeoutTask?.cancel() }
        let pollingAbortSignal = mergeAbortSignals(abortSignal, timeoutController.signal) ?? timeoutController.signal
        let requestAbortSignal = abortSignal ?? timeoutController.signal
        var taskNotFoundAttempts = 0
        var lastStatus: String?
        func taskNotFoundError() -> AIError {
            .invalidResponse(provider: providerID, message: "Black Forest Labs task \(id) was not found via get_result before timing out")
        }

        do {
            while true {
                let pollHeaders = blackForestLabsTrustedHeaders(for: pollURL, baseURL: config.baseURL, headers: config.headers.mergingHeaders(headers))
                let response = try await raceAbortSignal(pollingAbortSignal) {
                    try await self.downloadPollResponse(
                        pollURL,
                        headers: pollHeaders,
                        abortSignal: requestAbortSignal
                    )
                }
                if allowTaskNotFound, response.statusCode == 404,
                   let raw = try? response.jsonValue(),
                   (raw["status"]?.stringValue ?? raw["state"]?.stringValue) == "Task not found" {
                    lastStatus = "Task not found"
                    taskNotFoundAttempts += 1
                    if taskNotFoundAttempts >= 20 { throw taskNotFoundError() }
                    try await sleepWithAbortSignal(nanoseconds: intervalNanoseconds, abortSignal: pollingAbortSignal)
                    continue
                }
                guard (200..<300).contains(response.statusCode) else {
                    throw blackForestLabsHTTPStatusError(provider: providerID, response: response)
                }
                let raw = try response.jsonValue()
                let status = raw["status"]?.stringValue ?? raw["state"]?.stringValue
                guard let status else {
                    throw AIError.invalidResponse(provider: providerID, message: "Missing status in Black Forest Labs poll response")
                }
                lastStatus = status
                if status == "Ready" { return raw }
                if status == "Task not found", allowTaskNotFound {
                    taskNotFoundAttempts += 1
                    if taskNotFoundAttempts >= 20 { throw taskNotFoundError() }
                    try await sleepWithAbortSignal(nanoseconds: intervalNanoseconds, abortSignal: pollingAbortSignal)
                    continue
                }
                if status == "Error" || status == "Failed" {
                    throw AIError.invalidResponse(provider: providerID, message: "Black Forest Labs generation failed.")
                }
                if ["Request Moderated", "Content Moderated", "Task not found"].contains(status) {
                    throw AIError.invalidResponse(provider: providerID, message: "Black Forest Labs generation failed: \(status).")
                }
                guard ["Generating", "Pending", "Reasoning"].contains(status) else {
                    throw AIError.invalidResponse(provider: providerID, message: "Invalid Black Forest Labs generation status: \(status).")
                }
                try await sleepWithAbortSignal(nanoseconds: intervalNanoseconds, abortSignal: pollingAbortSignal)
            }
        } catch {
            if timeoutController.signal.isAborted {
                if lastStatus == "Task not found" { throw taskNotFoundError() }
                throw AIError.invalidResponse(provider: providerID, message: "Black Forest Labs generation timed out.")
            }
            throw error
        }
    }

    private func downloadPollResponse(
        _ url: String,
        headers: [String: String],
        abortSignal: AIAbortSignal
    ) async throws -> AIHTTPResponse {
        try await downloadURL(
            url,
            transport: config.transport,
            headers: headers,
            abortSignal: abortSignal,
            trustedOrigin: config.baseURL
        )
    }
}

func blackForestLabsTrustedHeaders(for url: String, baseURL: String, headers: [String: String]) -> [String: String] {
    blackForestLabsIsTrustedURL(url, baseURL: baseURL) ? headers : [:]
}

private func blackForestLabsDownloadHeaders(for url: String, baseURL: String, headers: [String: String]) -> [String: String] {
    if blackForestLabsUsesCustomDownloadHeaders(for: url, baseURL: baseURL) { return headers }
    return headers.filter { $0.key.lowercased() == "user-agent" }
}
private func blackForestLabsUsesCustomDownloadHeaders(for url: String, baseURL: String) -> Bool {
    let hostname = URLComponents(string: baseURL)?.host?.lowercased() ?? ""
    return isSameOriginURL(url, baseURL) && hostname != "bfl.ai" && !hostname.hasSuffix(".bfl.ai")
}

private func blackForestLabsIsTrustedURL(_ url: String, baseURL: String) -> Bool {
    if isSameOriginURL(url, baseURL) {
        return true
    }
    guard let components = URLComponents(string: url),
          components.scheme?.lowercased() == "https",
          let hostname = components.host?.lowercased() else {
        return false
    }
    return hostname == "bfl.ai" || hostname.hasSuffix(".bfl.ai")
}

private func isSameOriginURL(_ lhs: String, _ rhs: String) -> Bool {
    guard let left = URLComponents(string: lhs),
          let right = URLComponents(string: rhs),
          let leftScheme = left.scheme?.lowercased(),
          let rightScheme = right.scheme?.lowercased(),
          let leftHost = left.host?.lowercased(),
          let rightHost = right.host?.lowercased(),
          leftScheme == rightScheme,
          leftHost == rightHost else {
        return false
    }
    return (left.port ?? defaultPort(for: leftScheme)) == (right.port ?? defaultPort(for: rightScheme))
}

private func defaultPort(for scheme: String) -> Int? {
    switch scheme {
    case "http": return 80
    case "https": return 443
    default: return nil
    }
}

enum BlackForestLabsImageAPI {
    case legacy, flux3Image, klein, latest

    var acceptsDimensions: Bool { self == .klein || self == .latest }
}

func blackForestLabsImageAPI(for modelID: String) -> BlackForestLabsImageAPI {
    if modelID == "flux-pro" || modelID == "flux-dev" || modelID.hasPrefix("flux-pro-") || modelID.hasPrefix("flux-kontext-") || modelID.range(of: #"^flux-[12](?:[.-]|$)"#, options: .regularExpression) != nil {
        return .legacy
    }
    if modelID == "flux-3-image" { return .flux3Image }
    if modelID.hasPrefix("flux-3-image-klein") { return .klein }
    return .latest
}

private func blackForestLabsProviderOptions(from request: ImageGenerationRequest, modelID: String) throws -> [String: JSONValue] {
    let acceptsDimensions = blackForestLabsImageAPI(for: modelID).acceptsDimensions
    var output = blackForestLabsProviderOptions(from: request.extraBody)
    if acceptsDimensions, let size = request.size {
        let dimensions = size.split(separator: "x", omittingEmptySubsequences: false)
        let width = dimensions.first.flatMap { Double($0) } ?? .nan
        let height = dimensions.count > 1 ? Double(dimensions[1]) ?? .nan : .nan
        output["width"] = output["width"] ?? .number(width)
        output["height"] = output["height"] ?? .number(height)
    }
    if let providerValue = request.providerOptions["blackForestLabs"], providerValue != .null {
        guard let providerOptions = providerValue.objectValue else {
            throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs", message: "Black Forest Labs provider options must be an object.")
        }
        if acceptsDimensions { output.merge(providerOptions) { _, value in value } }
        else { output.merge(try blackForestLabsValidatedProviderOptions(from: providerOptions, modelID: modelID)) { _, providerValue in providerValue } }
    }
    return acceptsDimensions ? try blackForestLabsValidatedProviderOptions(from: output, modelID: modelID) : output
}

func blackForestLabsHTTPStatusError(provider: String, response: AIHTTPResponse) -> AIError {
    let body = blackForestLabsErrorMessage(from: response.body) ?? response.bodyText
    let raw = try? response.jsonValue()
    if let status = raw?["status"]?.stringValue ?? raw?["state"]?.stringValue,
       ["Content Moderated", "Error", "Failed", "Request Moderated", "Task not found"].contains(status) {
        var error = AIAPICallError(provider: provider, statusCode: response.statusCode, responseHeaders: response.headers, responseBody: response.bodyText, isRetryable: false)
        error.message = body
        return .apiCall(error)
    }
    guard !response.headers.isEmpty else {
        return .apiCall(provider: provider, statusCode: response.statusCode, body: body)
    }
    return .apiCall(provider: provider, statusCode: response.statusCode, body: body, headers: response.headers)
}

private func blackForestLabsErrorMessage(from data: Data) -> String? {
    guard let json = try? decodeJSONBody(data) else { return nil }
    if let detail = json["detail"] {
        if let message = detail.stringValue {
            return message
        }
        if let encoded = try? encodeJSONBody(detail),
           let text = String(data: encoded, encoding: .utf8) {
            return text
        }
    }
    return json["message"]?.stringValue ?? (json["status"]?.stringValue ?? json["state"]?.stringValue).map { "Black Forest Labs generation failed: \($0)." } ?? "Unknown Black Forest Labs error"
}

private func blackForestLabsProviderOptions(from extraBody: [String: JSONValue]) -> [String: JSONValue] {
    if let nested = extraBody["blackForestLabs"]?.objectValue {
        return nested
    }
    var output = extraBody
    output.removeValue(forKey: "blackForestLabs")
    return output
}

private func blackForestLabsOptions(from extraBody: [String: JSONValue]) -> [String: JSONValue] {
    var output = extraBody
    output.removeValue(forKey: "aspectRatio")
    output.removeValue(forKey: "aspect_ratio")
    blackForestLabsMoveKey("imagePrompt", to: "image_prompt", in: &output)
    blackForestLabsMoveKey("imagePromptStrength", to: "image_prompt_strength", in: &output)
    blackForestLabsMoveKey("outputFormat", to: "output_format", in: &output)
    blackForestLabsMoveKey("promptUpsampling", to: "prompt_upsampling", in: &output)
    blackForestLabsMoveKey("safetyTolerance", to: "safety_tolerance", in: &output)
    blackForestLabsMoveKey("webhookSecret", to: "webhook_secret", in: &output)
    blackForestLabsMoveKey("webhookUrl", to: "webhook_url", in: &output)
    blackForestLabsMoveKey("inputImage", to: "input_image", in: &output)
    for index in 2...10 {
        blackForestLabsMoveKey("inputImage\(index)", to: "input_image_\(index)", in: &output)
    }
    output.removeValue(forKey: "pollIntervalMillis")
    output.removeValue(forKey: "pollTimeoutMillis")
    return output
}

private func blackForestLabsValidatedProviderOptions(from options: [String: JSONValue], modelID: String) throws -> [String: JSONValue] {
    let modelAPI = blackForestLabsImageAPI(for: modelID)
    var output: [String: JSONValue] = [:]
    for (key, value) in options where blackForestLabsSupportedProviderOptionKeys.contains(key) {
        switch key {
        case "imagePrompt", "inputImage", "inputImage2", "inputImage3", "inputImage4", "inputImage5", "inputImage6", "inputImage7", "inputImage8", "inputImage9", "inputImage10", "webhookSecret":
            guard value.stringValue != nil else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.\(key)", message: "Black Forest Labs \(key) must be a string.")
            }
        case "webhookUrl":
            guard let url = value.stringValue, blackForestLabsIsURL(url) else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.webhookUrl", message: "Black Forest Labs webhookUrl must be a valid URL.")
            }
        case "imagePromptStrength":
            guard let number = value.doubleValue, number >= 0, number <= 1 else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.imagePromptStrength", message: "Black Forest Labs imagePromptStrength must be between 0 and 1.")
            }
        case "steps", "pollIntervalMillis", "pollTimeoutMillis":
            guard let number = value.doubleValue, blackForestLabsIsInteger(number), number > 0, key != "steps" || modelAPI != .klein || number <= 16 else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.\(key)", message: "Black Forest Labs \(key) must be a positive integer.")
            }
        case "guidance":
            guard let number = value.doubleValue, number >= 0 else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.guidance", message: "Black Forest Labs guidance must be greater than or equal to 0.")
            }
        case "width", "height":
            let minimum = modelAPI.acceptsDimensions ? 64 : 256
            let maximum = modelAPI.acceptsDimensions ? 6256 : 1920
            guard let number = value.doubleValue, blackForestLabsIsInteger(number), number >= Double(minimum), number <= Double(maximum) else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.\(key)", message: "Black Forest Labs \(key) must be an integer between \(minimum) and \(maximum).")
            }
        case "outputFormat":
            guard let format = value.stringValue, ["jpeg", "png"].contains(format) else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.outputFormat", message: "Black Forest Labs outputFormat must be one of jpeg, png.")
            }
        case "promptUpsampling", "raw", "grounding":
            guard value.boolValue != nil else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.\(key)", message: "Black Forest Labs \(key) must be a boolean.")
            }
        case "safetyTolerance":
            let maximum = modelAPI == .legacy ? 6 : 7
            guard let number = value.doubleValue, blackForestLabsIsInteger(number), number >= 0, number <= Double(maximum) else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.safetyTolerance", message: "Black Forest Labs safetyTolerance must be an integer between 0 and \(maximum).")
            }
        case "resolution":
            let resolutions: Set<String>
            switch modelAPI {
            case .latest: resolutions = ["1k", "2k", "4k", "1MP", "2MP", "4MP", "8MP", "12MP", "16MP", "hd", "fhd", "qhd", "uhd", "match_first_image", "auto"]
            case .legacy: resolutions = ["768sq", "1k", "1.5k", "2k", "4k", "1MP", "2MP", "4MP", "8MP", "12MP", "16MP", "hd", "fhd", "qhd", "uhd", "match_first_image", "auto"]
            case .flux3Image, .klein: resolutions = ["768sq", "1k", "1.5k", "2k", "4k"]
            }
            guard let string = value.stringValue, resolutions.contains(string) else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.resolution", message: "Unsupported resolution for \(modelID).")
            }
        case "mode":
            guard value == "fast" || value == "quality" else {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.mode", message: "Black Forest Labs mode must be fast or quality.")
            }
        case "version":
            guard value == "latest" else { throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs.version", message: "Black Forest Labs version must be latest.") }
        default:
            break
        }
        output[key] = value
    }
    if modelAPI.acceptsDimensions {
        guard (output["width"] == nil) == (output["height"] == nil) else {
            throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs", message: "width and height must be provided together")
        }
        if let width = output["width"]?.doubleValue, let height = output["height"]?.doubleValue {
            let pixels = width * height
            if modelAPI == .latest, !(250_000...16_822_272).contains(pixels) {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs", message: "width × height must be between 250000 and 16822272 pixels")
            }
            if modelAPI == .klein, pixels > 16_822_272 {
                throw AIError.invalidArgument(argument: "providerOptions.blackForestLabs", message: "width × height must not exceed 16822272 pixels")
            }
        }
    }
    return output
}

private let blackForestLabsSupportedProviderOptionKeys: Set<String> = [
    "resolution", "grounding", "version", "mode",
    "imagePrompt",
    "imagePromptStrength",
    "inputImage",
    "inputImage2",
    "inputImage3",
    "inputImage4",
    "inputImage5",
    "inputImage6",
    "inputImage7",
    "inputImage8",
    "inputImage9",
    "inputImage10",
    "steps",
    "guidance",
    "width",
    "height",
    "outputFormat",
    "promptUpsampling",
    "raw",
    "safetyTolerance",
    "webhookSecret",
    "webhookUrl",
    "pollIntervalMillis",
    "pollTimeoutMillis"
]

private func blackForestLabsWarnings(for request: ImageGenerationRequest) -> [AIWarning] {
    guard request.size != nil else { return [] }
    if request.aspectRatio == nil {
        return [
            AIWarning(
                type: "unsupported",
                feature: "size",
                message: "Deriving aspect_ratio from size. Use the width and height provider options to specify dimensions for models that support them."
            )
        ]
    }
    return [
        AIWarning(
            type: "unsupported",
            feature: "size",
            message: "Black Forest Labs ignores size when aspectRatio is provided. Use the width and height provider options to specify dimensions for models that support them"
        )
    ]
}

private func blackForestLabsProviderMetadata(submit: JSONValue, poll: JSONValue) -> [String: JSONValue] {
    let imageMetadata: JSONValue = .object([
        "seed": blackForestLabsNonNull(poll["result"]?["seed"]),
        "start_time": blackForestLabsNonNull(poll["result"]?["start_time"]),
        "end_time": blackForestLabsNonNull(poll["result"]?["end_time"]),
        "duration": blackForestLabsNonNull(poll["result"]?["duration"]),
        "cost": blackForestLabsNonNull(submit["cost"]),
        "inputMegapixels": blackForestLabsNonNull(submit["input_mp"]),
        "outputMegapixels": blackForestLabsNonNull(submit["output_mp"])
    ])
    return [
        "blackForestLabs": .object([
            "images": .array([imageMetadata])
        ])
    ]
}

func blackForestLabsNonNull(_ value: JSONValue?) -> JSONValue? {
    guard value != .null else { return nil }
    return value
}

private func blackForestLabsImageInputs(files: [ImageInputFile], mask: ImageInputFile?, modelID: String) throws -> [String: JSONValue] {
    guard files.count <= 10 else {
        throw AIError.invalidArgument(argument: "files", message: "Black Forest Labs supports up to 10 input images.")
    }
    let inputImageField = modelID == "flux-pro-1.0-fill" ? "image" : "input_image"
    var output: [String: JSONValue] = [:]
    for (index, file) in files.enumerated() {
        let key = index == 0 ? inputImageField : "\(inputImageField)_\(index + 1)"
        output[key] = .string(blackForestLabsImageString(file))
    }
    if let mask {
        output["mask"] = .string(blackForestLabsImageString(mask))
    }
    return output
}

private func blackForestLabsImageString(_ file: ImageInputFile) -> String {
    if let url = file.url {
        return url
    }
    if let data = file.data {
        return data.base64EncodedString()
    }
    return ""
}

private func blackForestLabsMoveKey(_ source: String, to destination: String, in values: inout [String: JSONValue]) {
    if let value = values.removeValue(forKey: source) {
        values[destination] = value
    }
}

private func blackForestLabsIsInteger(_ value: Double) -> Bool {
    value.isFinite && value.rounded(.towardZero) == value
}

private func blackForestLabsIsURL(_ value: String) -> Bool {
    guard let components = URLComponents(string: value) else { return false }
    return components.scheme != nil && components.host != nil
}

private func bflAspectRatio(from size: String) -> String? {
    let dimensions = size.split(separator: "x").compactMap { Int($0) }
    guard dimensions.count == 2, dimensions[0] > 0, dimensions[1] > 0 else { return nil }
    let divisor = bflGCD(dimensions[0], dimensions[1])
    return "\(dimensions[0] / divisor):\(dimensions[1] / divisor)"
}

private func bflDimensions(from size: String?) -> (width: Int, height: Int)? {
    guard let size else { return nil }
    let dimensions = size.split(separator: "x").compactMap { Int($0) }
    guard dimensions.count == 2, dimensions[0] > 0, dimensions[1] > 0 else { return nil }
    return (dimensions[0], dimensions[1])
}

private func bflGCD(_ lhs: Int, _ rhs: Int) -> Int {
    var a = abs(lhs)
    var b = abs(rhs)
    while b != 0 {
        let next = a % b
        a = b
        b = next
    }
    return max(a, 1)
}

private func bflPollInterval(_ extraBody: [String: JSONValue]) -> UInt64 {
    let milliseconds = extraBody["pollIntervalMillis"]?.intValue ?? 500
    return UInt64(max(milliseconds, 1)) * 1_000_000
}

private func bflPollTimeout(_ extraBody: [String: JSONValue]) -> UInt64 {
    let milliseconds = extraBody["pollTimeoutMillis"]?.intValue ?? 60_000
    return UInt64(max(milliseconds, 1)) * 1_000_000
}
