import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAIOpenAI

public struct MetaResponsesLanguageModel: LanguageModel {
    public let modelID: String
    public let providerID = "meta.responses"
    public let specificationVersion = "v4"
    private let model: OpenAICompatibleResponsesModel
    public var supportedURLs: [String: [AISupportedURLPattern]] { model.supportedURLs }
    public var telemetryRedactor: AITelemetryRedactor? { model.telemetryRedactor }

    init(modelID: String, settings: MetaProviderSettings) {
        self.modelID = modelID
        let client = settings.client("meta.responses")
        var config = OpenAIModelConfiguration(http: client, baseURL: settings.baseURL, openAIBackedProviderRoot: "meta")
        config.providerOptionsName = "meta"
        config.supportsEncryptedReasoningWithPreviousResponseId = false
        config.errorHandler = { metaError($0, provider: "meta.responses") }
        model = OpenAICompatibleResponsesModel(modelID: modelID, config: config)
    }

    public func generate(_ request: LanguageModelRequest) async throws -> TextGenerationResult {
        let prepared = prepare(request)
        var result = try await model.generate(prepared.request)
        result.warnings = prepared.warnings + result.warnings
        return result
    }

    public func stream(_ request: LanguageModelRequest) -> AsyncThrowingStream<LanguageStreamPart, Error> {
        let prepared = prepare(request)
        let stream = model.stream(prepared.request)
        guard !prepared.warnings.isEmpty else { return stream }
        return AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    for try await event in stream {
                        if case let .streamStart(warnings) = event {
                            continuation.yield(.streamStart(warnings: prepared.warnings + warnings))
                        } else {
                            continuation.yield(event)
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

    func prepare(_ input: LanguageModelRequest) -> (request: LanguageModelRequest, warnings: [AIWarning]) {
        var request = input
        var warnings: [AIWarning] = []
        let namespace = input.providerOptions["meta"]?.objectValue == nil && input.providerOptions["openai"]?.objectValue != nil
            ? "openai" : "meta"
        var options = input.providerOptions[namespace]?.objectValue ?? [:]
        if options["forceReasoning"] == nil || options["forceReasoning"] == .null { options["forceReasoning"] = true }
        if options["forceReasoning"] == true {
            if options["reasoningEffort"] == "none" {
                options["reasoningEffort"] = "minimal"
                warnings.append(.init(type: "compatibility", feature: "reasoningEffort",
                    message: #"reasoningEffort "none" is not supported by Meta models. mapped to effort "minimal"."#))
            } else if options["reasoningEffort"] == nil || options["reasoningEffort"] == .null {
                let efforts = metaReasoningEfforts(modelID)
                request.reasoning = mapReasoningToProviderEffort(
                    reasoning: input.reasoning, effortMap: Dictionary(uniqueKeysWithValues: efforts.map { ($0, $0) }),
                    warnings: &warnings
                ) ?? input.reasoning
            }
            if options["reasoningSummary"] == nil { options["reasoningSummary"] = "detailed" }
        }
        let continuing = options["previousResponseId"]?.stringValue != nil
        if options["store"] == nil && !continuing { options["store"] = false }
        request.providerOptions[namespace] = .object(options)
        request.messages = input.messages.map(prepareMessage)
        if options["store"] == true && !continuing && request.messages.contains(where: hasStoredAssistantItems) {
            warnings.append(.init(type: "other", message:
                "store: true sends earlier assistant text and reasoning as item references, which the Meta API does not resolve, so the model does not see them. " +
                "Leave store at its default of false, or continue from the stored response with previousResponseId."))
        }
        return (request, warnings)
    }

    private func hasStoredAssistantItems(_ message: AIMessage) -> Bool {
        message.role == .assistant && message.content.contains { part in
            switch part {
            case .text, .reasoning: return part.providerMetadata["meta"]?["itemId"]?.stringValue != nil
            default: return false
            }
        }
    }

    private func prepareMessage(_ message: AIMessage) -> AIMessage {
        guard message.role == .assistant else { return message }
        let lastTool = message.content.lastIndex { if case .toolCall = $0 { return true }; return false }
        let reasoningIDs = Set(message.content.compactMap { part -> String? in
            guard case let .reasoning(_, metadata) = part, metadata["meta"] == nil,
                  metadata["openai"]?["reasoningEncryptedContent"]?.stringValue?.hasPrefix("Q-PaDg") == true else { return nil }
            return metadata["openai"]?["itemId"]?.stringValue
        })
        var result = message
        result.content = message.content.enumerated().map { index, part in
            switch part {
            case let .text(text, metadata) where metadata["meta"]?["phase"] == nil:
                let phase = metadata["meta"] == nil ? metadata["openai"]?["phase"]?.stringValue : nil
                let recorded = phase == "commentary" || phase == "final_answer"
                guard recorded || index < (lastTool ?? 0) else { return part }
                var options = metadata["meta"]?.objectValue ?? [:]
                options["phase"] = recorded ? .string(phase ?? "commentary") : "commentary"
                var updated = metadata
                updated["meta"] = .object(options)
                return .text(text, providerMetadata: updated)
            case let .reasoning(text, metadata) where metadata["meta"] == nil:
                let legacy = metadata["openai"]
                let encrypted = legacy?["reasoningEncryptedContent"]?.stringValue
                let id = legacy?["itemId"]?.stringValue
                var updated = metadata
                if let encrypted, encrypted.hasPrefix("Q-PaDg") {
                    updated["meta"] = .object(["itemId": id.map(JSONValue.string), "reasoningEncryptedContent": .string(encrypted)])
                } else if encrypted == nil, let id, reasoningIDs.contains(id) {
                    updated["meta"] = ["itemId": .string(id)]
                } else {
                    return part
                }
                return .reasoning(text, providerMetadata: updated)
            default: return part
            }
        }
        return result
    }
}
