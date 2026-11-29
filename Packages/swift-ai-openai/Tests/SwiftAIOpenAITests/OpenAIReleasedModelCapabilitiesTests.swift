import Testing
import SwiftAITransport
@testable import SwiftAIOpenAI

// openai-language-model-capabilities.test.ts, @ai-sdk/openai@4.0.125.
@Test(arguments: [
    ("gpt-5.1", true), ("gpt-5.1-codex-mini", true), ("gpt-5.1-codex", true), ("gpt-5.2", true), ("gpt-5.4",
    true), ("gpt-5.4-mini", true), ("gpt-5.4-nano", true), ("gpt-5.4-2026-03-05", true),
    ("gpt-5.4-mini-2026-03-17", true), ("gpt-5.4-nano-2026-03-17", true), ("gpt-5.5", true),
    ("gpt-5.5-2026-04-23", true), ("gpt-5.6", true), ("gpt-5.6-luna", true), ("gpt-5.6-sol", true),
    ("gpt-5.6-terra", true), ("gpt-6-sol", true), ("gpt-6-luna", true), ("gpt-6.1-terra", true),
    ("gpt-6-astra", false), ("gpt-6.1-sol", false), ("gpt-6.2-astra", false), ("gpt-6.2-sol", false),
    ("gpt-99", false), ("gpt-5.99", false), ("gpt-5.100", false), ("gpt-5", false), ("gpt-5.0", false),
    ("gpt-5-mini", false), ("gpt-5-nano", false), ("gpt-5-pro", false), ("gpt-5-chat-latest", false),
    ("gpt-5.1-chat-latest", false), ("gpt-5.2-chat-latest", false), ("gpt-5.3-chat-latest", false),
    ("gpt-5.2-pro", false), ("gpt-5.4-pro", false), ("ft:gpt-99:org:custom:abc123", false),
    ("acme-gpt-99-proxy", false)
])
func openAIReleasedModelAllowsSamplingAtNone(_ modelID: String, _ expected: Bool) {
    #expect(openAILanguageModelCapabilities(modelID).supportsNonReasoningParameters == expected)
}

@Test(arguments: [
    ("gpt-5.6", false), ("gpt-6-astra", true), ("gpt-6.1", true), ("gpt-7", true), ("gpt-99", true),
    ("custom-model", false)
])
func openAIReleasedModelAsyncTools(_ modelID: String, _ expected: Bool) {
    #expect(openAILanguageModelCapabilities(modelID).supportsAsyncToolCalling == expected)
}

@Test(arguments: [
    ("gpt-5.5", false), ("gpt-5.6", true), ("gpt-5.6-luna", true), ("gpt-5.6-sol", true), ("gpt-5.6-terra",
    true), ("gpt-6-astra", true), ("gpt-6.1", true), ("gpt-99", true)
])
func openAIReleasedModelConfigurationUpdates(_ modelID: String, _ expected: Bool) {
    #expect(openAILanguageModelCapabilities(modelID).supportsConfigurationUpdate == expected)
}

@Test(arguments: [
    ("gpt-5.2", true), ("gpt-5.4", false), ("gpt-5.4-mini", false), ("gpt-5.4-nano", false), ("gpt-5.5",
    false), ("gpt-5.6", false), ("gpt-5.6-luna", false), ("gpt-6-sol", false), ("gpt-6-luna", false),
    ("gpt-6-astra", false), ("gpt-6.1-sol", false), ("gpt-6.1-terra", false), ("gpt-6.2-astra", false),
    ("gpt-6.2-sol", false)
])
func openAIReleasedModelChatFunctionTools(_ modelID: String, _ expected: Bool) {
    #expect(openAILanguageModelCapabilities(modelID).supportsChatFunctionToolsWithReasoning == expected)
}

@Test(arguments: [
    ("o1", false), ("o3", true), ("o4", true), ("o99", true), ("gpt-4.1", false), ("gpt-5", true),
    ("gpt-5.99", true), ("gpt-6-astra", true), ("gpt-6.1-sol", true), ("gpt-6.2-astra", false),
    ("gpt-6.2-sol", false), ("gpt-99", true), ("gpt-99-chat-latest", false), ("ft:gpt-99:org:custom:abc123",
    false), ("acme-gpt-99-proxy", false)
])
func openAIReleasedModelFlex(_ modelID: String, _ expected: Bool) {
    #expect(openAILanguageModelCapabilities(modelID).supportsFlexProcessing == expected)
}

