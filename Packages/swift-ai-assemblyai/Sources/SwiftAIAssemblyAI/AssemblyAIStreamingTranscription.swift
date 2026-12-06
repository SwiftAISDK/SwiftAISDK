import Foundation
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAITransport

let assemblyAIStreamingModels: Set<String> = ["assemblyai-stt-3-7-realtime", "assemblyai-stt-3-7-realtime-agent", "universal-3-6-pro"]

func streamAssemblyAITranscription(_ request: StreamingTranscriptionRequest, modelID: String, config: AssemblyAIModelConfiguration, timestamp: Date) async throws -> StreamingTranscriptionResult {
    var handedOff = false
    defer { if !handedOff { request.audio.cancelFromConsumer() } }
    guard assemblyAIStreamingModels.contains(modelID) else {
        throw AIError.invalidArgument(argument: "modelID", message: "AssemblyAI does not support streaming transcription with \(modelID).")
    }
    let audio = try AssemblyAIStreamAudioFormat(request.inputAudioFormat)
    let providerOptions = request.providerOptions["assemblyai"] ?? .null
    guard providerOptions == .null || providerOptions.objectValue != nil else {
        throw AIError.invalidArgument(argument: "providerOptions.assemblyai", message: "AssemblyAI provider options must be an object.")
    }
    let options = try assemblyAIValidateTranscriptionProviderOptions(providerOptions.objectValue ?? [:])
    var warnings = options.keys.sorted().map { key in
        AIWarning(type: "unsupported", feature: "providerOptions.assemblyai.\(key)", message: "AssemblyAI streaming transcription does not support \(key); use providerOptions.assemblyai.streaming.")
    }
    if modelID == "universal-3-6-pro" {
        warnings.append(.init(type: "other", message: "'universal-3-6-pro' is AssemblyAI's previous flagship streaming model and is still supported; use 'assemblyai-stt-3-7-realtime' for notetakers and captions or 'assemblyai-stt-3-7-realtime-agent' for voice agents. See https://www.assemblyai.com/docs/streaming/select-the-speech-model"))
    }
    var query = try assemblyAIStreamQuery(providerOptions["streaming"] ?? .null)
    query["speech_model"] = modelID
    query["encoding"] = audio.encoding
    query["sample_rate"] = String(audio.sampleRate)
    let endpoint = try providerURL(withoutTrailingSlash(config.streamingBaseURL) + "/v3/ws", queryParams: query)
    try Task.checkCancellation()
    try request.abortSignal?.throwIfAborted()
    let headers = try await config.http.resolvedHeaders(request.headers)
    let connection = try await config.webSocketTransport.connect(.init(url: endpoint, headers: headers, abortSignal: request.abortSignal))
    let result = AsyncThrowingStream<StreamingTranscriptionPart, Error>.makeStream()
    let session = AssemblyAITranscriptionSession(connection: connection, request: request, audio: audio, continuation: result.continuation, warnings: warnings)
    result.continuation.onTermination = { termination in
        if case .cancelled = termination { Task { await session.cancel() } }
    }
    await session.start()
    handedOff = true
    return StreamingTranscriptionResult(stream: result.stream,
        requestMetadata: .init(body: .string(endpoint.absoluteString), url: endpoint.absoluteString),
        responseMetadata: .init(timestamp: timestamp, modelID: modelID),
        cancel: { Task { await session.cancel() } })
}

private struct AssemblyAIStreamAudioFormat: Sendable {
    let encoding: String
    let sampleRate: Int
    let bytesPerSample: Int
    let silence: UInt8

    init(_ format: AIStreamingAudioFormat) throws {
        let mediaType = format.mediaType.lowercased()
        let isMulaw = mediaType == "audio/pcmu"
        sampleRate = format.sampleRate ?? (isMulaw ? 8000 : 16000)
        guard isMulaw || mediaType == "audio/pcm", (8000...96000).contains(sampleRate) else {
            throw AIError.invalidArgument(argument: "inputAudioFormat", message: "AssemblyAI streaming transcription supports audio/pcm (16-bit little-endian) and audio/pcmu at integer sample rates from 8000 to 96000 Hz.")
        }
        encoding = isMulaw ? "pcm_mulaw" : "pcm_s16le"
        bytesPerSample = isMulaw ? 1 : 2
        silence = isMulaw ? 0xff : 0
    }
}

