import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
import SwiftAIOpenAICompatible


public final class OpenAICompatibleResponsesModel: LanguageModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    public var supportedURLs: [String: [AISupportedURLPattern]] {
        let http = AISupportedURLPattern { $0.hasPrefix("https://") || $0.hasPrefix("http://") }
        return ["image/*": [http], "application/pdf": [http]]
    }
    public var telemetryRedactor: AITelemetryRedactor? { openAIRedactedTelemetry }
    private let config: OpenAIModelConfiguration
    private var metadataProvider: String { config.providerOptionsName ?? providerID }

    public init(modelID: String, config: OpenAIModelConfiguration) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func generate(_ request: LanguageModelRequest) async throws -> TextGenerationResult {
        let prepared = try preparedRequest(for: request, stream: false)
        let httpRequest = try config.request(path: "/responses", modelID: modelID, body: .object(prepared.body), headers: request.headers, abortSignal: request.abortSignal)
        let httpResponse = try await config.transport.send(httpRequest)
        guard (200..<300).contains(httpResponse.statusCode) else { throw config.httpStatusError(httpResponse) }
        let response = (json: try httpResponse.jsonValue(), response: httpResponse)
        let raw = response.json
        if case .openResponses = config.responsesRequestMode {
            if let error = raw["error"], let errorMessage = error["message"]?.stringValue {
                let metadata = config.getResponseErrorMetadata?(error)
                let responseBody = (try? encodeJSONBody(raw))
                    .flatMap { String(data: $0, encoding: .utf8) }
                    ?? errorMessage
                var callError = AIAPICallError(
                    provider: providerID,
                    url: response.response.url?.absoluteString,
                    requestBody: .object(prepared.body),
                    statusCode: metadata?.statusCode ?? 400,
                    responseHeaders: response.response.headers,
                    responseBody: responseBody,
                    isRetryable: metadata?.isRetryable
                )
                callError.message = errorMessage
                throw AIError.apiCall(callError)
            }
            let hasOutput = raw["output"] != nil && raw["output"] != .null
            let hasOutputText = raw["output_text"]?.stringValue != nil
            let hasChatChoices = raw["choices"]?.arrayValue != nil
            if !hasOutput,
               !hasOutputText,
               !hasChatChoices {
                let detail = raw["incomplete_details"]?["reason"]?.stringValue
                    ?? raw["status"]?.stringValue
                let message = detail.map { "Responses API returned no output (\($0))" }
                    ?? "Responses API returned no output"
                throw AIError.apiCall(AIAPICallError(
                    provider: providerID,
                    statusCode: 500,
                    responseHeaders: response.response.headers,
                    responseBody: message,
                    isRetryable: false
                ))
            }
        }
        for item in raw["output"]?.arrayValue ?? [] {
            try OpenAIVideoReplay.validateResponse(item, provider: providerID)
        }
        let toolNameAliases = openAIResponsesProviderToolNameAliases(from: request.tools)
        let functionToolNames = openAIResponsesFunctionToolNames(from: request.tools)
        let shellProviderExecuted = openAIResponsesShellIsProviderExecuted(from: request.tools)
        var toolCalls = openAIResponsesToolCalls(
            from: raw,
            providerID: metadataProvider,
            toolNameAliases: toolNameAliases,
            functionToolNames: functionToolNames,
            shellProviderExecuted: shellProviderExecuted
        )
        var toolResults = openAIResponsesToolResults(from: raw, providerID: metadataProvider, toolNameAliases: toolNameAliases)
        let toolApprovalRequests = openAIResponsesToolApprovalRequests(from: raw, providerID: metadataProvider)
        let sources = openAIResponsesSources(from: raw, providerID: metadataProvider)
        let content = openAIResponsesResultContent(
            from: raw,
            toolCalls: toolCalls,
            toolResults: toolResults,
            toolApprovalRequests: toolApprovalRequests,
            sources: sources,
            providerID: metadataProvider,
            mode: config.responsesRequestMode,
            toolNameAliases: toolNameAliases,
            functionToolNames: functionToolNames,
            shellProviderExecuted: shellProviderExecuted, extensions: config.openResponsesExtensions
        )
        if config.openResponsesExtensions != nil {
            toolCalls = content.compactMap { if case .toolCall(let call) = $0 { return call }; return nil }
            toolResults = content.compactMap { if case .toolResult(let result) = $0 { return result }; return nil }
        }
        let text = openAIResponsesOutputText(from: raw)
            ?? raw["choices"]?[0]?["message"]?["content"]?.stringValue
        let hasReasoning = content.contains { part in
            if case .reasoning = part { true } else { false }
        }
        let isPrewarmResponse = prepared.body["prompt_cache_options"]?["prewarm"]?.boolValue == true
            && raw["status"]?.stringValue == "completed"
            && raw["output"]?.arrayValue?.isEmpty == true
        guard let text = text ?? ((!toolCalls.isEmpty || (config.openResponsesExtensions != nil && !content.isEmpty) || hasReasoning || isPrewarmResponse || raw["output"]?.arrayValue?.isEmpty == true) ? "" : nil) else {
            throw AIError.invalidResponse(provider: providerID, message: "No output text found in responses API response.")
        }
        let hasClientToolCalls = toolCalls.contains { !$0.providerExecuted }
        let finishReason: String?
        if case .openResponses = config.responsesRequestMode {
            finishReason = openResponsesFinishReason(
                incompleteReason: raw["incomplete_details"]?["reason"]?.stringValue,
                hasToolCalls: hasClientToolCalls
            )
        } else {
            finishReason = openAIResponsesFinishReason(
                status: raw["status"]?.stringValue,
                incompleteReason: raw["incomplete_details"]?["reason"]?.stringValue,
                hasToolCalls: hasClientToolCalls,
                hasRefusal: openAIResponsesHasRefusal(raw)
            )
        }
        let structuredOutputText: String?
        if isOpenAIBackedProvider(providerID, config: config), case .json? = request.responseFormat {
            structuredOutputText = (raw["output"]?.arrayValue ?? []).last {
                $0["type"] == "message" && $0["phase"] == "final_answer"
            }.map { item in
                (item["content"]?.arrayValue ?? []).compactMap { $0["text"]?.stringValue ?? $0["refusal"]?.stringValue }.joined()
            }
        } else {
            structuredOutputText = nil
        }
        return TextGenerationResult(
            text: text,
            structuredOutputText: structuredOutputText,
            content: content,
            finishReason: config.responseFinishReason?(raw, hasClientToolCalls) ?? finishReason,
            usage: tokenUsage(from: raw),
            toolCalls: toolCalls,
            toolResults: toolResults,
            toolApprovalRequests: toolApprovalRequests,
            sources: sources,
            providerMetadata: try openAIResponsesProviderMetadata(
                from: raw,
                providerID: metadataProvider,
                includesInputTransformations: isOpenAIBackedProvider(providerID, config: config)
            ),
            rawValue: raw,
            warnings: prepared.warnings,
            requestMetadata: AIRequestMetadata(body: .object(prepared.body), headers: request.headers, url: httpRequest.url.absoluteString),
            responseMetadata: openAICompatibleResponseMetadata(from: raw, response: response.response, modelID: modelID)
        )
    }

    public func stream(_ request: LanguageModelRequest) -> AsyncThrowingStream<LanguageStreamPart, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let prepared = try preparedRequest(for: request, stream: true)
                    let body = prepared.body
                    let httpRequest = try config.request(path: "/responses", modelID: modelID, body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
                    let response = try await config.streamRequest(httpRequest)
                    guard (200..<300).contains(response.statusCode) else {
                        let buffered = try await bufferedHTTPResponse(from: response, request: httpRequest)
                        throw config.httpStatusError(buffered)
                    }
                    let responseHead = httpResponseHead(from: response, request: httpRequest)
                    continuation.yield(.streamStart(warnings: prepared.warnings))
                    continuation.yield(.requestMetadata(AIRequestMetadata(body: .object(body), headers: request.headers, url: httpRequest.url.absoluteString)))
                    let toolNameAliases = openAIResponsesProviderToolNameAliases(from: request.tools)
                    let functionToolNames = openAIResponsesFunctionToolNames(from: request.tools)
                    let shellProviderExecuted = openAIResponsesShellIsProviderExecuted(from: request.tools)
                    var toolCallBuffers = OpenAIResponsesStreamingToolCalls(
                        providerID: metadataProvider,
                        toolNameAliases: toolNameAliases,
                        functionToolNames: functionToolNames,
                        shellProviderExecuted: shellProviderExecuted
                    )
                    var providerMetadata: [String: JSONValue] = [:]
                    var streamResponseID: JSONValue?
                    var textItemPhases: [String: JSONValue] = [:]
                    var textItemAnnotations: [String: [JSONValue]] = [:]
                    var streamOutputLogprobs: [JSONValue] = []
                    var activeReasoning: [String: OpenAIResponsesActiveReasoning] = [:]
                    var activeOutputItemIDs: [Int: String] = [:]
                    var activeTextPartIDs: Set<String> = []
                    var textDeltaItemIDs: Set<String> = []
                    var activeReasoningPartIDs: Set<String> = []
                    func resolvedOutputItemID(_ itemID: String, outputIndex: Int?) -> String {
                        guard let outputIndex else { return itemID }
                        return activeOutputItemIDs[outputIndex] ?? itemID
                    }
                    var hasRefusal = false
                    var openResponsesHasToolCalls = false
                    var extensionState: [String: [String: JSONValue]] = [:]
                    var hasOutputStarted = false
                    var latestAcceptedRead: UInt64?
                    var acceptedGraceElapsed = false
                    var encounteredStreamError = false
                    var fallbackFinishReason: String? = "interrupted"
                    let isOpenAIBacked = isOpenAIBackedProvider(providerID, config: config)
                    var sourceCounter = 0
                    var hasWebSearchActionSources = false
                    var hasFileSearchResults = false
                    var retrievedFileIDs: Set<String> = []
                    var fallbackAnnotations: [JSONValue] = []
                    var activeTextItemID: String?
                    func flushFallbackSources() {
                        let annotations = fallbackAnnotations.filter {
                            !($0["type"]?.stringValue == "url_citation" && hasWebSearchActionSources)
                                && !($0["type"]?.stringValue == "file_citation" && hasFileSearchResults)
                        }
                        for source in openAIResponsesSources(fromAnnotations: annotations, providerID: metadataProvider, sourceCounter: &sourceCounter) {
                            continuation.yield(.source(source))
                        }
                        fallbackAnnotations = []
                    }
                    var pendingCompletedResponse: JSONValue?
                    var pendingCompletedResponseType: String?
                    var inputTransformations: JSONValue?
                    let openResponsesProviderOptionsName: String?
                    if case let .openResponses(providerOptionsName) = config.responsesRequestMode {
                        openResponsesProviderOptionsName = providerOptionsName
                    } else {
                        openResponsesProviderOptionsName = nil
                    }
                    // These APIs repeat every generated image in response.completed.
                    let maxEventSize = isOpenAIBacked || providerID == "xai.responses"
                        ? 512 * 1_024 * 1_024 : ServerSentEventParser.defaultMaxEventSize
                    for try await event in serverSentEvents(from: response, maxEventSize: maxEventSize) {
                        if event.data == "[DONE]" { break }
                        let now = DispatchTime.now().uptimeNanoseconds
                        if let latestAcceptedRead, now - latestAcceptedRead >= 50_000_000 {
                            acceptedGraceElapsed = true
                        }
                        if latestAcceptedRead != nil { latestAcceptedRead = now }
                        let raw: JSONValue
                        do {
                            raw = try decodeJSONBody(Data(event.data.utf8))
                        } catch {
                            acceptedGraceElapsed = true
                            encounteredStreamError = true
                            fallbackFinishReason = "error"
                            continuation.yield(.error(message: error.localizedDescription))
                            continue
                        }
                        if request.includeRawChunks {
                            continuation.yield(.raw(raw))
                        }
                        if let registry = config.openResponsesExtensions, let type = raw["type"]?.stringValue {
                            if let codec = registry.byEventType[type],
                               let decoded = codec.decodeEvent?(raw, &extensionState[codec.id, default: [:]]) {
                                for part in decoded { continuation.yield(part) }
                                continue
                            }
                            if type == "response.output_item.done", let item = raw["item"],
                               let parts = registry.decode(item, mode: .stream) {
                                for part in parts { continuation.yield(part.stream) }
                                continue
                            }
                        }
                        if openAIResponsesIsChatCompletionsStreamChunk(raw) {
                            fallbackFinishReason = "error"
                            continuation.yield(.error(message: openAIResponsesChatCompletionsMismatchMessage, rawValue: raw))
                            continue
                        }
                        if let validationMessage = openAIResponsesKnownStreamEventValidationMessage(raw) {
                            acceptedGraceElapsed = true
                            encounteredStreamError = true
                            fallbackFinishReason = "error"
                            continuation.yield(.error(message: validationMessage, rawValue: raw))
                            continue
                        }
                        if raw["type"]?.stringValue == "response.in_progress", latestAcceptedRead == nil {
                            // The release peeks for errors flushed with the
                            // acceptance frame. After an idle read of 50 ms,
                            // subsequent errors belong to the response stream.
                            latestAcceptedRead = now
                        }
                        if raw["type"]?.stringValue == "error" {
                            if isOpenAIBacked && !hasOutputStarted && !acceptedGraceElapsed {
                                throw openAIResponsesStreamAPIError(raw, providerID: providerID, responseHeaders: responseHead.headers)
                            }
                            encounteredStreamError = true
                            fallbackFinishReason = "error"
                            if let providerError = config.streamErrorParser != nil
                                ? config.streamErrorParser?(raw)
                                : isOpenAIBacked
                                    ? openAIProviderStreamError(from: raw)
                                    : openResponsesStreamProviderError(from: raw) {
                                continuation.yield(.providerError(providerError))
                            } else {
                                continuation.yield(.error(
                                    message: raw["message"]?.stringValue ?? raw["error"]?["message"]?.stringValue ?? "OpenAI Responses stream error.",
                                    rawValue: raw
                                ))
                            }
                            continue
                        }
                        let responsePayload = raw["response"] ?? raw
                        let eventType = raw["type"]?.stringValue
                        if isOpenAIBacked,
                           eventType == "response.completed" || eventType == "response.incomplete" || eventType == "response.failed" {
                            do {
                                inputTransformations = try openAIResponsesInputTransformations(from: responsePayload, providerID: metadataProvider)
                            } catch {
                                encounteredStreamError = true
                                fallbackFinishReason = "error"
                                continuation.yield(.error(message: error.localizedDescription, rawValue: raw))
                                continue
                            }
                        }
                        if eventType == "response.created" {
                            flushFallbackSources()
                            for textID in activeTextPartIDs.sorted() {
                                continuation.yield(.textEnd(id: textID, citations: openAIResponsesCitations(from: textItemAnnotations[textID] ?? [], providerID: metadataProvider)))
                            }
                            for reasoningID in activeReasoningPartIDs.sorted() {
                                continuation.yield(.reasoningEnd(id: reasoningID))
                            }
                            if let completedResponse = pendingCompletedResponse {
                                let completedWasFailed = pendingCompletedResponseType == "response.failed"
                                    || completedResponse["status"]?.stringValue == "failed"
                                let completedFinishReason = completedWasFailed
                                    ? completedResponse["incomplete_details"]?["reason"]?.stringValue == nil
                                        ? "error"
                                        : openResponsesStreamFinishReason(
                                            response: completedResponse,
                                            hasToolCalls: openResponsesHasToolCalls,
                                            mode: config.responsesRequestMode, hasRefusal: hasRefusal,
                                            terminalEventType: pendingCompletedResponseType
                                        )
                                    : encounteredStreamError
                                        ? "error"
                                        : openResponsesStreamFinishReason(
                                            response: completedResponse,
                                            hasToolCalls: openResponsesHasToolCalls,
                                            mode: config.responsesRequestMode, hasRefusal: hasRefusal,
                                            terminalEventType: pendingCompletedResponseType
                                        )
                                continuation.yield(.finishMetadata(
                                    reason: completedFinishReason,
                                    usage: tokenUsage(from: completedResponse),
                                    providerMetadata: openAIResponsesFinishProviderMetadata(
                                        providerMetadata,
                                        responseID: streamResponseID,
                                        streamOutputLogprobs: streamOutputLogprobs,
                                        inputTransformations: inputTransformations,
                                        providerID: metadataProvider
                                    )
                                ))
                            }
                            pendingCompletedResponse = nil
                            pendingCompletedResponseType = nil
                            inputTransformations = nil
                            providerMetadata = [:]
                            streamOutputLogprobs = []
                            textItemPhases = [:]
                            textItemAnnotations = [:]
                            activeReasoning = [:]
                            activeOutputItemIDs = [:]
                            activeTextPartIDs = []
                            textDeltaItemIDs = []
                            activeTextItemID = nil
                            hasWebSearchActionSources = false
                            hasFileSearchResults = false
                            retrievedFileIDs = []
                            activeReasoningPartIDs = []
                            toolCallBuffers = OpenAIResponsesStreamingToolCalls(
                                providerID: metadataProvider,
                                toolNameAliases: toolNameAliases,
                                functionToolNames: functionToolNames,
                                shellProviderExecuted: shellProviderExecuted
                            )
                            streamResponseID = responsePayload["id"]
                            openResponsesHasToolCalls = false
                            hasRefusal = false
                            hasOutputStarted = false
                            latestAcceptedRead = nil
                            acceptedGraceElapsed = false
                            fallbackFinishReason = "other"
                            continuation.yield(.responseMetadata(
                                openAIResponsesStreamResponseMetadata(from: responsePayload, response: responseHead, modelID: modelID)
                            ))
                        }
                        openAICompatibleMergeProviderMetadata(
                            try openAIResponsesProviderMetadata(
                                from: responsePayload,
                                providerID: metadataProvider,
                                includesInputTransformations: false
                            ),
                            into: &providerMetadata
                        )
                        if openAIResponsesStreamEventStartsOutput(raw) {
                            hasOutputStarted = true
                        }
                        if raw["type"]?.stringValue == "response.output_item.added",
                           let item = raw["item"],
                           item["type"]?.stringValue == "message",
                           let itemID = item["id"]?.stringValue {
                            if let outputIndex = raw["output_index"]?.intValue {
                                activeOutputItemIDs[outputIndex] = itemID
                            }
                            if let phase = item["phase"] {
                                textItemPhases[itemID] = phase
                            }
                            textItemAnnotations[itemID] = []
                            activeTextItemID = itemID
                            activeTextPartIDs.insert(itemID)
                            continuation.yield(.textStart(
                                id: itemID,
                                providerMetadata: openAIResponsesTextProviderMetadata(itemID: itemID, phase: item["phase"], providerID: metadataProvider)
                            ))
                        }
                        if raw["type"]?.stringValue == "response.output_item.added",
                           let item = raw["item"],
                           item["type"]?.stringValue == "reasoning",
                           let itemID = item["id"]?.stringValue {
                            if let outputIndex = raw["output_index"]?.intValue {
                                activeOutputItemIDs[outputIndex] = itemID
                            }
                            activeReasoning[itemID] = OpenAIResponsesActiveReasoning(
                                encryptedContent: item["encrypted_content"],
                                summaryParts: [0: .active]
                            )
                            let reasoningPartID = openResponsesProviderOptionsName == nil
                                ? "\(itemID):0"
                                : itemID
                            activeReasoningPartIDs.insert(reasoningPartID)
                            continuation.yield(.reasoningStart(
                                id: reasoningPartID,
                                providerMetadata: openAIResponsesReasoningProviderMetadata(
                                    itemID: itemID,
                                    encryptedContent: item["encrypted_content"],
                                    includeEncryptedContent: true,
                                    providerID: metadataProvider
                                )
                            ))
                        }
                        if openResponsesProviderOptionsName != nil,
                           let delta = raw["delta"]?.stringValue,
                           raw["type"]?.stringValue == "response.reasoning_text.delta" {
                            let eventItemID = raw["item_id"]?.stringValue ?? "reasoning-0"
                            let itemID = resolvedOutputItemID(
                                eventItemID,
                                outputIndex: raw["output_index"]?.intValue
                            )
                            if activeReasoningPartIDs.insert(itemID).inserted {
                                continuation.yield(.reasoningStart(id: itemID))
                            }
                            continuation.yield(.reasoningDeltaPart(id: itemID, delta: delta))
                        }
                        if ["response.refusal.delta", "response.refusal.done"].contains(raw["type"]?.stringValue ?? "") { hasRefusal = true }
                        if let delta = raw["delta"]?.stringValue ?? raw["output_text_delta"]?.stringValue,
                           openAIResponsesIsTextDelta(raw) {
                            let eventItemID = raw["item_id"]?.stringValue ?? "text-0"
                            let itemID = resolvedOutputItemID(
                                eventItemID,
                                outputIndex: raw["output_index"]?.intValue
                            )
                            textDeltaItemIDs.insert(itemID)
                            if activeTextPartIDs.insert(itemID).inserted {
                                continuation.yield(.textStart(
                                    id: itemID,
                                    providerMetadata: openAIResponsesTextProviderMetadata(
                                        itemID: itemID,
                                        phase: textItemPhases[itemID],
                                        providerID: metadataProvider
                                    )
                                ))
                            }
                            continuation.yield(.textDeltaPart(
                                id: itemID,
                                delta: delta,
                                providerMetadata: metadataProvider == "meta" ? [:] : openAIResponsesTextProviderMetadata(itemID: itemID, phase: textItemPhases[itemID], providerID: metadataProvider)
                            ))
                        }
                        if raw["type"]?.stringValue == "response.output_text.done",
                           let logprobs = raw["logprobs"], logprobs != .null, logprobs.arrayValue?.isEmpty != true {
                            streamOutputLogprobs.append(logprobs)
                        }
                        if let delta = raw["delta"]?.stringValue,
                           raw["type"]?.stringValue == "response.reasoning_summary_text.delta" {
                            let eventItemID = raw["item_id"]?.stringValue ?? "reasoning-0"
                            let summaryIndex = raw["summary_index"]?.intValue ?? 0
                            let itemID = resolvedOutputItemID(
                                eventItemID,
                                outputIndex: raw["output_index"]?.intValue
                            )
                            let reasoningPartID = openResponsesProviderOptionsName == nil
                                ? "\(itemID):\(summaryIndex)"
                                : itemID
                            if activeReasoningPartIDs.insert(reasoningPartID).inserted {
                                continuation.yield(.reasoningStart(
                                    id: reasoningPartID,
                                    providerMetadata: openAIResponsesReasoningProviderMetadata(
                                        itemID: itemID,
                                        providerID: metadataProvider
                                    )
                                ))
                            }
                            continuation.yield(.reasoningDeltaPart(
                                id: reasoningPartID,
                                delta: delta,
                                providerMetadata: openAIResponsesReasoningProviderMetadata(itemID: itemID, providerID: metadataProvider)
                            ))
                        }
                        if raw["type"]?.stringValue == "response.output_text.annotation.added",
                           let annotation = raw["annotation"],
                           let eventItemID = raw["item_id"]?.stringValue ?? activeTextItemID {
                            let itemID = resolvedOutputItemID(
                                eventItemID,
                                outputIndex: raw["output_index"]?.intValue
                            )
                            textItemAnnotations[itemID, default: []].append(annotation)
                            if ["url_citation", "file_citation"].contains(annotation["type"]?.stringValue ?? "") {
                                fallbackAnnotations.append(annotation)
                            } else {
                                for source in openAIResponsesSources(fromAnnotations: [annotation], providerID: metadataProvider, sourceCounter: &sourceCounter) {
                                    continuation.yield(.source(source))
                                }
                            }
                        }
                        if raw["type"]?.stringValue == "response.reasoning_summary_part.added",
                           let eventItemID = raw["item_id"]?.stringValue,
                           let summaryIndex = raw["summary_index"]?.intValue,
                           summaryIndex > 0 {
                            let itemID = resolvedOutputItemID(
                                eventItemID,
                                outputIndex: raw["output_index"]?.intValue
                            )
                            if openResponsesProviderOptionsName != nil {
                                continue
                            }
                            if var reasoning = activeReasoning[itemID] {
                                reasoning.summaryParts[summaryIndex] = .active
                                for canConcludeIndex in reasoning.summaryParts.keys.sorted()
                                    where reasoning.summaryParts[canConcludeIndex] == .canConclude {
                                    continuation.yield(.reasoningEnd(
                                        id: "\(itemID):\(canConcludeIndex)",
                                        providerMetadata: openAIResponsesReasoningProviderMetadata(itemID: itemID, providerID: metadataProvider)
                                    ))
                                    activeReasoningPartIDs.remove("\(itemID):\(canConcludeIndex)")
                                    reasoning.summaryParts[canConcludeIndex] = .concluded
                                }
                                activeReasoning[itemID] = reasoning
                                activeReasoningPartIDs.insert("\(itemID):\(summaryIndex)")
                                continuation.yield(.reasoningStart(
                                    id: "\(itemID):\(summaryIndex)",
                                    providerMetadata: openAIResponsesReasoningProviderMetadata(
                                        itemID: itemID,
                                        encryptedContent: reasoning.encryptedContent,
                                        includeEncryptedContent: true,
                                        providerID: metadataProvider
                                    )
                                ))
                            }
                        }
                        if raw["type"] == "response.output_item.done", let item = raw["item"] {
                            try OpenAIVideoReplay.validateResponse(item, provider: providerID)
                        }
                        for eventPart in toolCallBuffers.apply(event: raw) {
                            if case let .toolCall(toolCall) = eventPart,
                               !toolCall.providerExecuted,
                               toolCall.rawValue?["type"]?.stringValue != "local_shell_call" {
                                openResponsesHasToolCalls = true
                            }
                            continuation.yield(eventPart)
                        }
                        if raw["type"]?.stringValue == "response.output_item.done", let item = raw["item"] {
                            if item["type"] == "message", (item["content"]?.arrayValue ?? []).contains(where: { $0["type"] == "refusal" }) { hasRefusal = true }
                            if item["type"]?.stringValue == "web_search_call", item["action"]?["type"]?.stringValue == "search",
                               item["action"]?["sources"]?.arrayValue?.contains(where: { $0["type"]?.stringValue == "url" }) == true {
                                hasWebSearchActionSources = true
                            }
                            if item["type"]?.stringValue == "file_search_call", !(item["results"]?.arrayValue ?? []).isEmpty {
                                hasFileSearchResults = true
                            }
                            for source in openAIResponsesRetrievedSources(from: item, providerID: metadataProvider, sourceCounter: &sourceCounter, retrievedFileIDs: &retrievedFileIDs) {
                                continuation.yield(.source(source))
                            }
                        }
                        if raw["type"]?.stringValue == "response.output_item.done",
                           let item = raw["item"],
                           item["type"]?.stringValue == "message",
                           let eventItemID = item["id"]?.stringValue {
                            let outputIndex = raw["output_index"]?.intValue
                            let itemID = resolvedOutputItemID(eventItemID, outputIndex: outputIndex)
                            let phase = item["phase"] ?? textItemPhases[itemID]
                            if providerID == "xai.responses", !textDeltaItemIDs.contains(itemID) {
                                let parts = item["content"]?.arrayValue ?? []
                                let annotations = parts.flatMap { $0["annotations"]?.arrayValue ?? [] }
                                // Items delivered only at completion still carry their
                                // text and citation sources. Delta-streamed items have
                                // already emitted these through the incremental path.
                                fallbackAnnotations += annotations.filter { !fallbackAnnotations.contains($0) }
                                textItemAnnotations[itemID] = annotations
                                if activeTextPartIDs.insert(itemID).inserted {
                                    continuation.yield(.textStart(id: itemID))
                                }
                                for part in parts {
                                    if let text = part["text"]?.stringValue, !text.isEmpty {
                                        continuation.yield(.textDeltaPart(id: itemID, delta: text))
                                    }
                                }
                                textDeltaItemIDs.insert(itemID)
                            }
                            let annotations: [JSONValue]
                            if openResponsesProviderOptionsName != nil {
                                annotations = item["content"]?.arrayValue?.flatMap {
                                    openResponsesURLCitationAnnotations($0["annotations"])
                                } ?? []
                            } else {
                                annotations = textItemAnnotations[itemID] ?? []
                            }
                            continuation.yield(.textEnd(
                                id: itemID,
                                citations: openAIResponsesCitations(from: annotations, providerID: metadataProvider),
                                providerMetadata: openAIResponsesTextProviderMetadata(itemID: itemID, phase: phase, annotations: annotations, providerID: metadataProvider)
                            ))
                            activeTextPartIDs.remove(itemID)
                            textItemAnnotations[itemID] = nil
                            if activeTextItemID == itemID { activeTextItemID = nil }
                            if let outputIndex {
                                activeOutputItemIDs[outputIndex] = nil
                            }
                        }
                        if raw["type"]?.stringValue == "response.reasoning_summary_part.done",
                           let eventItemID = raw["item_id"]?.stringValue,
                           let summaryIndex = raw["summary_index"]?.intValue {
                            let itemID = resolvedOutputItemID(
                                eventItemID,
                                outputIndex: raw["output_index"]?.intValue
                            )
                            activeReasoning[itemID]?.summaryParts[summaryIndex] = .canConclude
                        }
                        if raw["type"]?.stringValue == "response.output_item.done",
                           let item = raw["item"],
                           item["type"]?.stringValue == "reasoning",
                           let eventItemID = item["id"]?.stringValue {
                            let outputIndex = raw["output_index"]?.intValue
                            let itemID = resolvedOutputItemID(eventItemID, outputIndex: outputIndex)
                            if let providerOptionsName = openResponsesProviderOptionsName {
                                continuation.yield(.reasoningEnd(
                                    id: itemID,
                                    providerMetadata: openResponsesReasoningProviderMetadata(
                                        item: item,
                                        providerOptionsName: providerOptionsName
                                    )
                                ))
                                activeReasoningPartIDs.remove(itemID)
                                activeReasoning[itemID] = nil
                            } else if let reasoning = activeReasoning[itemID] {
                                let summaryPartIndices = reasoning.summaryParts.keys.sorted().filter {
                                    reasoning.summaryParts[$0] == .active || reasoning.summaryParts[$0] == .canConclude
                                }
                                for summaryIndex in summaryPartIndices {
                                    continuation.yield(.reasoningEnd(
                                        id: "\(itemID):\(summaryIndex)",
                                        providerMetadata: openAIResponsesReasoningProviderMetadata(
                                            itemID: itemID,
                                            encryptedContent: item["encrypted_content"],
                                            includeEncryptedContent: true,
                                            providerID: metadataProvider
                                        )
                                    ))
                                    activeReasoningPartIDs.remove("\(itemID):\(summaryIndex)")
                                }
                                activeReasoning[itemID] = nil
                            }
                            if let outputIndex {
                                activeOutputItemIDs[outputIndex] = nil
                            }
                        }
                        if raw["type"]?.stringValue == "response.output_item.done",
                           let item = raw["item"],
                           item["type"]?.stringValue == "compaction",
                           let itemID = item["id"]?.stringValue {
                            continuation.yield(.custom(
                                .object(["kind": .string("openai.compaction")]),
                                providerMetadata: openAIResponsesCompactionProviderMetadata(
                                    itemID: itemID,
                                    encryptedContent: item["encrypted_content"],
                                    providerID: metadataProvider
                                )
                            ))
                        }
                        if raw["type"]?.stringValue == "response.completed" {
                            pendingCompletedResponse = raw["response"] ?? raw
                            pendingCompletedResponseType = "response.completed"
                        } else if raw["type"]?.stringValue == "response.incomplete" {
                            let response = raw["response"] ?? raw
                            pendingCompletedResponse = response
                            pendingCompletedResponseType = "response.incomplete"
                        } else if raw["type"]?.stringValue == "response.failed" {
                            let response = raw["response"] ?? raw
                            if isOpenAIBacked && !hasOutputStarted && !acceptedGraceElapsed {
                                throw openAIResponsesStreamAPIError(raw, providerID: providerID, responseHeaders: responseHead.headers)
                            }
                            if !encounteredStreamError {
                                encounteredStreamError = true
                                fallbackFinishReason = "error"
                                if let providerError = config.streamErrorParser != nil
                                    ? config.streamErrorParser?(raw)
                                    : isOpenAIBacked
                                        ? openAIProviderStreamError(from: raw)
                                        : openResponsesStreamProviderError(from: raw) {
                                    continuation.yield(.providerError(providerError))
                                } else {
                                    continuation.yield(.error(
                                        message: response["error"]?["message"]?.stringValue
                                            ?? raw["error"]?["message"]?.stringValue
                                            ?? "Responses stream failed.",
                                        rawValue: raw
                                    ))
                                }
                            }
                            pendingCompletedResponse = response
                            pendingCompletedResponseType = "response.failed"
                        }
                    }
                    flushFallbackSources()
                    for textID in activeTextPartIDs.sorted() {
                        continuation.yield(.textEnd(id: textID, citations: openAIResponsesCitations(from: textItemAnnotations[textID] ?? [], providerID: metadataProvider)))
                    }
                    for reasoningID in activeReasoningPartIDs.sorted() {
                        continuation.yield(.reasoningEnd(id: reasoningID))
                    }
                    for eventPart in toolCallBuffers.finishedParts() {
                        continuation.yield(eventPart)
                    }
                    if let response = pendingCompletedResponse {
                        let completedWasFailed = pendingCompletedResponseType == "response.failed"
                            || response["status"]?.stringValue == "failed"
                        let finishReason = completedWasFailed
                            ? response["incomplete_details"]?["reason"]?.stringValue == nil
                                ? "error"
                                : openResponsesStreamFinishReason(
                                    response: response,
                                    hasToolCalls: openResponsesHasToolCalls,
                                    mode: config.responsesRequestMode, hasRefusal: hasRefusal,
                                    terminalEventType: pendingCompletedResponseType
                                )
                            : encounteredStreamError
                                ? "error"
                                : openResponsesStreamFinishReason(
                                    response: response,
                                    hasToolCalls: openResponsesHasToolCalls,
                                    mode: config.responsesRequestMode, hasRefusal: hasRefusal,
                                    terminalEventType: pendingCompletedResponseType
                                )
                        let finishUsage = tokenUsage(from: response)
                        continuation.yield(.finishMetadata(
                            reason: finishReason,
                            usage: finishUsage,
                            providerMetadata: openAIResponsesFinishProviderMetadata(
                                providerMetadata,
                                responseID: streamResponseID,
                                streamOutputLogprobs: streamOutputLogprobs,
                                inputTransformations: inputTransformations,
                                providerID: metadataProvider
                            )
                        ))
                    } else {
                        continuation.yield(.finishMetadata(
                            reason: fallbackFinishReason,
                            usage: nil,
                            providerMetadata: openAIResponsesFinishProviderMetadata(
                                providerMetadata,
                                responseID: streamResponseID,
                                streamOutputLogprobs: streamOutputLogprobs,
                                inputTransformations: inputTransformations,
                                providerID: metadataProvider
                            )
                        ))
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { @Sendable _ in task.cancel() }
        }
    }

    /// Prepares the same non-streaming Responses payload used by `generate`.
    /// Durable batch adapters use this hook so request conversion, provider
    /// options, warnings, and request-body transforms stay on one code path.
    public func preparedBatchRequest(
        for request: LanguageModelRequest
    ) throws -> OpenAICompatibleResponsesPreparedRequest {
        try preparedRequest(for: request, stream: false)
    }

    private func preparedRequest(for request: LanguageModelRequest, stream: Bool) throws -> OpenAICompatibleResponsesPreparedRequest {
        switch config.responsesRequestMode {
        case .openAICompatible:
            return try openAICompatiblePreparedRequest(for: request, stream: stream)
        case let .openResponses(providerOptionsName):
            return try openResponsesPreparedRequest(for: request, stream: stream, providerOptionsName: providerOptionsName)
        }
    }

    private func openAICompatiblePreparedRequest(for request: LanguageModelRequest, stream: Bool) throws -> OpenAICompatibleResponsesPreparedRequest {
        if let prepareResponses = config.prepareResponses {
            return try prepareResponses(modelID, request, stream)
        }
        let extraBody: [String: JSONValue]
        if isOpenAIBackedProvider(providerID, config: config) {
            extraBody = openAIResponsesProviderOptions(providerOptions: request.providerOptions, extraBody: request.extraBody, providerID: metadataProvider, providerRoot: config.providerOptionsName ?? config.openAIBackedProviderRoot)
        } else {
            extraBody = request.extraBody
        }
        var options = openAIResponsesOptions(from: extraBody)
        let isEffectiveReasoningModel = openAIResponsesEffectiveReasoningModel(modelID: modelID, options: options)
        let isOpenAIBacked = isOpenAIBackedProvider(providerID, config: config)
        // Request-conversion controls from the upstream options schema; never wire fields.
        let systemMessageModeOption = (options.removeValue(forKey: "systemMessageMode")
            ?? options.removeValue(forKey: "system_message_mode"))?.stringValue
        let passThroughUnsupportedFiles = options.removeValue(forKey: "passThroughUnsupportedFiles")?.boolValue ?? false
        let includeWebSearchSources = options.removeValue(forKey: "includeWebSearchSources")?.boolValue ?? true
        var warnings = openResponsesWarnings(for: request)
        let requestTextFormat = try options.removeValue(forKey: "textFormat").map {
            try openAIResponsesNormalizedTextFormat($0, warnings: &warnings)
        }
        if isOpenAIBacked {
            try openAIResponsesValidatePromptCacheOptions(options["prompt_cache_options"], providerID: metadataProvider)
            warnings.append(contentsOf: openAIResponsesOpenAIBackedWarnings(options: options))
        }
        if options["reasoning"]?["effort"] == nil {
            let efforts = openAILanguageModelCapabilities(modelID).supportedReasoningEfforts ?? ["none", "minimal", "low", "medium", "high", "xhigh", "max"]
            let mapped = mapReasoningToProviderEffort(reasoning: request.reasoning, effortMap: Dictionary(uniqueKeysWithValues: efforts.map { ($0, $0) }), warnings: &warnings)
            openAIResponsesApplyTopLevelReasoning(mapped, isReasoningModel: isEffectiveReasoningModel, to: &options)
        }
        let reasoningEffortUpdateValue = options.removeValue(forKey: "reasoningEffortUpdate")
        let reasoningEffortUpdate: String?
        if let reasoningEffortUpdateValue {
            guard let value = reasoningEffortUpdateValue.stringValue,
                  ["none", "low", "medium", "high", "xhigh", "max"].contains(value) else {
                throw AIError.invalidArgument(
                    argument: "providerOptions.openai.reasoningEffortUpdate",
                    message: "reasoningEffortUpdate must be none, low, medium, high, xhigh, or max."
                )
            }
            reasoningEffortUpdate = value
        } else {
            reasoningEffortUpdate = nil
        }
        let capabilities = openAILanguageModelCapabilities(modelID)
        let video = try OpenAIVideoReplay(tools: request.tools, supported: capabilities.supportsVideoUnderstanding)
        if video.execution == "client" {
            guard options["previous_response_id"]?.stringValue == nil else {
                throw AIError.invalidArgument(argument: "previousResponseId", message: "Omit previousResponseId to use the default stateless client video loop.")
            }
            if options["store"] == nil, options["conversation"] == nil { options["store"] = false }
        }
        openAIResponsesFinalizeReasoningOptions(isReasoningModel: isEffectiveReasoningModel, options: &options, warnings: &warnings)
        if isOpenAIBacked {
            openAIResponsesApplyAutomaticOptions(
                to: &options,
                tools: request.tools,
                isReasoningModel: isEffectiveReasoningModel,
                supportsWebSearchSourcesInclude: config.supportsWebSearchSourcesInclude && includeWebSearchSources,
                supportsEncryptedReasoningWithPreviousResponseId: config.supportsEncryptedReasoningWithPreviousResponseId
            )
        }
        let store = options["store"]?.boolValue ?? true
        let hasConversation = options["conversation"] != nil
        let hasPreviousResponseID = options["previous_response_id"] != nil
        var processedApprovalIDs: Set<String> = []
        let toolNamespaces = openAIResponsesToolNamespaces(from: request.tools)
        let toolProviderOptionsName = config.providerOptionsName ?? config.openAIBackedProviderRoot ?? "openai"
        let preparedTools = try openAIResponsesTools(
            from: request.tools,
            supportsAsyncToolCalling: !isOpenAIBacked || openAILanguageModelCapabilities(modelID).supportsAsyncToolCalling,
            normalizeSchemas: isOpenAIBacked,
            providerOptionsName: toolProviderOptionsName,
            supportsVideoUnderstanding: capabilities.supportsVideoUnderstanding
        )
        warnings.append(contentsOf: preparedTools.warnings)
        let allowedTools = options["allowedTools"] ?? options["allowed_tools"]
        let allowedHistoryToolNames = allowedTools.map { option in
            let toolNames = option["toolNames"]?.arrayValue ?? option["tool_names"]?.arrayValue ?? []
            return Set(toolNames.compactMap(\.stringValue))
        }
        let additionalToolReplay = OpenAIResponsesAdditionalToolReplay(
            tools: request.tools,
            providerOptionsName: toolProviderOptionsName,
            normalizeSchemas: isOpenAIBacked,
            allowedToolNames: allowedHistoryToolNames
        )
        let providerDefinedToolNames = Set(request.tools.compactMap { name, schema -> String? in
            let object = schema.objectValue
            guard object?["type"]?.stringValue == "provider"
                    || object?["id"]?.stringValue?.hasPrefix("openai.") == true else {
                return nil
            }
            return object?["name"]?.stringValue ?? name
        })
        let shellToolNames = Set(request.tools.compactMap { name, schema -> String? in
            let object = schema.objectValue
            guard object?["id"]?.stringValue == "openai.shell" else { return nil }
            return object?["name"]?.stringValue ?? name
        })
        let computerToolNames = Set(request.tools.compactMap { name, schema -> String? in
            let object = schema.objectValue
            guard object?["id"]?.stringValue == "openai.computer" else { return nil }
            return object?["name"]?.stringValue ?? name
        })
        let declaredToolSearchToolName = request.tools.compactMap { name, schema -> String? in
            let object = schema.objectValue
            guard object?["id"]?.stringValue == "openai.tool_search" else { return nil }
            return object?["name"]?.stringValue ?? name
        }.first
        let declaresRegularToolSearchFunction = openAIResponsesFunctionToolNames(from: request.tools)
            .contains("tool_search")
        let toolSearchToolName = declaredToolSearchToolName
            ?? (declaresRegularToolSearchFunction ? nil : "tool_search")
        let useDeveloperRoleForSystem = isEffectiveReasoningModel
        let configurationUpdateUnsupportedReason: String?
        if !capabilities.supportsConfigurationUpdate {
            configurationUpdateUnsupportedReason = "Configuration updates are only supported by GPT-6 and later models"
        } else if options["reasoning"]?["mode"]?.stringValue == "pro"
            || options["context_management"] != nil
            || options["truncation"]?.stringValue == "auto" {
            configurationUpdateUnsupportedReason = "Configuration updates require standard reasoning mode without automatic compaction or automatic truncation"
        } else {
            configurationUpdateUnsupportedReason = nil
        }


        let compactionTrigger = (options.removeValue(forKey: "compactionTrigger")
            ?? options.removeValue(forKey: "compaction_trigger"))?.boolValue == true
        let preparedMessages = try openAIResponsesMessagesByCollapsingParallelToolResults(
            request.messages,
            providerID: metadataProvider,
            hasConversation: hasConversation,
            hasPreviousResponseID: hasPreviousResponseID,
            outputSchemaToolNames: preparedTools.outputSchemaToolNames,
            warnings: &warnings
        )
        let programmaticToolCallIDs = Set(preparedMessages.flatMap { message in
            message.content.compactMap { part -> String? in
                guard case let .toolCall(call) = part,
                      openAIResponsesCaller(from: call.providerMetadata)?["type"]?.stringValue == "program" else {
                    return nil
                }
                return call.id
            }
        })
        var input = try preparedMessages.flatMap {
            try openAIResponsesInputMessageJSON(
                $0,
                store: store,
                isReasoningModel: isEffectiveReasoningModel,
                hasConversation: hasConversation,
                hasPreviousResponseID: hasPreviousResponseID,
                processedApprovalIDs: &processedApprovalIDs,
                toolNamespaces: toolNamespaces,
                customToolNames: preparedTools.customToolNames,
                programmaticToolNames: preparedTools.programmaticToolNames,
                outputSchemaToolNames: preparedTools.outputSchemaToolNames,
                providerDefinedToolNames: providerDefinedToolNames,
                shellToolNames: shellToolNames,
                computerToolNames: computerToolNames,
                toolSearchToolName: toolSearchToolName,
                webSearchToolNames: Set(["web_search", "web_search_preview"] + request.tools.compactMap { name, tool in
                    ["openai.web_search", "openai.web_search_preview"].contains(tool["id"]?.stringValue ?? "")
                        ? tool["name"]?.stringValue ?? name : nil
                }),
                providerID: metadataProvider,
                wrapToolErrors: isOpenAIBacked,
                useDeveloperRoleForSystem: useDeveloperRoleForSystem,
                explicitMessageItemType: config.explicitMessageItemType,
                programmaticToolCallIDs: programmaticToolCallIDs,
                configurationUpdateUnsupportedReason: configurationUpdateUnsupportedReason,
                supportedConfigurationUpdateReasoningEfforts: capabilities.supportedReasoningEfforts,
                systemMessageMode: isOpenAIBacked ? systemMessageModeOption : nil,
                passThroughUnsupportedFiles: passThroughUnsupportedFiles || !isOpenAIBacked,
                modelID: modelID,
                video: isOpenAIBacked ? video : nil,
                additionalToolReplay: additionalToolReplay,
                warnings: &warnings
            )
        }
        if isOpenAIBacked, openaiModelCapabilities(openAIUnprefixedModelID(modelID))?.endpoints["responses"]?.capabilities["promptCache"]?["breakpoints"] == false {
            input = openAIWithoutPromptCacheBreakpoints(input, chat: false, warnings: &warnings)
        }
        additionalToolReplay.appendDroppedWarning(to: &warnings)
        if let reasoningEffortUpdate {
            let unsupportedReason = configurationUpdateUnsupportedReason ?? {
                guard let supportedEfforts = capabilities.supportedReasoningEfforts,
                      !supportedEfforts.contains(reasoningEffortUpdate) else {
                    return nil
                }
                return "\(modelID) only supports the following reasoning efforts: \(supportedEfforts.joined(separator: ", "))"
            }()
            if let unsupportedReason {
                warnings.append(AIWarning(
                    type: "unsupported",
                    feature: "reasoningEffortUpdate",
                    message: unsupportedReason
                ))
            } else {
                let firstEffort = input.first?["type"]?.stringValue == "configuration_update"
                    ? input.first?["reasoning"]?["effort"]?.stringValue
                    : nil
                if firstEffort != reasoningEffortUpdate {
                    input.insert(.object([
                        "type": .string("configuration_update"),
                        "reasoning": .object(["effort": .string(reasoningEffortUpdate)])
                    ]), at: 0)
                }
            }
        }
        if input.count > 1 {
            for index in 1..<input.count
            where input[index - 1]["type"]?.stringValue == "configuration_update"
                && input[index]["type"]?.stringValue == "configuration_update" {
                throw AIError.invalidArgument(
                    argument: "messages",
                    message: "Configuration updates cannot be consecutive. Set reasoningEffortUpdate and textFormatUpdate in the same empty system message, and omit request-level reasoningEffortUpdate when using message-level updates."
                )
            }
        }
        if compactionTrigger {
            input.append(.object(["type": .string("compaction_trigger")]))
        }
        var samplingOptions = options
        for item in input where item["type"]?.stringValue == "configuration_update" && item["reasoning"]?["effort"] != nil {
            var reasoning = samplingOptions["reasoning"]?.objectValue ?? [:]
            reasoning["effort"] = item["reasoning"]?["effort"]
            samplingOptions["reasoning"] = .object(reasoning)
        }
        let stripsReasoningModelSampling = openAIResponsesStripsSamplingSettings(
            modelID: modelID,
            isReasoningModel: isEffectiveReasoningModel,
            options: samplingOptions
        )
        // Upstream order: promptCacheRetention, temperature, topP, then logprobs.
        var gpt6Warnings: [AIWarning] = []
        openAIResponsesRemoveUnsupportedModelOptions(
            modelID: modelID,
            stripsReasoningModelSampling: stripsReasoningModelSampling,
            options: &options,
            warnings: &gpt6Warnings
        )
        warnings.append(contentsOf: gpt6Warnings.filter { $0.feature == "promptCacheRetention" })
        if stripsReasoningModelSampling {
            if request.temperature != nil {
                warnings.append(AIWarning(type: "unsupported", feature: "temperature", message: "temperature is not supported for reasoning models"))
            }
            if request.topP != nil {
                warnings.append(AIWarning(type: "unsupported", feature: "topP", message: "topP is not supported for reasoning models"))
            }
        }
        warnings.append(contentsOf: gpt6Warnings.filter { $0.feature != "promptCacheRetention" })
        if isOpenAIBacked,
           let serviceTierWarning = openAIServiceTierUnsupportedWarning(serviceTier: options["service_tier"], modelID: modelID) {
            warnings.append(serviceTierWarning)
            options.removeValue(forKey: "service_tier")
        }
        var body: [String: JSONValue] = [
            "model": .string(config.requestModelID ?? modelID),
            "input": .array(input)
        ]
        if stream { body["stream"] = true }
        if let temperature = request.temperature, !stripsReasoningModelSampling { body["temperature"] = .number(temperature) }
        if let topP = request.topP, !stripsReasoningModelSampling { body["top_p"] = .number(topP) }
        if let maxOutputTokens = request.maxOutputTokens { body["max_output_tokens"] = .number(Double(maxOutputTokens)) }
        body.merge(options) { _, new in new }
        if let textVerbosity = body.removeValue(forKey: "textVerbosity") {
            var text = body["text"]?.objectValue ?? [:]
            text["verbosity"] = textVerbosity
            body["text"] = .object(text)
        }
        let strictJsonSchema = body.removeValue(forKey: "strictJsonSchema")
        let normalizedResponseFormat: AIResponseFormat?
        if isOpenAIBacked, requestTextFormat == nil,
           case let .json(schema?, name, description) = request.responseFormat {
            let normalized = try normalizeOpenAIJSONSchema(schema)
            normalizedResponseFormat = .json(schema: normalized.schema, name: name, description: description)
            warnings.append(contentsOf: normalized.warnings)
        } else {
            normalizedResponseFormat = request.responseFormat
        }
        if let textFormat = requestTextFormat ?? openAIResponsesTextFormat(from: normalizedResponseFormat, strictJsonSchema: strictJsonSchema) {
            var text = body["text"]?.objectValue ?? [:]
            text["format"] = textFormat
            body["text"] = .object(text)
        }
        if !request.tools.isEmpty {
            body["tools"] = .array(preparedTools.tools)
            if let allowedTools {
                body["tool_choice"] = try openAIResponsesAllowedToolsChoice(
                    from: allowedTools,
                    tools: request.tools,
                    providerOptionsName: toolProviderOptionsName,
                    warnings: &warnings
                )
            } else if let toolChoice = openAIResponsesToolChoice(
                from: request.toolChoice ?? request.extraBody["toolChoice"],
                customToolNames: preparedTools.customToolNames,
                programmaticToolNames: preparedTools.programmaticToolNames
            ) {
                if toolChoice["type"]?.stringValue == "function",
                   let name = toolChoice["name"]?.stringValue,
                   let tool = request.tools[name] {
                    let openAIOptions = openAIResponsesRegisteredFunctionOptions(tool, providerOptionsName: toolProviderOptionsName)
                    if (openAIOptions?["omitFromRequestTools"] ?? openAIOptions?["omit_from_request_tools"])?.boolValue == true {
                        throw AIError.invalidArgument(
                            argument: "toolChoice",
                            message: "forcing tool \"\(name)\" omitted from the request tools array; use automatic tool choice for history-loaded tools"
                        )
                    }
                }
                body["tool_choice"] = toolChoice
            }
        }
        body.removeValue(forKey: "allowedTools")
        body.removeValue(forKey: "allowed_tools")
        return OpenAICompatibleResponsesPreparedRequest(body: config.transformRequestBody?(body) ?? body, warnings: warnings)
    }

    private func openResponsesPreparedRequest(for request: LanguageModelRequest, stream: Bool, providerOptionsName: String) throws -> OpenAICompatibleResponsesPreparedRequest {
        let customToolID = config.openResponsesCustomToolID ?? "open-responses.custom"
        let customToolNames = Set(request.tools.compactMap { name, schema -> String? in
            guard schema["type"]?.stringValue == "provider",
                  schema["id"]?.stringValue == customToolID else { return nil }
            return schema["name"]?.stringValue ?? name
        })

        let preparedInput = openResponsesInput(
            from: request.messages,
            providerID: providerID,
            providerOptionsName: providerOptionsName,
            strictResponseInput: config.strictResponseInput,
            customToolNames: customToolNames,
            omitReasoningText: providerOptionsName == "quiverai",
            extensions: config.openResponsesExtensions, tools: request.tools
        )
        let providerOptions = try openResponsesProviderOptions(providerOptions: request.providerOptions, providerOptionsName: providerOptionsName)
        var warnings = openResponsesWarnings(for: request, includePenaltyWarnings: false) + preparedInput.warnings
        var body: [String: JSONValue] = [
            "model": .string(config.requestModelID ?? modelID),
            "input": preparedInput.input
        ]
        if stream { body["stream"] = .bool(true) }
        if let instructions = preparedInput.instructions { body["instructions"] = .string(instructions) }
        if let maxOutputTokens = request.maxOutputTokens { body["max_output_tokens"] = .number(Double(maxOutputTokens)) }
        if providerOptionsName == "quiverai" && modelID == "arrow-2.5-telos" {
            for (feature, value) in [("temperature", request.temperature), ("topP", request.topP), ("presencePenalty", request.presencePenalty)] where value != nil {
                warnings.append(.init(type: "unsupported", feature: feature))
            }
        } else {
            if let temperature = request.temperature { body["temperature"] = .number(temperature) }
            if let topP = request.topP { body["top_p"] = .number(topP) }
            if let presencePenalty = request.presencePenalty { body["presence_penalty"] = .number(presencePenalty) }
        }
        if let frequencyPenalty = request.frequencyPenalty { body["frequency_penalty"] = .number(frequencyPenalty) }
        var reasoning: [String: JSONValue] = [:]
        if let providerReasoningEffort = providerOptions["reasoningEffort"] {
            reasoning["effort"] = providerReasoningEffort
        } else if isCustomReasoning(request.reasoning),
           let requestedReasoning = request.reasoning,
           let effort = mapReasoningToProviderEffort(
               reasoning: requestedReasoning,
               effortMap: providerOptionsName == "quiverai" ? ["low": "low", "medium": "medium", "high": "high", "xhigh": "xhigh"] : [
                   "none": "none",
                   "minimal": "low",
                   "low": "low",
                   "medium": "medium",
                   "high": "high",
                   "xhigh": "xhigh",
                   "max": "max"
               ],
               warnings: &warnings
           ) {
            reasoning["effort"] = .string(effort)
        }
        if let summary = providerOptions["reasoningSummary"] { reasoning["summary"] = summary }
        if !reasoning.isEmpty { body["reasoning"] = .object(reasoning) }
        var tools = openResponsesFunctionTools(from: request.tools, customToolID: customToolID)
        let choice = request.toolChoice ?? request.extraBody["toolChoice"]
        var selected = openResponsesToolChoice(from: choice, customToolNames: customToolNames)
        for (name, schema) in request.tools.sorted(by: { $0.key < $1.key }) where schema["type"] == "provider" {
            let toolID = schema["id"]?.stringValue ?? "unknown"
            if toolID == customToolID { continue }
            if let codec = config.openResponsesExtensions?.byProviderToolID[toolID], let wire = codec.wireTool {
                let args = schema["args"]?.objectValue ?? [:]
                let chosen = choice?["type"] == "tool" && choice?["toolName"]?.stringValue == name
                if chosen { selected = nil }
                guard var encoded = codec.encodeTool?(name, args) else {
                    warnings.append(AIWarning(type: "unsupported", feature: "provider-defined tool " + toolID))
                    continue
                }
                encoded["type"] = .string(wire)
                tools.append(.object(encoded))
                if chosen {
                    var value = codec.encodeToolChoice?(name, args) ?? [:]
                    value["type"] = .string(wire)
                    selected = .object(value)
                }
                continue
            }
            warnings.append(AIWarning(type: "unsupported", feature: "provider-defined tool \(toolID)"))
        }
        if !tools.isEmpty { body["tools"] = .array(tools) }
        body["tool_choice"] = selected
        if !config.supportsStructuredOutputs, request.responseFormat != nil {
            warnings.append(AIWarning(type: "unsupported", feature: "responseFormat", message: "This Open Responses endpoint does not support structured outputs."))
        } else if let textFormat = openResponsesTextFormat(from: request.responseFormat) {
            body["text"] = .object(["format": textFormat])
        }
        return OpenAICompatibleResponsesPreparedRequest(
            body: config.transformRequestBody?(body) ?? body,
            warnings: warnings
        )
    }

    private func openResponsesStreamProviderError(from raw: JSONValue) -> AIStreamProviderError? {
        guard case .openResponses = config.responsesRequestMode else { return nil }
        let error = raw["response"]?["error"] ?? raw["error"] ?? raw
        let message = error["message"]?.stringValue
            ?? raw["message"]?.stringValue
            ?? "Open Responses stream error."
        let metadata = config.getResponseErrorMetadata?(error)
        return AIStreamProviderError(
            message: message,
            type: raw["type"]?.stringValue,
            code: error["code"],
            statusCode: metadata?.statusCode,
            isRetryable: metadata?.isRetryable,
            data: raw
        )
    }
}

