import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities

public struct GladiaProviderSettings: Sendable {
    public var apiKey: String?
    /// Supplies a fresh API key immediately before each authenticated request.
    public var apiKeyProvider: (@Sendable () async throws -> String)?
    public var baseURL: String?
    public var headers: [String: String]
    public var queryParams: [String: String]
    public var pollIntervalMs: Int?
    public var pollTimeoutMs: Int?
    public var transport: any AITransport

    /// Preserves the original initializer function-reference signature.
    public init(apiKey: String? = nil, apiKeyProvider: (@Sendable () async throws -> String)? = nil, baseURL: String? = nil, headers: [String: String] = [:],
                queryParams: [String: String] = [:], transport: any AITransport = URLSessionTransport.shared) {
        self.init(apiKey: apiKey, apiKeyProvider: apiKeyProvider, baseURL: baseURL, headers: headers,
                  queryParams: queryParams, transport: transport, pollIntervalMs: nil, pollTimeoutMs: nil)
    }

    public init(apiKey: String? = nil, apiKeyProvider: (@Sendable () async throws -> String)? = nil, baseURL: String? = nil, headers: [String: String] = [:],
                queryParams: [String: String] = [:], transport: any AITransport = URLSessionTransport.shared, pollIntervalMs: Int? = nil, pollTimeoutMs: Int? = nil) {
        self.apiKey = apiKey; self.apiKeyProvider = apiKeyProvider; self.baseURL = baseURL; self.headers = headers
        self.queryParams = queryParams; self.transport = transport
        self.pollIntervalMs = pollIntervalMs; self.pollTimeoutMs = pollTimeoutMs
    }
}

public final class GladiaProvider: AIProvider, Sendable {
    public let providerID = "gladia"
    public let supportedCapabilities: Set<ModelCapability> = [.transcription]
    private let config: GladiaModelConfiguration

    public init(configuration: GladiaProviderSettings = .init()) throws {
        for (name, value) in [("pollIntervalMs", configuration.pollIntervalMs), ("pollTimeoutMs", configuration.pollTimeoutMs)] {
            if let value, value <= 0 { throw AIError.invalidArgument(argument: name, message: "Gladia \(name) must be a positive integer.") }
        }
        var resolvedSettings = configuration
        if let supplier = resolvedSettings.apiKeyProvider {
            let credential = AIAsyncCredential(supplier)
            resolvedSettings.apiKey = credential.placeholder
            resolvedSettings.transport = credential.resolvingTransport(resolvedSettings.transport)
        }
        let configuration = resolvedSettings
        let names = ["GLADIA_API_KEY"]
        guard let key = configuration.apiKey ?? environmentValue(names) else {
            throw AIError.missingAPIKey(provider: "gladia", environmentVariables: names)
        }
        var headers = normalizeHeaders(configuration.headers)
        headers["x-gladia-key"] = headers["x-gladia-key"] ?? "\(key)"
        headers["x-gladia-version"] = headers["x-gladia-version"] ?? "ai-sdk/3.0.100"
        headers = withUserAgentSuffix(headers, "ai-sdk-gladia/3.0.100")
        let baseURL = withoutTrailingSlash(configuration.baseURL ?? "https://api.gladia.io")
        let http = AIProviderHTTPClient(providerID: "gladia", headers: headers, transport: configuration.transport,
            url: { _, path in try providerURL("\(baseURL)\(path)", queryParams: configuration.queryParams) })
        config = GladiaModelConfiguration(http: http, baseURL: baseURL, pollIntervalMs: configuration.pollIntervalMs, pollTimeoutMs: configuration.pollTimeoutMs)
    }

    public func languageModel(_ modelID: String) throws -> any LanguageModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .language, modelID: modelID)
    }

    public func embeddingModel(_ modelID: String) throws -> any EmbeddingModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .embedding, modelID: modelID)
    }

    public func imageModel(_ modelID: String) throws -> any ImageModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .image, modelID: modelID)
    }

    public func transcriptionModel(_ modelID: String) throws -> any TranscriptionModel {
        GladiaTranscriptionModel(modelID: modelID, config: config)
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

    public func transcriptionModel() throws -> any TranscriptionModel { try transcriptionModel("default") }
    public func transcription() throws -> any TranscriptionModel { try transcriptionModel() }
    public func transcription(_ modelID: String) throws -> any TranscriptionModel { try transcriptionModel(modelID) }

    public func chatModel(_ modelID: String) throws -> any LanguageModel { try languageModel(modelID) }
}

public extension AIProviders {
    static func gladia(configuration: GladiaProviderSettings) throws -> GladiaProvider {
        try GladiaProvider(configuration: configuration)
    }
}

public struct GladiaModelConfiguration: AIProviderHTTPConfiguration {
    public var http: AIProviderHTTPClient
    public var baseURL: String
    public var pollIntervalMs: Int?
    public var pollTimeoutMs: Int?
    /// Preserves the original initializer function-reference signature.
    public init(http: AIProviderHTTPClient, baseURL: String) {
        self.init(http: http, baseURL: baseURL, pollIntervalMs: nil, pollTimeoutMs: nil)
    }

    public init(http: AIProviderHTTPClient, baseURL: String, pollIntervalMs: Int? = nil, pollTimeoutMs: Int? = nil) {
        self.http = http; self.baseURL = withoutTrailingSlash(baseURL)
        self.pollIntervalMs = pollIntervalMs; self.pollTimeoutMs = pollTimeoutMs
    }
}
