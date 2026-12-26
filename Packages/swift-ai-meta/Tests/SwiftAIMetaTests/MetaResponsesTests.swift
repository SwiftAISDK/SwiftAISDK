import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIMeta

private let modelID = "muse-spark-1.3"
private let greeting = AIMessage.user("Hello")
private let defaultOptions: JSONValue = ["forceReasoning": true, "reasoningSummary": "detailed", "store": false]

@Test func metaResponsesDefaults() async throws {
    let transport = try MetaTransport(fixture: "meta-text.1")
    let model = transport.provider()(modelID)
    let result = try await model.generate(.init(messages: [.system("You are helpful."), greeting]))
    #expect(try await transport.body() == [
        "model": "muse-spark-1.3", "input": [
            ["role": "developer", "content": "You are helpful."],
            ["role": "user", "content": [["type": "input_text", "text": "Hello"]]]
        ], "reasoning": ["summary": "detailed"], "store": false, "include": ["reasoning.encrypted_content"]
    ])
    #expect(result.content.count == 2)
    guard case let .reasoning(text, metadata) = result.content.first else { Issue.record("Missing reasoning"); return }
    #expect(text.isEmpty)
    #expect(metadata["meta"]?["itemId"] == "rs_6b19cade681651974c0b48e6:rs_01a25cc071827040bcad53fa9014b4dd")
    #expect(metadata["meta"]?["reasoningEncryptedContent"]?.stringValue?.hasPrefix("Q-PaDg") == true)
    #expect(result.content.last == .text("The capital of France is Paris.", providerMetadata: ["meta": ["itemId": "msg_01a25cc073737182bb79ce739ba48371"]]))
    #expect(result.finishReason == "stop")
    #expect(result.providerMetadata == ["meta": ["responseId": "resp_6b19cade681651974c0b48e6", "serviceTier": "default"]])
    #expect(result.usage?.inputTokens == 20)
    #expect(result.usage?.inputTokensNoCache == 20)
    #expect(result.usage?.inputTokensCacheRead == 0)
    #expect(result.usage?.outputTokens == 202)
    #expect(result.usage?.outputTextTokens == 16)
    #expect(result.usage?.outputReasoningTokens == 186)
    #expect(model.supportedURLs["image/*"]?.first?.test("https://example.com/image.png") == true)
    #expect(model.supportedURLs["application/pdf"]?.first?.test("https://example.com/document.pdf") == true)
}

@Test func metaPrepareOptions() {
    let model = meta(modelID)
    func prepare(_ options: [String: JSONValue] = [:], reasoning: String? = nil) -> LanguageModelRequest {
        model.prepare(.init(messages: [greeting], reasoning: reasoning, providerOptions: options)).request
    }
    #expect(prepare().providerOptions == ["meta": defaultOptions])
    let explicit: [String: JSONValue] = [
        "meta": ["forceReasoning": true, "reasoningEffort": "high", "reasoningSummary": "auto", "store": true, "safetyIdentifier": "user-1"],
        "gateway": ["only": ["meta"]]
    ]
    #expect(prepare(explicit).providerOptions == explicit)
    #expect(prepare(["openai": ["reasoningEffort": "low"]]).providerOptions == [
        "openai": ["forceReasoning": true, "reasoningEffort": "low", "reasoningSummary": "detailed", "store": false]
    ])
    #expect(prepare(["meta": ["reasoningEffort": "high"], "openai": ["reasoningEffort": "low"]]).providerOptions == [
        "meta": ["forceReasoning": true, "reasoningEffort": "high", "reasoningSummary": "detailed", "store": false], "openai": ["reasoningEffort": "low"]
    ])
    #expect(prepare(["meta": ["reasoningSummary": .null]]).providerOptions["meta"]?["reasoningSummary"] == .null)
    let disabled = prepare(["meta": ["forceReasoning": false]], reasoning: "none")
    #expect(disabled.reasoning == "none")
    #expect(disabled.providerOptions["meta"] == ["forceReasoning": false, "store": false])
    #expect(prepare(["meta": ["previousResponseId": "resp_1"]]).providerOptions["meta"]?["store"] == nil)
    #expect(prepare(reasoning: "provider-default").reasoning == "provider-default")
    #expect(prepare().reasoning == nil)
    #expect(prepare(["meta": ["reasoningEffort": "high"]], reasoning: "none").reasoning == "none")
    for id in ["muse-wonder-1.0", "muse-spark-1.3", "muse-spark-1.3-contributor", "muse-ember-1.1", "muse-ember-1.0", "muse-next"] {
        let result = meta(id).prepare(.init(messages: [], reasoning: "max"))
        #expect(result.request.reasoning == "max")
        #expect(result.warnings.isEmpty)
    }
    for id in ["muse-spark-1.2", "muse-spark-1.2-contributor", "muse-spark-1.1"] {
        let result = meta(id).prepare(.init(messages: [], reasoning: "max"))
        #expect(result.request.reasoning == "xhigh")
        #expect(result.warnings == [.init(type: "compatibility", feature: "reasoning",
            message: #"reasoning "max" is not directly supported by this model. mapped to effort "xhigh"."#)])
    }
}

