import Foundation
import SwiftAIProvider

/// Native codecs for provider-defined Open Responses tools, items and events.
public struct OpenResponsesExtension: Sendable {
    public typealias ToolEncoder = @Sendable (_ name: String, _ args: [String: JSONValue]) -> [String: JSONValue]?
    public typealias InputEncoder = @Sendable (_ part: AIContentPart, _ tool: JSONValue) -> [JSONValue]?
    public typealias ItemDecoder = @Sendable (_ item: JSONValue, _ mode: Mode) -> [Part]?
    public typealias EventDecoder = @Sendable (_ event: JSONValue, _ state: inout [String: JSONValue]) -> [LanguageStreamPart]?
    public enum Mode: Sendable { case generate, stream }
    public enum Part: Sendable {
        case toolCall(AIToolCall)
        case toolResult(AIToolResult)
        case custom(JSONValue)

        var content: AIResultContentPart {
            switch self {
            case .toolCall(let call): .toolCall(call)
            case .toolResult(let result): .toolResult(result)
            case .custom(let value): .custom(value)
            }
        }
        var stream: LanguageStreamPart {
            switch self {
            case .toolCall(let call): .toolCall(call)
            case .toolResult(let result): .toolResult(result)
            case .custom(let value): .custom(value)
            }
        }
    }

    public let id: String
    public var allowBareTypes = false
    public var toolType: String?
    public var bareToolType: String?
    public var itemTypes: [String]?
    public var bareItemTypes: [String]?
    public var eventTypes: [String]?
    public var bareEventTypes: [String]?
    public var encodeTool: ToolEncoder?
    public var encodeToolChoice: ToolEncoder?
    public var encodeInputItem: InputEncoder?
    public var decodeItem: ItemDecoder?
    public var decodeEvent: EventDecoder?

    public init(id: String) { self.id = id }
    var wireTool: String? { toolType ?? bareToolType }
}

/// Validated, immutable indexes. Event state belongs to an individual stream.
public struct OpenResponsesExtensionRegistry: Sendable {
    public private(set) var byExtensionID: [String: OpenResponsesExtension] = [:]
    public private(set) var byProviderToolID: [String: OpenResponsesExtension] = [:]
    public private(set) var byToolType: [String: OpenResponsesExtension] = [:]
    public private(set) var byItemType: [String: OpenResponsesExtension] = [:]
    public private(set) var byEventType: [String: OpenResponsesExtension] = [:]

