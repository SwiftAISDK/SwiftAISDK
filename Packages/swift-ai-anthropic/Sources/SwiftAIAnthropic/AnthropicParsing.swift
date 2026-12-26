import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities


func anthropicFallbackMetadata(_ block: JSONValue) -> JSONValue? {
    guard block["type"]?.stringValue == "fallback",
          let from = block["from"]?["model"]?.stringValue,
          let to = block["to"]?["model"]?.stringValue else { return nil }
    return ["type": "fallback", "from": ["model": .string(from)], "to": ["model": .string(to)]]
}

public func anthropicValidateFallbackContent(_ content: JSONValue?, providerID: String) throws {
    for block in content?.arrayValue ?? [] where block["type"]?.stringValue == "fallback" {
        guard anthropicFallbackMetadata(block) != nil else {
            throw AIError.invalidResponse(provider: providerID, message: "Anthropic fallback content must include from.model and to.model strings.")
        }
    }
}

public func anthropicValidateFallbackEvent(_ raw: JSONValue, providerID: String) throws {
    try anthropicValidateFallbackContent(raw["message"]?["content"], providerID: providerID)
    if raw["type"]?.stringValue == "content_block_start", let block = raw["content_block"] {
        try anthropicValidateFallbackContent(.array([block]), providerID: providerID)
    }
}

public struct AnthropicGeneratedContent {
    public var content: [AIResultContentPart]
    public var text: String?
    public var reasoning: String
    public var toolCalls: [AIToolCall]
    public var toolResults: [AIToolResult]
    public var sources: [AISource]
}

