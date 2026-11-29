import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIAzure

@Test(arguments: ["whisper-1", "gpt-4o-transcribe", "gpt-4o-mini-transcribe"])
func azureOpenAIUsesRealtimeTranscriptionForOpenAIModels(_ modelID: String) async throws {
    let socket = RealtimeTestWebSocketTransport()
    let provider = try AzureOpenAIProvider(
        resourceName: "sample", configuration: .init(apiKey: "test-api-key"),
        audioSettings: .init(webSocketTransport: socket)
    )
    let parts = try await azureOpenAIRealtimeTranscription(provider: provider, modelID: modelID, socket: socket)
    let request = try #require(socket.requests().first)
    #expect(request.url.absoluteString == "wss://sample.openai.azure.com/openai/v1/realtime?api-version=v1&intent=transcription")
    #expect(request.headers["api-key"] == "test-api-key")
    #expect(parts.contains(.transcriptFinal(id: "item-1", text: "Hello")))
}

@Test func azureOpenAIRealtimeTranscriptionUsesFreshEntraToken() async throws {
    let socket = RealtimeTestWebSocketTransport()
    let provider = try AzureOpenAIProvider(
        resourceName: "sample", tokenProvider: { "test-entra-token" }, configuration: .init(),
        audioSettings: .init(webSocketTransport: socket)
    )
    let parts = try await azureOpenAIRealtimeTranscription(provider: provider, modelID: "gpt-4o-transcribe", socket: socket)
    let request = try #require(socket.requests().first)
    #expect(request.headers["authorization"] == "Bearer test-entra-token")
    #expect(request.headers["api-key"] == nil)
    #expect(parts.contains(.transcriptFinal(id: "item-1", text: "Hello")))
}

private func azureOpenAIRealtimeTranscription(
    provider: AzureOpenAIProvider, modelID: String, socket: RealtimeTestWebSocketTransport
) async throws -> [StreamingTranscriptionPart] {
    let audio = AIStreamingAudioInput.makeStream()
    audio.writer.send(Data([1, 2, 3]))
    audio.writer.finish()
    let result = try await provider.streamingTranscriptionModel(modelID).stream(.init(
        audio: audio.input, inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 24_000)
    ))
    let collector = Task {
        var parts: [StreamingTranscriptionPart] = []
        for try await part in result.stream { parts.append(part) }
        return parts
    }
    socket.connection.open()
    #expect(await realtimeWait { !socket.connection.sentMessages().isEmpty })
    let update = try socket.connection.sentJSONMessages().first
    #expect(update?["session"]?["audio"]?["input"]?["transcription"]?["model"] == .string(modelID))
    socket.connection.sendJSON([
        "type": "conversation.item.input_audio_transcription.completed", "item_id": "item-1", "transcript": "Hello"
    ])
    return try await collector.value
}
