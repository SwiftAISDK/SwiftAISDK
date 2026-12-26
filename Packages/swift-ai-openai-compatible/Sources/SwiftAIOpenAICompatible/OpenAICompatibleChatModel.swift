import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities


public final class OpenAICompatibleChatModel: LanguageModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    private let config: OpenAICompatibleModelConfiguration

    public init(modelID: String, config: OpenAICompatibleModelConfiguration) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func generate(_ request: LanguageModelRequest) async throws -> TextGenerationResult {
        let prepared = try preparedBody(for: request, stream: false)
        let httpRequest = try config.request(
            path: "/chat/completions",
            modelID: modelID,
            body: .object(prepared.body),
            headers: request.headers,
            abortSignal: request.abortSignal
        )
        let httpResponse = try await config.transport.send(httpRequest)
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw config.chatHTTPStatusError(httpResponse)
        }
        let response = (json: try httpResponse.jsonValue(), response: httpResponse)
        var result = try convertGeneratedResponse(body: response.json, providerOptions: request.providerOptions, httpResponse: httpResponse)
        result.warnings = prepared.warnings
        result.requestMetadata = AIRequestMetadata(body: .object(prepared.body), headers: request.headers, url: httpRequest.url.absoluteString)
        return result
    }

    /// Builds the unary request body and warnings, including configured transforms, without sending a request.
    public func prepareRequest(_ request: LanguageModelRequest) throws -> (body: JSONValue, warnings: [AIWarning]) {
        let prepared = try preparedBody(for: request, stream: false)
        return (.object(prepared.body), prepared.warnings)
    }

    /// Converts a detached Chat Completions body without sending a request or manufacturing HTTP metadata.
    public func convertResponse(body: JSONValue, providerOptions: [String: JSONValue] = [:]) throws -> TextGenerationResult {
        guard body.objectValue != nil,
              let choices = body["choices"]?.arrayValue,
              choices.allSatisfy({ choice in
                  choice.objectValue != nil && isValidNullableChatMessage(choice["message"])
              }) else {
            throw AIError.invalidResponse(provider: providerID, message: "Invalid Chat Completions response body.")
        }
        var result = try convertGeneratedResponse(body: body, providerOptions: providerOptions, httpResponse: AIHTTPResponse(statusCode: 200, headers: [:], body: Data()))
        result.responseMetadata.headers = [:]
        result.responseMetadata.body = nil
        return result
    }

    private func convertGeneratedResponse(body raw: JSONValue, providerOptions: [String: JSONValue], httpResponse: AIHTTPResponse) throws -> TextGenerationResult {
        let metadataNamespace = metadataNamespace(for: LanguageModelRequest(messages: [], providerOptions: providerOptions))
        guard let choices = raw["choices"]?.arrayValue, !choices.isEmpty else {
            throw AIError.invalidResponse(
                provider: providerID,
                message: "Response did not contain any choices."
            )
        }
        let choice: JSONValue? = choices[0]
        if config.allowsEmptyTextResponse,
           !isValidNullableChatMessage(choice?["message"]) {
            throw AIError.invalidResponse(
                provider: providerID,
                message: "Chat completion choice did not contain a valid assistant message."
            )
        }
        let upstream = followsUpstreamCompatibleChat
        var toolCalls = openAICompatibleChatToolCalls(
            from: choice?["message"]?["tool_calls"],
            providerMetadataNamespace: metadataNamespace
        )
        if upstream {
            // Upstream: `toolCall.id || generateId()`.
            for index in toolCalls.indices where (toolCalls[index].rawValue?["id"]?.stringValue ?? "").isEmpty {
                toolCalls[index].id = generateId()
            }
        }
        let responseContent = openAICompatibleChatContentParts(choice?["message"]?["content"])
        let contentText = responseContent.compactMap { part -> String? in
            guard case let .text(text) = part else { return nil }
            return text
        }.joined()
        let contentReasoning = responseContent.compactMap { part -> String? in
            guard case let .reasoning(text) = part else { return nil }
            return text
        }.joined()
        let separateReasoning = choice?["message"]?["reasoning_content"]?.stringValue
            ?? choice?["message"]?["reasoning"]?.stringValue
            ?? ""
        // Audio transcripts are a native OpenAI-backed extension; upstream generic chat ignores `audio`.
        let audioTranscript = upstream ? nil : choice?["message"]?["audio"]?["transcript"]?.stringValue
        var orderedContent = responseContent.compactMap { part -> AIResultContentPart? in
            switch part {
            case let .text(text):
                return text.isEmpty ? nil : .text(text)
            case let .reasoning(reasoning):
                return .reasoning(reasoning)
            }
        }
        if !separateReasoning.isEmpty {
            orderedContent.insert(.reasoning(separateReasoning), at: 0)
        }
        if contentText.isEmpty, let audioTranscript, !audioTranscript.isEmpty {
            orderedContent.append(.text(audioTranscript))
        }
        let refusal = choice?["message"]?["refusal"]?.stringValue ?? ""
        if !refusal.isEmpty { orderedContent.append(.text(refusal)) }
        let callContent = toolCalls.map(AIResultContentPart.toolCall)
        if config.toolCallsBeforeText {
            orderedContent.insert(contentsOf: callContent, at: separateReasoning.isEmpty ? 0 : 1)
        } else {
            orderedContent.append(contentsOf: callContent)
        }
        let contentValue = choice?["message"]?["content"]
        let legacyText = config.allowsEmptyTextResponse
            ? nil
            : choice?["text"]?.stringValue
                ?? raw["output_text"]?.stringValue
                ?? raw["text"]?.stringValue
        let messageText: String?
        if let string = contentValue?.stringValue, !string.isEmpty {
            messageText = string
        } else if contentValue?.arrayValue != nil, !contentText.isEmpty {
            messageText = contentText
        } else {
            messageText = nil
        }
        let usableAudioTranscript = audioTranscript.flatMap { $0.isEmpty ? nil : $0 }
        let text = messageText
            ?? usableAudioTranscript
            ?? legacyText
        guard let text = text ?? (!refusal.isEmpty || !toolCalls.isEmpty || config.allowsEmptyTextResponse ? "" : nil) else {
            throw AIError.invalidResponse(provider: providerID, message: "No text content found in chat completion response.")
        }
        // Upstream always keys provider metadata by the metadata key. Native logprobs
        // metadata is retained as an additive extension (umbrella compatibility contract).
        var providerMetadata: [String: JSONValue] = upstream
            ? [metadataNamespace ?? openAICompatibleProviderMetadataNamespace(providerID): .object([:])] : [:]
        openAICompatibleMergeProviderMetadata(
            openAICompatibleChatProviderMetadata(from: raw, choice: choice, providerID: providerID, namespace: metadataNamespace, includesRefusalLogprobs: isOpenAIBackedProvider(providerID, config: config)),
            into: &providerMetadata
        )
        openAICompatibleMergeProviderMetadata(config.responseMetadata?(raw, metadataNamespace) ?? [:], into: &providerMetadata)
        if config.toolCallsBeforeText {
            openAICompatibleMergeProviderMetadata(config.responseHeaderMetadata?(httpResponse.headers, metadataNamespace) ?? [:], into: &providerMetadata)
        }
        return TextGenerationResult(
            text: text + refusal,
            content: orderedContent,
            reasoning: separateReasoning + contentReasoning,
            finishReason: openAICompatibleChatFinishReason(choice?["finish_reason"]?.stringValue, hasRefusal: !refusal.isEmpty),
            usage: usage(from: raw),
            toolCalls: toolCalls,
            providerMetadata: providerMetadata,
            rawValue: raw,
            warnings: [],
            requestMetadata: AIRequestMetadata(),
            responseMetadata: openAICompatibleResponseMetadata(
                from: raw,
                response: httpResponse,
                modelID: modelID,
                suppressZeroCreatedTimestamp: upstream || isOpenAIBackedProvider(providerID, config: config)
            )
        )
    }

    public func stream(_ request: LanguageModelRequest) -> AsyncThrowingStream<LanguageStreamPart, Error> {
        if followsUpstreamCompatibleChat { return upstreamCompatibleStream(request) }
        return AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let prepared = try preparedBody(for: request, stream: true)
                    let metadataNamespace = metadataNamespace(for: request)
                    let body = JSONValue.object(prepared.body)
                    let httpRequest = try config.request(path: "/chat/completions", modelID: modelID, body: body, headers: request.headers, abortSignal: request.abortSignal)
                    let response = try await config.streamRequest(httpRequest)
                    guard (200..<300).contains(response.statusCode) else {
                        throw config.chatHTTPStatusError(try await bufferedHTTPResponse(from: response, request: httpRequest))
                    }
                    let responseHead = httpResponseHead(from: response, request: httpRequest)
                    continuation.yield(.streamStart(warnings: prepared.warnings))
                    continuation.yield(.requestMetadata(AIRequestMetadata(body: body, headers: request.headers, url: httpRequest.url.absoluteString)))
                    var toolCalls = OpenAICompatibleStreamingToolCalls(
                        thoughtSignatureNamespace: metadataNamespace
                    )
                    var providerMetadata: [String: JSONValue] = config.toolCallsBeforeText
                        ? config.responseHeaderMetadata?(response.headers, metadataNamespace) ?? [:] : [:]
                    var didEmitResponseMetadata = false
                    var activeReasoningID: String?
                    var activeTextID: String?
                    var finishReason: String?
                    var hasRefusal = false
                    var streamedLogprobs: [JSONValue] = []
                    var hasLogprobs = false
                    var finishUsage: TokenUsage?
                    let shouldThrowPreOutputStreamErrors = isOpenAIBackedProvider(providerID, config: config)
                    var hasOutputStarted = false
                    for try await event in serverSentEvents(from: response.body) {
                        if event.data == "[DONE]" { break }
                        let raw: JSONValue
                        do {
                            raw = try decodeJSONBody(Data(event.data.utf8))
                        } catch {
                            finishReason = "error"
                            continuation.yield(.error(message: error.localizedDescription))
                            continue
                        }
                        if let streamError = openAICompatibleStreamError(from: raw) {
                            finishReason = "error"
                            if shouldThrowPreOutputStreamErrors {
                                let providerError = config.streamErrorParser?(streamError.rawValue)
                                if !hasOutputStarted {
                                    if let providerError {
                                        throw AIError.apiCall(AIAPICallError(provider: providerID, statusCode: providerError.statusCode ?? 500, responseBody: providerError.message, isRetryable: providerError.isRetryable))
                                    }
                                    throw AIError.apiCall(AIAPICallError(
                                        provider: providerID,
                                        statusCode: 500,
                                        responseBody: streamError.message
                                    ))
                                }
                                if request.includeRawChunks {
                                    continuation.yield(.raw(raw))
                                }
                                if let providerError {
                                    continuation.yield(.providerError(providerError))
                                } else {
                                    continuation.yield(.error(message: streamError.message, rawValue: streamError.rawValue))
                                }
                            } else {
                                if request.includeRawChunks {
                                    continuation.yield(.raw(raw))
                                }
                                continuation.yield(.error(message: streamError.message, rawValue: streamError.rawValue))
                            }
                            continue
                        }
                        if request.includeRawChunks {
                            continuation.yield(.raw(raw))
                        }
                        let suppressZeroCreatedTimestamp = isOpenAIBackedProvider(providerID, config: config)
                        if !didEmitResponseMetadata,
                           openAICompatibleChatResponseHasMetadata(raw, suppressZeroCreatedTimestamp: suppressZeroCreatedTimestamp) {
                            didEmitResponseMetadata = true
                            continuation.yield(.responseMetadata(openAICompatibleResponseMetadata(
                                from: raw,
                                response: responseHead,
                                modelID: modelID,
                                suppressZeroCreatedTimestamp: suppressZeroCreatedTimestamp
                            )))
                        }
                        let choice = raw["choices"]?[0]
                        openAICompatibleMergeProviderMetadata(
                            openAICompatibleChatProviderMetadata(from: raw, choice: choice, providerID: providerID, namespace: metadataNamespace, includesRefusalLogprobs: isOpenAIBackedProvider(providerID, config: config)),
                            into: &providerMetadata
                        )
                        openAICompatibleMergeProviderMetadata(config.responseMetadata?(raw, metadataNamespace) ?? [:], into: &providerMetadata)
                        finishUsage = usage(from: raw) ?? finishUsage
                        if isOpenAIBackedProvider(providerID, config: config) {
                            if let content = choice?["logprobs"]?["content"]?.arrayValue { streamedLogprobs += content; hasLogprobs = true }
                            if let refusal = choice?["logprobs"]?["refusal"]?.arrayValue { streamedLogprobs += refusal; hasLogprobs = true }
                        }
                        let delta = choice?["delta"]
                        if let reasoning = delta?["reasoning_content"]?.stringValue ?? delta?["reasoning"]?.stringValue {
                            if !reasoning.isEmpty { hasOutputStarted = true }
                            let id = activeReasoningID ?? "reasoning-0"
                            if activeReasoningID == nil {
                                activeReasoningID = id
                                continuation.yield(.reasoningStart(id: id))
                            }
                            continuation.yield(.reasoningDeltaPart(id: id, delta: reasoning))
                        }
                        for contentPart in openAICompatibleChatContentParts(delta?["content"]) {
                            switch contentPart {
                            case let .reasoning(reasoning):
                                if !reasoning.isEmpty { hasOutputStarted = true }
                                if let textID = activeTextID {
                                    continuation.yield(.textEnd(id: textID))
                                    activeTextID = nil
                                }
                                let id = activeReasoningID ?? "reasoning-0"
                                if activeReasoningID == nil {
                                    activeReasoningID = id
                                    continuation.yield(.reasoningStart(id: id))
                                }
                                continuation.yield(.reasoningDeltaPart(id: id, delta: reasoning))
                            case let .text(text):
                                if !text.isEmpty { hasOutputStarted = true }
                                if let reasoningID = activeReasoningID {
                                    continuation.yield(.reasoningEnd(id: reasoningID))
                                    activeReasoningID = nil
                                }
                                let id = activeTextID ?? "txt-0"
                                if activeTextID == nil {
                                    activeTextID = id
                                    continuation.yield(.textStart(id: id))
                                }
                                continuation.yield(.textDeltaPart(id: id, delta: text))
                            }
                        }
                        if let refusal = delta?["refusal"]?.stringValue, !refusal.isEmpty {
                            hasRefusal = true
                            hasOutputStarted = true
                            if let reasoningID = activeReasoningID { continuation.yield(.reasoningEnd(id: reasoningID)); activeReasoningID = nil }
                            let id = activeTextID ?? "txt-0"
                            if activeTextID == nil { activeTextID = id; continuation.yield(.textStart(id: id)) }
                            continuation.yield(.textDeltaPart(id: id, delta: refusal))
                        }
                        if let toolCallDeltas = delta?["tool_calls"]?.arrayValue,
                           !toolCallDeltas.isEmpty {
                            hasOutputStarted = true
                            if let reasoningID = activeReasoningID {
                                continuation.yield(.reasoningEnd(id: reasoningID))
                                activeReasoningID = nil
                            }
                            for toolCallDelta in toolCallDeltas {
                                if !toolCalls.hasMatchingBuffer(for: toolCallDelta) {
                                    guard toolCallDelta["id"]?.stringValue != nil else {
                                        throw AIError.invalidResponse(provider: providerID, message: "Expected 'id' to be a string.")
                                    }
                                    guard toolCallDelta["function"]?["name"]?.stringValue != nil else {
                                        throw AIError.invalidResponse(provider: providerID, message: "Expected 'function.name' to be a string.")
                                    }
                                }
                                for part in toolCalls.apply(delta: toolCallDelta) {
                                    continuation.yield(part)
                                }
                            }
                        }
                        if delta?["annotations"]?.arrayValue?.isEmpty == false {
                            hasOutputStarted = true
                        }
                        if let reason = choice?["finish_reason"]?.stringValue {
                            finishReason = openAICompatibleFinishReason(reason)
                        }
                    }
                    if let reasoningID = activeReasoningID {
                        continuation.yield(.reasoningEnd(id: reasoningID))
                    }
                    if let textID = activeTextID {
                        continuation.yield(.textEnd(id: textID))
                    }
                    for part in toolCalls.finishedParts() {
                        continuation.yield(part)
                    }
                    if finishReason == nil {
                        if config.usesGenericOpenAICompatibleProviderOptions {
                            finishReason = "error"
                            continuation.yield(.error(message: "Response stream ended without a finish reason."))
                        } else {
                            let root = openAICompatibleProviderRoot(providerID)
                            finishReason = isOpenAIBackedProvider(providerID, config: config) || root == "moonshotai"
                                ? "interrupted" : "other"
                        }
                    }
                    if hasRefusal, finishReason == "stop" { finishReason = "content-filter" }
                    if hasLogprobs {
                        let namespace = metadataNamespace ?? openAICompatibleProviderMetadataNamespace(providerID)
                        var details = providerMetadata[namespace]?.objectValue ?? [:]
                        details["logprobs"] = .array(streamedLogprobs)
                        providerMetadata[namespace] = .object(details)
                    }
                    continuation.yield(.finishMetadata(
                        reason: finishReason,
                        usage: finishUsage,
                        providerMetadata: providerMetadata
                    ))
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { @Sendable _ in task.cancel() }
        }
    }

    /// Upstream `OpenAICompatibleChatLanguageModel.doStream` for generic endpoints.
    private func upstreamCompatibleStream(_ request: LanguageModelRequest) -> AsyncThrowingStream<LanguageStreamPart, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let prepared = try preparedBody(for: request, stream: true)
                    let namespace = metadataNamespace(for: request) ?? openAICompatibleProviderMetadataNamespace(providerID)
                    let body = JSONValue.object(prepared.body)
                    let httpRequest = try config.request(path: "/chat/completions", modelID: modelID, body: body, headers: request.headers, abortSignal: request.abortSignal)
                    let response = try await config.streamRequest(httpRequest)
                    guard (200..<300).contains(response.statusCode) else {
                        throw config.chatHTTPStatusError(try await bufferedHTTPResponse(from: response, request: httpRequest))
                    }
                    let responseHead = httpResponseHead(from: response, request: httpRequest)
                    continuation.yield(.streamStart(warnings: prepared.warnings))
                    continuation.yield(.requestMetadata(AIRequestMetadata(body: body, headers: request.headers, url: httpRequest.url.absoluteString)))

                    var tracker = AIStreamingToolCallTracker(
                        generateID: { generateId() },
                        extractMetadata: { delta in
                            guard let signature = delta.rawValue?["extra_content"]?["google"]?["thought_signature"]?.stringValue,
                                  !signature.isEmpty else { return nil }
                            return [namespace: .object(["thoughtSignature": .string(signature)])]
                        },
                        buildToolCallProviderMetadata: { $0 }
                    )
                    // Buffers tool-call deltas by index until `function.name` is known.
                    var pendingOrder: [Int] = []
                    var pending: [Int: (id: String?, arguments: String, extraContent: JSONValue?)] = [:]
                    var forwardedIndices: Set<Int> = []
                    func trackerDelta(index: Int?, id: String?, name: String?, arguments: String?, extraContent: JSONValue?) -> AIStreamingToolCallDelta {
                        var raw: [String: JSONValue] = [:]
                        if let index { raw["index"] = .number(Double(index)) }
                        if let id { raw["id"] = .string(id) }
                        var function: [String: JSONValue] = [:]
                        if let name { function["name"] = .string(name) }
                        if let arguments { function["arguments"] = .string(arguments) }
                        raw["function"] = .object(function)
                        if let extraContent, extraContent != .null { raw["extra_content"] = extraContent }
                        return AIStreamingToolCallDelta(index: index, id: id, functionName: name, arguments: arguments, rawValue: .object(raw))
                    }

                    var finishReason: String?
                    var rawFinishReason: String?
                    var usageChunk: JSONValue?
                    var extractedMetadata: [String: JSONValue] = [:]
                    var metadataExtracted = false
                    var isActiveReasoning = false
                    var isActiveText = false
                    var hasRefusal = false

                    func enqueueReasoning(_ delta: String) {
                        if isActiveText { continuation.yield(.textEnd(id: "txt-0")); isActiveText = false }
                        if !isActiveReasoning { continuation.yield(.reasoningStart(id: "reasoning-0")); isActiveReasoning = true }
                        continuation.yield(.reasoningDeltaPart(id: "reasoning-0", delta: delta))
                    }
                    func enqueueText(_ delta: String) {
                        if isActiveReasoning { continuation.yield(.reasoningEnd(id: "reasoning-0")); isActiveReasoning = false }
                        if !isActiveText { continuation.yield(.textStart(id: "txt-0")); isActiveText = true }
                        continuation.yield(.textDeltaPart(id: "txt-0", delta: delta))
                    }

                    for try await event in serverSentEvents(from: response.body) {
                        if event.data == "[DONE]" { break }
                        let raw: JSONValue
                        do {
                            raw = try decodeJSONBody(Data(event.data.utf8))
                        } catch {
                            finishReason = "error"
                            rawFinishReason = nil
                            continuation.yield(.error(message: error.localizedDescription))
                            continue
                        }
                        if request.includeRawChunks { continuation.yield(.raw(raw)) }
                        // Upstream `metadataExtractor.processChunk` sees every parsed chunk.
                        openAICompatibleMergeProviderMetadata(config.responseMetadata?(raw, namespace) ?? [:], into: &extractedMetadata)
                        // Prediction tokens and native logprobs metadata (additive extension).
                        openAICompatibleMergeProviderMetadata(
                            openAICompatibleChatProviderMetadata(from: raw, choice: raw["choices"]?[0], providerID: providerID, namespace: namespace),
                            into: &extractedMetadata
                        )
                        if let streamError = openAICompatibleStreamError(from: raw) {
                            finishReason = "error"
                            rawFinishReason = nil
                            continuation.yield(.error(message: streamError.message, rawValue: streamError.rawValue))
                            continue
                        }
                        if !metadataExtracted, openAICompatibleUpstreamChunkHasResponseMetadata(raw) {
                            metadataExtracted = true
                            continuation.yield(.responseMetadata(openAICompatibleResponseMetadata(
                                from: raw,
                                response: responseHead,
                                modelID: modelID,
                                suppressZeroCreatedTimestamp: true
                            )))
                        }
                        if let usage = raw["usage"], usage != .null { usageChunk = raw }
                        let choice = raw["choices"]?[0]
                        if let reason = choice?["finish_reason"]?.stringValue { rawFinishReason = reason }
                        guard let delta = choice?["delta"], delta != .null else { continue }

                        let reasoning = delta["reasoning_content"].flatMap { $0 == .null ? nil : $0 } ?? delta["reasoning"]
                        if let reasoning = reasoning?.stringValue, !reasoning.isEmpty { enqueueReasoning(reasoning) }
                        for part in openAICompatibleChatContentParts(delta["content"]) {
                            switch part {
                            case let .reasoning(text): if !text.isEmpty { enqueueReasoning(text) }
                            case let .text(text): if !text.isEmpty { enqueueText(text) }
                            }
                        }
                        if let refusal = delta["refusal"]?.stringValue, !refusal.isEmpty {
                            hasRefusal = true
                            enqueueText(refusal)
                        }
                        if let toolCallDeltas = delta["tool_calls"]?.arrayValue, !toolCallDeltas.isEmpty {
                            if isActiveReasoning { continuation.yield(.reasoningEnd(id: "reasoning-0")); isActiveReasoning = false }
                            for item in toolCallDeltas {
                                let index = item["index"]?.intValue
                                let id = item["id"]?.stringValue
                                let name = item["function"]?["name"]?.stringValue
                                let arguments = item["function"]?["arguments"]?.stringValue
                                let extraContent = item["extra_content"]
                                guard let index, !forwardedIndices.contains(index) else {
                                    for part in try tracker.processDelta(trackerDelta(index: index, id: id, name: name, arguments: arguments, extraContent: extraContent)) {
                                        continuation.yield(part)
                                    }
                                    continue
                                }
                                var entry = pending[index] ?? (id: nil, arguments: "", extraContent: nil)
                                if pending[index] == nil {
                                    pendingOrder.append(index)
                                    entry.id = id
                                    entry.extraContent = extraContent.flatMap { $0 == .null ? nil : $0 }
                                } else {
                                    if entry.id == nil, let id { entry.id = id }
                                    if entry.extraContent == nil, let extraContent, extraContent != .null { entry.extraContent = extraContent }
                                }
                                if let arguments { entry.arguments += arguments }
                                if let name {
                                    pending.removeValue(forKey: index)
                                    pendingOrder.removeAll { $0 == index }
                                    forwardedIndices.insert(index)
                                    for part in try tracker.processDelta(trackerDelta(index: index, id: entry.id, name: name, arguments: entry.arguments, extraContent: entry.extraContent)) {
                                        continuation.yield(part)
                                    }
                                } else {
                                    pending[index] = entry
                                }
                            }
                        }
                    }

                    if isActiveReasoning { continuation.yield(.reasoningEnd(id: "reasoning-0")) }
                    if isActiveText { continuation.yield(.textEnd(id: "txt-0")) }
                    // Deltas that never received a name are forwarded so the tracker rejects them.
                    for index in pendingOrder {
                        guard let entry = pending[index] else { continue }
                        for part in try tracker.processDelta(trackerDelta(index: index, id: entry.id, name: nil, arguments: entry.arguments, extraContent: nil)) {
                            continuation.yield(part)
                        }
                    }
                    for part in tracker.flush() { continuation.yield(part) }

                    if let rawFinishReason {
                        finishReason = openAICompatibleChatFinishReason(rawFinishReason, hasRefusal: hasRefusal)
                    }
                    if finishReason == nil {
                        finishReason = "error"
                        continuation.yield(.error(message: "Response stream ended without a finish reason."))
                    }
                    var providerMetadata: [String: JSONValue] = [namespace: .object([:])]
                    openAICompatibleMergeProviderMetadata(extractedMetadata, into: &providerMetadata)
                    let usage = usageChunk.flatMap { self.usage(from: $0) }
                    continuation.yield(.finishMetadata(reason: finishReason, usage: usage, providerMetadata: providerMetadata))
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { @Sendable _ in task.cancel() }
        }
    }

    /// Generic endpoints follow upstream `OpenAICompatibleChatLanguageModel`;
    /// OpenAI-backed and legacy wire profiles keep their own conventions.
    private var followsUpstreamCompatibleChat: Bool {
        config.usesGenericOpenAICompatibleProviderOptions
            && config.openAIBackedProviderRoot == nil
            && !isOpenAIBackedProvider(providerID)
    }

    private func preparedBody(
        for request: LanguageModelRequest,
        stream: Bool
    ) throws -> (body: [String: JSONValue], warnings: [AIWarning]) {
        let upstream = followsUpstreamCompatibleChat
        let supportsStructuredOutputs = config.supportsStructuredOutputs || (config.supportsStructuredOutputForModel?(modelID) ?? false)
        var warnings: [AIWarning]
        if upstream {
            // Upstream order: provider-option deprecations, topK, responseFormat,
            // mapReasoning warnings (added while building the body), then tool warnings.
            warnings = openAICompatibleProviderOptionWarnings(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true)
            if request.topK != nil { warnings.append(AIWarning(type: "unsupported", feature: "topK")) }
            if case let .json(schema, _, _)? = request.responseFormat, schema != nil, !supportsStructuredOutputs {
                warnings.append(AIWarning(
                    type: "unsupported",
                    feature: "responseFormat",
                    message: "JSON response format schema is only supported with structuredOutputs"
                ))
            }
        } else {
            warnings = openAICompatibleChatWarnings(
                for: request,
                providerID: providerID,
                openAIBackedProviderRoot: config.openAIBackedProviderRoot,
                usesGenericProviderOptions: config.usesGenericOpenAICompatibleProviderOptions
            )
        }
        var body = try Self.body(
            for: request,
            modelID: modelID,
            requestModelID: config.requestModelID,
            providerID: providerID,
            stream: stream,
            unwrapOpenAIProviderOptions: isOpenAIBackedProvider(providerID, config: config),
            openAIProviderOptionsRoot: config.openAIBackedProviderRoot,
            supportsStructuredOutputs: supportsStructuredOutputs,
            usesGenericOpenAICompatibleProviderOptions: config.usesGenericOpenAICompatibleProviderOptions,
            upstreamCompatible: upstream,
            supportsMultiPartToolContent: config.supportsMultiPartToolContent,
            capabilities: config.languageCapabilities?(modelID) ?? .init(),
            normalizeSchema: config.normalizeSchema,
            convertMessages: config.convertMessages,
            mapsReasoningEffort: config.mapsReasoningEffort,
            mapReasoning: config.mapReasoning,
            warnings: &warnings
        )
        if upstream {
            warnings.append(contentsOf: openAICompatibleChatToolWarnings(for: request))
        }
        if stream, config.includeUsage {
            body["stream_options"] = .object(["include_usage": .bool(true)])
        } else if stream, upstream {
            // Upstream writes `stream_options: undefined` after the provider-option spread.
            body.removeValue(forKey: "stream_options")
        }
        if stream, upstream { body["stream"] = true }
        warnings.append(contentsOf: config.additionalWarnings?(request) ?? [])
        body = try config.prepareBody?(body, request, modelID, &warnings) ?? body
        body = config.transformRequestBody?(body) ?? body
        body = config.transformRequestBodyWithWarnings?(body, &warnings) ?? body
        return (body, warnings)
    }

    private func metadataNamespace(for request: LanguageModelRequest) -> String? {
        guard config.usesGenericOpenAICompatibleProviderOptions else { return nil }
        return openAICompatibleProviderMetadataNamespace(providerID, providerOptions: request.providerOptions)
    }

    private func usage(from raw: JSONValue) -> TokenUsage? {
        if let usage = config.usage?(raw) { return usage }
        return followsUpstreamCompatibleChat ? openAICompatibleUpstreamChatUsage(raw["usage"]) : tokenUsage(from: raw)
    }

    private static func body(
        for request: LanguageModelRequest,
        modelID: String,
        requestModelID: String?,
        providerID: String,
        stream: Bool,
        unwrapOpenAIProviderOptions: Bool,
        openAIProviderOptionsRoot: String?,
        supportsStructuredOutputs: Bool,
        usesGenericOpenAICompatibleProviderOptions: Bool,
        upstreamCompatible: Bool = false,
        supportsMultiPartToolContent: Bool,
        capabilities: OpenAICompatibleLanguageCapabilities,
        normalizeSchema: (@Sendable (JSONValue) throws -> (schema: JSONValue, warnings: [AIWarning]))?,
        convertMessages: (@Sendable ([AIMessage]) throws -> [JSONValue])?,
        mapsReasoningEffort: Bool,
        mapReasoning: (@Sendable (String, String, inout [AIWarning]) -> String?)?,
        warnings: inout [AIWarning]
    ) throws -> [String: JSONValue] {
        var extraBody: [String: JSONValue]
        var upstreamOptions = OpenAICompatibleUpstreamChatProviderOptions()
        if unwrapOpenAIProviderOptions {
            extraBody = openAIProviderOptions(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, providerRoot: openAIProviderOptionsRoot)
        } else if upstreamCompatible {
            // providerOptions follow upstream: typed options from every namespace,
            // raw passthrough from the provider namespaces only. `extraBody` keeps
            // its native escape-hatch behavior.
            upstreamOptions = try openAICompatibleUpstreamChatProviderOptions(providerOptions: request.providerOptions, providerID: providerID)
            extraBody = openAICompatibleProviderOptions(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true)
            for (key, value) in upstreamOptions.typed { extraBody[key] = value }
        } else if usesGenericOpenAICompatibleProviderOptions {
            extraBody = openAICompatibleProviderOptions(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true)
        } else {
            extraBody = openAICompatibleProviderOptions(from: request.extraBody, providerID: providerID, includeCompatibilityNamespace: true)
        }
        if extraBody["responseFormat"] == nil,
           let responseFormat = openAICompatibleResponseFormatJSON(request.responseFormat) {
            extraBody["responseFormat"] = responseFormat
        }
        if unwrapOpenAIProviderOptions,
           var responseFormat = extraBody["responseFormat"]?.objectValue,
           responseFormat["type"]?.stringValue == "json",
           let schema = responseFormat["schema"], let normalizeSchema {
            let normalized = try normalizeSchema(schema)
            responseFormat["schema"] = normalized.schema
            extraBody["responseFormat"] = .object(responseFormat)
            warnings.append(contentsOf: normalized.warnings)
        }

        var options = openAICompatibleChatOptions(from: extraBody, supportsStructuredOutputs: supportsStructuredOutputs)
        let isReasoningModel = unwrapOpenAIProviderOptions
            && (options.removeValue(forKey: "forceReasoning")?.boolValue ?? capabilities.isReasoningModel)
        let systemMessageMode = options.removeValue(forKey: "systemMessageMode")?.stringValue
            ?? options.removeValue(forKey: "system_message_mode")?.stringValue
            ?? (isReasoningModel ? "developer" : "system")
        let requiresNoReasoning = unwrapOpenAIProviderOptions
            && !capabilities.supportsChatFunctionToolsWithReasoning
            && options["reasoning_effort"] == nil
            && request.tools.values.contains { $0["id"] == nil && $0["type"]?.stringValue != "provider" }
        if requiresNoReasoning {
            options["reasoning_effort"] = .string("none")
            if let reasoning = request.reasoning, reasoning != "none", reasoning != "provider-default" {
                warnings.append(AIWarning(type: "compatibility", feature: "reasoning", message: "\(modelID) does not support function tools with reasoning in the Chat Completions API. reasoning effort set to \"none\". Use the Responses API to combine reasoning with function tools."))
            }
        } else if (mapsReasoningEffort || usesGenericOpenAICompatibleProviderOptions || mapReasoning != nil),
                  options["reasoning_effort"] == nil,
                  let reasoning = request.reasoning, reasoning != "provider-default" {
            if let mapped = mapReasoning?(reasoning, modelID, &warnings) ?? (mapReasoning == nil ? reasoning : nil) {
                options["reasoning_effort"] = .string(mapped)
            }
        }

        let messages: [JSONValue]
        if let convertMessages {
            messages = try convertMessages(request.messages)
        } else {
            var converted: [JSONValue] = []
            for message in request.messages {
                if unwrapOpenAIProviderOptions, let name = message.providerMetadata["openai"]?["name"] {
                    guard name.stringValue != nil else { throw AIError.invalidArgument(argument: "providerOptions.openai.name", message: "Message name must be a string.") }
                    if message.role == .tool { warnings.append(AIWarning(type: "unsupported", feature: "message name on tool messages")) }
                }
                if message.role == .system, systemMessageMode == "remove" {
                    continue
                }
                var convertedMessage = try Self.messageJSON(
                    message,
                    providerID: providerID,
                    providerOptionsKey: openAICompatibleProviderMetadataNamespace(
                        providerID,
                        providerOptions: request.providerOptions
                    ),
                    systemRole: message.role == .system ? systemMessageMode : nil,
                    supportsMultiPartToolContent: supportsMultiPartToolContent,
                    wrapToolErrors: unwrapOpenAIProviderOptions
                )
                if unwrapOpenAIProviderOptions, message.role != .tool, let name = message.providerMetadata["openai"]?["name"]?.stringValue, var object = convertedMessage.objectValue {
                    object["name"] = .string(name)
                    convertedMessage = .object(object)
                }
                converted.append(convertedMessage)
            }
            messages = capabilities.supportsPromptCacheBreakpoints
                ? converted
                : openAIWithoutPromptCacheBreakpoints(converted, chat: true, warnings: &warnings)
        }
        var body: [String: JSONValue] = [
            "model": .string(requestModelID ?? modelID),
            "messages": .array(messages)
        ]
        if stream { body["stream"] = true }
        if let temperature = request.temperature { body["temperature"] = .number(temperature) }
        if let topP = request.topP { body["top_p"] = .number(topP) }
        if let presencePenalty = request.presencePenalty { body["presence_penalty"] = .number(presencePenalty) }
        if let frequencyPenalty = request.frequencyPenalty { body["frequency_penalty"] = .number(frequencyPenalty) }
        if let seed = request.seed { body["seed"] = .number(Double(seed)) }
        if let maxOutputTokens = request.maxOutputTokens { body["max_tokens"] = .number(Double(maxOutputTokens)) }
        if !request.stopSequences.isEmpty { body["stop"] = .array(request.stopSequences) }
        let toolChoiceInput = request.toolChoice ?? request.extraBody["toolChoice"]
        let tools = upstreamCompatible
            ? openAICompatibleUpstreamChatTools(from: request.tools)
            : try openAICompatibleChatTools(
                from: request.tools,
                normalizeSchema: unwrapOpenAIProviderOptions ? normalizeSchema : nil,
                warnings: &warnings
            )
        if !tools.isEmpty {
            body["tools"] = .array(tools)
            if let toolChoice = openAICompatibleChatToolChoice(from: toolChoiceInput) {
                body["tool_choice"] = toolChoice
            }
        }
        body.merge(options) { _, new in new }
        if upstreamCompatible {
            // Upstream spreads raw provider options over the standard settings, then
            // writes reasoning_effort/verbosity (when set), messages and tools last.
            body.merge(upstreamOptions.passthrough) { _, new in new }
            if let reasoningEffort = options["reasoning_effort"] { body["reasoning_effort"] = reasoningEffort }
            if let verbosity = options["verbosity"] { body["verbosity"] = verbosity }
            body["messages"] = .array(messages)
            if tools.isEmpty {
                body.removeValue(forKey: "tools")
                body.removeValue(forKey: "tool_choice")
            } else {
                body["tools"] = .array(tools)
                if let toolChoice = openAICompatibleChatToolChoice(from: toolChoiceInput) {
                    body["tool_choice"] = toolChoice
                } else {
                    body.removeValue(forKey: "tool_choice")
                }
            }
        }
        if unwrapOpenAIProviderOptions,
           !capabilities.supportsPromptCacheRetention,
           body.removeValue(forKey: "prompt_cache_retention") != nil {
            warnings.append(AIWarning(
                type: "unsupported",
                feature: "promptCacheRetention",
                message: "promptCacheRetention is not supported by GPT-6 and later models; use promptCacheOptions instead"
            ))
        }
        if isReasoningModel {
            let permitsSampling = body["reasoning_effort"]?.stringValue == "none"
                && capabilities.supportsNonReasoningParameters
            if !permitsSampling {
                if body.removeValue(forKey: "temperature") != nil {
                    warnings.append(AIWarning(
                        type: "unsupported",
                        feature: "temperature",
                        message: "temperature is not supported for reasoning models"
                    ))
                }
                if body.removeValue(forKey: "top_p") != nil {
                    warnings.append(AIWarning(
                        type: "unsupported",
                        feature: "topP",
                        message: "topP is not supported for reasoning models"
                    ))
                }
                if body.removeValue(forKey: "logprobs") != nil {
                    warnings.append(AIWarning(
                        type: "other",
                        message: "logprobs is not supported for reasoning models"
                    ))
                }
            }
            if body.removeValue(forKey: "frequency_penalty") != nil {
                warnings.append(AIWarning(
                    type: "unsupported",
                    feature: "frequencyPenalty",
                    message: "frequencyPenalty is not supported for reasoning models"
                ))
            }
            if body.removeValue(forKey: "presence_penalty") != nil {
                warnings.append(AIWarning(
                    type: "unsupported",
                    feature: "presencePenalty",
                    message: "presencePenalty is not supported for reasoning models"
                ))
            }
            if body.removeValue(forKey: "logit_bias") != nil {
                warnings.append(AIWarning(
                    type: "other",
                    message: "logitBias is not supported for reasoning models"
                ))
            }
            if body.removeValue(forKey: "top_logprobs") != nil {
                warnings.append(AIWarning(
                    type: "other",
                    message: "topLogprobs is not supported for reasoning models"
                ))
            }
            if let maxTokens = body.removeValue(forKey: "max_tokens"),
               body["max_completion_tokens"] == nil {
                body["max_completion_tokens"] = maxTokens
            }
        }
        return body
    }

    public static func messageJSON(
        _ message: AIMessage,
        providerID: String,
        providerOptionsKey: String? = nil,
        systemRole: String? = nil,
        supportsMultiPartToolContent: Bool = false,
        wrapToolErrors: Bool = false
    ) throws -> JSONValue {
        func breakpoint(_ options: [String: JSONValue]) -> JSONValue? {
            guard isOpenAIBackedProvider(providerID) else { return nil }
            let root = openAICompatibleProviderRoot(providerID)
            return options[root]?["promptCacheBreakpoint"].flatMap { $0 == .null ? nil : $0 }
                ?? options["openai"]?["promptCacheBreakpoint"].flatMap { $0 == .null ? nil : $0 }
        }
        func textContent(_ text: String, breakpoint: JSONValue?) -> JSONValue {
            guard let breakpoint else { return .string(text) }
            return [["type": "text", "text": .string(text), "prompt_cache_breakpoint": breakpoint]]
        }
        if message.role == .tool,
           let result = message.content.compactMap({ part -> AIToolResult? in
               if case let .toolResult(result) = part { result } else { nil }
           }).first {
            let output = result.modelOutput ?? result.result
            let toolContent: String
            if isOpenAIBackedProvider(providerID), output["type"] == "text", let value = output["value"]?.stringValue {
                toolContent = value
            } else if wrapToolErrors || isOpenAIBackedProvider(providerID),
               output["type"]?.stringValue == "error-text" || output["type"]?.stringValue == "error-json" {
                toolContent = openAICompatibleJSONString(.object(["error": output["value"] ?? .null])) ?? ""
            } else {
                toolContent = openAICompatibleJSONString(output) ?? output.stringValue ?? ""
            }
            if supportsMultiPartToolContent, output["type"]?.stringValue == "content" {
                return .object([
                    "role": .string("tool"), "tool_call_id": .string(result.toolCallID),
                    "content": .array(try (output["value"]?.arrayValue ?? []).enumerated().map { index, part in
                        try openAICompatibleToolContentPart(part, index: index, providerID: providerID, providerOptionsKey: providerOptionsKey)
                    })
                ])
            }
            let outputBreakpoint = output["type"] == "content"
                ? output["value"]?.arrayValue?.compactMap { breakpoint($0["providerOptions"]?.objectValue ?? [:]) }.first
                : breakpoint(output["providerOptions"]?.objectValue ?? [:])
            return .object([
                "role": .string("tool"),
                "tool_call_id": .string(result.toolCallID),
                "content": textContent(toolContent, breakpoint: outputBreakpoint ?? breakpoint(result.providerMetadata))
            ])
        }

        let toolCalls = message.content.compactMap { part -> AIToolCall? in
            if case let .toolCall(call) = part { call } else { nil }
        }
        let textParts: [JSONValue] = message.content.compactMap { part in
            guard case let .text(text, metadata) = part else { return nil }
            return .object(["type": "text", "text": .string(text), "prompt_cache_breakpoint": breakpoint(metadata)])
        }
        let cachedText = textParts.contains { $0["prompt_cache_breakpoint"] != nil }
        if message.role == .assistant, !toolCalls.isEmpty {
            var output: [String: JSONValue] = [
                "role": .string("assistant"),
                "content": cachedText ? .array(textParts) : .string(message.combinedText)
            ]
            output["tool_calls"] = .array(toolCalls.map { call in
                let arguments = wrapToolErrors || isOpenAIBackedProvider(providerID)
                    ? openAIChatSerializedToolCallArguments(call.arguments)
                    : (try? decodeJSONBody(Data(call.arguments.utf8))) != nil ? call.arguments : (openAICompatibleJSONString(.string(call.arguments)) ?? "\"\"")
                var toolCall: [String: JSONValue] = [
                    "id": .string(call.id),
                    "type": .string("function"),
                    "function": .object([
                        "name": .string(call.name),
                        "arguments": .string(arguments)
                    ])
                ]
                let thoughtSignature = providerOptionsKey.flatMap { call.providerMetadata[$0]?["thoughtSignature"]?.stringValue }
                    ?? call.providerMetadata["google"]?["thoughtSignature"]?.stringValue
                if let thoughtSignature, !thoughtSignature.isEmpty {
                    toolCall["extra_content"] = .object([
                        "google": .object(["thought_signature": .string(thoughtSignature)])
                    ])
                }
                return .object(toolCall)
            })
            return .object(output)
        }

        let textOnly = message.content.allSatisfy {
            if case .text = $0 { true } else { false }
        }

        if textOnly && message.role == .system {
            return .object([
                "role": .string(systemRole ?? message.role.rawValue),
                "content": textContent(message.combinedText, breakpoint: breakpoint(message.providerMetadata))
            ])
        }
        let multipleUserParts = message.role == .user && message.content.count > 1 && isOpenAIBackedProvider(providerID)
        if textOnly && !cachedText && !multipleUserParts {
            return .object([
                "role": .string(systemRole ?? message.role.rawValue),
                "content": .string(message.combinedText)
            ])
        }

        var parts: [JSONValue] = try message.content.enumerated().map { index, part in
            switch part {
            case let .text(text, _):
                return .object(["type": .string("text"), "text": .string(text)])
            case let .reasoning(text, _):
                return .object(["type": .string("text"), "text": .string(text)])
            case let .imageURL(url, providerMetadata):
                var imageURL: [String: JSONValue] = ["url": .string(url)]
                if let imageDetail = openAIChatImageDetail(from: providerMetadata, providerID: providerID) {
                    imageURL["detail"] = imageDetail
                }
                return .object(["type": .string("image_url"), "image_url": .object(imageURL)])
            case let .data(mimeType, data, providerMetadata):
                return try chatFilePart(
                    mimeType: mimeType,
                    data: data,
                    filename: nil,
                    providerMetadata: providerMetadata,
                    index: index,
                    providerID: providerID,
                    providerOptionsKey: providerOptionsKey,
                    supportsInlineText: !wrapToolErrors
                )
            case let .file(mimeType, data, filename, providerMetadata):
                return try chatFilePart(
                    mimeType: mimeType,
                    data: data,
                    filename: filename,
                    providerMetadata: providerMetadata,
                    index: index,
                    providerID: providerID,
                    providerOptionsKey: providerOptionsKey,
                    supportsInlineText: !wrapToolErrors
                )
            case let .providerReference(mimeType, reference, _, providerMetadata):
                if mimeType.hasPrefix("video/"),
                   let url = reference["openaiCompatible"]
                    ?? reference[providerOptionsKey ?? ""]
                    ?? reference[openAICompatibleProviderRoot(providerID)],
                   url.hasPrefix("https://") || url.hasPrefix("http://") {
                    var output: [String: JSONValue] = [
                        "type": .string("video_url"),
                        "video_url": .object(["url": .string(url)])
                    ]
                    let namespace = providerOptionsKey ?? openAICompatibleProviderMetadataNamespace(providerID)
                    if let metadata = providerMetadata[namespace]?.objectValue
                        ?? providerMetadata["openaiCompatible"]?.objectValue {
                        output.merge(metadata) { _, value in value }
                    }
                    return .object(output)
                }
                var output: [String: JSONValue] = [
                    "type": .string("file"),
                    "file": .object([
                        "file_id": .string(try resolveProviderReference(reference, provider: openAICompatibleProviderRoot(providerID)))
                    ])
                ]
                let namespace = providerOptionsKey ?? openAICompatibleProviderMetadataNamespace(providerID)
                if let metadata = providerMetadata[namespace]?.objectValue
                    ?? providerMetadata["openaiCompatible"]?.objectValue {
                    output.merge(metadata) { _, value in value }
                }
                return .object(output)
            case .reasoningFile, .custom, .toolCall, .toolResult, .toolApprovalRequest, .toolApprovalResponse:
                return .object(["type": .string("text"), "text": .string("")])
            }
        }

        for (index, part) in message.content.enumerated() {
            guard let value = breakpoint(part.providerMetadata), var object = parts[index].objectValue else { continue }
            object["prompt_cache_breakpoint"] = value
            object["promptCacheBreakpoint"] = nil
            parts[index] = .object(object)
        }
        return .object([
            "role": .string(systemRole ?? message.role.rawValue),
            "content": .array(parts)
        ])
    }
}

