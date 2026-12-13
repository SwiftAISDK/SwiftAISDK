import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities


public final class DeepgramTranscriptionModel: TranscriptionModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    private let config: DeepgramHTTPConfiguration

    public init(modelID: String, http: AIProviderHTTPClient) {
        self.providerID = "deepgram.transcription"
        self.modelID = modelID
        self.config = DeepgramHTTPConfiguration(http: http)
    }

    public func transcribe(_ request: AudioTranscriptionRequest) async throws -> TranscriptionResult {
        guard !modelID.hasPrefix("flux") else {
            throw AIError.invalidArgument(argument: "modelID", message: "Deepgram Flux models are streaming-only. Use streamTranscription.")
        }
        let options = try deepgramProviderOptions(from: request)
        let query = deepgramTranscriptionQuery(modelID: modelID, options: options)
        var warnings: [AIWarning] = []
        if options["streaming"] != nil {
            warnings.append(.init(type: "unsupported", feature: "providerOptions.deepgram.streaming",
                                  message: "Deepgram batch transcription does not support streaming options."))
        }

        let response = try await config.transport.send(config.rawRequest(
            path: "/v1/listen?\(query)",
            modelID: modelID,
            body: request.audio,
            contentType: request.mimeType,
            headers: request.headers,
            abortSignal: request.abortSignal
        ))
        guard (200..<300).contains(response.statusCode) else {
            throw deepgramHTTPStatusError(provider: providerID, response: response)
        }
        let raw = try response.jsonValue()
        let text = raw["results"]?["channels"]?[0]?["alternatives"]?[0]?["transcript"]?.stringValue ?? ""
        let segments = deepgramTranscriptionSegments(from: raw)
        warnings += deepgramResponseWarnings(raw)
        let metadata = deepgramTranscriptionMetadata(raw)
        return TranscriptionResult(
            text: text,
            rawValue: raw,
            segments: segments,
            language: raw["results"]?["channels"]?[0]?["detected_language"]?.stringValue,
            durationInSeconds: raw["metadata"]?["duration"]?.doubleValue,
            warnings: warnings,
            providerMetadata: metadata.isEmpty ? [:] : ["deepgram": .object(metadata)],
            responseMetadata: aiResponseMetadata(from: raw, response: response, modelID: modelID),
            usage: raw["metadata"]?["duration"]?.doubleValue.map { ["seconds": .number($0)] }
        )
    }
}

public final class DeepgramSpeechModel: StreamingSpeechModel, Sendable {
    public let providerID: String
    public let modelID: String
    private let config: DeepgramHTTPConfiguration
    private let webSocketTransport: any AIDuplexWebSocketTransport

    public convenience init(modelID: String, http: AIProviderHTTPClient) {
        self.init(modelID: modelID, http: http, webSocketTransport: URLSessionDuplexWebSocketTransport.shared)
    }

    public init(modelID: String, http: AIProviderHTTPClient, webSocketTransport: any AIDuplexWebSocketTransport) {
        self.providerID = "deepgram.speech"
        self.modelID = modelID
        self.config = DeepgramHTTPConfiguration(http: http)
        self.webSocketTransport = webSocketTransport
    }

    public func speak(_ request: SpeechRequest) async throws -> SpeechResult {
        let options = try deepgramProviderOptions(from: request)
        let flux = isDeepgramFluxSpeechModel(modelID)
        var query = deepgramSpeechQuery(for: request.format, flux: flux)
        query["model"] = modelID
        let prepared = try deepgramSpeechOptions(from: options, current: query, request: request, modelID: modelID)
        query = prepared.query
        query["model"] = prepared.upstreamModelID
        let tags = options["tag"]?.arrayValue?.compactMap(\.stringValue).filter { !$0.isEmpty } ?? []
        let parameters = ([queryString(query)] + tags.map { "tag=\(deepgramFormEncode($0))" }).joined(separator: "&")

        let response = try await config.transport.send(config.request(
            path: "/\(flux ? "v2" : "v1")/speak?\(parameters)",
            modelID: modelID,
            body: .object(["text": .string(request.text)]),
            headers: request.headers,
            abortSignal: request.abortSignal
        ))
        guard (200..<300).contains(response.statusCode) else {
            throw deepgramHTTPStatusError(provider: providerID, response: response)
        }
        return SpeechResult(
            audio: response.body,
            contentType: response.headers.contentType,
            warnings: prepared.warnings,
            providerMetadata: deepgramSpeechProviderMetadata(from: response.headers),
            requestMetadata: AIRequestMetadata(body: .object(["text": .string(request.text)]), headers: request.headers),
            responseMetadata: aiResponseMetadata(response: response, modelID: modelID),
            usage: deepgramSpeechProviderMetadata(from: response.headers)["deepgram"]?["charCount"]?.doubleValue.map { ["characters": .number($0)] }
        )
    }

