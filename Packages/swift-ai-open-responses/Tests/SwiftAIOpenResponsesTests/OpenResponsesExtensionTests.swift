import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIOpenResponses

@Suite struct OpenResponsesExtensionTests {
    private func search(bare: Bool = false) -> OpenResponsesExtension {
        var codec = OpenResponsesExtension(id: "acme.search")
        codec.allowBareTypes = bare
        if bare {
            codec.bareToolType = "web_search"
            codec.bareItemTypes = ["web_search_call"]
            codec.bareEventTypes = ["response.web_search_call.completed"]
        } else {
            codec.toolType = "acme:search"
            codec.itemTypes = ["acme:search_call"]
            codec.eventTypes = ["acme:search_delta"]
        }
        codec.encodeTool = { _, args in args }
        codec.decodeItem = { item, _ in [.custom(item["result"] ?? .null)] }
        codec.decodeEvent = { _, state in
            let count = (state["count"]?.intValue ?? 0) + 1
            state["count"] = .number(Double(count))
            return [.custom(.number(Double(count)))]
        }
        return codec
    }

    @Test(arguments: [true, false]) func indexedCapabilities(_ bare: Bool) throws {
        let codec = search(bare: bare)
        let registry = try OpenResponsesExtensionRegistry([codec])
        #expect(registry.byExtensionID["acme.search"]?.id == codec.id)
        #expect(registry.byProviderToolID["acme.search"]?.id == codec.id)
        #expect(registry.byToolType[bare ? "web_search" : "acme:search"]?.id == codec.id)
        #expect(registry.byItemType[bare ? "web_search_call" : "acme:search_call"]?.id == codec.id)
        #expect(registry.byEventType[bare ? "response.web_search_call.completed" : "acme:search_delta"]?.id == codec.id)
    }

    @Test func independentCapabilities() throws {
        var tool = search()
        tool.itemTypes = nil
        tool.eventTypes = nil
        tool.decodeItem = nil
        tool.decodeEvent = nil
        var item = OpenResponsesExtension(id: "acme.receipts")
        item.itemTypes = ["acme:receipt"]
        item.decodeItem = { _, _ in nil }
        var event = OpenResponsesExtension(id: "acme.progress")
        event.eventTypes = ["acme:progress_delta"]
        event.decodeEvent = { _, _ in nil }
        let registry = try OpenResponsesExtensionRegistry([tool, item, event])
        #expect(registry.byProviderToolID["acme.search"]?.id == tool.id)
        #expect(registry.byItemType["acme:receipt"]?.id == item.id)
        #expect(registry.byEventType["acme:progress_delta"]?.id == event.id)
    }

    private func rejected(_ codecs: [OpenResponsesExtension], _ detail: String) throws {
        do {
            _ = try OpenResponsesExtensionRegistry(codecs)
            Issue.record("Expected rejection for \(detail)")
        } catch AIError.invalidArgument(let field, let message) {
            #expect(field == "extensions")
            #expect(message.contains(detail))
        }
    }

    @Test func rejectsIncompleteAmbiguousAndReservedRegistrations() throws {
        var codec = search()
        codec.encodeTool = nil
        try rejected([codec], "must provide toolType and encodeTool together")
        for name in ["other:search", "web_search"] {
            codec = search()
            codec.toolType = name
            try rejected([codec], "Extension wire types must use the acme: namespace.")
        }
        codec = search(bare: true)
        codec.bareToolType = "acme:web_search"
        try rejected([codec], "Bare extension wire types must be non-empty and must not contain a colon.")
        for bare in [false, true] {
            codec = search(bare: bare)
            codec.allowBareTypes = !bare
            try rejected([codec], "must set allowBareTypes to true exactly when registering bare types.")
        }
        codec = search(bare: true)
        codec.bareToolType = "function"
        try rejected([codec], "cannot register core bareToolType value function")
        codec = search(bare: true)
        codec.bareItemTypes = ["function_call"]
        try rejected([codec], "cannot register core bareItemTypes value function_call")
        codec = search(bare: true)
        codec.bareEventTypes = ["response.output_text.delta"]
        try rejected([codec], "cannot register core bareEventTypes value response.output_text.delta")
        codec = search(bare: true)
        codec.toolType = "acme:search"
        try rejected([codec], "cannot provide toolType and bareToolType together")
    }

    @Test func rejectsDuplicateItemRegistrations() throws {
        for bare in [true, false] {
            var other = OpenResponsesExtension(id: bare ? "other.search" : "acme.other_search")
            other.allowBareTypes = bare
            let type = bare ? "web_search_call" : "acme:search_call"
            if bare { other.bareItemTypes = [type] } else { other.itemTypes = [type] }
            other.decodeItem = { _, _ in nil }
            try rejected([search(bare: bare), other], "item type \(type) because it is already registered by acme.search")
        }
    }

    @Test func generationReplayAndPerStreamState() async throws {
        let item: JSONValue = ["id": "a", "type": "acme:search_call", "result": "hit"]
        let replay: JSONValue = ["extensionId": "acme.search", "item": item]
        let response = jsonResponse(#"{"id":"r","status":"completed","output":[{"id":"a","type":"acme:search_call","result":"hit"}]}"#)
        let events = sseResponse(#"""
        data: {"type":"acme:search_delta","sequence_number":0}

        data: {"type":"acme:search_delta","sequence_number":1}

        data: {"type":"response.output_item.done","item":{"type":"acme:search_call","id":"a","result":"hit"}}

        data: {"type":"response.completed","response":{"id":"r","status":"completed","output":[]}}
        """#)
        let transport = RecordingTransport(responses: [response, events, events])
        var settings = OpenResponsesProviderSettings(transport: transport)
        settings.extensions = [search()]
        let model = try OpenResponsesProvider(name: "acme", url: "https://example.com/responses", configuration: settings).languageModel("test")
        let request = LanguageModelRequest(messages: [.user("Hello"), .init(role: .assistant, content: [.custom(replay)])],
            tools: ["lookup": ["type": "provider", "id": "acme.search", "args": ["limit": 2]]],
            toolChoice: ["type": "tool", "toolName": "lookup"])
        let result = try await model.generate(request)
        #expect(result.content == [.custom("hit"), .custom(replay)])
        #expect(result.warnings.isEmpty)
        let body = try decodeJSONBody(#require(await transport.requests().first?.body))
        #expect(body["tools"] == [["type": "acme:search", "limit": 2]])
        #expect(body["tool_choice"] == ["type": "acme:search"])
        #expect(body["input"]?[1] == item)
        for _ in 0..<2 {
            var custom: [JSONValue] = []
            for try await part in model.stream(request) {
                if case .custom(let value, _) = part { custom.append(value) }
            }
            #expect(custom == [1, 2, "hit", replay])
        }
    }
}