private func openAICompatibleToolContentPart(_ part: JSONValue, index: Int, providerID: String, providerOptionsKey: String?) throws -> JSONValue {
    let namespace = providerOptionsKey ?? openAICompatibleProviderMetadataNamespace(providerID)
    let metadata = part["providerOptions"]?[namespace]?.objectValue ?? part["providerOptions"]?["openaiCompatible"]?.objectValue ?? [:]
    func withMetadata(_ value: [String: JSONValue]) -> JSONValue {
        .object(value.merging(metadata) { _, new in new })
    }
    if part["type"]?.stringValue == "text" {
        return withMetadata(["type": .string("text"), "text": part["text"] ?? .string("")])
    }
    guard part["type"]?.stringValue == "file", let mediaType = part["mediaType"]?.stringValue else {
        throw AIError.invalidArgument(argument: "toolResult.content", message: "Unsupported custom tool content part.")
    }
    let data = part["data"]
    if data?["type"]?.stringValue == "reference" {
        let reference = data?["reference"]?.objectValue?.compactMapValues(\.stringValue) ?? [:]
        return withMetadata([
            "type": .string("file"),
            "file": .object(["file_id": .string(try resolveProviderReference(reference, provider: openAICompatibleProviderRoot(providerID)))])
        ])
    }
    if data?["type"]?.stringValue == "url", let url = data?["url"]?.stringValue {
        if mediaType.hasPrefix("image/") || mediaType.hasPrefix("video/") {
            let type = mediaType.hasPrefix("image/") ? "image_url" : "video_url"
            return withMetadata(["type": .string(type), type: .object(["url": .string(url)])])
        }
        if mediaType.hasPrefix("text/") { return withMetadata(["type": .string("text"), "text": .string(url)]) }
        throw AIError.invalidArgument(argument: "toolResult.content", message: "Audio and PDF tool content cannot use URLs.")
    }
    if data?["type"]?.stringValue == "text", mediaType.hasPrefix("text/"), let text = data?["text"]?.stringValue { return withMetadata(["type": .string("text"), "text": .string(text)]) }
    guard data?["type"]?.stringValue == "data", let encoded = data?["data"]?.stringValue,
          let bytes = Data(base64Encoded: encoded) else {
        throw AIError.invalidArgument(argument: "toolResult.content", message: "Tool files require base64 data, inline text with a text media type, a provider reference or a supported URL.")
    }
    var converted = try chatFilePart(mimeType: mediaType, data: bytes, filename: part["filename"]?.stringValue,
                                     providerMetadata: [:], index: index, providerID: providerID, providerOptionsKey: providerOptionsKey, supportsInlineText: true).objectValue ?? [:]
    converted.merge(metadata) { _, new in new }
    return .object(converted)
}

