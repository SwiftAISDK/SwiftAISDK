import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
import SwiftAIOpenAICompatible

struct SubquadraticChatModel: LanguageModel {
    let modelID: String
    let providerID = "subquadratic.chat"
    private let chat: OpenAICompatibleChatModel

    init(modelID: String, http: AIProviderHTTPClient, baseURL: String) {
        self.modelID = modelID
        var config = OpenAICompatibleModelConfiguration(http: http, baseURL: baseURL)
        config.includeUsage = true
        config.supportsStructuredOutputs = true
        config.mapReasoning = { reasoning, _, warnings in
            mapReasoningToProviderEffort(reasoning: reasoning, effortMap: subquadraticReasoningEfforts, warnings: &warnings)
        }
        config.convertMessages = { messages in try messages.map(subquadraticMessage) }
        config.transformRequestBodyWithWarnings = transformSubquadraticChatBody
        config.chatErrorHandler = { response in
            var error = AIAPICallError(provider: "subquadratic.chat", statusCode: response.statusCode,
                responseHeaders: response.headers, responseBody: response.bodyText)
            error.message = (try? response.jsonValue())?["error"]?["message"]?.stringValue
            return .apiCall(error)
        }
        chat = OpenAICompatibleChatModel(modelID: modelID, config: config)
    }

    func generate(_ request: LanguageModelRequest) async throws -> TextGenerationResult {
        var result = try await chat.generate(request)
        result.content = result.content.map { part in
            guard case let .reasoning(text, metadata) = part, isEncryptedReasoning(text) else { return part }
            return .reasoning("", providerMetadata: encryptedReasoningMetadata(metadata, trace: text))
        }
        result.reasoning = result.content.compactMap { part in
            if case let .reasoning(text, _) = part { return text }
            return nil
        }.joined()
        return result
    }

    func stream(_ request: LanguageModelRequest) -> AsyncThrowingStream<LanguageStreamPart, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    var filter = SubquadraticReasoningFilter()
                    for try await part in chat.stream(request) {
                        try Task.checkCancellation()
                        for output in filter.transform(part) {
                            if case .terminated = continuation.yield(output) { return }
                        }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

let subquadraticReasoningEfforts = ["minimal": "low", "low": "low", "medium": "high", "high": "high", "xhigh": "max", "max": "max"]

private func subquadraticMessage(_ message: AIMessage) throws -> JSONValue {
    var message = message
    var reasoning: [String] = []
    if message.role == .assistant {
        message.content = message.content.filter { part in
            guard case let .reasoning(text, metadata) = part else { return true }
            reasoning.append(metadata["subquadratic"]?["encryptedContent"]?.stringValue ?? text)
            return false
        }
    }
    let converted = try OpenAICompatibleChatModel.messageJSON(message, providerID: "subquadratic.chat", providerOptionsKey: "subquadratic")
    let reasoningContent = reasoning.isEmpty ? message.reasoning : reasoning.joined()
    guard message.role == .assistant, let reasoningContent, !reasoningContent.isEmpty,
          var body = converted.objectValue else { return converted }
    body["reasoning_content"] = .string(reasoningContent)
    return .object(body)
}

private func transformSubquadraticChatBody(_ body: [String: JSONValue], warnings: inout [AIWarning]) -> [String: JSONValue] {
    var body = body
    if let temperature = body["temperature"], temperature != .null, temperature != .number(1) {
        body.removeValue(forKey: "temperature")
        warnings.append(.init(type: "unsupported", feature: "temperature", message: "SubQ only supports a temperature of 1. temperature is omitted."))
    }
    if body["tool_choice"] == "required" {
        body["tool_choice"] = "auto"
        warnings.append(.init(type: "unsupported", feature: "toolChoice", message: "toolChoice 'required' is not supported by this model because it does not return forced tool calls as tool calls. Using 'auto' instead. Instruct the model to use a tool in the prompt and verify that a tool call was made."))
    } else if let name = body["tool_choice"]?["function"]?["name"]?.stringValue {
        body["tool_choice"] = "auto"
        if let tools = body["tools"]?.arrayValue {
            body["tools"] = .array(tools.filter { $0["function"]?["name"]?.stringValue == name })
        }
        warnings.append(.init(type: "unsupported", feature: "toolChoice", message: "toolChoice 'tool' is not supported by this model because it does not return forced tool calls as tool calls. Only the '\(name)' tool is sent with 'auto' tool choice. Instruct the model to use the tool in the prompt and verify that a tool call was made."))
    }
    return body
}

private func isEncryptedReasoning(_ text: String) -> Bool {
    text.range(of: #"\Art1\.[0-9]+\.[A-Za-z0-9+/=]+\z"#, options: .regularExpression) != nil
}

private func encryptedReasoningMetadata(_ metadata: [String: JSONValue], trace: String) -> [String: JSONValue] {
    var metadata = metadata
    var provider = metadata["subquadratic"]?.objectValue ?? [:]
    provider["encryptedContent"] = .string(trace)
    metadata["subquadratic"] = .object(provider)
    return metadata
}

private struct SubquadraticReasoningFilter {
    private var held: [String: String] = [:]

    mutating func transform(_ part: LanguageStreamPart) -> [LanguageStreamPart] {
        switch part {
        case let .reasoningStart(id, _):
            held[id] = ""
        case let .reasoningDeltaPart(id, delta, metadata):
            guard let previous = held[id] else { return [part] }
            let text = previous + delta
            let prefix = #"\A(?:r(?:t(?:1(?:\.(?:[0-9]+(?:\.[A-Za-z0-9+/=]*)?)?)?)?)?)?\z"#
            if text.range(of: prefix, options: .regularExpression) != nil {
                held[id] = text
                return []
            }
            held.removeValue(forKey: id)
            return [.reasoningDeltaPart(id: id, delta: text, providerMetadata: metadata)]
        case let .reasoningEnd(id, metadata):
            guard let text = held.removeValue(forKey: id), !text.isEmpty else { return [part] }
            if isEncryptedReasoning(text) {
                return [.reasoningEnd(id: id, providerMetadata: encryptedReasoningMetadata(metadata, trace: text))]
            }
            return [.reasoningDeltaPart(id: id, delta: text), part]
        default:
            break
        }
        return [part]
    }
}
