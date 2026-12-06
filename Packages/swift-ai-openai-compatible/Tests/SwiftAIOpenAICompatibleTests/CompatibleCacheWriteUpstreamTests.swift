import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIOpenAICompatible

@Suite struct CompatibleCacheWriteUpstreamTests {
    @Test(arguments: [0, 1, 2, 3]) func mapsCacheReadAndWriteCounts(index: Int) throws {
        let cases: [(prompt: Int, completion: Int, read: Int, write: Int?, uncached: Int)] = [
            (3680, 5, 0, 3678, 2), (1000, 100, 400, 500, 100), (100, 20, 10, 0, 90), (100, 20, 10, nil, 90),
        ]
        let test = cases[index]
        let response: JSONValue = ["prompt_tokens": .number(Double(test.prompt)), "completion_tokens": .number(Double(test.completion)),
            "prompt_tokens_details": ["cached_tokens": .number(Double(test.read)), "cache_write_tokens": test.write.map { .number(Double($0)) } ?? .null]]
        let usage = try #require(openAICompatibleUpstreamChatUsage(response))
        #expect(usage.inputTokens == test.prompt)
        #expect(usage.inputTokensNoCache == test.uncached)
        #expect(usage.inputTokensCacheRead == test.read)
        #expect(usage.inputTokensCacheWrite == test.write)
        #expect(usage.outputTokens == test.completion)
        #expect(usage.outputTextTokens == test.completion)
        #expect(usage.outputReasoningTokens == 0)
        #expect(usage.rawValue == response)
    }

    @Test(arguments: [false, true]) func reportsCacheWritesInGenerateAndStreamingFinish(stream: Bool) async throws {
        let raw: JSONValue = ["prompt_tokens": 2000, "completion_tokens": 20, "total_tokens": 2020,
            "prompt_tokens_details": ["cached_tokens": 1152, "cache_write_tokens": 256]]
        let body: Data
        if stream {
            body = Data((#"data: {"id":"chat-id","choices":[{"delta":{"content":"Hello"}}]}"# + "\n\n"
                + #"data: {"choices":[{"delta":{},"finish_reason":"stop"}],"usage":{"prompt_tokens":2000,"completion_tokens":20,"total_tokens":2020,"prompt_tokens_details":{"cached_tokens":1152,"cache_write_tokens":256}}}"#
                + "\n\ndata: [DONE]\n\n").utf8)
        } else {
            body = try encodeJSONBody(["id": "chat-id", "choices": [["message": ["role": "assistant", "content": "Hello"], "finish_reason": "stop"]], "usage": raw])
        }
        let transport = RecordingTransport(response: AIHTTPResponse(statusCode: 200, headers: ["content-type": stream ? "text/event-stream" : "application/json"], body: body))
        let http = AIProviderHTTPClient(providerID: "test-provider.chat", transport: transport, url: { _, path in try requireURL("https://my.api.com/v1" + path) })
        let model = OpenAICompatibleChatModel(modelID: "test-provider", config: .init(http: http, baseURL: "https://my.api.com/v1"))
        let prompt = LanguageModelRequest(messages: [.user("Hello")])
        let usage: TokenUsage?
        if stream {
            var finishUsage: TokenUsage?
            for try await part in model.stream(prompt) {
                if case let .finishMetadata(reason, value, _) = part {
                    #expect(reason == "stop")
                    finishUsage = value
                }
            }
            usage = finishUsage
        } else { usage = try await model.generate(prompt).usage }
        #expect(usage == .init(inputTokens: 2000, outputTokens: 20, totalTokens: 2020, inputTokensNoCache: 592,
            inputTokensCacheRead: 1152, inputTokensCacheWrite: 256, outputTextTokens: 20, outputReasoningTokens: 0, rawValue: raw))
    }
}
