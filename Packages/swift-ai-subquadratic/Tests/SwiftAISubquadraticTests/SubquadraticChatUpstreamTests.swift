import Foundation
import SwiftAIProvider
import SwiftAISubquadratic
import SwiftAITransport
import Testing

@Suite struct SubquadraticChatUpstreamTests {
    private let functions: [String: JSONValue] = ["weather": ["type": "object", "properties": [:]], "time": ["type": "object", "properties": [:]]]

    private func prepare(_ request: LanguageModelRequest) async throws -> (JSONValue, [AIWarning]) {
        let transport = SubquadraticTestTransport(body: try subqFixture("chat-completion"))
        let result = try await subqChat(transport).generate(request)
        return (try await transport.requestBody(), result.warnings)
    }

    @Test func omitsTemperaturesOtherThanOne() async throws {
        let (omitted, warnings) = try await prepare(.init(messages: subqPrompt, temperature: 0.2))
        #expect(omitted["temperature"] == nil)
        #expect(warnings == [.init(type: "unsupported", feature: "temperature", message: "SubQ only supports a temperature of 1. temperature is omitted.")])
        let (kept, keptWarnings) = try await prepare(.init(messages: subqPrompt, temperature: 1))
        #expect(kept["temperature"] == 1)
        #expect(keptWarnings.isEmpty)
    }

    @Test(arguments: [("minimal", "low"), ("low", "low"), ("medium", "high"), ("high", "high"), ("xhigh", "max"), ("max", "max"), ("none", "low")])
    func mapsReasoning(reasoning: String, effort: String) async throws {
        let (body, warnings) = try await prepare(.init(messages: subqPrompt, reasoning: reasoning))
        #expect(body["reasoning_effort"] == .string(effort))
        #expect(warnings == (reasoning == effort ? [] : [.init(type: "compatibility", feature: "reasoning",
            message: #"reasoning "\#(reasoning)" is not directly supported by this model. mapped to effort "\#(effort)"."#)]))
    }

    @Test func keepsExplicitProviderEffortAndOmitsDefault() async throws {
        let (ordinary, _) = try await prepare(.init(messages: subqPrompt))
        #expect(ordinary["reasoning_effort"] == nil)
        let (explicit, _) = try await prepare(.init(messages: subqPrompt, reasoning: "max",
            providerOptions: SubquadraticLanguageModelChatOptions(reasoningEffort: "medium").providerOptions))
        #expect(explicit["reasoning_effort"] == "medium")
    }

    @Test(arguments: ["auto", "none"]) func keepsAutoAndNoneToolChoice(choice: String) async throws {
        let (body, warnings) = try await prepare(.init(messages: subqPrompt, tools: functions, toolChoice: .string(choice)))
        #expect(body["tool_choice"] == .string(choice))
        #expect(body["tools"]?.arrayValue?.count == 2)
        #expect(warnings.isEmpty)
    }

    @Test func sendsRequiredToolChoiceAsAuto() async throws {
        let (body, warnings) = try await prepare(.init(messages: subqPrompt, tools: functions, toolChoice: "required"))
        #expect(body["tool_choice"] == "auto")
        #expect(body["tools"]?.arrayValue?.count == 2)
        #expect(warnings.count == 1)
        #expect(warnings.first?.type == "unsupported")
        #expect(warnings.first?.feature == "toolChoice")
        #expect(warnings.first?.message?.contains("Using 'auto' instead.") == true)
    }

    @Test func sendsOnlyNamedToolWithAutoChoice() async throws {
        let choice: JSONValue = ["type": "tool", "toolName": "time"]
        let (body, warnings) = try await prepare(.init(messages: subqPrompt, tools: functions, toolChoice: choice))
        #expect(body["tool_choice"] == "auto")
        #expect(body["tools"]?.arrayValue?.map { $0["function"]?["name"] } == ["time"])
        #expect(body["tools"]?.arrayValue?.first?["type"] == "function")
        #expect(warnings.count == 1)
        #expect(warnings.first?.type == "unsupported")
        #expect(warnings.first?.feature == "toolChoice")
        #expect(warnings.first?.message?.contains("Only the 'time' tool is sent with 'auto' tool choice.") == true)
    }