@Test func metaResponsesRequestOptions() async throws {
    let fixture = try metaFixture("meta-text.1")
    let transport = MetaTransport(Array(repeating: .init(statusCode: 200, headers: [:], body: fixture), count: 8))
    let model = transport.provider()(modelID)
    let high = try await model.generate(.init(messages: [greeting], reasoning: "high"))
    #expect(try await transport.body()["reasoning"] == ["effort": "high", "summary": "detailed"])
    #expect(high.warnings.isEmpty)
    _ = try await model.generate(.init(messages: [greeting], providerOptions: ["meta": [
        "reasoningEffort": "max", "reasoningSummary": "auto", "safetyIdentifier": "user-1", "promptCacheKey": "cache-key"
    ]]))
    let body = try await transport.body(1)
    #expect(body["reasoning"] == ["effort": "max", "summary": "auto"])
    #expect(body["safety_identifier"] == "user-1")
    #expect(body["prompt_cache_key"] == "cache-key")
    _ = try await model.generate(.init(messages: [greeting], providerOptions: ["openai": ["reasoningEffort": "low"]]))
    #expect(try await transport.body(2)["reasoning"] == ["effort": "low", "summary": "detailed"])
    #expect(try await transport.body(2)["store"] == false)
    let none = try await model.generate(.init(messages: [greeting], providerOptions: ["meta": ["reasoningEffort": "none"]]))
    #expect(none.warnings == [.init(type: "compatibility", feature: "reasoningEffort",
        message: #"reasoningEffort "none" is not supported by Meta models. mapped to effort "minimal"."#)])
    let top = try await model.generate(.init(messages: [greeting], reasoning: "none"))
    #expect(top.warnings == [.init(type: "compatibility", feature: "reasoning",
        message: #"reasoning "none" is not directly supported by this model. mapped to effort "minimal"."#)])
    for i in [3, 4] { #expect(try await transport.body(i)["reasoning"] == ["effort": "minimal", "summary": "detailed"]) }
    for store: JSONValue? in [nil, false] {
        _ = try await model.generate(.init(messages: [greeting], providerOptions: ["meta": .object(["previousResponseId": "resp_previous", "store": store])]))
        let next = try await transport.body(store == nil ? 5 : 6)
        #expect(next["previous_response_id"] == "resp_previous")
        #expect(next["store"] == store)
        #expect(next["include"] == nil)
    }
    let stored = try await model.generate(.init(messages: [greeting], providerOptions: ["meta": ["store": true, "include": ["reasoning.encrypted_content"]]]))
    #expect(try await transport.body(7)["store"] == true)
    #expect(try await transport.body(7)["include"] == ["reasoning.encrypted_content"])
    #expect(stored.warnings.isEmpty)
}

@Test func metaResponsesFilesAndSearch() async throws {
    let transport = try MetaTransport(fixture: "meta-text.1")
    let model = transport.provider()(modelID)
    let result = try await model.generate(.init(messages: [.init(role: .user, content: [
        .text("Describe these files."), .providerReference(mimeType: "application/pdf", reference: ["meta": "https://example.com/document.pdf"]),
        .file(mimeType: "application/pdf", data: Data([1, 2, 3, 4, 5]), filename: "document.pdf"),
        .imageURL("https://example.com/image.png"), .data(mimeType: "image/png", data: Data([0, 1, 2, 3]))
    ])]))
    #expect(try await transport.body()["input"] == [["role": "user", "content": [
        ["type": "input_text", "text": "Describe these files."], ["type": "input_file", "file_url": "https://example.com/document.pdf"],
        ["type": "input_file", "filename": "document.pdf", "file_data": "data:application/pdf;base64,AQIDBAU="],
        ["type": "input_image", "image_url": "https://example.com/image.png"],
        ["type": "input_image", "image_url": "data:image/png;base64,AAECAw=="]
    ]]])
    #expect(result.warnings.isEmpty)
    let search = try MetaTransport(fixture: "meta-web-search-tool.1")
    let web = try await search.provider()("muse-ember-1.1").generate(.init(messages: [greeting], tools: [
        "web_search": meta.tools.webSearch(searchContextSize: "low")
    ]))
    #expect(try await search.body()["tools"] == [["type": "web_search", "search_context_size": "low"]])
    #expect(try await search.body()["include"] == ["web_search_call.action.sources", "reasoning.encrypted_content"])
    #expect(!web.toolCalls.isEmpty)
    #expect(!web.toolResults.isEmpty)
    #expect(!web.sources.isEmpty)
    #expect(web.finishReason == "stop")
}

