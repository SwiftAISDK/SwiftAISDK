import Foundation
import SwiftAIProvider
import SwiftAITransport

public struct InworldSpeechModel: SpeechModel {
    public let modelID: String
    public let providerID = "inworld.speech"
    public let specificationVersion = "v4"
    let settings: InworldProviderSettings

    private static let encodings = [
        "mp3": "MP3", "wav": "WAV", "pcm": "PCM", "opus": "OGG_OPUS",
        "ogg": "OGG_OPUS", "flac": "FLAC", "mulaw": "MULAW", "alaw": "ALAW"
    ]

    public func speak(_ request: SpeechRequest) async throws -> SpeechResult {
        let options = try InworldField.speech.options(request.providerOptions["inworld"])
        guard let voice = request.voice, !voice.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AIError.invalidArgument(
                argument: "voice",
                message: "Inworld speech synthesis requires `voice` to be set (for example, `voice: \"Ashley\"`)."
            )
        }
        var warnings: [AIWarning] = []
        func warn(_ feature: String, _ message: String) {
            warnings.append(.init(type: "unsupported", feature: feature, message: message))
        }
        let format = request.format ?? "mp3"
        let encoding = Self.encodings[format.lowercased()]
        if encoding == nil {
            warn("outputFormat", "Inworld does not support the output format \"\(format)\". Falling back to mp3. Supported formats are mp3, wav, pcm, opus, ogg, flac, mulaw, alaw.")
        }
        var audio: [String: JSONValue] = ["audioEncoding": .string(encoding ?? "MP3")]
        audio["speakingRate"] = request.speed.map(JSONValue.number)
        audio["sampleRateHertz"] = options["sampleRate"]
        audio["bitRate"] = options["bitRate"]
        var body: [String: JSONValue] = [
            "text": .string(request.text), "voiceId": .string(voice),
            "modelId": .string(modelID), "audioConfig": .object(audio)
        ]
        if let language = request.language, language.lowercased() != "auto" {
            body["language"] = .string(language)
        }
        if request.instructions != nil {
            warn("instructions", "Inworld does not support the instructions parameter. For inworld-tts-2, write steering instructions inline in the text as [tags]. The instructions option was ignored.")
        }
        let capabilities = inworldModelCapabilities(modelID)?.endpoints["speech"]?.capabilities
        if let mode = options["deliveryMode"] {
            if capabilities?["deliveryMode"] == false {
                warn("providerOptions.inworld.deliveryMode", "Inworld ignores deliveryMode on \(modelID). It is only supported by inworld-tts-2.")
            } else { body["deliveryMode"] = mode }
        }
        if let temperature = options["temperature"] {
            if capabilities?["temperature"] == false {
                warn("providerOptions.inworld.temperature", "Inworld ignores temperature on \(modelID). Use deliveryMode instead.")
            } else { body["temperature"] = temperature }
        }
        for key in ["timestampType", "applyTextNormalization", "enhanceGeneration", "lipsyncConfig"] {
            body[key] = options[key]
        }
        func supports(_ capability: String, _ option: String) -> Bool {
            guard capabilities?[capability] == false else { return true }
            warn("providerOptions.inworld.\(option)", "\(option) is only supported by inworld-tts-2 and was not sent for \(modelID).")
            return false
        }
        if var context = options["synthesisContext"]?.objectValue {
            for key in ["reasoning", "reasoningContext"] where context[key] != nil {
                if !supports("reasoning", "synthesisContext.\(key)") { context[key] = nil }
            }
            if !context.isEmpty { body["synthesisContext"] = .object(context) }
        }
        for key in ["enableCustomPronunciation", "pronunciationDictionarySettings"] where options[key] != nil {
            if supports("customPronunciation", key) { body[key] = options[key] }
        }
        body.merge(request.extraBody) { _, value in value }
        let (raw, response) = try await settings.post(
            "/tts/v1/voice", provider: providerID, modelID: modelID, body: .object(body),
            headers: request.headers, abortSignal: request.abortSignal
        )
        let result = try InworldField.speechResponse.parse(raw, response: providerID)
        guard let base64 = result["audioContent"]?.stringValue, let data = Data(base64Encoded: base64) else {
            throw AIError.invalidResponse(provider: providerID, message: "Invalid Base64 audioContent.")
        }
        let count = result["usage"]?["processedCharactersCount"]?.doubleValue
        var metadata: [String: JSONValue] = [:]
        metadata["processedCharactersCount"] = count.map(JSONValue.number)
        for key in ["timestampInfo", "reasoningInstruction"] where result[key] != .null {
            metadata[key] = result[key]
        }
        return SpeechResult(
            audio: data, warnings: warnings,
            providerMetadata: metadata.isEmpty ? [:] : ["inworld": .object(metadata)],
            requestMetadata: .init(body: .object(body), headers: request.headers), responseMetadata: response,
            usage: count.map { ["characters": .number($0)] }
        )
    }
}

public struct InworldTranscriptionModel: TranscriptionModel {
    public let modelID: String
    public let providerID = "inworld.transcription"
    public let specificationVersion = "v4"
    let settings: InworldProviderSettings

    public func transcribe(_ request: AudioTranscriptionRequest) async throws -> TranscriptionResult {
        let options = try InworldField.transcription.options(request.providerOptions["inworld"])
        var config: [String: JSONValue] = [
            "modelId": .string(modelID), "audioEncoding": options["audioEncoding"] ?? "AUTO_DETECT",
            "includeWordTimestamps": options["includeWordTimestamps"] ?? true
        ]
        config["sampleRateHertz"] = options["sampleRate"]
        config["voiceProfileConfig"] = options["voiceProfile"]
        for key in ["numberOfChannels", "language", "prompts"] { config[key] = options[key] }
        var body: [String: JSONValue] = [
            "transcribeConfig": .object(config), "audioData": ["content": .string(request.audio.base64EncodedString())]
        ]
        body.merge(request.extraBody) { _, value in value }
        let (raw, response) = try await settings.post(
            "/stt/v1/transcribe", provider: providerID, modelID: modelID, body: .object(body),
            headers: request.headers, abortSignal: request.abortSignal
        )
        let result = try InworldField.transcriptionResponse.parse(raw, response: providerID)
        let transcript = result["transcription"]
        let segments = (transcript?["wordTimestamps"]?.arrayValue ?? []).map { word in
            TranscriptionSegment(
                text: word["word"]?.stringValue ?? "",
                startSecond: (word["startTimeMs"]?.doubleValue ?? 0) / 1000,
                endSecond: (word["endTimeMs"]?.doubleValue ?? 0) / 1000
            )
        }
        let seconds = result["usage"]?["transcribedAudioMs"]?.doubleValue.map { $0 / 1000 }
        var metadata: [String: JSONValue] = [:]
        if let profile = transcript?["voiceProfile"], profile != .null {
            metadata["inworld"] = ["voiceProfile": profile]
        }
        return TranscriptionResult(
            text: transcript?["transcript"]?.stringValue ?? "", rawValue: raw, segments: segments,
            durationInSeconds: seconds, providerMetadata: metadata,
            requestMetadata: .init(body: .object(body), headers: request.headers), responseMetadata: response,
            usage: seconds.map { ["seconds": .number($0)] }
        )
    }
}
