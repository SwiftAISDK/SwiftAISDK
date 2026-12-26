import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities


public final class OpenAICompatibleEmbeddingModel: EmbeddingModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    private let config: OpenAICompatibleModelConfiguration
    public var maxEmbeddingsPerCall: Int? { config.maxEmbeddingsPerCall ?? 2048 }
    public var maxInputBytesPerCall: Int? {
        isOpenAIBackedProvider(providerID, config: config) ? 300_000 : nil
    }

    public init(modelID: String, config: OpenAICompatibleModelConfiguration) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func embed(_ request: EmbeddingRequest) async throws -> EmbeddingResult {
        let maxEmbeddingsPerCall = maxEmbeddingsPerCall ?? 2048
        guard request.values.count <= maxEmbeddingsPerCall else {
            throw AITooManyEmbeddingValuesForCallError(
                provider: providerID,
                modelID: modelID,
                maxEmbeddingsPerCall: maxEmbeddingsPerCall,
                values: request.values
            )
        }
        let warnings = isOpenAIBackedProvider(providerID, config: config)
            ? []
            : (config.usesGenericOpenAICompatibleProviderOptions
                ? openAICompatibleProviderOptionWarnings(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true)
                : openAICompatibleProviderOptionWarnings(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true))

        var body: [String: JSONValue] = [
            "model": .string(modelID),
            "input": .array(request.values)
        ]
        if let dimensions = request.dimensions { body["dimensions"] = .number(Double(dimensions)) }
        if isOpenAIBackedProvider(providerID, config: config) || openAICompatibleProviderSurface(providerID) == "embedding" {
            body["encoding_format"] = .string("float")
        }
        let extraBody: [String: JSONValue]
        if isOpenAIBackedProvider(providerID, config: config) {
            extraBody = openAIProviderOptions(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, providerRoot: config.openAIBackedProviderRoot)
        } else if config.usesGenericOpenAICompatibleProviderOptions {
            // Upstream sends only `dimensions` and `user` from providerOptions
            // (`openai-compatible`, then `openaiCompatible`, then the raw provider name);
            // `extraBody` keeps its native passthrough behavior.
            body["encoding_format"] = .string("float")
            var merged = openAICompatibleProviderOptions(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true)
            for key in ["openai-compatible", "openaiCompatible", openAICompatibleProviderRoot(providerID)] {
                guard let options = request.providerOptions[key]?.objectValue else { continue }
                if let dimensions = options["dimensions"] {
                    guard dimensions.doubleValue != nil, dimensions.boolValue == nil else {
                        throw AIError.invalidArgument(argument: "providerOptions", message: "Invalid provider options: 'dimensions' must be a number.")
                    }
                    merged["dimensions"] = dimensions
                }
                if let user = options["user"] {
                    guard user.stringValue != nil else {
                        throw AIError.invalidArgument(argument: "providerOptions", message: "Invalid provider options: 'user' must be a string.")
                    }
                    merged["user"] = user
                }
            }
            extraBody = merged
        } else {
            extraBody = openAICompatibleProviderOptions(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true)
        }
        body.merge(extraBody) { _, new in new }

        let response = try await config.sendJSONResponse(path: "/embeddings", modelID: modelID, body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
        let raw = response.json
        guard case let .array(data) = raw["data"] else {
            throw AIError.invalidResponse(provider: providerID, message: "No embedding data found.")
        }

        let embeddings = data.compactMap { item -> [Double]? in
            guard case let .array(values) = item["embedding"] else { return nil }
            return values.compactMap(\.doubleValue)
        }
        return EmbeddingResult(
            embeddings: embeddings,
            usage: tokenUsage(from: raw),
            rawValue: raw,
            warnings: warnings,
            providerMetadata: raw["providerMetadata"]?.objectValue ?? [:],
            requestMetadata: AIRequestMetadata(body: .object(body), headers: request.headers),
            responseMetadata: openAICompatibleResponseMetadata(from: raw, response: response.response, modelID: modelID)
        )
    }
}

