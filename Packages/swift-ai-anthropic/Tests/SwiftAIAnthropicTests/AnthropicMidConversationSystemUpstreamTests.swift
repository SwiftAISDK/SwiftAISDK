import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIAnthropic

@Suite struct AnthropicMidConversationSystemUpstreamTests {
    private let cache: JSONValue = ["type": "ephemeral"]
    private let midConversationBeta = "mid-conversation-system-2026-04-07"

    @Test func keepsLaterSystemMessageInWireMessagesWithOption() async throws {
        // The anthropic-text.json fixture from anthropic-language-model.test.ts.
        let transport = RecordingTransport(response: jsonResponse("""
        {
          "model": "claude-sonnet-4-5-20250929",
          "id": "msg_01VdEjxAP5ahtHKrrRdNBteQ",
          "type": "message",
          "role": "assistant",
          "content": [
            {
              "type": "text",
              "text": "Hello! I'm doing well, thanks for asking. How are you doing today? Is there anything I can help you with?"
            }
          ],
          "stop_reason": "end_turn",
          "stop_sequence": null,
          "usage": {
            "input_tokens": 12,
            "cache_creation_input_tokens": 0,
            "cache_read_input_tokens": 0,
            "cache_creation": {
              "ephemeral_5m_input_tokens": 0,
              "ephemeral_1h_input_tokens": 0
            },
            "output_tokens": 29,
            "service_tier": "standard",
            "inference_geo": "not_available"
          }
        }
        """))
        let provider = try AnthropicProvider(configuration: .init(apiKey: "test-api-key", transport: transport))
        let model = try provider.languageModel("claude-3-haiku-20240307")

        _ = try await model.generate(.init(
            messages: [.user("Hello"), system("Be concise.", options: ["cacheControl": cache])],
            providerOptions: ["anthropic": ["midConversationSystemMessages": true]]
        ))

        let request = try #require(await transport.requests().first)
        let body = try decodeJSONBody(#require(request.body))
        #expect(body["system"] == nil)
        #expect(body["midConversationSystemMessages"] == nil)
        #expect(body["messages"] == [
            ["role": "user", "content": [["type": "text", "text": "Hello"]]],
            ["role": "system", "content": [["type": "text", "text": "Be concise.", "cache_control": cache]]]
        ])
        #expect(request.headers["anthropic-beta"]?.contains(midConversationBeta) == true)
    }

    @Test func firstLaterSystemMessageBecomesTopLevelByDefault() throws {
        let result = try prepare([.user("hi"), system("be concise", options: ["cacheControl": cache])])

        #expect(result.body["system"] == [["type": "text", "text": "be concise", "cache_control": cache]])
        #expect(result.body["messages"] == [["role": "user", "content": [["type": "text", "text": "hi"]]]])
        #expect(!result.betas.contains(midConversationBeta))
    }

    @Test func firstLaterSystemMessageRetainsPositionAndCacheWhenRequested() throws {
        let result = try prepare(
            [.user("hi"), system("be concise", options: ["cacheControl": cache])],
            options: ["midConversationSystemMessages": true]
        )

        #expect(result.body["system"] == nil)
        #expect(result.body["messages"] == [
            ["role": "user", "content": [["type": "text", "text": "hi"]]],
            ["role": "system", "content": [["type": "text", "text": "be concise", "cache_control": cache]]]
        ])
        #expect(result.betas.contains(midConversationBeta))
    }

    @Test func firstPlainSystemBlockCanMoveWithoutCombiningNeighboringUserBlocks() throws {
        let result = try prepare([
            .user("one"), .system("be concise"), .system("cite references"), .user("two")
        ])

        #expect(result.body["system"] == [
            ["type": "text", "text": "be concise"], ["type": "text", "text": "cite references"]
        ])
        #expect(result.body["messages"] == [
            ["role": "user", "content": [["type": "text", "text": "one"]]],
            ["role": "user", "content": [["type": "text", "text": "two"]]]
        ])
    }

    @Test func movingFirstPlainSystemBlockKeepsNeighboringAssistantPrefillsSeparate() throws {
        let result = try prepare([
            .user("hi"), .assistant("first  "), .system("be concise"), .assistant("second  ")
        ])

        #expect(result.body["system"] == [["type": "text", "text": "be concise"]])
        #expect(result.body["messages"] == [
            ["role": "user", "content": [["type": "text", "text": "hi"]]],
            ["role": "assistant", "content": [["type": "text", "text": "first  "]]],
            ["role": "assistant", "content": [["type": "text", "text": "second"]]]
        ])
    }

    @Test func toolChangeOnlySystemMessageEmitsNoEmptyTextBlock() throws {
        let result = try prepare([
            .system("initial"), .user("hi"), .assistant("hello"), system("", options: [
                "toolChanges": [["type": "tool_removal", "toolName": "get_weather"]]
            ])
        ])

        #expect(result.body["messages"]?.arrayValue?.contains([
            "role": "system",
            "content": [["type": "tool_removal", "tool": ["type": "tool_reference", "name": "get_weather"]]]
        ]) == true)
    }

    @Test func systemMessageWithoutTextCachesItsLastToolChange() throws {
        let result = try prepare([
            .system("initial"), .user("hi"), system("", options: [
                "cacheControl": cache,
                "toolChanges": [
                    ["type": "tool_addition", "toolName": "get_forecast"],
                    ["type": "tool_removal", "toolName": "get_weather"]
                ]
            ])
        ])

        #expect(result.body["messages"]?.arrayValue?.last == [
            "role": "system",
            "content": [
                ["type": "tool_addition", "tool": ["type": "tool_reference", "name": "get_forecast"]],
                [
                    "type": "tool_removal",
                    "tool": ["type": "tool_reference", "name": "get_weather"],
                    "cache_control": cache
                ]
            ]
        ])
    }

    @Test func definitionWithItsOwnCacheMarkerDoesNotConsumeAnotherBreakpoint() throws {
        let tool: JSONValue = [
            "type": "function", "name": "get_forecast", "description": "Get forecast",
            "inputSchema": ["type": "object"], "providerOptions": ["anthropic": ["cacheControl": cache]]
        ]
        let toolChange = system("", options: [
            "cacheControl": cache, "toolChanges": [["type": "tool_addition", "tool": tool]]
        ])
        let result = try prepare([.system("initial"), .user("hi"), toolChange])
        #expect(result.body["messages"]?.arrayValue?.last == [
            "role": "system",
            "content": [[
                "type": "tool_addition",
                "tool": [
                    "type": "tool_definition",
                    "definition": [
                        "name": "get_forecast", "description": "Get forecast",
                        "input_schema": ["type": "object"], "cache_control": cache
                    ]
                ]
            ]]
        ])

        // The native converter counts the real definition's own marker.
        // As in the upstream validator test, the skipped outer marker uses no slot.
        let userMessages = (1...4).map { index in
            AIMessage(role: .user, content: [.text("cache \(index)")],
                      providerMetadata: ["anthropic": ["cacheControl": cache]])
        }
        let budget = try prepare([.system("initial"), .user("hi"), toolChange] + userMessages)
        let blocks = try #require(budget.body["messages"]?.arrayValue?.last?["content"]?.arrayValue)
        #expect(blocks.count == 4)
        #expect(blocks.prefix(3).allSatisfy { $0["cache_control"] == cache })
        #expect(blocks[3]["cache_control"] == nil)
        #expect(budget.warnings.map(\.feature) == ["cacheControl breakpoint limit"])
    }

    @Test func requestOptionRequiresBoolean() throws {
        #expect(throws: AIError.invalidArgument(
            argument: "providerOptions.anthropic.midConversationSystemMessages",
            message: "midConversationSystemMessages must be a Boolean."
        )) {
            try prepare([.user("hi")], options: ["midConversationSystemMessages": "true"])
        }
    }

    @Test(arguments: ["claude-fable-5", "claude-fable-5-1", "claude-fable-5-2"])
    func fableCapabilitySnapshot(modelID: String) {
        let capabilities = anthropicModelCapabilities(modelID)
        #expect(capabilities.isKnownModel)
        #expect(capabilities.maxOutputTokens == 128_000)
        #expect(capabilities.rejectsBudgetThinking)
        #expect(capabilities.rejectsForcedToolUse == (modelID != "claude-fable-5"))
        #expect(capabilities.rejectsSamplingParameters)
        #expect(capabilities.rejectsThinkingDisabled)
        #expect(capabilities.rejectsThinkingDisabledAboveHighEffort)
        #expect(capabilities.supportsAdaptiveThinking)
        #expect(!capabilities.supportsBetweenToolsThinking)
        #expect(capabilities.supportsStructuredOutput)
        #expect(capabilities.supportsXhighEffort)
    }

    private func system(_ text: String, options: [String: JSONValue]) -> AIMessage {
        AIMessage(role: .system, content: [.text(text)], providerMetadata: ["anthropic": .object(options)])
    }

    private func prepare(_ messages: [AIMessage], options: [String: JSONValue] = [:]) throws -> AnthropicPreparedCall {
        try AnthropicLanguageModel.body(
            for: .init(messages: messages, providerOptions: ["anthropic": .object(options)]),
            modelID: "claude-sonnet-4-6",
            providerID: "anthropic.messages"
        )
    }
}
