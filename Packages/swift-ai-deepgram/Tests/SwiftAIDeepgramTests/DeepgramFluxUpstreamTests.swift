import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIDeepgram

@Suite struct DeepgramFluxUpstreamTests {
    @Test(arguments: ["flux-general-en", "flux-general-multi", "nova-3"])
    func publishedTranscriptionCatalogSupportsMIPOptOut(_ modelID: String) throws {
        let option = deepgramModelCapabilities(modelID)?.endpoints["transcription"]?.providerOptions?["mipOptOut"]
        #expect(option?.support == .supported)
    }

    @Test func connectsToFluxWithRepeatedParametersAndAuth() async throws {
        let sockets = ParitySockets()
        let stream = try await flux(sockets, model: "flux-general-multi", options: ["keyterm": "Deepgram", "redact": ["pci", "ssn"], "mipOptOut": true,
            "streaming": ["eotThreshold": 0.7, "eagerEotThreshold": 0.5, "eotTimeoutMs": 2500, "languageHints": ["en", "es"]]],
            headers: ["Authorization": "Bearer live-token", "x-trace": "custom"])
        let request = try #require(await sockets.requests.first)
        #expect(request.url.scheme == "wss")
        #expect(request.url.path == "/v2/listen")
        #expect(request.protocols == ["bearer", "live-token"])
        #expect(request.headers["x-trace"] == "custom")
        #expect(stream.requestMetadata.body == .string(request.url.absoluteString))
        let query = try #require(URLComponents(url: request.url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(query.filter { $0.name == "redact" }.compactMap(\.value) == ["pci", "ssn"])
        #expect(query.filter { $0.name == "language_hint" }.compactMap(\.value) == ["en", "es"])
        #expect(query.contains(.init(name: "mip_opt_out", value: "true")))
        #expect(query.contains(.init(name: "eot_threshold", value: "0.7")))
        #expect(query.contains(.init(name: "eager_eot_threshold", value: "0.5")))
        #expect(query.contains(.init(name: "eot_timeout_ms", value: "2500")))
        #expect(!request.url.absoluteString.contains("live-token"))
        stream.cancel()
    }

