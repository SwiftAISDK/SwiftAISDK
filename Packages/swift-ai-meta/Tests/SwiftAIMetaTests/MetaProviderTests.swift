import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIMeta

// @ai-sdk/meta 3.0.10. Fixtures are the published release's original Git blobs.
func metaFixture(_ name: String, extension ext: String = "json") throws -> Data {
    try Data(contentsOf: #require(Bundle.module.url(forResource: name, withExtension: ext)))
}

actor MetaTransport: AIStreamingTransport {
    var requests: [AIHTTPRequest] = []
    private var responses: [AIHTTPResponse]
    private let chunks: Data?
    private var keyCalls = 0

    init(_ responses: [AIHTTPResponse], chunks: Data? = nil) {
        self.responses = responses
        self.chunks = chunks
    }

    init(fixture: String) throws {
        responses = [.init(statusCode: 200, headers: ["x-request-id": "req_abc123"], body: try metaFixture(fixture))]
        chunks = nil
    }

    func send(_ request: AIHTTPRequest) throws -> AIHTTPResponse {
        requests.append(request)
        return try #require(responses.isEmpty ? nil : responses.removeFirst())
    }

    func sendValidatedDownload(_ request: AIHTTPRequest) throws -> AIHTTPResponse {
        try send(request)
    }

    func stream(_ request: AIHTTPRequest) throws -> AIHTTPStreamResponse {
        requests.append(request)
        let data = try #require(chunks)
        return AIHTTPStreamResponse(statusCode: 200, headers: ["content-type": "text/event-stream"],
                                    body: AsyncThrowingStream { continuation in
            continuation.yield(data)
            continuation.finish()
        })
    }

    func key() -> String {
        keyCalls += 1
        return "resolved-api-key"
    }

    func count() -> Int { keyCalls }
    func body(_ index: Int = 0) throws -> JSONValue {
        try decodeJSONBody(#require(requests[index].body))
    }

    nonisolated func provider() -> MetaProvider {
        var settings = MetaProviderSettings(apiKey: "test-api-key", environment: [:], transport: self)
        settings.now = { Date(timeIntervalSince1970: 1_767_225_600) }
        return createMeta(configuration: settings)
    }
}

@Test func metaFactoriesAndCatalog() throws {
    let provider = createMeta()
    #expect(provider.specificationVersion == "v4")
    let id = "muse-spark-1.3"
    for model in [provider(id), provider.responses(id), try #require(provider.languageModel(id) as? MetaResponsesLanguageModel)] {
        #expect(model.providerID == "meta.responses")
        #expect(model.modelID == id)
        #expect(model.specificationVersion == "v4")
    }
    #expect(provider.image("muse-image-1.0").providerID == "meta.image")
    #expect(provider.imageModel("muse-image-1.0") is MetaImageModel)
    #expect(provider.video("muse-video-2.0").providerID == "meta.video")
    #expect(provider.videoModel("muse-video-2.0") is MetaVideoModel)
    #expect(throws: AIError.unsupportedModel(provider: "meta", capability: .embedding, modelID: "embedding-model")) {
        _ = try provider.embeddingModel("embedding-model")
    }
    let tool = meta.tools.webSearch(searchContextSize: "low")
    #expect(tool["type"] == "provider")
    #expect(tool["id"] == "openai.web_search")
    #expect(tool["args"] == ["searchContextSize": "low"])
    let language = try #require(metaModelCapabilities("muse-spark-1.2")?.endpoints["responses"])
    #expect(language.operation == "language")
    #expect(language.capabilities["reasoning"] == ["support": true, "efforts": ["minimal", "low", "medium", "high", "xhigh"]])
    #expect(language.providerOptions?["reasoningEffort"]?.support == .supported)
    let image = try #require(metaModelCapabilities("muse-image-1.0")?.endpoints["image"])
    #expect(image.capabilities["fileInput"] == true)
    #expect(image.capabilities["maskInput"] == false)
    #expect(image.capabilities["maxImagesPerCall"] == 10)
    let realtime = try #require(metaModelCapabilities("muse-realtime-voice-1.0")?.endpoints["realtime"])
    #expect(realtime.capabilities == ["conversation": "turn-based", "transports": ["websocket"], "connections": ["server-websocket"]])
    #expect(realtime.providerOptions?["delegation"]?.support == .supported)
    let video = try #require(metaModelCapabilities("muse-video-2.0")?.endpoints["video"])
    #expect(video.capabilities == [
        "inputs": ["text": true, "image": true, "firstFrame": ["condition": "Sent as an ordinary reference image; steer its role in the prompt."],
                   "lastFrame": false, "referenceImage": true, "referenceVideo": true],
        "generateAudio": ["condition": "Audio is always generated; disabling it is unsupported."],
        "aspectRatio": true, "resolution": true, "duration": true, "fps": ["condition": "Fixed at 24 fps."],
        "seed": false, "maxVideosPerCall": 1
    ])
    for option in ["referenceImages", "referenceVideos", "referenceAudios", "previousVideo", "safetyIdentifier"] {
        #expect(video.providerOptions?[option]?.support == .supported)
    }
    #expect(metaModelCapabilities("unknown-model") == nil)
}

@Test func metaAuthAndProxy() async throws {
    let body: JSONValue = [
        "id": "resp_abc123", "created_at": 1714502400, "model": "muse-spark-1.3",
        "output": [["id": "msg_abc123", "type": "message", "role": "assistant",
                    "content": [["type": "output_text", "text": "Hello", "annotations": []]]]],
        "usage": ["input_tokens": 1, "output_tokens": 1, "total_tokens": 2]
    ]
    let transport = MetaTransport(Array(repeating: .init(statusCode: 200, headers: [:], body: try encodeJSONBody(body)), count: 5))
    let request = LanguageModelRequest(messages: [.user("Hello")])
    let id = "muse-spark-1.3"
    _ = try await transport.provider()(id).generate(request)
    _ = try await createMeta(configuration: .init(environment: ["META_API_KEY": "env-api-key"], transport: transport))(id).generate(request)
    let resolved = createMeta(configuration: .init(apiKeyProvider: { await transport.key() }, transport: transport))
    for _ in 0..<2 { _ = try await resolved(id).generate(request) }
    let proxy = createMeta(configuration: .init(apiKey: "test-api-key", baseURL: "https://proxy.example.com/meta/v1/",
                                               headers: ["x-custom-header": "custom"], transport: transport))
    _ = try await proxy(id).generate(request)
    let calls = await transport.requests
    #expect(calls.count == 5)
    #expect(calls[0].url.absoluteString == "https://api.meta.ai/v1/responses")
    #expect(calls[0].headers["authorization"] == "Bearer test-api-key")
    #expect(calls[0].headers["user-agent"]?.contains("ai-sdk-meta/3.0.10") == true)
    #expect(calls[1].headers["authorization"] == "Bearer env-api-key")
    #expect(await transport.count() == 2)
    #expect(calls[2].headers["authorization"] == "Bearer resolved-api-key")
    #expect(calls[3].headers["authorization"] == "Bearer resolved-api-key")
    #expect(calls[4].url.absoluteString == "https://proxy.example.com/meta/v1/responses")
    #expect(calls[4].headers["authorization"] == "Bearer test-api-key")
    #expect(calls[4].headers["x-custom-header"] == "custom")
}
