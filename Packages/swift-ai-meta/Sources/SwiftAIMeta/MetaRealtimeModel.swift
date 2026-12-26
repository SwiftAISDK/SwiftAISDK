import Foundation
import SwiftAIProvider
import SwiftAITransport

/// Server-owned voice connection. The initial session update contains the API key.
public struct MetaRealtimeModel: AIRealtimeModelV4, AIRealtimeModelV4ValidationHooks {
    public let providerID = "meta.realtime"
    public let modelID: String
    let settings: MetaProviderSettings
    public var capabilities: AIRealtimeModelCapabilities? {
        .init(conversation: .turnBased, transports: [.webSocket], connections: [.serverWebSocket],
              startup: .sessionUpdate, finalization: .transportClose)
    }

    public func getServerWebSocketConfig() throws -> AIRealtimeWebSocketConfiguration {
        guard var components = URLComponents(string: settings.baseURL + "/voice/realtime"),
              components.host != nil, let scheme = components.scheme, ["http", "https"].contains(scheme) else {
            throw AIError.invalidArgument(argument: "baseURL", message: "Expected an HTTP(S) Meta API URL.")
        }
        components.scheme = scheme == "http" ? "ws" : "wss"
        guard let url = components.url else { throw AIError.invalidArgument(argument: "baseURL", message: "Invalid Meta URL.") }
        var headers = normalizeHeaders(settings.headers)
        headers.removeValue(forKey: "authorization")
        return .init(url: url.absoluteString, headers: withUserAgentSuffix(headers, "ai-sdk-meta/3.0.10"))
    }

    public func getWebSocketConfig(token: String, url: String) -> AIRealtimeWebSocketConfiguration {
        .init(url: url)
    }

    public func getValidatedWebSocketConfig(token: String, url: String) throws -> AIRealtimeWebSocketConfiguration {
        throw AIError.invalidArgument(argument: "model", message: "Meta realtime requires a server-owned connection.")
    }

    public func buildSessionConfig(_ config: AIRealtimeSessionConfiguration) -> JSONValue {
        (try? buildValidatedSessionConfig(config)) ?? .null
    }

    public func buildSessionConfig(_ config: AIRealtimeSessionConfiguration, intent: AIRealtimeSessionIntent) throws -> JSONValue {
        guard intent == .conversation else {
            throw AIError.invalidArgument(argument: "intent", message: "Meta realtime does not support transcription.")
        }
        return try buildValidatedSessionConfig(config)
    }

    public func buildValidatedSessionConfig(_ config: AIRealtimeSessionConfiguration) throws -> JSONValue {
        guard config.tools?.isEmpty != false, config.outputModalities == nil || config.outputModalities == [.audio] else {
            throw AIError.invalidArgument(argument: "session", message: "Meta realtime supports audio replies and delegation instead of session tools.")
        }
        for transcription in [config.inputAudioTranscription, config.outputAudioTranscription].compactMap({ $0 }) {
            guard transcription == .init() else {
                throw AIError.invalidArgument(argument: "transcription", message: "Both sides are always transcribed.")
            }
        }
        for (name, format) in [("inputAudioFormat", config.inputAudioFormat), ("outputAudioFormat", config.outputAudioFormat)] {
            if let format, format.type != "audio/pcm" || (format.rate ?? 24000) != 24000 {
                throw AIError.invalidArgument(argument: name, message: "Meta realtime supports only audio/pcm at 24000 Hz.")
            }
        }
        let options = config.providerOptions?["meta"]?.objectValue ?? [:]
        let allowed = Set(["createResponse", "maxOutputTokens", "delegation", "delegationInstructions", "preseededHistory", "safetyIdentifier"])
        guard Set(options.keys).isSubset(of: allowed),
              options["createResponse"] == nil || options["createResponse"]?.boolValue != nil,
              options["maxOutputTokens"] == nil || (options["maxOutputTokens"]?.intValue ?? 0) > 0 &&
                options["maxOutputTokens"]?.doubleValue?.rounded() == options["maxOutputTokens"]?.doubleValue,
              options["safetyIdentifier"] == nil || options["safetyIdentifier"]?.stringValue?.isEmpty == false,
              options["delegationInstructions"] == nil || options["delegationInstructions"]?.stringValue != nil,
              options["preseededHistory"] == nil || options["preseededHistory"]?.arrayValue?.allSatisfy({
                  ["user", "assistant", "developer"].contains($0["role"]?.stringValue ?? "") &&
                  $0["text"]?.stringValue != nil && $0.objectValue?.count == 2
              }) == true else {
            throw AIError.invalidArgument(argument: "providerOptions.meta", message: "Invalid Meta realtime options.")
        }
        let format: JSONValue = ["type": "audio/pcm", "rate": 24000]
        let turn = try turnDetection(config.turnDetection, create: options["createResponse"])
        return .object([
            "instructions": config.instructions.map(JSONValue.string),
            "audio": [
                "input": .object(["format": format, "turn_detection": turn]),
                "output": .object(["format": format, "voice": config.voice.map(JSONValue.string)])
            ],
            "max_output_tokens": options["maxOutputTokens"], "delegation": try delegation(options["delegation"]),
            "delegation_instructions": options["delegationInstructions"], "preseeded_history": options["preseededHistory"],
            "safety_identifier": options["safetyIdentifier"]
        ])
    }