    public func stream(_ request: StreamingSpeechRequest) async throws -> StreamingSpeechModelResult {
        try await streamDeepgramSpeech(request, modelID: modelID, http: config.http, webSocketTransport: webSocketTransport)
    }
}

func deepgramFormEncode(_ text: String) -> String {
    let allowed = CharacterSet(charactersIn: "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ*-._")
    return (text.addingPercentEncoding(withAllowedCharacters: allowed) ?? text).replacingOccurrences(of: "%20", with: "+")
}

func deepgramTermList(_ items: [JSONValue]) -> [JSONValue] {
    items.filter { !($0.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "\u{FEFF}"))).isEmpty }
}

private func deepgramTranscriptionQuery(modelID: String, options: [String: JSONValue]) -> String {
    let names: KeyValuePairs<String, String> = [
        "detectEntities": "detect_entities", "detectLanguage": "detect_language", "diarize": "diarize",
        "fillerWords": "filler_words", "intents": "intents", "keyterm": "keyterm", "language": "language",
        "mipOptOut": "mip_opt_out", "paragraphs": "paragraphs", "punctuate": "punctuate", "redact": "redact",
        "redactUsage": "redact_usage", "replace": "replace", "search": "search", "sentiment": "sentiment",
        "smartFormat": "smart_format", "summarize": "summarize", "topics": "topics", "utterances": "utterances",
        "uttSplit": "utt_split"
    ]
    var query = ["model=\(deepgramFormEncode(modelID))"]
    for (key, wire) in names {
        guard let value = options[key], value != .null else { continue }
        let values = value.arrayValue.map { key == "keyterm" ? deepgramTermList($0) : $0 } ?? [value]
        for item in values {
            if let scalar = jsonScalarString(item) { query.append("\(wire)=\(deepgramFormEncode(scalar))") }
        }
    }
    return query.joined(separator: "&")
}

private func deepgramProviderOptions(from extraBody: [String: JSONValue]) -> [String: JSONValue] {
    var output = extraBody
    if let nested = output.removeValue(forKey: "deepgram")?.objectValue {
        output.merge(nested) { _, nested in nested }
    }
    return output
}

private func deepgramProviderOptions(from request: AudioTranscriptionRequest) throws -> [String: JSONValue] {
    try deepgramProviderOptions(
        extraBody: request.extraBody,
        providerOptions: request.providerOptions,
        supportedProviderOptionKeys: deepgramTranscriptionProviderOptionKeys,
        validateProviderOptions: deepgramValidateTranscriptionProviderOptions
    )
}

private func deepgramProviderOptions(from request: SpeechRequest) throws -> [String: JSONValue] {
    try deepgramProviderOptions(
        extraBody: request.extraBody,
        providerOptions: request.providerOptions,
        supportedProviderOptionKeys: deepgramSpeechProviderOptionKeys,
        validateProviderOptions: deepgramValidateSpeechProviderOptions
    )
}

private func deepgramProviderOptions(extraBody: [String: JSONValue], providerOptions: [String: JSONValue], supportedProviderOptionKeys: Set<String>, validateProviderOptions: ([String: JSONValue]) throws -> [String: JSONValue]) throws -> [String: JSONValue] {
    var output = deepgramProviderOptions(from: extraBody)
    if let deepgramOptions = providerOptions["deepgram"] {
        guard deepgramOptions != .null else { return output }
        guard let nested = deepgramOptions.objectValue else {
            throw AIError.invalidArgument(argument: "providerOptions.deepgram", message: "Deepgram provider options must be an object.")
        }
        let validated = try validateProviderOptions(nested)
        output.merge(validated.filter { supportedProviderOptionKeys.contains($0.key) }) { _, providerValue in providerValue }
    }
    return output
}

