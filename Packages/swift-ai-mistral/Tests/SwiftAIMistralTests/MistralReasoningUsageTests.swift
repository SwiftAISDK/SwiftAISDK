import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIMistral

// convert-mistral-usage.test.ts and mistral-chat-language-model.test.ts at @ai-sdk/mistral 4.0.99.
@Test func mistralReasoningTokenUsage() {
    for (output, reasoning, text) in [(731, 92 as Int?, 639), (50, nil, 50), (3, 9, 0)] {
        let raw: JSONValue = [
            "prompt_tokens": 27, "completion_tokens": .number(Double(output)), "total_tokens": .number(Double(27 + output)),
            "completion_tokens_details": ["reasoning_tokens": reasoning.map { .number(Double($0)) } ?? .null]
        ]
        #expect(mistralUsage(from: ["usage": raw]) == TokenUsage(
            inputTokens: 27, outputTokens: output, totalTokens: 27 + output, inputTokensNoCache: 27,
            outputTextTokens: text, outputReasoningTokens: reasoning, rawValue: raw))
    }
}

@Test func mistralReasoningUsageDetailsPreservedInChatAndStream() async throws {
    let bytes = try Data(contentsOf: #require(Bundle.module.url(forResource: "mistral-usage-details", withExtension: "json")))
    let events = try String(contentsOf: #require(Bundle.module.url(forResource: "mistral-usage-details.chunks", withExtension: "txt")), encoding: .utf8)
        .split(separator: "\n")
    let http = RecordingTransport(responses: [
        AIHTTPResponse(statusCode: 200, headers: [:], body: bytes),
        sseResponse(events.map { "data: \($0)\n\n" }.joined() + "data: [DONE]\n\n")
    ])
    let provider = try AIProviders.mistral(configuration: .init(apiKey: "test", transport: http))
    let model = try provider.languageModel("mistral-small-latest")
    let request = LanguageModelRequest(messages: [.user("Hello")])
    let result = try await model.generate(request)
    var final: TokenUsage?
    for try await part in model.stream(request) {
        if case .finishMetadata(_, let usage, _) = part { final = usage }
    }
    let last = try #require(events.last)
    for (usage, data) in [(result.usage, bytes), (final, Data(last.utf8))] {
        let raw = try decodeJSONBody(data)
        #expect(usage == TokenUsage(inputTokens: 20, outputTokens: 2, totalTokens: 22, inputTokensNoCache: 20,
            outputTextTokens: 1, outputReasoningTokens: 1, rawValue: raw["usage"]))
    }
}
