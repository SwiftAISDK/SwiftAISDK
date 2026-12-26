import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIAnthropic

private let token = "mcp-telemetry-secret-token"
private let request = LanguageModelRequest(messages: [.user("Hello")], providerOptions: [
    "anthropic": ["mcpServers": [[
        "type": "url", "name": "my-mcp", "url": "https://mcp.example.com/sse", "authorizationToken": .string(token)
    ]]]
])
private let failedResponse = AIHTTPResponse(statusCode: 400, headers: ["content-type": "application/json"],
    body: Data(#"{"type":"error","error":{"type":"invalid_request_error","message":"bad request"}}"#.utf8))

private func verifyMCPBody(_ body: JSONValue?, transport: RecordingTransport, redactor: AITelemetryRedactor?) async throws {
    let raw = try #require(body)
    let sent = try #require(await transport.requests().first?.body)
    #expect(try decodeJSONBody(sent) == raw)
    let params = raw["requests"]?[0]?["params"] ?? raw
    #expect(params["mcp_servers"]?[0]?["authorization_token"] == .string(token))
    let redact = try #require(redactor)
    let view = try redact(raw)
    let redacted = view["requests"]?[0]?["params"] ?? view
    #expect(redacted["mcp_servers"]?[0]?["authorization_token"] == "[redacted]")
    #expect(redacted["mcp_servers"]?[0]?["name"] == "my-mcp")
    #expect(!String(decoding: try encodeJSONBody(view), as: UTF8.self).contains(token))
    #expect(params["mcp_servers"]?[0]?["authorization_token"] == .string(token))
}

@Test func anthropicMCPRedactsOnlyCredentialsInTelemetryCopies() throws {
    let body: JSONValue = ["mcp_servers": [
        ["name": "authed-mcp", "authorization_token": "mcp-secret-token-1"],
        ["name": "public-mcp"], ["name": "null-token-mcp", "authorization_token": .null]
    ]]
    let before = try encodeJSONBody(body)
    let expected: JSONValue = ["mcp_servers": [
        ["name": "authed-mcp", "authorization_token": "[redacted]"],
        ["name": "public-mcp"], ["name": "null-token-mcp", "authorization_token": .null]
    ]]
    #expect(anthropicRedactRequestTelemetry(body) == expected)
    #expect(try encodeJSONBody(body) == before)
    #expect(anthropicRedactRequestTelemetry(["requests": [["params": body]]]) == ["requests": [["params": expected]]])
    let plain: JSONValue = ["mcp_servers": [["name": "public-mcp"]], "model": "claude-sonnet-4-6"]
    #expect(anthropicRedactRequestTelemetry(plain) == plain)
}

@Test(arguments: [false, true])
func anthropicMCPRequestMetadata(streaming: Bool) async throws {
    let transport = RecordingTransport(response: streaming ? sseResponse(#"""
    event: message_start
    data: {"type":"message_start","message":{"id":"msg_123","type":"message","role":"assistant","model":"claude-sonnet-4-6","content":[],"stop_reason":null,"stop_sequence":null,"usage":{"input_tokens":10,"output_tokens":0}}}

    event: content_block_start
    data: {"type":"content_block_start","index":0,"content_block":{"type":"text","text":""}}

    event: content_block_delta
    data: {"type":"content_block_delta","index":0,"delta":{"type":"text_delta","text":"hi"}}

    event: content_block_stop
    data: {"type":"content_block_stop","index":0}

    event: message_delta
    data: {"type":"message_delta","delta":{"stop_reason":"end_turn","stop_sequence":null},"usage":{"output_tokens":2}}

    event: message_stop
    data: {"type":"message_stop"}

    """#) : jsonResponse(#"{"id":"msg_123","type":"message","role":"assistant","model":"claude-sonnet-4-6","content":[{"type":"text","text":"hello"}],"stop_reason":"end_turn","stop_sequence":null,"usage":{"input_tokens":10,"output_tokens":5}}"#))
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel("claude-sonnet-4-6")
    var body: JSONValue?
    if streaming {
        for try await part in model.stream(request) {
            if case let .requestMetadata(metadata) = part { body = metadata.body }
        }
    } else {
        body = try await model.generate(request).requestMetadata.body
    }
    try await verifyMCPBody(body, transport: transport, redactor: model.telemetryRedactor)
}

@Test(arguments: ["generate", "transform", "stream", "sse"])
func anthropicMCPFailureRetainsRequestBody(_ scenario: String) async throws {
    let transport = RecordingTransport(response: scenario == "sse" ? sseResponse(#"""
    event: error
    data: {"type":"error","error":{"type":"overloaded_error","message":"Overloaded"}}

    """#) : failedResponse)
    var config = AnthropicModelConfiguration(providerID: "custom.anthropic", baseURL: "https://api.anthropic.com/v1",
        headers: ["x-api-key": "test-api-key"], transport: transport, queryParams: [:],
        transformRequestBody: nil, batchResultMaxLineBytes: nil)
    if scenario == "transform" {
        config.transformRequestBody = { $0.merging(["anthropic_version": "custom-2023-10-16"]) { _, value in value } }
    }
    let model = AnthropicLanguageModel(modelID: "claude-sonnet-4-6", config: config)
    do {
        if scenario == "stream" || scenario == "sse" {
            for try await _ in model.stream(request) {}
        } else {
            _ = try await model.generate(request)
        }
        Issue.record("Expected an API call error")
    } catch let AIError.apiCall(error) {
        if scenario == "transform" { #expect(error.requestBody?["anthropic_version"] == "custom-2023-10-16") }
        try await verifyMCPBody(error.requestBody, transport: transport, redactor: model.telemetryRedactor)
    }
}

@Test func anthropicMCPBatchFailureRetainsRequestBody() async throws {
    let transport = RecordingTransport(response: failedResponse)
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let batch = try #require(provider.experimentalBatch() as? AnthropicBatchProvider)
    do {
        _ = try await batch.startBatch(.init(requests: [.text(.init(id: "req-1", modelID: "claude-sonnet-4-6", request: request))]))
        Issue.record("Expected an API call error")
    } catch let AIError.apiCall(error) {
        #expect(error.requestBody?["requests"]?[0]?["custom_id"] == "req-1")
        try await verifyMCPBody(error.requestBody, transport: transport, redactor: batch.telemetryRedactor)
    }
}
