@testable import SwiftAIOpenAICompatible
@testable import SwiftAI
@testable import SwiftAIProvider
@testable import SwiftAIProviderUtilities
@testable import SwiftAITransport
import Foundation
import Testing
@testable import SwiftAIOpenAI

// Translations of `packages/openai/src/chat/openai-chat-language-model.test.ts`
// (@ai-sdk/openai 4.0.118) that cover the OpenAI Chat Completions request policy.

private let parityChatTextResponse = #"{"id":"chatcmpl-1","object":"chat.completion","created":1711115037,"model":"gpt-4o","choices":[{"index":0,"message":{"role":"assistant","content":"Hello"},"finish_reason":"stop"}],"usage":{"prompt_tokens":4,"completion_tokens":30,"total_tokens":34}}"#

private func parityChatRequest(
    _ modelID: String,
    _ request: LanguageModelRequest
) async throws -> (body: [String: JSONValue], warnings: [AIWarning]) {
    let transport = RecordingTransport(response: jsonResponse(parityChatTextResponse))
    let provider = try AIProviders.openAI(configuration: OpenAIProviderSettings(apiKey: "test-key", transport: transport))
    let result = try await provider.chat(modelID).generate(request)
    let body = try decodeJSONBody(try #require((await transport.requests()).first?.body))
    return (try #require(body.objectValue), result.warnings)
}

private let parityChatHello: [AIMessage] = [.user("Hello")]

@Test(arguments: ["gpt-5.5", "gpt-5.6", "custom-model"])
func parityOpenAIPromptCacheBreakpointSupport(_ modelID: String) async throws {
    let cache: JSONValue = ["mode": "explicit"]
    let request = LanguageModelRequest(messages: [.init(role: .user, content: [
        .text("Hello", providerMetadata: ["openai": ["promptCacheBreakpoint": cache]])
    ])])
    let (chat, warnings) = try await parityChatRequest(modelID, request)
    let transport = RecordingTransport(response: jsonResponse(#"{"id":"resp-1","status":"completed","output_text":"Hello"}"#))
    let provider = try AIProviders.openAI(configuration: .init(apiKey: "test-key", transport: transport))
    let result = try await provider.responses(modelID).generate(request)
    let responses = try decodeJSONBody(#require(await transport.requests().first?.body))
    if modelID == "gpt-5.5" {
        let expected = AIWarning(type: "unsupported", feature: "promptCacheBreakpoint",
            message: "This model does not support prompt cache breakpoints, so they were not sent.")
        #expect(warnings == [expected])
        #expect(result.warnings == [expected])
        #expect(chat["messages"] == [["role": "user", "content": "Hello"]])
        #expect(responses["input"] == [["role": "user", "content": [["type": "input_text", "text": "Hello"]]]])
    } else {
        #expect(warnings.isEmpty)
        #expect(result.warnings.isEmpty)
        #expect(chat["messages"]?[0]?["content"] == [["type": "text", "text": "Hello", "prompt_cache_breakpoint": cache]])
        #expect(responses["input"]?[0]?["content"] == [["type": "input_text", "text": "Hello", "prompt_cache_breakpoint": cache]])
    }
}

@Test func parityOpenAIChatPreservesExplicitPromptCacheBreakpoints() async throws {
    let cache: JSONValue = ["mode": "explicit"]
    let options: [String: JSONValue] = ["openai": ["promptCacheBreakpoint": cache]]
    let (body, _) = try await parityChatRequest("gpt-5.6", .init(messages: [
        .init(role: .system, content: [.text("Instructions")], providerMetadata: options),
        .init(role: .user, content: [
            .text("Hello", providerMetadata: options),
            .imageURL("https://example.com/image.png", providerMetadata: options),
            .data(mimeType: "audio/wav", data: Data([0, 1, 2, 3]), providerMetadata: options),
            .providerReference(mimeType: "application/pdf", reference: ["openai": "file-pdf-123"], providerMetadata: options)
        ]),
        .init(role: .assistant, content: [.text("Cached assistant content", providerMetadata: options)]),
        .init(role: .tool, content: [.toolResult(.init(toolCallID: "cached-tool", toolName: "cached-tool",
            result: "Cached tool content", modelOutput: ["type": "text", "value": "Cached tool content", "providerOptions": .object(options)]))])
    ]))
    let messages = try #require(body["messages"]?.arrayValue)
    #expect(messages[0]["content"] == [["type": "text", "text": "Instructions", "prompt_cache_breakpoint": cache]])
    #expect(messages[1]["content"] == [
        ["type": "text", "text": "Hello", "prompt_cache_breakpoint": cache],
        ["type": "image_url", "image_url": ["url": "https://example.com/image.png"], "prompt_cache_breakpoint": cache],
        ["type": "input_audio", "input_audio": ["data": "AAECAw==", "format": "wav"], "prompt_cache_breakpoint": cache],
        ["type": "file", "file": ["file_id": "file-pdf-123"], "prompt_cache_breakpoint": cache]
    ])
    #expect(messages[2]["content"] == [["type": "text", "text": "Cached assistant content", "prompt_cache_breakpoint": cache]])
    #expect(messages[3]["content"] == [["type": "text", "text": "Cached tool content", "prompt_cache_breakpoint": cache]])
}
private let parityChatHelloJSON: JSONValue = .array([.object(["role": "user", "content": "Hello"])])

@Test(arguments: ["gpt-4o-search-preview", "gpt-4o-mini-search-preview", "gpt-4o-mini-search-preview-2025-03-11"])
func parityOpenAIChatRemovesTemperatureForSearchPreviewModels(modelID: String) async throws {
    let (body, warnings) = try await parityChatRequest(modelID, LanguageModelRequest(messages: parityChatHello, temperature: 0.7))

    #expect(body["model"]?.stringValue == modelID)
    #expect(body["temperature"] == nil)
    #expect(warnings == [AIWarning(
        type: "unsupported",
        feature: "temperature",
        message: "temperature is not supported for the search preview models and has been removed."
    )])
}

