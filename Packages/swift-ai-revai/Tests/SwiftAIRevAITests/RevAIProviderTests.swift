@testable import SwiftAIRevAI
@testable import SwiftAI
@testable import SwiftAIProvider
@testable import SwiftAIProviderUtilities
@testable import SwiftAITransport
import Foundation
import Testing

@Test func revAITranscriptionSubmitsMultipartJobAndFetchesTranscript() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-123","status":"transcribed","language":"en"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"hello","ts":0,"end_ts":0.4},{"type":"punct","value":" "},{"type":"text","value":"rev","ts":0.5,"end_ts":0.9}]}]}"#)
    ])
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("machine")

    let result = try await model.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8), fileName: "clip.wav", mimeType: "audio/wav", language: "en"))

    #expect(result.text == "hello rev")
    let requests = await transport.requests()
    #expect(requests.count == 2)
    #expect(requests[0].url.absoluteString == "https://api.rev.ai/speechtotext/v1/jobs")
    #expect(requests[0].headers["authorization"] == "Bearer rev-key")
    #expect(requests[0].headers["user-agent"] == "ai-sdk-revai/3.0.99")
    #expect(requests[0].headers["content-type"]?.hasPrefix("multipart/form-data; boundary=SwiftAISDK-") == true)
    let form = String(data: try #require(requests[0].body), encoding: .utf8) ?? ""
    #expect(form.contains("name=\"media\"; filename=\"audio.wav\""))
    #expect(form.contains("name=\"config\""))
    #expect(form.contains("\"transcriber\":\"machine\""))
    #expect(form.contains("\"language\":\"en\""))

    #expect(requests[1].method == "GET")
    #expect(requests[1].url.absoluteString == "https://api.rev.ai/speechtotext/v1/jobs/job-123/transcript")
}

@Test func revAITranscriptionAppendsVersionedUserAgentToCustomHeader() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-123","status":"transcribed","language":"en"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"custom","ts":0,"end_ts":0.5}]}]}"#)
    ])
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "rev-key",
        headers: [
            "User-Agent": "CustomApp/1.0",
            "Custom-Provider-Header": "provider-header-value"
        ],
        transport: transport
    ))
    let model = try provider.transcription("machine")

    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        mimeType: "audio/wav",
        headers: ["Custom-Request-Header": "request-header-value"]
    ))

    let requests = await transport.requests()
    #expect(requests[0].headers["authorization"] == "Bearer rev-key")
    #expect(requests[0].headers["custom-provider-header"] == "provider-header-value")
    #expect(requests[0].headers["Custom-Request-Header"] == "request-header-value")
    #expect(requests[0].headers["user-agent"] == "CustomApp/1.0 ai-sdk-revai/3.0.99")
    #expect(requests[1].headers["user-agent"] == "CustomApp/1.0 ai-sdk-revai/3.0.99")
    #expect(requests[1].headers["custom-provider-header"] == "provider-header-value")
}

@Test func revAITranscriptionMapsNestedExtraBodyOptions() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-123","status":"transcribed","language":"ja"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"nested","ts":0,"end_ts":0.5}]}]}"#)
    ])
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("machine")

    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        fileName: "clip.wav",
        mimeType: "audio/wav",
        extraBody: [
            "revai": .object([
                "metadata": "case-1",
                "language": "ja",
                "verbatim": true,
                "skip_diarization": true,
                "speaker_channels_count": 2,
                "summarization_config": ["model": "standard", "type": "bullets"],
                "translation_config": ["target_languages": [["language": "en"]], "model": "standard"],
                "forced_alignment": true
            ])
        ]
    ))

    let form = String(data: try #require((await transport.requests()).first?.body), encoding: .utf8) ?? ""
    #expect(form.contains("\"transcriber\":\"machine\""))
    #expect(form.contains("\"metadata\":\"case-1\""))
    #expect(form.contains("\"language\":\"ja\""))
    #expect(form.contains("\"verbatim\":true"))
    #expect(form.contains("\"skip_diarization\":true"))
    #expect(form.contains("\"speaker_channels_count\":2"))
    #expect(form.contains("\"summarization_config\""))
    #expect(form.contains("\"translation_config\""))
    #expect(form.contains("\"forced_alignment\":true"))
    #expect(!form.contains("\"revai\""))
}

