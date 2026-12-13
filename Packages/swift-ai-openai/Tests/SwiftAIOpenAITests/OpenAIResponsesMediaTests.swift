import Foundation
import Testing
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAITransport
@testable import SwiftAIOpenAI

// @ai-sdk/openai 4.0.134. Each fixture preserves the matching test's prompt,
// expected objects, HTTP payload or SSE chunks and rejection assertions.
private func mediaModel(_ id: String, _ transport: RecordingTransport,
                        configure: (inout OpenAIModelConfiguration) -> Void = { _ in }) -> OpenAICompatibleResponsesModel {
    let http = AIProviderHTTPClient(providerID: "openai.responses", transport: transport,
                                    url: { _, _ in URL(string: "https://api.openai.com/v1/responses")! })
    var configuration = OpenAIModelConfiguration(http: http, baseURL: "https://api.openai.com/v1")
    configure(&configuration)
    return OpenAICompatibleResponsesModel(modelID: id, config: configuration)
}

private func mediaPart(_ part: JSONValue) throws -> AIContentPart {
    let options = part["providerOptions"]?.objectValue ?? part["providerMetadata"]?.objectValue ?? [:]
    switch part["type"] {
    case "text": return .text(try #require(part["text"]?.stringValue), providerMetadata: options)
    case "reasoning": return .reasoning(try #require(part["text"]?.stringValue), providerMetadata: options)
    case "tool-call":
        let input = try #require(part["input"])
        return .toolCall(.init(
            id: try #require(part["toolCallId"]?.stringValue), name: try #require(part["toolName"]?.stringValue),
            arguments: input.stringValue ?? openAIResponsesJSONString(input) ?? "",
            providerExecuted: part["providerExecuted"]?.boolValue == true, providerMetadata: options
        ))
    case "tool-result":
        let output = try #require(part["output"])
        return .toolResult(.init(
            toolCallID: try #require(part["toolCallId"]?.stringValue), toolName: try #require(part["toolName"]?.stringValue),
            result: output["value"] ?? .null, modelOutput: output, isError: output["type"] == "error-text",
            providerExecuted: part["providerExecuted"]?.boolValue == true, providerMetadata: options
        ))
    case "file":
        let type = try #require(part["mediaType"]?.stringValue)
        let data = try #require(part["data"])
        if let url = data["url"]?.stringValue {
            if type.hasPrefix("image") { return .imageURL(url) }
            return .providerReference(mimeType: type, reference: ["openai": url], providerMetadata: options)
        }
        if let ref = data["reference"]?.objectValue {
            return .providerReference(mimeType: type, reference: ref.compactMapValues(\.stringValue), providerMetadata: options)
        }
        if let id = data["data"]?.stringValue {
            return try OpenAIResponsesFilePartOptions().uploadedFile(mimeType: type, fileID: id)
        }
        let bytes = try #require(data["data"]?.arrayValue)
        return .file(mimeType: type, data: Data(bytes.compactMap(\.intValue).map(UInt8.init)),
                     filename: part["filename"]?.stringValue, providerMetadata: options)
    default: throw TestFixtureError.unsupported
    }
}

private enum TestFixtureError: Error { case unsupported }

private func mediaCall(_ call: AIToolCall) throws -> JSONValue {
    var item: [String: JSONValue] = [
        "type": "tool-call", "toolCallId": .string(call.id), "toolName": .string(call.name),
        "input": try parseJSON(call.arguments), "providerMetadata": .object(call.providerMetadata)
    ]
    if call.providerExecuted { item["providerExecuted"] = true }
    return .object(item)
}

private func mediaContent(_ part: AIResultContentPart) throws -> JSONValue {
    switch part {
    case .toolCall(let call): return try mediaCall(call)
    case .toolResult(let result):
        return ["type": "tool-result", "toolCallId": .string(result.toolCallID), "toolName": .string(result.toolName),
                "result": result.result, "providerMetadata": .object(result.providerMetadata)]
    case .text(let text, let metadata), .citedText(let text, _, let metadata):
        return ["type": "text", "text": .string(text), "providerMetadata": .object(metadata)]
    default: throw TestFixtureError.unsupported
    }
}

private func mediaExpected(_ value: JSONValue) throws -> JSONValue {
    if let list = value.arrayValue { return .array(try list.map(mediaExpected)) }
    if var object = value.objectValue, object["type"] == "tool-call", let input = object["input"]?.stringValue {
        object["input"] = try parseJSON(input)
        return .object(object)
    }
    return value
}

private func matchesMediaSubset(_ actual: JSONValue?, _ expected: JSONValue) -> Bool {
    if let object = expected.objectValue {
        return object.allSatisfy { matchesMediaSubset(actual?[$0.key], $0.value) }
    }
    if let list = expected.arrayValue, let values = actual?.arrayValue {
        return list.count == values.count && zip(values, list).allSatisfy { matchesMediaSubset($0.0, $0.1) }
    }
    return actual == expected
}

private func runMediaExample(_ example: JSONValue) async throws {
    let options = try #require(example["options"])
    let checks = try #require(example["checks"]?.arrayValue)
    let method = try #require(example["method"]?.stringValue)
    let messages = try (options["prompt"]?.arrayValue ?? []).map { message in
        AIMessage(role: try #require(MessageRole(rawValue: message["role"]?.stringValue ?? "")),
                  content: try (message["content"]?.arrayValue ?? []).map(mediaPart))
    }
    var tools: [String: JSONValue] = [:]
    for tool in options["tools"]?.arrayValue ?? [] {
        tools[try #require(tool["name"]?.stringValue)] = tool
    }
    if options["videoReadToolName"] != nil || options["videoReadExecution"] != nil {
        tools["video_read"] = OpenAITools.videoRead(execution: options["videoReadExecution"] == "client" ? .client : .server)
    }
    let response = example["response"]
    let chunks = response?["chunks"]?.arrayValue?.compactMap(\.stringValue).joined()
    let body = response?["body"].flatMap(openAIResponsesJSONString) ?? #"{"id":"resp","output":[]}"#
    let transport = RecordingTransport(response: chunks.map { sseResponse($0) } ?? jsonResponse(body))
    let model = mediaModel(example["model"]?.stringValue ?? "gpt-6.3-astra", transport)
    let request = LanguageModelRequest(messages: messages, tools: tools,
                                       providerOptions: options["providerOptions"]?.objectValue ?? [:],
                                       extraBody: options["store"].map { ["store": $0] } ?? [:])
    var actual: [String: JSONValue] = [:]
    var failure: AIError?
    do {
        var warnings: [AIWarning] = []
        switch method {
        case "tools":
            let result = try openAIResponsesTools(from: tools, supportsVideoUnderstanding: options["supportsVideoUnderstanding"] == true)
            actual["tools"] = .array(result.tools)
            warnings = result.warnings
        case "input":
            let result = try model.preparedBatchRequest(for: request)
            actual["input"] = result.body["input"]
            warnings = result.warnings
        case "generate":
            let result = try await model.generate(request)
            actual["finishReason"] = result.finishReason.map(JSONValue.string)
            actual["content"] = .array(try result.content.map(mediaContent))
        case "stream":
            var parts: [JSONValue] = []
            var sequence: [String] = []
            var arguments = ""
            for try await part in model.stream(request) {
                switch part {
                case .toolInputStart: sequence.append("start")
                case .toolInputDelta(_, let delta, _):
                    sequence.append("delta")
                    arguments += delta
                case .toolInputEnd: sequence.append("end")
                case .toolCall(let call):
                    sequence.append("call")
                    actual["call"] = try mediaCall(call)
                    #expect(arguments == call.arguments)
                case .textDeltaPart(_, let delta, _), .textDelta(let delta):
                    parts.append(["type": "text-delta", "delta": .string(delta)])
                case .finishMetadata(let reason, _, _):
                    actual["finish"] = ["type": "finish", "finishReason": ["unified": .string(reason ?? "")]]
                default: break
                }
            }
            if actual["call"] != nil { #expect(sequence == ["start", "delta", "end", "call"]) }
            actual["stream"] = .array(parts)
        default: throw TestFixtureError.unsupported
        }
        actual["warnings"] = .array(warnings.map {
            .object(["type": .string($0.type), "feature": $0.feature.map(JSONValue.string), "details": $0.message.map(JSONValue.string)])
        })
    } catch let error as AIError { failure = error }
    let sent = await transport.requests()
    if let data = sent.first?.body { actual["body"] = try decodeJSONBody(data) }
    for check in checks {
        let key = try #require(check["key"]?.stringValue)
        let expected = try mediaExpected(check["v"] ?? .null)
        let context = Comment(rawValue: example["title"]?.stringValue ?? key)
        var value = actual[key]
        if key == "suffix" {
            let count = try #require(check["n"]?.intValue)
            value = .array(Array((actual["input"]?.arrayValue ?? []).suffix(-count)))
        }
        switch check["op"] {
        case "toThrow":
            guard case .invalidArgument = failure else { Issue.record("Expected invalid argument, got \(String(describing: failure))"); continue }
            if options["providerOptions"]?["openai"]?["previousResponseId"] != nil {
                #expect(String(describing: failure).contains("Omit previousResponseId"))
            }
            #expect(sent.isEmpty)
        case "toBeInstanceOf":
            guard case .invalidResponse = failure else { Issue.record("Expected invalid response, got \(String(describing: failure))"); continue }
        case "toHaveLength": #expect(sent.count == expected.intValue)
        case "toMatchObject": #expect(matchesMediaSubset(value, expected), "Got \(String(describing: value))")
        case "toContainEqual": #expect(value?.arrayValue?.contains { matchesMediaSubset($0, expected) } == true)
        case "toEqual", "toBe": #expect(value == expected, context)
        default: throw TestFixtureError.unsupported
        }
    }
}

@Test(arguments: ["audio", "video"])
func responsesMediaReleaseFixtures(_ family: String) async throws {
    let rows = try #require(openAIResponsesFixtureJSON("openai-responses-\(family).json").arrayValue)
    #expect(rows.count == (family == "audio" ? 37 : 41))
    for row in rows {
        do {
            try await runMediaExample(row)
        } catch { Issue.record("Failed \(String(describing: row["title"])) with \(error)") }
    }
}

@Test func responsesMediaCapabilities() throws {
    let policy = openAILanguageModelCapabilities("gpt-6.3-astra")
    #expect(policy.supportsAudioUnderstanding && policy.supportsVideoUnderstanding)
    #expect(policy.isReasoningModel && policy.supportsAsyncToolCalling && policy.supportsConfigurationUpdate)
    #expect(policy.supportsPriorityProcessing && !policy.supportsFlexProcessing)
    #expect(!policy.supportsNonReasoningParameters && !policy.supportsChatFunctionToolsWithReasoning)
    #expect(!policy.supportsPromptCacheRetention)
    #expect(policy.supportedReasoningEfforts == ["low", "medium", "high", "xhigh", "max"])
    let catalog = try #require(openaiModelCapabilities("gpt-6.3-astra"))
    for media in ["audio", "video"] {
        #expect(catalog.endpoints["responses"]?.capabilities["inputs"]?[media] == true)
        #expect(catalog.endpoints["chat"]?.capabilities["inputs"]?[media] == false)
    }
    #expect(catalog.endpoints["responses"]?.capabilities["tools"]?["videoRead"] == true)
    for id in ["gpt-6.3-astra-2026-12-01", "gpt-6.2-astra", "gpt-6.2-sol", "gpt-6-astra", "gpt-5.6", "gpt-4o", "gpt-99", "custom-model"] {
        let other = openAILanguageModelCapabilities(id)
        #expect(!other.supportsAudioUnderstanding && !other.supportsVideoUnderstanding)
    }
    let pcm = OpenAIResponsesFilePartOptions(audioFormat: .pcm(sampleRate: 16000),
                                             promptCacheBreakpoint: ["mode": "explicit", "ttl": "30m"])
    #expect(pcm.providerMetadata()["openai"]?["audioFormat"] == ["type": "audio/pcm", "sampleRate": 16000])
    #expect(pcm.providerMetadata()["openai"]?["promptCacheBreakpoint"] == ["mode": "explicit", "ttl": "30m"])
}

@Test func responsesMediaEncryptedReasoningPolicy() throws {
    let transport = RecordingTransport(response: jsonResponse("{}"))
    for (supports, previous, explicit, automatic) in [
        (true, true, false, true), (false, true, false, false),
        (false, false, false, true), (false, true, true, true)
    ] {
        let model = mediaModel("gpt-5-mini", transport) {
            $0.supportsEncryptedReasoningWithPreviousResponseId = supports
        }
        var options: [String: JSONValue] = ["store": false]
        if previous { options["previousResponseId"] = "resp_123" }
        if explicit { options["include"] = ["reasoning.encrypted_content"] }
        let body = try model.preparedBatchRequest(for: .init(messages: [.user("Hello")], providerOptions: ["openai": .object(options)])).body
        #expect(body["include"] == (automatic ? ["reasoning.encrypted_content"] : nil))
        #expect(body["store"] == false)
        #expect(body["previous_response_id"] == (previous ? "resp_123" : nil))
    }
}

@Test func responsesMediaProviderOptionsName() async throws {
    let transport = RecordingTransport(response: jsonResponse(#"""
    {"id":"resp_provider_metadata_custom","status":"completed","output":[
      {"id":"msg_custom_text","type":"message","status":"completed","role":"assistant","content":[
        {"type":"output_text","text":"Hello from a custom provider!","annotations":[]}
      ]}
    ]}
    """#))
    let model = mediaModel("custom-model", transport) { $0.providerOptionsName = "custom" }
    let result = try await model.generate(.init(messages: [
        .user("Hello"), .init(role: .assistant, content: [.text("Checking.", providerMetadata: ["custom": ["phase": "commentary"]])])
    ], providerOptions: ["custom": ["user": "custom-user"]]))
    let body = try decodeJSONBody(try #require(await transport.requests().first?.body))
    #expect(body["user"] == "custom-user")
    #expect(body["input"]?.arrayValue?.last?["role"] == "assistant")
    #expect(body["input"]?.arrayValue?.last?["phase"] == "commentary")
    #expect(result.providerMetadata["custom"]?["responseId"] == "resp_provider_metadata_custom")
    #expect(result.providerMetadata["openai"] == nil)
    #expect(try mediaContent(#require(result.content.first))["providerMetadata"] == ["custom": ["itemId": "msg_custom_text"]])
    let fallback = try model.preparedBatchRequest(for: .init(messages: [.user("Hello")], providerOptions: ["openai": ["user": "fallback"]]))
    #expect(fallback.body["user"] == "fallback")
}

// openai-error.test.ts. The message itself is serialized JSON with a trailing newline.
@Test func responsesMediaOpenRouterExhaustedError() async throws {
    let error = #"{"error":{"message":"{\n  \"error\": {\n    \"code\": 429,\n    \"message\": \"Resource has been exhausted (e.g. check quota).\",\n    \"status\": \"RESOURCE_EXHAUSTED\"\n  }\n}\n","code":429}}"#
    let message = "{\n  \"error\": {\n    \"code\": 429,\n    \"message\": \"Resource has been exhausted (e.g. check quota).\",\n    \"status\": \"RESOURCE_EXHAUSTED\"\n  }\n}\n"
    let expected: JSONValue = ["error": ["message": .string(message), "code": 429]]
    let transport = RecordingTransport(response: .init(statusCode: 429, headers: ["content-type": "application/json"], body: Data(error.utf8)))
    do {
        _ = try await mediaModel("gpt-4o", transport).generate(.init(messages: [.user("Hello")]))
        Issue.record("Expected resource exhausted")
    } catch AIError.apiCall(let call) {
        #expect(call.statusCode == 429)
        let schema: JSONValue = [
            "type": "object", "required": ["error"], "properties": [
                "error": ["type": "object", "required": ["message"], "properties": [
                    "message": ["type": "string"], "code": ["type": ["string", "number", "null"]]
                ]]
            ]
        ]
        let result = safeParseJSON(call.responseBody, schema: schema)
        #expect(result.success)
        #expect(result.value == expected)
        #expect(result.rawValue == expected)
    }
}
