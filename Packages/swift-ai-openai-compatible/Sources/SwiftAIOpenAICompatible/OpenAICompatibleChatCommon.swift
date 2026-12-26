import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
public func openAICompatibleHTTPStatusError(provider: String, response: AIHTTPResponse) -> AIError {
    let body: String
    body = openAICompatibleErrorMessage(from: response.body) ?? response.bodyText
    guard !response.headers.isEmpty else {
        return .apiCall(provider: provider, statusCode: response.statusCode, body: body)
    }
    return .apiCall(
        provider: provider,
        statusCode: response.statusCode,
        body: body,
        headers: response.headers
    )
}
func openAICompatibleErrorMessage(from data: Data) -> String? {
    guard let json = try? decodeJSONBody(data) else { return nil }
    return json["error"]?["message"]?.stringValue ?? json["error"]?.stringValue ?? json["message"]?.stringValue
}
func openAICompatibleStreamError(from raw: JSONValue) -> (message: String, rawValue: JSONValue)? {
    if let error = raw["error"] {
        return (
            error["message"]?.stringValue ?? openAICompatibleJSONString(error) ?? "OpenAI-compatible stream error.",
            error
        )
    }
    if let message = raw["message"]?.stringValue,
       raw["type"] != nil || raw["code"] != nil || raw["param"] != nil {
        return (message, raw)
    }
    return nil
}
/// Remove only wire-level breakpoints on message and tool output blocks.
/// The contents of JSON tool arguments and provider metadata are opaque.
public func openAIWithoutPromptCacheBreakpoints(_ messages: [JSONValue], chat: Bool, warnings: inout [AIWarning]) -> [JSONValue] {
    var removed = false
    let cleaned = messages.map { message -> JSONValue in
        guard var item = message.objectValue else { return message }
        for key in ["content", "output"] {
            guard let blocks = item[key]?.arrayValue else { continue }
            var changed = false
            let parts = blocks.map { value -> JSONValue in
                guard var block = value.objectValue, block.removeValue(forKey: "prompt_cache_breakpoint") != nil else { return value }
                changed = true
                return .object(block)
            }
            guard changed else { continue }
            removed = true
            if chat, parts.count == 1, parts[0]["type"] == "text", let text = parts[0]["text"] {
                item[key] = text
            } else {
                item[key] = .array(parts)
            }
        }
        return .object(item)
    }
    if removed {
        warnings.append(AIWarning(type: "unsupported", feature: "promptCacheBreakpoint",
            message: "This model does not support prompt cache breakpoints, so they were not sent."))
    }
    return cleaned
}

