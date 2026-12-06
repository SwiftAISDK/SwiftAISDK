import Foundation
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAITransport

func streamDeepgramSpeech(_ request: StreamingSpeechRequest, modelID: String, http: AIProviderHTTPClient,
                         webSocketTransport: any AIDuplexWebSocketTransport,
                         keepaliveNanoseconds: UInt64 = 30_000_000_000) async throws -> StreamingSpeechModelResult {
    var handedOff = false
    defer { if !handedOff { request.text.cancelFromConsumer() } }
    try Task.checkCancellation()
    try request.abortSignal?.throwIfAborted()
    let rawOptions = request.providerOptions["deepgram"] ?? .null
    guard rawOptions == .null || rawOptions.objectValue != nil else {
        throw AIError.invalidArgument(argument: "providerOptions.deepgram", message: "Deepgram provider options must be an object.")
    }
    let options = try deepgramValidateSpeechProviderOptions(rawOptions.objectValue ?? [:]).filter { $0.value != .null }
    if options["callback"] != nil {
        throw AIError.invalidArgument(argument: "providerOptions.deepgram.callback", message: "Deepgram streaming speech delivers audio over the WebSocket, so `providerOptions.deepgram.callback` is not supported.")
    }

    let flux = isDeepgramFluxSpeechModel(modelID)
    var warnings: [AIWarning] = []
    let voiceModel = try deepgramComposeVoice(modelID, voice: request.voice, language: request.language, warnings: &warnings)
    if !flux, voiceModel.range(of: #"\Aaura-(?:2-)?[a-z]+-[a-z]{2}\z"#, options: .regularExpression) == nil {
        throw AIError.invalidArgument(argument: "modelID", message: "Deepgram streaming speech requires a Flux TTS or Aura voice (e.g. 'flux' or 'aura-2' with a voice); \"\(deepgramWarningValue(voiceModel))\" is not one. Use generateSpeech instead.")
    }
    if let warning = deepgramIgnoredVoiceWarning(modelID: modelID, composed: voiceModel, voice: request.voice) { warnings.append(warning) }
    if let warning = deepgramIgnoredLanguageWarning(modelID: modelID, composed: voiceModel, language: request.language) { warnings.append(warning) }
    let outputType = request.outputFormat?.mediaType ?? "audio/pcm"
    let formats = ["audio/pcm": "linear16", "audio/pcmu": "mulaw", "audio/pcma": "alaw"]
    let rate = request.outputFormat?.sampleRate ?? (outputType == "audio/pcm" ? 24000 : 8000)
    let rates = outputType == "audio/pcm" ? deepgramLinear16Rates(flux: flux) : [8000, 16000]
    guard let encoding = formats[outputType], rates.contains(rate) else {
        throw AIError.invalidArgument(argument: "outputFormat", message: "Deepgram streaming speech emits raw audio only: audio/pcm at \(deepgramLinear16Rates(flux: flux).map(String.init).joined(separator: ", ")) Hz, or audio/pcmu or audio/pcma at 8000 or 16000 Hz.")
    }
    let format = AIStreamingAudioFormat(mediaType: outputType, sampleRate: rate)
    for option in ["encoding", "container", "sampleRate", "bitRate", "callbackMethod"] where options[option] != nil {
        warnings.append(.init(type: "unsupported", feature: "providerOptions.deepgram.\(option)",
            message: "This option is not supported for Deepgram streaming speech. The audio format is selected with `outputFormat`."))
    }
    if let instructions = request.instructions, !instructions.isEmpty {
        warnings.append(.init(type: "unsupported", feature: "instructions", message: "Deepgram TTS does not support instructions. Instructions parameter was ignored."))
    }
    var url = try deepgramSocketURL(http: http, modelID: modelID, path: flux ? "/v2/speak" : "/v1/speak")
    var query = url.queryItems ?? []
    query += [.init(name: "model", value: voiceModel), .init(name: "encoding", value: encoding), .init(name: "sample_rate", value: String(rate))]
    if let speed = request.speed { query.append(.init(name: "speed", value: jsonScalarString(.number(speed)))) }
    if let expressivity = options["expressivity"] {
        if flux { query.append(.init(name: "expressivity", value: jsonScalarString(expressivity))) }
        else { warnings.append(deepgramExpressivityWarning(modelID)) }
    }
    if let optOut = options["mipOptOut"] { query.append(.init(name: "mip_opt_out", value: jsonScalarString(optOut))) }
    if let tag = options["tag"] {
        query += (tag.arrayValue ?? [tag]).compactMap { value in value.stringValue.map { .init(name: "tag", value: $0) } }
    }
    url.percentEncodedQuery = query.map { "\(urlQueryEncode($0.name))=\(urlQueryEncode($0.value ?? ""))" }.joined(separator: "&")
    guard let endpoint = url.url else { throw AIError.invalidArgument(argument: "baseURL", message: "Invalid Deepgram WebSocket URL.") }
    let handshake = try await deepgramSocketRequest(endpoint: endpoint, http: http, headers: request.headers, abortSignal: request.abortSignal)
    let connection = try await webSocketTransport.connect(handshake)
    let timestamp = Date()
    let family = ["flux-", "aura-2-", "aura-"].first { voiceModel.hasPrefix($0) } ?? ""
    let suffix = voiceModel.dropFirst(family.count)
    let voice = suffix.lastIndex(of: "-").map { String(suffix[..<$0]) } ?? ""
    let session = DeepgramSpeechSession(connection: connection, request: request, warnings: warnings, format: format,
        modelID: modelID, voice: voice, flux: flux, timestamp: timestamp, keepaliveNanoseconds: keepaliveNanoseconds)
    let lifetime = DeepgramSpeechLifetime(session)
    let stream = AsyncThrowingStream<StreamingSpeechPart, Error>(unfolding: {
        try await withTaskCancellationHandler {
            try await lifetime.session.next()
        } onCancel: {
            lifetime.cancel()
        }
    })
    await session.start()
    handedOff = true
    return StreamingSpeechModelResult(stream: stream, requestMetadata: .init(body: .string(endpoint.absoluteString), url: endpoint.absoluteString),
        responseMetadata: .init(timestamp: timestamp, modelID: modelID), cancel: { lifetime.cancel() })
}

