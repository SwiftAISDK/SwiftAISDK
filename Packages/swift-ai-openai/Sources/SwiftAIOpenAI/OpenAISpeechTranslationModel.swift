import Foundation
import SwiftAIProvider
import SwiftAITransport

public struct OpenAISpeechTranslationModel: SpeechTranslationModel {
    public let modelID: String
    public var providerID: String { config.providerID }
    private let config: OpenAIModelConfiguration

    public init(modelID: String, config: OpenAIModelConfiguration) {
        self.modelID = modelID
        self.config = config
    }

    public func stream(_ request: SpeechTranslationRequest) async throws -> SpeechTranslationModelResult {
        do {
            try request.abortSignal?.throwIfAborted()
            guard !request.targetLanguage.isEmpty else {
                throw AIError.invalidArgument(argument: "targetLanguage", message: "A target language is required for \(modelID).")
            }
            guard request.inputAudioFormat.mediaType == "audio/pcm",
                  request.inputAudioFormat.sampleRate == nil || request.inputAudioFormat.sampleRate == 24_000 else {
                throw AIError.invalidArgument(argument: "inputAudioFormat", message: "OpenAI Realtime translation supports 24kHz 16-bit PCM input audio.")
            }
            if let options = request.providerOptions["openai"], options != .null, options.objectValue == nil {
                throw AIError.invalidArgument(argument: "providerOptions.openai", message: "Expected an object.")
            }
            var warnings: [AIWarning] = []
            if request.sourceLanguage != nil {
                warnings.append(AIWarning(type: "unsupported", feature: "sourceLanguage",
                                          message: "The OpenAI Realtime translation API auto-detects the source language and does not accept a source language."))
            }
            if request.outputAudioFormat != nil {
                warnings.append(AIWarning(type: "unsupported", feature: "outputAudioFormat",
                                          message: "The OpenAI Realtime translation API always outputs 24kHz 16-bit PCM audio and does not accept an output audio format."))
            }
            let update: JSONValue = ["type": "session.update", "session": ["audio": [
                "input": ["transcription": ["model": "gpt-realtime-whisper"], "noise_reduction": .null],
                "output": ["language": .string(request.targetLanguage)]
            ]]]
            let endpoint = try config.url(modelID, "/realtime/translations")
            guard var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false) else {
                throw AIError.invalidURL(endpoint.absoluteString)
            }
            components.scheme = components.scheme == "http" ? "ws" : "wss"
            components.queryItems = (components.queryItems ?? []).filter { $0.name != "model" }
                + [URLQueryItem(name: "model", value: modelID)]
            guard let url = components.url else { throw AIError.invalidURL(endpoint.absoluteString) }
            var headers = normalizeHeaders(try await config.http.resolvedHeaders(request.headers))
            var protocols = ["realtime"]
            if let authorization = headers["authorization"] {
                let fields = authorization.split(maxSplits: 1, whereSeparator: \.isWhitespace)
                if fields.count == 2, fields[0].lowercased() == "bearer" {
                    protocols.append("openai-insecure-api-key.\(fields[1])")
                    headers.removeValue(forKey: "authorization")
                }
            }
            let connection = try await config.webSocketTransport.connect(
                .init(url: url, headers: headers, protocols: protocols, abortSignal: request.abortSignal)
            )
            let session = OpenAISpeechTranslationSession(request: request, update: update, warnings: warnings, connection: connection)
            return SpeechTranslationModelResult(
                stream: await session.start(),
                requestMetadata: AIRequestMetadata(body: update, headers: request.headers),
                responseMetadata: AIResponseMetadata(timestamp: Date(), modelID: modelID),
                cancel: { Task { await session.cancel() } }
            )
        } catch {
            request.audio.cancelFromConsumer()
            throw error
        }
    }
}

