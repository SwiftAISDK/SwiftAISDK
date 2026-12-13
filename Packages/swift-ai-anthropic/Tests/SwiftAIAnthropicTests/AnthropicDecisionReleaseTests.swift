import Foundation
import SwiftAIAnthropic
import SwiftAIProvider
import SwiftAITransport
import Testing

// @ai-sdk/anthropic 4.0.120, anthropic-decision.test.ts and decision.json.
private func decisionFixture() throws -> JSONValue {
    let url = try #require(Bundle.module.url(forResource: "decision", withExtension: "json"))
    return try decodeJSONBody(Data(contentsOf: url))
}

private func decisionOptions() -> AIDecisionModelV4CallOptions {
    .init(state: [.json(["message": "A billing issue with a workaround."])], questions: [
        "department": .choice(instructions: "Pick the team.", criteria: ["technical": "Bugs", "billing": "Charges"]),
        "severity": .score(instructions: "[\"Rate severity.\"]", criteria: ["Low", "Medium", "High"])
    ])
}

private func makeProvider(_ fixture: JSONValue, modelID: String = "claude-haiku-4-5-20251001") throws -> (AnthropicProvider, RecordingTransport) {
    let http = RecordingTransport(response: AIHTTPResponse(
        statusCode: 200, headers: ["content-type": "application/json", "request-id": "req-test"], body: try encodeJSONBody(fixture)
    ))
    let provider = try AnthropicProvider(configuration: .init(
        apiKey: "test-key", baseURL: "https://example.com/v1", headers: ["x-provider": "configured"], transport: http
    ))
    return (provider, http)
}

@Test(arguments: ["outputFormat", "auto", "thinking", "alias"])
func anthropicDecisionPreservesReleasedNativeMessagesContract(_ scenario: String) async throws {
    let fixture = try decisionFixture()
    let (provider, http) = try makeProvider(fixture)
    let model = try scenario == "alias"
        ? provider.experimentalDecisionModel("claude-sonnet-4-6")
        : provider.decisionModel("claude-haiku-4-5-20251001")
    var options = decisionOptions()
    options.headers["x-call"] = "forwarded"
    if scenario == "outputFormat" { options.providerOptions = ["anthropic": ["structuredOutputMode": "outputFormat"]] }
    if scenario == "thinking" { options.providerOptions = ["anthropic": ["thinking": ["type": "enabled", "budgetTokens": 1024]]] }

    let result = try await model.doDecide(options)
    #expect(model.providerID == "anthropic.decision")
    #expect(model.supportedQuestionTypes == [.choice, .score, .boolean])
    // Dictionary-based questions sort labels "billing" and "technical".
    // The unmodified release fixture returns c1, which selects "technical".
    #expect(result.answers == ["department": .choice(choice: "technical"), "severity": .score(score: 1.25)])
    #expect(result.usage?.inputTokens == fixture["usage"]?["input_tokens"]?.intValue)
    #expect(result.usage?.outputTokens == fixture["usage"]?["output_tokens"]?.intValue)
    #expect(result.response?.headers["request-id"] == "req-test")
    #expect(result.providerMetadata["anthropic"] != nil)
    let request = try #require(await http.requests().first)
    #expect(await http.requests().count == 1)
    #expect(request.url.absoluteString == "https://example.com/v1/messages")
    #expect(request.headers["x-api-key"] == "test-key")
    #expect(request.headers["x-provider"] == "configured")
    #expect(request.headers["x-call"] == "forwarded")
    let body = try decodeJSONBody(#require(request.body))
    #expect(body["model"] == .string(model.modelID))
    #expect(body["thinking"] == (scenario == "thinking" ? ["type": "enabled", "budget_tokens": 1024] : ["type": "disabled"]))
    let format = try #require(body["output_config"]?["format"])
    #expect(format["type"] == "json_schema")
    let schema = try #require(format["schema"])
    #expect(schema["type"] == "object" && schema["additionalProperties"] == false)
    #expect(schema["required"] == ["q0", "q1"])
    #expect(schema["properties"]?["q0"] == ["type": "string", "enum": ["c0", "c1"]])
    #expect(schema["properties"]?["q1"]?["type"] == "number")
    #expect(schema["properties"]?["q1"]?["minimum"] == nil && schema["properties"]?["q1"]?["maximum"] == nil)
}

@Test(arguments: ["jsonTool", "outputFormat"])
func anthropicDecisionSupportsBooleanAndJSONToolFallback(_ mode: String) async throws {
    var fixture = try #require(decisionFixture().objectValue)
    let values: JSONValue = ["q0": "c0", "q1": 1.25, "q2": 0.02]
    if mode == "jsonTool" {
        fixture["stop_reason"] = "tool_use"
        fixture["content"] = [["type": "tool_use", "id": "tool-test", "name": "json", "input": values]]
    } else {
        fixture["content"] = [["type": "text", "text": .string(String(decoding: try encodeJSONBody(values), as: UTF8.self))]]
    }
    let (provider, http) = try makeProvider(.object(fixture))
    let model = try provider.decisionModel("claude-haiku-4-5-20251001")
    var options = decisionOptions()
    options.questions["wantsRefund"] = .boolean(instructions: "Is a refund requested?")
    options.providerOptions = ["anthropic": ["structuredOutputMode": .string(mode)]]
    let result = try await model.doDecide(options)
    #expect(result.answers == ["department": .choice(choice: "billing"), "severity": .score(score: 1.25), "wantsRefund": .boolean(probability: 0.02)])
    let request = try #require(await http.requests().first)
    #expect(await http.requests().count == 1)
    let body = try decodeJSONBody(#require(request.body))
    let schema: JSONValue
    if mode == "jsonTool" {
        #expect(body["output_config"]?["format"] == nil)
        #expect(body["tool_choice"]?["type"] == "any")
        #expect(body["tool_choice"]?["disable_parallel_tool_use"] == true)
        #expect(body["tools"]?.arrayValue?.map { $0["name"] } == [.string("json")])
        schema = try #require(body["tools"]?[0]?["input_schema"])
    } else {
        schema = try #require(body["output_config"]?["format"]?["schema"])
    }
    #expect(schema["required"] == ["q0", "q1", "q2"])
    #expect(schema["properties"]?["q2"]?["type"] == "number")
    #expect(schema["properties"]?["q2"]?["minimum"] == nil && schema["properties"]?["q2"]?["maximum"] == nil)
}

@Test(arguments: ["refusal", "max_tokens", "score"])
func anthropicDecisionRejectsRefusalsTruncationAndOutOfBoundsScores(_ mismatch: String) async throws {
    var fixture = try #require(decisionFixture().objectValue)
    if mismatch == "score" { fixture["content"] = [["type": "text", "text": #"{"q0":"c1","q1":3}"#]] }
    else { fixture["stop_reason"] = .string(mismatch) }
    let (provider, http) = try makeProvider(.object(fixture))
    let model = try provider.decisionModel("claude-haiku-4-5-20251001")
    await #expect(throws: (any Error).self) { try await model.doDecide(decisionOptions()) }
    #expect(await http.requests().count == 1)
}
