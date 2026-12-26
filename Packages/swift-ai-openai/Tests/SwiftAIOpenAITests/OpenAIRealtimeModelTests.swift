import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIOpenAI

@Suite struct OpenAIRealtimeModelTests {
    @Test func routing() async throws {
        let transport = RecordingTransport(responses: [])
        let provider = try AIProviders.openAI(configuration: .init(apiKey: "test-key", transport: transport))
        for id in ["gpt-live-1", "gpt-live-1.1", "gpt-live-1.2", "gpt-live-1.3", "gpt-realtime", "unknown"] {
            let model = try provider.experimentalRealtime(id)
            #expect((model is OpenAILiveModel) == ["gpt-live-1", "gpt-live-1.1", "gpt-live-1.2"].contains(id))
            let live = try provider.experimentalRealtime(id, api: .live)
            #expect(live is OpenAILiveModel)
            await #expect(throws: AIError.self) { try await live.doCreateClientSecret(.init()) }
            #expect(try provider.experimentalRealtime(id, api: .realtime) is OpenAIRealtimeModel)
        }
        #expect(await transport.requests().isEmpty)
    }

    @Test(arguments: ["gpt-realtime", "not-yet-released", "gpt-live-1"])
    func clientSecret(_ id: String) async throws {
        let response = jsonResponse(#"{"value":"secret","expires_at":123}"#)
        let transport = RecordingTransport(responses: [response, response])
        let provider = try AIProviders.openAI(configuration: .init(apiKey: "test-key", baseURL: "https://example.com/proxy/v1/",
            organization: "org-test", project: "proj-test", headers: ["X-Custom": "value"], transport: transport))
        let model = try provider.experimentalRealtime(id, api: .realtime)
        let secret = try await model.doCreateClientSecret(.init(expiresAfterSeconds: 60))
        #expect(secret == .init(token: "secret", url: "wss://example.com/v1/realtime?model=" + id, expiresAt: 123))
        #expect(model.getWebSocketConfig(token: secret.token, url: secret.url).protocols == ["realtime", "openai-insecure-api-key.secret"])
        let request = try #require(await transport.requests().first)
        #expect(request.url.absoluteString == "https://example.com/proxy/v1/realtime/client_secrets")
        for (name, value) in ["authorization": "Bearer test-key", "openai-organization": "org-test",
                              "openai-project": "proj-test", "x-custom": "value", "content-type": "application/json"] {
            #expect(request.headers[name] == value)
        }
        #expect(try decodeJSONBody(#require(request.body)) == [
            "session": ["model": .string(id), "type": "realtime"], "expires_after": ["anchor": "created_at", "seconds": 60]
        ])
        _ = try await model.doCreateClientSecret(.init(sessionConfig: .init(instructions: "Be brief.")))
        let last = try #require(await transport.requests().last)
        #expect(try decodeJSONBody(#require(last.body)) == [
            "session": ["model": .string(id), "type": "realtime", "instructions": "Be brief."]
        ])
    }

    @Test func errorsDoNotRetryWithLive() async throws {
        for (status, body, message) in [(200, #"{"expires_at":123}"#, "Invalid JSON response"),
            (401, #"{"error":{"message":"Invalid key"}}"#, "Invalid key"), (404, "Unknown model", "Unknown model")] {
            let transport = RecordingTransport(response: .init(statusCode: status, headers: [:], body: Data(body.utf8)))
            let model = try AIProviders.openAI(configuration: .init(apiKey: "key", transport: transport)).experimentalRealtime("not-yet-released")
            do {
                _ = try await model.doCreateClientSecret(.init())
                Issue.record("Expected an API failure")
            } catch AIError.apiCall(let error) {
                #expect(error.statusCode == status)
                #expect(error.message == message)
                if status == 404 { #expect(error.responseBody == body) }
            }
            #expect(await transport.requests().count == 1)
        }
    }

    @Test func socketIntentsAndWireEvents() async throws {
        let provider = try AIProviders.openAI(configuration: .init(apiKey: "key", baseURL: "http://localhost:8787/v1/"))
        let model = try provider.experimentalRealtime("gpt-realtime")
        #expect(try model.getServerWebSocketConfig().url == "ws://localhost:8787/v1/realtime?model=gpt-realtime")
        #expect(try model.getServerWebSocketConfig(intent: .transcription).url == "ws://localhost:8787/v1/realtime?intent=transcription")
        #expect(try await model.serializeClientEvent(.inputVideoAppend(frame: "AA==", mediaType: "image/jpeg")) == nil)
        #expect(try await model.serializeClientEvent(.inputAudioAppendWithEventID(audio: "AA==", eventID: "a")) ==
            .json(["type": "input_audio_buffer.append", "event_id": "a", "audio": "AA=="]))
        let config = AIRealtimeSessionConfiguration(inputAudioTranscription: .init(language: "en", prompt: "example"), turnDetection: .init(type: .disabled))
        let actual = try model.buildSessionConfig(config, intent: .transcription)
        #expect(actual == [
            "type": "transcription", "audio": ["input": ["turn_detection": .null,
                "transcription": ["model": "gpt-realtime", "language": "en", "prompt": "example"]]]
        ])
        #expect(throws: AIError.self) { try model.buildSessionConfig(.init(voice: "alloy"), intent: .transcription) }
        let event: JSONValue = ["type": "response.done", "response": ["id": "r", "status": "completed", "usage": ["input_tokens": 42]]]
        #expect(model.parseServerEvent(event) == [.responseDone(responseID: "r", status: "completed", raw: event)])
        #expect(model.parseServerEvent(event).first?.usage?.inputTokens == 42)
    }
}
