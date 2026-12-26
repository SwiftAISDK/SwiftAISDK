import Foundation
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAITransport

public enum OpenAIRealtimeAPI: Sendable { case live, realtime }

/// Turn-based Realtime with server or short-lived client credentials.
public struct OpenAIRealtimeModel: AIRealtimeModelV4 {
    public let modelID: String
    public var providerID: String { config.providerID + ".realtime" }
    public let capabilities: AIRealtimeModelCapabilities? = .init(
        conversation: .turnBased, transports: [.webSocket], connections: [.clientSecretWebSocket, .serverWebSocket])
    let config: OpenAIModelConfiguration

    public init(modelID: String, config: OpenAIModelConfiguration) {
        self.modelID = modelID
        self.config = config
    }

    public func doCreateClientSecret(_ options: AIRealtimeClientSecretOptions = .init()) async throws -> AIRealtimeClientSecretResult {
        let body = JSONValue.object([
            "session": buildSessionConfig(options.sessionConfig ?? .init()),
            "expires_after": options.expiresAfterSeconds.map { ["anchor": "created_at", "seconds": .number(Double($0))] }
        ])
        let request = try config.request(path: "/realtime/client_secrets", modelID: modelID, body: body, abortSignal: options.abortSignal)
        let response = try await config.transport.send(request)
        let raw = try? response.jsonValue()
        let success = (200..<300).contains(response.statusCode)
        guard success, let token = raw?["value"]?.stringValue,
              raw?["expires_at"] == nil || raw?["expires_at"] == .null || raw?["expires_at"]?.doubleValue != nil else {
            var error = AIAPICallError(provider: providerID, url: request.url.absoluteString, requestBody: body,
                statusCode: response.statusCode, responseHeaders: response.headers,
                responseBody: success ? "Invalid JSON response" : response.bodyText)
            error.message = success ? "Invalid JSON response" : raw?["error"]?["message"]?.stringValue ?? response.bodyText
            throw AIError.apiCall(error)
        }
        return try .init(token: token, url: socketURL(.conversation, client: true), expiresAt: raw?["expires_at"]?.intValue)
    }

    private func socketURL(_ intent: AIRealtimeSessionIntent, client: Bool = false) throws -> String {
        guard var url = URLComponents(string: config.baseURL), url.host != nil,
              url.scheme == "http" || url.scheme == "https" else { throw AIError.invalidURL(config.baseURL) }
        url.scheme = !client && url.scheme == "http" ? "ws" : "wss"
        url.path = client ? "/v1/realtime" : url.path + "/realtime"
        url.fragment = nil
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_.!~*'()"))
        guard let encoded = modelID.addingPercentEncoding(withAllowedCharacters: allowed) else { throw AIError.invalidURL(modelID) }
        url.percentEncodedQuery = intent == .transcription ? "intent=transcription" : "model=" + encoded
        guard let result = url.string else { throw AIError.invalidURL(config.baseURL) }
        return result
    }

    public func getWebSocketConfig(token: String, url: String) -> AIRealtimeWebSocketConfiguration {
        .init(url: url, protocols: ["realtime", "openai-insecure-api-key." + token])
    }

    public func getServerWebSocketConfig() throws -> AIRealtimeWebSocketConfiguration {
        try getServerWebSocketConfig(intent: .conversation)
    }

    public func getServerWebSocketConfig(intent: AIRealtimeSessionIntent) throws -> AIRealtimeWebSocketConfiguration {
        guard config.http.credentialResolver == nil else {
            throw AIError.invalidArgument(argument: "apiKeyProvider", message: "Use getResolvedServerWebSocketConfig() for asynchronous credentials.")
        }
        return try .init(url: socketURL(intent), headers: config.headers)
    }

    public func getResolvedServerWebSocketConfig() async throws -> AIRealtimeWebSocketConfiguration {
        try await getResolvedServerWebSocketConfig(intent: .conversation)
    }

    public func getResolvedServerWebSocketConfig(intent: AIRealtimeSessionIntent) async throws -> AIRealtimeWebSocketConfiguration {
        try await .init(url: socketURL(intent), headers: config.http.resolvedHeaders())
    }

    public func buildSessionConfig(_ config: AIRealtimeSessionConfiguration) -> JSONValue {
        session(config, intent: .conversation)
    }