public final class OpenAICompatibleImageModel: ImageModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    private let config: OpenAICompatibleModelConfiguration
    public var supportsFileInputs: Bool? { config.imageSupportsFileInputs?(modelID) }
    public var supportsMaskInputs: Bool? { config.imageSupportsMaskInputs?(modelID) }
    /// Upstream `openaiCompatibleRequestDefaults.image.maxImagesPerCall` (10),
    /// or the per-model limit the provider configures (OpenAI, Azure).
    public var maxImagesPerCall: Int {
        config.maximumImages?(modelID) ?? 10
    }

    public init(modelID: String, config: OpenAICompatibleModelConfiguration) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func generateImage(_ request: ImageGenerationRequest) async throws -> ImageGenerationResult {
        if let count = request.count, count > maxImagesPerCall {
            throw AIError.invalidArgument(argument: "count", message: "OpenAI-compatible image models support at most \(maxImagesPerCall) image(s) per call.")
        }
        let warnings = openAICompatibleImageWarnings(from: request, providerID: providerID, openAIBackedProviderRoot: config.openAIBackedProviderRoot, usesGenericProviderOptions: config.usesGenericOpenAICompatibleProviderOptions)
        if !request.files.isEmpty {
            return try await editImage(request, warnings: warnings)
        }

        var body: [String: JSONValue] = [
            "model": .string(modelID),
            "prompt": .string(request.prompt)
        ]
        if let size = request.size { body["size"] = .string(size) }
        if let count = request.count { body["n"] = .number(Double(count)) }
        let imageOptions: [String: JSONValue]
        if isOpenAIBackedProvider(providerID, config: config) {
            imageOptions = try validatedOpenAIImageOptions(request, editing: false)
        } else if config.usesGenericOpenAICompatibleProviderOptions {
            imageOptions = openAICompatibleProviderOptions(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, includeCompatibilityNamespace: false)
        } else {
            imageOptions = openAICompatibleProviderOptions(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: false)
        }
        body.merge(imageOptions) { _, new in new }
        if isOpenAIBackedProvider(providerID, config: config), body["response_format"] == nil, !(config.imageHasDefaultResponseFormat?(modelID) ?? true) {
            body["response_format"] = .string("b64_json")
        }

        let httpRequest = try config.request(path: "/images/generations", modelID: modelID, body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
        let response = try await config.transport.send(httpRequest)
        guard (200..<300).contains(response.statusCode) else { throw config.httpStatusError(response) }
        let raw = try response.jsonValue()
        guard case let .array(data) = raw["data"] else {
            throw AIError.invalidResponse(provider: providerID, message: "No image data found.")
        }
        var result = ImageGenerationResult(
            urls: data.compactMap { $0["url"]?.stringValue },
            base64Images: try await resolvedImages(data, request: httpRequest),
            rawValue: raw,
            warnings: warnings,
            usage: tokenUsage(from: raw),
            providerMetadata: config.imageMetadata?(raw) ?? [:],
            requestMetadata: imageGenerationRequestMetadata(request, body: .object(body)),
            responseMetadata: openAICompatibleResponseMetadata(from: raw, response: response, modelID: modelID)
        )
        if isOpenAIBackedProvider(providerID, config: config) {
            let format = raw["output_format"]?.stringValue ?? (imageOptions["output_format"] == "svg" ? "svg" : nil)
            if let format, let type = ["png": "image/png", "jpeg": "image/jpeg", "webp": "image/webp", "gif": "image/gif", "svg": "image/svg+xml"][format] {
                result.mediaTypes = Array(repeating: type, count: result.base64Images.count)
            }
        }
        return result
    }

    private func editImage(_ request: ImageGenerationRequest, warnings: [AIWarning]) async throws -> ImageGenerationResult {
        let openAIOptions = isOpenAIBackedProvider(providerID, config: config) ? try validatedOpenAIImageOptions(request, editing: true) : nil
        if request.mask != nil, openAIOptions?["markup"] != nil { throw AIError.invalidArgument(argument: "providerOptions.openai.markup", message: "`markup` cannot be combined with `mask`.") }
        var form = MultipartFormData()
        form.appendField(name: "model", value: modelID)
        form.appendField(name: "prompt", value: request.prompt)
        for file in request.files {
            let resolved = try await openAICompatibleResolveImageFile(
                file,
                providerID: providerID,
                transport: config.downloadTransport ?? config.transport,
                abortSignal: request.abortSignal
            )
            form.appendFile(name: "image", fileName: resolved.fileName, mimeType: resolved.mediaType, data: resolved.data)
        }
        if let mask = request.mask {
            let resolved = try await openAICompatibleResolveImageFile(
                mask,
                providerID: providerID,
                transport: config.downloadTransport ?? config.transport,
                abortSignal: request.abortSignal
            )
            form.appendFile(name: "mask", fileName: resolved.fileName, mimeType: resolved.mediaType, data: resolved.data)
        }
        if let count = request.count {
            form.appendField(name: "n", value: String(count))
        }
        if let size = request.size {
            form.appendField(name: "size", value: size)
        }

        let extraBody: [String: JSONValue]
        if isOpenAIBackedProvider(providerID, config: config) {
            extraBody = openAIOptions ?? [:]
        } else if config.usesGenericOpenAICompatibleProviderOptions {
            extraBody = openAICompatibleProviderOptions(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, includeCompatibilityNamespace: false)
        } else {
            extraBody = openAICompatibleProviderOptions(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: false)
        }
        if let markup = extraBody["markup"]?.stringValue {
            let bytes: Data
            let mediaType: String
            if markup.hasPrefix("data:") {
                guard let comma = markup.firstIndex(of: ",") else { throw AIError.invalidArgument(argument: "providerOptions.openai.markup", message: "Invalid markup data URL.") }
                let header = String(markup[markup.index(markup.startIndex, offsetBy: 5)..<comma])
                guard header.hasSuffix(";base64"), let data = Data(base64Encoded: String(markup[markup.index(after: comma)...])) else { throw AIError.invalidArgument(argument: "providerOptions.openai.markup", message: "`markup` data URLs must be base64 encoded.") }
                bytes = data; mediaType = String(header.dropLast(7)).isEmpty ? "image/png" : String(header.dropLast(7))
            } else {
                let response = try await downloadURL(markup, transport: config.downloadTransport ?? config.transport, abortSignal: request.abortSignal)
                guard (200..<300).contains(response.statusCode) else { throw apiCallError(provider: providerID, response: response) }
                bytes = response.body; mediaType = response.headers.contentType ?? "image/png"
            }
            form.appendFile(name: "markup", fileName: "markup.png", mimeType: mediaType, data: bytes)
        }
        for (key, value) in extraBody where key != "markup" {
            if case let .array(items) = value {
                for item in items {
                    if let scalar = jsonScalarString(item) {
                        form.appendField(name: key, value: scalar)
                    }
                }
            } else if let scalar = jsonScalarString(value) {
                form.appendField(name: key, value: scalar)
            }
        }

        let httpRequest = try config.rawRequest(
                path: "/images/edits",
                modelID: modelID,
                body: form.finalize(),
                contentType: "multipart/form-data; boundary=\(form.boundary)",
                headers: request.headers,
                abortSignal: request.abortSignal
            )
        let response = try await config.transport.send(httpRequest)
        guard (200..<300).contains(response.statusCode) else {
            // Upstream maps edit failures through the same error structure as generations.
            throw isOpenAIBackedProvider(providerID, config: config) ? apiCallError(provider: providerID, response: response) : config.httpStatusError(response)
        }
        let raw = try response.jsonValue()
        guard case let .array(data) = raw["data"] else {
            throw AIError.invalidResponse(provider: providerID, message: "No image data found.")
        }
        var result = ImageGenerationResult(
            urls: data.compactMap { $0["url"]?.stringValue },
            base64Images: try await resolvedImages(data, request: httpRequest),
            rawValue: raw,
            warnings: warnings,
            usage: tokenUsage(from: raw),
            providerMetadata: config.imageMetadata?(raw) ?? [:],
            requestMetadata: imageGenerationRequestMetadata(request),
            responseMetadata: openAICompatibleResponseMetadata(from: raw, response: response, modelID: modelID)
        )
        if isOpenAIBackedProvider(providerID, config: config) {
            let format = raw["output_format"]?.stringValue ?? (openAIOptions?["output_format"] == "svg" ? "svg" : nil)
            if let format, let type = ["png": "image/png", "jpeg": "image/jpeg", "webp": "image/webp", "gif": "image/gif", "svg": "image/svg+xml"][format] {
                result.mediaTypes = Array(repeating: type, count: result.base64Images.count)
            }
        }
        return result
    }

    private func validatedOpenAIImageOptions(_ request: ImageGenerationRequest, editing: Bool) throws -> [String: JSONValue] {
        var options = openAIImageOptions(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, providerRoot: config.openAIBackedProviderRoot)
        func reject(_ key: String) throws -> Never { throw AIError.invalidArgument(argument: "providerOptions.openai.\(key)", message: "Invalid OpenAI image option \(key).") }
        if let complexity = options["complexity"], !["low", "medium", "high"].contains(complexity.stringValue ?? "") { try reject("complexity") }
        if let safety = options["safety_identifier"], safety.stringValue == nil || (safety.stringValue?.count ?? 0) > 128 { try reject("safetyIdentifier") }
        if let format = options["output_format"], !(editing ? ["png", "jpeg", "webp", "svg"] : ["png", "jpeg", "webp", "gif", "svg"]).contains(format.stringValue ?? "") { try reject("outputFormat") }
        if options["output_format"] == "svg", (request.count ?? 1) > 1 {
            throw AIError.invalidArgument(argument: "n", message: "OpenAI SVG output only supports `n: 1` per request. Set `maxImagesPerCall: 1` in `generateImage` to generate multiple SVGs.")
        }
        if let svg = options["svg"] {
            guard svg.objectValue != nil, svg["model"] == nil || svg["model"]?.stringValue?.isEmpty == false,
                  svg["reasoning"] == nil || svg["reasoning"]?.objectValue != nil else { try reject("svg") }
            if let effort = svg["reasoning"]?["effort"], !["none", "minimal", "low", "medium", "high", "xhigh", "max"].contains(effort.stringValue ?? "") {
                try reject("svg.reasoning.effort")
            }
            if editing {
                options["svg"] = nil
                options["svg[model]"] = svg["model"]
                options["svg[reasoning][effort]"] = svg["reasoning"]?["effort"]
            } else {
                options["svg"] = .object(["model": svg["model"], "reasoning": svg["reasoning"].map { .object(["effort": $0["effort"]]) }])
            }
        }
        for (key, range) in [("frame_count", 2...64), ("frame_duration_ms", 20...2000)] {
            if let value = options[key], value.intValue.map({ !range.contains($0) || value.doubleValue != Double($0) }) ?? true { try reject(key) }
            if editing { options[key] = nil }
        }
        if let markup = options["markup"], markup.stringValue == nil { try reject("markup") }
        if !editing { options["markup"] = nil; options["input_fidelity"] = nil }
        return options
    }

    private func resolvedImages(_ data: [JSONValue], request: AIHTTPRequest) async throws -> [String] {
        guard !isOpenAIBackedProvider(providerID, config: config) else {
            return data.compactMap { $0["b64_json"]?.stringValue }
        }
        for image in data {
            for key in ["b64_json", "url"] {
                if let value = image[key], value != .null, value.stringValue == nil {
                    throw AIError.invalidResponse(provider: providerID, message: "Image response \(key) must be a string or null.")
                }
            }
            guard image["b64_json"]?.stringValue != nil || image["url"]?.stringValue != nil else {
                throw AIError.invalidResponse(provider: providerID, message: "Expected b64_json or url in the image response.")
            }
        }
        // Preserve upstream's base64-only responses verbatim. Mixed responses
        // normalize to the local base64 array in the original image order.
        if data.allSatisfy({ $0["b64_json"]?.stringValue != nil }) {
            return data.compactMap { $0["b64_json"]?.stringValue }
        }
        var images: [String] = []
        for image in data {
            if let encoded = image["b64_json"]?.stringValue {
                guard Data(base64Encoded: encoded) != nil else {
                    throw AIError.invalidResponse(provider: providerID, message: "Invalid base64 image data.")
                }
                images.append(encoded)
                continue
            }
            guard let url = image["url"]?.stringValue else {
                throw AIError.invalidResponse(provider: providerID, message: "Expected b64_json or url in the image response.")
            }
            let response = try await downloadURL(
                url, transport: config.transport, headers: request.headers,
                abortSignal: request.abortSignal,
                trustedOrigin: request.url.absoluteString,
                credentialedOrigin: request.url.absoluteString
            )
            guard (200..<300).contains(response.statusCode) else { throw apiCallError(provider: providerID, response: response) }
            images.append(response.body.base64EncodedString())
        }
        return images
    }
}