func openAICompatibleJSONString(_ value: JSONValue) -> String? {
    guard let data = try? encodeJSONBody(value) else { return nil }
    return String(data: data, encoding: .utf8)
}
public func openAICompatibleChatTools(
    from tools: [String: JSONValue],
    normalizeSchema: (@Sendable (JSONValue) throws -> (schema: JSONValue, warnings: [AIWarning]))? = nil,
    warnings: inout [AIWarning]
) throws -> [JSONValue] {
    try tools.compactMap { name, schema in
        let object = schema.objectValue
        if object?["type"]?.stringValue == "provider" || object?["id"]?.stringValue != nil {
            return nil
        }
        // Upstream `prepareTools` sends `tool.inputSchema` as `parameters`;
        // description and strict stay at the function level.
        let parameters = aiFunctionToolInputSchema(schema)
        var function: [String: JSONValue] = [
            "name": .string(name),
            "parameters": parameters
        ]
        if let description = aiFunctionToolDescription(schema) {
            function["description"] = .string(description)
        }
        if let strict = object?["strict"], strict != .null {
            function["strict"] = strict
        }
        if let normalizeSchema {
            let normalized = try normalizeSchema(parameters)
            function["parameters"] = normalized.schema
            warnings.append(contentsOf: normalized.warnings)
        }
        return .object([
            "type": .string("function"),
            "function": .object(function)
        ])
    }
}
func openAICompatibleChatToolChoice(from value: JSONValue?) -> JSONValue? {
    if let string = value?.stringValue {
        switch string {
        case "auto", "none", "required":
            return .string(string)
        default:
            return nil
        }
    }
    guard let object = value?.objectValue else { return nil }
    switch object["type"]?.stringValue {
    case "auto", "none", "required":
        return object["type"]
    case "tool":
        guard let toolName = object["toolName"]?.stringValue ?? object["tool_name"]?.stringValue else {
            return nil
        }
        return .object([
            "type": .string("function"),
            "function": .object(["name": .string(toolName)])
        ])
    default:
        return nil
    }
}
func openAICompatibleChatOptions(from extraBody: [String: JSONValue], supportsStructuredOutputs: Bool) -> [String: JSONValue] {
    var output = extraBody
    output.removeValue(forKey: "toolChoice")
    openAIResponsesMoveKey("logitBias", to: "logit_bias", in: &output)
    openAIResponsesMoveKey("parallelToolCalls", to: "parallel_tool_calls", in: &output)
    openAIResponsesMoveKey("maxCompletionTokens", to: "max_completion_tokens", in: &output)
    openAIResponsesMoveKey("serviceTier", to: "service_tier", in: &output)
    openAIResponsesMoveKey("promptCacheKey", to: "prompt_cache_key", in: &output)
    openAIResponsesMoveKey("promptCacheOptions", to: "prompt_cache_options", in: &output)
    openAIResponsesMoveKey("promptCacheRetention", to: "prompt_cache_retention", in: &output)
    openAIResponsesMoveKey("safetyIdentifier", to: "safety_identifier", in: &output)
    if let logprobs = output["logprobs"] {
        if let count = logprobs.intValue, logprobs.doubleValue == Double(count) {
            output["logprobs"] = .bool(true)
            output["top_logprobs"] = .number(Double(count))
        } else if logprobs.boolValue == true {
            output["top_logprobs"] = output["top_logprobs"] ?? .number(0)
        } else if logprobs.boolValue == false {
            output.removeValue(forKey: "logprobs")
            output.removeValue(forKey: "top_logprobs")
        }
    }
    if let reasoningEffort = output.removeValue(forKey: "reasoningEffort") {
        output["reasoning_effort"] = reasoningEffort
    }
    if let textVerbosity = output.removeValue(forKey: "textVerbosity") {
        output["verbosity"] = textVerbosity
    }
    if let responseFormat = output.removeValue(forKey: "responseFormat") {
        if let mapped = openAICompatibleResponseFormat(from: responseFormat, supportsStructuredOutputs: supportsStructuredOutputs, strictJsonSchema: output.removeValue(forKey: "strictJsonSchema")) {
            output["response_format"] = mapped
        }
    } else {
        output.removeValue(forKey: "strictJsonSchema")
    }
    return output
}
func openAICompatibleChatWarnings(for request: LanguageModelRequest, providerID: String, openAIBackedProviderRoot: String? = nil, usesGenericProviderOptions: Bool = false) -> [AIWarning] {
    let isOpenAIBacked = openAIBackedProviderRoot != nil || isOpenAIBackedProvider(providerID)
    var warnings: [AIWarning] = []
    if !isOpenAIBacked {
        if usesGenericProviderOptions {
            warnings.append(contentsOf: openAICompatibleProviderOptionWarnings(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true))
        } else {
            warnings.append(contentsOf: openAICompatibleProviderOptionWarnings(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true))
        }
    }
    if isOpenAIBacked || usesGenericProviderOptions, request.topK != nil {
        warnings.append(AIWarning(type: "unsupported", feature: "topK"))
    }
    if isOpenAIBacked, request.providerOptions["openai"]?["reasoningSummary"] != nil,
       request.providerOptions["openai"]?["reasoningSummary"] != .null {
        warnings.append(AIWarning(
            type: "unsupported",
            feature: "reasoningSummary",
            message: "reasoningSummary is only supported by the Responses API, not the Chat Completions API"
        ))
    }
    warnings.append(contentsOf: openAICompatibleChatToolWarnings(for: request))
    return warnings
}
func openAICompatibleChatToolWarnings(for request: LanguageModelRequest) -> [AIWarning] {
    guard !request.tools.isEmpty else { return [] }
    var warnings = request.tools.compactMap { name, schema -> AIWarning? in
        let object = schema.objectValue
        guard object?["type"]?.stringValue == "provider" || object?["id"]?.stringValue != nil else {
            return nil
        }
        return AIWarning(
            type: "unsupported",
            feature: "provider-defined tool \(object?["id"]?.stringValue ?? name)"
        )
    }
    let toolChoiceInput = request.toolChoice ?? request.extraBody["toolChoice"]
    if let string = toolChoiceInput?.stringValue {
        switch string {
        case "auto", "none", "required":
            break
        default:
            warnings.append(AIWarning(type: "unsupported", feature: "tool choice type: \(string)"))
        }
    } else if let object = toolChoiceInput?.objectValue {
        switch object["type"]?.stringValue {
        case "auto", "none", "required", "tool":
            break
        case let type?:
            warnings.append(AIWarning(type: "unsupported", feature: "tool choice type: \(type)"))
        case nil:
            warnings.append(AIWarning(type: "unsupported", feature: "tool choice type: undefined"))
        }
    }
    return warnings
}
func openAICompatibleResponseFormat(from value: JSONValue, supportsStructuredOutputs: Bool, strictJsonSchema: JSONValue?) -> JSONValue? {
    guard let object = value.objectValue else {
        return value
    }
    guard object["type"]?.stringValue == "json" else {
        return value
    }
    guard supportsStructuredOutputs, let schema = object["schema"] else {
        return .object(["type": .string("json_object")])
    }
    let strict = strictJsonSchema ?? .bool(true)
    let normalizedSchema = strict.boolValue == false ? schema : addAdditionalPropertiesToJSONSchema(schema)
    var jsonSchema: [String: JSONValue] = [
        "schema": normalizedSchema,
        "strict": strict,
        "name": object["name"] ?? .string("response")
    ]
    if let description = object["description"] {
        jsonSchema["description"] = description
    }
    return .object([
        "type": .string("json_schema"),
        "json_schema": .object(jsonSchema)
    ])
}
func openAICompatibleResponseFormatJSON(_ responseFormat: AIResponseFormat?) -> JSONValue? {
    guard let responseFormat else { return nil }
    switch responseFormat {
    case .text:
        return nil
    case let .json(schema, name, description):
        var output: [String: JSONValue] = ["type": .string("json")]
        if let schema {
            output["schema"] = schema
        }
        if let name {
            output["name"] = .string(name)
        }
        if let description {
            output["description"] = .string(description)
        }
        return .object(output)
    }
}
public struct OpenAICompatibleToolCallBuffer {
    public init(id: String? = nil, name: String? = nil, arguments: String = "", inputStarted: Bool = false,
                codeInterpreterContainerID: String? = nil, applyPatchHasDiff: Bool = false, applyPatchEndEmitted: Bool = false,
                rawValue: JSONValue? = nil) {
        self.id = id; self.name = name; self.arguments = arguments; self.inputStarted = inputStarted
        self.codeInterpreterContainerID = codeInterpreterContainerID; self.applyPatchHasDiff = applyPatchHasDiff
        self.applyPatchEndEmitted = applyPatchEndEmitted; self.rawValue = rawValue
    }
    public var id: String?
    public var name: String?
    public var arguments: String = ""
    public var inputStarted = false
    public var codeInterpreterContainerID: String?
    public var applyPatchHasDiff = false
    public var applyPatchEndEmitted = false
    public var rawValue: JSONValue?
}
typealias OpenAICompatibleStreamingToolCalls = OpenAIStyleStreamingToolCalls
func openAICompatibleChatToolCalls(
    from value: JSONValue?,
    providerMetadataNamespace: String? = nil
) -> [AIToolCall] {
    value?.arrayValue?.enumerated().compactMap { index, item in
        guard let name = item["function"]?["name"]?.stringValue else { return nil }
        var providerMetadata: [String: JSONValue] = [:]
        if let providerMetadataNamespace,
           let thoughtSignature = item["extra_content"]?["google"]?["thought_signature"]?.stringValue,
           !thoughtSignature.isEmpty {
            providerMetadata[providerMetadataNamespace] = .object([
                "thoughtSignature": .string(thoughtSignature)
            ])
        }
        return AIToolCall(
            id: resolvedToolCallID(item["id"]?.stringValue, whenMissing: "tool-call-\(index)"),
            name: name,
            arguments: item["function"]?["arguments"]?.stringValue ?? "",
            providerMetadata: providerMetadata,
            rawValue: item
        )
    } ?? []
}
public func openAICompatibleFinishReason(_ reason: String?) -> String? {
    switch reason {
    case "stop":
        return "stop"
    case "length":
        return "length"
    case "content_filter":
        return "content-filter"
    case "tool_calls", "function_call":
        return "tool-calls"
    default:
        return "other"
    }
}