    @Test func sendsStrictJSONSchemaByDefault() async throws {
        let schema: JSONValue = ["type": "object", "properties": ["answer": ["type": "number"]], "required": ["answer"], "additionalProperties": false]
        let (body, _) = try await prepare(.init(messages: subqPrompt, responseFormat: .json(schema: schema)))
        #expect(body["response_format"] == ["type": "json_schema", "json_schema": ["schema": schema, "strict": true, "name": "response"]])
    }

    @Test func returnsGeneratedContentAndUsage() async throws {
        let data = try subqFixture("chat-completion")
        let result = try await subqChat(SubquadraticTestTransport(body: data)).generate(.init(messages: subqPrompt))
        #expect(result.content == [.reasoning("17*23 = 391."), .text("391")])
        #expect(result.finishReason == "stop")
        #expect(result.usage?.inputTokens == 114)
        #expect(result.usage?.inputTokensNoCache == 114)
        #expect(result.usage?.inputTokensCacheRead == 0)
        #expect(result.usage?.inputTokensCacheWrite == nil)
        #expect(result.usage?.outputTokens == 10)
        #expect(result.usage?.outputTextTokens == 3)
        #expect(result.usage?.outputReasoningTokens == 7)
        #expect(result.usage?.rawValue == (try decodeJSONBody(data))["usage"])
    }

    @Test func countsCachedTokensAsPartOfPromptTokens() async throws {
        var response = try #require(try decodeJSONBody(subqFixture("chat-completion")).objectValue)
        response["usage"] = ["prompt_tokens": 7242, "completion_tokens": 25, "total_tokens": 7267,
                            "prompt_tokens_details": ["cached_tokens": 7168], "completion_tokens_details": ["reasoning_tokens": 22]]
        let result = try await subqChat(SubquadraticTestTransport(json: .object(response))).generate(.init(messages: subqPrompt))
        #expect(result.usage?.inputTokens == 7242)
        #expect(result.usage?.inputTokensNoCache == 74)
        #expect(result.usage?.inputTokensCacheRead == 7168)
        #expect(result.usage?.outputTokens == 25)
        #expect(result.usage?.outputTextTokens == 3)
        #expect(result.usage?.outputReasoningTokens == 22)
    }

