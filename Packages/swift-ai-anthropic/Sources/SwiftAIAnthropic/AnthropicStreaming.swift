import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities


struct AnthropicToolCallBuffer {
    var id: String
    var name: String
    var arguments: String
    var providerExecuted: Bool
    var dynamic: Bool
    var providerMetadata: [String: JSONValue]
    var rawValue: JSONValue
    var firstDelta: Bool = true
    var providerToolInputType: String?
    var toolsetAction: String?
}

enum AnthropicStreamingContentBlock {
    case text(providerMetadata: [String: JSONValue] = [:])
    case reasoning(providerMetadata: [String: JSONValue] = [:])
}

public struct AnthropicStreamingContentBlocks {
    private var blocks: [Int: AnthropicStreamingContentBlock] = [:]
    private var citations: [Int: [JSONValue]] = [:]
    private let providerID: String
    private let ignoresTextBlocks: Bool

    public init(providerID: String, ignoresTextBlocks: Bool = false) {
        self.providerID = providerID
        self.ignoresTextBlocks = ignoresTextBlocks
    }

    public mutating func apply(event raw: JSONValue, citationDocuments: [AnthropicCitationDocument] = []) -> [LanguageStreamPart] {
        switch raw["type"]?.stringValue {
        case "content_block_start":
            guard let index = raw["index"]?.intValue,
                  let block = raw["content_block"],
                  let type = block["type"]?.stringValue else {
                return []
            }
            let id = String(index)
            switch type {
            case "fallback":
                guard let metadata = anthropicFallbackMetadata(block) else { return [] }
                return [.custom(["kind": "anthropic.fallback"], providerMetadata: ["anthropic": metadata])]
            case "text":
                guard !ignoresTextBlocks else { return [] }
                blocks[index] = .text()
                return [.textStart(id: id)]
            case "thinking":
                blocks[index] = .reasoning()
                return [.reasoningStart(id: id)]
            case "redacted_thinking":
                let metadata = anthropicContentBlockProviderMetadata([
                    "redactedData": block["data"] ?? .null
                ], providerID: providerID)
                blocks[index] = .reasoning(providerMetadata: metadata)
                return [.reasoningStart(id: id, providerMetadata: metadata)]
            case "compaction":
                let metadata = anthropicContentBlockProviderMetadata([
                    "type": .string("compaction"),
                    "signature": block["signature"]
                ], providerID: providerID)
                blocks[index] = .text(providerMetadata: metadata)
                if block["signature"]?.stringValue != nil,
                   let content = block["content"]?.stringValue,
                   !content.isEmpty {
                    return [
                        .textStart(id: id, providerMetadata: metadata),
                        .textDeltaPart(id: id, delta: content)
                    ]
                }
                return [.textStart(id: id, providerMetadata: metadata)]
            default:
                return []
            }
        case "content_block_delta":
            let index = raw["index"]?.intValue ?? 0
            let id = String(index)
            let delta = raw["delta"]
            switch delta?["type"]?.stringValue {
            case "citations_delta":
                guard case .text = blocks[index], let citation = delta?["citation"] else { return [] }
                citations[index, default: []].append(citation)
                return []
            case "text_delta":
                guard !ignoresTextBlocks else { return [] }
                let needsStart = blocks[index] == nil
                if let block = blocks[index] {
                    guard case .text = block else { return [] }
                } else {
                    blocks[index] = .text()
                }
                guard let text = delta?["text"]?.stringValue else { return [] }
                var parts: [LanguageStreamPart] = []
                if needsStart {
                    parts.append(.textStart(id: id))
                }
                parts.append(.textDeltaPart(id: id, delta: text))
                return parts
            case "thinking_delta":
                guard let thinking = delta?["thinking"]?.stringValue else { return [] }
                let needsStart = blocks[index] == nil
                if needsStart {
                    blocks[index] = .reasoning()
                }
                let estimated = delta?["estimated_tokens"]?.doubleValue.map { ["estimatedTokens": JSONValue.number($0)] }
                return (needsStart ? [.reasoningStart(id: id)] : []) + [
                    .reasoningDeltaPart(id: id, delta: thinking, providerMetadata: estimated.map {
                        anthropicContentBlockProviderMetadata($0, providerID: providerID)
                    } ?? [:])
                ]
            case "signature_delta":
                guard case .reasoning = blocks[index],
                      let signature = delta?["signature"] else {
                    return []
                }
                return [.reasoningDeltaPart(
                    id: id,
                    delta: "",
                    providerMetadata: anthropicContentBlockProviderMetadata(["signature": signature], providerID: providerID)
                )]
            case "compaction_delta":
                guard let content = delta?["content"]?.stringValue else { return [] }
                let needsStart = blocks[index] == nil
                if needsStart {
                    blocks[index] = .text(providerMetadata: anthropicContentBlockProviderMetadata([
                        "type": .string("compaction")
                    ], providerID: providerID))
                }
                let metadata = anthropicContentBlockProviderMetadata([
                    "type": .string("compaction")
                ], providerID: providerID)
                return (needsStart ? [.textStart(id: id, providerMetadata: metadata)] : []) + [
                    .textDeltaPart(id: id, delta: content)
                ]
            default:
                return []
            }
        case "content_block_stop":
            guard let index = raw["index"]?.intValue,
                  let block = blocks.removeValue(forKey: index) else {
                return []
            }
            let id = String(index)
            switch block {
            case let .text(metadata):
                let blockCitations = citations.removeValue(forKey: index) ?? []
                return [textEnd(id: id, citations: blockCitations, documents: citationDocuments, metadata: metadata)]
            case let .reasoning(metadata):
                return [.reasoningEnd(id: id, providerMetadata: metadata)]
            }
        default:
            return []
        }
    }

