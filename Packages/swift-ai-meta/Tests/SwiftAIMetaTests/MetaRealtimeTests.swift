import SwiftAIProvider
import Testing
@testable import SwiftAIMeta

private let voice = createMeta(configuration: .init(apiKey: "test-key", headers: ["x-custom": "value"])).experimentalRealtime("muse-realtime-voice-1.0")

@Test func metaRealtimeSession() async throws {
    let connection = try voice.getServerWebSocketConfig()
    #expect(connection.url == "wss://api.meta.ai/v1/voice/realtime")
    #expect(connection.headers["x-custom"] == "value")
    #expect(connection.headers["user-agent"]?.contains("ai-sdk-meta/3.0.10") == true)
    #expect(connection.headers["authorization"] == nil)
    #expect(throws: AIError.self) { _ = try voice.getServerWebSocketConfig(intent: .transcription) }
    await #expect(throws: AIError.self) { _ = try await voice.serializeClientEvent(.responseCreate(), intent: .transcription) }
    let config = AIRealtimeSessionConfiguration(
        instructions: "Keep answers short.", voice: "rain", inputAudioFormat: .init(type: "audio/pcm", rate: 24000),
        turnDetection: .init(type: .serverVAD, silenceDurationMilliseconds: 400),
        providerOptions: ["meta": ["createResponse": false, "maxOutputTokens": 512,
                                   "delegationInstructions": "The backend can look up orders.",
                                   "preseededHistory": [["role": "user", "text": "Hi."]], "safetyIdentifier": "user-1"]]
    )
    let format: JSONValue = ["type": "audio/pcm", "rate": 24000]
    #expect(try await voice.serializeClientEvent(.sessionUpdate(config)) == .json([
        "model": "muse-realtime-voice-1.0", "authorization": ["access_token": "test-key"], "session": [
            "instructions": "Keep answers short.",
            "audio": ["input": ["format": format, "turn_detection": [
                "create_response": false, "vad_settings": ["type": "native_vad", "endpointing_delay_ms": 400]
            ]], "output": ["format": format, "voice": "rain"]],
            "max_output_tokens": 512, "delegation_instructions": "The backend can look up orders.",
            "preseeded_history": [["role": "user", "text": "Hi."]], "safety_identifier": "user-1"
        ]
    ]))
    #expect(try voice.buildValidatedSessionConfig(.init(turnDetection: .init(type: .disabled)))["audio"]?["input"]?["turn_detection"] ==
        ["create_response": true, "vad_settings": ["type": "manual_endpointing"]])
    #expect(try voice.buildValidatedSessionConfig(.init(providerOptions: ["meta": ["createResponse": false]]))["audio"]?["input"]?["turn_detection"] ==
        ["create_response": false, "vad_settings": ["type": "native_vad"]])
    #expect(try voice.buildValidatedSessionConfig(.init(inputAudioTranscription: .init(), outputAudioTranscription: .init())) ==
        ["audio": ["input": ["format": format], "output": ["format": format]]])
    let delegations: [(JSONValue, JSONValue)] = [
        (["type": "client"], ["type": "CLIENT"]),
        (["type": "responses", "model": "muse-ember-1.1", "instructions": "Answer briefly.", "reasoningEffort": "low", "tools": [["type": "web_search"]]],
         ["type": "RESPONSES", "responses": ["model": "muse-ember-1.1", "instructions": "Answer briefly.", "reasoning": ["effort": "low"], "tools": [["type": "web_search"]]]])
    ]
    for (option, expected) in delegations {
        #expect(try voice.buildValidatedSessionConfig(.init(providerOptions: ["meta": ["delegation": option]]))["delegation"] == expected)
    }
}

