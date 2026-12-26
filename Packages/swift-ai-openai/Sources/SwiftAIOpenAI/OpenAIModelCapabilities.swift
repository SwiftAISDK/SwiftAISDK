import Foundation

// Runtime request policies from @ai-sdk/openai@4.0.134's language model catalog.
// Identical rows share a policy. Exact snapshots take precedence over aliases.
let openAILanguageModelPolicies: [String: OpenAILanguageModelCapabilities] = {
    var policies: [String: OpenAILanguageModelCapabilities] = [:]
    func register(_ ids: [String], _ policy: OpenAILanguageModelCapabilities) {
        for id in ids { policies[id] = policy }
    }
    register(["gpt-6.3-astra", "gpt-6.2-astra", "gpt-6.2-sol"], openAILanguageModelPolicy(
        efforts: ["low", "medium", "high", "xhigh", "max"],
        supportsAsyncToolCalling: true,
        supportsPriorityProcessing: true,
        supportsConfigurationUpdate: true,
        supportsPromptCacheRetention: false,
        supportsChatFunctionToolsWithReasoning: false,
        responsesLogprobsRequireNonReasoning: true
    ))
    register(["gpt-6-astra", "gpt-6.1-sol"], openAILanguageModelPolicy(
        efforts: ["low", "medium", "high", "xhigh", "max"],
        supportsAsyncToolCalling: true,
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true,
        supportsConfigurationUpdate: true,
        supportsPromptCacheRetention: false,
        supportsChatFunctionToolsWithReasoning: false,
        responsesLogprobsRequireNonReasoning: true
    ))
    register(["gpt-6.1-terra", "gpt-6-luna", "gpt-6-sol"], openAILanguageModelPolicy(
        efforts: ["none", "low", "medium", "high", "xhigh", "max"],
        supportsNonReasoningParameters: true,
        supportsAsyncToolCalling: true,
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true,
        supportsConfigurationUpdate: true,
        supportsPromptCacheRetention: false,
        supportsChatFunctionToolsWithReasoning: false,
        responsesLogprobsRequireNonReasoning: true
    ))
    register(["gpt-5.6", "gpt-5.6-luna", "gpt-5.6-sol", "gpt-5.6-terra"], openAILanguageModelPolicy(
        efforts: ["none", "low", "medium", "high", "xhigh", "max"],
        supportsNonReasoningParameters: true,
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true,
        supportsConfigurationUpdate: true,
        supportsChatFunctionToolsWithReasoning: false
    ))
    register(["gpt-5.5", "gpt-5.4", "gpt-5.4-mini", "gpt-5.4-nano"], openAILanguageModelPolicy(
        efforts: ["none", "low", "medium", "high", "xhigh"],
        supportsNonReasoningParameters: true,
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true,
        supportsChatFunctionToolsWithReasoning: false
    ))
    register([
        "gpt-5.4-pro", "gpt-5.2-pro", "gpt-5.2-pro-2025-12-11", "gpt-5.4-pro-2026-03-05"
    ], openAILanguageModelPolicy(
        efforts: ["medium", "high", "xhigh"],
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true
    ))
    register(["gpt-5.3-chat-latest", "gpt-5.2-chat-latest", "gpt-5.1-chat-latest"], openAILanguageModelPolicy(
        efforts: ["medium"],
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true
    ))
    register([
        "gpt-5.2", "gpt-5.2-2025-12-11", "gpt-5.4-2026-03-05", "gpt-5.4-mini-2026-03-17",
        "gpt-5.5-2026-04-23", "gpt-5.1-codex-max", "gpt-5.3-codex"
    ], openAILanguageModelPolicy(
        efforts: ["none", "low", "medium", "high", "xhigh"],
        supportsNonReasoningParameters: true,
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true
    ))
    register(["gpt-5.1-codex-mini", "gpt-5.1-codex", "gpt-5.1", "gpt-5.1-2025-11-13"], openAILanguageModelPolicy(
        efforts: ["none", "low", "medium", "high"],
        supportsNonReasoningParameters: true,
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true
    ))
    register(["gpt-5-pro", "gpt-5-pro-2025-10-06"], openAILanguageModelPolicy(
        efforts: ["high"],
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true
    ))
    register([
        "gpt-5", "gpt-5-mini", "gpt-5-nano", "gpt-5-2025-08-07", "gpt-5-mini-2025-08-07"
    ], openAILanguageModelPolicy(
        efforts: ["minimal", "low", "medium", "high"],
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true
    ))
    register([
        "gpt-5-codex", "o3", "o3-2025-04-16", "o3-mini", "o3-mini-2025-01-31", "o4-mini",
        "o4-mini-2025-04-16"
    ], openAILanguageModelPolicy(
        efforts: ["low", "medium", "high"],
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true
    ))
    register([
        "gpt-5-chat-latest", "gpt-3.5-turbo", "gpt-3.5-turbo-0125", "gpt-3.5-turbo-1106",
        "gpt-3.5-turbo-16k", "gpt-3.5-turbo-instruct", "gpt-3.5-turbo-instruct-0914"
    ], openAILanguageModelPolicy(efforts: nil))
    register([
        "gpt-4.1", "gpt-4.1-mini", "gpt-4.1-nano", "gpt-4o", "gpt-4o-mini", "gpt-4.1-2025-04-14",
        "gpt-4.1-mini-2025-04-14", "gpt-4.1-nano-2025-04-14", "gpt-4o-2024-05-13",
        "gpt-4o-2024-08-06", "gpt-4o-2024-11-20", "gpt-4o-audio-preview",
        "gpt-4o-audio-preview-2024-12-17", "gpt-4o-audio-preview-2025-06-03",
        "gpt-4o-mini-2024-07-18", "gpt-4o-mini-audio-preview", "gpt-4o-mini-audio-preview-2024-12-17"
    ], openAILanguageModelPolicy(
        efforts: nil,
        supportsPriorityProcessing: true
    ))
    register([
        "gpt-4o-mini-search-preview", "gpt-4o-mini-search-preview-2025-03-11",
        "gpt-4o-search-preview", "gpt-4o-search-preview-2025-03-11"
    ], openAILanguageModelPolicy(
        efforts: nil,
        supportsPriorityProcessing: true,
        supportsChatTemperatureWithoutReasoning: false
    ))
    register(["gpt-5-nano-2025-08-07"], openAILanguageModelPolicy(
        efforts: ["minimal", "low", "medium", "high"],
        supportsFlexProcessing: true
    ))
    register(["gpt-5.4-nano-2026-03-17"], openAILanguageModelPolicy(
        efforts: ["none", "low", "medium", "high", "xhigh"],
        supportsNonReasoningParameters: true,
        supportsFlexProcessing: true
    ))
    register(["o1", "o1-2024-12-17"], openAILanguageModelPolicy(efforts: ["low", "medium", "high"]))
    register(["gpt-5.2-codex"], openAILanguageModelPolicy(
        efforts: ["low", "medium", "high", "xhigh"],
        supportsFlexProcessing: true,
        supportsPriorityProcessing: true
    ))
    return policies
}()