@Test func revAITranscriptionMapsProviderOptionsNamespaceAndOverridesExtraBody() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-123","status":"transcribed","language":"ja"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"provider","ts":0,"end_ts":0.5}]}]}"#)
    ])
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("machine")

    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        fileName: "clip.wav",
        mimeType: "audio/wav",
        providerOptions: [
            "revai": .object([
                "metadata": "provider-case",
                "notification_config": [
                    "url": "https://example.com/rev",
                    "auth_headers": ["Authorization": "Bearer hook"]
                ],
                "delete_after_seconds": 60,
                "verbatim": true,
                "rush": true,
                "test_mode": true,
                "segments_to_transcribe": [["start": 0, "end": 3.5]],
                "speaker_names": [["display_name": "Oz"]],
                "skip_diarization": true,
                "skip_postprocessing": true,
                "skip_punctuation": true,
                "remove_disfluencies": true,
                "remove_atmospherics": true,
                "filter_profanity": true,
                "speaker_channels_count": 2,
                "speakers_count": 3,
                "diarization_type": "premium",
                "custom_vocabulary_id": "vocab-1",
                "custom_vocabularies": [["phrases": ["ProviderPhrase"]]],
                "strict_custom_vocabulary": true,
                "summarization_config": ["model": "premium", "type": "bullets", "prompt": "short"],
                "translation_config": ["target_languages": [["language": "en"]], "model": "premium"],
                "language": "ja",
                "forced_alignment": true,
                "unsupportedProperty": "drop-me"
            ]),
            "openai": .object(["timestampGranularities": ["word"]])
        ],
        extraBody: [
            "revai": .object([
                "metadata": "extra-case",
                "language": "en",
                "rush": false
            ])
        ]
    ))

    let form = String(data: try #require((await transport.requests()).first?.body), encoding: .utf8) ?? ""
    #expect(form.contains("\"transcriber\":\"machine\""))
    #expect(form.contains("\"metadata\":\"provider-case\""))
    #expect(form.contains("\"language\":\"ja\""))
    #expect(form.contains("\"notification_config\""))
    #expect(form.contains("\"delete_after_seconds\":60"))
    #expect(form.contains("\"verbatim\":true"))
    #expect(form.contains("\"rush\":true"))
    #expect(form.contains("\"test_mode\":true"))
    #expect(form.contains("\"segments_to_transcribe\""))
    #expect(form.contains("\"speaker_names\""))
    #expect(form.contains("\"skip_diarization\":true"))
    #expect(form.contains("\"skip_postprocessing\":true"))
    #expect(form.contains("\"skip_punctuation\":true"))
    #expect(form.contains("\"remove_disfluencies\":true"))
    #expect(form.contains("\"remove_atmospherics\":true"))
    #expect(form.contains("\"filter_profanity\":true"))
    #expect(form.contains("\"speaker_channels_count\":2"))
    #expect(form.contains("\"speakers_count\":3"))
    #expect(form.contains("\"diarization_type\":\"premium\""))
    #expect(form.contains("\"custom_vocabulary_id\":\"vocab-1\""))
    #expect(form.contains("\"custom_vocabularies\""))
    #expect(!form.contains("ProviderPhrase"))
    #expect(form.contains("\"strict_custom_vocabulary\":true"))
    #expect(form.contains("\"summarization_config\""))
    #expect(form.contains("\"translation_config\""))
    #expect(form.contains("\"forced_alignment\":true"))
    #expect(!form.contains("\"revai\""))
    #expect(!form.contains("\"openai\""))
    #expect(!form.contains("\"unsupportedProperty\""))
    #expect(!form.contains("drop-me"))
    #expect(!form.contains("extra-case"))
    #expect(!form.contains("\"rush\":false"))
}

@Test func revAITranscriptionTreatsNullProviderOptionsNamespaceAsNoop() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-123","status":"transcribed","language":"ja"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"null namespace","ts":0,"end_ts":0.5}]}]}"#)
    ])
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("machine")

    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        fileName: "clip.wav",
        mimeType: "audio/wav",
        providerOptions: ["revai": .null],
        extraBody: [
            "revai": .object([
                "metadata": "extra-case",
                "language": "ja",
                "rush": true
            ])
        ]
    ))

    let form = String(data: try #require((await transport.requests()).first?.body), encoding: .utf8) ?? ""
    #expect(form.contains("\"metadata\":\"extra-case\""))
    #expect(form.contains("\"language\":\"ja\""))
    #expect(form.contains("\"rush\":true"))
    #expect(!form.contains("\"test_mode\":false"))
    #expect(!form.contains("\"forced_alignment\":false"))
}