func deepgramValidateTranscriptionProviderOptions(_ options: [String: JSONValue]) throws -> [String: JSONValue] {
    var output: [String: JSONValue] = [:]
    for (key, value) in options where deepgramTranscriptionProviderOptionKeys.contains(key) {
        if value == .null {
            if key == "streaming" { throw AIError.invalidArgument(argument: "providerOptions.deepgram.streaming", message: "Deepgram streaming must be an object.") }
            output[key] = value
            continue
        }
        switch key {
        case "streaming":
            guard let streaming = value.objectValue else { throw AIError.invalidArgument(argument: "providerOptions.deepgram.streaming", message: "Deepgram streaming must be an object.") }
            var validated: [String: JSONValue] = [:]
            for (name, item) in streaming where deepgramStreamingOptionKeys.contains(name) {
                let valid: Bool
                switch name {
                case "interimResults", "multichannel", "vadEvents": valid = item.boolValue != nil
                case "endpointing": valid = item == .bool(false) || (item.doubleValue.map { $0.isFinite && $0 >= 0 && $0.rounded() == $0 } ?? false)
                case "channels": valid = item.doubleValue.map { $0.isFinite && $0 > 0 && $0.rounded() == $0 } ?? false
                case "eotThreshold": valid = item.doubleValue.map { (0.5...1).contains($0) } ?? false
                case "eagerEotThreshold": valid = item.doubleValue.map { (0.3...0.9).contains($0) } ?? false
                case "eotTimeoutMs": valid = item.doubleValue.map { (500...60_000).contains($0) && $0.rounded() == $0 } ?? false
                case "languageHints": valid = item.arrayValue.map { $0.allSatisfy { $0.stringValue?.isEmpty == false } } ?? false
                default: valid = item.doubleValue.map { $0.isFinite && $0 >= 1000 && $0.rounded() == $0 } ?? false
                }
                guard valid else { throw AIError.invalidArgument(argument: "providerOptions.deepgram.streaming.\(name)", message: "Invalid Deepgram streaming \(name).") }
                validated[name] = item
            }
            output[key] = .object(validated)
            continue
        case "language", "replace", "search":
            try deepgramRequireString(value, argument: "providerOptions.deepgram.\(key)", message: "Deepgram \(key) must be a string.")
        case "detectLanguage", "smartFormat", "punctuate", "paragraphs", "topics", "intents", "sentiment", "detectEntities", "diarize", "utterances", "fillerWords", "mipOptOut", "redactUsage":
            try deepgramRequireBoolean(value, argument: "providerOptions.deepgram.\(key)", message: "Deepgram \(key) must be a boolean.")
        case "summarize":
            guard value == .bool(false) || value.stringValue == "v2" else {
                throw AIError.invalidArgument(argument: "providerOptions.deepgram.summarize", message: "Deepgram summarize must be v2 or false.")
            }
        case "redact", "keyterm":
            try deepgramRequireStringOrStringArray(value, argument: "providerOptions.deepgram.\(key)", message: "Deepgram \(key) must be a string or an array of strings.")
        case "uttSplit":
            guard value.doubleValue != nil else {
                throw AIError.invalidArgument(argument: "providerOptions.deepgram.uttSplit", message: "Deepgram uttSplit must be a number.")
            }
        default:
            break
        }
        output[key] = value
    }
    return output
}