func openAICompatibleChatFinishReason(_ raw: String?, hasRefusal: Bool) -> String? {
    let mapped = openAICompatibleFinishReason(raw)
    return hasRefusal && mapped == "stop" ? "content-filter" : mapped
}

// MARK: - Upstream `OpenAICompatibleChatLanguageModel` semantics for generic endpoints

/// Keys of upstream `openaiCompatibleLanguageModelChatOptions`.
let openAICompatibleChatOptionSchemaKeys: Set<String> = ["user", "reasoningEffort", "textVerbosity", "strictJsonSchema"]

struct OpenAICompatibleUpstreamChatProviderOptions {
    /// Typed options merged from `openai-compatible`, `openaiCompatible` and the provider namespaces.
    var typed: [String: JSONValue] = [:]
    /// Raw provider-namespace entries that are not typed options; sent unchanged.
    var passthrough: [String: JSONValue] = [:]
}

/// Mirrors upstream `getArgs`: typed options resolve from every namespace (later wins),
/// while only the provider's raw and camelCase namespaces are spread into the body,
/// without key renaming and without the typed keys.
func openAICompatibleUpstreamChatProviderOptions(providerOptions: [String: JSONValue], providerID: String) throws -> OpenAICompatibleUpstreamChatProviderOptions {
    var result = OpenAICompatibleUpstreamChatProviderOptions()
    for key in ["openai-compatible", "openaiCompatible"] {
        guard let options = providerOptions[key]?.objectValue else { continue }
        for (name, value) in options where openAICompatibleChatOptionSchemaKeys.contains(name) {
            result.typed[name] = value
        }
    }
    for key in openAICompatibleProviderOptionNamespaceKeys(providerID) {
        guard let options = providerOptions[key]?.objectValue else { continue }
        for (name, value) in options {
            if openAICompatibleChatOptionSchemaKeys.contains(name) {
                result.typed[name] = value
            } else {
                result.passthrough[name] = value
            }
        }
    }
    func invalid(_ name: String) -> AIError {
        AIError.invalidArgument(argument: "providerOptions", message: "Invalid provider options: '\(name)' has an invalid type.")
    }
    if let user = result.typed["user"], user.stringValue == nil { throw invalid("user") }
    if let effort = result.typed["reasoningEffort"], effort != .null, effort.stringValue == nil { throw invalid("reasoningEffort") }
    if let verbosity = result.typed["textVerbosity"], verbosity.stringValue == nil { throw invalid("textVerbosity") }
    if let strict = result.typed["strictJsonSchema"], strict.boolValue == nil { throw invalid("strictJsonSchema") }
    return result
}

