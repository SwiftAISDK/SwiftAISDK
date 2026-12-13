import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIAnthropic

// anthropic-prepare-tools.test.ts and web-tools-20260318.test-d.ts
@Test func anthropicWebToolCallers() throws {
    let direct = ["direct"]
    let tools = [
        AnthropicTools.webSearch_20250305(allowedCallers: direct),
        AnthropicTools.webSearch_20260209(allowedCallers: direct),
        AnthropicTools.webSearch_20260318(allowedCallers: direct),
        AnthropicTools.webFetch_20250910(allowedCallers: direct),
        AnthropicTools.webFetch_20260209(allowedCallers: direct),
        AnthropicTools.webFetch_20260318(allowedCallers: direct)
    ]
    for tool in tools {
        let name = try #require(tool["name"]?.stringValue)
        let result = try anthropicPrepareTools(from: [name: tool])
        #expect(result.tools.first?["allowed_callers"] == ["direct"])
    }
    let omitted = try anthropicPrepareTools(from: [
        "web_search": AnthropicTools.webSearch_20260318(),
        "web_fetch": AnthropicTools.webFetch_20260318()
    ])
    #expect(omitted.tools.count == 2)
    #expect(omitted.tools.allSatisfy { $0["allowed_callers"] == nil })
    let callers = ["direct", "code_execution_20260120"]
    let explicit = try anthropicPrepareTools(from: [
        "web_search": AnthropicTools.webSearch_20260318(allowedCallers: callers),
        "web_fetch": AnthropicTools.webFetch_20260318(allowedCallers: callers)
    ])
    #expect(explicit.tools.count == 2)
    #expect(explicit.tools.allSatisfy { $0["allowed_callers"] == ["direct", "code_execution_20260120"] })
    let empty = try anthropicPrepareTools(from: ["web_fetch": AnthropicTools.webFetch_20250910(allowedCallers: [])])
    #expect(empty.tools.first?["allowed_callers"] == [])
    #expect(throws: AIError.self) {
        try anthropicPrepareTools(from: ["web_search": AnthropicTools.webSearch_20260209(allowedCallers: ["other"])])
    }
}

// map-anthropic-usage-iteration.test.ts
@Test func anthropicAdvisorCacheCreationBreakdown() throws {
    let advisor: [String: JSONValue] = [
        "type": "advisor_message", "model": "claude-opus-4-8", "input_tokens": 100,
        "output_tokens": 10, "cache_creation_input_tokens": 20
    ]
    func mapped(_ breakdown: JSONValue?) throws -> JSONValue {
        var row = advisor
        row["cache_creation"] = breakdown
        return try #require(anthropicUsageIterations(from: [.object(row)])?[0])
    }
    for (fiveMinutes, hour) in [(13, 7), (0, 20)] {
        let short = JSONValue.number(Double(fiveMinutes))
        let long = JSONValue.number(Double(hour))
        let value = try mapped(["ephemeral_5m_input_tokens": short, "ephemeral_1h_input_tokens": long])
        #expect(value == [
            "type": "advisor_message", "model": "claude-opus-4-8", "inputTokens": 100, "outputTokens": 10,
            "cacheCreationInputTokens": 20,
            "cacheCreation": ["ephemeral5mInputTokens": short, "ephemeral1hInputTokens": long]
        ])
    }
    let omitted: [JSONValue?] = [
        nil, .null, ["ephemeral_5m_input_tokens": 0, "ephemeral_1h_input_tokens": 0],
        ["ephemeral_1h_input_tokens": "20"], ["ephemeral_1h_input_tokens": -1],
        ["ephemeral_5m_input_tokens": 2, "ephemeral_1h_input_tokens": 0.5],
        ["ephemeral_1h_input_tokens": 9_007_199_254_740_992], [], "invalid"
    ]
    for input in omitted {
        let iteration = try mapped(input)
        #expect(iteration["cacheCreationInputTokens"] == 20)
        #expect(iteration["cacheCreation"] == nil)
    }
    #expect(try mapped(["ephemeral_5m_input_tokens": .null, "ephemeral_1h_input_tokens": 7])["cacheCreation"] == ["ephemeral1hInputTokens": 7])
}

// anthropic-language-model.test.ts, unmodified JSON and chunk fixtures
@Test(arguments: [false, true])
func anthropicAdvisorRecordedOneHourCacheWrites(streaming: Bool) async throws {
    let suffix = streaming ? "chunks.txt" : "json"
    let url = try #require(Bundle.module.url(forResource: "anthropic-advisor-cache-1h", withExtension: suffix))
    let fixture = try String(contentsOf: url, encoding: .utf8)
    let response: AIHTTPResponse
    if streaming {
        let events = fixture.components(separatedBy: "\n").map { "data: \($0)\n\n" }
        response = sseResponse(events.joined() + "data: [DONE]\n\n")
    } else {
        response = jsonResponse(fixture)
    }
    let transport = RecordingTransport(response: response)
    let provider = try AIProviders.anthropic(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel("claude-sonnet-4-6")
    let request = LanguageModelRequest(messages: [.user("Hello")], tools: [
        "advisor": AnthropicTools.advisor_20260301(model: "claude-opus-4-8", caching: ["type": "ephemeral", "ttl": "1h"])
    ])
    var usage: TokenUsage?
    var metadata: [String: JSONValue] = [:]
    if streaming {
        for try await part in model.stream(request) {
            if case let .finishMetadata(_, finalUsage, finalMetadata) = part {
                usage = finalUsage
                metadata = finalMetadata
            }
        }
    } else {
        let result = try await model.generate(request)
        usage = result.usage
        metadata = result.providerMetadata
    }
    let raw = try #require(usage?.rawValue?["iterations"]?.arrayValue)
    let mapped = try #require(metadata["anthropic"]?["iterations"]?.arrayValue)
    let writes: [JSONValue] = streaming ? [11802, 172] : [11802, 192]
    for tokens in writes {
        #expect(raw.contains {
            $0["type"] == "advisor_message" &&
            $0["cache_creation"] == ["ephemeral_5m_input_tokens": 0, "ephemeral_1h_input_tokens": tokens]
        })
        #expect(mapped.contains {
            $0["type"] == "advisor_message" && $0["model"] == "claude-opus-4-8" &&
            $0["cacheCreationInputTokens"] == tokens &&
            $0["cacheCreation"] == ["ephemeral5mInputTokens": 0, "ephemeral1hInputTokens": tokens]
        })
    }
    #expect(usage?.inputTokens == (streaming ? 21553 : 21581))
    #expect(usage?.inputTokensCacheWrite == 0)
    #expect(usage?.outputTokens == (streaming ? 100 : 97))
}