public func anthropicGeneratedContent(
    from value: JSONValue?,
    providerID: String,
    citationDocuments: [AnthropicCitationDocument],
    usesJSONToolResponseFormat: Bool = false,
    toolNameMapping: AIToolNameMapping = AIToolNameMapping(),
    markCodeExecutionDynamic: Bool = false,
    isBatchResult: Bool = false,
    stopReason: String? = nil
) -> AnthropicGeneratedContent {
    guard let parts = value?.arrayValue else {
        return AnthropicGeneratedContent(
            content: [],
            text: nil,
            reasoning: "",
            toolCalls: [],
            toolResults: [],
            sources: []
        )
    }

    var content: [AIResultContentPart] = []
    var text = ""
    var reasoning = ""
    var toolCalls: [AIToolCall] = []
    var toolResults: [AIToolResult] = []
    var sources: [AISource] = []
    var resolvedCitationDocuments = citationDocuments
    var sourceCounter = 0
    var serverToolNames: [String: String] = [:]
    var mcpToolNames: [String: String] = [:]
    var mcpToolMetadata: [String: [String: JSONValue]] = [:]
    let hasWebSearchResults = parts.contains {
        $0["type"]?.stringValue == "web_search_tool_result" && $0["content"]?.arrayValue?.isEmpty == false
    }

    var fallbackTextIndexes: Set<Int> = []
    if usesJSONToolResponseFormat, !["tool_use", "pause_turn"].contains(stopReason ?? ""),
       !parts.contains(where: { $0["type"] == "tool_use" && $0["name"] == "json" }) {
        for (index, part) in parts.enumerated() {
            if part["type"] == "text" { fallbackTextIndexes.insert(index) }
            else if !["redacted_thinking", "thinking"].contains(part["type"]?.stringValue ?? "") { fallbackTextIndexes.removeAll() }
        }
    }
    for (index, part) in parts.enumerated() {
        guard let type = part["type"]?.stringValue else { continue }

        if type == "server_tool_use",
           let id = part["id"]?.stringValue,
           let name = part["name"]?.stringValue {
            serverToolNames[id] = name
        } else if type == "mcp_tool_use", let id = part["id"]?.stringValue {
            if let name = part["name"]?.stringValue {
                mcpToolNames[id] = name
            }
            mcpToolMetadata[id] = anthropicContentBlockProviderMetadata([
                "type": .string("mcp-tool-use"),
                "serverName": part["server_name"] ?? .null
            ], providerID: providerID)
        }

        switch type {
        case "fallback":
            guard let metadata = anthropicFallbackMetadata(part) else { continue }
            content.append(.custom(["kind": "anthropic.fallback"], providerMetadata: ["anthropic": metadata]))
        case "thinking":
            let thinking = part["thinking"]?.stringValue ?? ""
            reasoning += thinking
            content.append(.reasoning(
                thinking,
                providerMetadata: anthropicContentBlockProviderMetadata(
                    ["signature": part["signature"]],
                    providerID: providerID
                )
            ))
        case "redacted_thinking":
            content.append(.reasoning(
                "",
                providerMetadata: anthropicContentBlockProviderMetadata(
                    ["redactedData": part["data"] ?? .null],
                    providerID: providerID
                )
            ))
        case "container_upload":
            content.append(.custom(
                .object(["kind": .string("anthropic.container_upload")]),
                providerMetadata: anthropicContentBlockProviderMetadata(
                    ["fileId": part["file_id"] ?? .null],
                    providerID: providerID
                )
            ))
        case "text":
            guard !usesJSONToolResponseFormat || fallbackTextIndexes.contains(index) else { continue }
            let partText = part["text"]?.stringValue ?? ""
            text += partText
            let citations = part["citations"]?.arrayValue ?? []
            let metadata = citations.isEmpty
                ? [String: JSONValue]()
                : anthropicContentBlockProviderMetadata([
                    "citations": .array(citations)
                ], providerID: providerID)
            content.append(.text(
                partText,
                citations: citations.compactMap { anthropicMapCitation($0, documents: isBatchResult ? [] : resolvedCitationDocuments) },
                providerMetadata: metadata
            ))
            var sourcePart = part.objectValue ?? [:]
            sourcePart["citations"] = .array(citations.filter {
                let isWebCitation = $0["type"]?.stringValue == "web_search_result_location"
                return isWebCitation ? !hasWebSearchResults : !isBatchResult
            })
            let partSources = anthropicSources(
                from: .object(sourcePart),
                citationDocuments: resolvedCitationDocuments,
                sourceCounter: &sourceCounter
            )
            sources.append(contentsOf: partSources)
            content.append(contentsOf: partSources.map(AIResultContentPart.source))
        case "compaction":
            guard let partText = part["content"]?.stringValue, !partText.isEmpty else { continue }
            text += partText
            content.append(.text(
                partText,
                providerMetadata: anthropicContentBlockProviderMetadata([
                    "type": .string("compaction"),
                    "signature": part["signature"]
                ], providerID: providerID)
            ))
        case "tool_use" where part["name"]?.stringValue == "json" && usesJSONToolResponseFormat:
            guard let input = part["input"], let partText = anthropicJSONString(input) else { continue }
            text += partText
            content.append(.text(partText))
        case "tool_use", "server_tool_use", "mcp_tool_use":
            var toolCall: AIToolCall?
            if type == "tool_use", part["name"]?.stringValue == "json" {
                guard let id = part["id"]?.stringValue else { continue }
                toolCall = AIToolCall(
                    id: id,
                    name: "json",
                    arguments: anthropicJSONString(part["input"] ?? .object([:])) ?? "{}",
                    rawValue: part
                )
            } else {
                toolCall = anthropicToolCall(
                    from: part,
                    providerID: providerID,
                    toolNameMapping: toolNameMapping
                )
            }
            guard var toolCall else { continue }
            if type == "mcp_tool_use" {
                toolCall.dynamic = true
                toolCall.providerMetadata = mcpToolMetadata[toolCall.id] ?? [:]
            } else if type == "server_tool_use",
                      markCodeExecutionDynamic,
                      part["name"]?.stringValue.map(anthropicCustomToolName(forProviderToolName:)) == "code_execution" {
                toolCall.dynamic = true
            }
            toolCalls.append(toolCall)
            content.append(.toolCall(toolCall))
        default:
            if type == "web_fetch_tool_result",
               part["content"]?["type"]?.stringValue == "web_fetch_result",
               let source = part["content"]?["content"]?["source"],
               let mediaType = source["media_type"]?.stringValue {
                let url = part["content"]?["url"]?.stringValue
                resolvedCitationDocuments.append(AnthropicCitationDocument(
                    title: part["content"]?["content"]?["title"]?.stringValue ?? url ?? "Document",
                    filename: nil,
                    mediaType: mediaType
                ))
            }

            if let toolResult = anthropicToolResult(
                from: part,
                providerID: providerID,
                serverToolNames: serverToolNames,
                mcpToolNames: mcpToolNames,
                mcpToolMetadata: mcpToolMetadata,
                toolNameMapping: toolNameMapping
            ) {
                toolResults.append(toolResult)
                content.append(.toolResult(toolResult))
            }

            let partSources = anthropicSources(
                from: part,
                citationDocuments: resolvedCitationDocuments,
                sourceCounter: &sourceCounter
            )
            sources.append(contentsOf: partSources)
            content.append(contentsOf: partSources.map(AIResultContentPart.source))
        }
    }

    return AnthropicGeneratedContent(
        content: content,
        text: text,
        reasoning: reasoning,
        toolCalls: toolCalls,
        toolResults: toolResults,
        sources: sources
    )
}

func anthropicToolResult(
    from part: JSONValue,
    providerID: String,
    serverToolNames: [String: String],
    mcpToolNames: [String: String],
    mcpToolMetadata: [String: [String: JSONValue]],
    toolNameMapping: AIToolNameMapping = AIToolNameMapping()
) -> AIToolResult? {
    guard var result = anthropicToolResultWithoutCaller(
        from: part,
        providerID: providerID,
        serverToolNames: serverToolNames,
        mcpToolNames: mcpToolNames,
        mcpToolMetadata: mcpToolMetadata,
        toolNameMapping: toolNameMapping
    ) else {
        return nil
    }
    result.toolName = toolNameMapping.toCustomToolName(
        anthropicCustomToolName(forProviderToolName: result.toolName)
    )
    if part["type"]?.stringValue == "web_fetch_tool_result"
        || part["type"]?.stringValue == "web_search_tool_result" {
        result.providerMetadata.merge(
            anthropicCallerProviderMetadata(from: part["caller"], providerID: providerID)
        ) { _, new in new }
    }
    return result
}