@Test func metaResponsesHistory() async throws {
    let fixture = try metaFixture("meta-text.1")
    let transport = MetaTransport(Array(repeating: .init(statusCode: 200, headers: [:], body: fixture), count: 4))
    let model = transport.provider()(modelID)
    let call = AIToolCall(id: "call_1", name: "read", arguments: #"{"path":"a.ts"}"#)
    let history: [AIMessage] = [greeting, .init(role: .assistant, content: [.text("Reading the file."), .toolCall(call)]),
        .init(role: .tool, content: [.toolResult(.init(toolCallID: "call_1", toolName: "read", result: "contents"))]), .assistant("The file is fine.")]
    _ = try await model.generate(.init(messages: history, tools: ["read": ["type": "object", "properties": ["path": ["type": "string"]]]]))
    #expect(try await transport.body()["input"]?.arrayValue?.dropFirst() == [
        ["role": "assistant", "content": "Reading the file.", "phase": "commentary"],
        ["type": "function_call", "call_id": "call_1", "name": "read", "arguments": #"{"path":"a.ts"}"#],
        ["type": "function_call_output", "call_id": "call_1", "output": "contents"],
        ["role": "assistant", "content": "The file is fine."]
    ])
    for (index, namespace) in ["meta", "openai"].enumerated() {
        let metadata: [String: JSONValue] = [namespace: ["itemId": "rs_abc123", "reasoningEncryptedContent": "Q-PaDgencrypted"]]
        let assistant = AIMessage(role: .assistant, content: [.reasoning("Recalling the capital.", providerMetadata: metadata),
                                                               .text("Paris.", providerMetadata: ["meta": ["itemId": "msg_abc123:456"]])])
        _ = try await model.generate(.init(messages: [greeting, assistant, .user("And Spain?")]))
        let input = try await transport.body(index + 1)["input"]
        #expect(input?[1] == ["type": "reasoning", "id": "rs_abc123", "encrypted_content": "Q-PaDgencrypted",
                              "summary": [["type": "summary_text", "text": "Recalling the capital."]]])
        #expect(input?[2] == ["role": "assistant", "content": "Paris."])
    }
    let only = AIMessage(role: .assistant, content: [.reasoning("", providerMetadata: ["meta": ["itemId": "rs_abc123", "reasoningEncryptedContent": "Q-PaDgencrypted"]])])
    let result = try await model.generate(.init(messages: [greeting, only, .user("Continue.")]))
    #expect(try await transport.body(3)["input"] == [
        ["role": "user", "content": [["type": "input_text", "text": "Hello"]]],
        ["type": "reasoning", "id": "rs_abc123", "encrypted_content": "Q-PaDgencrypted", "summary": []],
        ["role": "user", "content": [["type": "input_text", "text": "Continue."]]]
    ])
    #expect(result.warnings.isEmpty)
}