@Test func parityOpenAIChatSendsFlexServiceTier() async throws {
    let (body, warnings) = try await parityChatRequest("o4-mini", LanguageModelRequest(
        messages: parityChatHello, providerOptions: ["openai": ["serviceTier": "flex"]]
    ))
    #expect(body == ["model": "o4-mini", "messages": parityChatHelloJSON, "service_tier": "flex"])
    #expect(warnings.isEmpty)
}

@Test func parityOpenAIChatWarnsAndDropsFlexServiceTierForUnsupportedModel() async throws {
    let (body, warnings) = try await parityChatRequest("gpt-4o-mini", LanguageModelRequest(
        messages: parityChatHello, providerOptions: ["openai": ["serviceTier": "flex"]]
    ))
    #expect(body["service_tier"] == nil)
    #expect(warnings == [AIWarning(
        type: "unsupported",
        feature: "serviceTier",
        message: "flex processing is only available for o3, o4-mini, and gpt-5 models"
    )])
}

@Test(arguments: [("gpt-4o-mini", "priority"), ("gpt-4o", "priority"), ("o3", "priority"), ("gpt-4o", "fast"), ("gpt-5.6-sol", "ultrafast")])
func parityOpenAIChatSendsSupportedPriorityServiceTiers(modelID: String, tier: String) async throws {
    let (body, warnings) = try await parityChatRequest(modelID, LanguageModelRequest(
        messages: parityChatHello, providerOptions: ["openai": ["serviceTier": .string(tier)]]
    ))
    #expect(body["service_tier"]?.stringValue == tier)
    #expect(warnings.isEmpty)
}

@Test(arguments: ["priority", "fast"])
func parityOpenAIChatWarnsAndDropsPriorityServiceTierForUnsupportedModel(tier: String) async throws {
    let (body, warnings) = try await parityChatRequest("gpt-5-nano-2025-08-07", LanguageModelRequest(
        messages: parityChatHello, providerOptions: ["openai": ["serviceTier": .string(tier)]]
    ))
    #expect(body["service_tier"] == nil)
    #expect(warnings == [AIWarning(
        type: "unsupported",
        feature: "serviceTier",
        message: "priority processing is only available for supported models (gpt-4, gpt-5, gpt-5-mini, o3, o4-mini) and requires Enterprise access. gpt-5-nano is not supported"
    )])
}

@Test func parityOpenAIChatPassesSettings() async throws {
    let (body, warnings) = try await parityChatRequest("gpt-3.5-turbo", LanguageModelRequest(
        messages: parityChatHello,
        providerOptions: ["openai": ["logitBias": ["50256": -100], "parallelToolCalls": false, "user": "test-user-id"]]
    ))
    #expect(body == [
        "logit_bias": ["50256": -100],
        "messages": parityChatHelloJSON,
        "model": "gpt-3.5-turbo",
        "parallel_tool_calls": false,
        "user": "test-user-id"
    ])
    #expect(warnings.isEmpty)
}