private func anthropicToolResultWithoutCaller(
    from part: JSONValue,
    providerID: String,
    serverToolNames: [String: String],
    mcpToolNames: [String: String],
    mcpToolMetadata: [String: [String: JSONValue]],
    toolNameMapping: AIToolNameMapping
) -> AIToolResult? {
    guard let type = part["type"]?.stringValue else { return nil }
    switch type {
    case "web_fetch_tool_result":
        guard let toolCallID = part["tool_use_id"]?.stringValue,
              let content = part["content"],
              let contentType = content["type"]?.stringValue else { return nil }
        if contentType == "web_fetch_result" {
            let source = content["content"]?["source"]
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "web_fetch",
                result: .object([
                    "type": .string("web_fetch_result"),
                    "url": content["url"],
                    "retrievedAt": content["retrieved_at"],
                    "content": .object([
                        "type": content["content"]?["type"],
                        "title": content["content"]?["title"],
                        "citations": content["content"]?["citations"],
                        "source": .object([
                            "type": source?["type"],
                            "mediaType": source?["media_type"],
                            "data": source?["data"]
                        ])
                    ])
                ])
            )
        }
        if contentType == "web_fetch_tool_result_error" {
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "web_fetch",
                result: .object([
                    "type": .string("web_fetch_tool_result_error"),
                    "errorCode": content["error_code"]
                ]),
                isError: true
            )
        }
        return nil
    case "web_search_tool_result":
        guard let toolCallID = part["tool_use_id"]?.stringValue,
              let content = part["content"] else { return nil }
        if let results = content.arrayValue {
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "web_search",
                result: .array(results.map { result in
                    .object([
                        "url": result["url"],
                        "title": result["title"],
                        "pageAge": result["page_age"] ?? .null,
                        "encryptedContent": result["encrypted_content"],
                        "type": result["type"]
                    ])
                })
            )
        }
        return AIToolResult(
            toolCallID: toolCallID,
            toolName: "web_search",
            result: .object([
                "type": .string("web_search_tool_result_error"),
                "errorCode": content["error_code"]
            ]),
            isError: true
        )
    case "code_execution_tool_result":
        guard let toolCallID = part["tool_use_id"]?.stringValue,
              let content = part["content"],
              let contentType = content["type"]?.stringValue else { return nil }
        switch contentType {
        case "code_execution_result":
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "code_execution",
                result: .object([
                    "type": .string(contentType),
                    "stdout": content["stdout"],
                    "stderr": content["stderr"],
                    "return_code": content["return_code"],
                    "content": content["content"] ?? .array([JSONValue]())
                ])
            )
        case "encrypted_code_execution_result":
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "code_execution",
                result: .object([
                    "type": .string(contentType),
                    "encrypted_stdout": content["encrypted_stdout"],
                    "stderr": content["stderr"],
                    "return_code": content["return_code"],
                    "content": content["content"] ?? .array([JSONValue]())
                ])
            )
        case "code_execution_tool_result_error":
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "code_execution",
                result: .object([
                    "type": .string("code_execution_tool_result_error"),
                    "errorCode": content["error_code"]
                ]),
                isError: true
            )
        default:
            return nil
        }
    case "bash_code_execution_tool_result", "text_editor_code_execution_tool_result":
        guard let toolCallID = part["tool_use_id"]?.stringValue else { return nil }
        return AIToolResult(
            toolCallID: toolCallID,
            toolName: "code_execution",
            result: part["content"] ?? .null
        )
    case "tool_search_tool_result":
        guard let toolCallID = part["tool_use_id"]?.stringValue,
              let content = part["content"],
              let contentType = content["type"]?.stringValue else { return nil }
        let toolName = anthropicToolSearchToolName(serverToolNames[toolCallID], toolNameMapping: toolNameMapping)
        if contentType == "tool_search_tool_search_result" {
            let references = content["tool_references"]?.arrayValue ?? []
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: toolName,
                result: .array(references.map { reference in
                    .object([
                        "type": reference["type"],
                        "toolName": reference["tool_name"]
                    ])
                })
            )
        }
        return AIToolResult(
            toolCallID: toolCallID,
            toolName: toolName,
            result: .object([
                "type": .string("tool_search_tool_result_error"),
                "errorCode": content["error_code"]
            ]),
            isError: true
        )
    case "advisor_tool_result":
        guard let toolCallID = part["tool_use_id"]?.stringValue,
              let content = part["content"],
              let contentType = content["type"]?.stringValue else { return nil }
        switch contentType {
        case "advisor_result":
            var result: [String: JSONValue] = [
                "type": .string("advisor_result"),
                "text": content["text"] ?? .null
            ]
            if let stopReason = content["stop_reason"], stopReason != .null {
                result["stopReason"] = stopReason
            }
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "advisor",
                result: .object(result)
            )
        case "advisor_redacted_result":
            var result: [String: JSONValue] = [
                "type": .string("advisor_redacted_result"),
                "encryptedContent": content["encrypted_content"] ?? .null
            ]
            if let stopReason = content["stop_reason"], stopReason != .null {
                result["stopReason"] = stopReason
            }
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "advisor",
                result: .object(result)
            )
        default:
            return AIToolResult(
                toolCallID: toolCallID,
                toolName: "advisor",
                result: .object([
                    "type": .string("advisor_tool_result_error"),
                    "errorCode": content["error_code"]
                ]),
                isError: true
            )
        }
    case "mcp_tool_result":
        guard let toolCallID = part["tool_use_id"]?.stringValue else { return nil }
        return AIToolResult(
            toolCallID: toolCallID,
            toolName: mcpToolNames[toolCallID] ?? "mcp_tool",
            result: part["content"] ?? .null,
            isError: part["is_error"]?.boolValue ?? false,
            dynamic: true,
            providerMetadata: mcpToolMetadata[toolCallID] ?? anthropicContentBlockProviderMetadata([
                "type": .string("mcp-tool-use"),
                "serverName": .null
            ], providerID: providerID)
        )
    default:
        return nil
    }
}

