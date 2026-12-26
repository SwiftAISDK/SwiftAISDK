import Foundation
import SwiftAIProvider
import SwiftAITransport

public struct MetaImageModelOptions: Codable, Sendable {
    public enum Format: String, Codable, Sendable { case png, jpeg, webp }
    public enum Strength: String, Codable, Sendable { case low, high }
    public enum Moderation: String, Codable, Sendable { case auto, low }

    public struct ToolEnablement: Codable, Sendable {
        public var enableImageSearch: Bool?
        public var enableWebSearch: Bool?
        public var enableShell: Bool?

        public init(enableImageSearch: Bool? = nil, enableWebSearch: Bool? = nil, enableShell: Bool? = nil) {
            self.enableImageSearch = enableImageSearch
            self.enableWebSearch = enableWebSearch
            self.enableShell = enableShell
        }
    }

    public var outputFormat: Format?
    public var reasoningStrength: Strength?
    public var moderation: Moderation?
    public var temperature: Double?
    public var user: String?
    public var toolEnablement: ToolEnablement?

    public init(
        outputFormat: Format? = nil, reasoningStrength: Strength? = nil,
        moderation: Moderation? = nil, temperature: Double? = nil,
        user: String? = nil, toolEnablement: ToolEnablement? = nil
    ) {
        self.outputFormat = outputFormat
        self.reasoningStrength = reasoningStrength
        self.moderation = moderation
        self.temperature = temperature
        self.user = user
        self.toolEnablement = toolEnablement
    }
}

public struct MetaImageModel: ImageModel {
    public let providerID = "meta.image"
    public let specificationVersion = "v4"
    public let modelID: String
    public let maxImagesPerCall = 10
    public let supportsFileInputs: Bool? = true
    public let supportsMaskInputs: Bool? = false
    let settings: MetaProviderSettings

    public func generateImage(_ request: ImageGenerationRequest) async throws -> ImageGenerationResult {
        var warnings: [AIWarning] = []
        if request.aspectRatio != nil {
            warnings.append(.init(type: "unsupported", feature: "aspectRatio",
                message: "This model does not support aspect ratio. Use `size` instead, which sets the aspect ratio."))
        }
        if request.seed != nil { warnings.append(.init(type: "unsupported", feature: "seed")) }
        if request.mask != nil {
            warnings.append(.init(type: "unsupported", feature: "mask",
                message: "Meta image edits do not support masks. The mask is not sent, so the edit applies to the whole image."))
        }
        let options: MetaImageModelOptions
        do {
            options = try JSONDecoder().decode(MetaImageModelOptions.self, from: encodeJSONBody(request.providerOptions["meta"] ?? [:]))
        } catch {
            throw AIError.invalidArgument(argument: "providerOptions.meta", message: String(describing: error))
        }
        if let temperature = options.temperature, !(0...2).contains(temperature) {
            throw AIError.invalidArgument(argument: "providerOptions.meta.temperature", message: "Expected a value between 0 and 2.")
        }
        let tools = options.toolEnablement.map { tools in
            JSONValue.object([
                "enable_image_search": tools.enableImageSearch.map(JSONValue.bool),
                "enable_web_search": tools.enableWebSearch.map(JSONValue.bool),
                "enable_shell": tools.enableShell.map(JSONValue.bool)
            ])
        }
        let images = try request.files.map { JSONValue.object(["image_url": .string(try convertImageModelFileToDataURI($0))]) }
        let body = JSONValue.object([
            "model": .string(modelID), "prompt": .string(request.prompt), "n": .number(Double(request.count ?? 1)),
            "size": request.size.map(JSONValue.string), "response_format": "b64_json",
            "images": images.isEmpty ? nil : .array(images),
            "output_format": options.outputFormat.map { .string($0.rawValue) },
            "reasoning_strength": options.reasoningStrength.map { .string($0.rawValue) },
            "moderation": options.moderation.map { .string($0.rawValue) },
            "temperature": options.temperature.map(JSONValue.number),
            "user": options.user.map(JSONValue.string), "tool_enablement": tools
        ])
        let client = settings.client(providerID)
        let timestamp = settings.now()
        let http = try client.request(
            path: images.isEmpty ? "/images/generations" : "/images/edits",
            modelID: modelID, body: body, headers: request.headers, abortSignal: request.abortSignal
        )
        let response = try await client.transport.send(http)
        guard (200..<300).contains(response.statusCode) else { throw metaError(response, provider: providerID, request: http) }
        let raw = try response.jsonValue()
        guard let data = raw["data"]?.arrayValue else {
            throw AIError.invalidResponse(provider: providerID, message: "Expected Meta image data.")
        }
        let output = data.compactMap { $0["b64_json"]?.stringValue }
        guard output.count == data.count else {
            throw AIError.invalidResponse(provider: providerID, message: "Missing Meta image b64_json.")
        }
        let metadata = data.map { image in
            JSONValue.object([
                "revisedPrompt": image["revised_prompt"], "created": raw["created"], "size": raw["size"],
                "background": raw["background"], "outputFormat": raw["output_format"]
            ].filter { $0.value != .null })
        }
        let usage = raw["usage"]?.objectValue.map {
            TokenUsage(inputTokens: $0["input_tokens"]?.intValue, outputTokens: $0["output_tokens"]?.intValue,
                       totalTokens: $0["total_tokens"]?.intValue)
        }
        return ImageGenerationResult(
            urls: [], base64Images: output, rawValue: raw, warnings: warnings, usage: usage,
            providerMetadata: ["meta": ["images": .array(metadata)]],
            requestMetadata: .init(body: body, headers: request.headers, url: http.url.absoluteString),
            responseMetadata: .init(timestamp: timestamp, modelID: modelID, headers: response.headers, body: raw)
        )
    }
}