let openAIResponsesChatCompletionsMismatchMessage =
    "Received a Chat Completions stream while using the OpenAI Responses API. " +
    "The default OpenAI provider model uses the Responses API. If your custom baseURL targets a Chat Completions-compatible endpoint, use openai.chat('model-id') or createOpenAI(...).chat('model-id') instead. " +
    "You can also use @ai-sdk/openai-compatible for OpenAI-compatible providers."

func openAIResponsesIsChatCompletionsStreamChunk(_ raw: JSONValue) -> Bool {
    raw["choices"]?.arrayValue != nil && raw["type"]?.stringValue == nil
}

func openAIResponsesKnownStreamEventValidationMessage(_ raw: JSONValue) -> String? {
    guard let type = raw["type"]?.stringValue else { return nil }

    let isMissingOutputIndex = raw["output_index"]?.intValue == nil
    switch type {
    case "response.refusal.delta", "response.refusal.done":
        guard raw["item_id"]?.stringValue != nil, (type == "response.refusal.delta" ? raw["delta"] : raw["refusal"])?.stringValue != nil else { return "Known response chunk failed schema validation" }
    case "response.function_call_arguments.delta", "response.custom_tool_call_input.delta":
        guard raw["item_id"]?.stringValue != nil,
              !isMissingOutputIndex,
              raw["delta"]?.stringValue != nil else {
            return "Known response chunk failed schema validation"
        }
    case "response.function_call_arguments.done", "response.custom_tool_call_input.done":
        let completedInput = type == "response.function_call_arguments.done"
            ? raw["arguments"]?.stringValue
            : raw["input"]?.stringValue
        guard raw["item_id"]?.stringValue != nil,
              !isMissingOutputIndex,
              completedInput != nil else {
            return "Known response chunk failed schema validation"
        }
    case "response.output_item.added", "response.output_item.done":
        guard let itemType = raw["item"]?["type"]?.stringValue else {
            return "Known response chunk failed schema validation"
        }
        // Upstream deliberately treats unmodelled future item types as unknown
        // events. Only validate the modeled function-call shape here.
        guard itemType != "function_call" || (
            !isMissingOutputIndex
                && raw["item"]?["id"]?.stringValue != nil
                && raw["item"]?["call_id"]?.stringValue != nil
                && raw["item"]?["name"]?.stringValue != nil
                && raw["item"]?["arguments"]?.stringValue != nil
        ) else {
            return "Known response chunk failed schema validation"
        }
    default:
        break
    }
    return nil
}