    public mutating func finishParts(citationDocuments: [AnthropicCitationDocument] = []) -> [LanguageStreamPart] {
        let parts = blocks.keys.sorted().compactMap { index -> LanguageStreamPart? in
            guard let block = blocks[index] else { return nil }
            let id = String(index)
            switch block {
            case let .text(metadata):
                return textEnd(id: id, citations: citations[index] ?? [], documents: citationDocuments, metadata: metadata)
            case let .reasoning(metadata):
                return .reasoningEnd(id: id, providerMetadata: metadata)
            }
        }
        blocks.removeAll()
        citations.removeAll()
        return parts
    }

    private func textEnd(id: String, citations: [JSONValue], documents: [AnthropicCitationDocument], metadata: [String: JSONValue]) -> LanguageStreamPart {
        var metadata = metadata
        if !citations.isEmpty {
            let key = anthropicProviderMetadataKey(from: providerID)
            var providerMetadata = metadata[key]?.objectValue ?? [:]
            providerMetadata["citations"] = .array(citations)
            metadata[key] = .object(providerMetadata)
        }
        return .textEnd(
            id: id,
            citations: citations.compactMap { anthropicMapCitation($0, documents: documents) },
            providerMetadata: metadata
        )
    }
}

public struct AnthropicStreamingSources {
    public private(set) var citationDocuments: [AnthropicCitationDocument]
    private var sourceCounter = 0
    private var hasWebSearchResults = false
    private var fallbackWebCitations: [JSONValue] = []

    public init(citationDocuments: [AnthropicCitationDocument]) {
        self.citationDocuments = citationDocuments
    }

    public mutating func apply(event raw: JSONValue) -> [AISource] {
        if raw["type"] == "message_start", let blocks = raw["message"]?["content"]?.arrayValue {
            return blocks.flatMap { apply(event: ["type": "content_block_start", "content_block": $0]) }
        }
        if raw["type"]?.stringValue == "content_block_delta",
           raw["delta"]?["type"]?.stringValue == "citations_delta",
           let citation = raw["delta"]?["citation"],
           citation["type"]?.stringValue == "web_search_result_location" {
            fallbackWebCitations.append(citation)
            return []
        }
        let block = raw["type"]?.stringValue == "content_block_start" ? raw["content_block"] : raw
        if block?["type"]?.stringValue == "web_search_tool_result", block?["content"]?.arrayValue?.isEmpty == false {
            hasWebSearchResults = true
        }
        if block?["type"]?.stringValue == "web_fetch_tool_result",
           block?["content"]?["type"]?.stringValue == "web_fetch_result",
           let mediaType = block?["content"]?["content"]?["source"]?["media_type"]?.stringValue {
            citationDocuments.append(AnthropicCitationDocument(
                title: block?["content"]?["content"]?["title"]?.stringValue ?? block?["content"]?["url"]?.stringValue ?? "Document",
                filename: nil,
                mediaType: mediaType
            ))
        }
        return anthropicSources(from: raw, citationDocuments: citationDocuments, sourceCounter: &sourceCounter)
    }

