import Foundation
import Testing
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAITransport
@testable import SwiftAIXAI

// xai-responses-language-model.test.ts, @ai-sdk/xai@5.0.52.
@Suite struct XAIReleasedResponsesTests {
    private let searchArguments: JSONValue = ["query": "ai sdk", "limit": "5", "mode": "Latest"]
    private let mcp = XAITools.mcpServer(serverURL: "https://mcp.deepwiki.com/mcp", serverLabel: "deepwiki")

    @Test(arguments: [("grok-4.3", "xhigh"), ("grok-4.20-multi-agent", "high")])
    func mapsReasoningEffortByExactModelAndFallback(_ modelID: String, _ effort: String) async throws {
        let response: JSONValue = [
            "id": "resp_123", "object": "response", "status": "completed", "model": .string(modelID), "output": [],
            "usage": ["input_tokens": 10, "output_tokens": 5]
        ]
        let transport = RecordingTransport(response: jsonResponse(String(decoding: try encodeJSONBody(response), as: UTF8.self)))
        let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: transport)).responses(modelID)
        _ = try await model.generate(.init(messages: [.user("hello")], reasoning: "xhigh"))
        let request = try #require((await transport.requests()).first)
        let body = try decodeJSONBody(#require(request.body))
        #expect(body["reasoning"]?["effort"]?.stringValue == effort)
    }

    @Test func preservesSearchArgumentsInProviderToolCall() async throws {
        let response: JSONValue = [
            "id": "resp_123", "object": "response", "status": "completed", "model": "grok-4-fast-non-reasoning",
            "output": [try searchItem(status: "completed", arguments: searchArguments)],
            "usage": ["input_tokens": 10, "output_tokens": 5]
        ]
        let transport = RecordingTransport(response: jsonResponse(String(decoding: try encodeJSONBody(response), as: UTF8.self)))
        let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: transport))
            .responses("grok-4-fast-non-reasoning")
        let result = try await model.generate(.init(messages: [.user("hello")], tools: ["x_search": XAITools.xSearch()]))
        let tool = try #require(result.toolCalls.first)
        #expect(tool.name == "x_search")
        #expect(tool.providerExecuted)
        #expect(try secureJSONParse(tool.arguments) == searchArguments)
    }

    @Test func preservesMCPArgumentsInProviderToolCall() async throws {
        let rawURL = try #require(Bundle.module.url(forResource: "xai-mcp-tool.1", withExtension: "json"))
        let transport = RecordingTransport(response: jsonResponse(try String(contentsOf: rawURL, encoding: .utf8)))
        let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: transport)).responses("grok-4.7")
        let result = try await model.generate(.init(messages: [.user("hello")], tools: ["mcp": mcp]))
        let tool = try #require(result.toolCalls.first)
        #expect(tool.name == "mcp")
        #expect(tool.providerExecuted)
        #expect(tool.arguments == #"{"repoName":"vercel/ai"}"#)
        #expect(try secureJSONParse(tool.arguments) == ["repoName": "vercel/ai"])
    }

    @Test func preservesStreamedSearchArgumentsThroughToolCompletion() async throws {
        let input = String(decoding: try encodeJSONBody(searchArguments), as: UTF8.self)
        let chunks: [JSONValue] = [
            ["type": "response.created", "response": [
                "id": "resp_123", "object": "response", "model": "grok-4-fast-non-reasoning", "status": "in_progress", "output": []
            ]],
            ["type": "response.output_item.added", "item": try searchItem(status: "in_progress"), "output_index": 0],
            ["type": "response.custom_tool_call_input.delta", "item_id": "ctc_123", "output_index": 0, "delta": .string(input)],
            ["type": "response.custom_tool_call_input.done", "item_id": "ctc_123", "output_index": 0, "input": .string(input)],
            ["type": "response.output_item.done", "item": try searchItem(status: "completed", arguments: searchArguments), "output_index": 0],
            ["type": "response.completed", "response": [
                "id": "resp_123", "object": "response", "status": "completed", "output": [],
                "usage": ["input_tokens": 10, "output_tokens": 5]
            ]]
        ]
        let response = try chunks.map { Data("data: ".utf8) + (try encodeJSONBody($0)) + Data("\n\n".utf8) }
        let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: XAIReleasedResponseTransport(chunks: response)))
            .responses("grok-4-fast-non-reasoning")
        let tools = try await toolParts(from: model.stream(.init(messages: [.user("hello")], tools: ["x_search": XAITools.xSearch()])))
        #expect(tools.map(\.kind) == ["start", "delta", "end", "call", "result"])
        let tool = try #require(tools.compactMap(\.call).first)
        #expect(tool.name == "x_search")
        #expect(tool.providerExecuted)
        #expect(try secureJSONParse(tool.arguments) == searchArguments)
    }

    @Test func streamsMCPInputLifecycleWithFinalArguments() async throws {
        let url = try #require(Bundle.module.url(forResource: "xai-mcp-tool.1.chunks", withExtension: "txt"))
        let fixture = try String(contentsOf: url, encoding: .utf8)
        let response = fixture.split(whereSeparator: \.isNewline).map { Data("data: \($0)\n\n".utf8) }
        let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: XAIReleasedResponseTransport(chunks: response)))
            .responses("grok-4.7")
        let tools = try await toolParts(from: model.stream(.init(messages: [.user("hello")], tools: ["mcp": mcp])))
        #expect(tools.map(\.kind) == ["start", "delta", "end", "call", "result"])
        #expect(tools.dropFirst().first?.delta == #"{"repoName":"vercel/ai"}"#)
        let tool = try #require(tools.compactMap(\.call).first)
        #expect(tool.name == "mcp")
        #expect(tool.providerExecuted)
        #expect(tool.arguments == #"{"repoName":"vercel/ai"}"#)
        #expect(try secureJSONParse(tool.arguments) == ["repoName": "vercel/ai"])
    }

    @Test func parsesCompletedEventLargerThan64MiB() async throws {
        let prefix = #"data: {"type":"response.completed","response":{"id":"resp_1","created_at":1700000000,"model":"grok-4.5","object":"response","status":"completed","usage":{"input_tokens":10,"output_tokens":20,"total_tokens":30},"output":[{"type":"image_generation_call","id":"ig_1","status":"completed","result":""#
        let body = [Data(prefix.utf8)]
            + Array(repeating: Data(repeating: 65, count: 1_024 * 1_024), count: 65)
            + [Data("\"}]}}\n\n".utf8)]
        let model = try XAIProvider(configuration: .init(apiKey: "test-key", transport: XAIReleasedResponseTransport(chunks: body)))
            .responses("grok-4.5")
        var finishes: [TokenUsage?] = []
        for try await part in model.stream(.init(messages: [.user("hello")])) {
            if case .error = part { Issue.record("Unexpected xAI Responses stream error") }
            if case let .finishMetadata(reason, usage, _) = part {
                #expect(reason == "stop")
                finishes.append(usage)
            }
        }
        #expect(finishes.count == 1)
        let usage = try #require(finishes.first ?? nil)
        #expect(usage.inputTokens == 10)
        #expect(usage.outputTokens == 20)
    }

    private func searchItem(status: String, arguments: JSONValue? = nil) throws -> JSONValue {
        let input = try arguments.map { String(decoding: try encodeJSONBody($0), as: UTF8.self) } ?? ""
        return [
            "type": "custom_tool_call", "id": "ctc_123", "call_id": "xs_call_123", "name": "x_keyword_search",
            "input": .string(input), "status": .string(status)
        ]
    }

    private func toolParts(
        from stream: AsyncThrowingStream<LanguageStreamPart, Error>
    ) async throws -> [(kind: String, delta: String?, call: AIToolCall?)] {
        var parts: [(String, String?, AIToolCall?)] = []
        for try await part in stream {
            switch part {
            case .toolInputStart: parts.append(("start", nil, nil))
            case let .toolInputDelta(_, delta, _): parts.append(("delta", delta, nil))
            case .toolInputEnd: parts.append(("end", nil, nil))
            case let .toolCall(call): parts.append(("call", nil, call))
            case .toolResult: parts.append(("result", nil, nil))
            default: break
            }
        }
        return parts
    }
}

private struct XAIReleasedResponseTransport: AIStreamingTransport {
    var chunks: [Data]

    func send(_ request: AIHTTPRequest) async throws -> AIHTTPResponse {
        throw AIError.invalidResponse(provider: "xai", message: "Expected a streaming request")
    }

    func stream(_ request: AIHTTPRequest) async throws -> AIHTTPStreamResponse {
        AIHTTPStreamResponse(
            statusCode: 200, headers: ["content-type": "text/event-stream"],
            body: AsyncThrowingStream { continuation in
                for chunk in chunks { continuation.yield(chunk) }
                continuation.finish()
            }
        )
    }
}