    public func buildSessionConfig(_ config: AIRealtimeSessionConfiguration, intent: AIRealtimeSessionIntent) throws -> JSONValue {
        if intent == .transcription {
            let unsupported = [("instructions", config.instructions != nil), ("voice", config.voice != nil),
                ("outputModalities", config.outputModalities != nil), ("outputAudioFormat", config.outputAudioFormat != nil),
                ("outputAudioTranscription", config.outputAudioTranscription != nil), ("tools", config.tools != nil)]
            if let key = unsupported.first(where: { $0.1 })?.0 {
                throw AIError.invalidArgument(argument: key, message: "OpenAI realtime transcription sessions do not support '\(key)'.")
            }
        }
        return session(config, intent: intent)
    }

    private func session(_ config: AIRealtimeSessionConfiguration, intent: AIRealtimeSessionIntent) -> JSONValue {
        func format(_ value: AIRealtimeAudioFormat) -> JSONValue {
            .object(["type": .string(value.type), "rate": value.rate.map { .number(Double($0)) }])
        }
        var body: [String: JSONValue] = intent == .conversation
            ? ["type": "realtime", "model": .string(modelID)] : ["type": "transcription"]
        body["instructions"] = config.instructions.map(JSONValue.string)
        body["output_modalities"] = config.outputModalities.map { .array($0.map { .string($0.rawValue) }) }
        var input: [String: JSONValue] = [:], output: [String: JSONValue] = [:]
        input["format"] = config.inputAudioFormat.map(format)
        if let turn = config.turnDetection {
            input["turn_detection"] = turn.type == .disabled ? .null : .object([
                "type": turn.type == .serverVAD ? "server_vad" : "semantic_vad",
                "threshold": turn.threshold.map(JSONValue.number),
                "silence_duration_ms": turn.silenceDurationMilliseconds.map { .number(Double($0)) },
                "prefix_padding_ms": turn.prefixPaddingMilliseconds.map { .number(Double($0)) }
            ])
        }
        if intent == .transcription || config.inputAudioTranscription != nil {
            let value = config.inputAudioTranscription
            input["transcription"] = .object([
                "model": .string(value?.model ?? (intent == .transcription ? modelID : "gpt-realtime-whisper")),
                "language": value?.language.map(JSONValue.string), "prompt": value?.prompt.map(JSONValue.string)
            ])
        }
        output["voice"] = config.voice.map(JSONValue.string)
        output["format"] = config.outputAudioFormat.map(format)
        if !input.isEmpty || !output.isEmpty {
            var audio: [String: JSONValue] = [:]
            if !input.isEmpty { audio["input"] = .object(input) }
            if !output.isEmpty { audio["output"] = .object(output) }
            body["audio"] = .object(audio)
        }
        if let tools = config.tools, !tools.isEmpty {
            body["tools"] = .array(tools.map { .object(["type": .string($0.type), "name": .string($0.name),
                "description": $0.description.map(JSONValue.string), "parameters": $0.parameters]) })
            body["tool_choice"] = "auto"
        }
        return .object(body.merging(config.providerOptions ?? [:]) { _, custom in custom })
    }

    public func serializeClientEvent(_ event: AIRealtimeClientEvent) async throws -> AIRealtimeWireMessage? {
        try await serializeClientEvent(event, intent: .conversation)
    }

    public func serializeClientEvent(_ event: AIRealtimeClientEvent, intent: AIRealtimeSessionIntent) async throws -> AIRealtimeWireMessage? {
        var body: [String: JSONValue] = [:]
        switch event {
        case let .sessionUpdate(config), let .sessionUpdateWithEventID(config, _):
            body = ["type": "session.update", "session": try buildSessionConfig(config, intent: intent)]
            if case let .sessionUpdateWithEventID(_, id) = event { body["event_id"] = .string(id) }
        case let .inputAudioAppend(audio), let .inputAudioAppendWithEventID(audio, _):
            body = ["type": "input_audio_buffer.append", "audio": .string(audio)]
            if case let .inputAudioAppendWithEventID(_, id) = event { body["event_id"] = .string(id) }
        case .inputAudioCommit: body["type"] = "input_audio_buffer.commit"
        case .inputAudioClear: body["type"] = "input_audio_buffer.clear"
        case .conversationItemCreate(let item):
            body["type"] = "conversation.item.create"
            switch item {
            case .textMessage(let text):
                body["item"] = ["type": "message", "role": "user", "content": [["type": "input_text", "text": .string(text)]]]
            case .audioMessage(let audio):
                body["item"] = ["type": "message", "role": "user", "content": [["type": "input_audio", "audio": .string(audio)]]]
            case let .functionCallOutput(id, _, output):
                body["item"] = ["type": "function_call_output", "call_id": .string(id), "output": .string(output)]
            }
        case let .conversationItemTruncate(id, index, end):
            body = ["type": "conversation.item.truncate", "item_id": .string(id), "content_index": .number(Double(index)),
                    "audio_end_ms": .number(Double(end))]
        case .responseCreate(let options):
            body["type"] = "response.create"
            if let options {
                body["response"] = .object(["output_modalities": options.modalities.map { .array($0.map(JSONValue.string)) },
                    "instructions": options.instructions.map(JSONValue.string), "metadata": options.metadata.map(JSONValue.object)])
            }
        case .responseCancel: body["type"] = "response.cancel"
        case .inputVideoAppend, .sessionStart, .sessionClose, .inputAudioMute, .inputAudioUnmute, .contextAppend: return nil
        }
        return .json(.object(body))
    }