@Test(arguments: [
    ("o1", false), ("o3", true), ("o4", true), ("o99", true), ("gpt-4.1", true), ("gpt-5", true),
    ("gpt-5-nano", true), ("gpt-5.4-nano", true), ("gpt-5.99", true), ("gpt-6-astra", true), ("gpt-99", true),
    ("gpt-99-nano", true), ("gpt-99-chat-latest", false), ("ft:gpt-99:org:custom:abc123", false),
    ("acme-gpt-99-proxy", false)
])
func openAIReleasedModelPriority(_ modelID: String, _ expected: Bool) {
    #expect(openAILanguageModelCapabilities(modelID).supportsPriorityProcessing == expected)
}

@Test(arguments: [
    ("gpt-6-astra", ["low", "medium", "high", "xhigh", "max"]),
    ("gpt-99", ["low", "medium", "high", "xhigh", "max"]),
    ("gpt-5", ["minimal", "low", "medium", "high"]),
    ("gpt-5-nano-2025-08-07", ["minimal", "low", "medium", "high"]),
    ("gpt-5.1", ["none", "low", "medium", "high"]),
    ("gpt-5.2", ["none", "low", "medium", "high", "xhigh"]),
    ("gpt-5.4-mini", ["none", "low", "medium", "high", "xhigh"]),
    ("gpt-5.5", ["none", "low", "medium", "high", "xhigh"]),
    ("gpt-5.6", ["none", "low", "medium", "high", "xhigh", "max"]),
    ("gpt-5.6-luna", ["none", "low", "medium", "high", "xhigh", "max"]),
    ("gpt-5-pro", ["high"]),
    ("gpt-5-codex", ["low", "medium", "high"]),
    ("gpt-5.1-codex-max", ["none", "low", "medium", "high", "xhigh"]),
    ("gpt-5.2-pro", ["medium", "high", "xhigh"]),
    ("gpt-5.3-codex", ["none", "low", "medium", "high", "xhigh"]),
    ("gpt-5.2-chat-latest", ["medium"]),
    ("o3", ["low", "medium", "high"]),
    ("gpt-5-chat-latest", nil),
    ("gpt-4o", nil),
] as [(String, [String]?)])
func openAIReleasedModelEfforts(_ modelID: String, _ expected: [String]?) {
    #expect(openAILanguageModelCapabilities(modelID).supportedReasoningEfforts == expected)
}

@Test(arguments: [
    ("gpt-6.1-sol", true, false),
    ("gpt-6.2-astra", false, false),
    ("gpt-6.2-sol", false, false),
    ("gpt-6.1-terra", true, true)
])
func openAIReleasedModelGPT6Capabilities(
    _ modelID: String, _ supportsFlex: Bool, _ supportsSamplingAtNone: Bool
) async throws {
    let capabilities = openAILanguageModelCapabilities(modelID)
    #expect(capabilities.isReasoningModel)
    #expect(capabilities.supportsFlexProcessing == supportsFlex)
    #expect(capabilities.supportsPriorityProcessing)
    #expect(capabilities.supportsConfigurationUpdate)
    #expect(capabilities.supportsAsyncToolCalling)
    let expectedEfforts = (supportsSamplingAtNone ? ["none"] : []) + ["low", "medium", "high", "xhigh", "max"]
    #expect(capabilities.supportedReasoningEfforts == expectedEfforts)
    #expect(capabilities.supportsNonReasoningParameters == supportsSamplingAtNone)
    #expect(!capabilities.supportsChatFunctionToolsWithReasoning)

    let transport = RecordingTransport(response: jsonResponse(#"{"id":"resp_1","status":"completed","output":[]}"#))
    let provider = try OpenAIProvider(configuration: .init(apiKey: "test-api-key", transport: transport))
    _ = try await provider.responses(modelID).generate(.init(messages: [.system("System"), .user("Hello")]))
    let request = try #require((await transport.requests()).first)
    let body = try decodeJSONBody(#require(request.body))
    #expect(body["input"]?[0]?["role"] == "developer")
}

@Test(arguments: [
    "gpt-5.3-chat-latest", "gpt-5.2-chat-latest", "gpt-5.1-codex-mini", "gpt-5.1-codex",
    "gpt-5.1-chat-latest", "gpt-5-codex", "gpt-5-chat-latest"
])
func openAIReleasedDiscontinuedLanguageModelsKeepTheirCatalogRows(_ modelID: String) {
    #expect(openAILanguageModelPolicies[modelID] != nil)
}

@Test(arguments: ["gpt-image-1", "dall-e-3", "dall-e-2"])
func openAIReleasedDiscontinuedImageModelsKeepTheirCatalogRows(_ modelID: String) {
    #expect(openAIImageSupportsFileInputs(modelID) != nil)
}
