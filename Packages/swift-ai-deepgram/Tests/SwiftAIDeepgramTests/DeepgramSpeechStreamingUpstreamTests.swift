import Foundation
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAITransport
import Testing
@testable import SwiftAIDeepgram

@Suite struct DeepgramSpeechStreamingUpstreamTests {
    @Test(arguments: [false, true]) func streamsUsingAuraOrFluxRoutesAndFinishesWithUsage(useFlux: Bool) async throws {
        let sockets = ParitySockets()
        let modelID = useFlux ? "flux" : "aura-2"
        let voice = useFlux ? "haley" : "thalia"
        let request = StreamingSpeechRequest(text: .chunks(["Hello", " there."]), voice: voice, speed: 1.25, language: "en",
            providerOptions: ["deepgram": ["mipOptOut": true, "tag": ["demo", "swift"], "expressivity": 2]], headers: ["x-trace": "request"], includeRawChunks: true)
        let result = try await speech(sockets, modelID: modelID, request: request)
        let handshake = try #require(await sockets.requests.first)
        #expect(handshake.url.path == (useFlux ? "/v2/speak" : "/v1/speak"))
        #expect(handshake.headers["authorization"] == "Token test-key")
        #expect(handshake.headers["x-trace"] == "request")
        #expect(handshake.protocols == ["token", "test-key"])
        let query = try #require(URLComponents(url: handshake.url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(query.contains(.init(name: "model", value: "\(modelID)-\(voice)-en")))
        #expect(query.contains(.init(name: "speed", value: "1.25")))
        #expect(query.contains(.init(name: "mip_opt_out", value: "true")))
        #expect(query.contains(.init(name: "expressivity", value: "2")) == useFlux)
        #expect(query.filter { $0.name == "tag" }.compactMap(\.value) == ["demo", "swift"])
        #expect(result.requestMetadata.body == .string(handshake.url.absoluteString))
        sockets.socket.open()
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Flush" }
        let outgoing = try await sentSpeech(sockets)
        #expect(outgoing == [["type": "Speak", "text": "Hello"], ["type": "Speak", "text": " there."], ["type": "Flush"]])
        let metadata: JSONValue = ["type": useFlux ? "Connected" : "Metadata", "request_id": "request-id", "model_name": .string(voice)]
        try sockets.socket.sendResponse(metadata)
        sockets.socket.audio(Data([1, 2])); sockets.socket.audio(Data()); sockets.socket.audio(Data([3, 4]))
        try sockets.socket.sendResponse(["type": useFlux ? "SpeechMetadata" : "Flushed"])
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Close" }
        if useFlux {
            try sockets.socket.sendResponse(["type": "SessionMetadata", "total_audio_duration_ms": 1200,
                "total_input_character_count": 12, "total_billable_character_count": 11])
        } else { sockets.socket.serverClose() }
        let events = try await speechParts(result)
        guard let first = events.first, case let .streamStart(warnings) = first else { Issue.record("Missing stream start"); return }
        #expect(warnings.count == (useFlux ? 0 : 1))
        if !useFlux { #expect(warnings.first?.feature == "providerOptions.deepgram.expressivity") }
        #expect(events.contains { if case let .responseMetadata(response) = $0 { response.body == metadata && response.modelID == modelID } else { false } })
        #expect(events.contains { if case let .raw(raw) = $0 { raw == metadata } else { false } })
        let audio = events.compactMap { part -> Data? in
            guard case let .audio(_, payload, format, _) = part else { return nil }
            #expect(format == .init(mediaType: "audio/pcm", sampleRate: 24000))
            return payload
        }
        #expect(audio == [Data([1, 2]), Data([3, 4])])
        guard let last = events.last, case let .finish(usage, providerMetadata) = last else { Issue.record("Missing stream finish"); return }
        #expect(usage["inputCharacters"] == (useFlux ? 11 : 12))
        #expect(usage["raw"]?["total_audio_duration_ms"] == (useFlux ? 1200 : nil))
        #expect(usage["raw"]?["total_input_character_count"] == (useFlux ? 12 : nil))
        #expect(usage["raw"]?["total_billable_character_count"] == (useFlux ? 11 : nil))
        #expect(providerMetadata["deepgram"]?["requestId"] == "request-id")
        #expect(providerMetadata["deepgram"]?["modelName"] == .string(voice))
        #expect(providerMetadata["deepgram"]?["charCount"] == (useFlux ? 11 : nil))
    }

    @Test func auraCountsUnicodeScalarsAndPreservesNonFatalWarnings() async throws {
        let sockets = ParitySockets()
        let result = try await speech(sockets, modelID: "aura-2-thalia-en", request: .init(text: .parts([.init(text: "Hi", voice: " thalia "), .init(text: " 👋e\u{301}")])))
        sockets.socket.open()
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Flush" }
        sockets.socket.message(#"{"type":"Warning","description":"The flush limit was reached."}"#)
        sockets.socket.audio(Data([1]))
        sockets.socket.message(#"{"type":"Flushed"}"#)
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Close" }
        sockets.socket.serverClose()
        let events = try await speechParts(result)
        #expect(events.contains { if case let .error(error) = $0 { String(describing: error).contains("flush limit") } else { false } })
        guard let last = events.last, case let .finish(usage, _) = last else { Issue.record("Missing stream finish"); return }
        #expect(usage["inputCharacters"] == 6)
    }

    @Test(arguments: [false, true]) func skipsFlushForEmptyInput(useFlux: Bool) async throws {
        let sockets = ParitySockets()
        let id = useFlux ? "flux-haley-en" : "aura-2-thalia-en"
        let result = try await speech(sockets, modelID: id, request: .init(text: ""))
        sockets.socket.open()
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Close" }
        #expect(try await sentSpeech(sockets) == [["type": "Close"]])
        if useFlux { sockets.socket.message(#"{"type":"SessionMetadata"}"#) }
        else { sockets.socket.serverClose() }
        let parts = try await speechParts(result)
        guard let last = parts.last, case let .finish(usage, _) = last else { Issue.record("Missing finish"); return }
        #expect(usage["inputCharacters"] == 0)
    }

    @Test(arguments: ["nova-3", "aura-3", "Aura-2", "", "aura-2-thalia", "aura-2-en"])
    func rejectsNonSpeechIDsBeforeConnecting(id: String) async throws {
        let sockets = ParitySockets()
        await #expect(throws: AIError.self) { _ = try await speech(sockets, modelID: id, request: .init(text: "Hi")) }
        #expect(await sockets.requests.isEmpty)
    }

    @Test func rejectsChangingVoiceAndErrorsOrEarlyRemoteCloses() async throws {
        let sockets = ParitySockets()
        let result = try await speech(sockets, modelID: "flux-haley-en", request: .init(text: .parts([.init(text: "Hi", voice: "someone else")])))
        sockets.socket.open()
        await #expect(throws: AIError.self) { _ = try await speechParts(result) }
        for code in [1000, 1011] {
            let sockets = ParitySockets()
            let result = try await speech(sockets, modelID: "aura-2-thalia-en", request: .init(text: "Hello"))
            sockets.socket.open(); sockets.socket.serverClose(code, reason: "socket interrupted")
            await #expect(throws: AIStreamingSpeechError.self) { _ = try await speechParts(result) }
        }
        let remote = ParitySockets()
        let failed = try await speech(remote, modelID: "aura-2-thalia-en", request: .init(text: "Hello"))
        remote.socket.open(); remote.socket.message(#"{"type":"Error","code":"TTS_ERROR","description":"Test failure"}"#)
        await #expect(throws: AIStreamingSpeechError.self) { _ = try await speechParts(failed) }
    }

    @Test func validatesRawAudioRateAndCallbackBeforeSocket() async throws {
        for (flux, mediaType, rate) in [(false, "audio/pcm", 44100), (true, "audio/pcm", 22050), (false, "audio/pcma", 24000), (true, "audio/mpeg", 8000)] {
            let sockets = ParitySockets()
            let id = flux ? "flux-haley-en" : "aura-2-thalia-en"
            await #expect(throws: AIError.self) {
                _ = try await speech(sockets, modelID: id, request: .init(text: "Hi", outputFormat: .init(mediaType: mediaType, sampleRate: rate)))
            }
            #expect(await sockets.requests.isEmpty)
        }
        let sockets = ParitySockets()
        await #expect(throws: AIError.self) {
            _ = try await speech(sockets, modelID: "aura-2-thalia-en", request: .init(text: "Hi", providerOptions: ["deepgram": ["callback": "https://example.com"]]))
        }
        #expect(await sockets.requests.isEmpty)
    }

    @Test(arguments: [
        ("flux-kit-en", nil as String?, "flux-kit-en", "audio/pcm", "linear16", "24000"),
        ("aura-2", "thalia", "aura-2-thalia-en", "audio/pcm", "linear16", "24000"),
        ("aura", "asteria", "aura-asteria-en", "audio/pcm", "linear16", "24000"),
        ("aura-2-helena-en", nil, "aura-2-helena-en", "audio/pcm", "linear16", "24000"),
        ("flux", "haley", "flux-haley-en", "audio/pcmu", "mulaw", "8000"),
        ("flux", "haley", "flux-haley-en", "audio/pcma", "alaw", "8000"),
        ("aura-2", "thalia", "aura-2-thalia-en", "audio/pcmu", "mulaw", "8000"),
        ("aura-2", "thalia", "aura-2-thalia-en", "audio/pcma", "alaw", "8000")
    ])
    func resolvesVoiceAndRawAudioDefaults(
        _ modelID: String, _ voice: String?, _ upstreamID: String,
        _ mediaType: String, _ encoding: String, _ rate: String
    ) async throws {
        let sockets = ParitySockets()
        let outputFormat = mediaType == "audio/pcm" ? nil : AIStreamingAudioFormat(mediaType: mediaType)
        let result = try await speech(sockets, modelID: modelID, request: .init(text: "Hello", voice: voice, outputFormat: outputFormat))
        defer { result.cancel() }
        let handshake = try #require(await sockets.requests.first)
        let query = try #require(URLComponents(url: handshake.url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(handshake.url.path == (modelID.hasPrefix("flux") ? "/v2/speak" : "/v1/speak"))
        #expect(Set(query) == [
            URLQueryItem(name: "model", value: upstreamID),
            URLQueryItem(name: "encoding", value: encoding),
            URLQueryItem(name: "sample_rate", value: rate)
        ])
    }

    @Test func preAbortedFluxRequestCancelsTextWithoutOpeningTheSocket() async throws {
        let sockets = ParitySockets()
        let text = AsyncThrowingStream<SpeechTextPart, Error>.makeStream()
        let abort = AIAbortController()
        abort.abort(reason: "caller aborted")
        let input = AIStreamingTextInput(text.stream) { text.continuation.finish() }
        await #expect(throws: AIAbortError.self) {
            _ = try await speech(sockets, modelID: "flux", request: .init(text: input, voice: "haley", abortSignal: abort.signal))
        }
        #expect(await sockets.requests.isEmpty)
        if case .terminated = text.continuation.yield(.init(text: "late")) {} else { Issue.record("Input still open") }
    }

    @Test func pausesTextAtAudioBudgetAndResumesAfterConsumption() async throws {
        let sockets = ParitySockets()
        let producer = AsyncThrowingStream<SpeechTextPart, Error>.makeStream()
        let result = try await speech(sockets, modelID: "flux-haley-en",
                                      request: .init(text: AIStreamingTextInput(producer.stream)), keepalive: 150_000_000)
        var iterator = result.stream.makeAsyncIterator()
        sockets.socket.open()
        _ = try await iterator.next()
        producer.continuation.yield(.init(text: "First."))
        try await parityWait { await sockets.socket.sent.count == 1 }
        let frameSize = 512 * 1024 + 1024
        let frames = [Data(repeating: 3, count: frameSize), Data(repeating: 4, count: frameSize)]
        for frame in frames { sockets.socket.audio(frame) }
        // The actor sees this marker after it queues both frames.
        sockets.socket.message(#"{"type":"Connected","request_id":"gated"}"#)
        try await Task.sleep(nanoseconds: 25_000_000)
        producer.continuation.yield(.init(text: "Second."))
        try await parityWait { (try? await sentSpeech(sockets).contains(["type": "Configure"])) == true }
        let waiting = try await sentSpeech(sockets)
        #expect(waiting.filter { $0["type"] == "Speak" } == [["type": "Speak", "text": "First."]])
        for frame in frames {
            guard case let .audio(_, payload, _, _) = try await iterator.next() else { Issue.record("Missing audio"); return }
            #expect(payload == frame)
        }
        try await parityWait { (try? await sentSpeech(sockets).contains(["type": "Speak", "text": "Second."])) == true }
        producer.continuation.finish()
        try await parityWait { (try? await sentSpeech(sockets).contains(["type": "Flush"])) == true }
        sockets.socket.message(#"{"type":"SpeechMetadata"}"#)
        try await parityWait { (try? await sentSpeech(sockets).contains(["type": "Close"])) == true }
        sockets.socket.message(#"{"type":"SessionMetadata"}"#)
        var usage: [String: JSONValue]?
        while let event = try await iterator.next() {
            if case let .finish(finalUsage, _) = event { usage = finalUsage }
        }
        #expect(usage?["inputCharacters"] == 13)
    }

    @Test func keepsFluxAliveBeforeFirstTextAndStopsOnAbort() async throws {
        let sockets = ParitySockets()
        let producer = AsyncThrowingStream<SpeechTextPart, Error>.makeStream()
        let abort = AIAbortController()
        let input = AIStreamingTextInput(producer.stream) { producer.continuation.finish() }
        let result = try await speech(sockets, modelID: "flux-haley-en", request: .init(text: input, abortSignal: abort.signal), keepalive: 15_000_000)
        sockets.socket.open()
        try await parityWait { (try? await sentSpeech(sockets).first?["type"]) == "Configure" }
        abort.abort(reason: "caller aborted")
        await #expect(throws: AIAbortError.self) { _ = try await speechParts(result) }
        try await parityWait { await sockets.socket.closes == 1 }
        if case .terminated = producer.continuation.yield(.init(text: "late")) {} else { Issue.record("Input still open") }
    }

    @Test func keepsFluxAliveWhileTheFinalTurnIsSynthesized() async throws {
        let sockets = ParitySockets()
        let result = try await speech(sockets, modelID: "flux-haley-en", request: .init(text: "Hello"), keepalive: 15_000_000)
        defer { result.cancel() }
        sockets.socket.open()
        try await parityWait { (try? await sentSpeech(sockets).contains(["type": "Flush"])) == true }
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Configure" }
        let waiting = try await sentSpeech(sockets)
        let flush = try #require(waiting.firstIndex(of: ["type": "Flush"]))
        #expect(waiting.dropFirst(flush + 1).contains(["type": "Configure"]))
        sockets.socket.message(#"{"type":"SpeechMetadata"}"#)
        try await parityWait { (try? await sentSpeech(sockets).contains(["type": "Close"])) == true }
        sockets.socket.message(#"{"type":"SessionMetadata"}"#)
        let parts = try await speechParts(result)
        guard case .finish = parts.last else { Issue.record("Missing finish after synthesis"); return }
        try await parityWait { await sockets.socket.closes == 1 }
    }

    @Test func propagatesTheTextProducerFailureWithoutFlushing() async throws {
        let sockets = ParitySockets()
        let producer = AsyncThrowingStream<SpeechTextPart, Error>.makeStream()
        let result = try await speech(sockets, modelID: "flux", request: .init(text: AIStreamingTextInput(producer.stream), voice: "haley"))
        defer { result.cancel() }
        sockets.socket.open()
        producer.continuation.yield(.init(text: "Hello"))
        try await parityWait { (try? await sentSpeech(sockets).count) == 1 }
        producer.continuation.finish(throwing: SpeechFixtureError.textProducer)
        await #expect(throws: SpeechFixtureError.textProducer) { _ = try await speechParts(result) }
        #expect(try await sentSpeech(sockets) == [["type": "Speak", "text": "Hello"]])
        try await parityWait { await sockets.socket.closes == 1 }
    }

    @Test func ignoresAuraFlushedBeforeTheTextInputEnds() async throws {
        let sockets = ParitySockets()
        let producer = AsyncThrowingStream<SpeechTextPart, Error>.makeStream()
        let result = try await speech(sockets, modelID: "aura-2-thalia-en", request: .init(text: AIStreamingTextInput(producer.stream)))
        defer { result.cancel() }
        var events = result.stream.makeAsyncIterator()
        sockets.socket.open()
        _ = try await events.next()
        producer.continuation.yield(.init(text: "Hello"))
        try await parityWait { (try? await sentSpeech(sockets).count) == 1 }
        sockets.socket.message(#"{"type":"Flushed"}"#)
        sockets.socket.message(#"{"type":"Metadata","request_id":"early-flush"}"#)
        guard case .responseMetadata = try await events.next() else { Issue.record("Missing metadata after early Flushed"); return }
        #expect(try await sentSpeech(sockets) == [["type": "Speak", "text": "Hello"]])
        producer.continuation.yield(.init(text: " there."))
        producer.continuation.finish()
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Flush" }
        #expect(try await sentSpeech(sockets) == [
            ["type": "Speak", "text": "Hello"], ["type": "Speak", "text": " there."], ["type": "Flush"]
        ])
        sockets.socket.message(#"{"type":"Flushed"}"#)
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Close" }
        sockets.socket.serverClose()
        guard case .finish = try await events.next() else { Issue.record("Missing finish"); return }
    }

    @Test(arguments: ["cancel", "abort", "close"])
    func settlesWhenInterruptedDuringBackpressure(_ interruption: String) async throws {
        let sockets = ParitySockets()
        let producer = AsyncThrowingStream<SpeechTextPart, Error>.makeStream()
        let abort = AIAbortController()
        let input = AIStreamingTextInput(producer.stream) { producer.continuation.finish() }
        let result = try await speech(sockets, modelID: "flux-haley-en", request: .init(text: input, abortSignal: abort.signal))
        defer { result.cancel() }
        sockets.socket.open()
        producer.continuation.yield(.init(text: "First."))
        try await parityWait { await sockets.socket.sent.count == 1 }
        sockets.socket.audio(Data(repeating: 0, count: 1024 * 1024 + 1))
        try await Task.sleep(nanoseconds: 25_000_000)
        producer.continuation.yield(.init(text: "Second."))
        try await Task.sleep(nanoseconds: 25_000_000)
        #expect(try await sentSpeech(sockets) == [["type": "Speak", "text": "First."]])
        if interruption == "cancel" {
            result.cancel()
        } else if interruption == "abort" {
            abort.abort(reason: "test abort")
        } else {
            sockets.socket.serverClose(1011, reason: "server error")
        }
        try await parityWait { await sockets.socket.closes == 1 }
        if interruption == "abort" {
            await #expect(throws: AIAbortError.self) { _ = try await speechParts(result) }
        } else if interruption == "close" {
            do { _ = try await speechParts(result); Issue.record("Expected abnormal closure") }
            catch let error as AIStreamingSpeechError {
                #expect(error.message.contains("1011"))
                #expect(error.message.contains("server error"))
            }
        }
        if case .terminated = producer.continuation.yield(.init(text: "late")) {} else { Issue.record("Input still open") }
        #expect(try await sentSpeech(sockets) == [["type": "Speak", "text": "First."]])
    }

    @Test func drainsEveryAudioFrameUnchangedAcrossTheBudget() async throws {
        let sockets = ParitySockets()
        let result = try await speech(sockets, modelID: "flux-haley-en", request: .init(text: "Hello"))
        sockets.socket.open()
        try await parityWait { (try? await sentSpeech(sockets).last?["type"]) == "Flush" }
        let frames = [Data(repeating: 1, count: 512 * 1024 + 1), Data(repeating: 2, count: 512 * 1024 + 1)]
        for frame in frames { sockets.socket.audio(frame) }
        sockets.socket.message(#"{"type":"SessionMetadata"}"#)
        let parts = try await speechParts(result)
        let actual = parts.compactMap { part -> Data? in
            if case let .audio(_, bytes, _, _) = part { return bytes }
            return nil
        }
        #expect(actual == frames)
    }

    @Test func escapesPublishedWarningValueCases() {
        for value in ["haley", "aura-2-helena-en", "providerOptions.deepgram.smartFormat", "Grüße, 世界"] {
            #expect(deepgramWarningValue(value) == value)
        }
        #expect(deepgramWarningValue("a\nb\rc") == #"a\nb\rc"#)
        #expect(deepgramWarningValue("a\tb") == #"a\tb"#)
        #expect(deepgramWarningValue("a\u{2028}b\u{2029}c") == #"a\u2028b\u2029c"#)
        #expect(deepgramWarningValue("a\u{0000}b\u{001b}c\u{007f}d\u{0085}e") == #"a\u0000b\u001bc\u007fd\u0085e"#)
    }

    @Test func fluxBatchUsesItsOwnOutputSettingsAndWarningValuesStayOnOneLine() async throws {
        let transport = RecordingTransport(response: AIHTTPResponse(statusCode: 200, body: Data([1, 2])))
        let provider = try DeepgramProvider(configuration: .init(apiKey: "test-key", transport: transport))
        let flux = try await provider.speechModel("flux").speak(.init(text: "Hello", voice: "haley", speed: 1.2, language: "es",
            providerOptions: ["deepgram": ["encoding": "mp3", "bitRate": 24000, "expressivity": 2]]))
        #expect(flux.warnings.isEmpty)
        let fluxRequest = try #require(await transport.requests().first)
        #expect(fluxRequest.url.path == "/v2/speak")
        #expect(fluxRequest.url.absoluteString.contains("model=flux-haley-es"))
        #expect(fluxRequest.url.absoluteString.contains("bit_rate=24000"))
        #expect(fluxRequest.url.absoluteString.contains("expressivity=2"))
        let aura = try await provider.speechModel("aura-2-thalia-en").speak(.init(text: "Hello", voice: "a\nline", language: "en\r\u{2028}line",
            providerOptions: ["deepgram": ["encoding": "mp3", "bitRate": 24000, "expressivity": 2]]))
        let messages = aura.warnings.compactMap(\.message)
        #expect(messages.contains { $0.contains(#"a\nline"#) })
        #expect(messages.contains { $0.contains(#"en\r\u2028line"#) })
        #expect(messages.allSatisfy { !$0.contains("\n") && !$0.contains("\r") })
        #expect(deepgramWarningValue("voice\u{7f}\t") == #"voice\u007f\t"#)
    }
}

private enum SpeechFixtureError: Error {
    case textProducer
}

func speech(_ sockets: ParitySockets, modelID: String, request: StreamingSpeechRequest, keepalive: UInt64 = 30_000_000_000) async throws -> StreamingSpeechModelResult {
    let http = AIProviderHTTPClient(providerID: "deepgram", headers: ["authorization": "Token test-key"], transport: URLSessionTransport.shared,
        url: { _, path in try requireURL("https://api.deepgram.com" + path) })
    return try await streamDeepgramSpeech(request, modelID: modelID, http: http, webSocketTransport: sockets, keepaliveNanoseconds: keepalive)
}

func speechParts(_ result: StreamingSpeechModelResult) async throws -> [StreamingSpeechPart] {
    var parts: [StreamingSpeechPart] = []
    for try await part in result.stream { parts.append(part) }
    return parts
}

private func sentSpeech(_ sockets: ParitySockets) async throws -> [JSONValue] {
    try await sockets.socket.sent.compactMap { message in
        if case let .text(text) = message { return try decodeJSONBody(Data(text.utf8)) }
        return nil
    }
}

private extension ParitySocket {
    nonisolated func sendResponse(_ value: JSONValue) throws {
        message(String(decoding: try encodeJSONBody(value), as: UTF8.self))
    }
}