@Test func metaRealtimeRejections() async {
    let invalid: [AIRealtimeSessionConfiguration] = [
        .init(tools: [.init(name: "f", parameters: [:])]), .init(outputModalities: [.text]),
        .init(inputAudioFormat: .init(type: "audio/pcm", rate: 16000)), .init(turnDetection: .init(type: .semanticVAD)),
        .init(turnDetection: .init(type: .serverVAD, silenceDurationMilliseconds: 500)),
        .init(inputAudioTranscription: .init(model: "x")),
        .init(providerOptions: ["meta": ["delegation": ["type": "responses", "tools": [["type": "function"]]]]])
    ]
    for config in invalid { #expect(throws: AIError.self) { _ = try voice.buildValidatedSessionConfig(config) } }
    let events: [AIRealtimeClientEvent] = [
        .sessionStart(.init()), .inputAudioClear, .conversationItemTruncate(itemID: "i", contentIndex: 0, audioEndMilliseconds: 0),
        .conversationItemCreate(.textMessage(text: "Hi")), .responseCreate(options: .init(instructions: "Be brief."))
    ]
    for event in events { await #expect(throws: AIError.self) { _ = try await voice.serializeClientEvent(event) } }
}

@Test func metaRealtimeClientEvents() async throws {
    let events: [(AIRealtimeClientEvent, JSONValue)] = [
        (.inputAudioAppendWithEventID(audio: "AAAA", eventID: "e1"),
         ["event_id": "e1", "type": "input_audio_buffer.append", "message": ["type": "input_audio_buffer.append", "audio": "AAAA"]]),
        (.inputAudioCommit, ["type": "input_audio_buffer.commit", "message": ["type": "input_audio_buffer.commit"]]),
        (.responseCreate(), ["type": "response.create", "message": ["type": "response.create"]]),
        (.responseCancel, ["type": "response.cancel", "message": ["type": "response.cancel"]]),
        (.contextAppend(content: "Greet the user.", delegationID: nil), ["type": "conversation.item.create", "message": [
            "type": "conversation.item.create", "item": ["type": "instruction", "role": "developer", "content": [["type": "input_text", "text": "Greet the user."]]]
        ]]),
        (.contextAppend(content: "It is sunny.", delegationID: "dlg_1"), ["type": "conversation.item.create", "message": [
            "type": "conversation.item.create", "item": ["type": "commentary", "role": "delegation_output", "delegation_id": "dlg_1",
                                                         "content": [["type": "input_text", "text": "It is sunny."]]]
        ]])
    ]
    for (event, expected) in events { #expect(try await voice.serializeClientEvent(event) == .json(expected)) }
}

@Test func metaRealtimeServerEvents() {
    func wire(_ type: String, _ fields: [String: JSONValue]) -> JSONValue {
        var message = fields
        message["type"] = .string(type)
        return ["event_id": "evt-1", "type": .string(type), "message": .object(message)]
    }
    let session = wire("session.created", ["session": ["id": "sess-1"]])
    #expect(voice.parseServerEvent(session) == [.sessionCreated(sessionID: "sess-1", raw: session)])
    let committed = wire("input_audio_buffer.committed", ["item_id": "msg-2", "previous_item_id": "msg-1"])
    #expect(voice.parseServerEvent(committed) == [.audioCommitted(itemID: "msg-2", previousItemID: "msg-1", raw: committed)])
    let input = wire("conversation.item.input_audio_transcription.completed", ["item_id": "msg-2", "transcript": "Hi there"])
    #expect(voice.parseServerEvent(input) == [.inputTranscriptionCompleted(itemID: "msg-2", transcript: "Hi there", raw: input)])
    let audio = wire("response.output_audio.delta", ["response_id": "resp-1", "item_id": "msg-3", "delta": "AAAA"])
    #expect(voice.parseServerEvent(audio) == [.audioDelta(responseID: "resp-1", itemID: "msg-3", delta: "AAAA", raw: audio)])
    let transcript = wire("response.output_audio_transcript.done", ["response_id": "resp-1", "item_id": "msg-3", "transcript": "Hello!"])
    #expect(voice.parseServerEvent(transcript) == [.audioTranscriptDone(responseID: "resp-1", itemID: "msg-3", transcript: "Hello!", raw: transcript)])
    let done = wire("response.done", ["response": ["id": "resp-1", "status": "cancelled", "usage": ["total_tokens": 688]]])
    #expect(voice.parseServerEvent(done) == [.responseDone(responseID: "resp-1", status: "cancelled", raw: done)])
    #expect(voice.parseServerEvent(done).first?.usage == nil)
    let delegated = wire("conversation.delegation.created", ["delegation_id": "dlg_1"])
    #expect(voice.parseServerEvent(delegated) == [.delegationCreated(delegationID: "dlg_1", target: nil, offsetMilliseconds: nil, responseID: nil, raw: delegated)])
    let result = wire("delegation.response.done", ["delegation_id": "dlg_1", "status": "completed", "output_text": "It is sunny.",
                                                    "usage": ["input_tokens": 36182, "output_tokens": 2122]])
    #expect(voice.parseServerEvent(result) == [.custom(rawType: "delegation.response.done", raw: result)])
    let error = wire("error", ["error": ["type": "invalid_request_error", "message": "Commit is not allowed with native_vad.", "event_id": "evt_commit_1"]])
    #expect(voice.parseServerEvent(error) == [.correlatedError(message: "Commit is not allowed with native_vad.", code: "invalid_request_error",
                                                               clientEventID: "evt_commit_1", raw: error)])
    let safety = wire("safety_violation", ["violation_type": "PROMPT"])
    #expect(voice.parseServerEvent(safety) == [.custom(rawType: "safety_violation", raw: safety)])
}
