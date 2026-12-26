import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIOpenAI

public struct MetaProviderSettings: Sendable {
    public var apiKey: String?
    public var apiKeyProvider: (@Sendable () async throws -> String)?
    public var baseURL: String
    public var headers: [String: String]
    public var environment: [String: String]?
    public var transport: any AITransport
    var now: @Sendable () -> Date = { Date() }

    public init(
        apiKey: String? = nil,
        apiKeyProvider: (@Sendable () async throws -> String)? = nil,
        baseURL: String = "https://api.meta.ai/v1",
        headers: [String: String] = [:],
        environment: [String: String]? = nil,
        transport: any AITransport = URLSessionTransport.shared
    ) {
        self.apiKey = apiKey
        self.apiKeyProvider = apiKeyProvider
        self.baseURL = withoutTrailingSlash(baseURL)
        self.headers = headers
        self.environment = environment
        self.transport = transport
    }

    func key() async throws -> String {
        if let apiKeyProvider { return try await apiKeyProvider() }
        guard let key = apiKey ?? (environment ?? ProcessInfo.processInfo.environment)["META_API_KEY"],
              !key.isEmpty else {
            throw AIError.missingAPIKey(provider: "meta", environmentVariables: ["META_API_KEY"])
        }
        return key
    }

    func client(_ provider: String) -> AIProviderHTTPClient {
        let credential = AIAsyncCredential { try await key() }
        var headers = normalizeHeaders(self.headers)
        headers["authorization"] = headers["authorization"] ?? "Bearer \(credential.placeholder)"
        return AIProviderHTTPClient(
            providerID: provider, headers: headers, transport: transport,
            credentialResolver: credential, userAgentSuffix: "ai-sdk-meta/3.0.10",
            url: { _, path in try providerURL(baseURL + path, queryParams: [:]) }
        )
    }
}

func metaError(_ response: AIHTTPResponse, provider: String, request: AIHTTPRequest? = nil) -> AIError {
    let envelope = (try? response.jsonValue())?["error"]
    var error = AIAPICallError(
        provider: provider, url: request?.url.absoluteString ?? response.url?.absoluteString,
        requestBody: request?.body.flatMap { try? decodeJSONBody($0) },
        statusCode: response.statusCode, responseHeaders: response.headers, responseBody: response.bodyText
    )
    error.message = envelope?["message"]?.stringValue
    return .apiCall(error)
}

public struct MetaProvider: AIProvider {
    public let providerID = "meta"
    public let specificationVersion = "v4"
    public let supportedCapabilities: Set<ModelCapability> = [.language, .image, .video]
    public var tools: OpenAITools.Type { OpenAITools.self }
    private let settings: MetaProviderSettings

    public init(configuration: MetaProviderSettings = .init()) {
        settings = configuration
    }

    public func callAsFunction(_ modelID: String) -> MetaResponsesLanguageModel { responses(modelID) }
    public func languageModel(_ modelID: String) -> any LanguageModel { responses(modelID) }
    public func responses(_ modelID: String) -> MetaResponsesLanguageModel {
        MetaResponsesLanguageModel(modelID: modelID, settings: settings)
    }

    public func image(_ modelID: String) -> MetaImageModel {
        MetaImageModel(modelID: modelID, settings: settings)
    }
    public func imageModel(_ modelID: String) -> any ImageModel { image(modelID) }

    public func video(_ modelID: String) -> MetaVideoModel {
        MetaVideoModel(modelID: modelID, settings: settings)
    }
    public func videoModel(_ modelID: String) -> any VideoModel { video(modelID) }

    public func experimentalRealtime(_ modelID: String) -> MetaRealtimeModel {
        MetaRealtimeModel(modelID: modelID, settings: settings)
    }

    public func embeddingModel(_ modelID: String) throws -> any EmbeddingModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .embedding, modelID: modelID)
    }
    public func transcriptionModel(_ modelID: String) throws -> any TranscriptionModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .transcription, modelID: modelID)
    }
    public func speechModel(_ modelID: String) throws -> any SpeechModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .speech, modelID: modelID)
    }
    public func rerankingModel(_ modelID: String) throws -> any RerankingModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .reranking, modelID: modelID)
    }
}

public extension AIProviders {
    static func meta(configuration: MetaProviderSettings = .init()) -> MetaProvider {
        MetaProvider(configuration: configuration)
    }
}

public func createMeta(configuration: MetaProviderSettings = .init()) -> MetaProvider {
    AIProviders.meta(configuration: configuration)
}

public let meta = createMeta()
