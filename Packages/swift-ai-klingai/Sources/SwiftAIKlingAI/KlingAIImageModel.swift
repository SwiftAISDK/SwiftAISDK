import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities

public struct KlingAIImageModel: ImageModel {
    public let providerID = "klingai.image"
    public let modelID: String
    public let supportsFileInputs: Bool? = true
    public let supportsMaskInputs: Bool? = false
    public let maxImagesPerCall = 9
    private let config: KlingAIModelConfiguration

    public init(modelID: String, config: KlingAIModelConfiguration) {
        self.modelID = modelID
        self.config = config
    }

    public func generateImage(_ request: ImageGenerationRequest) async throws -> ImageGenerationResult {
        let timestamp = config.now()
        guard request.mask == nil else {
            throw AIError.invalidArgument(argument: "mask", message: "KlingAI image masks are not supported.")
        }
        var warnings: [AIWarning] = []
        if request.size != nil {
            warnings.append(.init(type: "unsupported", feature: "size", message: "KlingAI image models do not support the size option. Use aspectRatio and providerOptions.klingai.resolution instead."))
        }
        if request.seed != nil {
            warnings.append(.init(type: "unsupported", feature: "seed", message: "KlingAI image models do not support seed for deterministic generation."))
        }
        let provided = request.providerOptions["klingai"] ?? .null
        guard provided == .null || provided.objectValue != nil else {
            throw AIError.invalidArgument(argument: "providerOptions.klingai", message: "KlingAI provider options must be an object.")
        }
        let options = try klingOptions((request.extraBody["klingai"]?.objectValue ?? request.extraBody)
            .merging(provided.objectValue ?? [:]) { _, value in value }, image: true)
        guard !request.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AIError.invalidArgument(argument: "prompt", message: "KlingAI image generation requires a non-empty prompt.")
        }

        var contents: [JSONValue] = [["type": "prompt", "text": .string(request.prompt)]]
        for (index, file) in request.files.enumerated() {
            let fileID = file.providerOptions["klingai"]?["id"]?.stringValue
            let id = options["fileIds"]?[index]?.stringValue ?? fileID ?? "image_\(index + 1)"
            contents.append(["type": "refer_image", "url": try klingAIImageInput(from: file) ?? .null, "id": .string(id)])
        }
        for item in options["elements"]?.arrayValue ?? [] {
            contents.append(["type": "element", "element_id": item["elementId"] ?? .null, "id": item["id"] ?? .null])
        }

        var settings: [String: JSONValue] = [:]
        settings["aspect_ratio"] = options["aspectRatio"]
        if settings["aspect_ratio"] == nil, let ratio = request.aspectRatio {
            let normalized = ratio == "7:3" ? "21:9" : ratio
            if ["16:9", "9:16", "1:1", "4:3", "3:4", "3:2", "2:3", "21:9", "auto"].contains(normalized) {
                settings["aspect_ratio"] = .string(normalized)
            } else {
                warnings.append(.init(type: "unsupported", feature: "aspectRatio", message: "KlingAI image generation does not support aspect ratio \(ratio). Using the default auto aspect ratio."))
            }
        }
        settings["resolution"] = options["resolution"]
        settings["result_type"] = options["resultType"]
        if options["resultType"] == "series" {
            settings["series_amount"] = options["seriesAmount"]
            if (request.count ?? 1) > 1 {
                warnings.append(.init(type: "unsupported", feature: "n", message: "n is ignored when providerOptions.klingai.resultType is \"series\". Use seriesAmount instead."))
            }
        } else {
            settings["n"] = .number(Double(request.count ?? 1))
        }