@Test func revAITranscriptionAppliesUpstreamProviderOptionDefaults() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-123","status":"transcribed","language":"en"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"defaults","ts":0,"end_ts":0.5}]}]}"#),
        jsonResponse(#"{"id":"job-456","status":"transcribed","language":"en"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"nested","ts":0,"end_ts":0.5}]}]}"#)
    ])
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("fusion")

    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        fileName: "caller-name.mp3",
        mimeType: "audio/mpeg",
        providerOptions: ["revai": .object([:])],
        extraBody: [
            "revai": .object([
                "language": "ja",
                "rush": true,
                "forced_alignment": true
            ])
        ]
    ))

    var form = String(data: try #require((await transport.requests()).first?.body), encoding: .utf8) ?? ""
    #expect(form.contains("name=\"media\"; filename=\"audio.mp3\""))
    #expect(form.contains("\"transcriber\":\"fusion\""))
    #expect(form.contains("\"rush\":false"))
    #expect(form.contains("\"test_mode\":false"))
    #expect(form.contains("\"skip_diarization\":false"))
    #expect(form.contains("\"skip_postprocessing\":false"))
    #expect(form.contains("\"skip_punctuation\":false"))
    #expect(form.contains("\"remove_disfluencies\":false"))
    #expect(form.contains("\"remove_atmospherics\":false"))
    #expect(form.contains("\"filter_profanity\":false"))
    #expect(form.contains("\"diarization_type\":\"standard\""))
    #expect(form.contains("\"language\":\"en\""))
    #expect(form.contains("\"forced_alignment\":false"))
    #expect(!form.contains("\"language\":\"ja\""))
    #expect(!form.contains("\"rush\":true"))

    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        mimeType: "audio/wav",
        providerOptions: [
            "revai": .object([
                "rush": .null,
                "summarization_config": [
                    "prompt": "short"
                ],
                "translation_config": [
                    "target_languages": [["language": "de"]]
                ]
            ])
        ]
    ))

    form = String(data: try #require((await transport.requests())[2].body), encoding: .utf8) ?? ""
    #expect(!form.contains("\"rush\""))
    #expect(form.contains("\"summarization_config\""))
    #expect(form.contains("\"model\":\"standard\""))
    #expect(form.contains("\"type\":\"paragraph\""))
    #expect(form.contains("\"prompt\":\"short\""))
    #expect(form.contains("\"translation_config\""))
    #expect(form.contains("\"target_languages\""))
    #expect(form.contains("\"language\":\"de\""))
}

@Test func revAITranscriptionKeepsSubmissionLanguageAndZeroDurationLikeUpstream() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-123","status":"in_progress","language":"en"}"#),
        jsonResponse(#"{"id":"job-123","status":"transcribed"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"punct","value":"."}]}]}"#)
    ])
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("machine")

    let result = try await model.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8), mimeType: "audio/wav"))

    #expect(result.text == ".")
    #expect(result.segments.isEmpty)
    #expect(result.language == "en")
    #expect(result.durationInSeconds == 0)
    let requests = await transport.requests()
    #expect(requests.map(\.url.path) == [
        "/speechtotext/v1/jobs",
        "/speechtotext/v1/jobs/job-123",
        "/speechtotext/v1/jobs/job-123/transcript"
    ])
}

@Test func revAITranscriptionProviderOptionsRejectInvalidSchemaFields() async throws {
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: RecordingTransport(response: jsonResponse(#"{}"#))))
    let model = try provider.transcriptionModel("machine")

    await #expect(throws: AIError.invalidArgument(argument: "providerOptions.revai", message: "Rev.ai provider options must be an object.")) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .string("invalid")]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["metadata": .number(1)])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["notification_config": .object(["auth_headers": .object(["Authorization": .string("Bearer hook")])])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["notification_config": .object(["url": .string("https://example.com"), "auth_headers": .object(["Authorization": .number(1)])])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["delete_after_seconds": .string("60")])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["verbatim": .null])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["rush": .string("true")])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["segments_to_transcribe": .array([.object(["start": .number(0)])])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["speaker_names": .array([.object(["display_name": .number(1)])])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["diarization_type": .string("basic")])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["custom_vocabularies": .null])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["custom_vocabularies": .array([.string("invalid")])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["strict_custom_vocabulary": .null])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["summarization_config": .object(["model": .string("fast")])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["summarization_config": .object(["prompt": .number(1)])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["translation_config": .object(["model": .string("standard")])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["translation_config": .object(["target_languages": .array([.object(["language": .string("xx")])])])])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["language": .number(1)])]
        ))
    }

    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            providerOptions: ["revai": .object(["forced_alignment": .string("true")])]
        ))
    }
}