@Test func parityOpenAIChatForwardsJSONSchemaResponseFormat() async throws {
    let schema: JSONValue = [
        "type": "object",
        "properties": ["value": ["type": "string"]],
        "required": ["value"],
        "additionalProperties": false,
        "$schema": "http://json-schema.org/draft-07/schema#"
    ]
    let (body, warnings) = try await parityChatRequest("gpt-4o-2024-08-06", LanguageModelRequest(
        messages: parityChatHello, responseFormat: .json(schema: schema, name: nil, description: nil)
    ))
    #expect(body == [
        "messages": parityChatHelloJSON,
        "model": "gpt-4o-2024-08-06",
        "response_format": [
            "json_schema": ["name": "response", "schema": schema, "strict": true],
            "type": "json_schema"
        ]
    ])
    #expect(warnings.isEmpty)
}

@Test func parityOpenAIChatForwardsJSONObjectWithoutSchema() async throws {
    let (body, _) = try await parityChatRequest("gpt-4o-2024-08-06", LanguageModelRequest(
        messages: parityChatHello, responseFormat: .json(schema: nil, name: nil, description: nil)
    ))
    #expect(body == ["model": "gpt-4o-2024-08-06", "messages": parityChatHelloJSON, "response_format": ["type": "json_object"]])
}

@Test func parityOpenAIChatClearsSamplingForReasoningModels() async throws {
    let (body, warnings) = try await parityChatRequest("o4-mini", LanguageModelRequest(
        messages: parityChatHello, temperature: 0.5, topP: 0.7, presencePenalty: 0.3, frequencyPenalty: 0.2
    ))
    #expect(body == ["model": "o4-mini", "messages": parityChatHelloJSON])
    #expect(warnings == [
        AIWarning(type: "unsupported", feature: "temperature", message: "temperature is not supported for reasoning models"),
        AIWarning(type: "unsupported", feature: "topP", message: "topP is not supported for reasoning models"),
        AIWarning(type: "unsupported", feature: "frequencyPenalty", message: "frequencyPenalty is not supported for reasoning models"),
        AIWarning(type: "unsupported", feature: "presencePenalty", message: "presencePenalty is not supported for reasoning models")
    ])
}

@Test func parityOpenAIChatRejectsFunctionToolsWhenReasoningCannotBeDisabled() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityChatTextResponse))
    let provider = try OpenAIProvider(configuration: .init(apiKey: "test-key", transport: transport))
    await #expect(throws: AIError.invalidArgument(
        argument: "tools", message: "The Chat Completions API does not support function tools with gpt-6.2-astra. Use the Responses API instead."
    )) {
        _ = try await provider.chat("gpt-6.2-astra").generate(.init(
            messages: parityChatHello,
            tools: ["lookup": ["type": "object"]]
        ))
    }
    #expect(await transport.requests().isEmpty)
}

@Test(arguments: ["openai", "azure"])
func parityOpenAIChatWarnsThatReasoningSummaryIsNotSupported(namespace: String) async throws {
    let transport = RecordingTransport(response: jsonResponse(parityChatTextResponse))
    let provider = try AIProviders.openAI(configuration: OpenAIProviderSettings(
        apiKey: "test-key", transport: transport, name: namespace == "azure" ? "azure" : nil
    ))
    let warnings = try await provider.chat("o3").generate(LanguageModelRequest(
        messages: parityChatHello, providerOptions: [namespace: ["reasoningSummary": "detailed"]]
    )).warnings
    let body = try decodeJSONBody(try #require((await transport.requests()).first?.body))
    #expect(body == ["model": "o3", "messages": parityChatHelloJSON])
    #expect(warnings == [AIWarning(
        type: "unsupported",
        feature: "reasoningSummary",
        message: "reasoningSummary is only supported by the Responses API, not the Chat Completions API"
    )])
}

@Test func parityOpenAIChatMapsMaxReasoningToXHighForGPT6() async throws {
    let (body, warnings) = try await parityChatRequest("gpt-6-sol", LanguageModelRequest(messages: parityChatHello, reasoning: "max"))
    #expect(body["reasoning_effort"]?.stringValue == "xhigh")
    #expect(warnings == [AIWarning(
        type: "compatibility",
        feature: "reasoning",
        message: #"reasoning "max" is not directly supported by this model. mapped to effort "xhigh"."#
    )])
}