    private func turnDetection(_ turn: AIRealtimeTurnDetectionConfiguration?, create: JSONValue?) throws -> JSONValue? {
        guard turn != nil || create != nil else { return nil }
        guard turn?.type != .semanticVAD, turn?.threshold == nil, turn?.prefixPaddingMilliseconds == nil else {
            throw AIError.invalidArgument(argument: "turnDetection", message: "Meta supports manual endpointing and server VAD with silence duration only.")
        }
        let manual = turn?.type == .disabled
        let delay = manual ? nil : turn?.silenceDurationMilliseconds
        if let delay, ![200, 400, 600, 800, 1000].contains(delay) {
            throw AIError.invalidArgument(argument: "turnDetection.silenceDurationMs", message: "Meta realtime supports a silence duration of 200, 400, 600, 800, 1000 ms.")
        }
        return [
            "create_response": create ?? true,
            "vad_settings": .object(["type": manual ? "manual_endpointing" : "native_vad",
                                     "endpointing_delay_ms": delay.map { .number(Double($0)) }])
        ]
    }

    private func delegation(_ value: JSONValue?) throws -> JSONValue? {
        guard let value else { return nil }
        if value == ["type": "client"] { return ["type": "CLIENT"] }
        let effort = value["reasoningEffort"]
        guard value["type"] == "responses", let fields = value.objectValue,
              Set(fields.keys).isSubset(of: ["type", "model", "instructions", "reasoningEffort", "tools"]),
              fields["model"] == nil || fields["model"]?.stringValue?.isEmpty == false,
              fields["instructions"] == nil || fields["instructions"]?.stringValue != nil,
              effort == nil || ["low", "medium", "high", "xhigh", "max"].contains(effort?.stringValue ?? ""),
              fields["tools"] == nil || fields["tools"]?.arrayValue?.allSatisfy({ $0 == ["type": "web_search"] }) == true else {
            throw AIError.invalidArgument(argument: "providerOptions.meta.delegation", message: "Expected client or Responses delegation with web search.")
        }
        return ["type": "RESPONSES", "responses": .object([
            "model": fields["model"], "instructions": fields["instructions"], "tools": fields["tools"],
            "reasoning": effort.map { ["effort": $0] }
        ])]
    }

    public func serializeClientEvent(_ event: AIRealtimeClientEvent) async throws -> AIRealtimeWireMessage? {
        func envelope(_ type: String, id: String? = nil, fields: [String: JSONValue] = [:]) -> AIRealtimeWireMessage {
            var message = fields
            message["type"] = .string(type)
            return .json(.object(["type": .string(type), "event_id": id.map(JSONValue.string), "message": .object(message)]))
        }
        switch event {
        case let .sessionUpdate(config), let .sessionUpdateWithEventID(config, _):
            let session = try buildValidatedSessionConfig(config)
            return .json(["model": .string(modelID), "authorization": ["access_token": .string(try await settings.key())], "session": session])
        case let .inputAudioAppend(audio):
            return envelope("input_audio_buffer.append", fields: ["audio": .string(audio)])
        case let .inputAudioAppendWithEventID(audio, id):
            return envelope("input_audio_buffer.append", id: id, fields: ["audio": .string(audio)])
        case .inputAudioCommit: return envelope("input_audio_buffer.commit")
        case .responseCancel: return envelope("response.cancel")
        case let .responseCreate(options) where options == nil || options == .init():
            return envelope("response.create")
        case let .contextAppend(content, delegationID, id, _):
            let item = JSONValue.object([
                "type": delegationID == nil ? "instruction" : "commentary",
                "role": delegationID == nil ? "developer" : "delegation_output",
                "delegation_id": delegationID.map(JSONValue.string),
                "content": [["type": "input_text", "text": .string(content)]]
            ])
            return envelope("conversation.item.create", id: id, fields: ["item": item])
        default:
            throw AIError.invalidArgument(argument: "event", message: "This event is not supported by Meta realtime.")
        }
    }