func deepgramValidateSpeechProviderOptions(_ options: [String: JSONValue]) throws -> [String: JSONValue] {
    var output: [String: JSONValue] = [:]
    for (key, value) in options where deepgramSpeechProviderOptionKeys.contains(key) {
        if value == .null {
            output[key] = value
            continue
        }
        switch key {
        case "bitRate":
            guard value.doubleValue != nil || value.stringValue != nil else {
                throw AIError.invalidArgument(argument: "providerOptions.deepgram.bitRate", message: "Deepgram bitRate must be a number or string.")
            }
        case "container", "encoding":
            try deepgramRequireString(value, argument: "providerOptions.deepgram.\(key)", message: "Deepgram \(key) must be a string.")
        case "sampleRate":
            guard value.doubleValue != nil else {
                throw AIError.invalidArgument(argument: "providerOptions.deepgram.sampleRate", message: "Deepgram sampleRate must be a number.")
            }
        case "callback":
            guard let callback = value.stringValue, deepgramIsURL(callback) else {
                throw AIError.invalidArgument(argument: "providerOptions.deepgram.callback", message: "Deepgram callback must be a valid URL.")
            }
        case "callbackMethod":
            guard let method = value.stringValue, ["POST", "PUT"].contains(method) else {
                throw AIError.invalidArgument(argument: "providerOptions.deepgram.callbackMethod", message: "Deepgram callbackMethod must be POST or PUT.")
            }
        case "mipOptOut":
            try deepgramRequireBoolean(value, argument: "providerOptions.deepgram.mipOptOut", message: "Deepgram mipOptOut must be a boolean.")
        case "expressivity":
            guard let level = value.doubleValue, (-2...2).contains(level), level.rounded() == level else {
                throw AIError.invalidArgument(argument: "providerOptions.deepgram.expressivity", message: "Deepgram expressivity must be an integer from -2 to 2.")
            }
        case "tag":
            try deepgramRequireStringOrStringArray(value, argument: "providerOptions.deepgram.tag", message: "Deepgram tag must be a string or an array of strings.")
        default:
            break
        }
        output[key] = value
    }
    return output
}

/// Transcription option keys in upstream schema order.
let deepgramTranscriptionProviderOptionOrder: [String] = [
    "language",
    "detectLanguage",
    "smartFormat",
    "punctuate",
    "paragraphs",
    "summarize",
    "topics",
    "intents",
    "sentiment",
    "detectEntities",
    "redact",
    "replace",
    "search",
    "keyterm",
    "diarize",
    "utterances",
    "uttSplit",
    "fillerWords",
    "mipOptOut",
    "redactUsage",
    "streaming"
]

let deepgramTranscriptionProviderOptionKeys = Set(deepgramTranscriptionProviderOptionOrder)
let deepgramStreamingOptionKeys: Set<String> = ["interimResults", "endpointing", "channels", "multichannel", "vadEvents", "utteranceEndMs", "eotThreshold", "eagerEotThreshold", "eotTimeoutMs", "languageHints"]

private let deepgramSpeechProviderOptionKeys: Set<String> = [
    "bitRate",
    "container",
    "encoding",
    "sampleRate",
    "callback",
    "callbackMethod",
    "mipOptOut",
    "tag",
    "expressivity"
]

private struct DeepgramPreparedSpeechOptions {
    var query: [String: String]
    var warnings: [AIWarning]
    var upstreamModelID: String
}

private let deepgramVoiceFamilyIDs: Set<String> = ["aura", "aura-2", "flux"]

func isDeepgramFluxSpeechModel(_ modelID: String) -> Bool { modelID == "flux" || modelID.hasPrefix("flux-") }

func deepgramComposeVoice(_ modelID: String, voice: String?, language: String?, warnings: inout [AIWarning]) throws -> String {
    guard deepgramVoiceFamilyIDs.contains(modelID) else { return modelID }
    let voice = voice?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    guard !voice.isEmpty else {
        let example = modelID == "flux" ? "haley" : "thalia"
        throw AIError.invalidArgument(argument: "voice", message: "Deepgram speech model \"\(modelID)\" requires a `voice` to be set (e.g. voice: '\(example)').")
    }
    if language == "auto" {
        warnings.append(.init(type: "compatibility", feature: "language", message: "Deepgram TTS models do not support automatic language detection. Language \"en\" was used instead."))
    }
    let language = language.flatMap { $0 == "auto" || $0.isEmpty ? nil : $0 } ?? "en"
    return "\(modelID)-\(voice)-\(language)"
}

func deepgramIgnoredVoiceWarning(modelID: String, composed: String, voice: String?) -> AIWarning? {
    guard modelID == composed, let voice, !voice.isEmpty, voice != modelID else { return nil }
    return .init(type: "unsupported", feature: "voice", message: "Deepgram TTS models embed the voice in the model ID. The voice parameter \"\(deepgramWarningValue(voice))\" was ignored. Use the model ID to select a voice (e.g., \"aura-2-helena-en\").")
}

func deepgramIgnoredLanguageWarning(modelID: String, composed: String, language: String?) -> AIWarning? {
    guard modelID == composed, let language, !language.isEmpty else { return nil }
    return .init(type: "unsupported", feature: "language", message: "Deepgram TTS models are language-specific via the model ID. Language parameter \"\(deepgramWarningValue(language))\" was ignored. Select a model with the appropriate language suffix (e.g., \"-en\" for English).")
}