@Test func revAITranscriptionRejectsInvalidJobResponseShapeLikeUpstreamSchema() async throws {
    let transport = RecordingTransport(response: jsonResponse(#"{"id":"job-123","status":1}"#))
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("machine")

    await #expect(throws: AIError.invalidResponse(provider: "revai.transcription", message: "Rev.ai job response is invalid.")) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            fileName: "clip.wav",
            mimeType: "audio/wav"
        ))
    }
}

@Test func revAITranscriptionRejectsInvalidTranscriptResponseShapeLikeUpstreamSchema() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-123","status":"transcribed","language":"en"}"#),
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":1,"ts":0,"end_ts":1}]}]}"#)
    ])
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("machine")

    await #expect(throws: AIError.invalidResponse(provider: "revai.transcription", message: "Rev.ai transcription response is invalid.")) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            fileName: "clip.wav",
            mimeType: "audio/wav"
        ))
    }
}

@Test func revAITranscriptionUsesUpstreamHTTPErrorMessageSchema() async throws {
    let submitProvider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "rev-key",
        transport: RecordingTransport(response: AIHTTPResponse(
            statusCode: 401,
            headers: ["content-type": "application/json", "x-revai": "submit"],
            body: Data(#"{"error":{"message":"submit unauthorized","code":401}}"#.utf8)
        ))
    ))
    let submitModel = try submitProvider.transcriptionModel("machine")

    await #expect(throws: AIError.apiCall(
        provider: "revai.transcription",
        statusCode: 401,
        body: "submit unauthorized",
        headers: ["content-type": "application/json", "x-revai": "submit"]
    )) {
        _ = try await submitModel.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8), mimeType: "audio/wav"))
    }

    let pollProvider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "rev-key",
        transport: RecordingTransport(responses: [
            jsonResponse(#"{"id":"job-123","status":"in_progress","language":"en"}"#),
            AIHTTPResponse(
                statusCode: 500,
                headers: ["content-type": "application/json", "x-revai": "poll"],
                body: Data(#"{"error":{"message":"poll failed","code":500}}"#.utf8)
            )
        ])
    ))
    let pollModel = try pollProvider.transcriptionModel("machine")

    await #expect(throws: AIError.apiCall(
        provider: "revai.transcription",
        statusCode: 500,
        body: "poll failed",
        headers: ["content-type": "application/json", "x-revai": "poll"]
    )) {
        _ = try await pollModel.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8), mimeType: "audio/wav"))
    }

    let transcriptProvider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "rev-key",
        transport: RecordingTransport(responses: [
            jsonResponse(#"{"id":"job-123","status":"transcribed","language":"en"}"#),
            AIHTTPResponse(
                statusCode: 400,
                headers: ["content-type": "application/json", "x-revai": "transcript"],
                body: Data(#"{"error":{"message":"transcript failed","code":400}}"#.utf8)
            )
        ])
    ))
    let transcriptModel = try transcriptProvider.transcriptionModel("machine")

    await #expect(throws: AIError.apiCall(
        provider: "revai.transcription",
        statusCode: 400,
        body: "transcript failed",
        headers: ["content-type": "application/json", "x-revai": "transcript"]
    )) {
        _ = try await transcriptModel.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8), mimeType: "audio/wav"))
    }
}

@Test func revAITranscriptionUsesUpstreamLifecycleMessages() async throws {
    let submitProvider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "rev-key",
        transport: RecordingTransport(response: jsonResponse(#"{"status":"failed"}"#))
    ))
    let submitModel = try submitProvider.transcriptionModel("machine")

    await #expect(throws: AIError.invalidResponse(provider: "revai.transcription", message: "Failed to submit transcription job to Rev.ai")) {
        _ = try await submitModel.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8), mimeType: "audio/wav"))
    }

    let pollProvider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "rev-key",
        transport: RecordingTransport(responses: [
            jsonResponse(#"{"id":"job-123","status":"in_progress","language":"en"}"#),
            jsonResponse(#"{"id":"job-123","status":"failed","language":"en"}"#)
        ])
    ))
    let pollModel = try pollProvider.transcriptionModel("machine")

    await #expect(throws: AIError.invalidResponse(provider: "revai.transcription", message: "Transcription job failed")) {
        _ = try await pollModel.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8), mimeType: "audio/wav"))
    }
}