    public mutating func finishSources() -> [AISource] {
        defer { fallbackWebCitations.removeAll() }
        guard !hasWebSearchResults else { return [] }
        return fallbackWebCitations.compactMap { citation in
            guard let source = anthropicCitationSource(from: citation, citationDocuments: citationDocuments, id: "anthropic-source-\(sourceCounter)") else { return nil }
            sourceCounter += 1
            return source
        }
    }
}

public struct AnthropicStreamingJSONToolText {
    private let providerID: String
    private let captureFallbackText: Bool
    private var indexes: Set<Int> = []
    private var heldText: [(index: Int, text: String, citations: [JSONValue])] = []
    private var usedJSONTool = false
    private var stopReason: String?

    public init(providerID: String = "anthropic", captureFallbackText: Bool = false) {
        self.providerID = providerID
        self.captureFallbackText = captureFallbackText
    }

    public mutating func apply(event raw: JSONValue, citationDocuments: [AnthropicCitationDocument] = []) -> [LanguageStreamPart] {
        switch raw["type"]?.stringValue {
        case "message_start":
            stopReason = raw["message"]?["stop_reason"]?.stringValue
            return []
        case "message_delta":
            if let reason = raw["delta"]?["stop_reason"]?.stringValue { stopReason = reason }
            return []
        case "message_stop":
            defer { heldText.removeAll() }
            guard captureFallbackText, !usedJSONTool, !["tool_use", "pause_turn"].contains(stopReason ?? "") else { return [] }
            return heldText.flatMap { block -> [LanguageStreamPart] in
                guard !block.text.isEmpty else { return [] }
                let id = String(block.index)
                let metadata = block.citations.isEmpty ? [:] : anthropicContentBlockProviderMetadata(["citations": .array(block.citations)], providerID: providerID)
                return [
                    .textStart(id: id),
                    .textDeltaPart(id: id, delta: block.text),
                    .textEnd(id: id, citations: block.citations.compactMap { anthropicMapCitation($0, documents: citationDocuments) }, providerMetadata: metadata)
                ]
            }
        case "content_block_start":
            guard let index = raw["index"]?.intValue, let block = raw["content_block"] else { return [] }
            let type = block["type"]?.stringValue ?? ""
            if captureFallbackText {
                if type == "text" {
                    heldText.append((index, block["text"]?.stringValue ?? "", block["citations"]?.arrayValue ?? []))
                } else if !["thinking", "redacted_thinking"].contains(type) { heldText.removeAll() }
            }
            guard type == "tool_use", block["name"]?.stringValue == "json" else { return [] }
            usedJSONTool = true
            indexes.insert(index)
            return [.textStart(id: String(index))]
        case "content_block_delta":
            guard let index = raw["index"]?.intValue else { return [] }
            if captureFallbackText, let position = heldText.firstIndex(where: { $0.index == index }) {
                if raw["delta"]?["type"] == "text_delta" { heldText[position].text += raw["delta"]?["text"]?.stringValue ?? "" }
                if raw["delta"]?["type"] == "citations_delta", let citation = raw["delta"]?["citation"] { heldText[position].citations.append(citation) }
            }
            guard indexes.contains(index), raw["delta"]?["type"]?.stringValue == "input_json_delta" else { return [] }
            let delta = raw["delta"]?["partial_json"]?.stringValue ?? ""
            guard !delta.isEmpty else { return [] }
            return [.textDeltaPart(id: String(index), delta: delta)]
        case "content_block_stop":
            guard let index = raw["index"]?.intValue, indexes.remove(index) != nil else { return [] }
            return [.textEnd(id: String(index))]
        default:
            return []
        }
    }

    public mutating func finishParts() -> [LanguageStreamPart] {
        let parts = indexes.sorted().map { LanguageStreamPart.textEnd(id: String($0)) }
        indexes.removeAll()
        return parts
    }
}

func anthropicContentBlockProviderMetadata(_ metadata: [String: JSONValue?], providerID: String) -> [String: JSONValue] {
    [anthropicProviderMetadataKey(from: providerID): .object(metadata)]
}

public struct AnthropicStreamingProviderToolResults {
    private var serverToolNames: [String: String] = [:]
    private var mcpToolNames: [String: String] = [:]
    private var mcpToolMetadata: [String: [String: JSONValue]] = [:]
    private let providerID: String
    private let toolNameMapping: AIToolNameMapping