    @Test(arguments: [JSONValue.bool(true), .bool(false), .null]) func sendsOptOutOnlyWhenSet(value: JSONValue) async throws {
        for id in ["flux-general-en", "nova-3"] {
            let sockets = ParitySockets()
            let result = try await flux(sockets, model: id, options: ["mipOptOut": value])
            let endpoint = try #require(await sockets.requests.first?.url)
            let query = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)?.queryItems
            #expect(query?.first { $0.name == "mip_opt_out" }?.value == value.boolValue.map(String.init))
            result.cancel()
        }
    }

    @Test func forwardsLanguageAsOneHintAndWarnsAboutUnsupportedSettings() async throws {
        let multi = ParitySockets()
        let hinted = try await flux(multi, model: "flux-general-multi", options: ["language": "es"])
        let multiURL = try #require(await multi.requests.first?.url.absoluteString)
        #expect(multiURL.contains("language_hint=es"))
        #expect(!multiURL.contains("language=es"))
        hinted.cancel()

        let sockets = ParitySockets()
        let result = try await flux(sockets, model: "flux-general-en", options: ["smartFormat": true, "diarize": false,
            "punctuate": false, "fillerWords": false, "streaming": ["interimResults": true, "languageHints": ["es"]]])
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.last == .text(deepgramCloseTranscription) }
        sockets.socket.serverClose(1005)
        let parts = try await transcriptionParts(result)
        guard let first = parts.first, case let .streamStart(warnings) = first else { Issue.record("Missing start"); return }
        #expect(warnings.compactMap(\.feature) == ["smartFormat", "punctuate", "fillerWords", "streaming.interimResults", "streaming.languageHints"].map { "providerOptions.deepgram." + $0 })
        #expect(warnings[1].message == "Deepgram Flux always applies this and it cannot be turned off.")
        #expect(warnings[2].message == warnings[1].message)
    }

    @Test func mapsTurnMetadataAndFinishesTheOpenTurnOnStatuslessClose() async throws {
        let sockets = ParitySockets()
        let result = try await flux(sockets, model: "flux-general-multi", audio: .chunks([Data(repeating: 0, count: 32000)]), raw: true)
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.last == .text(deepgramCloseTranscription) }
        let connected: JSONValue = ["type": "Connected", "request_id": "request-id", "sequence_id": 0]
        sockets.socket.message(String(decoding: try encodeJSONBody(connected), as: UTF8.self))
        for (event, text) in [("StartOfTurn", "Hola"), ("EagerEndOfTurn", "Hola mundo"), ("TurnResumed", "Hola"), ("EndOfTurn", "Hola mundo")] {
            let wire: JSONValue = ["type": "TurnInfo", "event": .string(event), "turn_index": 0, "transcript": .string(text),
                "audio_window_start": 0, "audio_window_end": 1.5, "end_of_turn_confidence": event == "EndOfTurn" ? 0.9 : 0.1,
                "trigger": "model", "languages": ["es"], "words": [["word": "Hola", "start": 0, "end": 0.4], ["word": "mundo", "start": 0.5, "end": 0.9]]]
            sockets.socket.message(String(decoding: try encodeJSONBody(wire), as: UTF8.self))
        }
        sockets.socket.message(#"{"type":"TurnInfo","event":"Update","turn_index":1,"transcript":"Adiós","audio_window_start":1.5,"audio_window_end":2.1}"#)
        sockets.socket.serverClose(1005)
        let parts = try await transcriptionParts(result)
        #expect(parts.contains { if case let .responseMetadata(metadata) = $0 { metadata.body == connected && metadata.modelID == "flux-general-multi" } else { false } })
        #expect(parts.contains(.raw(connected)))
        #expect(parts.contains(.transcriptFinal(id: nil, text: "Hola mundo", startSecond: 0, endSecond: 1.5,
            providerMetadata: ["deepgram": ["event": "EndOfTurn", "turnIndex": 0, "endOfTurnConfidence": 0.9, "trigger": "model", "languages": ["es"]]])))
        #expect(parts.dropLast().last == .transcriptFinal(id: nil, text: "Adiós", startSecond: 1.5, endSecond: 2.1,
            providerMetadata: ["deepgram": ["event": "Update", "turnIndex": 1]]))
        guard let last = parts.last, case let .finish(done) = last else { Issue.record("Missing finish"); return }
        #expect(done.text == "Hola mundo Adiós")
        #expect(done.language == "es")
        #expect(done.durationInSeconds == 1)
        #expect(done.usage == nil)
        #expect(done.segments == [.init(text: "Hola", startSecond: 0, endSecond: 0.4), .init(text: "mundo", startSecond: 0.5, endSecond: 0.9)])
    }

    @Test(arguments: [("audio/pcm", Data([0, 0])), ("audio/pcmu", Data([0xff])), ("audio/pcma", Data([0xd5]))])
    func sendsEncodingSpecificSilenceBeforeFirstAudio(mediaType: String, silence: Data) async throws {
        let sockets = ParitySockets()
        let audio = AIStreamingAudioInput.makeStream()
        let result = try await flux(sockets, audio: audio.input, format: .init(mediaType: mediaType, sampleRate: 8000), interval: 15_000_000)
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.first == .binary(silence) }
        audio.writer.finish()
        try await parityWait { await sockets.socket.sent.last == .text(deepgramCloseTranscription) }
        sockets.socket.serverClose(1005)
        let parts = try await transcriptionParts(result)
        guard let last = parts.last, case let .finish(done) = last else { Issue.record("Missing finish"); return }
        #expect(done.durationInSeconds == 0)
        #expect(done.text.isEmpty)
    }

    @Test func rejectsFluxBatchAndEarlyRemoteClose() async throws {
        let provider = try DeepgramProvider(configuration: .init(apiKey: "test-key"))
        await #expect(throws: AIError.self) {
            _ = try await provider.transcriptionModel("flux-general-en").transcribe(.init(audio: Data([1, 2]), mimeType: "audio/wav"))
        }
        let sockets = ParitySockets()
        let audio = AIStreamingAudioInput.makeStream()
        let result = try await flux(sockets, audio: audio.input)
        sockets.socket.open(); sockets.socket.serverClose(1005)
        await #expect(throws: AIStreamingTranscriptionError.self) { _ = try await transcriptionParts(result) }
        #expect(audio.writer.send(Data([1])) == .terminated)
    }

    @Test func rejectsThePublishedUnsupportedFluxAudioFormatBeforeConnecting() async throws {
        let sockets = ParitySockets()
        await #expect(throws: AIError.self) {
            try await flux(sockets, format: .init(mediaType: "audio/mp3", sampleRate: 16_000))
        }
        #expect(await sockets.requests.isEmpty)
    }

    @Test func keepsACallerSuppliedModelIDOnOneWarningLine() async throws {
        let modelID = "flux-general-en\nAI SDK Warning (deepgram.transcription / flux-general-en): forged\r\u{2028}line"
        let sockets = ParitySockets()
        let result = try await flux(sockets, model: modelID, options: ["language": "en"])
        defer { result.cancel() }
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.last == .text(deepgramCloseTranscription) }
        sockets.socket.serverClose(1005)
        let parts = try await transcriptionParts(result)
        #expect(parts.first == .streamStart(warnings: [
            .init(type: "unsupported", feature: "providerOptions.deepgram.language",
                  message: #"Language hints are only supported by flux-general-multi and were ignored for flux-general-en\nAI SDK Warning (deepgram.transcription / flux-general-en): forged\r\u2028line."#)
        ]))
    }

    @Test(arguments: [false, true])
    func preservesFatalErrorAndAbnormalCloseDiagnostics(_ fromClose: Bool) async throws {
        let sockets = ParitySockets()
        let result = try await flux(sockets)
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.last == .text(deepgramCloseTranscription) }
        if fromClose {
            sockets.socket.serverClose(1011, reason: "server error")
        } else {
            sockets.socket.message(#"{"type":"Error","sequence_id":1,"code":"INVALID_PARAMETER","description":"language_hint is not supported"}"#)
        }
        do { _ = try await transcriptionParts(result); Issue.record("Expected server failure") }
        catch let error as AIStreamingTranscriptionError {
            if fromClose {
                #expect(error.closeMetadata == .init(code: 1011, reason: "server error"))
                #expect(error.message.contains("server error"))
            } else {
                #expect(error.code == "INVALID_PARAMETER")
                #expect(error.message == "language_hint is not supported")
            }
        }
        try await parityWait { await sockets.socket.closes == 1 }
    }

    @Test func stopsSilenceAndClosesWhenAbortCancelsThePendingAudioRead() async throws {
        let sockets = ParitySockets()
        let audio = AIStreamingAudioInput.makeStream()
        let abort = AIAbortController()
        let result = try await flux(sockets, audio: audio.input, interval: 15_000_000, abort: abort.signal)
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.first == .binary(Data([0, 0])) }
        abort.abort(reason: "cancel input")
        await #expect(throws: AIAbortError.self) { _ = try await transcriptionParts(result) }
        try await parityWait { await sockets.socket.closes == 1 }
        let count = await sockets.socket.sent.count
        try await Task.sleep(nanoseconds: 32_000_000)
        #expect(await sockets.socket.sent.count == count)
        #expect(audio.writer.send(Data([1])) == .terminated)
    }

    @Test func propagatesAudioProducerFailureAndCloses() async throws {
        struct ProducerFailure: Error {}
        let sockets = ParitySockets()
        let audio = AsyncThrowingStream<Data, Error>.makeStream()
        let result = try await flux(sockets, audio: .init(audio.stream))
        sockets.socket.open()
        audio.continuation.yield(Data([1, 2]))
        try await parityWait { await sockets.socket.sent.first == .binary(Data([1, 2])) }
        audio.continuation.finish(throwing: ProducerFailure())
        await #expect(throws: ProducerFailure.self) { _ = try await transcriptionParts(result) }
        try await parityWait { await sockets.socket.closes == 1 }
    }

    @Test func prerecordedRedactionsAreRepeatedAndMissingChannelsReturnEmptyResults() async throws {
        let data = Data(#"{"metadata":{"duration":0.5},"results":{"channels":[]}}"#.utf8)
        let transport = RecordingTransport(response: AIHTTPResponse(statusCode: 200, body: data))
        let provider = try DeepgramProvider(configuration: .init(apiKey: "test-key", transport: transport))
        let request = AudioTranscriptionRequest(audio: Data([1, 2]), mimeType: "audio/wav", providerOptions: ["deepgram": ["redact": ["pci", "ssn"], "mipOptOut": true]])
        let result = try await provider.transcriptionModel("nova-3").transcribe(request)
        #expect(result.text == "")
        #expect(result.segments.isEmpty)
        #expect(result.durationInSeconds == 0.5)
        let recorded = try #require(await transport.requests().first)
        let query = URLComponents(url: recorded.url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        #expect(query.filter { $0.name == "redact" }.compactMap(\.value) == ["pci", "ssn"])
        #expect(query.contains(.init(name: "mip_opt_out", value: "true")))
        #expect(recorded.body == Data([1, 2]))
    }
}

private let deepgramCloseTranscription = #"{"type":"CloseStream"}"#

private func flux(_ sockets: ParitySockets, model: String = "flux-general-en", audio: AIStreamingAudioInput = .chunks([]),
                  format: AIStreamingAudioFormat = .init(mediaType: "audio/pcm", sampleRate: 16000), raw: Bool = false,
                  options: [String: JSONValue] = [:], headers: [String: String] = [:],
                  interval: UInt64 = 30_000_000_000, abort: AIAbortSignal? = nil) async throws -> StreamingTranscriptionResult {
    let http = AIProviderHTTPClient(providerID: "deepgram", headers: ["authorization": "Token test-key"], transport: URLSessionTransport.shared,
        url: { _, path in try requireURL("https://api.deepgram.com" + path) })
    return try await DeepgramStreamingTranscriptionModel(modelID: model, http: http, webSocketTransport: sockets, keepAliveNanoseconds: interval)
        .stream(.init(audio: audio, inputAudioFormat: format, providerOptions: ["deepgram": .object(options)],
                      headers: headers, includeRawChunks: raw, abortSignal: abort))
}

private func transcriptionParts(_ result: StreamingTranscriptionResult) async throws -> [StreamingTranscriptionPart] {
    var parts: [StreamingTranscriptionPart] = []
    for try await part in result.stream { parts.append(part) }
    return parts
}