func anthropicToolSearchToolName(
    _ providerToolName: String?,
    toolNameMapping: AIToolNameMapping = AIToolNameMapping()
) -> String {
    if providerToolName == "tool_search_tool_bm25" || providerToolName == "tool_search_tool_regex" {
        return providerToolName!
    }
    if toolNameMapping.toCustomToolName("tool_search_tool_bm25") != "tool_search_tool_bm25" {
        return "tool_search_tool_bm25"
    }
    if toolNameMapping.toCustomToolName("tool_search_tool_regex") != "tool_search_tool_regex" {
        return "tool_search_tool_regex"
    }
    return "tool_search_tool_regex"
}

public func anthropicProviderMetadata(from raw: JSONValue, providerID: String, requestProviderOptions: [String: JSONValue] = [:]) -> [String: JSONValue] {
    anthropicProviderMetadata(
        usage: raw["usage"],
        stopSequence: raw["stop_sequence"] ?? .null,
        stopDetails: anthropicStopDetailsMetadata(from: raw["stop_details"]) ?? .null,
        container: anthropicContainerMetadata(from: raw["container"]) ?? .null,
        contextManagement: anthropicContextManagementMetadata(from: raw["context_management"]) ?? .null,
        inputTransformations: raw["input_transformations"] ?? .null,
        safeguardResults: raw["safeguard_results"] ?? .null,
        serviceTier: (raw["usage"]?["service_tier"]?.stringValue ?? raw["service_tier"]?.stringValue).map(JSONValue.string),
        providerID: providerID,
        requestProviderOptions: requestProviderOptions
    )
}

/// Preserves the original function-reference signature.
public func anthropicProviderMetadata(
    usage: JSONValue?,
    stopSequence: JSONValue,
    stopDetails: JSONValue = .null,
    container: JSONValue,
    contextManagement: JSONValue,
    inputTransformations: JSONValue = .null,
    safeguardResults: JSONValue = .null,
    providerID: String,
    requestProviderOptions: [String: JSONValue] = [:]
) -> [String: JSONValue] {
    anthropicProviderMetadata(usage: usage, stopSequence: stopSequence, stopDetails: stopDetails,
        container: container, contextManagement: contextManagement, inputTransformations: inputTransformations,
        safeguardResults: safeguardResults, serviceTier: nil, providerID: providerID,
        requestProviderOptions: requestProviderOptions)
}

public func anthropicProviderMetadata(
    usage: JSONValue?,
    stopSequence: JSONValue,
    stopDetails: JSONValue = .null,
    container: JSONValue,
    contextManagement: JSONValue,
    inputTransformations: JSONValue = .null,
    safeguardResults: JSONValue = .null,
    serviceTier: JSONValue? = nil,
    providerID: String,
    requestProviderOptions: [String: JSONValue] = [:]
) -> [String: JSONValue] {
    var metadataObject: [String: JSONValue] = [
        "usage": usage ?? .null,
        "stopSequence": stopSequence,
        "iterations": anthropicUsageIterations(from: usage?["iterations"]) ?? .null,
        "container": container,
        "contextManagement": contextManagement
    ]
    if let tier = usage?["service_tier"]?.stringValue ?? serviceTier?.stringValue { metadataObject["serviceTier"] = .string(tier) }
    if stopDetails != .null {
        metadataObject["stopDetails"] = stopDetails
    }
    if inputTransformations != .null {
        metadataObject["inputTransformations"] = inputTransformations
    }
    if safeguardResults != .null {
        metadataObject["safeguardResults"] = safeguardResults
    }
    let metadata: JSONValue = .object(metadataObject)
    return Dictionary(uniqueKeysWithValues: anthropicProviderMetadataKeys(from: providerID, requestProviderOptions: requestProviderOptions).map {
        ($0, metadata)
    })
}

func anthropicProviderMetadataKey(from providerID: String) -> String {
    if providerID.hasPrefix("anthropic-aws") {
        return "anthropic-aws"
    }
    if providerID.hasPrefix("bedrock.anthropic") {
        return "bedrock.anthropic"
    }
    if providerID.hasPrefix("googleVertex.anthropic") {
        return "googleVertex.anthropic"
    }
    return "anthropic"
}

func anthropicProviderMetadataKeys(from providerID: String, requestProviderOptions: [String: JSONValue]) -> [String] {
    let canonicalKey = anthropicProviderMetadataKey(from: providerID)
    // The AWS adapter also exposes the shared Messages metadata under the upstream key.
    if canonicalKey == "anthropic-aws" { return ["anthropic", canonicalKey] }
    guard canonicalKey == "anthropic" else { return [canonicalKey] }
    let providerOptionsName = anthropicProviderOptionsName(from: providerID)
    guard providerOptionsName != "anthropic", let customOptions = requestProviderOptions[providerOptionsName], customOptions != .null else {
        return ["anthropic"]
    }
    return ["anthropic", providerOptionsName]
}