@Test func revAITranscriptionThrowsForFailedSubmissionBeforeMissingID() async throws {
    let transport = RecordingTransport(response: jsonResponse(#"{"status":"failed"}"#))
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport))
    let model = try provider.transcriptionModel("machine")

    await #expect(throws: AIError.invalidResponse(provider: "revai.transcription", message: "Failed to submit transcription job to Rev.ai")) {
        _ = try await model.transcribe(AudioTranscriptionRequest(
            audio: Data("audio".utf8),
            fileName: "clip.wav",
            mimeType: "audio/wav"
        ))
    }
}

// MARK: - Upstream packages/revai/src/revai-transcription-model.test.ts (3.0.81)

/// Upstream `src/__fixtures__/*.json` and `src/transcript-test.mp3`, copied verbatim into
/// `Fixtures/` (registered in Porting/map.json).
private func revAIUpstreamFixture(_ name: String, extension fileExtension: String = "json") throws -> Data {
    let url = try #require(
        Bundle.module.url(forResource: name, withExtension: fileExtension, subdirectory: "Fixtures")
            ?? Bundle.module.url(forResource: name, withExtension: fileExtension)
    )
    return try Data(contentsOf: url)
}

private func revAIUpstreamFixtureResponse(_ name: String, headers: [String: String] = [:]) throws -> AIHTTPResponse {
    AIHTTPResponse(statusCode: 200, headers: ["content-type": "application/json"].mergingHeaders(headers), body: try revAIUpstreamFixture(name))
}

/// `const audioData = await readFile('transcript-test.mp3')`.
private func revAIUpstreamAudioData() throws -> Data {
    try revAIUpstreamFixture("transcript-test", extension: "mp3")
}

/// `prepareJsonFixtureResponse(headers)`: submit (in progress), status poll (transcribed), transcript.
private func revAIUpstreamFixtureResponses(headers: [String: String] = [:]) throws -> [AIHTTPResponse] {
    [
        try revAIUpstreamFixtureResponse("revai-job-submit", headers: headers),
        try revAIUpstreamFixtureResponse("revai-job-status", headers: headers),
        try revAIUpstreamFixtureResponse("revai-transcript", headers: headers)
    ]
}

/// Reads a text field from a multipart body that may also carry binary file bytes.
private func revAIMultipartPart(_ body: Data?, name: String) -> String? {
    guard let body else { return nil }
    let marker = Data("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".utf8)
    guard let start = body.range(of: marker)?.upperBound,
          let end = body.range(of: Data("\r\n--".utf8), in: start..<body.endIndex)?.lowerBound else { return nil }
    return String(data: body[start..<end], encoding: .utf8)
}

/// Mirrors the upstream `new RevaiTranscriptionModel('machine', { provider: 'test-provider',
/// url, headers: () => ({}), _internal: { currentDate } })` construction.
private func revAIUpstreamCustomModel(transport: any AITransport, currentDate: @escaping @Sendable () -> Date) -> RevAITranscriptionModel {
    let http = AIProviderHTTPClient(providerID: "test-provider", transport: transport, url: { _, path in
        try requireURL("https://api.rev.ai\(path)")
    })
    return RevAITranscriptionModel(
        modelID: "machine",
        config: RevAIModelConfiguration(http: http, baseURL: "https://api.rev.ai"),
        currentDate: currentDate
    )
}

@Test func revAIUpstreamEncodesJobIDAsSinglePathSegmentInPollAndTranscriptURLs() async throws {
    let jobID = "abc/../../internal"
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"abc/../../internal","created_on":"2026-02-12T23:26:22.276Z","name":"audio.mp3","status":"in_progress","type":"async","language":"en"}"#),
        jsonResponse(#"{"id":"abc/../../internal","created_on":"2026-02-12T23:26:22.276Z","completed_on":"2026-02-12T23:26:26.971Z","name":"audio.mp3","status":"transcribed","duration_seconds":2.51,"type":"async","language":"en"}"#),
        try revAIUpstreamFixtureResponse("revai-transcript")
    ])
    let model = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "test-api-key", transport: transport)).transcription("machine")

    _ = try await model.transcribe(AudioTranscriptionRequest(audio: try revAIUpstreamAudioData(), mimeType: "audio/mp3"))

    let encodedJobID = try #require(jobID.addingPercentEncoding(withAllowedCharacters: .alphanumerics.union(CharacterSet(charactersIn: "-_.!~*'()"))))
    #expect(encodedJobID == "abc%2F..%2F..%2Finternal")
    let requests = await transport.requests()
    #expect(requests[1].url.absoluteString == "https://api.rev.ai/speechtotext/v1/jobs/\(encodedJobID)")
    #expect(requests[2].url.absoluteString == "https://api.rev.ai/speechtotext/v1/jobs/\(encodedJobID)/transcript")
}