    @Test func streamsReasoningTextAndUsage() async throws {
        let transport = SubquadraticTestTransport(body: try subqFixture("chat-completion-stream", extension: "txt"), headers: ["content-type": "text/event-stream"])
        let parts = try await collect(transport)
        let request = try await transport.requestBody()
        #expect(request["stream"] == true)
        #expect(request["stream_options"] == ["include_usage": true])
        #expect(parts.compactMap { part -> String? in
            switch part {
            case let .reasoningDeltaPart(_, delta, _): return "reasoning:\(delta)"
            case let .textDeltaPart(_, delta, _): return "text:\(delta)"
            default: return nil
            }
        } == ["reasoning:17*23 = 391.", "text:391"])
        let finish = try #require(parts.compactMap { part -> (String?, TokenUsage?)? in
            if case let .finishMetadata(reason, usage, _) = part { return (reason, usage) }
            return nil
        }.first)
        #expect(finish.0 == "stop")
        #expect(finish.1?.inputTokens == 113)
        #expect(finish.1?.inputTokensNoCache == 113)
        #expect(finish.1?.inputTokensCacheRead == 0)
        #expect(finish.1?.outputTokens == 10)
        #expect(finish.1?.outputTextTokens == 3)
        #expect(finish.1?.outputReasoningTokens == 7)
    }

    @Test func returnsEncryptedReasoningAsMetadata() async throws {
        let data = try subqFixture("chat-completion-encrypted-reasoning")
        let trace = try #require(try decodeJSONBody(data)["choices"]?.arrayValue?.first?["message"]?["reasoning"])
        let result = try await subqChat(SubquadraticTestTransport(body: data)).generate(.init(messages: subqPrompt))
        #expect(result.content == [.reasoning("", providerMetadata: ["subquadratic": ["encryptedContent": trace]]), .text("391")])
        #expect(result.reasoning.isEmpty)
        #expect(result.usage?.outputTokens == 10)
        #expect(result.usage?.outputTextTokens == 3)
        #expect(result.usage?.outputReasoningTokens == 7)
    }

    @Test(arguments: [false, true]) func streamsEncryptedReasoningAsMetadata(split: Bool) async throws {
        var body = try String(decoding: subqFixture("chat-completion-encrypted-reasoning-stream", extension: "txt"), as: UTF8.self)
        let capture = try #require(body.range(of: #""reasoning":"rt1\.[^"]+""#, options: .regularExpression))
        let trace = String(body[capture].dropFirst(#""reasoning":""#.count).dropLast())
        if split {
            body = body.replacingOccurrences(of: #""delta":{"content":"391","reasoning":"\#(trace)"},"finish_reason":"stop""#,
                with: #""delta":{"reasoning":"\#(trace.prefix(9))"},"finish_reason":null,"logprobs":null}]}"# + "\n\n"
                    + #"data: {"id":"chatcmpl-split","object":"chat.completion.chunk","created":1796072231,"model":"subq-savant-1.4","choices":[{"index":0,"delta":{"content":"391","reasoning":"\#(trace.dropFirst(9))"},"finish_reason":"stop""#)
        }
        #expect(body.components(separatedBy: #""reasoning":""#).count - 1 == (split ? 2 : 1))
        let transport = SubquadraticTestTransport(body: Data(body.utf8), headers: ["content-type": "text/event-stream"])
        let parts = try await collect(transport)
        let reasoning = parts.filter { part in
            switch part {
            case .reasoningStart, .reasoningDeltaPart, .reasoningDelta, .reasoningEnd: return true
            default: return false
            }
        }
        #expect(reasoning == [.reasoningStart(id: "reasoning-0"), .reasoningEnd(id: "reasoning-0", providerMetadata: ["subquadratic": ["encryptedContent": .string(trace)]])])
        #expect(parts.compactMap { if case let .textDeltaPart(_, delta, _) = $0 { delta } else { nil } } == ["391"])
    }

    @Test func replaysEncryptedReasoningInReasoningContent() async throws {
        let data = try subqFixture("chat-completion-encrypted-reasoning")
        let trace = try #require(try decodeJSONBody(data)["choices"]?.arrayValue?.first?["message"]?["reasoning"])
        let prompt = subqPrompt + [AIMessage(role: .assistant, content: [.reasoning("", providerMetadata: ["subquadratic": ["encryptedContent": trace]]), .text("391")]), .user("And 17*24?")]
        let (body, _) = try await prepare(.init(messages: prompt))
        let messages = try #require(body["messages"]?.arrayValue)
        #expect(messages.count == 3)
        #expect(messages.dropFirst().first == ["role": "assistant", "content": "391", "reasoning_content": trace])
    }

    @Test func surfacesChatCompletionsErrorMessage() async throws {
        let transport = try SubquadraticTestTransport(json: ["error": ["message": "'temperature' must be 1.", "type": "invalid_request_error", "code": "unsupported_value"]], status: 400)
        do {
            _ = try await subqChat(transport).generate(.init(messages: subqPrompt))
            Issue.record("Expected HTTP 400")
        } catch AIError.apiCall(let error) {
            #expect(error.message == "'temperature' must be 1.")
            #expect(error.statusCode == 400)
        }
    }

    private func collect(_ transport: SubquadraticTestTransport) async throws -> [LanguageStreamPart] {
        var parts: [LanguageStreamPart] = []
        for try await part in subqChat(transport).stream(.init(messages: subqPrompt)) { parts.append(part) }
        return parts
    }
}
