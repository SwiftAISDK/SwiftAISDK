import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIMeta

// Expected values from the five Vitest snapshots in @ai-sdk/meta 3.0.10.
// Dates are ISO 8601 strings, undefined properties are absent, and generated
// source IDs use the upstream mock's sequence so their order is comparable.
private func snapshot(_ name: String) throws -> [JSONValue] {
    let data = try metaFixture("meta-responses-snapshots")
    return try #require(try decodeJSONBody(data)[name]?.arrayValue)
}

private func metaCall(_ call: AIToolCall) -> JSONValue {
    .object(["type": "tool-call", "input": .string(call.arguments), "toolCallId": .string(call.id),
             "toolName": .string(call.name), "providerExecuted": call.providerExecuted ? JSONValue.bool(true) : Optional<JSONValue>.none,
             "providerMetadata": call.providerMetadata.isEmpty ? Optional<JSONValue>.none : .object(call.providerMetadata)])
}

private func metaSource(_ source: AISource) -> JSONValue {
    .object(["type": "source", "id": .string(source.id), "sourceType": .string(source.sourceType),
             "url": source.url.map(JSONValue.string), "title": source.title.map(JSONValue.string),
             "providerMetadata": source.providerMetadata.isEmpty ? Optional<JSONValue>.none : .object(source.providerMetadata)])
}

private func metaContent(_ content: [AIResultContentPart]) throws -> [JSONValue] {
    var count = 0
    return try content.map { part in
        switch part {
        case let .reasoning(text, meta):
            return ["type": "reasoning", "text": .string(text), "providerMetadata": .object(meta)]
        case let .text(text, meta):
            return ["type": "text", "text": .string(text), "providerMetadata": .object(meta)]
        case let .citedText(text, citations, meta):
            let entries = citations.map { citation in
                JSONValue.object(["startIndex": citation.startIndex.map { .number(Double($0)) },
                                  "endIndex": citation.endIndex.map { .number(Double($0)) },
                                  "source": metaSource(citation.source)])
            }
            return ["type": "text", "text": .string(text), "providerMetadata": .object(meta), "citations": .array(entries)]
        case let .toolCall(call): return metaCall(call)
        case let .toolResult(result):
            return ["type": "tool-result", "toolCallId": .string(result.toolCallID),
                    "toolName": .string(result.toolName), "result": result.result]
        case let .source(source):
            try #require(!source.id.isEmpty)
            defer { count += 1 }
            #expect(source.id == "id-\(count)")
            return metaSource(source)
        default:
            Issue.record("Unexpected response content")
            return .null
        }
    }
}

private func metaEvent(_ part: LanguageStreamPart) throws -> JSONValue {
    func event(_ type: String, _ id: String, _ metadata: [String: JSONValue], delta: String? = nil) -> JSONValue {
        .object(["type": .string(type), "id": .string(id), "delta": delta.map(JSONValue.string),
                 "providerMetadata": metadata.isEmpty ? Optional<JSONValue>.none : .object(metadata)])
    }
    switch part {
    case let .streamStart(warnings):
        #expect(warnings.isEmpty)
        return ["type": "stream-start", "warnings": []]
    case let .responseMetadata(value):
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return .object(["type": "response-metadata", "id": value.id.map(JSONValue.string),
                        "modelId": value.modelID.map(JSONValue.string),
                        "timestamp": value.timestamp.map { .string(formatter.string(from: $0)) }])
    case let .reasoningStart(id, metadata): return event("reasoning-start", id, metadata)
    case let .reasoningDeltaPart(id, text, metadata): return event("reasoning-delta", id, metadata, delta: text)
    case let .reasoningEnd(id, metadata): return event("reasoning-end", id, metadata)
    case let .textStart(id, metadata): return event("text-start", id, metadata)
    case let .textDeltaPart(id, text, metadata): return event("text-delta", id, metadata, delta: text)
    case let .textEnd(id, metadata): return event("text-end", id, metadata)
    case let .toolInputStart(id, name, executed, dynamic, title, meta):
        #expect(!executed && !dynamic && title == nil && meta.isEmpty)
        return ["type": "tool-input-start", "id": .string(id), "toolName": .string(name)]
    case let .toolInputDelta(id, text, metadata): return event("tool-input-delta", id, metadata, delta: text)
    case let .toolInputEnd(id, metadata): return event("tool-input-end", id, metadata)
    case let .toolCall(call): return metaCall(call)
    case let .finishMetadata(reason, usage, metadata):
        let counts = try #require(usage)
        let input = JSONValue.object(["total": counts.inputTokens.map { .number(Double($0)) },
            "noCache": counts.inputTokensNoCache.map { .number(Double($0)) },
            "cacheRead": counts.inputTokensCacheRead.map { .number(Double($0)) },
            "cacheWrite": counts.inputTokensCacheWrite.map { .number(Double($0)) }])
        let output = JSONValue.object(["total": counts.outputTokens.map { .number(Double($0)) },
            "text": counts.outputTextTokens.map { .number(Double($0)) },
            "reasoning": counts.outputReasoningTokens.map { .number(Double($0)) }])
        return ["type": "finish", "finishReason": ["unified": .string(try #require(reason))],
                "providerMetadata": .object(metadata), "usage": ["inputTokens": input, "outputTokens": output, "raw": counts.rawValue ?? .null]]
    default:
        Issue.record("Unexpected stream event")
        return .null
    }
}

private func compareMetaSnapshot(_ actual: [JSONValue], _ name: String) throws {
    let expected = try snapshot(name)
    #expect(actual.count == expected.count)
    for index in expected.indices where actual.indices.contains(index) {
        if actual[index] != expected[index] {
            let keys = Set((actual[index].objectValue ?? [:]).keys).union((expected[index].objectValue ?? [:]).keys)
            let differences = keys.filter { actual[index][$0] != expected[index][$0] }
            Issue.record("Snapshot \(name) event \(index) differs in \(differences.sorted())")
        }
    }
}

@Test func metaResponseSnapshots() async throws {
    let calls = try MetaTransport(fixture: "meta-tool-call.1")
    let result = try await calls.provider()("muse-spark-1.3").generate(.init(messages: [.user("Hello")]))
    try compareMetaSnapshot(metaContent(result.content), "tool-call")
    let search = try MetaTransport(fixture: "meta-web-search-tool.1")
    let provider = search.provider()
    let web = try await provider("muse-ember-1.1").generate(.init(messages: [.user("Hello")], tools: [
        "web_search": provider.tools.webSearch(searchContextSize: "low")
    ]))
    try compareMetaSnapshot(metaContent(web.content), "web-search")
}

@Test func metaStreamSnapshots() async throws {
    for (fixture, name) in [("meta-text.1", "text-stream"), ("meta-reasoning-summary-parts.1", "multi-summary"), ("meta-tool-call.1", "tool-stream")] {
        let (parts, _) = try await metaStreamFixture(fixture)
        let events = parts.filter { part in
            if case .toolCallDelta = part { return false }
            if case let .requestMetadata(metadata) = part {
                #expect(metadata.body?["stream"] == true)
                return false
            }
            return true
        }
        try compareMetaSnapshot(events.map(metaEvent), name)
    }
}