    public init(providerID: String, toolNameMapping: AIToolNameMapping = AIToolNameMapping()) {
        self.providerID = providerID
        self.toolNameMapping = toolNameMapping
    }

    public mutating func apply(event raw: JSONValue) -> [LanguageStreamPart] {
        if raw["type"] == "message_start", let blocks = raw["message"]?["content"]?.arrayValue {
            return blocks.flatMap { apply(event: ["type": "content_block_start", "content_block": $0]) }
        }
        guard raw["type"]?.stringValue == "content_block_start",
              let block = raw["content_block"] else {
            return []
        }
        recordToolUse(block)
        return anthropicToolResult(
            from: block,
            providerID: providerID,
            serverToolNames: serverToolNames,
            mcpToolNames: mcpToolNames,
            mcpToolMetadata: mcpToolMetadata,
            toolNameMapping: toolNameMapping
        ).map { [.toolResult($0)] } ?? []
    }

    private mutating func recordToolUse(_ block: JSONValue) {
        guard let type = block["type"]?.stringValue,
              let id = block["id"]?.stringValue else {
            return
        }
        switch type {
        case "server_tool_use":
            if let name = block["name"]?.stringValue {
                serverToolNames[id] = name
            }
        case "mcp_tool_use":
            if let name = block["name"]?.stringValue {
                mcpToolNames[id] = name
            }
            mcpToolMetadata[id] = anthropicContentBlockProviderMetadata([
                "type": .string("mcp-tool-use"),
                "serverName": block["server_name"] ?? .null
            ], providerID: providerID)
        default:
            break
        }
    }
}

public struct AnthropicStreamingToolCalls {
    private var buffers: [Int: AnthropicToolCallBuffer] = [:]
    private let providerID: String
    private let toolNameMapping: AIToolNameMapping
    private let markCodeExecutionDynamic: Bool

    public init(
        providerID: String,
        toolNameMapping: AIToolNameMapping = AIToolNameMapping(),
        markCodeExecutionDynamic: Bool = false
    ) {
        self.providerID = providerID
        self.toolNameMapping = toolNameMapping
        self.markCodeExecutionDynamic = markCodeExecutionDynamic
    }

    var validationError: AIError?

    mutating func finishIncompleteCalls() -> [LanguageStreamPart] {
        buffers.keys.sorted().flatMap { index in
            apply(event: ["type": "content_block_stop", "index": .number(Double(index))])
        }
    }

    public mutating func apply(messageStartContent value: JSONValue?) -> [LanguageStreamPart] {
        guard let blocks = value?.arrayValue else { return [] }
        var parts: [LanguageStreamPart] = []
        for (index, block) in blocks.enumerated() where block["type"]?.stringValue == "tool_use" {
            parts += apply(event: .object([
                "type": .string("content_block_start"),
                "index": .number(Double(index)),
                "content_block": block
            ]))
            parts += apply(event: .object([
                "type": .string("content_block_stop"),
                "index": .number(Double(index))
            ]))
        }
        return parts
    }