/// Cancels a dropped output iterator even when no read is pending.
private final class DeepgramSpeechLifetime: Sendable {
    let session: DeepgramSpeechSession
    init(_ session: DeepgramSpeechSession) { self.session = session }
    deinit { cancel() }
    func cancel() { let session = session; Task { await session.cancel() } }
}

private actor DeepgramSpeechSession {
    let connection: any AIDuplexWebSocketConnection
    let request: StreamingSpeechRequest
    let warnings: [AIWarning]
    let format: AIStreamingAudioFormat
    let modelID: String
    let voice: String
    let flux: Bool
    let timestamp: Date
    let keepaliveNanoseconds: UInt64
    private let audioBudget = 1024 * 1024
    private var parts: [StreamingSpeechPart] = []
    private var consumed = 0
    private var bufferedAudio = 0
    private var outputWaiter: CheckedContinuation<Void, Never>?
    private var audioDrain: CheckedContinuation<Void, Never>?
    private var eventTask: Task<Void, Never>?
    private var textTask: Task<Void, Never>?
    private var keepaliveTask: Task<Void, Never>?
    private var abortRegistration: AIAbortHandlerRegistration?
    private var opened = false
    private var closed = false
    private var failure: (any Error)?
    private var closeSent = false
    private var awaitingFlush = false
    private var lastSend = DispatchTime.now().uptimeNanoseconds
    private var sentCharacters = 0
    private var requestID: String?
    private var modelName: String?

    init(connection: any AIDuplexWebSocketConnection, request: StreamingSpeechRequest, warnings: [AIWarning], format: AIStreamingAudioFormat,
         modelID: String, voice: String, flux: Bool, timestamp: Date, keepaliveNanoseconds: UInt64) {
        self.connection = connection; self.request = request; self.warnings = warnings; self.format = format
        self.modelID = modelID; self.voice = voice; self.flux = flux; self.timestamp = timestamp
        self.keepaliveNanoseconds = keepaliveNanoseconds
    }

    func start() {
        if Task.isCancelled { finish(CancellationError()); return }
        abortRegistration = request.abortSignal?.addAbortHandler { [weak self, signal = request.abortSignal] reason in
            Task { await self?.finish(AIAbortError(reason: reason, reasonName: signal?.reasonName)) }
        }
        eventTask = Task { await consume() }
    }

    func cancel() { finish(AIAbortError(reason: "Speech stream was cancelled.")) }

    func next() async throws -> StreamingSpeechPart? {
        try Task.checkCancellation()
        while consumed == parts.count && !closed {
            await withCheckedContinuation { outputWaiter = $0 }
            try Task.checkCancellation()
        }
        if let failure { throw failure }
        guard consumed < parts.count else { return nil }
        let part = parts[consumed]
        consumed += 1
        if consumed == parts.count { parts.removeAll(keepingCapacity: true); consumed = 0 }
        else if consumed >= 128 && consumed >= parts.count / 2 { parts.removeFirst(consumed); consumed = 0 }
        if case let .audio(_, audio, _, _) = part {
            bufferedAudio -= audio.count
            if bufferedAudio < audioBudget { audioDrain?.resume(); audioDrain = nil }
        }
        return part
    }

    private func enqueue(_ part: StreamingSpeechPart) {
        if case let .audio(_, audio, _, _) = part { bufferedAudio += audio.count }
        parts.append(part)
        outputWaiter?.resume()
        outputWaiter = nil
    }

    private func consume() async {
        do {
            for try await event in connection.events {
                guard !closed else { return }
                try request.abortSignal?.throwIfAborted()
                switch event {
                case .opened:
                    guard !opened else { continue }
                    opened = true
                    lastSend = DispatchTime.now().uptimeNanoseconds
                    enqueue(.streamStart(warnings: warnings))
                    textTask = Task { await sendText() }
                    if flux { keepaliveTask = Task { await keepalive() } }
                case let .message(.binary(data)):
                    if !data.isEmpty { enqueue(.audio(audio: data, audioFormat: format)) }
                case let .message(.text(text)):
                    try await handle(decodeJSONBody(Data(text.utf8)))
                case let .closed(info):
                    if !flux, closeSent, info.code == 1000 { completeSpeech() }
                    else {
                        throw streamError("Deepgram speech stream closed before completion (\(info.code))\(info.reason.flatMap { $0.isEmpty ? nil : ": \($0)" } ?? ".")")
                    }
                    return
                }
            }
            if !closed { throw streamError("Deepgram speech stream closed before completion.") }
        } catch { finish(error) }
    }

    private func handle(_ raw: JSONValue) async throws {
        guard let type = raw["type"]?.stringValue else { throw streamError("Invalid Deepgram speech stream event.", raw: raw) }
        if request.includeRawChunks { enqueue(.raw(raw)) }
        switch type {
        case "Metadata" where !flux, "Connected" where flux:
            requestID = raw["request_id"]?.stringValue
            modelName = raw["model_name"]?.stringValue
            enqueue(.responseMetadata(.init(timestamp: timestamp, modelID: modelID, body: raw)))
        case "Flushed" where !flux, "SpeechMetadata" where flux:
            if awaitingFlush { awaitingFlush = false; try await sendClose() }
        case "SessionMetadata" where flux:
            completeSpeech(raw)
        case "Warning" where !flux:
            enqueue(.error(streamError("Deepgram speech stream warning: \(raw["description"]?.stringValue ?? raw["code"]?.stringValue ?? "unknown warning")", raw: raw)))
        case "Error":
            throw streamError("Deepgram speech stream error: \(raw["description"]?.stringValue ?? raw["code"]?.stringValue ?? "unknown error")", raw: raw)
        default:
            break
        }
    }

    private func sendText() async {
        do {
            for try await part in request.text {
                if closed { return }
                if let other = part.voice?.trimmingCharacters(in: .whitespacesAndNewlines), other != voice {
                    throw AIError.invalidArgument(argument: "text", message: "Deepgram streaming speech uses a single voice per stream (\"\(voice)\"); a text part requested \"\(other)\".")
                }
                if part.text.isEmpty { continue }
                while !closed && bufferedAudio >= audioBudget { await withCheckedContinuation { audioDrain = $0 } }
                if closed { return }
                sentCharacters += part.text.unicodeScalars.count
                try await send(["type": "Speak", "text": .string(part.text)])
            }
            if closed { return }
            if sentCharacters > 0 { awaitingFlush = true; try await send(["type": "Flush"]) }
            else { try await sendClose() }
        } catch { finish(error) }
    }

    private func sendClose() async throws {
        guard !closeSent else { return }
        closeSent = true
        keepaliveTask?.cancel()
        try await send(["type": "Close"])
    }

    private func send(_ frame: JSONValue) async throws {
        try Task.checkCancellation()
        try request.abortSignal?.throwIfAborted()
        lastSend = DispatchTime.now().uptimeNanoseconds
        try await connection.send(text: String(decoding: try encodeJSONBody(frame), as: UTF8.self))
    }

    private func keepalive() async {
        do {
            while !closed && !closeSent {
                let idle = DispatchTime.now().uptimeNanoseconds - lastSend
                if idle < keepaliveNanoseconds { try await Task.sleep(nanoseconds: keepaliveNanoseconds - idle) }
                guard !closed, !closeSent, DispatchTime.now().uptimeNanoseconds - lastSend >= keepaliveNanoseconds else { continue }
                try await send(["type": "Configure"])
            }
        } catch is CancellationError {} catch { finish(error) }
    }

    private func completeSpeech(_ raw: JSONValue? = nil) {
        let count = raw?["total_billable_character_count"]?.doubleValue
        var usage: [String: JSONValue] = ["inputCharacters": .number(count ?? Double(sentCharacters))]
        var providerMetadata: [String: JSONValue] = [:]
        if let modelName { providerMetadata["modelName"] = .string(modelName) }
        if let requestID { providerMetadata["requestId"] = .string(requestID) }
        if let count { providerMetadata["charCount"] = .number(count) }
        if let raw {
            let fields = ["total_audio_duration_ms", "total_input_character_count", "total_billable_character_count"]
            usage["raw"] = .object(raw.objectValue?.filter { fields.contains($0.key) && $0.value != .null } ?? [:])
        }
        enqueue(.finish(usage: usage, providerMetadata: ["deepgram": .object(providerMetadata)]))
        finish(nil)
    }

    private func streamError(_ message: String, raw: JSONValue? = nil) -> AIStreamingSpeechError {
        .init(provider: "deepgram.speech", message: message, rawValue: raw)
    }

    private func finish(_ error: (any Error)?) {
        guard !closed else { return }
        closed = true
        failure = error
        if error != nil { parts = []; consumed = 0; bufferedAudio = 0 }
        outputWaiter?.resume(); outputWaiter = nil
        audioDrain?.resume(); audioDrain = nil
        abortRegistration?.cancel(); abortRegistration = nil
        eventTask?.cancel(); textTask?.cancel(); keepaliveTask?.cancel()
        request.text.cancelFromConsumer()
        Task { await connection.close() }
    }
}
