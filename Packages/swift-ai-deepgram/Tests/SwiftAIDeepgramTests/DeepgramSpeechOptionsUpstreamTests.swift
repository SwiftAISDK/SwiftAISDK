import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIDeepgram

// deepgram-speech-stream.test.ts.
@Suite struct DeepgramSpeechOptionsUpstreamTests {
    @Test func retainsTheFluxVoiceAndWarnsAboutBatchOnlyOptions() async throws {
        let sockets = ParitySockets()
        let result = try await speech(sockets, modelID: "flux-haley-en", request: .init(
            text: "Hello", voice: "kit", instructions: "Speak slowly.",
            providerOptions: ["deepgram": ["encoding": "mp3", "bitRate": 48_000]]
        ))
        defer { result.cancel() }
        let handshake = try #require(await sockets.requests.first)
        let query = try #require(URLComponents(url: handshake.url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(query.contains(.init(name: "model", value: "flux-haley-en")))
        #expect(query.contains(.init(name: "encoding", value: "linear16")))
        #expect(!query.contains { $0.name == "bit_rate" })
        sockets.socket.open()
        sockets.socket.message(#"{"type":"SessionMetadata","total_billable_character_count":0}"#)
        let parts = try await speechParts(result)
        guard case let .streamStart(warnings) = parts.first else { Issue.record("Missing stream start"); return }
        #expect(warnings.compactMap(\.feature) == ["voice", "providerOptions.deepgram.encoding", "providerOptions.deepgram.bitRate", "instructions"])
    }

    @Test(arguments: ["aura-2-agustina-es", "aura-2-ama-ja", "aura-zeus-en"])
    func streamsTheDocumentedAuraVoiceID(_ modelID: String) async throws {
        let sockets = ParitySockets()
        let result = try await speech(sockets, modelID: modelID, request: .init(text: "Hola"))
        defer { result.cancel() }
        let handshake = try #require(await sockets.requests.first)
        #expect(handshake.url.path == "/v1/speak")
        let query = try #require(URLComponents(url: handshake.url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(query.contains(.init(name: "model", value: modelID)))
    }

    @Test(arguments: [
        ("AURA-2-THALIA-EN", nil as String?, nil as String?, "AURA-2-THALIA-EN"),
        ("aura-2-thalia-EN", nil, nil, "aura-2-thalia-EN"),
        ("aura-2", "Thalia", nil, "aura-2-Thalia-en"),
        ("aura-2-thalia-eng", nil, nil, "aura-2-thalia-eng"),
        ("aura-2-thalia-en-us", nil, nil, "aura-2-thalia-en-us"),
        ("aura-2", "thalia", "en-US", "aura-2-thalia-en-US"),
        ("aura-2-thalia-en?x=1", nil, nil, "aura-2-thalia-en?x=1"),
        ("x-aura-2-thalia-en", nil, nil, "x-aura-2-thalia-en")
    ])
    func validatesTheCompleteAuraVoiceID(_ modelID: String, _ voice: String?, _ language: String?, _ dialed: String) async throws {
        let sockets = ParitySockets()
        do {
            _ = try await speech(sockets, modelID: modelID, request: .init(text: "Hello", voice: voice, language: language))
            Issue.record("Expected invalid Aura voice")
        } catch let AIError.invalidArgument(argument, message) {
            #expect(argument == "modelID")
            #expect(message.contains("\"\(dialed)\" is not one"))
        }
        #expect(await sockets.requests.isEmpty)
    }

    @Test(arguments: [
        #"{"type":"Mystery"}"#,
        #"{"type":"SessionMetadata","total_billable_character_count":99}"#
    ])
    func auraIgnoresUnknownAndFluxOnlyMessages(_ message: String) async throws {
        let sockets = ParitySockets()
        let result = try await speech(sockets, modelID: "aura-2", request: .init(text: "Hello.", voice: "thalia"))
        defer { result.cancel() }
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.count == 2 }
        sockets.socket.message(message)
        sockets.socket.message(#"{"type":"Cleared","sequence_id":0}"#)
        sockets.socket.audio(Data([1, 2]))
        sockets.socket.message(#"{"type":"Flushed","sequence_id":0}"#)
        try await parityWait { await sockets.socket.sent.count == 3 }
        sockets.socket.serverClose()
        let parts = try await speechParts(result)
        #expect(!parts.contains { if case .error = $0 { return true }; return false })
        let audio = parts.compactMap { part -> Data? in
            if case let .audio(_, bytes, _, _) = part { return bytes }
            return nil
        }
        #expect(audio == [Data([1, 2])])
        guard case let .finish(usage, metadata) = parts.last else { Issue.record("Missing finish"); return }
        #expect(usage == ["inputCharacters": 6])
        #expect(metadata == ["deepgram": [:]])
    }

    @Test func auraSurfacesAnAbnormalSocketCloseAfterFlushing() async throws {
        let sockets = ParitySockets()
        let result = try await speech(sockets, modelID: "aura-2", request: .init(text: "Hello", voice: "thalia"))
        defer { result.cancel() }
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.count == 2 }
        sockets.socket.message(#"{"type":"Flushed","sequence_id":0}"#)
        try await parityWait { await sockets.socket.sent.count == 3 }
        sockets.socket.serverClose(1011, reason: "server error")
        do {
            _ = try await speechParts(result)
            Issue.record("Expected an abnormal WebSocket closure")
        } catch let error as AIStreamingSpeechError {
            #expect(error.message.contains("closed before completion (1011): server error"))
        }
    }

    @Test(arguments: [
        ("flux", "haley" as String?, nil as String?, "Hello there.", "flux-haley-en"),
        ("flux", "carmen", "es", "Hola desde Deepgram!", "flux-carmen-es"),
        ("flux-kit-en", nil, nil, "Hello there.", "flux-kit-en")
    ])
    func fluxBatchDialsTheExpectedVoiceAndPreservesUsage(
        _ modelID: String, _ voice: String?, _ language: String?, _ text: String, _ dialed: String
    ) async throws {
        let audio = Data(repeating: 0, count: 100)
        let transport = RecordingTransport(response: AIHTTPResponse(
            statusCode: 200, headers: [
                "content-type": "audio/mpeg", "dg-char-count": "12", "dg-model-name": "haley", "dg-request-id": "request-id"
            ], body: audio
        ))
        let provider = try DeepgramProvider(configuration: .init(apiKey: "test-key", transport: transport))
        let result = try await provider.speechModel(modelID).speak(.init(text: text, voice: voice, language: language))
        let request = try #require(await transport.requests().first)
        let query = try #require(URLComponents(url: request.url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(request.url.path == "/v2/speak")
        #expect(Set(query) == [.init(name: "model", value: dialed), .init(name: "encoding", value: "mp3")])
        #expect(try decodeJSONBody(try #require(request.body)) == ["text": .string(text)])
        #expect(result.audio == audio)
        #expect(result.warnings.isEmpty)
        #expect(result.usage == ["characters": 12])
        #expect(result.providerMetadata == ["deepgram": ["modelName": "haley", "charCount": 12, "requestId": "request-id"]])
    }

    @Test func fluxBatchRequiresAVoiceAndAcceptsItsOwnOutputOptions() async throws {
        let transport = RecordingTransport(response: AIHTTPResponse(statusCode: 200, body: Data(repeating: 0, count: 100)))
        let provider = try DeepgramProvider(configuration: .init(apiKey: "test-key", transport: transport))
        let flux = try provider.speechModel("flux")
        await #expect(throws: AIError.self) { try await flux.speak(.init(text: "Hello there.")) }
        #expect((await transport.requests()).isEmpty)
        let mp3 = try await flux.speak(.init(
            text: "Hello there.", voice: "haley", speed: 1.25,
            providerOptions: ["deepgram": ["expressivity": -1, "encoding": "mp3", "bitRate": 24_000]]
        ))
        let wav = try await flux.speak(.init(text: "Hello there.", voice: "haley", format: "linear16_44100"))
        #expect(mp3.warnings.isEmpty)
        #expect(wav.warnings.isEmpty)
        let requests = await transport.requests()
        try #require(requests.count == 2)
        let mp3Query = try #require(URLComponents(url: requests[0].url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(Set(mp3Query) == [
            .init(name: "model", value: "flux-haley-en"), .init(name: "encoding", value: "mp3"),
            .init(name: "bit_rate", value: "24000"), .init(name: "speed", value: "1.25"), .init(name: "expressivity", value: "-1")
        ])
        let wavQuery = try #require(URLComponents(url: requests[1].url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(wavQuery.contains(.init(name: "sample_rate", value: "44100")))
    }
}