private func isValidNullableChatMessage(_ value: JSONValue?) -> Bool {
    guard let message = value?.objectValue else { return false }

    if let role = message["role"], role != .null, role.stringValue != "assistant" {
        return false
    }

    guard let content = message["content"] else { return true }
    switch content {
    case .null, .string:
        return true
    case let .array(parts):
        return parts.allSatisfy { $0.objectValue?["type"]?.stringValue != nil }
    case .bool, .number, .object:
        return false
    }
}

private func openAIChatSerializedToolCallArguments(_ arguments: String) -> String {
    guard let parsed = try? decodeJSONBody(Data(arguments.utf8)),
          parsed.objectValue != nil else {
        return "{}"
    }
    return arguments
}

private enum OpenAICompatibleChatContentPart {
    case text(String)
    case reasoning(String)
}

/// OpenAI-compatible servers increasingly return chat `content` as an array.
/// Keep the recognized text/thinking subset and ignore future part types, as
/// the upstream provider does, instead of rejecting the whole stream chunk.
private func openAICompatibleChatContentParts(_ value: JSONValue?) -> [OpenAICompatibleChatContentPart] {
    guard let value, value != .null else { return [] }
    if let text = value.stringValue {
        return [.text(text)]
    }
    guard let parts = value.arrayValue else { return [] }
    return parts.compactMap { part in
        switch part["type"]?.stringValue {
        case "text":
            guard let text = part["text"]?.stringValue else { return nil }
            return .text(text)
        case "thinking":
            let reasoning = part["thinking"]?.arrayValue?.compactMap { chunk -> String? in
                guard chunk["type"]?.stringValue == "text" else { return nil }
                return chunk["text"]?.stringValue
            }.joined() ?? ""
            return reasoning.isEmpty ? nil : .reasoning(reasoning)
        default:
            return nil
        }
    }
}