@Test func metaReplayAndStoredHistory() async throws {
    let model = meta(modelID)
    let stored = AIMessage(role: .assistant, content: [.reasoning("", providerMetadata: ["meta": ["itemId": "rs_1"]]),
                                                        .text("Fixed.", providerMetadata: ["meta": ["itemId": "msg_1"]])])
    for namespace in ["meta", "openai"] {
        let request = LanguageModelRequest(messages: [greeting, stored, greeting], providerOptions: [namespace: ["store": true]])
        let warnings = model.prepare(request).warnings
        #expect(warnings.count == 1)
        #expect(warnings.first?.message?.contains("store: true sends earlier assistant text and reasoning as item references") == true)
    }
    #expect(model.prepare(.init(messages: [greeting, stored])).warnings.isEmpty)
    #expect(model.prepare(.init(messages: [greeting, stored], providerOptions: ["meta": ["store": true, "previousResponseId": "resp_1"]])).warnings.isEmpty)
    #expect(model.prepare(.init(messages: [greeting], providerOptions: ["meta": ["store": true]])).warnings.isEmpty)
    let tool = AIToolCall(id: "call_1", name: "readFile", arguments: #"{"path":"a.ts"}"#)
    let parts: [AIContentPart] = [
        .text("A"), .toolCall(tool), .text("B", providerMetadata: ["meta": ["itemId": "msg_1"]]),
        .text("C", providerMetadata: ["openai": ["phase": "final_answer"]]), .toolCall(tool),
        .text("D"), .text("E", providerMetadata: ["openai": ["phase": "unknown"]]),
        .text("F", providerMetadata: ["openai": ["phase": "commentary"], "meta": ["itemId": "msg_2"]])
    ]
    let prepared = model.prepare(.init(messages: [greeting, .init(role: .assistant, content: parts)]))
    #expect(prepared.request.messages[0] == greeting)
    let output = prepared.request.messages[1].content
    #expect(output[0].providerMetadata["meta"]?["phase"] == "commentary")
    #expect(output[2].providerMetadata["meta"] == ["itemId": "msg_1", "phase": "commentary"])
    #expect(output[3].providerMetadata["meta"]?["phase"] == "final_answer")
    #expect(output[5...7].elementsEqual(parts[5...7]))
    let legacy = AIMessage(role: .assistant, content: [
        .reasoning("Applying river-crossing logic.", providerMetadata: ["openai": ["itemId": "rs_1"]]),
        .reasoning("Multiplying the two numbers.", providerMetadata: ["openai": ["itemId": "rs_1", "reasoningEncryptedContent": "Q-PaDgstreamed"]]),
        .text("7, 391")
    ])
    let transport = try MetaTransport(fixture: "meta-text.1")
    let result = try await transport.provider()(modelID).generate(.init(messages: [greeting, legacy, .user("Thanks.")]))
    #expect(result.warnings.isEmpty)
    #expect(try await transport.body()["input"]?[1] == [
        "type": "reasoning", "id": "rs_1", "encrypted_content": "Q-PaDgstreamed", "summary": [
            ["type": "summary_text", "text": "Applying river-crossing logic."], ["type": "summary_text", "text": "Multiplying the two numbers."]
        ]
    ])
    #expect(try await transport.body()["input"]?[2] == ["role": "assistant", "content": "7, 391"])
    let other = AIMessage(role: .assistant, content: [
        .reasoning("other", providerMetadata: ["openai": ["itemId": "rs_1", "reasoningEncryptedContent": "gAAAAabc"]]),
        .reasoning("new", providerMetadata: ["meta": ["reasoningEncryptedContent": "Q-PaDgnew"], "openai": ["reasoningEncryptedContent": "Q-PaDgold"]]),
        .reasoning("no ID", providerMetadata: ["openai": ["reasoningEncryptedContent": "Q-PaDgabc"]])
    ])
    let migrated = model.prepare(.init(messages: [other])).request.messages[0].content
    #expect(migrated[0] == other.content[0])
    #expect(migrated[1] == other.content[1])
    #expect(migrated[2].providerMetadata["meta"] == ["reasoningEncryptedContent": "Q-PaDgabc"])
}

@Test func metaWebSearchReplay() async throws {
    let transport = try MetaTransport(fixture: "meta-text.1")
    let call = AIToolCall(id: "ws_call_1", name: "web_search", arguments: "{}", providerExecuted: true)
    let search: JSONValue = ["action": ["type": "search", "query": "latest Node.js version"], "sources": [["type": "url", "url": "https://nodejs.org/en"]]]
    let assistant = AIMessage(role: .assistant, content: [
        .reasoning("", providerMetadata: ["meta": ["itemId": "rs_1", "reasoningEncryptedContent": "Q-PaDgfirst"]]),
        .text("Checking the latest release.", providerMetadata: ["meta": ["itemId": "msg_1", "phase": "commentary"]]),
        .toolCall(call), .toolResult(.init(toolCallID: "ws_call_1", toolName: "web_search", result: search, providerExecuted: true)),
        .reasoning("", providerMetadata: ["meta": ["itemId": "rs_2", "reasoningEncryptedContent": "Q-PaDgsecond"]]),
        .text("The latest version is 26.", providerMetadata: ["meta": ["itemId": "msg_2"]])
    ])
    let result = try await transport.provider()(modelID).generate(.init(
        messages: [greeting, assistant, .user("Which sources did you use?")], tools: ["web_search": meta.tools.webSearch()]
    ))
    #expect(try await transport.body()["input"]?.arrayValue?.dropFirst() == [
        ["type": "reasoning", "id": "rs_1", "encrypted_content": "Q-PaDgfirst", "summary": []],
        ["role": "assistant", "content": "Checking the latest release.", "phase": "commentary"],
        ["type": "web_search_call", "id": "ws_call_1", "status": "completed", "action": [
            "type": "search", "query": "latest Node.js version", "sources": [["type": "url", "url": "https://nodejs.org/en"]]
        ]],
        ["type": "reasoning", "id": "rs_2", "encrypted_content": "Q-PaDgsecond", "summary": []],
        ["role": "assistant", "content": "The latest version is 26."],
        ["role": "user", "content": [["type": "input_text", "text": "Which sources did you use?"]]]
    ])
    #expect(result.warnings.isEmpty)
}
