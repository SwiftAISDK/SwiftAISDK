import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIMeta

func metaStreamFixture(_ fixture: String, reasoning: String? = nil, seed: Int? = nil) async throws -> ([LanguageStreamPart], JSONValue) {
    let lines = String(decoding: try metaFixture(fixture, extension: "chunks.txt"), as: UTF8.self)
    let sse = lines.split(separator: "\n").map { "data: \($0)\n\n" }.joined() + "data: [DONE]\n\n"
    let transport = MetaTransport([], chunks: Data(sse.utf8))
    let request = LanguageModelRequest(messages: [.user("Hello")], seed: seed, reasoning: reasoning, tools: fixture == "meta-tool-call.1" ?
        ["weather": ["type": "object", "properties": ["location": ["type": "string"]], "required": ["location"]]] : [:])
    var parts: [LanguageStreamPart] = []
    for try await part in transport.provider()("muse-spark-1.3").stream(request) { parts.append(part) }
    return (parts, try await transport.body())
}

@Test func metaResponsesStreamSummary() async throws {
    let (parts, body) = try await metaStreamFixture("meta-text.1")
    #expect(body["model"] == "muse-spark-1.3")
    #expect(body["stream"] == true)
    #expect(body["reasoning"] == ["summary": "detailed"])
    #expect(body["store"] == false)
    #expect(body["include"] == ["reasoning.encrypted_content"])
    #expect(parts.first == .streamStart(warnings: []))
    #expect(parts.contains { part in
        guard case let .reasoningDeltaPart(_, delta, _) = part else { return false }
        return delta == "Counting primes in a numeric range under abstract output constraints."
    })
    #expect(parts.contains { part in
        guard case let .reasoningEnd(_, metadata) = part else { return false }
        return metadata["meta"]?["itemId"] == "rs_6b19cb5f847b9d9ab5f140f4:rs_01a25cc26de47614a54ebad4c9ac9e3c" &&
            metadata["meta"]?["reasoningEncryptedContent"]?.stringValue?.hasPrefix("Q-PaDg") == true
    })
    guard case let .finishMetadata(reason, _, metadata) = parts.last else { Issue.record("Missing finish"); return }
    #expect(reason == "stop")
    #expect(metadata == ["meta": ["responseId": "resp_6b19cb5f847b9d9ab5f140f4", "serviceTier": "default"]])
    let (warned, request) = try await metaStreamFixture("meta-text.1", reasoning: "none", seed: 1)
    #expect(request["reasoning"] == ["effort": "minimal", "summary": "detailed"])
    #expect(warned.first == .streamStart(warnings: [
        .init(type: "compatibility", feature: "reasoning", message: #"reasoning "none" is not directly supported by this model. mapped to effort "minimal"."#),
        .init(type: "unsupported", feature: "seed")
    ]))
}

@Test func metaResponsesMultipleSummaries() async throws {
    let (parts, _) = try await metaStreamFixture("meta-reasoning-summary-parts.1")
    let id = "rs_6b1afc3ee48f2937d17842e2:rs_01a26169556e70038a08aea7ed661174"
    let boundaries = parts.filter { part in
        switch part {
        case .reasoningStart, .reasoningEnd: return true
        default: return false
        }
    }
    #expect(boundaries.count == 4)
    let start: [String: JSONValue] = ["meta": ["itemId": .string(id), "reasoningEncryptedContent": .null]]
    #expect(boundaries.first == .reasoningStart(id: id + ":0", providerMetadata: start))
    #expect(boundaries.dropFirst().first == .reasoningEnd(id: id + ":0", providerMetadata: ["meta": ["itemId": .string(id)]]))
    #expect(boundaries.dropFirst(2).first == .reasoningStart(id: id + ":1", providerMetadata: start))
    guard case let .reasoningEnd(end, metadata) = boundaries.last else { Issue.record("Missing end"); return }
    #expect(end == id + ":1")
    #expect(metadata["meta"]?["itemId"] == .string(id))
    #expect(metadata["meta"]?["reasoningEncryptedContent"]?.stringValue?.hasPrefix("Q-PaDg") == true)
}

@Test func metaResponsesStreamToolCalls() async throws {
    let (parts, _) = try await metaStreamFixture("meta-tool-call.1")
    let id = "rs_01a2615600c57168a4de760e5243e68a"
    #expect(parts.contains(.textStart(id: id, providerMetadata: ["meta": ["itemId": .string(id), "phase": "commentary"]])))
    let calls = parts.compactMap { part -> AIToolCall? in
        guard case let .toolCall(call) = part else { return nil }
        return call
    }
    #expect(calls.map(\.name) == ["weather", "weather"])
    #expect(calls.map(\.arguments) == [#"{"location":"San Francisco"}"#, #"{"location":"New York"}"#])
    #expect(calls.allSatisfy { !$0.id.isEmpty })
    #expect(calls.map(\.providerMetadata) == [
        ["meta": ["itemId": "fc_01a2615600f77544b65872cd84927ddf"]],
        ["meta": ["itemId": "fc_01a26156016376a69e07e3fad5674069"]]
    ])
    guard case let .finishMetadata(reason, _, _) = parts.last else { Issue.record("Missing finish"); return }
    #expect(reason == "tool-calls")
    let transport = try MetaTransport(fixture: "meta-tool-call.1")
    let result = try await transport.provider()("muse-spark-1.3").generate(.init(messages: [.user("Hello")]))
    #expect(result.content.dropFirst().first == .text("I will check the weather in San Francisco and New York and compare them.",
        providerMetadata: ["meta": ["itemId": "rs_01a25cc161c574f49af314bba0784290", "phase": "commentary"]]))
    #expect(result.finishReason == "tool-calls")
}