func deepgramWarningValue(_ value: String) -> String { escapeWarningValue(value, useNamedEscapes: true) }

func deepgramExpressivityWarning(_ modelID: String) -> AIWarning {
    .init(type: "unsupported", feature: "providerOptions.deepgram.expressivity", message: "Expressivity is only supported by Flux TTS models and was ignored for \"\(deepgramWarningValue(modelID))\".")
}

private func deepgramSpeechOptions(from extraBody: [String: JSONValue], current: [String: String], request: SpeechRequest, modelID: String) throws -> DeepgramPreparedSpeechOptions {
    var query = current
    var warnings: [AIWarning] = []
    let flux = isDeepgramFluxSpeechModel(modelID)
    if let callback = extraBody["callback"], callback != .null {
        throw AIError.invalidArgument(
            argument: "providerOptions.deepgram.callback",
            message: "Deepgram processes speech requests with a `callback` URL asynchronously: it returns a JSON acknowledgement instead of audio and delivers the audio to the callback URL. `generateSpeech` requires the audio response, so `providerOptions.deepgram.callback` is not supported. Remove the option to receive the audio, or call the Deepgram REST API directly when you need asynchronous callback delivery."
        )
    }
    if let method = extraBody["callbackMethod"], method != .null {
        warnings.append(.init(
            type: "unsupported",
            feature: "providerOptions.deepgram.callbackMethod",
            message: "providerOptions.deepgram.callbackMethod is only used together with `callback`, which is not supported by the AI SDK. Callback method was ignored."
        ))
    }

    let upstreamModelID = try deepgramComposeVoice(modelID, voice: request.voice, language: request.language, warnings: &warnings)

    for (key, value) in extraBody {
        switch key {
        case "bitRate":
            continue
        case "callback", "callbackMethod":
            continue
        case "mipOptOut":
            if let scalar = deepgramQueryValue(value) { query["mip_opt_out"] = scalar }
        case "expressivity":
            if let scalar = deepgramQueryValue(value) {
                if flux { query["expressivity"] = scalar }
                else { warnings.append(deepgramExpressivityWarning(modelID)) }
            }
        case "sampleRate":
            continue
        case "container":
            continue
        case "encoding":
            continue
        case "tag":
            if let tag = value.stringValue, !tag.isEmpty { query["tag"] = tag }
        default:
            if let scalar = deepgramQueryValue(value) { query[key] = scalar }
        }
    }

    if let encoding = deepgramNonEmptyQueryValue(extraBody["encoding"])?.lowercased() {
        query["encoding"] = encoding
        if let originalContainer = deepgramNonEmptyQueryValue(extraBody["container"]) {
            deepgramApplyContainer(originalContainer, for: encoding, query: &query, warnings: &warnings)
        } else if ["mp3", "flac", "aac"].contains(encoding) {
            query.removeValue(forKey: "container")
        } else if ["linear16", "mulaw", "alaw"].contains(encoding), query["container"] == nil {
            query["container"] = "wav"
        } else if encoding == "opus" {
            query["container"] = "ogg"
        }

        if ["mp3", "opus", "aac"].contains(encoding) {
            query.removeValue(forKey: "sample_rate")
        }
        if ["linear16", "mulaw", "alaw", "flac"].contains(encoding) {
            query.removeValue(forKey: "bit_rate")
        }
    } else if let container = deepgramNonEmptyQueryValue(extraBody["container"])?.lowercased() {
        let oldEncoding = query["encoding"]?.lowercased()
        var newEncoding: String?
        if container == "wav" {
            query["container"] = "wav"
            newEncoding = "linear16"
        } else if container == "ogg" {
            query["container"] = "ogg"
            newEncoding = "opus"
        } else if container == "none" {
            query["container"] = "none"
            newEncoding = "linear16"
        }
        if let newEncoding, newEncoding != oldEncoding {
            query["encoding"] = newEncoding
            if ["mp3", "opus", "aac"].contains(newEncoding) {
                query.removeValue(forKey: "sample_rate")
            }
            if ["linear16", "mulaw", "alaw", "flac"].contains(newEncoding) {
                query.removeValue(forKey: "bit_rate")
            }
        }
    }

    if let sampleRate = extraBody["sampleRate"]?.doubleValue {
        deepgramApplySampleRate(sampleRate, flux: flux, query: &query, warnings: &warnings)
    }
    if let bitRateValue = extraBody["bitRate"],
       let bitRate = deepgramQueryValue(bitRateValue) {
        deepgramApplyBitRate(bitRate, flux: flux, query: &query, warnings: &warnings)
    }

    if let warning = deepgramIgnoredVoiceWarning(modelID: modelID, composed: upstreamModelID, voice: request.voice) { warnings.append(warning) }
    if let speed = request.speed {
        query["speed"] = deepgramQueryValue(.number(speed))
    }
    if let warning = deepgramIgnoredLanguageWarning(modelID: modelID, composed: upstreamModelID, language: request.language) { warnings.append(warning) }
    if let instructions = request.instructions, !instructions.isEmpty {
        warnings.append(AIWarning(
            type: "unsupported",
            feature: "instructions",
            message: "Deepgram TTS REST API does not support instructions. Instructions parameter was ignored."
        ))
    }

    return DeepgramPreparedSpeechOptions(
        query: query.filter { $0.key != "model" },
        warnings: warnings,
        upstreamModelID: upstreamModelID
    )
}