func openAICompatibleImageWarnings(from request: ImageGenerationRequest, providerID: String, openAIBackedProviderRoot: String? = nil, usesGenericProviderOptions: Bool = false) -> [AIWarning] {
    guard openAIBackedProviderRoot == nil, !isOpenAIBackedProvider(providerID) else { return [] }
    var warnings = usesGenericProviderOptions
        ? openAICompatibleProviderOptionWarnings(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, includeCompatibilityNamespace: false)
        : openAICompatibleProviderOptionWarnings(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: false)
    if request.aspectRatio != nil {
        warnings.append(AIWarning(
            type: "unsupported",
            feature: "aspectRatio",
            message: "This model does not support aspect ratio. Use `size` instead."
        ))
    }
    if request.seed != nil {
        warnings.append(AIWarning(type: "unsupported", feature: "seed"))
    }
    return warnings
}

struct OpenAICompatibleResolvedImageFile {
    var data: Data
    var mediaType: String
    var fileName: String
}

func openAICompatibleResolveImageFile(
    _ file: ImageInputFile,
    providerID: String,
    transport: AITransport,
    abortSignal: AIAbortSignal? = nil
) async throws -> OpenAICompatibleResolvedImageFile {
    if let data = file.data {
        let mediaType = file.mediaType ?? "application/octet-stream"
        return OpenAICompatibleResolvedImageFile(data: data, mediaType: mediaType, fileName: file.fileName ?? openAICompatibleDefaultFileName(mediaType: mediaType))
    }

    guard let url = file.url else {
        throw AIError.invalidResponse(provider: providerID, message: "Image file must contain data or a URL.")
    }
    let response = try await downloadURL(
        url,
        transport: transport,
        abortSignal: abortSignal
    )
    guard (200..<300).contains(response.statusCode) else {
        throw apiCallError(provider: providerID, response: response)
    }
    let mediaType = file.mediaType
        ?? response.headers["content-type"]
        ?? response.headers["Content-Type"]
        ?? "application/octet-stream"
    return OpenAICompatibleResolvedImageFile(data: response.body, mediaType: mediaType, fileName: file.fileName ?? openAICompatibleDefaultFileName(mediaType: mediaType))
}

func openAICompatibleDefaultFileName(mediaType: String) -> String {
    switch mediaType {
    case "image/png": "image.png"
    case "image/jpeg", "image/jpg": "image.jpg"
    case "image/webp": "image.webp"
    default: "image"
    }
}

