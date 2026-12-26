import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
@testable import SwiftAIOpenAI

// openai-transcription-model.test.ts, @ai-sdk/openai@4.0.144.
@Test(arguments: [("gpt-live-transcribe", true, true), ("gpt-transcribe", true, true),
                  ("whisper-1", false, true), ("gpt-4o-transcribe", false, true),
                  ("gpt-4o-mini-transcribe", false, true), ("gpt-realtime-whisper", false, false)])
func openAIStreamingTranscriptionHintCapabilities(_ modelID: String, _ keywords: Bool, _ prompt: Bool) throws {
    let capabilities = try #require(openaiModelCapabilities(modelID)?.endpoints["transcription"]?.capabilities)
    #expect(capabilities["streamingKeywords"] == .bool(keywords))
    #expect(capabilities["streamingPrompt"] == .bool(prompt))
}

@Test(arguments: ["whisper-1", "gpt-4o-transcribe", "gpt-4o-mini-transcribe"])
func openAIReleasedRealtimeTranscriptionModels(_ modelID: String) async throws {
    let transport = RealtimeTestWebSocketTransport()
    let provider = try OpenAIProvider(configuration: .init(apiKey: "test-api-key", webSocketTransport: transport))
    let audio = AIStreamingAudioInput.makeStream()
    audio.writer.send(Data([1, 2, 3]))
    audio.writer.finish()
    let result = try await provider.streamingTranscriptionModel(modelID).stream(.init(
        audio: audio.input, inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 24_000),
        providerOptions: ["openai": ["keywords": ["AC-42"], "prompt": "A customer support call."]]
    ))
    let collector = Task {
        var parts: [StreamingTranscriptionPart] = []
        for try await part in result.stream { parts.append(part) }
        return parts
    }
    #expect(transport.requests().first?.url.absoluteString == "wss://api.openai.com/v1/realtime?intent=transcription")
    transport.connection.open()
    let didSend = await realtimeWait { !transport.connection.sentMessages().isEmpty }
    #expect(didSend)
    let update = try transport.connection.sentJSONMessages().first
    #expect(update == [
        "type": "session.update",
        "session": [
            "type": "transcription",
            "audio": ["input": [
                "format": ["type": "audio/pcm", "rate": 24_000],
                "transcription": ["model": .string(modelID), "prompt": "A customer support call."],
                "turn_detection": .null
            ]]
        ]
    ])
    transport.connection.sendJSON([
        "type": "conversation.item.input_audio_transcription.completed", "item_id": "item-1", "transcript": "Hello"
    ])
    let parts = try await collector.value
    #expect(parts.first == .streamStart(warnings: [.init(type: "unsupported", feature: "providerOptions.openai.keywords",
        message: "OpenAI streaming transcription with \(modelID) does not support keywords.")]))
    #expect(parts.contains(.transcriptFinal(id: "item-1", text: "Hello")))
}

@Test func openAIWhisperStreamingOmitsUnsupportedHints() async throws {
    let socket = RealtimeTestWebSocketTransport()
    let provider = try OpenAIProvider(configuration: .init(apiKey: "test-api-key", webSocketTransport: socket))
    let result = try await provider.streamingTranscriptionModel("gpt-realtime-whisper").stream(.init(
        audio: .chunks([Data([1, 2, 3])]), inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 24000),
        providerOptions: ["openai": ["languages": ["en"], "keywords": ["AC-42"], "prompt": "A customer support call.", "temperature": 0.5]]
    ))
    socket.connection.open()
    #expect(await realtimeWait { !socket.connection.sentMessages().isEmpty })
    let update = try #require(socket.connection.sentJSONMessages().first)
    #expect(update["session"]?["audio"]?["input"]?["transcription"] == ["model": "gpt-realtime-whisper"])
    socket.connection.sendJSON(["type": "conversation.item.input_audio_transcription.completed", "item_id": "item-1", "transcript": "Hello"])
    let warnings = ["languages", "keywords", "prompt", "temperature"].map {
        AIWarning(type: "unsupported", feature: "providerOptions.openai.\($0)",
                  message: "OpenAI streaming transcription with gpt-realtime-whisper does not support \($0).")
    }
    var parts: [StreamingTranscriptionPart] = []
    for try await part in result.stream { parts.append(part) }
    #expect(parts.first == .streamStart(warnings: warnings))
    #expect(parts.contains(.transcriptFinal(id: "item-1", text: "Hello")))
}

@Test func openAIReleasedDiarizedTranscriptionRejectsStreaming() async throws {
    let transport = RealtimeTestWebSocketTransport()
    let provider = try OpenAIProvider(configuration: .init(apiKey: "test-api-key", webSocketTransport: transport))
    let audio = AIStreamingAudioInput.makeStream()
    audio.writer.finish()
    await #expect(throws: AIError.invalidArgument(
        argument: "modelID", message: "Streaming transcription is not supported with gpt-4o-transcribe-diarize."
    )) {
        _ = try await provider.streamingTranscriptionModel("gpt-4o-transcribe-diarize").stream(.init(
            audio: audio.input, inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 24_000)
        ))
    }
    #expect(transport.requests().isEmpty)
}

// openai-responses-language-model.test.ts, @ai-sdk/openai@4.0.125.
@Test func openAIReleasedResponsesParsesCompletedEventLargerThan64MiB() async throws {
    let provider = try OpenAIProvider(configuration: .init(apiKey: "APIKEY", transport: OpenAIReleasedLargeResponseTransport()))
    let model = provider.responses("gpt-5.4")
    var finishes: [TokenUsage?] = []
    for try await part in model.stream(.init(messages: [.user("Hello")])) {
        if case .error = part { Issue.record("Unexpected Responses stream error") }
        if case let .finishMetadata(reason, usage, _) = part {
            #expect(reason == "stop")
            finishes.append(usage)
        }
    }
    #expect(finishes.count == 1)
    let usage = try #require(finishes.first ?? nil)
    #expect(usage.inputTokens == 10)
    #expect(usage.outputTokens == 20)
}

private struct OpenAIReleasedLargeResponseTransport: AIStreamingTransport {
    func send(_ request: AIHTTPRequest) async throws -> AIHTTPResponse {
        throw AIError.invalidResponse(provider: "openai", message: "Expected a streaming request")
    }

    func stream(_ request: AIHTTPRequest) async throws -> AIHTTPStreamResponse {
        let chunk = Data(repeating: 65, count: 1_024 * 1_024)
        let prefix = #"data: {"type":"response.completed","response":{"id":"resp_1","created_at":1741269019,"model":"gpt-5.4","service_tier":"default","usage":{"input_tokens":10,"input_tokens_details":{"cached_tokens":0},"output_tokens":20,"output_tokens_details":{"reasoning_tokens":0}},"output":[{"type":"image_generation_call","id":"ig_1","status":"completed","result":""#
        let suffix = "\"}]}}\n\n"
        return AIHTTPStreamResponse(
            statusCode: 200, headers: ["content-type": "text/event-stream"],
            body: AsyncThrowingStream { continuation in
                continuation.yield(Data(prefix.utf8))
                for _ in 0..<65 { continuation.yield(chunk) }
                continuation.yield(Data(suffix.utf8))
                continuation.finish()
            }
        )
    }
}