private func deepgramHTTPStatusError(provider: String, response: AIHTTPResponse) -> AIError {
    let body = deepgramErrorMessage(from: response.body) ?? response.bodyText
    return apiCallError(
        provider: provider,
        statusCode: response.statusCode,
        body: body,
        headers: response.headers
    )
}

private func deepgramErrorMessage(from data: Data) -> String? {
    guard let json = try? decodeJSONBody(data),
          json["err_code"]?.stringValue != nil,
          let message = json["err_msg"]?.stringValue else {
        return nil
    }
    if let requestID = json["request_id"], requestID.stringValue == nil {
        return nil
    }
    return message
}

private func deepgramSpeechProviderMetadata(from headers: [String: String]) -> [String: JSONValue] {
    var metadata: [String: JSONValue] = [:]
    if let modelName = deepgramHeader("dg-model-name", in: headers), !modelName.isEmpty {
        metadata["modelName"] = .string(modelName)
    }
    if let modelUUID = deepgramHeader("dg-model-uuid", in: headers), !modelUUID.isEmpty {
        metadata["modelUuid"] = .string(modelUUID)
    }
    if let additionalModelUUIDs = deepgramHeader("dg-additional-model-uuids", in: headers) {
        metadata["additionalModelUuids"] = .array(additionalModelUUIDs.components(separatedBy: ",").map(JSONValue.string))
    }
    for (header, key) in [
        ("dg-char-count", "charCount"),
        ("dg-breaks-applied", "breaksApplied"),
        ("dg-pronunciations-applied", "pronunciationsApplied")
    ] {
        if let value = deepgramHeader(header, in: headers),
           let number = Double(value),
           !number.isNaN {
            metadata[key] = .number(number)
        }
    }
    if let pronunciationWarnings = deepgramHeader("dg-pronunciation-warnings", in: headers), !pronunciationWarnings.isEmpty {
        metadata["pronunciationWarnings"] = .string(pronunciationWarnings)
    }
    if let requestID = deepgramHeader("dg-request-id", in: headers), !requestID.isEmpty {
        metadata["requestId"] = .string(requestID)
    }
    return ["deepgram": .object(metadata)]
}

private func deepgramHeader(_ name: String, in headers: [String: String]) -> String? {
    headers.first { $0.key.caseInsensitiveCompare(name) == .orderedSame }?.value
}

private func deepgramApplyContainer(_ originalContainer: String, for encoding: String, query: inout [String: String], warnings: inout [AIWarning]) {
    // Upstream lowercases the container for the query but reports the
    // caller's original spelling in warnings.
    let container = originalContainer.lowercased()
    if ["linear16", "mulaw", "alaw"].contains(encoding) {
        guard container == "wav" || container == "none" else {
            warnings.append(AIWarning(
                type: "unsupported",
                feature: "providerOptions",
                message: "Encoding \"\(encoding)\" only supports containers \"wav\" or \"none\". Container \"\(originalContainer)\" was ignored."
            ))
            return
        }
        query["container"] = container
    } else if encoding == "opus" {
        query["container"] = "ogg"
    } else if ["mp3", "flac", "aac"].contains(encoding) {
        warnings.append(AIWarning(
            type: "unsupported",
            feature: "providerOptions",
            message: "Encoding \"\(encoding)\" does not support container parameter. Container \"\(originalContainer)\" was ignored."
        ))
        query.removeValue(forKey: "container")
    }
}