@Test func revAIUpstreamPassesTheModel() async throws {
    let transport = RecordingTransport(responses: try revAIUpstreamFixtureResponses())
    let model = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "test-api-key", transport: transport)).transcription("machine")

    _ = try await model.transcribe(AudioTranscriptionRequest(audio: try revAIUpstreamAudioData(), mimeType: "audio/wav"))

    let body = try #require((await transport.requests())[0].body)
    let mediaHeader = Data("Content-Disposition: form-data; name=\"media\"; filename=\"audio.wav\"\r\nContent-Type: audio/wav\r\n\r\n".utf8)
    #expect(body.range(of: mediaHeader + (try revAIUpstreamAudioData())) != nil)
    #expect(revAIMultipartPart(body, name: "config") == #"{"transcriber":"machine"}"#)
}

@Test func revAIUpstreamPassesHeaders() async throws {
    let transport = RecordingTransport(responses: try revAIUpstreamFixtureResponses())
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "test-api-key",
        headers: ["Custom-Provider-Header": "provider-header-value"],
        transport: transport
    ))

    _ = try await provider.transcription("machine").transcribe(AudioTranscriptionRequest(
        audio: try revAIUpstreamAudioData(),
        mimeType: "audio/wav",
        headers: ["Custom-Request-Header": "request-header-value"]
    ))

    let headers = normalizeHeaders((await transport.requests())[0].headers)
    #expect(headers["authorization"] == "Bearer test-api-key")
    #expect(headers["content-type"]?.hasPrefix("multipart/form-data; boundary=") == true)
    #expect(headers["custom-provider-header"] == "provider-header-value")
    #expect(headers["custom-request-header"] == "request-header-value")
    #expect(headers["user-agent"]?.contains("ai-sdk-revai/3.0.99") == true)
}

@Test func revAIUpstreamExtractsTheTranscriptionText() async throws {
    let transport = RecordingTransport(responses: try revAIUpstreamFixtureResponses())
    let model = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "test-api-key", transport: transport)).transcription("machine")

    let result = try await model.transcribe(AudioTranscriptionRequest(audio: try revAIUpstreamAudioData(), mimeType: "audio/wav"))

    #expect(result.text == "Hello from the Sal, A-I-S-D-K.")
}

@Test func revAIUpstreamIncludesResponseDataWithTimestampModelIDAndHeaders() async throws {
    let transcript = try revAIUpstreamFixture("revai-transcript")
    // The upstream test server adds `content-length` itself (596 for its compact re-encoding
    // of the fixture); here the fixture bytes are served verbatim with their own length.
    let transport = RecordingTransport(responses: try revAIUpstreamFixtureResponses(headers: [
        "x-request-id": "test-request-id",
        "x-ratelimit-remaining": "123",
        "content-length": String(transcript.count)
    ]))
    let testDate = Date(timeIntervalSince1970: 0)
    let model = revAIUpstreamCustomModel(transport: transport, currentDate: { testDate })

    let result = try await model.transcribe(AudioTranscriptionRequest(audio: try revAIUpstreamAudioData(), mimeType: "audio/wav"))

    // Upstream snapshot: { body, headers, modelId, timestamp }.
    #expect(result.responseMetadata.body == (try JSONDecoder().decode(JSONValue.self, from: transcript)))
    #expect(result.responseMetadata.headers == [
        "content-length": String(transcript.count),
        "content-type": "application/json",
        "x-ratelimit-remaining": "123",
        "x-request-id": "test-request-id"
    ])
    #expect(result.responseMetadata.modelID == "machine")
    #expect(result.responseMetadata.timestamp == testDate)
    #expect(result.responseMetadata.id == nil)
}

@Test func revAIUpstreamUsesCustomDateProviderForResponseMetadata() async throws {
    let transport = RecordingTransport(responses: try revAIUpstreamFixtureResponses())
    let testDate = Date(timeIntervalSince1970: 0)
    let model = revAIUpstreamCustomModel(transport: transport, currentDate: { testDate })

    let result = try await model.transcribe(AudioTranscriptionRequest(audio: try revAIUpstreamAudioData(), mimeType: "audio/wav"))

    #expect(result.responseMetadata.timestamp?.timeIntervalSince1970 == testDate.timeIntervalSince1970)
    #expect(result.responseMetadata.modelID == "machine")
}

