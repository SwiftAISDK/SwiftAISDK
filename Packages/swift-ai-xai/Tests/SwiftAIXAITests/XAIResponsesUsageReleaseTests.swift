import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
import SwiftAIXAI

// @ai-sdk/xai 5.0.62, responses/xai-responses-raw-usage.test.ts.
private let rawUsage: JSONValue = [
    "input_tokens": 100, "output_tokens": 50, "total_tokens": 150,
    "input_tokens_details": ["cached_tokens": 20, "provider_input_metadata": ["preserved": true]],
    "output_tokens_details": ["reasoning_tokens": 30, "provider_output_metadata": ["preserved", 1]],
    "context_details": ["input_tokens": 90, "output_tokens": 40],
    "server_side_tool_usage_details": ["web_search_calls": 1],
    "provider_usage_metadata": ["nested": ["preserved": true]]
]

private func response(usage: JSONValue, status: String = "completed") -> JSONValue {
    ["id": "resp_123", "object": "response", "status": .string(status), "model": "grok-4-fast-non-reasoning", "output": [], "usage": usage]
}

private func assertUsage(_ usage: TokenUsage?) throws {
    let actual = try #require(usage)
    #expect(actual.rawValue == rawUsage)
    #expect(actual.inputTokens == 100 && actual.inputTokensNoCache == 80 && actual.inputTokensCacheRead == 20 && actual.inputTokensCacheWrite == nil)
    #expect(actual.outputTokens == 50 && actual.outputTextTokens == 20 && actual.outputReasoningTokens == 30)
}

@Test func xaiResponsesValidatesKnownUsageAndKeepsUnknownFields() async throws {
    var invalid = try #require(rawUsage.objectValue)
    invalid["input_tokens"] = "100"
    let bytes = try [response(usage: rawUsage), response(usage: .object(invalid))].map(encodeJSONBody)
    for (index, body) in bytes.enumerated() {
        let http = RecordingTransport(response: jsonResponse(String(decoding: body, as: UTF8.self)))
        let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: http)).responses("grok-4-fast-non-reasoning")
        if index == 0 {
            try assertUsage(try await model.generate(.init(messages: [.user("hello")])).usage)
        } else {
            await #expect(throws: (any Error).self) { try await model.generate(.init(messages: [.user("hello")])) }
        }
        #expect(await http.requests().first?.url.absoluteString == "https://api.x.ai/v1/responses")
    }
}

@Test func xaiResponsesRetainsFinalStreamUsageIncludingProviderFields() async throws {
    let initial: JSONValue = ["input_tokens": 0, "output_tokens": 0, "provider_usage_metadata": ["stage": "initial"]]
    let frames: [JSONValue] = [
        ["type": "response.created", "response": response(usage: initial, status: "in_progress")],
        ["type": "response.completed", "response": response(usage: rawUsage)]
    ]
    let sse = try frames.map { "data: " + String(decoding: try encodeJSONBody($0), as: UTF8.self) + "\n\n" }.joined() + "data: [DONE]\n\n"
    let http = RecordingTransport(response: sseResponse(sse))
    let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: http)).responses("grok-4-fast-non-reasoning")
    var reports: [TokenUsage] = []
    for try await part in model.stream(.init(messages: [.user("hello")])) {
        if case .finishMetadata(_, let usage?, _) = part { reports.append(usage) }
    }
    #expect(reports.count == 1)
    try assertUsage(reports.first)
}

// Matching-release responses/convert-xai-responses-usage.test.ts.
@Test(arguments: [
    ([100, 50, 0, 0], [100, 100, 0, 50, 50, 0]),
    ([1941, 583, 0, 380], [1941, 1941, 0, 583, 203, 380]),
    ([200, 50, 150, 0], [200, 50, 150, 50, 50, 0]),
    ([4142, 254, 4328, 0], [8470, 4142, 4328, 254, 254, 0]),
    ([200, 583, 150, 380], [200, 50, 150, 583, 203, 380]),
    ([12, 319, 2, 317], [12, 10, 2, 319, 2, 317])
])
func xaiResponsesNormalizesReleasedUsageVectors(_ example: ([Int], [Int])) async throws {
    let (reported, expected) = example
    var usage: [String: JSONValue] = [
        "input_tokens": .number(Double(reported[0])),
        "output_tokens": .number(Double(reported[1]))
    ]
    if reported[2] > 0 {
        usage["input_tokens_details"] = ["cached_tokens": .number(Double(reported[2]))]
    }
    if reported[3] > 0 {
        usage["output_tokens_details"] = ["reasoning_tokens": .number(Double(reported[3]))]
    }
    let body = try encodeJSONBody(response(usage: .object(usage)))
    let http = RecordingTransport(response: jsonResponse(String(decoding: body, as: UTF8.self)))
    let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: http)).responses("grok-4-fast-non-reasoning")
    let result = try await model.generate(.init(messages: [.user("hello")]))
    let actual = try #require(result.usage)
    #expect([
        actual.inputTokens, actual.inputTokensNoCache, actual.inputTokensCacheRead,
        actual.outputTokens, actual.outputTextTokens, actual.outputReasoningTokens
    ] == expected.map(Optional.some))
    #expect(actual.inputTokensCacheWrite == nil)
    #expect(actual.rawValue == .object(usage))
}
