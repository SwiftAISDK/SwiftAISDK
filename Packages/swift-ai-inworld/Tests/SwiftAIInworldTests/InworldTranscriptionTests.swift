import Foundation
import SwiftAIInworld
import SwiftAIProvider
import SwiftAITransport
import Testing

private let audio = Data([0, 1, 2, 3, 4])
private let text = "Hello from the AISDK. This is a transcription test."

@Test func inworldTranscriptionWireFormat() async throws {
    let http = try InworldTransport("stt-word-timestamps")
    let model = http.provider().transcription()
    let expected: JSONValue = [
        "transcribeConfig": ["modelId": "inworld/inworld-stt-1", "audioEncoding": "AUTO_DETECT", "includeWordTimestamps": true],
        "audioData": ["content": "AAECAwQ="]
    ]
    for type in ["audio/mpeg", "audio/wav", "audio/pcm"] {
        for data in [audio, try #require(Data(base64Encoded: "AAECAwQ="))] {
            _ = try await model.transcribe(.init(audio: data, mimeType: type, headers: ["X-Custom-Request": "request-value"]))
            checkHeaders(try await http.last(), url: "https://api.inworld.ai/stt/v1/transcribe")
            #expect(try await http.body() == expected)
        }
    }
    let custom = http.provider(base: "https://custom.inworld.example/").transcription()
    _ = try await custom.transcribe(.init(audio: audio, mimeType: "audio/mpeg",
        providerOptions: ["inworld": ["audioEncoding": "MP3"]], headers: ["X-Custom-Request": "request-value"]))
    checkHeaders(try await http.last(), url: "https://custom.inworld.example/stt/v1/transcribe")
    #expect(try await http.body()["transcribeConfig"]?["audioEncoding"] == "MP3")
}

@Test func inworldTranscriptionAllOptions() async throws {
    let http = try InworldTransport("stt-no-word-timestamps")
    let profile: JSONValue = [
        "enableVoiceProfile": true, "topN": 5, "allowedLabels": [
            "age": ["adult"], "gender": ["female", "male"], "emotion": ["happy", "neutral"],
            "vocalStyle": ["conversational"], "accent": ["en-US"]
        ]
    ]
    _ = try await http.provider().transcription().transcribe(.init(audio: audio, providerOptions: [
        "inworld": [
            "audioEncoding": "LINEAR16", "language": "en-US", "sampleRate": 16000, "numberOfChannels": 1,
            "prompts": ["Inworld", "Kubernetes"], "includeWordTimestamps": false, "voiceProfile": profile
        ]
    ]))
    let expected: JSONValue = [
        "transcribeConfig": [
            "modelId": "inworld/inworld-stt-1", "audioEncoding": "LINEAR16", "language": "en-US",
            "sampleRateHertz": 16000, "numberOfChannels": 1, "prompts": ["Inworld", "Kubernetes"],
            "includeWordTimestamps": false, "voiceProfileConfig": profile
        ],
        "audioData": ["content": "AAECAwQ="]
    ]
    #expect(try await http.body() == expected)
}

@Test func inworldTranscriptionResults() async throws {
    let words: [(String, Double, Double)] = [
        ("Hello", 0, 0.33), ("from", 0.33, 0.53), ("the", 0.53, 0.63), ("AISDK", 0.63, 1.37),
        ("This", 1.82, 2.06), ("is", 2.06, 2.18), ("a", 2.18, 2.22), ("transcription", 2.22, 2.95), ("test", 2.95, 3.43)
    ]
    let cases: [(String, JSONValue, Bool)] = [
        ("stt-word-timestamps", [:], true), ("stt-no-word-timestamps", ["includeWordTimestamps": false], false),
        ("stt-voice-profile", ["voiceProfile": ["enableVoiceProfile": true, "topN": 2]], true),
        ("stt-silence", [:], false)
    ]
    for (name, options, timed) in cases {
        let http = try InworldTransport(name, id: "req-456")
        let raw = try http.response.jsonValue()
        let result = try await http.provider().transcription().transcribe(.init(
            audio: audio, mimeType: name == "stt-word-timestamps" ? "audio/mpeg" : "audio/wav",
            providerOptions: ["inworld": options]
        ))
        let seconds = name == "stt-silence" ? 1.0 : 3.447
        #expect(result.text == (name == "stt-silence" ? "" : text))
        #expect(result.language == nil)
        #expect(result.durationInSeconds == seconds)
        #expect(result.usage == ["seconds": .number(seconds)])
        #expect(result.warnings.isEmpty)
        #expect(result.segments == (timed ? words.map { .init(text: $0.0, startSecond: $0.1, endSecond: $0.2) } : []))
        if name == "stt-voice-profile" {
            let profile = try #require(raw["transcription"]?["voiceProfile"])
            #expect(result.providerMetadata == ["inworld": ["voiceProfile": profile]])
        } else { #expect(result.providerMetadata.isEmpty) }
        #expect(result.responseMetadata == AIResponseMetadata(
            timestamp: inworldDate, modelID: "inworld/inworld-stt-1", headers: ["x-request-id": "req-456"], body: raw))
    }
}

@Test func inworldNullUsageAndMissingTranscription() async throws {
    let cases: [JSONValue] = [
        ["transcription": ["transcript": "Hello, world!", "isFinal": true, "wordTimestamps": []], "usage": .null], [:]
    ]
    for raw in cases {
        let http = try InworldTransport(json: raw)
        let result = try await http.provider().transcription().transcribe(.init(audio: audio))
        #expect(result.text == (raw["transcription"] == nil ? "" : "Hello, world!"))
        #expect(result.segments.isEmpty)
        #expect(result.durationInSeconds == nil)
        #expect(result.usage == nil)
        #expect(result.language == nil)
        #expect(result.providerMetadata.isEmpty)
        #expect(result.responseMetadata.modelID == "inworld/inworld-stt-1")
    }
}