    public mutating func apply(event raw: JSONValue) -> [LanguageStreamPart] {
        switch raw["type"]?.stringValue {
        case "content_block_start":
            guard let index = raw["index"]?.intValue,
                  let block = raw["content_block"],
                  var toolCall = anthropicToolCall(
                    from: block,
                    providerID: providerID,
                    toolNameMapping: toolNameMapping
                  ) else {
                return []
            }
            if markCodeExecutionDynamic,
               block["type"]?.stringValue == "server_tool_use",
               block["name"]?.stringValue.map(anthropicCustomToolName(forProviderToolName:)) == "code_execution" {
                toolCall.dynamic = true
            }
            let providerToolInputType = anthropicProviderToolInputType(from: block)
            let toolsetAction = block["toolset_name"]?.stringValue == nil
                ? nil
                : block["name"]?.stringValue
            let hasEmptyProviderToolInput = providerToolInputType != nil
                && block["input"]?.objectValue?.isEmpty == true
            let toolsetInput = anthropicJSONString(block["input"] ?? .object([:])) ?? "{}"
            let initialArguments: String
            if toolsetAction != nil {
                initialArguments = toolsetInput == "{}" ? "" : toolsetInput
            } else {
                initialArguments = hasEmptyProviderToolInput
                    ? ""
                    : (toolCall.arguments == "{}" ? "" : toolCall.arguments)
            }
            buffers[index] = AnthropicToolCallBuffer(
                id: toolCall.id,
                name: toolCall.name,
                arguments: initialArguments,
                providerExecuted: toolCall.providerExecuted,
                dynamic: toolCall.dynamic,
                providerMetadata: toolCall.providerMetadata,
                rawValue: block,
                firstDelta: initialArguments.isEmpty,
                providerToolInputType: providerToolInputType,
                toolsetAction: toolsetAction
            )
            var parts: [LanguageStreamPart] = [
                .toolInputStart(
                    id: toolCall.id,
                    name: toolCall.name,
                    providerExecuted: toolCall.providerExecuted,
                    dynamic: toolCall.dynamic,
                    providerMetadata: toolCall.providerMetadata
                )
            ]
            if toolsetAction == nil {
                parts.append(.toolCallDelta(id: toolCall.id, name: toolCall.name, argumentsDelta: initialArguments, index: index))
                if !initialArguments.isEmpty {
                    parts.append(.toolInputDelta(id: toolCall.id, delta: initialArguments))
                }
            }
            return parts
        case "content_block_delta":
            guard raw["delta"]?["type"]?.stringValue == "input_json_delta",
                  let index = raw["index"]?.intValue,
                  var buffer = buffers[index] else {
                return []
            }
            let delta = raw["delta"]?["partial_json"]?.stringValue ?? ""
            let patchedDelta = buffer.firstDelta ? anthropicPatchProviderToolInputDelta(delta, inputType: buffer.providerToolInputType) : delta
            buffer.arguments += patchedDelta
            if !delta.isEmpty {
                buffer.firstDelta = false
            }
            buffers[index] = buffer
            if buffer.toolsetAction != nil {
                return []
            }
            var parts: [LanguageStreamPart] = [.toolCallDelta(id: buffer.id, name: buffer.name, argumentsDelta: patchedDelta, index: index)]
            if !patchedDelta.isEmpty {
                parts.append(.toolInputDelta(id: buffer.id, delta: patchedDelta))
            }
            return parts
        case "content_block_stop":
            guard let index = raw["index"]?.intValue, let buffer = buffers.removeValue(forKey: index) else {
                return []
            }
            var finalArguments = buffer.arguments.isEmpty ? "{}" : buffer.arguments
            var leadingParts: [LanguageStreamPart] = []
            if let action = buffer.toolsetAction {
                guard let parsed = try? decodeJSONBody(Data(finalArguments.utf8)), var object = parsed.objectValue else {
                    validationError = AIError.invalidResponse(provider: providerID, message: "Invalid toolset member input JSON: expected an object.")
                    return [.error(message: "Invalid toolset member input JSON: expected an object.")]
                }
                object["action"] = .string(action)
                finalArguments = anthropicJSONString(.object(object)) ?? finalArguments
                leadingParts.append(.toolCallDelta(id: buffer.id, name: buffer.name, argumentsDelta: finalArguments, index: index))
                leadingParts.append(.toolInputDelta(id: buffer.id, delta: finalArguments))
            }
            return leadingParts + [
                .toolInputEnd(id: buffer.id, providerMetadata: buffer.providerMetadata),
                .toolCall(AIToolCall(
                    id: buffer.id,
                    name: buffer.name,
                    arguments: finalArguments,
                    providerExecuted: buffer.providerExecuted,
                    dynamic: buffer.dynamic,
                    providerMetadata: buffer.providerMetadata,
                    rawValue: buffer.rawValue
                ))
            ]
        default:
            return []
        }
    }
}

func anthropicProviderToolInputType(from block: JSONValue) -> String? {
    guard block["type"]?.stringValue == "server_tool_use",
          let name = block["name"]?.stringValue else {
        return nil
    }
    switch name {
    case "text_editor_code_execution", "bash_code_execution":
        return name
    case "code_execution":
        return "programmatic-tool-call"
    default:
        return nil
    }
}

func anthropicPatchProviderToolInputDelta(_ delta: String, inputType: String?) -> String {
    guard !delta.isEmpty, let inputType else { return delta }
    guard delta.first == "{" else { return delta }
    return #"{"type":"\#(inputType)",\#(delta.dropFirst())"#
}