// MARK: - Upstream packages/revai/src/revai-error.test.ts (3.0.81)

@Test func revAIUpstreamParsesResourceExhaustedError() async throws {
    let error = """

    {"error":{"message":"{\\n  \\"error\\": {\\n    \\"code\\": 429,\\n    \\"message\\": \\"Resource has been exhausted (e.g. check quota).\\",\\n    \\"status\\": \\"RESOURCE_EXHAUSTED\\"\\n  }\\n}\\n","code":429}}

    """
    let expectedMessage = "{\n  \"error\": {\n    \"code\": 429,\n    \"message\": \"Resource has been exhausted (e.g. check quota).\",\n    \"status\": \"RESOURCE_EXHAUSTED\"\n  }\n}\n"

    #expect(revAIErrorMessage(from: Data(error.utf8)) == expectedMessage)

    // The failed-response handler built from the schema surfaces that message.
    let headers = ["content-type": "application/json"]
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "test-api-key",
        transport: RecordingTransport(response: AIHTTPResponse(statusCode: 429, headers: headers, body: Data(error.utf8)))
    ))
    await #expect(throws: AIError.apiCall(provider: "revai.transcription", statusCode: 429, body: expectedMessage, headers: headers)) {
        _ = try await provider.transcription("machine").transcribe(AudioTranscriptionRequest(audio: try revAIUpstreamAudioData(), mimeType: "audio/wav"))
    }
}

@Test func revAIErrorSchemaRequiresNumericCodeLikeUpstream() async throws {
    let body = #"{"error":{"message":"no code"}}"#
    #expect(revAIErrorMessage(from: Data(body.utf8)) == nil)
    #expect(revAIErrorMessage(from: Data(#"{"error":{"message":"bad code","code":"429"}}"#.utf8)) == nil)

    let headers = ["content-type": "application/json"]
    let provider = try AIProviders.revAI(configuration: RevAIProviderSettings(
        apiKey: "test-api-key",
        transport: RecordingTransport(response: AIHTTPResponse(statusCode: 400, headers: headers, body: Data(body.utf8)))
    ))
    await #expect(throws: AIError.apiCall(provider: "revai.transcription", statusCode: 400, body: body, headers: headers)) {
        _ = try await provider.transcription("machine").transcribe(AudioTranscriptionRequest(audio: try revAIUpstreamAudioData(), mimeType: "audio/wav"))
    }
}

// MARK: - Swift call-level language and upstream duration semantics

@Test func revAITranscriptionCallLanguageFillsOmittedProviderOptionLanguage() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-1","status":"transcribed","language":"es"}"#),
        jsonResponse(#"{"monologues":[]}"#),
        jsonResponse(#"{"id":"job-2","status":"transcribed","language":"ja"}"#),
        jsonResponse(#"{"monologues":[]}"#),
        jsonResponse(#"{"id":"job-3","status":"transcribed","language":"es"}"#),
        jsonResponse(#"{"monologues":[]}"#)
    ])
    let model = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport)).transcription("machine")

    // Provider options without `language`: the call's language is kept instead of the "en" default.
    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        language: "es",
        providerOptions: ["revai": ["skip_diarization": true]]
    ))
    // An explicit provider-option language still wins.
    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        language: "es",
        providerOptions: ["revai": ["language": "ja"]]
    ))
    // An explicit null provider-option language leaves the call's language in place.
    _ = try await model.transcribe(AudioTranscriptionRequest(
        audio: Data("audio".utf8),
        language: "es",
        providerOptions: ["revai": ["language": .null]]
    ))

    let requests = await transport.requests()
    let first = try #require(revAIMultipartPart(requests[0].body, name: "config"))
    #expect(first.contains(#""language":"es""#))
    #expect(first.contains(#""skip_diarization":true"#))
    #expect(first.contains(#""rush":false"#))
    #expect(!first.contains(#""language":"en""#))
    let second = try #require(revAIMultipartPart(requests[2].body, name: "config"))
    #expect(second.contains(#""language":"ja""#))
    #expect(!second.contains(#""language":"es""#))
    let third = try #require(revAIMultipartPart(requests[4].body, name: "config"))
    #expect(third.contains(#""language":"es""#))
}