private func deepgramApplySampleRate(_ sampleRate: Double, flux: Bool, query: inout [String: String], warnings: inout [AIWarning]) {
    let encoding = query["encoding"]?.lowercased() ?? ""
    let rate = deepgramNumberString(sampleRate)
    if encoding == "linear16" {
        let rates = deepgramLinear16Rates(flux: flux)
        guard rates.contains(where: { Double($0) == sampleRate }) else {
            warnings.append(AIWarning(type: "unsupported", feature: "providerOptions", message: "Encoding \"linear16\" only supports sample rates: \(rates.map(String.init).joined(separator: ", ")). Sample rate \(rate) was ignored."))
            return
        }
        query["sample_rate"] = rate
    } else if encoding == "mulaw" || encoding == "alaw" {
        guard [8000, 16000].contains(sampleRate) else {
            warnings.append(AIWarning(type: "unsupported", feature: "providerOptions", message: "Encoding \"\(encoding)\" only supports sample rates: 8000, 16000. Sample rate \(rate) was ignored."))
            return
        }
        query["sample_rate"] = rate
    } else if encoding == "flac" {
        guard [8000, 16000, 22050, 32000, 48000].contains(sampleRate) else {
            warnings.append(AIWarning(type: "unsupported", feature: "providerOptions", message: "Encoding \"flac\" only supports sample rates: 8000, 16000, 22050, 32000, 48000. Sample rate \(rate) was ignored."))
            return
        }
        query["sample_rate"] = rate
    } else if ["mp3", "opus", "aac"].contains(encoding) {
        warnings.append(AIWarning(
            type: "unsupported",
            feature: "providerOptions",
            message: "Encoding \"\(encoding)\" has a fixed sample rate and does not support sample_rate parameter. Sample rate \(rate) was ignored."
        ))
    } else {
        query["sample_rate"] = rate
    }
}

private func deepgramApplyBitRate(_ bitRate: String, flux: Bool, query: inout [String: String], warnings: inout [AIWarning]) {
    let encoding = query["encoding"]?.lowercased() ?? ""
    // JavaScript `Number(bitRate)` semantics: blank strings are 0 and
    // unparsable strings are NaN, which passes the opus/aac range checks.
    let trimmed = bitRate.trimmingCharacters(in: .whitespacesAndNewlines)
    let bitRateNumber = trimmed.isEmpty ? 0 : (Double(trimmed) ?? .nan)
    if encoding == "mp3" {
        let rates = flux ? [8000, 16000, 24000, 32000, 40000, 48000] : [32000, 48000]
        guard rates.contains(where: { Double($0) == bitRateNumber }) else {
            warnings.append(AIWarning(type: "unsupported", feature: "providerOptions", message: "Encoding \"mp3\" only supports bit rates: \(rates.map(String.init).joined(separator: ", ")). Bit rate \(deepgramWarningValue(bitRate)) was ignored."))
            return
        }
        query["bit_rate"] = bitRate
    } else if encoding == "opus" {
        guard !(bitRateNumber < 4000 || bitRateNumber > 650000) else {
            warnings.append(AIWarning(type: "unsupported", feature: "providerOptions", message: "Encoding \"opus\" supports bit rates between 4000 and 650000. Bit rate \(bitRate) was ignored."))
            return
        }
        query["bit_rate"] = bitRate
    } else if encoding == "aac" {
        guard !(bitRateNumber < 4000 || bitRateNumber > 192000) else {
            warnings.append(AIWarning(type: "unsupported", feature: "providerOptions", message: "Encoding \"aac\" supports bit rates between 4000 and 192000. Bit rate \(bitRate) was ignored."))
            return
        }
        query["bit_rate"] = bitRate
    } else if ["linear16", "mulaw", "alaw", "flac"].contains(encoding) {
        warnings.append(AIWarning(
            type: "unsupported",
            feature: "providerOptions",
            message: "Encoding \"\(encoding)\" does not support bit_rate parameter. Bit rate \(bitRate) was ignored."
        ))
    } else {
        query["bit_rate"] = bitRate
    }
}