private func assemblyAIStreamQuery(_ raw: JSONValue) throws -> [String: String] {
    if raw == .null { return [:] }
    guard let options = raw.objectValue else {
        throw AIError.invalidArgument(argument: "providerOptions.assemblyai.streaming", message: "Expected an object.")
    }
    var query: [String: String] = [:]
    for (option, key) in assemblyAIStreamingKeys {
        guard let value = options[option], value != .null else { continue }
        let output: String?
        if assemblyAIStreamingLists.contains(option) {
            output = try value.arrayValue.flatMap { list in
                guard list.allSatisfy({ $0.stringValue != nil }), option != "keytermsPrompt" || list.count <= 100 else { return nil }
                return String(decoding: try encodeJSONBody(.array(list)), as: UTF8.self)
            }
        } else if let range = assemblyAIStreamingIntegerRanges[option] {
            output = value.intValue.flatMap { range.contains($0) && value.doubleValue == Double($0) ? String($0) : nil }
        } else if option == "vadThreshold" || option == "voiceFocusThreshold" {
            output = value.doubleValue.flatMap { (0...1).contains($0) ? String($0) : nil }
        } else if assemblyAIStreamingFlags.contains(option) {
            output = value.boolValue.map(String.init)
        } else if let allowed = assemblyAIStreamingEnums[option] {
            output = value.stringValue.flatMap { allowed.contains($0) ? $0 : nil }
        } else {
            output = value.stringValue.flatMap { option != "prompt" || $0.utf16.count <= 1750 ? $0 : nil }
        }
        guard let output else {
            throw AIError.invalidArgument(argument: "providerOptions.assemblyai.streaming.\(option)", message: "Invalid streaming option.")
        }
        query[key] = output
    }
    return query
}

private let assemblyAIStreamingKeys: [String: String] = [
    "agentContext": "agent_context", "domain": "domain", "filterProfanity": "filter_profanity", "inactivityTimeout": "inactivity_timeout",
    "includePartialTurns": "include_partial_turns", "interruptionDelay": "interruption_delay", "keytermsPrompt": "keyterms_prompt",
    "languageCodes": "language_codes", "languageDetection": "language_detection", "maxSpeakers": "max_speakers",
    "maxTurnSilence": "max_turn_silence", "minTurnSilence": "min_turn_silence", "mode": "mode", "previousContextNTurns": "previous_context_n_turns",
    "prompt": "prompt", "redactPii": "redact_pii", "redactPiiPolicies": "redact_pii_policies", "redactPiiSub": "redact_pii_sub",
    "speakerLabels": "speaker_labels", "vadThreshold": "vad_threshold", "voiceFocus": "voice_focus", "voiceFocusThreshold": "voice_focus_threshold",
]
private let assemblyAIStreamingLists: Set<String> = ["keytermsPrompt", "languageCodes", "redactPiiPolicies"]
private let assemblyAIStreamingFlags: Set<String> = ["filterProfanity", "includePartialTurns", "languageDetection", "redactPii", "speakerLabels"]
private let assemblyAIStreamingIntegerRanges: [String: ClosedRange<Int>] = [
    "inactivityTimeout": 5...3600, "interruptionDelay": 0...1000, "maxSpeakers": 1...10,
    "maxTurnSilence": 0...Int.max, "minTurnSilence": 0...Int.max, "previousContextNTurns": 0...100,
]
private let assemblyAIStreamingEnums: [String: Set<String>] = [
    "domain": ["medical-v1", "veterinary-v1"], "mode": ["balanced", "manual", "max_accuracy", "min_latency"],
    "redactPiiSub": ["entity_name", "hash"], "voiceFocus": ["far-field", "near-field"],
]