@Test func parityOpenAIChatStripsSamplingAndLogprobsForGPT6() async throws {
    let (body, warnings) = try await parityChatRequest("gpt-6-astra", LanguageModelRequest(
        messages: parityChatHello, temperature: 0.5, topP: 0.7,
        providerOptions: ["openai": ["reasoningEffort": "low", "logprobs": 5]]
    ))
    #expect(body == ["model": "gpt-6-astra", "messages": parityChatHelloJSON, "reasoning_effort": "low"])
    #expect(warnings == [
        AIWarning(type: "unsupported", feature: "temperature", message: "temperature is not supported for reasoning models"),
        AIWarning(type: "unsupported", feature: "topP", message: "topP is not supported for reasoning models"),
        AIWarning(type: "other", message: "logprobs is not supported for reasoning models"),
        AIWarning(type: "other", message: "topLogprobs is not supported for reasoning models")
    ])
}

@Test(arguments: ["none", "minimal"])
func parityOpenAIChatMapsUnsupportedGPT6ReasoningToLowest(reasoning: String) async throws {
    let (body, warnings) = try await parityChatRequest("gpt-6-astra", LanguageModelRequest(messages: parityChatHello, reasoning: reasoning))
    #expect(body == ["model": "gpt-6-astra", "messages": parityChatHelloJSON, "reasoning_effort": "low"])
    #expect(warnings == [AIWarning(
        type: "compatibility",
        feature: "reasoning",
        message: "reasoning \"\(reasoning)\" is not directly supported by this model. mapped to effort \"low\"."
    )])
}

@Test func parityOpenAIChatClearsTemperatureWhenReasoningNoneOnO4Mini() async throws {
    let (body, warnings) = try await parityChatRequest("o4-mini", LanguageModelRequest(messages: parityChatHello, temperature: 0.5, reasoning: "none"))
    #expect(body == ["model": "o4-mini", "messages": parityChatHelloJSON, "reasoning_effort": "low"])
    #expect(warnings == [
        AIWarning(type: "compatibility", feature: "reasoning", message: #"reasoning "none" is not directly supported by this model. mapped to effort "low"."#),
        AIWarning(type: "unsupported", feature: "temperature", message: "temperature is not supported for reasoning models")
    ])
}

@Test func parityOpenAIChatPromptCacheRetentionGPT6() async throws {
    let (body, warnings) = try await parityChatRequest("gpt-6-astra", LanguageModelRequest(
        messages: parityChatHello, providerOptions: ["openai": ["promptCacheRetention": "24h"]]
    ))
    #expect(body["prompt_cache_retention"] == nil)
    #expect(warnings == [AIWarning(
        type: "unsupported",
        feature: "promptCacheRetention",
        message: "promptCacheRetention is not supported by GPT-6 and later models; use promptCacheOptions instead"
    )])
}

@Test func parityOpenAIChatRemovesStringPropertyNamesFromResponseSchemasAndWarns() async throws {
    let (body, warnings) = try await parityChatRequest("gpt-4o-2024-08-06", LanguageModelRequest(
        messages: parityChatHello,
        responseFormat: .json(schema: [
            "type": "object",
            "properties": ["variables": [
                "type": "object",
                "propertyNames": ["type": "string", "format": "uuid"],
                "additionalProperties": ["type": "string"]
            ]],
            "required": ["variables"],
            "additionalProperties": false
        ], name: nil, description: nil)
    ))
    #expect(body == [
        "model": "gpt-4o-2024-08-06",
        "messages": parityChatHelloJSON,
        "response_format": [
            "type": "json_schema",
            "json_schema": [
                "name": "response",
                "strict": true,
                "schema": [
                    "type": "object",
                    "properties": ["variables": ["type": "object", "additionalProperties": ["type": "string"]]],
                    "required": ["variables"],
                    "additionalProperties": false
                ]
            ]
        ]
    ])
    #expect(warnings == [AIWarning(
        type: "compatibility",
        feature: "JSON Schema propertyNames",
        message: "OpenAI does not support JSON Schema propertyNames. It was removed before sending the schema, so OpenAI will not enforce property-name constraints."
    )])
}

@Test func parityOpenAIChatSendsResponseSchemaWithoutAddingAdditionalProperties() async throws {
    let schema: JSONValue = ["type": "object", "properties": ["value": ["type": "string"]], "required": ["value"]]
    let (body, _) = try await parityChatRequest("gpt-4o-2024-08-06", LanguageModelRequest(
        messages: parityChatHello, responseFormat: .json(schema: schema, name: "test-name", description: "test description")
    ))
    #expect(body["response_format"] == [
        "type": "json_schema",
        "json_schema": ["name": "test-name", "description": "test description", "strict": true, "schema": schema]
    ])
}