    public func parseServerEvent(_ raw: JSONValue) -> [AIRealtimeServerEvent] {
        let type = raw["type"]?.stringValue ?? "unknown"
        let response = raw["response_id"]?.stringValue ?? ""
        let item = raw["item_id"]?.stringValue ?? raw["item"]?["id"]?.stringValue ?? ""
        let delta = raw["delta"]?.stringValue ?? ""
        let transcript = raw["transcript"]?.stringValue
        switch type {
        case "session.updated": return [.sessionUpdated(raw: raw)]
        case "session.created": return [.sessionCreated(sessionID: raw["session"]?["id"]?.stringValue, raw: raw)]
        case "input_audio_buffer.speech_started": return [.speechStarted(itemID: raw["item_id"]?.stringValue, raw: raw)]
        case "input_audio_buffer.speech_stopped": return [.speechStopped(itemID: raw["item_id"]?.stringValue, raw: raw)]
        case "input_audio_buffer.committed":
            return [.audioCommitted(itemID: raw["item_id"]?.stringValue, previousItemID: raw["previous_item_id"]?.stringValue, raw: raw)]
        case "conversation.item.added": return [.conversationItemAdded(itemID: item, item: raw["item"] ?? .null, raw: raw)]
        case "conversation.item.input_audio_transcription.completed":
            return [.inputTranscriptionCompleted(itemID: item, transcript: transcript ?? "", raw: raw)]
        case "response.created": return [.responseCreated(responseID: raw["response"]?["id"]?.stringValue ?? response, raw: raw)]
        case "response.done":
            return [.responseDone(responseID: raw["response"]?["id"]?.stringValue ?? response,
                                  status: raw["response"]?["status"]?.stringValue ?? "completed", raw: raw)]
        case "response.output_item.added": return [.outputItemAdded(responseID: response, itemID: item, raw: raw)]
        case "response.output_item.done": return [.outputItemDone(responseID: response, itemID: item, raw: raw)]
        case "response.content_part.added": return [.contentPartAdded(responseID: response, itemID: item, raw: raw)]
        case "response.content_part.done": return [.contentPartDone(responseID: response, itemID: item, raw: raw)]
        case "response.output_audio.delta": return [.audioDelta(responseID: response, itemID: item, delta: delta, raw: raw)]
        case "response.output_audio.done": return [.audioDone(responseID: response, itemID: item, raw: raw)]
        case "response.output_audio_transcript.delta": return [.audioTranscriptDelta(responseID: response, itemID: item, delta: delta, raw: raw)]
        case "response.output_audio_transcript.done": return [.audioTranscriptDone(responseID: response, itemID: item, transcript: transcript, raw: raw)]
        case "response.output_text.delta": return [.textDelta(responseID: response, itemID: item, delta: delta, raw: raw)]
        case "response.output_text.done": return [.textDone(responseID: response, itemID: item, text: raw["text"]?.stringValue, raw: raw)]
        case "response.function_call_arguments.delta":
            return [.functionCallArgumentsDelta(responseID: response, itemID: item,
                callID: raw["call_id"]?.stringValue ?? "", delta: delta, raw: raw)]
        case "response.function_call_arguments.done":
            return [.functionCallArgumentsDone(responseID: response, itemID: item,
                callID: raw["call_id"]?.stringValue ?? "", name: raw["name"]?.stringValue ?? "",
                arguments: raw["arguments"]?.stringValue ?? "", raw: raw)]
        case "error":
            let error = raw["error"]
            let message = error?["message"]?.stringValue ?? raw["message"]?.stringValue ?? "Unknown error"
            let code = error?["code"]?.stringValue ?? raw["code"]?.stringValue
            if let id = error?["event_id"]?.stringValue {
                return [.correlatedError(message: message, code: code, clientEventID: id, raw: raw)]
            }
            return [.error(message: message, code: code, raw: raw)]
        default: return [.custom(rawType: type, raw: raw)]
        }
    }
}