    public init(_ extensions: [OpenResponsesExtension]) throws {
        for codec in extensions {
            let id = codec.id
            func invalid(_ reason: String) -> AIError {
                .invalidArgument(argument: "extensions", message: "Open Responses extension \(id) \(reason)")
            }
            guard let dot = id.firstIndex(of: "."), dot != id.startIndex else {
                throw invalid("must use <implementor>.<extension> format.")
            }
            let namespace = String(id[..<dot])
            func register(_ key: String, _ field: String, _ map: inout [String: OpenResponsesExtension]) throws {
                if let existing = map[key] {
                    throw invalid("cannot register \(field) \(key) because it is already registered by \(existing.id).")
                }
                map[key] = codec
            }
            func validate(_ type: String, _ field: String, core: Set<String>) throws {
                if field.hasPrefix("bare") {
                    guard !type.isEmpty, !type.contains(":") else {
                        throw invalid("has invalid \(field) value \(type). Bare extension wire types must be non-empty and must not contain a colon.")
                    }
                    guard !core.contains(type) else { throw invalid("cannot register core \(field) value \(type).") }
                } else if !type.hasPrefix(namespace + ":") {
                    throw invalid("has invalid \(field) value \(type). Extension wire types must use the \(namespace): namespace.")
                }
            }
            try register(id, "id", &byExtensionID)
            let bare = codec.bareToolType != nil || codec.bareItemTypes != nil || codec.bareEventTypes != nil
            guard codec.allowBareTypes == bare else {
                throw invalid("must set allowBareTypes to true exactly when registering bare types.")
            }
            guard codec.toolType == nil || codec.bareToolType == nil else {
                throw invalid("cannot provide toolType and bareToolType together.")
            }
            let toolField = codec.bareToolType == nil ? "toolType" : "bareToolType"
            guard (codec.wireTool != nil) == (codec.encodeTool != nil) else {
                throw invalid("must provide \(toolField) and encodeTool together.")
            }
            if codec.encodeToolChoice != nil && codec.encodeTool == nil {
                throw invalid("cannot provide encodeToolChoice without a tool type and encodeTool.")
            }
            if let tool = codec.wireTool {
                try validate(tool, toolField, core: ["allowed_tools", "function"])
                try register(id, "provider-tool id", &byProviderToolID)
                try register(tool, "tool type", &byToolType)
            }
            if codec.encodeInputItem != nil && codec.decodeItem == nil {
                throw invalid("cannot provide encodeInputItem without itemTypes or bareItemTypes and decodeItem.")
            }
            func index(_ kind: String, _ names: [String]?, _ bareNames: [String]?, _ decodes: Bool,
                       _ core: Set<String>, _ map: inout [String: OpenResponsesExtension]) throws {
                let title = kind.capitalized
                guard (names != nil || bareNames != nil) == decodes else {
                    throw invalid("must provide \(kind)Types or bare\(title)Types together with decode\(title).")
                }
                guard decodes else { return }
                guard names?.isEmpty == false || bareNames?.isEmpty == false else {
                    throw invalid("must register at least one \(kind) type.")
                }
                for (types, field) in [(names, kind + "Types"), (bareNames, "bare" + title + "Types")] {
                    for type in types ?? [] {
                        try validate(type, field, core: core)
                        try register(type, kind + " type", &map)
                    }
                }
            }
            try index("item", codec.itemTypes, codec.bareItemTypes, codec.decodeItem != nil,
                ["function_call", "function_call_output", "item_reference", "message", "reasoning"], &byItemType)
            try index("event", codec.eventTypes, codec.bareEventTypes, codec.decodeEvent != nil, Self.coreEvents, &byEventType)
        }
    }

    private static let coreEvents: Set<String> = [
        "error", "response.completed", "response.content_part.added", "response.content_part.done", "response.created",
        "response.failed", "response.function_call_arguments.delta", "response.function_call_arguments.done",
        "response.in_progress", "response.incomplete", "response.output_item.added", "response.output_item.done",
        "response.output_text.delta", "response.output_text.done", "response.reasoning_summary_part.added",
        "response.reasoning_summary_part.done", "response.reasoning_summary_text.delta",
        "response.reasoning_summary_text.done", "response.reasoning_text.delta", "response.refusal.delta", "response.refusal.done"
    ]

    func decode(_ item: JSONValue, mode: OpenResponsesExtension.Mode) -> [OpenResponsesExtension.Part]? {
        guard let type = item["type"]?.stringValue, let codec = byItemType[type],
              let decoded = codec.decodeItem?(item, mode) else { return nil }
        return decoded + [.custom(["extensionId": .string(codec.id), "item": item])]
    }

    func replay(_ part: AIContentPart, tools: [String: JSONValue]) -> [JSONValue]? {
        let name: String
        switch part {
        case .custom(let record, _):
            guard let item = record["item"], let type = item["type"]?.stringValue,
                  let codec = byItemType[type], record["extensionId"]?.stringValue == codec.id else { return nil }
            return [item]
        case .toolCall(let call): name = call.name
        case .toolResult(let result): name = result.toolName
        default: return nil
        }
        guard let tool = tools[name], let id = tool["id"]?.stringValue, let codec = byProviderToolID[id],
              let items = codec.encodeInputItem?(part, tool) else { return nil }
        return items.filter { byItemType[$0["type"]?.stringValue ?? ""]?.id == id }
    }
}
