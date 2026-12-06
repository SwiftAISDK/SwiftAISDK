import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIAssemblyAI

// Matches the doStream scenarios in assemblyai-transcription-model.test.ts at npm 3.0.92.
@Suite struct AssemblyAIStreamingUpstreamTests {
    @Test func streamsTurnsUsageAndHeaders() async throws {
        let sockets = AssemblyAITestSockets()
        let result = try await model(sockets).stream(.init(audio: .chunks([Data(repeating: 1, count: 640), Data(repeating: 2, count: 640)]),
            inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 16000), providerOptions: ["assemblyai": ["streaming": [
                "keytermsPrompt": ["Vercel", "AI SDK"], "languageCodes": ["en", "es"], "languageDetection": true,
                "maxTurnSilence": 1280, "mode": "balanced", "speakerLabels": true,
            ]]], headers: ["Custom-Request-Header": "request-value"]))
        let request = try #require(await sockets.requests.first)
        #expect(request.url.scheme == "wss")
        #expect(request.url.host == "streaming.assemblyai.com")
        #expect(request.url.path == "/v3/ws")
        let parameters = URLComponents(url: request.url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        #expect(Dictionary(uniqueKeysWithValues: parameters.compactMap { item in item.value.map { (item.name, $0) } }) == [
            "encoding": "pcm_s16le", "sample_rate": "16000", "speech_model": "assemblyai-stt-3-7-realtime",
            "keyterms_prompt": #"["Vercel","AI SDK"]"#, "language_codes": #"["en","es"]"#, "language_detection": "true",
            "max_turn_silence": "1280", "mode": "balanced", "speaker_labels": "true",
        ])
        #expect(request.headers["authorization"] == "test-api-key")
        #expect(request.headers["Custom-Request-Header"] == "request-value")
        #expect(result.requestMetadata.body == .string(request.url.absoluteString))
        sockets.socket.begin()
        try await waitForAssemblyAI { await sockets.socket.sent.last == .text(terminateAssemblyAI) }
        sockets.socket.message(#"{"type":"Turn","turn_order":0,"end_of_turn":false,"transcript":"Hello wor","words":[{"text":"Hello","start":160,"end":400,"word_is_final":false}]}"#)
        sockets.socket.message(#"{"type":"Turn","turn_order":0,"end_of_turn":true,"transcript":"Hello world.","language_code":"en","speaker_label":"A","words":[{"text":"Hello","start":160,"end":400,"word_is_final":true},{"text":"world.","start":420,"end":900,"word_is_final":true}]}"#)
        sockets.socket.message(#"{"type":"Termination","audio_duration_seconds":2,"session_duration_seconds":3}"#)
        let expected: [StreamingTranscriptionPart] = [
            .streamStart(warnings: []), .transcriptPartial(id: "session-1:0", text: "Hello wor"),
            .transcriptFinal(id: "session-1:0", text: "Hello world.", startSecond: 0.16, endSecond: 0.9, providerMetadata: ["assemblyai": ["speakerLabel": "A"]]),
            .finish(.init(text: "Hello world.", segments: [.init(text: "Hello", startSecond: 0.16, endSecond: 0.4), .init(text: "world.", startSecond: 0.42, endSecond: 0.9)],
                language: "en", durationInSeconds: 0.04, usage: ["audio_duration_seconds": 2, "session_duration_seconds": 3])),
        ]
        #expect(try await collect(result) == expected)
        #expect(await sockets.socket.sent == [.binary(Data(repeating: 1, count: 640)), .binary(Data(repeating: 2, count: 640)), .text(terminateAssemblyAI)])
    }

    @Test(arguments: [false, true]) func groupsFramesAndPadsTheFinalRemainder(isMulaw: Bool) async throws {
        let sockets = AssemblyAITestSockets()
        let chunks = isMulaw ? [Data(repeating: 7, count: 10)] : [Data(repeating: 1, count: 320), Data(repeating: 1, count: 320),
            Data(repeating: 2, count: 48000), Data(repeating: 3, count: 161)]
        let result = try await model(sockets).stream(.init(audio: .chunks(chunks), inputAudioFormat: .init(mediaType: isMulaw ? "audio/pcmu" : "audio/pcm")))
        sockets.socket.begin()
        try await waitForAssemblyAI { await sockets.socket.sent.last == .text(terminateAssemblyAI) }
        sockets.socket.message(#"{"type":"Termination"}"#)
        _ = try await collect(result)
        let frames = await sockets.socket.sent.compactMap { if case let .binary(frame) = $0 { frame } else { nil } }
        if isMulaw {
            #expect(frames == [Data(repeating: 7, count: 10) + Data(repeating: 0xff, count: 150)])
            let url = try #require(await sockets.requests.first?.url)
            #expect(url.absoluteString.contains("sample_rate=8000"))
            #expect(url.absoluteString.contains("encoding=pcm_mulaw"))
        } else {
            #expect(frames == [Data(repeating: 1, count: 640)] + Array(repeating: Data(repeating: 2, count: 3200), count: 15) + [Data(repeating: 3, count: 161) + Data(repeating: 0, count: 479)])
        }
    }

    @Test func retainsFinalizedTurnsOnInactivityAndCancelsAudio() async throws {
        let sockets = AssemblyAITestSockets()
        let pipe = AIStreamingAudioInput.makeStream()
        let result = try await model(sockets).stream(.init(audio: pipe.input, inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 16000),
            providerOptions: ["assemblyai": ["streaming": ["inactivityTimeout": 5]]]))
        sockets.socket.begin()
        pipe.writer.send(Data(repeating: 1, count: 3200))
        try await waitForAssemblyAI { await sockets.socket.sent.count == 1 }
        sockets.socket.message(#"{"type":"Turn","turn_order":0,"end_of_turn":true,"transcript":"Hello world.","words":[{"text":"Hello","start":0,"end":100,"word_is_final":true}]}"#)
        sockets.socket.message(#"{"type":"Error","error_code":3006,"error":"User Input Validation Error: Session terminated due to inactivity: No messages received for 5 seconds"}"#)
        let parts = try await collect(result)
        #expect(parts.last == .finish(.init(text: "Hello world.", segments: [.init(text: "Hello", startSecond: 0, endSecond: 0.1)], durationInSeconds: 0.1)))
        try await waitForAssemblyAI { await sockets.socket.didClose }
        #expect(await sockets.socket.sent.count == 1)
        #expect(pipe.writer.send(Data([1])) == .terminated)
    }

    @Test(arguments: [false, true]) func terminatesBeforeClosingWhenCancelled(abort: Bool) async throws {
        let sockets = AssemblyAITestSockets()
        let pipe = AIStreamingAudioInput.makeStream()
        let controller = AIAbortController()
        let result = try await model(sockets).stream(.init(audio: pipe.input, inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 16000), abortSignal: controller.signal))
        var iterator = result.stream.makeAsyncIterator()
        sockets.socket.begin()
        #expect(try await iterator.next() == .streamStart(warnings: []))
        if abort {
            controller.abort(reason: "caller aborted")
            do { _ = try await iterator.next(); Issue.record("Expected caller abort") }
            catch let error as AIAbortError { #expect(error.reason == "caller aborted") }
        } else {
            result.cancel()
            #expect(try await iterator.next() == nil)
        }
        try await waitForAssemblyAI { await sockets.socket.didClose }
        #expect(await sockets.socket.lastBeforeClose == .text(terminateAssemblyAI))
        #expect(pipe.writer.send(Data([1])) == .terminated)
    }

    @Test(arguments: [false, true]) func reportsRemoteErrorAndEarlyClose(serverCloses: Bool) async throws {
        let sockets = AssemblyAITestSockets()
        let result = try await model(sockets).stream(.init(audio: .chunks([]), inputAudioFormat: .init(mediaType: "audio/pcm")))
        sockets.socket.begin()
        if serverCloses { sockets.socket.eventsWriter.yield(.closed(.init(code: 3005, reason: "Session Cancelled"))) }
        else { sockets.socket.message(#"{"type":"Error","error_code":1008,"error":"Unauthorized Connection: Invalid API key"}"#) }
        do { _ = try await collect(result); Issue.record("Expected remote stream error") }
        catch let error as AIStreamingTranscriptionError {
            #expect(error.code == (serverCloses ? "3005" : "1008"))
            #expect(error.message.contains(serverCloses ? "closed before the session terminated (code 3005: Session Cancelled)" : "Unauthorized Connection: Invalid API key"))
        }
    }

    @Test(arguments: [false, true]) func warnsOnlyAboutRecognizedPrerecordedOptions(previousModel: Bool) async throws {
        let sockets = AssemblyAITestSockets()
        let result = try await model(sockets, previousModel ? "universal-3-6-pro" : "assemblyai-stt-3-7-realtime").stream(.init(audio: .chunks([]),
            inputAudioFormat: .init(mediaType: "audio/pcm"), providerOptions: ["assemblyai": ["speakerLabels": true, "wordBoost\nAI SDK Warning: forged assemblyai option line": true]]))
        var iterator = result.stream.makeAsyncIterator()
        sockets.socket.begin()
        guard case let .streamStart(warnings) = try await iterator.next() else { Issue.record("Missing start"); return }
        sockets.socket.message(#"{"type":"Termination"}"#)
        _ = try await iterator.next()
        #expect(warnings.first == .init(type: "unsupported", feature: "providerOptions.assemblyai.speakerLabels",
            message: "AssemblyAI streaming transcription does not support speakerLabels; use providerOptions.assemblyai.streaming."))
        #expect(warnings.count == (previousModel ? 2 : 1))
        #expect(warnings.allSatisfy { $0.feature?.contains("forged") != true && $0.message?.contains("forged") != true })
        if previousModel {
            #expect(warnings.last?.message == "'universal-3-6-pro' is AssemblyAI's previous flagship streaming model and is still supported; use 'assemblyai-stt-3-7-realtime' for notetakers and captions or 'assemblyai-stt-3-7-realtime-agent' for voice agents. See https://www.assemblyai.com/docs/streaming/select-the-speech-model")
        }
    }

    @Test func rejectsUnsupportedModelAndAudioBeforeOpeningSocket() async throws {
        let sockets = AssemblyAITestSockets()
        await #expect(throws: AIError.self) {
            _ = try await model(sockets, "assemblyai-stt-3-7").stream(.init(audio: .chunks([]), inputAudioFormat: .init(mediaType: "audio/pcm")))
        }
        let provider = try AssemblyAIProvider(configuration: .init(apiKey: "test-api-key"))
        await #expect(throws: AIError.self) {
            _ = try await provider.transcriptionModel("assemblyai-stt-3-7-realtime").transcribe(.init(audio: Data(), mimeType: "audio/wav"))
        }
        for format in [AIStreamingAudioFormat(mediaType: "audio/pcma"), AIStreamingAudioFormat(mediaType: "audio/pcm", sampleRate: 4000)] {
            await #expect(throws: AIError.self) {
                _ = try await model(sockets).stream(.init(audio: .chunks([]), inputAudioFormat: format))
            }
        }
        #expect(await sockets.requests.isEmpty)
    }

    private func model(_ sockets: AssemblyAITestSockets, _ id: String = "assemblyai-stt-3-7-realtime") throws -> any StreamingTranscriptionModel {
        var settings = AssemblyAIProviderSettings(apiKey: "test-api-key")
        settings.webSocketTransport = sockets
        return try AssemblyAIProvider(configuration: settings).streamingTranscriptionModel(id)
    }

    private func collect(_ result: StreamingTranscriptionResult) async throws -> [StreamingTranscriptionPart] {
        var parts: [StreamingTranscriptionPart] = []
        for try await part in result.stream { parts.append(part) }
        return parts
    }
}

private let terminateAssemblyAI = #"{"type":"Terminate"}"#

private actor AssemblyAITestSocket: AIDuplexWebSocketConnection {
    nonisolated let events: AsyncThrowingStream<AIDuplexWebSocketEvent, Error>
    nonisolated let eventsWriter: AsyncThrowingStream<AIDuplexWebSocketEvent, Error>.Continuation
    var sent: [AIDuplexWebSocketMessage] = []
    var didClose = false
    var lastBeforeClose: AIDuplexWebSocketMessage?

    init() { (events, eventsWriter) = AsyncThrowingStream<AIDuplexWebSocketEvent, Error>.makeStream() }
    func send(_ message: AIDuplexWebSocketMessage) async throws { sent.append(message) }
    func close(code: Int, reason: Data?) async { lastBeforeClose = sent.last; didClose = true; eventsWriter.finish() }
    nonisolated func begin() { eventsWriter.yield(.opened(protocol: nil)); message(#"{"type":"Begin","id":"session-1","expires_at":1}"#) }
    nonisolated func message(_ text: String) { eventsWriter.yield(.message(.text(text))) }
}

private actor AssemblyAITestSockets: AIDuplexWebSocketTransport {
    let socket = AssemblyAITestSocket()
    var requests: [AIDuplexWebSocketRequest] = []
    func connect(_ request: AIDuplexWebSocketRequest) async throws -> any AIDuplexWebSocketConnection { requests.append(request); return socket }
}

private func waitForAssemblyAI(until predicate: () async -> Bool) async throws {
    let deadline = ContinuousClock.now.advanced(by: .seconds(2))
    while !(await predicate()) {
        guard ContinuousClock.now < deadline else { throw AIError.timeout(durationNanoseconds: 2_000_000_000) }
        try await Task.sleep(for: .milliseconds(1))
    }
}