        var body: [String: JSONValue] = ["contents": .array(contents)]
        if !settings.isEmpty { body["settings"] = .object(settings) }
        body["options"] = klingRequestOptions(options)
        let name = modelID.hasPrefix("kling-image-") ? "kling-" + modelID.dropFirst("kling-image-".count) : modelID
        let client = try config.forV4()
        let created = try await client.createTask(path: "/image-generation/\(encodePathSegment(String(name)))",
            model: modelID, provider: providerID, body: .object(body), headers: request.headers, signal: request.abortSignal)
        let (task, response) = try await poll(created.id, client: client, request: request, options: options)
        let files = task.files("image")
        guard !files.isEmpty else {
            throw AIError.invalidResponse(provider: providerID, message: "No images in KlingAI task response for task \(task.id).")
        }
        var metadata = task.metadata
        if contents.count > 1 { metadata["inputReferenceCount"] = .number(Double(contents.count - 1)) }
        var images: [String] = []
        var details: [JSONValue] = []
        let limit = 100 * 1024 * 1024
        for (output, url) in files {
            let download = try await downloadURL(url, transport: client.transport,
                abortSignal: request.abortSignal, maxBytes: limit, trustedOrigin: client.baseURL)
            guard (200..<300).contains(download.statusCode) else {
                throw klingAIHTTPStatusError(provider: providerID, response: download)
            }
            if let length = download.headerValue("content-length").flatMap(Int.init), length > limit {
                throw AIDownloadError(url: url, message: "KlingAI image exceeds the \(limit) byte limit.")
            }
            var entry = images.isEmpty ? metadata : [:]
            entry["url"] = .string(url)
            if let watermark = output.watermarkUrl, !watermark.isEmpty { entry["watermarkUrl"] = .string(watermark) }
            if let group = output.groupId, !group.isEmpty { entry["groupId"] = .string(group) }
            details.append(.object(entry))
            images.append(download.body.base64EncodedString())
        }
        metadata["images"] = .array(details)
        let raw = try response.jsonValue()
        var responseMetadata = aiResponseMetadata(from: raw, response: response, modelID: modelID)
        responseMetadata.timestamp = timestamp
        return ImageGenerationResult(urls: [], base64Images: images, rawValue: raw, warnings: warnings,
            providerMetadata: ["klingai": .object(metadata)], requestMetadata: imageGenerationRequestMetadata(request, body: .object(body)),
            responseMetadata: responseMetadata)
    }

    private func poll(_ id: String, client: KlingAIModelConfiguration, request: ImageGenerationRequest,
                      options: [String: JSONValue]) async throws -> (KlingTask, AIHTTPResponse) {
        let interval = Int((options["pollIntervalMs"]?.doubleValue ?? 2_000).rounded(.up))
        let timeout = Int((options["pollTimeoutMs"]?.doubleValue ?? 300_000).rounded(.up))
        let deadline = AIAbortController()
        let timer = setAbortTimeout(abortController: deadline, label: "KlingAI image", timeoutMilliseconds: timeout)
        defer { timer?.cancel() }
        let signal = mergeAbortSignals(request.abortSignal, deadline.signal)
        var missing = 0
        do {
            while true {
                let result = try await client.queryTask(id, provider: providerID, headers: request.headers,
                                                       signal: request.abortSignal, timeout: deadline.signal)
                guard result.code == 0 else {
                    throw AIError.invalidResponse(provider: providerID, message: "KlingAI image status query failed for task \(id) (code \(NSNumber(value: result.code))): \(result.message)")
                }
                if let task = result.task {
                    missing = 0
                    switch task.status {
                    case "succeeded": return (task, result.response)
                    case "submitted", "processing": break
                    case "failed": throw AIError.invalidResponse(provider: providerID, message: "Image generation failed for task \(id): \(task.errorMessage)")
                    default: throw AIError.invalidResponse(provider: providerID, message: "Unexpected status \"\(task.status)\" for KlingAI image task \(id).")
                    }
                } else {
                    missing += 1
                    if missing >= 3 {
                        throw AIError.invalidResponse(provider: providerID, message: "Task \(id) not found in KlingAI image status response.")
                    }
                }
                try await delay(interval, abortSignal: signal)
            }
        } catch {
            if deadline.signal.isAborted, request.abortSignal?.isAborted != true, !Task.isCancelled,
               error is AIAbortError || error is CancellationError {
                throw AIError.invalidResponse(provider: providerID, message: "KlingAI image generation task \(id) timed out after \(timeout)ms.")
            }
            throw error
        }
    }
}