private let openAIUnknownReasoningModel = openAILanguageModelPolicy(
    efforts: ["low", "medium", "high", "xhigh", "max"],
    supportsAsyncToolCalling: true,
    supportsFlexProcessing: true,
    supportsPriorityProcessing: true,
    supportsConfigurationUpdate: true,
    supportsPromptCacheRetention: false,
    responsesLogprobsRequireNonReasoning: true
)

private let openAIUnknownModel = openAILanguageModelPolicy(efforts: nil)

private func openAILanguageModelPolicy(
    efforts: [String]?,
    supportsNonReasoningParameters: Bool = false,
    supportsAsyncToolCalling: Bool = false,
    supportsFlexProcessing: Bool = false,
    supportsPriorityProcessing: Bool = false,
    supportsConfigurationUpdate: Bool = false,
    supportsPromptCacheRetention: Bool = true,
    supportsChatTemperatureWithoutReasoning: Bool = true,
    supportsChatFunctionToolsWithReasoning: Bool = true,
    responsesLogprobsRequireNonReasoning: Bool = false
) -> OpenAILanguageModelCapabilities {
    OpenAILanguageModelCapabilities(
        isReasoningModel: efforts != nil,
        supportsNonReasoningParameters: supportsNonReasoningParameters,
        supportsConfigurationUpdate: supportsConfigurationUpdate,
        supportsAsyncToolCalling: supportsAsyncToolCalling,
        supportedReasoningEfforts: efforts,
        supportsChatFunctionToolsWithReasoning: supportsChatFunctionToolsWithReasoning,
        supportsFlexProcessing: supportsFlexProcessing,
        supportsPriorityProcessing: supportsPriorityProcessing,
        supportsChatTemperatureWithoutReasoning: supportsChatTemperatureWithoutReasoning,
        supportsPromptCacheRetention: supportsPromptCacheRetention,
        responsesLogprobsRequireNonReasoning: responsesLogprobsRequireNonReasoning
    )
}

/// Returns the request capabilities of an exact model or its dated base alias.
func openAIUnprefixedModelID(_ requestedID: String) -> String {
    guard requestedID.contains("openai.") else { return requestedID }
    return requestedID.replacingOccurrences(
        of: #"^(?:(?:global|us|eu|apac|us-gov|jp|au|ca)\.)?openai\."#, with: "", options: .regularExpression)
}

public func openAILanguageModelCapabilities(_ requestedID: String) -> OpenAILanguageModelCapabilities {
    let modelID = openAIUnprefixedModelID(requestedID)
    if var policy = openAILanguageModelPolicies[modelID] {
        // Dated aliases inherit sampling policy, but not the Responses media gates.
        policy.supportsAudioUnderstanding = modelID == "gpt-6.3-astra"
        policy.supportsVideoUnderstanding = modelID == "gpt-6.3-astra"
        return policy
    }
    let baseModelID = modelID.replacingOccurrences(
        of: #"-[0-9]{4}-[0-9]{2}-[0-9]{2}$"#, with: "", options: .regularExpression
    )
    if let policy = openAILanguageModelPolicies[baseModelID] { return policy }

    // Unlisted first-party reasoning model IDs use the current generic policy.
    // A fine-tune or an alternate deployment name is handled as a custom model.
    if modelID.range(of: #"^o[0-9]+(?:-|$)"#, options: .regularExpression) != nil {
        return openAIUnknownReasoningModel
    }
    guard modelID.range(of: #"^gpt-[0-9]+(?:\.[0-9]+)?(?:-.+)?$"#, options: .regularExpression) != nil else {
        return openAIUnknownModel
    }
    let modelParts = modelID.dropFirst(4).split(separator: "-", maxSplits: 1)
    let version = modelParts[0].split(separator: ".")
    guard Int(version[0]).map({ $0 >= 5 }) ?? false,
          !(version.count == 1 && modelParts.dropFirst().first?.hasPrefix("chat") == true) else {
        return openAIUnknownModel
    }
    return openAIUnknownReasoningModel
}
