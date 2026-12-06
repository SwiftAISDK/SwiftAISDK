import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIAlibaba

// alibaba-chat-language-model.test.ts and convert-to-alibaba-chat-messages.test.ts.
@Suite struct AlibabaReasoningAndCacheUpstreamTests {
    @Test func selectsPublishedProviderEffortsAndFallsBackToBudgetForOlderQwen() throws {
        let efforts: [(String, String, String)] = [
            ("qwen4-max", "high", "high"), ("deepseek-v4-pro-0813", "max", "max"),
            ("kimi-k3.1-pro", "none", "none"), ("qwen3.7-max", "none", "none"),
            ("glm-5.3", "none", "low"), ("glm-5.3", "xhigh", "high"),
            ("qwen3.7-max", "max", "xhigh"), ("qwen3.7-max-2026-09-01", "max", "xhigh")
        ]
        for (model, requested, expected) in efforts {
            let call = try prepare(model, reasoning: requested)
            #expect(call.body["reasoning_effort"] == .string(expected))
            #expect(call.body["thinking_budget"] == nil)
            #expect(call.body["enable_thinking"] == nil)
            if requested == expected { #expect(call.warnings.isEmpty) }
            else { #expect(call.warnings.map(\.type) == ["compatibility"]) }
        }
        let older = try prepare("qwen3-max-2026-01-23", reasoning: "high")
        #expect(older.body["enable_thinking"] == true)
        #expect((older.body["thinking_budget"]?.intValue ?? 0) > 0)
        #expect(older.body["reasoning_effort"] == nil)
    }

    @Test func keepsExplicitEffortBudgetAndCacheSettings() throws {
        let model = "qwen4-max"
        let options: JSONValue = [
            "reasoningEffort": "xhigh", "thinkingBudget": 2048,
            "promptCacheOptions": ["mode": "implicit", "ttl": "1h"]
        ]
        let messages: [AIMessage] = [.init(role: .user, content: [
            .text("Think", providerMetadata: ["alibaba": ["cacheControl": ["type": "ephemeral", "ttl": "1h"]]])
        ])]
        let call = try prepare(model, reasoning: "low", messages: messages, options: options, stream: true)
        #expect(call.body["reasoning_effort"] == "xhigh")
        #expect(call.body["thinking_budget"] == 2048)
        #expect(call.body["enable_thinking"] == nil)
        #expect(call.body["prompt_cache_options"] == ["mode": "implicit", "ttl": "1h"])
        #expect(call.body["messages"]?[0]?["content"]?[0]?["cache_control"] == ["type": "ephemeral", "ttl": "1h"])
        #expect(call.body["stream"] == true)
    }

    @Test func carriesVideoURLAndInlineDataInUserPrompt() throws {
        let messages: [AIMessage] = [.init(role: .user, content: [
            .videoURL("https://example.com/video.mp4", mediaType: "video/mp4"),
            .file(mimeType: "video/mp4", data: Data([1, 2, 3]))
        ])]
        let call = try prepare("qwen3.8-omni-flash", messages: messages)
        #expect(call.body["messages"]?[0]?["content"] == [
            ["type": "video_url", "video_url": ["url": "https://example.com/video.mp4"]],
            ["type": "video_url", "video_url": ["url": "data:video/mp4;base64,AQID"]]
        ])
    }

    @Test func splitCacheWriteTTLCountsRemainInRawUsage() throws {
        let raw: JSONValue = ["usage": [
            "prompt_tokens": 100, "completion_tokens": 20, "total_tokens": 120,
            "prompt_tokens_details": ["cached_tokens": 30, "cache_creation_input_tokens": 20, "cache_creation": [
                "ephemeral_5m_input_tokens": 5, "ephemeral_1h_input_tokens": 15
            ]]
        ]]
        let usage = try #require(alibabaUsage(from: raw))
        #expect(usage.inputTokensNoCache == 50)
        #expect(usage.inputTokensCacheRead == 30)
        #expect(usage.inputTokensCacheWrite == 20)
        #expect(usage.rawValue == raw["usage"])
    }

    private func prepare(
        _ model: String, reasoning: String? = nil, messages: [AIMessage] = [.user("test")],
        options: JSONValue = [:], stream: Bool = false
    ) throws -> AlibabaPreparedCall {
        try alibabaPreparedCall(for: .init(messages: messages, reasoning: reasoning, providerOptions: ["alibaba": options]),
                                modelID: model, stream: stream, transformRequestBody: nil)
    }
}