/// Upstream `prepareTools`: function tools only, `strict` only when set. Swift tool
/// maps are unordered, so tools are sorted by name for a deterministic wire order.
func openAICompatibleUpstreamChatTools(from tools: [String: JSONValue]) -> [JSONValue] {
    tools.sorted { $0.key < $1.key }.compactMap { name, schema in
        let object = schema.objectValue
        if object?["type"]?.stringValue == "provider" || object?["id"]?.stringValue != nil {
            return nil
        }
        // Swift stores tool metadata next to the JSON schema; upstream sends only
        // `tool.inputSchema` as `parameters`.
        var function: [String: JSONValue] = ["name": .string(name), "parameters": aiFunctionToolInputSchema(schema)]
        if let description = object?["description"], description != .null {
            function["description"] = description
        }
        if let strict = object?["strict"], strict != .null {
            function["strict"] = strict
        }
        return .object(["type": .string("function"), "function": .object(function)])
    }
}

/// Upstream `convertOpenAICompatibleChatUsage`: missing counts become 0 once a usage
/// object is present.
func openAICompatibleUpstreamChatUsage(_ usage: JSONValue?) -> TokenUsage? {
    guard let usage, usage != .null else { return nil }
    let promptTokens = usage["prompt_tokens"]?.intValue ?? 0
    let completionTokens = usage["completion_tokens"]?.intValue ?? 0
    let cacheReadTokens = usage["prompt_tokens_details"]?["cached_tokens"]?.intValue ?? 0
    let cacheWriteTokens = usage["prompt_tokens_details"]?["cache_write_tokens"]?.intValue
    let reasoningTokens = usage["completion_tokens_details"]?["reasoning_tokens"]?.intValue ?? 0
    return TokenUsage(
        inputTokens: promptTokens,
        outputTokens: completionTokens,
        // Native field: the reported total when present, else input plus output as the AI SDK core computes it.
        totalTokens: usage["total_tokens"]?.intValue ?? promptTokens + completionTokens,
        inputTokensNoCache: promptTokens - cacheReadTokens - (cacheWriteTokens ?? 0),
        inputTokensCacheRead: cacheReadTokens,
        inputTokensCacheWrite: cacheWriteTokens,
        outputTextTokens: max(0, completionTokens - reasoningTokens),
        outputReasoningTokens: reasoningTokens,
        rawValue: usage
    )
}

/// Upstream emits `response-metadata` once a chunk carries a non-empty id or model,
/// or a non-zero `created` timestamp (`Object.values(metadata).some(Boolean)`).
func openAICompatibleUpstreamChunkHasResponseMetadata(_ raw: JSONValue) -> Bool {
    raw["id"]?.stringValue?.isEmpty == false
        || raw["model"]?.stringValue?.isEmpty == false
        || (raw["created"]?.doubleValue ?? 0) != 0
}
