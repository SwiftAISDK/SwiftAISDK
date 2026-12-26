import Foundation
import SwiftAIProvider
import SwiftAITransport

public let subquadraticProviderVersion = "3.0.15"

public struct SubquadraticProviderSettings: Sendable {
    public var apiKey: String?
    public var apiKeyProvider: (@Sendable () async throws -> String)?
    public var baseURL: String?
    public var headers: [String: String]
    public var environment: [String: String]?
    public var transport: any AITransport

    public init(
        apiKey: String? = nil,
        apiKeyProvider: (@Sendable () async throws -> String)? = nil,
        baseURL: String? = nil,
        headers: [String: String] = [:],
        environment: [String: String]? = nil,
        transport: any AITransport = URLSessionTransport.shared
    ) {
        self.apiKey = apiKey
        self.apiKeyProvider = apiKeyProvider
        self.baseURL = baseURL
        self.headers = headers
        self.environment = environment
        self.transport = transport
    }

    fileprivate func resolveKey() async throws -> String {
        if let apiKeyProvider { return try await apiKeyProvider() }
        let variable = "SUBQUADRATIC_API_KEY"
        let key = apiKey ?? (environment ?? ProcessInfo.processInfo.environment)[variable]
        guard let key, !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AIError.missingAPIKey(provider: "subquadratic", environmentVariables: [variable])
        }
        return key
    }
}

public struct SubquadraticLanguageModelChatOptions: Equatable, Sendable, Codable {
    public var user: String?
    public var reasoningEffort: String?
    public var textVerbosity: String?
    public var strictJsonSchema: Bool?

    public init(user: String? = nil, reasoningEffort: String? = nil, textVerbosity: String? = nil, strictJsonSchema: Bool? = nil) {
        self.user = user
        self.reasoningEffort = reasoningEffort
        self.textVerbosity = textVerbosity
        self.strictJsonSchema = strictJsonSchema
    }

    public var providerOptions: [String: JSONValue] {
        var options: [String: JSONValue] = [:]
        if let user { options["user"] = .string(user) }
        if let reasoningEffort { options["reasoningEffort"] = .string(reasoningEffort) }
        if let textVerbosity { options["textVerbosity"] = .string(textVerbosity) }
        if let strictJsonSchema { options["strictJsonSchema"] = .bool(strictJsonSchema) }
        return ["subquadratic": .object(options)]
    }
}

public struct SubquadraticProvider: AIProvider, AIDecisionProvider, Sendable {
    public let specificationVersion = "v4"
    public let providerID = "subquadratic"
    public let supportedCapabilities: Set<ModelCapability> = [.language, .decision]
    private let settings: SubquadraticProviderSettings
    private let baseURL: String

    public init(configuration: SubquadraticProviderSettings = .init()) {
        settings = configuration
        baseURL = withoutTrailingSlash(configuration.baseURL ?? "https://api.subq.ai/v1")
    }

    public func callAsFunction(_ modelID: String) -> any LanguageModel { chatModel(modelID) }
    public func languageModel(_ modelID: String) -> any LanguageModel { chatModel(modelID) }
    public func chatModel(_ modelID: String) -> any LanguageModel {
        SubquadraticChatModel(modelID: modelID, http: http(providerID: "subquadratic.chat"), baseURL: baseURL)
    }

    public func decisionModel(_ modelID: String) throws -> any AIDecisionModelV4 {
        SubquadraticDecisionModel(modelID: modelID, http: http(providerID: "subquadratic.decision"))
    }

    public func embeddingModel(_ modelID: String) throws -> any EmbeddingModel { throw unsupported(.embedding, modelID) }
    public func imageModel(_ modelID: String) throws -> any ImageModel { throw unsupported(.image, modelID) }
    public func transcriptionModel(_ modelID: String) throws -> any TranscriptionModel { throw unsupported(.transcription, modelID) }
    public func speechModel(_ modelID: String) throws -> any SpeechModel { throw unsupported(.speech, modelID) }
    public func videoModel(_ modelID: String) throws -> any VideoModel { throw unsupported(.video, modelID) }
    public func rerankingModel(_ modelID: String) throws -> any RerankingModel { throw unsupported(.reranking, modelID) }

    private func unsupported(_ capability: ModelCapability, _ modelID: String) -> AIError {
        .unsupportedModel(provider: providerID, capability: capability, modelID: modelID)
    }

    private func http(providerID: String) -> AIProviderHTTPClient {
        let credential = AIAsyncCredential { try await settings.resolveKey() }
        let headers = combineHeaders(["authorization": "Bearer \(credential.placeholder)"], normalizeHeaders(settings.headers))
        return AIProviderHTTPClient(
            providerID: providerID,
            headers: headers,
            transport: settings.transport,
            credentialResolver: credential,
            userAgentSuffix: "ai-sdk-subquadratic/\(subquadraticProviderVersion)",
            url: { _, path in try requireURL(baseURL + path) }
        )
    }
}

public func createSubquadratic(configuration: SubquadraticProviderSettings = .init()) -> SubquadraticProvider {
    SubquadraticProvider(configuration: configuration)
}

public let subquadratic = createSubquadratic()

public extension AIProviders {
    static func subquadratic(configuration: SubquadraticProviderSettings = .init()) -> SubquadraticProvider {
        createSubquadratic(configuration: configuration)
    }
}