private actor AssemblyAITranscriptionSession {
    let connection: any AIDuplexWebSocketConnection
    let request: StreamingTranscriptionRequest
    let audio: AssemblyAIStreamAudioFormat
    let continuation: AsyncThrowingStream<StreamingTranscriptionPart, Error>.Continuation
    let warnings: [AIWarning]
    var events: Task<Void, Never>?
    var sender: Task<Void, Never>?
    var abortHandler: AIAbortHandlerRegistration?
    var stopped = false
    var terminationSent = false
    var sessionStarted = false
    var sessionID: String?
    var finalizedTurns: Set<Int> = []
    var finalText: [String] = []
    var segments: [TranscriptionSegment] = []
    var sentBytes = 0
    var language: String?

    init(connection: any AIDuplexWebSocketConnection, request: StreamingTranscriptionRequest, audio: AssemblyAIStreamAudioFormat,
         continuation: AsyncThrowingStream<StreamingTranscriptionPart, Error>.Continuation, warnings: [AIWarning]) {
        self.connection = connection
        self.request = request
        self.audio = audio
        self.continuation = continuation
        self.warnings = warnings
    }

    func start() {
        if Task.isCancelled { stop(CancellationError()); return }
        abortHandler = request.abortSignal?.addAbortHandler { [weak self, signal = request.abortSignal] reason in
            Task { await self?.stop(AIAbortError(reason: reason, reasonName: signal?.reasonName)) }
        }
        events = Task { await consume() }
    }

    func cancel() { stop(nil) }

    private func consume() async {
        do {
            for try await event in connection.events {
                if stopped { return }
                try request.abortSignal?.throwIfAborted()
                switch event {
                case .opened: continue
                case let .message(message):
                    let data: Data
                    switch message { case let .text(text): data = Data(text.utf8); case let .binary(binary): data = binary }
                    if let raw = try? decodeJSONBody(data), raw.objectValue != nil { handle(raw) }
                case let .closed(info):
                    throw AIStreamingTranscriptionError(provider: "assemblyai.transcription", code: String(info.code),
                        message: "AssemblyAI streaming transcription closed before the session terminated (code \(info.code)\(info.reason.map { ": \($0)" } ?? ""))", closeMetadata: info)
                }
            }
            if !stopped {
                throw AIStreamingTranscriptionError(provider: "assemblyai.transcription", message: "AssemblyAI streaming transcription closed before the session terminated")
            }
        } catch { stop(error) }
    }

    private func handle(_ raw: JSONValue) {
        if request.includeRawChunks { continuation.yield(.raw(raw)) }
        switch raw["type"]?.stringValue {
        case "Begin":
            guard !sessionStarted else { return }
            sessionStarted = true
            sessionID = raw["id"]?.stringValue
            continuation.yield(.streamStart(warnings: warnings))
            sender = Task { await sendAudio() }
        case "Turn":
            let turn = raw["turn_order"]?.intValue ?? 0
            let id = "\(sessionID ?? "session"):\(turn)"
            let text = (raw["transcript"]?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard raw["end_of_turn"] == true else {
                continuation.yield(.transcriptPartial(id: id, text: text))
                return
            }
            guard finalizedTurns.insert(turn).inserted else { return }
            language = raw["language_code"]?.stringValue ?? language
            guard !text.isEmpty else { return }
            let words = (raw["words"]?.arrayValue ?? []).compactMap { word -> TranscriptionSegment? in
                guard let start = word["start"]?.doubleValue, let end = word["end"]?.doubleValue else { return nil }
                return .init(text: word["text"]?.stringValue ?? "", startSecond: start / 1000, endSecond: end / 1000)
            }
            finalText.append(text)
            segments += words
            let metadata = raw["speaker_label"]?.stringValue.map { ["assemblyai": JSONValue.object(["speakerLabel": .string($0)])] } ?? [:]
            continuation.yield(.transcriptFinal(id: id, text: text, startSecond: words.first?.startSecond, endSecond: words.last?.endSecond, providerMetadata: metadata))
        case "Termination":
            terminationSent = true
            let usage = ["audio_duration_seconds", "session_duration_seconds"].reduce(into: [String: JSONValue]()) { usage, key in
                if let value = raw[key], value != .null { usage[key] = value }
            }
            finish(usage)
        case "Error":
            terminationSent = true
            let code = raw["error_code"]?.intValue
            let message = raw["error"]?.stringValue ?? "unknown error"
            if code == 3006, message.range(of: "inactivity", options: .caseInsensitive) != nil { finish([:]); return }
            stop(AIStreamingTranscriptionError(provider: "assemblyai.transcription", code: code.map(String.init), message: message, rawValue: raw))
        default:
            break
        }
    }

    private func sendAudio() async {
        let minBytes = (audio.sampleRate + 49) / 50 * audio.bytesPerSample
        let maxBytes = audio.sampleRate / 10 * audio.bytesPerSample
        var pending = Data()
        do {
            for try await chunk in request.audio where !chunk.isEmpty {
                if stopped { return }
                pending.append(chunk)
                var offset = 0
                while pending.count - offset >= minBytes {
                    let length = min(maxBytes, pending.count - offset)
                    let aligned = length - length % audio.bytesPerSample
                    let start = pending.startIndex + offset
                    sentBytes += aligned
                    try await connection.send(binary: Data(pending[start ..< start + aligned]))
                    if stopped { return }
                    offset += aligned
                }
                if offset > 0 { pending = Data(pending.dropFirst(offset)) }
            }
            if stopped { return }
            if !pending.isEmpty {
                sentBytes += pending.count
                pending.append(Data(repeating: audio.silence, count: minBytes - pending.count))
                try await connection.send(binary: pending)
            }
            guard !stopped, !terminationSent else { return }
            terminationSent = true
            try await connection.send(text: #"{"type":"Terminate"}"#)
        } catch { stop(error) }
    }

    private func finish(_ usage: [String: JSONValue]) {
        let result = StreamingTranscriptionFinish(text: finalText.joined(separator: " "), segments: segments, language: language,
            durationInSeconds: Double(sentBytes) / Double(audio.sampleRate * audio.bytesPerSample), usage: usage.isEmpty ? nil : usage)
        stop(nil, result: result)
    }

    private func stop(_ error: (any Error)?, result: StreamingTranscriptionFinish? = nil) {
        guard !stopped else { return }
        stopped = true
        let terminate = sessionStarted && !terminationSent
        abortHandler?.cancel()
        abortHandler = nil
        events?.cancel()
        sender?.cancel()
        request.audio.cancelFromConsumer()
        if let result { continuation.yield(.finish(result)) }
        continuation.finish(throwing: error)
        Task {
            if terminate { try? await connection.send(text: #"{"type":"Terminate"}"#) }
            await connection.close()
        }
    }
}
