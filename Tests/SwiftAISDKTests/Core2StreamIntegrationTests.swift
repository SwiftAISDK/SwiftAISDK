import Foundation
import Testing
@testable import SwiftAI
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAIUI
import SwiftAISDK

private actor Core2EventLog: Telemetry.Integration {
    var events: [Telemetry.Event] = []
    var chunks: [LanguageStreamPart] = []
    var outcomes: [AIUIMessageStreamEndEvent] = []
    var aborts: [AIStreamTextAbortEvent] = []
    func record(_ event: Telemetry.Event) { events.append(event) }
    func chunk(_ event: LanguageStreamPart) { chunks.append(event) }
    func ended(_ event: AIUIMessageStreamEndEvent) { outcomes.append(event) }
    func aborted(_ event: AIStreamTextAbortEvent) { aborts.append(event) }
}

@Suite(.serialized, .timeLimit(.minutes(1))) struct Core2StreamIntegrationTests {
    private let request = LanguageModelRequest(messages: [.user("Test")])
    private let empty = TextGenerationResult(text: "", rawValue: [:])
    private func text(_ value: String) -> [LanguageStreamPart] {
        [.textStart(id: "1"), .textDeltaPart(id: "1", delta: value), .textEnd(id: "1"), .finish(reason: "stop", usage: nil)]
    }

    @Test(arguments: [1, 2, 7, 10000]) func escapedArrayPrefixes(_ size: Int) throws {
        let values: [JSONValue] = [["nested": ["a,]}\\\"", ["number": -1.25e30]], "unicode": "中文🌍"],
            [false, .null, [1, 2]], -12.5e-3, "escaped \\ and \" quotes", true, .null]
        let text = Array(try decisionJSONText(["elements": .array(values)]))
        let parser = AIArrayOutputStreamParser<JSONValue>(skipInvalidElements: true) { $0 }
        var prefixes: [[JSONValue]] = []
        for start in stride(from: 0, to: text.count, by: size) {
            switch parser.append(String(text[start..<min(start + size, text.count)])) {
            case .snapshot(_, let prefix): prefixes.append(prefix)
            case .unchanged: break
            case .fallback: Issue.record("Expected incremental parsing")
            }
        }
        #expect(prefixes.last == values)
        #expect(prefixes.map(\.count) == Set(prefixes.map(\.count)).sorted())
        for prefix in prefixes { #expect(prefix == Array(values.prefix(prefix.count))) }
    }

    @Test(arguments: [AITextStreamRetention.minimal, .replay])
    func structuredAndTextProjections(_ retention: AITextStreamRetention) async throws {
        let data = #"{"elements":[1,2,3]}"#
        let model = MockLanguageModel(result: empty, streamParts: data.map { .textDelta(String($0)) } + [.finish(reason: "stop", usage: nil)])
        let result = SwiftAISDK.AI.streamTextResult(model: model, request: request, retention: retention)
        let output = Output.array(element: JSONValue.object(["type": "integer"]), as: Int.self)
        func project() async throws -> [[Int]] {
            var arrays: [[Int]] = []
            for try await part in mapStructuredLanguageStreamToOutputStream(result.parts, output: output, providerID: "mock", repairText: nil) {
                if case let .partialOutput(array) = part { arrays.append(array) }
            }
            return arrays
        }
        var snapshots = try await project()
        #expect(snapshots == [[], [1], [1, 2], [1, 2, 3]])
        #expect(snapshots.map(\.count) == [0, 1, 2, 3])
        #expect(try await result.completion.finishReason == "stop")
        if retention == .replay {
            snapshots[1].append(99)
            snapshots[2].reverse()
            #expect(try await project() == [[], [1], [1, 2], [1, 2, 3]])
            var text = ""
            for try await delta in toTextStream(result.parts) { text += delta }
            #expect(text == data)
        }
        #expect(model.streamRequests.count == 1)
    }

    @Test(arguments: [AITextStreamRetention.minimal, .replay])
    func retryUIAndTelemetry(_ retention: AITextStreamRetention) async throws {
        let log = Core2EventLog()
        Telemetry.register(log)
        defer { Telemetry.removeAllIntegrations() }
        let model = MockLanguageModel(result: empty, streamSequences: [[
            .textStart(id: "1"), .textDeltaPart(id: "1", delta: "discard"),
            .providerError(.init(message: "busy", type: "server_error", statusCode: 503))
        ], text("recovered")])
        let result = SwiftAISDK.AI.streamTextResult(model: model, request: request,
            retryPolicy: .init(maxRetries: 0, initialDelayNanoseconds: 0), streamRetries: 1, telemetry: .init(),
            retention: retention, onChunk: { part in
                await Task.yield()
                await log.chunk(part)
                throw CancellationError()
            })
        if retention == .replay {
            for try await _ in AIUIMessageStreamReducer.snapshots(from: result.parts) { break }
        }
        var final: AIUIMessage?
        for try await message in AIUIMessageStreamReducer.snapshots(from: result.parts, onEnd: { await log.ended($0) }) {
            final = message
        }
        let saved = try #require(final)
        #expect(saved.parts.compactMap { if case let .text(t) = $0 { t.text } else { nil } } == ["recovered"])
        #expect(try await result.completion.finishReason == "stop")
        #expect(await log.outcomes.first?.message == saved)
        #expect(await log.events.contains { $0.kind == .end && $0.output?["text"] == "recovered" })
        #expect(await log.chunks.contains(.resetStep))
        #expect(model.streamRequests.count == 2)
    }

    @Test(arguments: [false, true]) func approvalAndFollowingToolStep(_ approved: Bool) async throws {
        let call = AIToolCall(id: "call-1", name: "build", arguments: "{}")
        let model = MockLanguageModel(result: empty, streamSequences: [
            [.toolCall(call), .finish(reason: "tool-calls", usage: nil)], text("done")
        ])
        let capture = ToolCapture()
        let tool = AITool(name: "build", parameters: ["type": "object"]) { input in
            await capture.record(input)
            return "built"
        }
        let result = SwiftAISDK.AI.streamTextResult(model: model, request: request, executableTools: [tool],
            toolApproval: { _ in approved ? .approved() : .userApproval }, retryPolicy: .none, retention: .minimal)
        var parts: [LanguageStreamPart] = []
        for try await part in result.parts { parts.append(part) }
        #expect(parts.contains { if case .toolApprovalRequest = $0 { return true }; return false })
        let recorded = await capture.value()
        if approved { #expect(recorded == JSONValue.object([:])) }
        else { #expect(recorded == Optional<JSONValue>.none) }
        #expect(model.streamRequests.count == (approved ? 2 : 1))
        if approved {
            #expect(model.streamRequests.last?.messages.flatMap(\.content).contains {
                if case .toolResult(let result) = $0 { return result.result == "built" }
                return false
            } == true)
        }
    }

    @Test func abortReachesLateGetters() async throws {
        let log = Core2EventLog()
        let controller = AIAbortController()
        controller.abort(reason: "cancel")
        let model = MockLanguageModel(result: empty, streamParts: text("unused"))
        let result = SwiftAISDK.AI.streamTextResult(model: model,
            request: .init(messages: [.user("test")], abortSignal: controller.signal),
            telemetry: .init(integrations: [log]), onAbort: { await log.aborted($0) })
        await #expect(throws: AIAbortError.self) { try await result.text }
        await #expect(throws: AIAbortError.self) { try await result.completion }
        #expect(await log.aborts.count == 1)
        #expect(await log.events.contains { $0.kind == .abort })
    }
}
