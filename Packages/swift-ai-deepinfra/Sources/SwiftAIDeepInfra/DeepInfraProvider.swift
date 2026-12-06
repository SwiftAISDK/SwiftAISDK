import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIOpenAICompatible
import SwiftAIProviderUtilities

public struct DeepInfraProviderSettings: Sendable {
    public var apiKey: String?
    /// Supplies a fresh API key immediately before each authenticated request.
    public var apiKeyProvider: (@Sendable () async throws -> String)?
    public var baseURL: String?
    public var headers: [String: String]
    public var queryParams: [String: String]
    public var includeUsage: Bool
    public var supportsStructuredOutputs: Bool
    public var supportsMultiPartToolContent: Bool
    public var maxEmbeddingsPerCall: Int?
    public var transformRequestBody: (@Sendable ([String: JSONValue]) -> [String: JSONValue])?
    public var transformRequestBodyWithWarnings: (@Sendable ([String: JSONValue], inout [AIWarning]) -> [String: JSONValue])?
    public var transport: any AITransport

    public init(apiKey: String? = nil, apiKeyProvider: (@Sendable () async throws -> String)? = nil, baseURL: String? = nil, headers: [String: String] = [:],
                queryParams: [String: String] = [:], transport: any AITransport = URLSessionTransport.shared,
                includeUsage: Bool = false, supportsStructuredOutputs: Bool = false, supportsMultiPartToolContent: Bool = false, maxEmbeddingsPerCall: Int? = nil, transformRequestBody: (@Sendable ([String: JSONValue]) -> [String: JSONValue])? = nil, transformRequestBodyWithWarnings: (@Sendable ([String: JSONValue], inout [AIWarning]) -> [String: JSONValue])? = nil) {
        self.apiKey = apiKey; self.apiKeyProvider = apiKeyProvider; self.baseURL = baseURL; self.headers = headers
        self.queryParams = queryParams; self.transport = transport
        self.includeUsage = includeUsage; self.supportsStructuredOutputs = supportsStructuredOutputs; self.supportsMultiPartToolContent = supportsMultiPartToolContent; self.maxEmbeddingsPerCall = maxEmbeddingsPerCall; self.transformRequestBody = transformRequestBody; self.transformRequestBodyWithWarnings = transformRequestBodyWithWarnings
    }
}

public final class DeepInfraProvider: AIProvider, Sendable {
    public let providerID = "deepinfra"
    public let supportedCapabilities: Set<ModelCapability> = [.language, .embedding, .completion, .image]
    private let config: DeepInfraModelConfiguration

    public init(configuration: DeepInfraProviderSettings = .init()) throws {
        var resolvedSettings = configuration
        if let supplier = resolvedSettings.apiKeyProvider {
            let credential = AIAsyncCredential(supplier)
            resolvedSettings.apiKey = credential.placeholder
            resolvedSettings.transport = credential.resolvingTransport(resolvedSettings.transport)
        }
        let configuration = resolvedSettings
        let names = ["DEEPINFRA_API_KEY"]
        guard let key = configuration.apiKey ?? environmentValue(names) else {
            throw AIError.missingAPIKey(provider: "deepinfra", environmentVariables: names)
        }
        var headers = normalizeHeaders(configuration.headers)
        headers["authorization"] = headers["authorization"] ?? "Bearer \(key)"
        headers = withUserAgentSuffix(headers, "ai-sdk-deepinfra/3.0.102")
        let baseURL = deepInfraRootBaseURL(configuration.baseURL ?? "https://api.deepinfra.com/v1")
        let http = AIProviderHTTPClient(providerID: "deepinfra", headers: headers, transport: configuration.transport,
            url: { _, path in try deepInfraOpenAIURL(root: baseURL, path: path, queryParams: configuration.queryParams) })
        config = DeepInfraModelConfiguration(http: http, baseURL: baseURL ,includeUsage: configuration.includeUsage, supportsStructuredOutputs: configuration.supportsStructuredOutputs, supportsMultiPartToolContent: configuration.supportsMultiPartToolContent, maxEmbeddingsPerCall: configuration.maxEmbeddingsPerCall, transformRequestBody: configuration.transformRequestBody, transformRequestBodyWithWarnings: configuration.transformRequestBodyWithWarnings)
    }