public func anthropicMergedUsage(_ existing: JSONValue, _ update: JSONValue) -> JSONValue {
    var output = existing.objectValue ?? [:]
    for (key, value) in update.objectValue ?? [:] {
        output[key] = value
    }
    return .object(output)
}

func anthropicUsageIterations(from value: JSONValue?) -> JSONValue? {
    guard let iterations = value?.arrayValue else { return nil }
    return .array(iterations.map { iteration in
        var output: [String: JSONValue] = [:]
        output["type"] = iteration["type"]
        if let model = iteration["model"]?.stringValue { output["model"] = .string(model) }
        output["inputTokens"] = iteration["input_tokens"]
        output["outputTokens"] = iteration["output_tokens"]
        if let writes = iteration["cache_creation_input_tokens"]?.doubleValue, writes != 0 {
            output["cacheCreationInputTokens"] = .number(writes)
        }
        if let reads = iteration["cache_read_input_tokens"]?.doubleValue, reads != 0 {
            output["cacheReadInputTokens"] = .number(reads)
        }
        output["cacheCreation"] = anthropicCacheCreationBreakdown(iteration["cache_creation"])
        return .object(output)
    })
}

// A malformed optional split must not invalidate the response or alter raw usage.
private func anthropicCacheCreationBreakdown(_ value: JSONValue?) -> JSONValue? {
    guard let counts = value?.objectValue else { return nil }
    var split: [String: JSONValue] = [:]
    var hasWrites = false
    for (field, key) in [
        ("ephemeral_5m_input_tokens", "ephemeral5mInputTokens"),
        ("ephemeral_1h_input_tokens", "ephemeral1hInputTokens")
    ] {
        guard let raw = counts[field], raw != .null else { continue }
        guard let count = raw.doubleValue, count >= 0, count <= 9_007_199_254_740_991,
              count.rounded() == count else { return nil }
        split[key] = raw
        hasWrites = hasWrites || count > 0
    }
    return hasWrites ? .object(split) : nil
}

public func anthropicStopDetailsMetadata(from value: JSONValue?) -> JSONValue? {
    guard var object = value?.objectValue else { return nil }
    anthropicMoveKey("recommended_model", to: "recommendedModel", in: &object)
    return .object(object)
}

public func anthropicTokenUsage(from usage: JSONValue?) -> TokenUsage? {
    guard let usage else { return nil }
    let cacheReadTokens = usage["cache_read_input_tokens"]?.intValue ?? 0
    let cacheWriteTokens = usage["cache_creation_input_tokens"]?.intValue ?? 0
    let reasoningTokens = usage["output_tokens_details"]?["thinking_tokens"]?.intValue

    func tokenUsage(inputTokens: Int?, outputTokens: Int?) -> TokenUsage {
        TokenUsage(
            inputTokens: inputTokens.map { $0 + cacheReadTokens + cacheWriteTokens },
            outputTokens: outputTokens,
            inputTokensNoCache: inputTokens,
            inputTokensCacheRead: cacheReadTokens,
            inputTokensCacheWrite: cacheWriteTokens,
            outputTextTokens: outputTokens.flatMap { outputTokens in
                reasoningTokens.map { outputTokens - $0 }
            },
            outputReasoningTokens: reasoningTokens,
            rawValue: usage
        )
    }

    let iterations = usage["iterations"]?.arrayValue ?? []
    let servedByFallback = iterations.contains { $0["type"]?.stringValue == "fallback_message" }
    if !iterations.isEmpty && !servedByFallback {
        let executorIterations = iterations.filter {
            let type = $0["type"]?.stringValue
            return type == "compaction" || type == "message"
        }
        if executorIterations.isEmpty {
            let inputTokens = usage["input_tokens"]?.intValue
            return tokenUsage(inputTokens: inputTokens, outputTokens: usage["output_tokens"]?.intValue)
        }
        let inputTokens = executorIterations.reduce(0) { $0 + ($1["input_tokens"]?.intValue ?? 0) }
        return tokenUsage(
            inputTokens: inputTokens,
            outputTokens: executorIterations.reduce(0) { $0 + ($1["output_tokens"]?.intValue ?? 0) }
        )
    }
    let inputTokens = usage["input_tokens"]?.intValue
    return tokenUsage(inputTokens: inputTokens, outputTokens: usage["output_tokens"]?.intValue)
}

