import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIAnthropic

private let strictLookup: JSONValue = [
    "type": "object", "properties": ["item": ["type": "string", "nullable": false]],
    "additionalProperties": false, "strict": true
]

@Test(arguments: ["claude-opus-5-6", "claude-sonnet-5-6"])
func anthropicClaude56AdaptiveThinking(_ modelID: String) async throws {
    let transport = RecordingTransport(response: jsonResponse(#"{"type":"message","content":[],"stop_reason":"end_turn","usage":{"input_tokens":1,"output_tokens":2}}"#))
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel(modelID)
    _ = try await model.generate(.init(messages: [.user("Hello")]))
    let request = try #require(await transport.requests().first)
    let body = try decodeJSONBody(#require(request.body))
    #expect(body["thinking"] == ["type": "adaptive", "block_binding": ["prefix_mismatch_behavior": "drop_block"]])
    #expect(body["max_tokens"] == 128000)
    #expect(body["output_config"] == nil)
    #expect(request.headers["anthropic-beta"]?.contains("thinking-binding-controls-2026-08-01") == true)
}

@Test func anthropicClaude56SchemaFailureDiscardsTextAndCalls() async throws {
    let response = jsonResponse(#"{"type":"message","content":[{"type":"text","text":"{\"item\":"},{"type":"tool_use","id":"tool","name":"lookup","input":{}}],"stop_reason":"schema_enforcement_failed","usage":{"input_tokens":1,"output_tokens":2}}"#)
    let transport = RecordingTransport(response: response)
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel("claude-opus-5-6")
    let result = try await model.generate(.init(messages: [.user("Hello")], tools: ["lookup": strictLookup], toolChoice: ["type": "required"]))
    let request = try #require(await transport.requests().first)
    let body = try decodeJSONBody(#require(request.body))
    #expect(body["tools"]?[0]?["input_schema"]?["properties"]?["item"] == ["type": "string"])
    #expect(body["tool_choice"] == ["type": "auto"])
    #expect(result.content.isEmpty && result.toolCalls.isEmpty)
    #expect(result.finishReason == "error")
    #expect(result.rawValue["stop_reason"] == "schema_enforcement_failed")
}

@Test(arguments: [("schema_enforcement_failed", "error", 0), ("max_tokens", "length", 1), ("tool_use", "tool-calls", 1)])
func anthropicClaude56DefersStrictToolCalls(_ reason: String, _ expected: String, _ count: Int) async throws {
    let usage: JSONValue = ["input_tokens": 1, "output_tokens": 2]
    let call: JSONValue = ["type": "tool_use", "id": "tool", "name": "lookup", "input": [:]]
    let partial = reason == "max_tokens" ? #"{"item":"# : "{}"
    var events: [JSONValue] = [
        ["type": "message_start", "message": ["id": "msg", "usage": usage]],
        ["type": "content_block_start", "index": 0, "content_block": call],
        ["type": "content_block_delta", "index": 0, "delta": ["type": "input_json_delta", "partial_json": .string(partial)]]
    ]
    if reason != "max_tokens" { events.append(["type": "content_block_stop", "index": 0]) }
    events += [["type": "message_delta", "delta": ["stop_reason": .string(reason)], "usage": usage], ["type": "message_stop"]]
    let wire = try events.map { "data: " + String(decoding: try encodeJSONBody($0), as: UTF8.self) }.joined(separator: "\n\n")
    let transport = RecordingTransport(response: sseResponse(wire))
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel("claude-opus-5-6")
    var parts: [LanguageStreamPart] = []
    for try await part in model.stream(.init(messages: [.user("Hello")], tools: ["lookup": strictLookup])) { parts.append(part) }
    #expect(parts.filter { if case .toolCall = $0 { return true }; return false }.count == count)
    guard case let .finishMetadata(finish, _, _) = parts.last else { Issue.record("Missing finish"); return }
    #expect(finish == expected)
}

@Test func anthropicClaude56ThinkingTitlesAndTokenEstimates() async throws {
    let response = sseResponse(#"""
    data: {"type":"message_start","message":{"id":"msg","usage":{"input_tokens":1,"output_tokens":2}}}

    data: {"type":"content_block_start","index":0,"content_block":{"type":"thinking","thinking":""}}

    data: {"type":"content_block_delta","index":0,"delta":{"type":"thinking_delta","thinking":"Checking\n","estimated_tokens":null}}

    data: {"type":"content_block_delta","index":0,"delta":{"type":"thinking_delta","thinking":"","estimated_tokens":128}}

    data: {"type":"content_block_delta","index":0,"delta":{"type":"signature_delta","signature":"sig"}}

    data: {"type":"content_block_stop","index":0}

    data: {"type":"message_delta","delta":{"stop_reason":"end_turn"},"usage":{"input_tokens":1,"output_tokens":2}}

    data: {"type":"message_stop"}
    """#)
    let transport = RecordingTransport(response: response)
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel("claude-sonnet-5-6")
    var parts: [LanguageStreamPart] = []
    for try await part in model.stream(.init(messages: [.user("Hello")], providerOptions: ["anthropic": ["thinking": ["type": "adaptive", "display": "titles"]]])) {
        if case .reasoningDeltaPart = part { parts.append(part) }
    }
    let request = try #require(await transport.requests().first)
    let body = try decodeJSONBody(#require(request.body))
    #expect(body["thinking"] == ["type": "adaptive", "display": "titles", "block_binding": ["prefix_mismatch_behavior": "drop_block"]])
    let betas = try #require(request.headers["anthropic-beta"])
    for beta in ["thinking-display-titles-2026-12-01", "thinking-token-count-2026-05-13", "thinking-binding-controls-2026-08-01"] {
        #expect(betas.contains(beta))
    }
    #expect(parts == [
        .reasoningDeltaPart(id: "0", delta: "Checking\n"),
        .reasoningDeltaPart(id: "0", delta: "", providerMetadata: ["anthropic": ["estimatedTokens": 128]]),
        .reasoningDeltaPart(id: "0", delta: "", providerMetadata: ["anthropic": ["signature": "sig"]])
    ])
}

@Test(arguments: ["claude-opus-5-6", "claude-sonnet-5-6"])
func anthropicClaude56ThinkingOverrides(_ id: String) throws {
    let caps = try #require(anthropicModelCapabilities(for: id)?.endpoints["messages"]?.capabilities)
    #expect(caps["reasoning"]?["adaptive"] == true)
    #expect(caps["reasoning"]?["efforts"] == ["low", "medium", "high", "xhigh", "max"])
    for key in ["budget", "betweenTools", "canDisable"] { #expect(caps["reasoning"]?[key] == false) }
    #expect(caps["tools"]?["forcedChoice"] == false)
    #expect(caps["tools"]?["async"] == true)
    #expect(caps["structuredOutput"]?["native"] == true)
    let adaptive: JSONValue = ["type": "adaptive", "block_binding": ["prefix_mismatch_behavior": "drop_block"]]
    for option: JSONValue in [["type": "disabled"], ["type": "enabled", "budgetTokens": 3000], ["type": "between_tools"]] {
        let call = try AnthropicLanguageModel.body(for: .init(messages: [.user("Hello")], maxOutputTokens: 4096,
            providerOptions: ["anthropic": ["thinking": option, "effort": "max"]]), modelID: id, providerID: "anthropic.messages")
        #expect(call.body["thinking"] == adaptive)
        #expect(call.body["max_tokens"] == 4096)
        #expect(call.body["output_config"] == ["effort": "max"])
        #expect(call.warnings.map(\.feature) == ["providerOptions.anthropic.thinking"])
    }
    let low = try AnthropicLanguageModel.body(for: .init(messages: [.user("Hello")], reasoning: "none"),
        modelID: "us.anthropic." + id, providerID: "anthropic.messages")
    #expect(low.body["thinking"] == adaptive)
    #expect(low.body["output_config"] == ["effort": "low"])
    let updates = try AnthropicLanguageModel.body(for: .init(messages: [.user("Hello")], providerOptions: [
        "anthropic": ["thinking": ["type": "adaptive", "display": "updates", "blockBinding": ["prefixMismatchBehavior": "error"]]]
    ]), modelID: id, providerID: "anthropic.messages")
    #expect(updates.body["thinking"] == ["type": "adaptive", "display": "updates", "block_binding": ["prefix_mismatch_behavior": "error"]])
    #expect(updates.betas.contains("thinking-display-updates-2026-08-18"))
}

@Test(arguments: ["", #"{"city":"#])
func anthropicTruncatedToolInput(_ partial: String) async throws {
    let events: [JSONValue] = [
        ["type": "message_start", "message": ["id": "msg-1", "usage": ["input_tokens": 1, "output_tokens": 1]]],
        ["type": "content_block_start", "index": 0, "content_block": ["type": "tool_use", "id": "call-1", "name": "weather", "input": [:]]],
        ["type": "content_block_delta", "index": 0, "delta": ["type": "input_json_delta", "partial_json": .string(partial)]],
        ["type": "message_delta", "delta": ["stop_reason": "max_tokens", "stop_sequence": .null], "usage": ["output_tokens": 5]],
        ["type": "message_stop"]
    ]
    let wire = try events.map { "data: " + String(decoding: try encodeJSONBody($0), as: UTF8.self) }.joined(separator: "\n\n")
    let transport = RecordingTransport(response: sseResponse(wire))
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel("claude-3-haiku-20240307")
    var observed: [String] = []
    for try await part in model.stream(.init(messages: [.user("Hello")])) {
        switch part {
        case let .toolInputEnd(id, _): observed.append(id)
        case let .toolCall(call): observed += [call.id, call.name, call.arguments]
        case let .finishMetadata(reason, _, _): observed.append(reason ?? "")
        default: break
        }
    }
    #expect(observed == ["call-1", "call-1", "weather", partial.isEmpty ? "{}" : partial, "length"])
}