@Test func revAITranscriptionDurationUsesLatestTextEndTimestampLikeUpstream() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"job-1","status":"transcribed","language":"en"}"#),
        // No end timestamp: the open segment ends at ts + 1, but upstream duration stays 0.
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"open","ts":2}]}]}"#),
        jsonResponse(#"{"id":"job-2","status":"transcribed","language":"en"}"#),
        // The running duration spans monologues and closes a later open segment.
        jsonResponse(#"{"monologues":[{"elements":[{"type":"text","value":"first","ts":0,"end_ts":3},{"type":"text","value":"loose","end_ts":4}]},{"elements":[{"type":"text","value":"second","ts":1}]}]}"#)
    ])
    let model = try AIProviders.revAI(configuration: RevAIProviderSettings(apiKey: "rev-key", transport: transport)).transcription("machine")

    let open = try await model.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8)))
    #expect(open.segments.map(\.endSecond) == [3])
    #expect(open.durationInSeconds == 0)

    let spanning = try await model.transcribe(AudioTranscriptionRequest(audio: Data("audio".utf8)))
    #expect(spanning.segments.map(\.text) == ["first", "second"])
    #expect(spanning.segments.map(\.endSecond) == [3, 4])
    #expect(spanning.durationInSeconds == 4)
    #expect(spanning.text == "firstloose second")
}


@Test func revAIPollTimeoutStaysOutOfJobConfiguration() async throws {
    let transport = RecordingTransport(responses: try (0..<5).flatMap { _ in try revAIUpstreamFixtureResponses() })
    let model = try AIProviders.revAI(configuration: .init(apiKey: "test-api-key", transport: transport)).transcriptionModel("machine")
    let audio = try revAIUpstreamAudioData()
    for options: JSONValue in [["pollTimeoutMs": 120000], [:], [:], ["language": "fr"], ["pollTimeoutMs": 120000, "language": "fr"]] {
        _ = try await model.transcribe(.init(audio: audio, mimeType: "audio/wav", providerOptions: ["revai": options]))
    }
    let calls = await transport.requests()
    let configs = try stride(from: 0, to: calls.count, by: 3).map { try #require(revAIMultipartPart(calls[$0].body, name: "config")) }
    #expect(configs[0] == #"{"transcriber":"machine"}"#)
    #expect(configs[1].contains(#""language":"en""#))
    #expect(configs[2] == configs[1])
    #expect(configs[3].contains(#""language":"fr""#))
    #expect(configs[4] == configs[3])
    await #expect(throws: AIError.self) {
        _ = try await model.transcribe(.init(audio: audio, mimeType: "audio/wav", providerOptions: ["revai": ["pollTimeoutMs": 0]]))
    }
    #expect(await transport.requests().count == 15)
}

@Test(arguments: [false, true]) func revAIPollTimeoutControlsStatusChecks(extended: Bool) async throws {
    let pending = jsonResponse(#"{"id":"job","status":"in_progress"}"#)
    let transport = RecordingTransport(responses: [pending, pending, jsonResponse(#"{"id":"job","status":"transcribed"}"#), jsonResponse(#"{"monologues":[]}"#)])
    let http = AIProviderHTTPClient(providerID: "revai", transport: transport, url: { _, path in try requireURL("https://api.rev.ai" + path) })
    let time = NSLock()
    let clock = RevAIPollClock()
    let model = RevAITranscriptionModel(modelID: "machine", config: .init(http: http, baseURL: "https://api.rev.ai"),
                                         currentDate: { Date() }, uptime: { time.withLock { clock.tick() } })
    let options: [String: JSONValue] = extended ? ["revai": ["pollTimeoutMs": 120000, "language": "fr"]] : [:]
    let request = AudioTranscriptionRequest(audio: try revAIUpstreamAudioData(), mimeType: "audio/wav", providerOptions: options)
    if extended {
        #expect(try await model.transcribe(request).text == "")
    } else {
        await #expect(throws: AIError.invalidResponse(provider: "revai.transcription", message: "Transcription job polling timed out")) {
            _ = try await model.transcribe(request)
        }
    }
    let calls = await transport.requests()
    #expect(calls.filter { $0.url.path.hasSuffix("/jobs/job") }.count == (extended ? 2 : 1))
}

private final class RevAIPollClock: @unchecked Sendable {
    private var calls = 0
    func tick() -> UInt64 {
        calls += 1
        return calls <= 2 ? 0 : 61_000_000_000
    }
}
