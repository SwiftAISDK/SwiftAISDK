import Foundation
import SwiftAIProvider
import SwiftAITransport

public struct InworldProviderSettings: Sendable {
    /// The Base64 credential from the Inworld Portal, sent verbatim with Basic authentication.
    public var apiKey: String?
    public var apiKeyProvider: (@Sendable () async throws -> String)?
    public var baseURL: String?
    public var headers: [String: String]
    public var environment: [String: String]?
    public var transport: any AITransport
    var now: @Sendable () -> Date = { Date() }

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

    func post(
        _ path: String, provider: String, modelID: String, body: JSONValue,
        headers callHeaders: [String: String], abortSignal: AIAbortSignal?
    ) async throws -> (JSONValue, AIResponseMetadata) {
        let timestamp = now()
        let key: String
        if let apiKeyProvider {
            key = try await apiKeyProvider()
        } else if let value = apiKey ?? (environment ?? ProcessInfo.processInfo.environment)["INWORLD_API_KEY"] {
            key = value
        } else {
            throw AIError.missingAPIKey(provider: "inworld", environmentVariables: ["INWORLD_API_KEY"])
        }
        let base = withoutTrailingSlash(baseURL ?? "https://api.inworld.ai")
        var auth = headers
        if !headers.keys.contains(where: { $0.lowercased() == "authorization" }) {
            auth["authorization"] = "Basic \(key)"
        }
        let client = AIProviderHTTPClient(
            providerID: provider, headers: auth, transport: transport,
            userAgentSuffix: "ai-sdk-inworld/3.0.1",
            url: { _, path in try providerURL(base + path, queryParams: [:]) }
        )
        let request = try client.request(path: path, modelID: modelID, body: body, headers: callHeaders, abortSignal: abortSignal)
        let response = try await transport.send(request)
        guard (200..<300).contains(response.statusCode) else {
            var error = AIAPICallError(
                provider: provider, url: request.url.absoluteString, requestBody: body,
                statusCode: response.statusCode, responseHeaders: response.headers, responseBody: response.bodyText
            )
            if let parsed = try? JSONDecoder().decode(InworldErrorData.self, from: response.body) {
                error.message = parsed.message ?? "Unknown Inworld error"
            }
            throw AIError.apiCall(error)
        }
        guard let raw = try? response.jsonValue(), raw.objectValue != nil else {
            throw AIError.invalidResponse(provider: provider, message: "Expected an Inworld JSON object.")
        }
        return (raw, AIResponseMetadata(
            timestamp: timestamp, modelID: raw["usage"]?["modelId"]?.stringValue ?? modelID,
            headers: response.headers, body: raw
        ))
    }
}

struct InworldErrorData: Decodable {
    var code: Double?
    var message: String?
    var details: [JSONValue]?
}

public struct InworldProvider: AIProvider {
    public let providerID = "inworld"
    public let specificationVersion = "v4"
    public let supportedCapabilities: Set<ModelCapability> = [.speech, .transcription]
    private let settings: InworldProviderSettings

    public init(configuration: InworldProviderSettings = .init()) {
        settings = configuration
    }

    public struct Models: Sendable {
        public let speech: InworldSpeechModel
    }

    public func callAsFunction(_ modelID: String) -> Models { Models(speech: speech(modelID)) }

    public func speech(_ modelID: String) -> InworldSpeechModel {
        InworldSpeechModel(modelID: modelID, settings: settings)
    }

    public func speechModel(_ modelID: String) -> any SpeechModel { speech(modelID) }

    public func transcription(_ modelID: String = "inworld/inworld-stt-1") -> InworldTranscriptionModel {
        InworldTranscriptionModel(modelID: modelID, settings: settings)
    }

    public func transcriptionModel(_ modelID: String = "inworld/inworld-stt-1") -> any TranscriptionModel {
        transcription(modelID)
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

    public func videoModel(_ modelID: String) throws -> any VideoModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .video, modelID: modelID)
    }

    public func rerankingModel(_ modelID: String) throws -> any RerankingModel {
        throw AIError.unsupportedModel(provider: providerID, capability: .reranking, modelID: modelID)
    }
}

public extension AIProviders {
    static func inworld(configuration: InworldProviderSettings = .init()) -> InworldProvider {
        InworldProvider(configuration: configuration)
    }
}

public func createInworld(configuration: InworldProviderSettings = .init()) -> InworldProvider {
    AIProviders.inworld(configuration: configuration)
}

public let inworld = createInworld()