func anthropicHTTPStatusError(provider: String, response: AIHTTPResponse) -> AIError {
    if let raw = try? response.jsonValue(), raw["error"]?["details"] != nil && raw["error"]?["details"] != .null {
        var error = AIAPICallError(provider: provider, statusCode: response.statusCode, responseHeaders: response.headers, responseBody: response.bodyText)
        error.message = raw["error"]?["message"]?.stringValue
        return .apiCall(error)
    }
    let body = anthropicErrorMessage(from: response.body) ?? response.bodyText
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

func anthropicStreamError(from raw: JSONValue, provider: String, headers: [String: String]) -> AIError? {
    guard let error = anthropicStreamProviderError(from: raw) else { return nil }
    if raw["error"]?["details"] != nil && raw["error"]?["details"] != .null {
        var failure = AIAPICallError(provider: provider, statusCode: error.statusCode ?? 500, responseHeaders: headers,
            responseBody: anthropicJSONString(raw) ?? error.message, isRetryable: error.isRetryable)
        failure.message = error.message
        return .apiCall(failure)
    }
    // Upstream uses `isRetryable ?? false` for the startup error, so an
    // unrecognized error type is not retried even though it reports status 500.
    return .apiCall(AIAPICallError(
        provider: provider,
        statusCode: error.statusCode ?? 500,
        responseHeaders: headers,
        responseBody: error.message,
        isRetryable: error.isRetryable
    ))
}

public func anthropicStreamProviderError(from raw: JSONValue) -> AIStreamProviderError? {
    guard raw["type"]?.stringValue == "error" else { return nil }
    let error = raw["error"] ?? raw
    let type = error["type"]?.stringValue ?? "error"
    let inferred = anthropicStreamErrorMetadata(for: type)
    let code: JSONValue?
    if error["code"]?.stringValue != nil || error["code"]?.doubleValue != nil {
        code = error["code"]
    } else {
        code = nil
    }
    return AIStreamProviderError(
        message: error["message"]?.stringValue ?? "Anthropic stream returned an error event.",
        type: type,
        code: code,
        statusCode: error["statusCode"]?.intValue ?? inferred.statusCode,
        isRetryable: error["isRetryable"]?.boolValue ?? inferred.isRetryable,
        data: error["data"] ?? error
    )
}

private func anthropicStreamErrorMetadata(
    for type: String
) -> (statusCode: Int?, isRetryable: Bool?) {
    switch type {
    case "api_error":
        return (500, true)
    case "overloaded_error":
        return (529, true)
    case "rate_limit_error":
        return (429, true)
    case "request_too_large":
        return (413, false)
    case "authentication_error":
        return (401, false)
    case "permission_error":
        return (403, false)
    case "not_found_error":
        return (404, false)
    case "billing_error", "invalid_request_error":
        return (400, false)
    default:
        return (nil, nil)
    }
}

func anthropicErrorMessage(from data: Data) -> String? {
    guard let json = try? decodeJSONBody(data) else { return nil }
    return json["error"]?["message"]?.stringValue ?? json["message"]?.stringValue
}

public func anthropicContainerMetadata(from value: JSONValue?) -> JSONValue? {
    guard var object = value?.objectValue else { return nil }
    anthropicMoveKey("expires_at", to: "expiresAt", in: &object)
    if let skills = object["skills"]?.arrayValue {
        object["skills"] = .array(skills.map { skill in
            guard var skillObject = skill.objectValue else { return skill }
            anthropicMoveKey("skill_id", to: "skillId", in: &skillObject)
            return .object(skillObject)
        })
    } else if object["skills"] == nil {
        object["skills"] = .null
    }
    return .object(object)
}

public func anthropicContextManagementMetadata(from value: JSONValue?) -> JSONValue? {
    guard var object = value?.objectValue else { return nil }
    if let edits = object.removeValue(forKey: "applied_edits")?.arrayValue {
        object["appliedEdits"] = .array(edits.map { edit in
            guard var editObject = edit.objectValue else { return edit }
            anthropicMoveKey("cleared_tool_uses", to: "clearedToolUses", in: &editObject)
            anthropicMoveKey("cleared_input_tokens", to: "clearedInputTokens", in: &editObject)
            return .object(editObject)
        })
    }
    return .object(object)
}

public struct AnthropicCitationDocument {
    public var title: String
    public var filename: String?
    public var mediaType: String
}

public func anthropicCitationDocuments(from messages: [AIMessage]) -> [AnthropicCitationDocument] {
    messages.filter { $0.role == .user }.flatMap(\.content).compactMap { part in
        switch part {
        case let .data(mimeType, _, metadata):
            guard ["text/plain", "application/pdf"].contains(mimeType.lowercased()),
                  metadata["anthropic"]?["citations"]?["enabled"]?.boolValue == true else {
                return nil
            }
            return AnthropicCitationDocument(title: "Untitled Document", filename: nil, mediaType: mimeType)
        case let .file(mimeType, _, filename, metadata), let .providerReference(mimeType, _, filename, metadata):
            guard ["text/plain", "application/pdf"].contains(mimeType.lowercased()),
                  metadata["anthropic"]?["citations"]?["enabled"]?.boolValue == true else {
                return nil
            }
            return AnthropicCitationDocument(title: filename ?? "Untitled Document", filename: filename, mediaType: mimeType)
        case let .imageURL(url, metadata):
            guard url.lowercased().contains(".pdf"),
                  metadata["anthropic"]?["citations"]?["enabled"]?.boolValue == true else { return nil }
            let filename = url.split(separator: "/").last.map(String.init)
            return AnthropicCitationDocument(title: filename ?? "Document", filename: filename, mediaType: "application/pdf")
        case .text, .reasoning, .reasoningFile, .custom, .toolCall, .toolResult, .toolApprovalRequest, .toolApprovalResponse:
            return nil
        }
    }
}

/// Citation source offsets belong to the cited document, so generated-text offsets stay absent.
func anthropicMapCitation(_ citation: JSONValue, documents: [AnthropicCitationDocument]) -> AICitation? {
    let metadata = ["anthropic": citation]
    let source: AISource
    switch citation["type"]?.stringValue {
    case "web_search_result_location", "search_result_location":
        guard let url = (citation["type"]?.stringValue == "web_search_result_location" ? citation["url"] : citation["source"])?.stringValue else {
            return nil
        }
        source = AISource(
            id: url,
            sourceType: "url",
            url: url,
            title: citation["title"]?.stringValue,
            providerMetadata: metadata,
            rawValue: citation
        )
    case "page_location", "char_location", "content_block_location":
        guard let index = citation["document_index"]?.intValue else { return nil }
        let document = documents.indices.contains(index) ? documents[index] : nil
        source = AISource(
            id: citation["file_id"]?.stringValue ?? String(index),
            sourceType: "document",
            title: citation["document_title"]?.stringValue ?? document?.title ?? "Document \(index)",
            mediaType: document?.mediaType ?? "text/plain",
            filename: document?.filename,
            providerMetadata: metadata,
            rawValue: citation
        )
    default:
        return nil
    }
    return AICitation(source: source, citedText: citation["cited_text"]?.stringValue)
}

func anthropicToolArguments(_ arguments: String) -> JSONValue {
    let decoded = (try? decodeJSONBody(Data(arguments.utf8))) ?? .string(arguments)
    guard case .object = decoded else {
        return .object(["rawInvalidInput": decoded])
    }
    return decoded
}

func anthropicSources(from eventOrPart: JSONValue, citationDocuments: [AnthropicCitationDocument], sourceCounter: inout Int) -> [AISource] {
    let part: JSONValue
    if eventOrPart["type"]?.stringValue == "content_block_start", let contentBlock = eventOrPart["content_block"] {
        part = contentBlock
    } else {
        part = eventOrPart
    }

    if part["type"]?.stringValue == "web_search_tool_result", let results = part["content"]?.arrayValue {
        return results.compactMap { result in
            guard result["type"]?.stringValue == "web_search_result",
                  let url = result["url"]?.stringValue else {
                return nil
            }
            let source = AISource(
                id: "anthropic-source-\(sourceCounter)",
                sourceType: "url",
                url: url,
                title: result["title"]?.stringValue,
                providerMetadata: ["anthropic": .object(["pageAge": result["page_age"] ?? .null])],
                rawValue: result
            )
            sourceCounter += 1
            return source
        }
    }

    if eventOrPart["type"]?.stringValue == "content_block_delta",
       eventOrPart["delta"]?["type"]?.stringValue == "citations_delta",
       let citation = eventOrPart["delta"]?["citation"],
       let source = anthropicCitationSource(from: citation, citationDocuments: citationDocuments, id: "anthropic-source-\(sourceCounter)") {
        sourceCounter += 1
        return [source]
    }

    guard let citations = part["citations"]?.arrayValue else {
        return []
    }

    return citations.compactMap { citation in
        guard let source = anthropicCitationSource(from: citation, citationDocuments: citationDocuments, id: "anthropic-source-\(sourceCounter)") else {
            return nil
        }
        sourceCounter += 1
        return source
    }
}

func anthropicCitationSource(from citation: JSONValue, citationDocuments: [AnthropicCitationDocument], id: String) -> AISource? {
    switch citation["type"]?.stringValue {
    case "web_search_result_location":
        guard let url = citation["url"]?.stringValue else { return nil }
        return AISource(
            id: id,
            sourceType: "url",
            url: url,
            title: citation["title"]?.stringValue,
            providerMetadata: ["anthropic": .object([
                "citedText": citation["cited_text"],
                "encryptedIndex": citation["encrypted_index"]
            ])],
            rawValue: citation
        )
    case "page_location", "char_location":
        guard let documentIndex = citation["document_index"]?.intValue,
              citationDocuments.indices.contains(documentIndex) else {
            return nil
        }
        let document = citationDocuments[documentIndex]
        let metadata: [String: JSONValue?]
        if citation["type"]?.stringValue == "page_location" {
            metadata = [
                "citedText": citation["cited_text"],
                "startPageNumber": citation["start_page_number"],
                "endPageNumber": citation["end_page_number"]
            ]
        } else {
            metadata = [
                "citedText": citation["cited_text"],
                "startCharIndex": citation["start_char_index"],
                "endCharIndex": citation["end_char_index"]
            ]
        }
        return AISource(
            id: id,
            sourceType: "document",
            title: citation["document_title"]?.stringValue ?? document.title,
            mediaType: document.mediaType,
            filename: document.filename,
            providerMetadata: ["anthropic": .object(metadata)],
            rawValue: citation
        )
    default:
        return nil
    }
}

func anthropicToolCall(
    from part: JSONValue,
    providerID: String = "anthropic",
    toolNameMapping: AIToolNameMapping = AIToolNameMapping()
) -> AIToolCall? {
    guard let type = part["type"]?.stringValue else { return nil }
    switch type {
    case "tool_use":
        guard let id = part["id"]?.stringValue, let name = part["name"]?.stringValue else { return nil }
        guard name != "json" else { return nil }
        let toolsetName = part["toolset_name"]?.stringValue
        var input = part["input"]?.objectValue ?? [:]
        if toolsetName != nil {
            input["action"] = .string(name)
        }
        let customName = toolsetName.map(toolNameMapping.toCustomToolName) ?? name
        var providerMetadata = anthropicCallerProviderMetadata(from: part["caller"], providerID: providerID)
        if let toolsetName {
            let key = anthropicProviderMetadataKey(from: providerID)
            var object = providerMetadata[key]?.objectValue ?? [:]
            object["toolsetName"] = .string(toolsetName)
            providerMetadata[key] = .object(object)
        }
        return AIToolCall(
            id: id,
            name: customName,
            arguments: anthropicJSONString(.object(input)) ?? "{}",
            providerMetadata: providerMetadata,
            rawValue: part
        )
    case "server_tool_use":
        guard let id = part["id"]?.stringValue, let name = part["name"]?.stringValue else { return nil }
        let providerToolName = anthropicCustomToolName(forProviderToolName: name)
        var input = part["input"] ?? .object([:])
        if var object = input.objectValue {
            if name == "text_editor_code_execution" || name == "bash_code_execution" {
                if object["type"] == nil {
                    object["type"] = .string(name)
                }
            } else if name == "code_execution",
                      object["code"] != nil,
                      object["type"] == nil {
                object["type"] = .string("programmatic-tool-call")
            }
            input = .object(object)
        }
        return AIToolCall(
            id: id,
            name: toolNameMapping.toCustomToolName(providerToolName),
            arguments: anthropicJSONString(input) ?? "{}",
            providerExecuted: true,
            providerMetadata: anthropicCallerProviderMetadata(from: part["caller"], providerID: providerID),
            rawValue: part
        )
    case "mcp_tool_use":
        guard let id = part["id"]?.stringValue, let name = part["name"]?.stringValue else { return nil }
        return AIToolCall(
            id: id,
            name: name,
            arguments: anthropicJSONString(part["input"] ?? .object([:])) ?? "{}",
            providerExecuted: true,
            rawValue: part
        )
    default:
        return nil
    }
}

func anthropicToolsetName(
    from providerMetadata: [String: JSONValue],
    providerID: String
) -> String? {
    let key = anthropicProviderMetadataKey(from: providerID)
    return providerMetadata[key]?["toolsetName"]?.stringValue
        ?? providerMetadata["anthropic"]?["toolsetName"]?.stringValue
}

func anthropicCallerProviderMetadata(from value: JSONValue?, providerID: String) -> [String: JSONValue] {
    guard let caller = value?.objectValue,
          let type = caller["type"]?.stringValue else {
        return [:]
    }
    var metadata: [String: JSONValue] = ["type": .string(type)]
    switch type {
    case "direct":
        break
    case "code_execution_20250825", "code_execution_20260120":
        guard let toolID = caller["tool_id"]?.stringValue else { return [:] }
        metadata["toolId"] = .string(toolID)
    default:
        return [:]
    }
    return anthropicContentBlockProviderMetadata(
        ["caller": .object(metadata)],
        providerID: providerID
    )
}

func anthropicCallerWireValue(
    from providerMetadata: [String: JSONValue],
    providerID: String
) -> JSONValue? {
    let providerKey = anthropicProviderMetadataKey(from: providerID)
    let caller = (providerMetadata[providerKey]?["caller"]
        ?? providerMetadata["anthropic"]?["caller"])?.objectValue
    guard let type = caller?["type"]?.stringValue else { return nil }
    switch type {
    case "direct":
        return .object(["type": .string("direct")])
    case "code_execution_20250825", "code_execution_20260120":
        guard let toolID = caller?["toolId"]?.stringValue else { return nil }
        return .object([
            "type": .string(type),
            "tool_id": .string(toolID)
        ])
    default:
        return nil
    }
}

func anthropicCustomToolName(forProviderToolName name: String) -> String {
    switch name {
    case "text_editor_code_execution", "bash_code_execution":
        return "code_execution"
    default:
        return name
    }
}

func anthropicJSONString(_ value: JSONValue) -> String? {
    guard let data = try? encodeJSONBody(value) else { return nil }
    return String(data: data, encoding: .utf8)
}

public func anthropicFinishReason(_ reason: String?) -> String? {
    switch reason {
    case "schema_enforcement_failed":
        return "error"
    case nil:
        return nil
    case "pause_turn", "end_turn", "stop_sequence":
        return "stop"
    case "refusal":
        return "content-filter"
    case "tool_use":
        return "tool-calls"
    case "max_tokens", "model_context_window_exceeded":
        return "length"
    case "compaction":
        return "other"
    default:
        return "other"
    }
}

public func anthropicFinishReason(_ reason: String?, toolCalls: [AIToolCall]) -> String? {
    anthropicFinishReason(reason, toolCallCount: toolCalls.count)
}

public func anthropicFinishReason(_ reason: String?, toolCallCount: Int) -> String? {
    if reason == "tool_use", toolCallCount == 0 {
        return "stop"
    }
    return anthropicFinishReason(reason)
}
