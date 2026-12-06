import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIOpenAI

// openai-speech-translation-model.test.ts and its recorded WebSocket fixture.
@Suite struct OpenAISpeechTranslationUpstreamTests {
    private let modelID = "gpt-realtime-translate"
    private var request: SpeechTranslationRequest {
        .init(audio: .chunks([Data([1, 2, 3])]), inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 24_000), targetLanguage: "es")
    }

    @Test func sendsTranslationSessionAndStreamsFinalParts() async throws {
        let transport = RealtimeTestWebSocketTransport()
        var request = self.request
        request.headers = ["Authorization": "bEaReR per-call", "OpenAI-Organization": "test-organization", "X-Test": "custom"]
        let model = try provider(transport).speechTranslation(modelID)
        #expect(model.providerID == "openai.speech-translation")
        let result = try await model.stream(request)
        defer { result.cancel() }
        let socket = transport.connection
        let handshake = try #require(transport.requests().first)
        #expect(handshake.url.absoluteString == "wss://api.openai.com/v1/realtime/translations?model=gpt-realtime-translate")
        #expect(handshake.protocols == ["realtime", "openai-insecure-api-key.per-call"])
        #expect(handshake.headers["authorization"] == nil)
        #expect(handshake.headers["openai-organization"] == "test-organization")
        #expect(handshake.headers["x-test"] == "custom")
        socket.open()
        try #require(await realtimeWait { socket.sentMessages().count == 3 })
        let update: JSONValue = ["type": "session.update", "session": ["audio": [
            "input": ["transcription": ["model": "gpt-realtime-whisper"], "noise_reduction": .null],
            "output": ["language": "es"]
        ]]]
        #expect(try socket.sentJSONMessages() == [
            update, ["type": "session.input_audio_buffer.append", "audio": "AQID"], ["type": "session.close"]
        ])
        #expect(result.requestMetadata.body == update)
        #expect(result.responseMetadata.modelID == modelID)
        #expect(result.responseMetadata.timestamp != nil)
        socket.sendJSON(["type": "session.input_transcript.delta", "event_id": "event-1", "delta": "Hello"])
        socket.sendJSON(["type": "session.output_transcript.delta", "event_id": "event-2", "delta": "Hola"])
        socket.sendJSON(["type": "session.output_audio.delta", "event_id": "event-3", "delta": "BAUG"])
        socket.sendJSON(["type": "session.closed", "event_id": "event-4"])
        let parts = try await realtimeCollect(result.stream)
        try #require(parts.count == 7)
        guard case .streamStart([]) = parts[0],
              case .sourceTranscriptDelta(nil, "Hello", _) = parts[1],
              case .outputTextDelta(nil, "Hola", _) = parts[2],
              case let .audio(nil, bytes, format, _) = parts[3],
              case .sourceTranscriptFinal(nil, "Hello", _, _, _, _) = parts[4],
              case .outputTextFinal(nil, "Hola", _) = parts[5],
              case let .finish(finish) = parts[6] else {
            Issue.record("Unexpected translation event order"); return
        }
        #expect(bytes == Data([4, 5, 6]))
        #expect(format == .init(mediaType: "audio/pcm", sampleRate: 24_000))
        #expect(finish == .init(sourceText: "Hello", outputText: "Hola"))
        #expect(socket.closeCalls().map(\.code) == [1000])
    }

    @Test func replaysPublishedTranslationFixture() async throws {
        let transport = RealtimeTestWebSocketTransport()
        let result = try await provider(transport).speechTranslation(modelID).stream(request)
        defer { result.cancel() }
        let socket = transport.connection
        socket.open()
        try #require(await realtimeWait { socket.sentMessages().count == 3 })
        let fixture = try #require(Bundle.module.url(forResource: "openai-realtime-speech-translation.chunks", withExtension: "txt"))
        for line in try String(contentsOf: fixture, encoding: .utf8).split(separator: "\n") {
            socket.sendJSON(try decodeJSONBody(Data(line.utf8)))
        }
        let parts = try await realtimeCollect(result.stream)
        let audio = parts.compactMap { if case let .audio(_, data, _, _) = $0 { return data }; return nil }
        #expect(audio == [Data([1, 2, 3])])
        guard case let .finish(final) = parts.last else { Issue.record("Missing finish"); return }
        #expect(final.sourceText == " The quick brown fox jumps over the lazy")
        #expect(final.outputText == "La rápida zorra marrón salta sobre el perro perezoso.")
        #expect(final.usage == nil)
    }

    @Test func keepsRecoverableErrorRawFramesAndAccumulatesDeltas() async throws {
        let transport = RealtimeTestWebSocketTransport()
        var request = self.request
        request.includeRawChunks = true
        request.sourceLanguage = "en"
        request.outputAudioFormat = .init(mediaType: "audio/wav")
        let result = try await provider(transport).speechTranslation(modelID).stream(request)
        defer { result.cancel() }
        let socket = transport.connection
        socket.open()
        let messages: [JSONValue] = [
            ["type": "session.output_audio.delta", "delta": ""],
            ["type": "session.input_transcript.delta", "delta": "Hello"],
            ["type": "error", "error": ["message": "recoverable"]],
            ["type": "session.input_transcript.delta", "delta": " world"],
            ["type": "session.output_transcript.delta", "delta": "Hola"],
            ["type": "session.output_transcript.delta", "delta": " mundo"],
            ["type": "session.closed"]
        ]
        for message in messages { socket.sendJSON(message) }
        socket.sendJSON(["type": "session.output_transcript.delta", "delta": " ignored"])
        let parts = try await realtimeCollect(result.stream)
        let raw = parts.compactMap { if case let .raw(value) = $0 { return value }; return nil }
        let errors = parts.compactMap { if case let .error(error) = $0 { return String(describing: error) }; return nil }
        #expect(raw == messages)
        #expect(errors == ["recoverable"])
        #expect(!parts.contains { if case .audio = $0 { return true }; return false })
        guard case let .streamStart(warnings) = parts.first, case let .finish(finish) = parts.last else {
            Issue.record("Missing stream lifecycle"); return
        }
        #expect(warnings.compactMap(\.feature) == ["sourceLanguage", "outputAudioFormat"])
        #expect(finish == .init(sourceText: "Hello world", outputText: "Hola mundo"))
    }

    @Test func surfacesPrematureCloseDiagnosticsAndMidstreamAbort() async throws {
        let transport = RealtimeTestWebSocketTransport()
        let model = try provider(transport).speechTranslation(modelID)
        let result = try await model.stream(request)
        transport.connection.open()
        transport.connection.serverClose(code: 1006, reason: "network lost")
        do {
            _ = try await realtimeCollect(result.stream)
            Issue.record("Expected early socket close to fail")
        } catch let error as AISpeechTranslationStreamError {
            #expect(error.closeMetadata == .init(code: 1006, reason: "network lost"))
        }

        let abort = AIAbortController()
        let nextTransport = RealtimeTestWebSocketTransport()
        var request = self.request
        request.abortSignal = abort.signal
        let pending = try await provider(nextTransport).speechTranslation(modelID).stream(request)
        nextTransport.connection.open()
        abort.abort(reason: "cancel translation")
        await #expect(throws: AIAbortError.self) { try await realtimeCollect(pending.stream) }
    }

    @Test func rejectsUnsupportedInputFormatsWithoutOpeningWebSocket() async throws {
        let transport = RealtimeTestWebSocketTransport()
        let model = try provider(transport).speechTranslation(modelID)
        for format: AIStreamingAudioFormat in [.init(mediaType: "audio/wav"), .init(mediaType: "audio/pcm", sampleRate: 16_000)] {
            var request = self.request
            request.inputAudioFormat = format
            let observed = request
            await #expect(throws: AIError.self) { try await model.stream(observed) }
        }
        #expect(transport.requests().isEmpty)
    }

    @Test func usesOnlyRealtimeSubprotocolWithoutABearerAndCancelsBeforeOpen() async throws {
        let transport = RealtimeTestWebSocketTransport()
        var config = OpenAIModelConfiguration(
            http: .init(providerID: "test-provider", headers: ["x-test": "custom"], transport: URLSessionTransport.shared,
                        url: { _, path in URL(string: "https://api.openai.com/v1" + path)! }),
            baseURL: "https://api.openai.com/v1"
        )
        config.webSocketTransport = transport
        let model = OpenAISpeechTranslationModel(modelID: modelID, config: config)
        let pipe = AIStreamingAudioInput.makeStream()
        var request = self.request
        request.audio = pipe.input
        let result = try await model.stream(request)
        #expect(transport.requests().first?.protocols == ["realtime"])
        #expect(transport.requests().first?.headers == ["x-test": "custom"])
        result.cancel()
        try #require(await realtimeWait { transport.connection.closeCalls().count == 1 })
        #expect(pipe.writer.send(Data([1, 2])) == .terminated)
        #expect(transport.connection.sentMessages().isEmpty)
    }

    @Test func propagatesWebSocketSetupErrorAndCancelsTheAudioProducer() async throws {
        let provider = try OpenAIProvider(configuration: .init(
            apiKey: "test-api-key",
            webSocketTransport: FailingTranslationTransport()
        ))
        let model = try provider.speechTranslation(modelID)
        let pipe = AIStreamingAudioInput.makeStream()
        var request = self.request
        request.audio = pipe.input
        let observed = request
        await #expect(throws: TranslationTransportError.setup) { try await model.stream(observed) }
        #expect(pipe.writer.send(Data([1, 2, 3])) == .terminated)
    }

    @Test func cancelsTheConnectionAndAudioProducerAfterOpening() async throws {
        let transport = RealtimeTestWebSocketTransport()
        let model = try provider(transport).speechTranslation(modelID)
        let pipe = AIStreamingAudioInput.makeStream()
        var request = self.request
        request.audio = pipe.input
        let result = try await model.stream(request)
        transport.connection.open()
        try #require(await realtimeWait { transport.connection.sentMessages().count == 1 })
        result.cancel()
        try #require(await realtimeWait { transport.connection.closeCalls().count == 1 })
        #expect(pipe.writer.send(Data([1, 2, 3])) == .terminated)
        #expect(try transport.connection.sentJSONMessages().map { $0["type"]?.stringValue } == ["session.update"])
    }

    @Test func deprecatedFactorySelectsTheSameProviderAndModel() throws {
        let transport = RealtimeTestWebSocketTransport()
        let provider = try provider(transport)
        let model = provider.translation(modelID)
        #expect(model.providerID == "openai.speech-translation")
        #expect(model.modelID == "gpt-realtime-translate")
    }

    private func provider(_ transport: RealtimeTestWebSocketTransport) throws -> OpenAIProvider {
        try OpenAIProvider(configuration: .init(apiKey: "test-api-key", webSocketTransport: transport))
    }
}

private enum TranslationTransportError: Error {
    case setup
}

private struct FailingTranslationTransport: AIDuplexWebSocketTransport {
    func connect(_ request: AIDuplexWebSocketRequest) async throws -> any AIDuplexWebSocketConnection {
        throw TranslationTransportError.setup
    }
}