private func chatFilePart(
    mimeType: String,
    data: Data,
    filename: String?,
    providerMetadata: [String: JSONValue],
    index: Int,
    providerID: String,
    providerOptionsKey: String?,
    supportsInlineText: Bool = false
) throws -> JSONValue {
    let base64 = data.base64EncodedString()
    if supportsInlineText, mimeType.hasPrefix("text/") {
        guard let text = String(data: data, encoding: .utf8) else { throw AIError.invalidArgument(argument: "messages", message: "Text files must contain UTF-8 data.") }
        let namespace = providerOptionsKey ?? openAICompatibleProviderMetadataNamespace(providerID)
        var output: [String: JSONValue] = ["type": .string("text"), "text": .string(text)]
        if let metadata = providerMetadata[namespace]?.objectValue ?? providerMetadata["openaiCompatible"]?.objectValue { output.merge(metadata) { _, new in new } }
        return .object(output)
    }
    if mimeType.hasPrefix("image/") {
        var imageURL: [String: JSONValue] = ["url": .string("data:\(mimeType);base64,\(base64)")]
        if let imageDetail = openAIChatImageDetail(from: providerMetadata, providerID: providerID) {
            imageURL["detail"] = imageDetail
        }
        return .object(["type": .string("image_url"), "image_url": .object(imageURL)])
    }
    if mimeType.hasPrefix("video/") {
        var output: [String: JSONValue] = [
            "type": .string("video_url"),
            "video_url": .object(["url": .string("data:\(mimeType);base64,\(base64)")])
        ]
        let namespace = providerOptionsKey ?? openAICompatibleProviderMetadataNamespace(providerID)
        if let metadata = providerMetadata[namespace]?.objectValue
            ?? providerMetadata["openaiCompatible"]?.objectValue {
            output.merge(metadata) { _, value in value }
        }
        return .object(output)
    }
    switch mimeType {
    case "audio/wav":
        return .object([
            "type": .string("input_audio"),
            "input_audio": .object(["data": .string(base64), "format": .string("wav")])
        ])
    case "audio/mp3", "audio/mpeg":
        return .object([
            "type": .string("input_audio"),
            "input_audio": .object(["data": .string(base64), "format": .string("mp3")])
        ])
    case "application/pdf":
        return .object([
            "type": .string("file"),
            "file": .object([
                "filename": .string(filename ?? "part-\(index).pdf"),
                "file_data": .string("data:application/pdf;base64,\(base64)")
            ])
        ])
    default:
        throw AIError.invalidArgument(
            argument: "messages",
            message: "OpenAI chat file part media type \(mimeType) is not supported."
        )
    }
}

private func openAIChatImageDetail(from providerMetadata: [String: JSONValue], providerID: String) -> JSONValue? {
    let providerRoot = openAICompatibleProviderRoot(providerID)
    return providerMetadata[providerRoot]?["imageDetail"]
        ?? providerMetadata["openai"]?["imageDetail"]
        ?? providerMetadata["imageDetail"]
}