@Test func parityOpenAIChatSendsToolSchemaUnchanged() async throws {
    let schema: JSONValue = ["type": "object", "properties": ["value": ["type": "string"]], "required": ["value"]]
    let (body, _) = try await parityChatRequest("gpt-4o-2024-08-06", LanguageModelRequest(
        messages: parityChatHello,
        tools: ["test-tool": schema],
        toolChoice: ["type": "tool", "toolName": "test-tool"]
    ))
    #expect(body["tools"] == [["type": "function", "function": ["name": "test-tool", "parameters": schema]]])
    #expect(body["tool_choice"] == ["type": "function", "function": ["name": "test-tool"]])
}

@Test func openAIRegionalModelAndCachePolicies() {
    for (name, expected) in [("global.openai.gpt-5.6-sol", true), ("us.openai.gpt-6.1-sol", true),
        ("openai.gpt-5.6-sol", true), ("global.openai.gpt-4o", false),
        ("eu.openai.gpt-5-chat-latest", false), ("custom.openai.gpt-5.6-sol", false)] {
        #expect(openAILanguageModelCapabilities(name).isReasoningModel == expected)
    }
    for model in ["gpt-6.3-astra", "gpt-6-sol", "gpt-6-sol-2026-09-01", "gpt-5.6", "gpt-5.6-luna",
                  "gpt-5.5", "gpt-5.5-2026-04-23", "gpt-5", "gpt-4.1-mini", "gpt-4o", "o4-mini"] {
        let enabled = model.hasPrefix("gpt-6") || model.hasPrefix("gpt-5.6")
        for endpoint in ["responses", "chat"] {
            let caps = openaiModelCapabilities(model)?.endpoints[endpoint]?.capabilities
            if caps != nil { #expect(caps?["promptCache"]?["breakpoints"]?.boolValue == enabled) }
        }
    }
    #expect(openaiModelCapabilities("gpt-5.6")?.endpoints["responses"]?.capabilities["promptCache"]?["breakpoints"] == true)
    #expect(openaiModelCapabilities("gpt-5.5")?.endpoints["chat"]?.capabilities["promptCache"]?["breakpoints"] == false)
}

@Test func openAIWireBreakpointsAreRemovedOnceWithoutEditingData() {
    let block: JSONValue = ["type": "input_text", "text": "ok", "prompt_cache_breakpoint": ["mode": "explicit"]]
    let arguments: JSONValue = ["prompt_cache_breakpoint": "user data"]
    let input: [JSONValue] = [["content": [block, block]], ["output": [block], "arguments": arguments]]
    var warnings: [AIWarning] = []
    let filtered = openAIWithoutPromptCacheBreakpoints(input, chat: false, warnings: &warnings)
    let clean: JSONValue = ["type": "input_text", "text": "ok"]
    #expect(filtered == [["content": [clean, clean]], ["output": [clean], "arguments": arguments]])
    #expect(warnings.map(\.feature) == ["promptCacheBreakpoint"])
    #expect(input[0]["content"]?[0] == block)
    warnings.removeAll()
    #expect(openAIWithoutPromptCacheBreakpoints(filtered, chat: false, warnings: &warnings) == filtered)
    #expect(warnings.isEmpty)
}

@Test func openAIResponsesOptionsFollowNamespacePriority() throws {
    let open: JSONValue = ["imageDetail": "low", "promptCacheBreakpoint": ["mode": "explicit"]]
    let azure: JSONValue = ["imageDetail": "high", "promptCacheBreakpoint": ["mode": "azure"]]
    for (namespace, metadata, expected) in [
        ("azure", ["openai": open, "azure": azure], azure),
        ("azure", ["openai": open, "azure": ["other": true]], open),
        ("custom", ["openai": open], .null), ("openai", ["azure": azure], .null)] {
        let input = AIContentPart.imageURL("https://example.com/a.png", providerMetadata: metadata)
        let result = try openAIResponsesInputContentPart((0, input), providerID: namespace + ".responses")
        #expect(result?["prompt_cache_breakpoint"] == expected["promptCacheBreakpoint"])
        #expect(result?["detail"] == expected["imageDetail"])
    }
}