private func deepgramNonEmptyQueryValue(_ value: JSONValue?) -> String? {
    guard let value, let string = deepgramQueryValue(value), !string.isEmpty else { return nil }
    return string
}

private func deepgramNumberString(_ value: Double) -> String {
    jsonScalarString(.number(value)) ?? String(value)
}

private func deepgramQueryValue(_ value: JSONValue) -> String? {
    if let scalar = jsonScalarString(value) {
        return scalar
    }
    return value.arrayValue?.compactMap(jsonScalarString).joined(separator: ",")
}

private func deepgramRequireString(_ value: JSONValue, argument: String, message: String) throws {
    guard value.stringValue != nil else {
        throw AIError.invalidArgument(argument: argument, message: message)
    }
}

private func deepgramRequireBoolean(_ value: JSONValue, argument: String, message: String) throws {
    guard value.boolValue != nil else {
        throw AIError.invalidArgument(argument: argument, message: message)
    }
}

private func deepgramRequireStringOrStringArray(_ value: JSONValue, argument: String, message: String) throws {
    if value.stringValue != nil { return }
    guard let array = value.arrayValue else {
        throw AIError.invalidArgument(argument: argument, message: message)
    }
    for item in array where item.stringValue == nil {
        throw AIError.invalidArgument(argument: argument, message: message)
    }
}

private func deepgramIsURL(_ value: String) -> Bool {
    guard let components = URLComponents(string: value) else { return false }
    return components.scheme != nil && components.host != nil
}

func deepgramLinear16Rates(flux: Bool) -> [Int] { flux ? [8000, 16000, 24000, 32000, 44100, 48000] : [8000, 16000, 24000, 32000, 48000] }

private func deepgramSpeechQuery(for outputFormat: String?, flux: Bool) -> [String: String] {
    let lowercased = (outputFormat ?? "mp3").lowercased()
    switch lowercased {
    case "mp3":
        return ["encoding": "mp3"]
    case "wav", "linear16":
        return ["encoding": "linear16", "container": "wav"]
    case "mulaw":
        return ["encoding": "mulaw", "container": "wav"]
    case "alaw":
        return ["encoding": "alaw", "container": "wav"]
    case "opus", "ogg":
        return ["encoding": "opus", "container": "ogg"]
    case "flac":
        return ["encoding": "flac"]
    case "aac":
        return ["encoding": "aac"]
    case "pcm":
        return ["encoding": "linear16", "container": "none"]
    default:
        let parts = lowercased.split(separator: "_").map(String.init)
        guard parts.count >= 2 else { return [:] }
        let first = parts[0]
        if first == "wav" {
            guard let sampleRate = Int(parts[1]) else { return ["encoding": "linear16", "container": "wav"] }
            return ["encoding": "linear16", "container": "wav", "sample_rate": String(sampleRate)]
        }
        if first == "ogg" {
            guard let sampleRate = Int(parts[1]) else { return ["encoding": "opus", "container": "ogg"] }
            return ["encoding": "opus", "container": "ogg", "sample_rate": String(sampleRate)]
        }
        if first == "linear16" {
            var query = ["encoding": "linear16", "container": "wav"]
            if let sampleRate = Int(parts[1]), deepgramLinear16Rates(flux: flux).contains(sampleRate) {
                query["sample_rate"] = String(sampleRate)
            }
            return query
        }
        if first == "mulaw" || first == "alaw" {
            var query = ["encoding": first, "container": "wav"]
            if let sampleRate = Int(parts[1]), [8000, 16000].contains(sampleRate) {
                query["sample_rate"] = String(sampleRate)
            }
            return query
        }
        if first == "flac" {
            var query = ["encoding": "flac"]
            if let sampleRate = Int(parts[1]), [8000, 16000, 22050, 32000, 48000].contains(sampleRate) {
                query["sample_rate"] = String(sampleRate)
            }
            return query
        }
        if first == "opus" {
            return ["encoding": "opus", "container": "ogg"]
        }
        if ["mp3", "aac"].contains(first) {
            return ["encoding": first]
        }
        return [:]
    }
}