private actor OpenAISpeechTranslationSession {
    private let request: SpeechTranslationRequest
    private let update: JSONValue
    private let warnings: [AIWarning]
    private let connection: any AIDuplexWebSocketConnection
    private var continuation: AsyncThrowingStream<SpeechTranslationPart, Error>.Continuation?
    private var events: Task<Void, Never>?
    private var audio: Task<Void, Never>?
    private var abort: AIAbortHandlerRegistration?
    private var source = ""
    private var translation = ""
    private var finished = false

    init(request: SpeechTranslationRequest, update: JSONValue, warnings: [AIWarning], connection: any AIDuplexWebSocketConnection) {
        self.request = request
        self.update = update
        self.warnings = warnings
        self.connection = connection
    }

    func start() -> AsyncThrowingStream<SpeechTranslationPart, Error> {
        let pipe = AsyncThrowingStream<SpeechTranslationPart, Error>.makeStream()
        continuation = pipe.continuation
        pipe.continuation.onTermination = { [weak self] termination in
            if case .cancelled = termination { Task { await self?.cancel() } }
        }
        abort = request.abortSignal?.addAbortHandler { [weak self, weak signal = request.abortSignal] reason in
            Task { await self?.stop(error: AIAbortError(reason: reason, reasonName: signal?.reasonName)) }
        }
        events = Task { await receive() }
        return pipe.stream
    }

    func cancel() async { await stop() }

    private func receive() async {
        do {
            for try await event in connection.events {
                guard !finished else { return }
                switch event {
                case .opened:
                    guard audio == nil else { continue }
                    continuation?.yield(.streamStart(warnings: warnings))
                    try await send(update)
                    guard !finished else { return }
                    audio = Task { await sendAudio() }
                case let .message(message):
                    let data: Data
                    switch message {
                    case let .text(text): data = Data(text.utf8)
                    case let .binary(bytes): data = bytes
                    }
                    if let value = try? decodeJSONBody(data) { await handle(value) }
                case let .closed(close):
                    throw AISpeechTranslationStreamError("OpenAI realtime translation WebSocket closed unexpectedly before finishing", closeMetadata: close)
                }
            }
            if !finished { throw AISpeechTranslationStreamError("OpenAI realtime translation WebSocket closed unexpectedly before finishing (code unknown).") }
        } catch {
            await stop(error: error)
        }
    }

    private func handle(_ value: JSONValue) async {
        if request.includeRawChunks { continuation?.yield(.raw(value)) }
        let delta = value["delta"]?.stringValue ?? ""
        switch value["type"]?.stringValue {
        case "session.output_audio.delta":
            if let data = Data(base64Encoded: delta), !data.isEmpty {
                continuation?.yield(.audio(audio: data, format: .init(mediaType: "audio/pcm", sampleRate: 24_000)))
            }
        case "session.output_transcript.delta":
            translation += delta
            continuation?.yield(.outputTextDelta(delta: delta))
        case "session.input_transcript.delta":
            source += delta
            continuation?.yield(.sourceTranscriptDelta(delta: delta))
        case "session.closed":
            if !source.isEmpty { continuation?.yield(.sourceTranscriptFinal(text: source)) }
            if !translation.isEmpty { continuation?.yield(.outputTextFinal(text: translation)) }
            continuation?.yield(.finish(.init(sourceText: source, outputText: translation)))
            await stop()
        case "error":
            continuation?.yield(.error(AISpeechTranslationStreamError(value["error"]?["message"]?.stringValue ?? "OpenAI realtime error")))
        default: break
        }
    }

    private func sendAudio() async {
        do {
            for try await chunk in request.audio {
                guard !finished else { return }
                try await send(["type": "session.input_audio_buffer.append", "audio": .string(chunk.base64EncodedString())])
            }
            if !finished { try await send(["type": "session.close"]) }
        } catch { await stop(error: error) }
    }

    private func send(_ value: JSONValue) async throws {
        try await connection.send(text: String(decoding: encodeJSONBody(value), as: UTF8.self))
    }

    private func stop(error: (any Error)? = nil) async {
        guard !finished else { return }
        finished = true
        abort?.cancel()
        request.audio.cancelFromConsumer()
        audio?.cancel()
        // The event loop may be the caller. Close before cancelling its task.
        await connection.close()
        events?.cancel()
        continuation?.finish(throwing: error)
        continuation = nil
    }
}
