import Foundation
import SwiftAI
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIAnthropic

private let waitTool = AnthropicTools.wait_20261101(maxWaitSeconds: 30)
private let buildTool = AITool(name: "build", parameters: ["type": "object"], providerOptions: ["anthropic": ["async": true]]) { _ in
    "built"
}

@Test func anthropicWaitKeepsExecutionDetailsPrivate() {
    let wait = AnthropicTools.wait_20261101(maxWaitSeconds: 10)
    #expect(wait["args"]?["maxWaitSeconds"] == 10)
    #expect(wait["asyncToolExecution"] == nil)
}

@Test func anthropicWaitReplacesRunningResultAfterEmptyTurn() throws {
    let request = LanguageModelRequest(messages: [
        .user("Build"),
        .init(role: .assistant, content: [.toolCall(.init(id: "a", name: "build", arguments: "{}"))]),
        .init(role: .tool, content: [.toolResult(.init(toolCallID: "a", toolName: "build", result: "Building",
            providerMetadata: ["anthropic": ["status": "running"]]))]),
        .init(role: .assistant, content: [.text("")]),
        .init(role: .tool, content: [.toolResult(.init(toolCallID: "a", toolName: "build", result: "Done"))])
    ], tools: ["wait": waitTool, "build": ["type": "object"]])
    let prepared = try AnthropicLanguageModel.body(for: request, modelID: "claude-opus-4-8", providerID: "anthropic.messages")
    #expect(prepared.body["messages"]?[2]?["content"] == [["type": "tool_result", "tool_use_id": "a", "content": "Done"]])
}

@Test func anthropicWaitJSONModeRetainsOnlySelectedAsyncTools() throws {
    for choice: JSONValue in [["type": "none"], ["type": "tool", "toolName": "build"]] {
        var request = LanguageModelRequest(messages: [.user("Build")], responseFormat: .json(schema: ["type": "object"]),
            tools: ["wait": waitTool, "build": buildTool.schema], toolChoice: choice)
        request.providerOptions = ["anthropic": ["structuredOutputMode": "jsonTool"]]
        let prepared = try AnthropicLanguageModel.body(for: request, modelID: "claude-opus-4-8", providerID: "anthropic.messages")
        let tools = try #require(prepared.body["tools"]?.arrayValue)
        let names = tools.compactMap { $0["name"]?.stringValue }
        let expected = choice["type"] == "none" ? ["json"] : ["build", "wait", "json"]
        #expect(names == expected)
        if choice["type"] == "tool" { #expect(tools[1]["type"] == "wait_20261101") }
    }
}

@Test func anthropicWaitRequestAndRunningStatus() throws {
    let request = LanguageModelRequest(messages: [
        .user("Build"),
        .init(role: .assistant, content: [.toolCall(.init(id: "a", name: "build", arguments: "{}"))]),
        .init(role: .tool, content: [.toolResult(.init(toolCallID: "a", toolName: "build", result: "Building",
            providerMetadata: ["anthropic": ["status": "running"]]))])
    ], tools: ["wait": waitTool, "build": ["type": "object"]])
    let prepared = try AnthropicLanguageModel.body(for: request, modelID: "claude-opus-4-8", providerID: "anthropic.messages")
    #expect(prepared.preparedTools.contains(["type": "wait_20261101", "name": "wait", "max_wait_seconds": 30]))
    #expect(prepared.body["messages"]?[2]?["content"] == [["type": "tool_result", "tool_use_id": "a", "status": "running", "content": "Building"]])
    var missing = request
    missing.tools["wait"] = nil
    #expect(throws: AIError.self) { try AnthropicLanguageModel.body(for: missing, modelID: "claude-opus-4-8", providerID: "anthropic.messages") }
    #expect(throws: AIError.self) { try AnthropicLanguageModel.body(for: request, modelID: "claude-opus-4-7", providerID: "anthropic.messages") }
    let forced = try AnthropicLanguageModel.body(for: .init(messages: [.user("Build")], tools: [
        "wait": waitTool, "build": buildTool.schema, "other": ["type": "object"]
    ], toolChoice: ["type": "tool", "toolName": "build"]), modelID: "claude-opus-5-5", providerID: "anthropic.messages")
    #expect(forced.preparedTools.count == 2)
    #expect(forced.body["tool_choice"] == ["type": "auto"])
}

@Test func anthropicWaitDeliversBackgroundResultToNextTurn() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"type":"message","content":[{"type":"tool_use","id":"a","name":"build","input":{}}],"stop_reason":"tool_use","usage":{"input_tokens":1,"output_tokens":2}}"#),
        jsonResponse(#"{"type":"message","content":[{"type":"tool_use","id":"b","name":"wait","input":{}}],"stop_reason":"tool_use","usage":{"input_tokens":1,"output_tokens":2}}"#),
        jsonResponse(#"{"type":"message","content":[{"type":"text","text":"Done"}],"stop_reason":"end_turn","usage":{"input_tokens":1,"output_tokens":2}}"#)
    ])
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let result = try await AI.generateText(model: provider.languageModel("claude-opus-4-8"),
        request: .init(messages: [.user("Build")], tools: ["wait": waitTool]), executableTools: [buildTool], maxSteps: 3)
    let bodies = try await transport.requests().map { try decodeJSONBody(#require($0.body)) }
    #expect(bodies.count == 3)
    #expect(bodies[1]["messages"]?[2]?["content"]?[0]?["status"] == "running")
    #expect(bodies[2]["messages"]?[4]?["content"] == [
        ["type": "tool_result", "tool_use_id": "b", "content": "A result arrived."],
        ["type": "tool_result", "tool_use_id": "a", "content": "built"]
    ])
    #expect(result.text == "Done")
}

@Test func anthropicWaitExecutesInlineAtStepLimit() async throws {
    let transport = RecordingTransport(response: jsonResponse(#"{"type":"message","content":[{"type":"tool_use","id":"a","name":"build","input":{}}],"stop_reason":"tool_use","usage":{"input_tokens":1,"output_tokens":2}}"#))
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let result = try await AI.generateText(model: provider.languageModel("claude-opus-4-8"),
        request: .init(messages: [.user("Build")], tools: ["wait": waitTool]), executableTools: [buildTool], maxSteps: 1)
    #expect(result.toolResults.map(\.result) == ["built"])
}

@Test func anthropicWaitIgnoresInlineProviderTools() throws {
    for tool in [AnthropicTools.wait_20261101(), AnthropicTools.computer_20251124(displayWidthPx: 1024, displayHeightPx: 768)] {
        let change: JSONValue = ["type": "tool_addition", "tool": tool]
        let request = LanguageModelRequest(messages: [.user("Say OK."), .init(role: .system, content: [],
            providerMetadata: ["anthropic": ["toolChanges": [change]]])])
        let call = try AnthropicLanguageModel.body(for: request, modelID: "claude-opus-4-8", providerID: "anthropic.messages")
        #expect(call.body["messages"]?.arrayValue?.count == 1)
        #expect(!call.betas.contains("inline-tools-2026-09-15"))
        #expect(call.warnings.contains { $0.type == "other" && $0.message?.contains("cannot be added by value") == true })
    }
}
