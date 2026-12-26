@testable import SwiftAIAzure
@testable import SwiftAIOpenAI
@testable import SwiftAI
@testable import SwiftAIProvider
@testable import SwiftAIProviderUtilities
@testable import SwiftAITransport
import Foundation
import Testing

// Translations of @ai-sdk/azure 4.0.126 `azure-openai-provider.test.ts` cases plus the
// shared OpenAIChatLanguageModel request policy that Azure chat inherits upstream.

private let parityAzureChatResponse = #"{"id":"chatcmpl-1","object":"chat.completion","created":1,"model":"test-deployment","choices":[{"index":0,"message":{"role":"assistant","content":"ok"},"finish_reason":"stop"}],"usage":{"prompt_tokens":1,"completion_tokens":1,"total_tokens":2}}"#
private let parityAzureHelloJSON: JSONValue = [["role": "user", "content": "Hello"]]

private func parityAzureProvider(_ transport: RecordingTransport) throws -> AzureOpenAIProvider {
    try AIProviders.azure(resourceName: "test-resource", configuration: AzureOpenAIProviderSettings(apiKey: "test-api-key", transport: transport))
}

@Test(arguments: ["azure", "openai"])
func parityAzureChatAcceptsCacheBreakpointsAndImageDetail(_ namespace: String) async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    let model = try parityAzureProvider(transport).chat("test-deployment")
    let cache: JSONValue = ["mode": "explicit"]
    _ = try await model.generate(.init(messages: [
        .init(role: .system, content: [.text("Instructions")], providerMetadata: [namespace: ["promptCacheBreakpoint": cache]]),
        .user("Hello")
    ]))
    _ = try await model.generate(.init(messages: [
        .init(role: .user, content: [.imageURL("https://example.com/a.png", providerMetadata: [namespace: ["imageDetail": "low"]])])
    ]))
    let bodies = try await transport.requests().map { try decodeJSONBody(#require($0.body)) }
    #expect(bodies[0]["messages"] == [
        ["role": "system", "content": [["type": "text", "text": "Instructions", "prompt_cache_breakpoint": cache]]],
        ["role": "user", "content": "Hello"]
    ])
    #expect(bodies[1]["messages"] == [
        ["role": "user", "content": [["type": "image_url", "image_url": ["url": "https://example.com/a.png", "detail": "low"]]]]
    ])
}

@Test func parityAzureResponsesAcceptsOpenAIOptionsOnIndividualParts() async throws {
    let response = jsonResponse(#"{"id":"resp-1","status":"completed","output_text":"Hello"}"#)
    let transport = RecordingTransport(responses: [response, response])
    let model = try parityAzureProvider(transport).responses("test-deployment")
    let cache: JSONValue = ["mode": "explicit"]
    _ = try await model.generate(.init(messages: [
        .init(role: .system, content: [.text("Instructions")], providerMetadata: ["openai": ["promptCacheBreakpoint": cache]]),
        .user("Hello")
    ]))
    _ = try await model.generate(.init(messages: [
        .init(role: .user, content: [.imageURL("https://example.com/a.png", providerMetadata: ["openai": ["imageDetail": "low"]])])
    ]))
    let bodies = try await transport.requests().map { try decodeJSONBody(#require($0.body)) }
    #expect(bodies[0]["input"] == [
        ["role": "system", "content": [["type": "input_text", "text": "Instructions", "prompt_cache_breakpoint": cache]]],
        ["role": "user", "content": [["type": "input_text", "text": "Hello"]]]
    ])
    #expect(bodies[1]["input"] == [
        ["role": "user", "content": [["type": "input_image", "image_url": "https://example.com/a.png", "detail": "low"]]]
    ])
}

@Test func parityAzureChatAcceptsOptionsUnderTheAzureKey() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    _ = try await parityAzureProvider(transport).chat("test-deployment").generate(LanguageModelRequest(
        messages: [.user("Hello")], providerOptions: ["azure": ["user": "azure-user"]]
    ))
    let body = try decodeJSONBody(try #require(await transport.requests().first?.body))
    #expect(body["user"] == "azure-user")
}

@Test func parityAzureChatMergesOpenAIAndAzureOptionsPreferringAzure() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    _ = try await parityAzureProvider(transport).chat("test-deployment").generate(LanguageModelRequest(
        messages: [.user("Hello")],
        providerOptions: ["openai": ["user": "openai-user", "logitBias": ["50256": -100]], "azure": ["user": "azure-user"]]
    ))
    let body = try decodeJSONBody(try #require(await transport.requests().first?.body))
    #expect(body["user"] == "azure-user")
    #expect(body["logit_bias"] == ["50256": -100])
}

