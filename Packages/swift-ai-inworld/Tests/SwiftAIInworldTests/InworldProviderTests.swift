import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIInworld

// @ai-sdk/inworld 3.0.1. See Porting/upstream-tests.json for fixture hashes.
let inworldTestKey = "dGVzdC1rZXk6dGVzdC1zZWNyZXQ="
let inworldDate = Date(timeIntervalSince1970: 1_767_225_600)
actor InworldTransport: AITransport {
    let response: AIHTTPResponse
    private(set) var requests: [AIHTTPRequest] = []

    init(_ fixture: String = "tts-default", status: Int = 200, id: String = "req-123") throws {
        let url = try #require(Bundle.module.url(forResource: fixture, withExtension: "json"))
        response = AIHTTPResponse(statusCode: status, headers: ["x-request-id": id], body: try Data(contentsOf: url))
    }

    init(json: JSONValue) throws {
        response = AIHTTPResponse(statusCode: 200, headers: [:], body: try encodeJSONBody(json))
    }

    func send(_ request: AIHTTPRequest) async throws -> AIHTTPResponse {
        requests.append(request)
        return response
    }

    func last() throws -> AIHTTPRequest { try #require(requests.last) }
    func body() throws -> JSONValue { try decodeJSONBody(#require(try last().body)) }

    nonisolated func provider(base: String? = nil) -> InworldProvider {
        var config = InworldProviderSettings(
            apiKey: inworldTestKey, baseURL: base, headers: ["X-Custom-Provider": "provider-value"],
            environment: [:], transport: self
        )
        config.now = { inworldDate }
        return createInworld(configuration: config)
    }
}

func checkHeaders(_ request: AIHTTPRequest, url: String) {
    #expect(request.method == "POST")
    #expect(request.url.absoluteString == url)
    let headers = Dictionary(uniqueKeysWithValues: request.headers.map { ($0.key.lowercased(), $0.value) })
    #expect(headers["authorization"] == "Basic \(inworldTestKey)")
    #expect(headers["x-custom-provider"] == "provider-value")
    #expect(headers["x-custom-request"] == "request-value")
    #expect(headers["user-agent"]?.contains("ai-sdk-inworld/3.0.1") == true)
}

@Test func inworldProviderAndModels() throws {
    let p = createInworld(configuration: .init(apiKey: "dGVzdC1rZXk="))
    #expect(p.specificationVersion == "v4")
    #expect(p.supportedCapabilities == [.speech, .transcription])
    let model = p.speech("inworld-tts-2")
    #expect(model.modelID == "inworld-tts-2")
    #expect(model.providerID == "inworld.speech")
    #expect(model.specificationVersion == "v4")
    #expect(p.speechModel("inworld-tts-2-flash") is InworldSpeechModel)
    #expect(p("inworld-tts-2").speech.modelID == model.modelID)
    #expect(p.transcriptionModel("inworld/inworld-stt-1") is InworldTranscriptionModel)
    #expect(p.transcription().modelID == "inworld/inworld-stt-1")
    #expect(p.transcription().providerID == "inworld.transcription")
    #expect(p.transcription().specificationVersion == "v4")
    #expect(throws: AIError.unsupportedModel(provider: "inworld", capability: .language, modelID: model.modelID)) {
        _ = try p.languageModel(model.modelID)
    }
    #expect(throws: AIError.unsupportedModel(provider: "inworld", capability: .embedding, modelID: model.modelID)) {
        _ = try p.embeddingModel(model.modelID)
    }
    #expect(throws: AIError.unsupportedModel(provider: "inworld", capability: .image, modelID: model.modelID)) {
        _ = try p.imageModel(model.modelID)
    }
}

@Test func inworldModelCatalog() throws {
    for (id, main) in [("inworld-tts-2", true), ("inworld-tts-2-flash", false)] {
        let caps = try #require(inworldModelCapabilities(id)?.endpoints["speech"]?.capabilities)
        #expect(caps["instructions"] == false)
        #expect(caps["temperature"]?.boolValue == !main)
        for key in ["deliveryMode", "steering", "reasoning", "customPronunciation"] {
            #expect(caps[key]?.boolValue == main)
        }
    }
    let caps = try #require(inworldModelCapabilities("inworld/inworld-stt-1")?.endpoints["transcription"]?.capabilities)
    #expect(caps["transcription"] == true)
    #expect(caps["streaming"] == false)
    #expect(caps["language"] == false)
    #expect(inworldModelCapabilities("future") == nil)
}

@Test func inworldErrorData() throws {
    let inputs: [JSONValue] = [
        ["code": 5, "message": "Unknown voice: John not found!", "details": []],
        ["code": 3, "message": "Unsupported audio encoding.", "details": [["@type": "type.googleapis.com/google.rpc.BadRequest"]]],
        ["code": 16]
    ]
    for value in inputs {
        let data = try encodeJSONBody(value)
        let error = try JSONDecoder().decode(InworldErrorData.self, from: data)
        #expect(error.code == value["code"]?.doubleValue)
        #expect(error.message == value["message"]?.stringValue)
        #expect(error.details == value["details"]?.arrayValue)
        #expect(try decodeJSONBody(data) == value)
    }
}

@Test func inworldAPIErrors() async throws {
    for (fixture, status, message) in [
        ("tts-error-unknown-voice", 404, "Unknown voice: NoSuchVoiceXyz not found!"),
        ("stt-error-unsupported-format", 400, "unsupported audio format - only WAV, MP3, OGG, FLAC, M4A, and WebM are supported")
    ] {
        let http = try InworldTransport(fixture, status: status)
        do {
            if status == 404 {
                _ = try await http.provider().speech("inworld-tts-2").speak(.init(text: "Hello, world!", voice: "NoSuchVoiceXyz"))
            } else {
                _ = try await http.provider().transcription().transcribe(.init(audio: Data([0,1,2,3,4]), mimeType: "audio/pcm"))
            }
            Issue.record("Expected an API call error")
        } catch AIError.apiCall(let error) {
            #expect(error.statusCode == status)
            #expect(error.message == message)
            #expect(error.responseBody == http.response.bodyText)
            #expect(error.responseHeaders["x-request-id"] == "req-123")
            #expect(!error.isRetryable)
        }
    }
}