    public func languageModel(_ modelID: String) throws -> any LanguageModel {
        OpenAICompatibleChatModel(modelID: modelID, config: compatibleConfiguration(surface: "chat"))
    }

    public func embeddingModel(_ modelID: String) throws -> any EmbeddingModel {
        OpenAICompatibleEmbeddingModel(modelID: modelID, config: compatibleConfiguration(surface: "embedding"))
    }

    public func imageModel(_ modelID: String) throws -> any ImageModel {
        DeepInfraImageModel(modelID: modelID, config: config)
    }

    public func transcriptionModel(_ modelID: String) throws -> any TranscriptionModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .transcription, modelID: modelID)
    }

    public func speechModel(_ modelID: String) throws -> any SpeechModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .speech, modelID: modelID)
    }

    public func videoModel(_ modelID: String) throws -> any VideoModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .video, modelID: modelID)
    }

    public func rerankingModel(_ modelID: String) throws -> any RerankingModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .reranking, modelID: modelID)
    }

    private func compatibleConfiguration(surface: String) -> OpenAICompatibleModelConfiguration {
        var http = config.http
        http.providerID = "deepinfra.\(surface)"
        var wire = OpenAICompatibleModelConfiguration(http: http, baseURL: config.baseURL)
        // Upstream DeepInfraChatLanguageModel extends OpenAICompatibleChatLanguageModel:
        // providerOptions.deepinfra, portable reasoning and empty-content responses follow it.
        wire.usesGenericOpenAICompatibleProviderOptions = true
        wire.allowsEmptyTextResponse = true
        wire.includeUsage = config.includeUsage
        wire.supportsStructuredOutputs = config.supportsStructuredOutputs
        wire.supportsMultiPartToolContent = config.supportsMultiPartToolContent
        wire.maxEmbeddingsPerCall = config.maxEmbeddingsPerCall
        wire.transformRequestBody = config.transformRequestBody
        wire.transformRequestBodyWithWarnings = config.transformRequestBodyWithWarnings
        wire.supportsStructuredOutputs = true
        wire.usage = deepInfraChatUsage
        wire.errorHandler = { apiCallError(provider: "deepinfra.\(surface)", response: $0) }
        return wire
    }

    public func completionModel(_ modelID: String) throws -> any LanguageModel { OpenAICompatibleCompletionModel(modelID: modelID, config: compatibleConfiguration(surface: "completion")) }
    public func completion(_ modelID: String) throws -> any LanguageModel { try completionModel(modelID) }

    public func chatModel(_ modelID: String) throws -> any LanguageModel { try languageModel(modelID) }
}

public extension AIProviders {
    static func deepInfra(configuration: DeepInfraProviderSettings) throws -> DeepInfraProvider {
        try DeepInfraProvider(configuration: configuration)
    }
}

public struct DeepInfraModelConfiguration: AIProviderHTTPConfiguration {
    public var http: AIProviderHTTPClient
    public var baseURL: String
    public var includeUsage: Bool
    public var supportsStructuredOutputs: Bool
    public var supportsMultiPartToolContent: Bool
    public var maxEmbeddingsPerCall: Int?
    public var transformRequestBody: (@Sendable ([String: JSONValue]) -> [String: JSONValue])?
    public var transformRequestBodyWithWarnings: (@Sendable ([String: JSONValue], inout [AIWarning]) -> [String: JSONValue])?
    public init(http: AIProviderHTTPClient, baseURL: String ,includeUsage: Bool = false, supportsStructuredOutputs: Bool = false, supportsMultiPartToolContent: Bool = false, maxEmbeddingsPerCall: Int? = nil, transformRequestBody: (@Sendable ([String: JSONValue]) -> [String: JSONValue])? = nil, transformRequestBodyWithWarnings: (@Sendable ([String: JSONValue], inout [AIWarning]) -> [String: JSONValue])? = nil) {
        self.http = http; self.baseURL = withoutTrailingSlash(baseURL)
        self.includeUsage = includeUsage
        self.supportsStructuredOutputs = supportsStructuredOutputs
        self.supportsMultiPartToolContent = supportsMultiPartToolContent
        self.maxEmbeddingsPerCall = maxEmbeddingsPerCall
        self.transformRequestBody = transformRequestBody
        self.transformRequestBodyWithWarnings = transformRequestBodyWithWarnings
    }
}