    public func parseServerEvent(_ raw: JSONValue) -> [AIRealtimeServerEvent] {
        let message = raw["message"] ?? [:]
        let type = raw["type"]?.stringValue ?? "unknown"
        let response = message["response_id"]?.stringValue ?? ""
        let item = message["item_id"]?.stringValue ?? message["item"]?["id"]?.stringValue ?? ""
        let delta = message["delta"]?.stringValue ?? ""
        let transcript = message["transcript"]?.stringValue
        switch type {
        case "session.created": return [.sessionCreated(sessionID: message["session"]?["id"]?.stringValue, raw: raw)]
        case "input_audio_buffer.speech_started": return [.speechStarted(itemID: message["item_id"]?.stringValue, raw: raw)]
        case "input_audio_buffer.speech_stopped": return [.speechStopped(itemID: message["item_id"]?.stringValue, raw: raw)]
        case "input_audio_buffer.committed":
            return [.audioCommitted(itemID: message["item_id"]?.stringValue, previousItemID: message["previous_item_id"]?.stringValue, raw: raw)]
        case "conversation.item.added": return [.conversationItemAdded(itemID: item, item: message["item"] ?? .null, raw: raw)]
        case "conversation.item.input_audio_transcription.completed":
            return [.inputTranscriptionCompleted(itemID: item, transcript: transcript ?? "", raw: raw)]
        case "response.created": return [.responseCreated(responseID: message["response"]?["id"]?.stringValue ?? response, raw: raw)]
        case "response.done":
            return [.responseDone(responseID: message["response"]?["id"]?.stringValue ?? response,
                                  status: message["response"]?["status"]?.stringValue ?? "completed", raw: raw)]
        case "response.output_item.added": return [.outputItemAdded(responseID: response, itemID: item, raw: raw)]
        case "response.output_item.done": return [.outputItemDone(responseID: response, itemID: item, raw: raw)]
        case "response.content_part.added": return [.contentPartAdded(responseID: response, itemID: item, raw: raw)]
        case "response.content_part.done": return [.contentPartDone(responseID: response, itemID: item, raw: raw)]
        case "response.output_audio.delta": return [.audioDelta(responseID: response, itemID: item, delta: delta, raw: raw)]
        case "response.output_audio.done": return [.audioDone(responseID: response, itemID: item, raw: raw)]
        case "response.output_audio_transcript.delta": return [.audioTranscriptDelta(responseID: response, itemID: item, delta: delta, raw: raw)]
        case "response.output_audio_transcript.done": return [.audioTranscriptDone(responseID: response, itemID: item, transcript: transcript, raw: raw)]
        case "conversation.delegation.created":
            guard let id = message["delegation_id"]?.stringValue else { return [.custom(rawType: type, raw: raw)] }
            return [.delegationCreated(delegationID: id, target: nil, offsetMilliseconds: nil, responseID: nil, raw: raw)]
        case "error":
            let error = message["error"]
            let detail = error?["message"]?.stringValue ?? "Unknown Meta realtime error"
            let code = error?["code"]?.stringValue ?? error?["type"]?.stringValue
            if let id = error?["event_id"]?.stringValue, !id.isEmpty {
                return [.correlatedError(message: detail, code: code, clientEventID: id, raw: raw)]
            }
            return [.error(message: detail, code: code, raw: raw)]
        default: return [.custom(rawType: type, raw: raw)]
        }
    }
}