// Upstream Azure chat is `OpenAIChatLanguageModel`, which always sends `json_schema` for schemas.
@Test func parityAzureChatSendsJSONSchemaResponseFormatWithoutStructuredOutputsSetting() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    let schema: JSONValue = ["type": "object", "properties": ["value": ["type": "string"]], "required": ["value"]]
    let result = try await parityAzureProvider(transport).chat("test-deployment").generate(LanguageModelRequest(
        messages: [.user("Hello")], responseFormat: .json(schema: schema, name: nil, description: nil)
    ))
    let body = try decodeJSONBody(try #require(await transport.requests().first?.body))
    #expect(body == [
        "model": "test-deployment",
        "messages": parityAzureHelloJSON,
        "response_format": ["type": "json_schema", "json_schema": ["name": "response", "strict": true, "schema": schema]]
    ])
    #expect(result.warnings.isEmpty)
}

@Test func parityAzureChatWarnsForAzureReasoningSummaryAndUnsupportedServiceTier() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    let result = try await parityAzureProvider(transport).chat("gpt-4o-mini").generate(LanguageModelRequest(
        messages: [.user("Hello")], providerOptions: ["azure": ["reasoningSummary": "auto", "serviceTier": "flex"]]
    ))
    let body = try decodeJSONBody(try #require(await transport.requests().first?.body))
    #expect(body == ["model": "gpt-4o-mini", "messages": parityAzureHelloJSON])
    #expect(result.warnings == [
        AIWarning(type: "unsupported", feature: "reasoningSummary", message: "reasoningSummary is only supported by the Responses API, not the Chat Completions API"),
        AIWarning(type: "unsupported", feature: "serviceTier", message: "flex processing is only available for o3, o4-mini, and gpt-5 models")
    ])
}

@Test func parityAzureDeepSeekSendsJSONSchemaResponseFormatForStructuredOutput() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    let schema: JSONValue = [
        "type": "object",
        "properties": ["sentiment": ["type": "string"]],
        "required": ["sentiment"],
        "additionalProperties": false
    ]
    _ = try await parityAzureProvider(transport).deepseek("deepseek-v4-flash").generate(LanguageModelRequest(
        messages: [.user("Hello")], responseFormat: .json(schema: schema, name: nil, description: nil), reasoning: "high"
    ))
    let body = try decodeJSONBody(try #require(await transport.requests().first?.body))
    #expect(body == [
        "messages": parityAzureHelloJSON,
        "model": "deepseek-v4-flash",
        "reasoning_effort": "high",
        "response_format": ["json_schema": ["name": "response", "schema": schema, "strict": true], "type": "json_schema"]
    ])
}

@Test func parityAzureDeepSeekParsesProviderOptionsFromTheAzureNamespace() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    _ = try await parityAzureProvider(transport).deepseek("deepseek-v4-flash").generate(LanguageModelRequest(
        messages: [.user("Hello")], reasoning: "high", providerOptions: ["azure": ["reasoningEffort": "max"]]
    ))
    let body = try decodeJSONBody(try #require(await transport.requests().first?.body))
    #expect(body == ["messages": parityAzureHelloJSON, "model": "deepseek-v4-flash", "reasoning_effort": "max"])
}

// Upstream resolves the Azure OpenAI resource lazily (`getResourceName` runs per request),
// so Speech/MAI-only configurations can be created without one.
@Test func parityAzureAllowsAudioOnlyConfigurationAndFailsOpenAIRequestsLazily() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    let provider = try AIProviders.azure(
        configuration: AzureOpenAIProviderSettings(apiKey: "test-api-key", transport: transport),
        audioSettings: AzureOpenAIAudioSettings(speechBaseURL: "https://speech.example.com")
    )
    await #expect(throws: AIError.invalidURL("Azure requires ProviderSettings.baseURL or AZURE_RESOURCE_NAME/resourceName.")) {
        _ = try await provider.chat("test-deployment").generate(LanguageModelRequest(messages: [.user("Hello")]))
    }
    #expect(await transport.requests().isEmpty)
}

@Test func azureChatPrefersAzurePartOptionsOverOpenAI() async throws {
    let transport = RecordingTransport(response: jsonResponse(parityAzureChatResponse))
    let model = try parityAzureProvider(transport).chat("test-deployment")
    let meta: [String: JSONValue] = [
        "azure": ["imageDetail": "low", "promptCacheBreakpoint": ["mode": "explicit"]],
        "openai": ["imageDetail": "high", "promptCacheBreakpoint": ["mode": "other"]]
    ]
    _ = try await model.generate(.init(messages: [.init(role: .user, content: [
        .imageURL("https://example.com/a.png", providerMetadata: meta)
    ])]))
    let body = try decodeJSONBody(#require(await transport.requests().first?.body))
    #expect(body["messages"]?[0]?["content"]?[0] == ["type": "image_url",
        "image_url": ["url": "https://example.com/a.png", "detail": "low"], "prompt_cache_breakpoint": ["mode": "explicit"]])
}
