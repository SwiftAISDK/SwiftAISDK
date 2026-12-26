import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
@_spi(Vertex) import SwiftAIGoogle


public final class GoogleVertexLanguageModel: LanguageModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    public var telemetryRedactor: AITelemetryRedactor? { googleRedactInteractionsTelemetry }
    private let config: GoogleVertexConfig

    /// Vertex reads HTTP(S) and Cloud Storage URLs directly (upstream `supportedUrls`).
    public var supportedURLs: [String: [AISupportedURLPattern]] {
        ["*": [
            AISupportedURLPattern { $0.range(of: #"^https?://"#, options: .regularExpression) != nil },
            AISupportedURLPattern { $0.hasPrefix("gs://") }
        ]]
    }

    init(modelID: String, config: GoogleVertexConfig) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func generate(_ request: LanguageModelRequest) async throws -> TextGenerationResult {
        let resolvedRequest = try await googleVertexRequestByDownloadingToolResultFiles(
            request,
            modelID: modelID,
            transport: config.transport,
            maxBytes: config.toolResultDownloadsMaxBytes
        )
        let jsonResponse = googlePrepareJSONResponseToolRequest(resolvedRequest, modelID: modelID)
        let prepared = try googleGenerateContentBody(jsonResponse.request, modelID: modelID, providerID: providerID)
        let path = "/\(googleModelPath(modelID)):generateContent"
        let response = try await googleGenerateContentWithContinuation(body: prepared.body, abortSignal: request.abortSignal) { body in
            try await config.sendJSONResponse(path: path, body: body, headers: request.headers.mergingHeaders(prepared.headers), abortSignal: request.abortSignal)
        }
        let result = try response.result(providerID: providerID, modelID: modelID, prepared: prepared, jsonResponseToolName: jsonResponse.name, requestMetadata: .init(body: prepared.body, headers: request.headers, url: config.baseURL + path))
        return googleProviderMetadata(result, namespaces: googleVertexProviderMetadataNamespaces)
    }

    public func stream(_ request: LanguageModelRequest) -> AsyncThrowingStream<LanguageStreamPart, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let resolvedRequest = try await googleVertexRequestByDownloadingToolResultFiles(
                        request,
                        modelID: modelID,
                        transport: config.transport,
                        maxBytes: config.toolResultDownloadsMaxBytes
                    )
                    let jsonResponse = googlePrepareJSONResponseToolRequest(resolvedRequest, modelID: modelID)
                    let prepared = try googleGenerateContentBody(jsonResponse.request, modelID: modelID, providerID: providerID, isStreaming: true)
                    try await googleStreamWithContinuation(
                        body: prepared.body,
                        request: request,
                        modelID: modelID,
                        providerID: providerID,
                        prepared: prepared,
                        jsonResponseToolName: jsonResponse.name,
                        continuation: continuation,
                        // Gemini metadata is written under `googleVertex` and `vertex`, like upstream.
                        transformPart: { googleProviderMetadata($0, namespaces: googleVertexProviderMetadataNamespaces) }
                    ) { body in
                        let httpRequest = try await config.request(
                            path: "/\(googleModelPath(modelID)):streamGenerateContent?alt=sse",
                            body: body,
                            headers: request.headers.mergingHeaders(prepared.headers),
                            abortSignal: request.abortSignal
                        )
                        return (httpRequest, try await config.streamRequest(httpRequest))
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { @Sendable _ in task.cancel() }
        }
    }
}

func googleVertexRequestByDownloadingToolResultFiles(
    _ request: LanguageModelRequest,
    modelID: String,
    transport: any AITransport,
    maxBytes: Int
) async throws -> LanguageModelRequest {
    var resolvedRequest = request
    var resolvedMessages: [AIMessage] = []
    resolvedMessages.reserveCapacity(request.messages.count)

    for message in request.messages {
        guard message.role == .assistant || message.role == .tool else {
            resolvedMessages.append(message)
            continue
        }

        var resolvedContent: [AIContentPart] = []
        resolvedContent.reserveCapacity(message.content.count)
        for part in message.content {
            guard case var .toolResult(result) = part else {
                resolvedContent.append(part)
                continue
            }

            if let modelOutput = result.modelOutput {
                result.modelOutput = try await googleVertexDownloadedToolResultOutput(
                    modelOutput,
                    supportsGoogleCloudStorageURLs: googleSupportsFunctionResponseParts(modelID),
                    transport: transport,
                    abortSignal: request.abortSignal,
                    maxBytes: maxBytes
                )
            } else {
                result.result = try await googleVertexDownloadedToolResultOutput(
                    result.result,
                    supportsGoogleCloudStorageURLs: googleSupportsFunctionResponseParts(modelID),
                    transport: transport,
                    abortSignal: request.abortSignal,
                    maxBytes: maxBytes
                )
            }
            resolvedContent.append(.toolResult(result))
        }

        var resolvedMessage = message
        resolvedMessage.content = resolvedContent
        resolvedMessages.append(resolvedMessage)
    }

    resolvedRequest.messages = resolvedMessages
    return resolvedRequest
}

func googleVertexDownloadedToolResultOutput(
    _ output: JSONValue,
    supportsGoogleCloudStorageURLs: Bool = false,
    transport: any AITransport,
    abortSignal: AIAbortSignal?,
    maxBytes: Int
) async throws -> JSONValue {
    guard output["type"]?.stringValue == "content",
          let content = output["value"]?.arrayValue else {
        return output
    }

    var resolvedContent: [JSONValue] = []
    resolvedContent.reserveCapacity(content.count)
    for part in content {
        guard part["type"]?.stringValue == "file",
              part["data"]?["type"]?.stringValue == "url",
              let url = part["data"]?["url"]?.stringValue else {
            resolvedContent.append(part)
            continue
        }
        if supportsGoogleCloudStorageURLs,
           url.hasPrefix("gs://"),
           let mediaType = part["mediaType"]?.stringValue,
           googleVertexSupportsCloudStorageToolResultMediaType(mediaType) {
            resolvedContent.append(part)
            continue
        }

        let response = try await downloadURL(
            url,
            transport: transport,
            abortSignal: abortSignal,
            maxBytes: maxBytes
        )
        guard (200..<300).contains(response.statusCode) else {
            throw apiCallError(provider: "google.vertex", response: response)
        }
        guard response.body.count <= maxBytes else {
            throw AIDownloadError(
                url: url,
                message: "Download of \(url) exceeded maximum size of \(maxBytes) bytes."
            )
        }

        let declaredMediaType = part["mediaType"]?.stringValue ?? "application/octet-stream"
        let responseMediaType = response.headerValue("content-type")?
            .split(separator: ";", maxSplits: 1)
            .first
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .flatMap { $0.isEmpty ? nil : $0 }
        let mediaType = detectMediaType(data: response.body, topLevelType: "image")
            ?? (!isFullMediaType(declaredMediaType) ? responseMediaType : nil)
            ?? declaredMediaType

        var resolvedPart = part.objectValue ?? [:]
        resolvedPart["data"] = .object([
            "type": .string("data"),
            "data": .string(response.body.base64EncodedString())
        ])
        resolvedPart["mediaType"] = .string(mediaType)
        resolvedContent.append(.object(resolvedPart))
    }

    var resolvedOutput = output.objectValue ?? [:]
    resolvedOutput["value"] = .array(resolvedContent)
    return .object(resolvedOutput)
}

public final class GoogleVertexEmbeddingModel: EmbeddingModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    public var maxEmbeddingsPerCall: Int? { googleVertexUsesEmbedContentEndpoint(modelID) ? 1 : 250 }
    public var providerOptionsTransformer: AIEmbeddingProviderOptionsTransformer? {
        { context in
            var options = context.providerOptions
            for namespace in googleVertexEmbeddingNamespaces {
                guard var fields = options[namespace]?.objectValue, let content = fields["content"]?.arrayValue else { continue }
                try validateVertexEmbeddingContentCount(content, values: context.values, namespace: namespace)
                guard context.startIndex >= 0, context.endIndex >= context.startIndex, context.endIndex <= content.count else {
                    throw AIError.invalidArgument(argument: "providerOptions.\(namespace).content", message: "The automatic embedding batch range is outside the content array.")
                }
                fields["content"] = .array(Array(content[context.startIndex..<context.endIndex]))
                options[namespace] = .object(fields)
            }
            return options
        }
    }
    private let config: GoogleVertexConfig

    init(modelID: String, config: GoogleVertexConfig) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func embed(_ request: EmbeddingRequest) async throws -> EmbeddingResult {
        let embeddingLimit = maxEmbeddingsPerCall ?? 1
        guard request.values.count <= embeddingLimit else {
            throw AITooManyEmbeddingValuesForCallError(
                provider: providerID,
                modelID: modelID,
                maxEmbeddingsPerCall: embeddingLimit,
                values: request.values
            )
        }
        let options = googleVertexEmbeddingProviderOptions(from: request)
        let namespace = googleVertexEmbeddingNamespaces.first { request.providerOptions[$0]?.objectValue != nil } ?? "googleVertex"
        let content = try vertexEmbeddingContent(options["content"], values: request.values, namespace: namespace)
        var parameters: [String: JSONValue] = [:]
        if let dimensions = request.dimensions {
            parameters["outputDimensionality"] = .number(Double(dimensions))
        }
        if let outputDimensionality = options["outputDimensionality"] {
            parameters["outputDimensionality"] = outputDimensionality
        }
        if let autoTruncate = options["autoTruncate"] {
            parameters["autoTruncate"] = autoTruncate
        }
        let taskType = options["taskType"]
        let title = options["title"]
        if googleVertexUsesEmbedContentEndpoint(modelID) {
            var embedContentConfig = parameters
            if let taskType { embedContentConfig["taskType"] = taskType }
            if let title { embedContentConfig["title"] = title }
            let body: [String: JSONValue] = [
                "content": .object([
                    "parts": .array(googleEmbeddingParts(text: request.values.first ?? "", content: content?.first))
                ]),
                "embedContentConfig": .object(embedContentConfig)
            ]
            let response = try await config.sendJSONResponse(path: "/models/\(modelID):embedContent", body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
            let raw = response.json
            guard let embedding = raw["embedding"]?["values"]?.arrayValue?.compactMap(\.doubleValue), !embedding.isEmpty else {
                throw AIError.invalidResponse(provider: providerID, message: "No embedding returned from Vertex embedContent response.")
            }
            return EmbeddingResult(
                embeddings: [embedding],
                usage: raw["usageMetadata"]?["promptTokenCount"]?.intValue.map { TokenUsage(inputTokens: $0, totalTokens: $0, rawValue: raw["usageMetadata"]) },
                rawValue: raw,
                providerMetadata: raw["usageMetadata"].flatMap { $0 == .null ? nil : $0 }.map { ["googleVertex": ["usageMetadata": $0], "vertex": ["usageMetadata": $0]] } ?? [:],
                requestMetadata: AIRequestMetadata(body: .object(body), headers: request.headers),
                responseMetadata: aiResponseMetadata(from: raw, response: response.response, modelID: modelID)
            )
        }
        var body: [String: JSONValue] = [
            "instances": .array(request.values.map { value in
                var instance: [String: JSONValue] = ["content": .string(value)]
                if let taskType { instance["task_type"] = taskType }
                if let title { instance["title"] = title }
                return .object(instance)
            })
        ]
        if !parameters.isEmpty { body["parameters"] = .object(parameters) }
        body.merge(request.extraBody) { _, new in new }
        let response = try await config.sendJSONResponse(path: "/models/\(modelID):predict", body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
        let raw = response.json
        let embeddings = raw["predictions"]?.arrayValue?.compactMap { prediction in
            prediction["embeddings"]?["values"]?.arrayValue?.compactMap(\.doubleValue)
        } ?? []
        let totalTokens = raw["predictions"]?.arrayValue?.reduce(0) { partial, prediction in
            partial + (prediction["embeddings"]?["statistics"]?["token_count"]?.intValue ?? 0)
        }
        return EmbeddingResult(
            embeddings: embeddings,
            usage: totalTokens.map { TokenUsage(totalTokens: $0) },
            rawValue: raw,
            warnings: content == nil ? [] : [.init(type: "unsupported", feature: "content", message: "Multimodal content is only supported by embedding models that use the embedContent endpoint, such as gemini-embedding-2.")],
            requestMetadata: AIRequestMetadata(body: .object(body), headers: request.headers),
            responseMetadata: aiResponseMetadata(from: raw, response: response.response, modelID: modelID)
        )
    }
}

private let googleVertexEmbeddingNamespaces = ["googleVertex", "vertex", "google"]

private func validateVertexEmbeddingContentCount(_ content: [JSONValue], values: [String], namespace: String) throws {
    guard content.count == values.count else {
        throw AIError.invalidArgument(argument: "providerOptions.\(namespace).content",
            message: "The number of multimodal content entries (\(content.count)) must match the number of values (\(values.count)).")
    }
}

private func vertexEmbeddingContent(_ content: JSONValue?, values: [String], namespace: String) throws -> [JSONValue]? {
    guard let content else { return nil }
    let invalid = AIError.invalidArgument(argument: "providerOptions.\(namespace).content", message: "Expected per-value nonempty arrays of text, inlineData or fileData parts, or null for text-only values.")
    guard let entries = content.arrayValue else { throw invalid }
    try validateVertexEmbeddingContentCount(entries, values: values, namespace: namespace)
    return try entries.map { entry in
        if entry == .null { return .null }
        guard let parts = entry.arrayValue, !parts.isEmpty else { throw invalid }
        return .array(try parts.map { part in
            if let text = part["text"]?.stringValue { return ["text": .string(text)] }
            for (kind, field) in [("inlineData", "data"), ("fileData", "fileUri")] {
                if let mediaType = part[kind]?["mimeType"]?.stringValue, let value = part[kind]?[field]?.stringValue {
                    return .object([kind: .object(["mimeType": .string(mediaType), field: .string(value)])])
                }
            }
            throw invalid
        })
    }
}

public final class GoogleVertexTranscriptionModel: TranscriptionModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    private let config: GoogleVertexConfig

    init(modelID: String, config: GoogleVertexConfig) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func transcribe(_ request: AudioTranscriptionRequest) async throws -> TranscriptionResult {
        let options = try googleVertexTranscriptionProviderOptions(from: request)
        guard let project = config.project, !project.isEmpty else {
            throw AIError.invalidURL("Google Vertex transcription requires project in settings or GOOGLE_VERTEX_PROJECT.")
        }
        let region = options["region"]?.stringValue ?? config.location ?? "global"
        let languageCodes = options["languageCodes"]?.arrayValue?.compactMap(\.stringValue)
            ?? request.language.map { [$0] }
            ?? ["auto"]
        var features: [String: JSONValue] = [
            "enableWordTimeOffsets": options["enableWordTimeOffsets"] ?? .bool(true),
            "enableAutomaticPunctuation": options["enableAutomaticPunctuation"] ?? .bool(true)
        ]
        features.merge(request.extraBody["features"]?.objectValue ?? [:]) { _, new in new }
        var configBody: [String: JSONValue] = [
            "model": .string(modelID),
            "languageCodes": .array(languageCodes.map(JSONValue.string)),
            "autoDecodingConfig": .object([:]),
            "features": .object(features)
        ]
        if let explicitConfig = request.extraBody["config"]?.objectValue {
            configBody.merge(explicitConfig) { _, new in new }
        }
        var body: [String: JSONValue] = [
            "config": .object(configBody),
            "content": .string(request.audio.base64EncodedString())
        ]
        body.merge(request.extraBody.filter { key, _ in
            !["config", "features", "region", "languageCodes", "enableAutomaticPunctuation", "enableWordTimeOffsets"].contains(key)
        }) { _, new in new }

        let host = region == "global" ? "speech.googleapis.com" : "\(region)-speech.googleapis.com"
        let url = "https://\(host)/v2/projects/\(project)/locations/\(region)/recognizers/_:recognize"
        let response = try await config.sendJSONResponse(url: url, body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
        let raw = response.json
        let results = raw["results"]?.arrayValue ?? []
        let text = results.compactMap { result in
            result["alternatives"]?[0]?["transcript"]?.stringValue
        }.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        let segments = googleVertexTranscriptionSegments(from: results)
        return TranscriptionResult(
            text: text,
            rawValue: raw,
            segments: segments,
            language: googleVertexISO639Language(from: results.first?["languageCode"]?.stringValue),
            durationInSeconds: googleVertexDurationSeconds(raw["metadata"]?["totalBilledDuration"]?.stringValue),
            requestMetadata: AIRequestMetadata(body: .object(body), headers: request.headers),
            responseMetadata: aiResponseMetadata(from: raw, response: response.response, modelID: modelID)
        )
    }
}

public final class GoogleVertexSpeechModel: SpeechModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    private let config: GoogleVertexConfig

    init(modelID: String, config: GoogleVertexConfig) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func speak(_ request: SpeechRequest) async throws -> SpeechResult {
        let prepared = try googlePrepareSpeechRequest(
            request,
            modelID: modelID,
            options: googleVertexSpeechProviderOptions(from: request)
        )
        let response = try await config.sendJSONResponse(
            path: "/models/\(modelID):generateContent",
            body: prepared.body,
            headers: request.headers,
            abortSignal: request.abortSignal
        )
        let raw = response.json
        let inlineData = googleVertexSpeechInlineData(from: raw)
        let mimeType = inlineData.mimeType
        let sampleRate = googleVertexSpeechSampleRate(from: mimeType) ?? 24_000
        let bytes = inlineData.data.flatMap { Data(base64Encoded: $0) } ?? Data()
        let shouldWrapPCM = prepared.outputFormat == "AUDIO_WAV"
            && googleSpeechMimeTypeIsPCM(mimeType, usesStructuredSpeech: prepared.usesStructuredSpeech)
            && !bytes.isEmpty
        let audio = shouldWrapPCM ? googleVertexSpeechWAVData(fromPCM: bytes, sampleRate: sampleRate) : bytes
        var warnings = prepared.warnings
        if prepared.outputFormat == "AUDIO_L16", !prepared.usesStructuredSpeech, !bytes.isEmpty {
            warnings.append(AIWarning(
                type: "unsupported",
                feature: "outputFormat",
                message: "Returning raw PCM audio (signed 16-bit little-endian, mono, \(sampleRate) Hz). These bytes have no container header and are not directly playable."
            ))
        }

        return SpeechResult(
            audio: audio,
            contentType: googleSpeechContentType(
                mimeType: mimeType,
                outputFormat: prepared.outputFormat,
                wrappedPCMAsWAV: shouldWrapPCM
            ),
            warnings: warnings,
            providerMetadata: ["googleVertex": .object([
                "sampleRate": .number(Double(sampleRate)),
                "mimeType": mimeType.map(JSONValue.string) ?? .null
            ])],
            requestMetadata: AIRequestMetadata(body: prepared.body, headers: request.headers),
            responseMetadata: aiResponseMetadata(from: raw, response: response.response, modelID: modelID),
            usage: raw["usageMetadata"]?.objectValue
        )
    }
}

public final class GoogleVertexInteractionsLanguageModel: LanguageModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    public var telemetryRedactor: AITelemetryRedactor? { googleRedactInteractionsTelemetry }
    public var supportedURLs: [String: [AISupportedURLPattern]] { googleInteractionsSupportedURLs() }
    private let agent: String?
    private let config: GoogleVertexConfig

    init(modelID: String, agent: String?, config: GoogleVertexConfig) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.agent = agent
        self.config = config
    }

    public func generate(_ request: LanguageModelRequest) async throws -> TextGenerationResult {
        let prepared = try googleInteractionsPreparedCall(for: request, modelID: modelID, agent: agent, stream: false)
        let body = JSONValue.object(prepared.body)
        let httpRequest = try await config.request(
            path: "/interactions",
            body: body,
            headers: googleInteractionsHeaders(request.headers),
            abortSignal: request.abortSignal
        )
        let response = try await config.transport.send(httpRequest)
        guard (200..<300).contains(response.statusCode) else {
            throw interactionsHTTPError(response, request: httpRequest, body: body)
        }
        let raw = try response.jsonValue()
        let final = try await resolvedInteraction(raw, isBackground: prepared.body["background"]?.boolValue == true, requestHeaders: request.headers, abortSignal: request.abortSignal)
        let output = googleInteractionsParsedOutput(from: final)
        guard !output.content.isEmpty else {
            throw AIError.invalidResponse(provider: providerID, message: "No supported output found in Google Vertex Interactions response.")
        }
        return TextGenerationResult(
            text: output.text,
            content: output.content,
            reasoning: output.reasoning,
            finishReason: googleInteractionsFinishReason(status: final["status"]?.stringValue, hasFunctionCall: output.hasFunctionCall),
            usage: googleInteractionsUsage(from: final),
            sources: googleInteractionsSources(from: final),
            providerMetadata: googleInteractionsProviderMetadata(from: final),
            rawValue: final,
            warnings: prepared.warnings,
            requestMetadata: .init(body: body, headers: request.headers, url: httpRequest.url.absoluteString)
        )
    }

    public func stream(_ request: LanguageModelRequest) -> AsyncThrowingStream<LanguageStreamPart, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let prepared = try googleInteractionsPreparedCall(for: request, modelID: modelID, agent: agent, stream: true)
                    let body = JSONValue.object(prepared.body)
                    let httpRequest = try await config.request(
                        path: "/interactions",
                        body: body,
                        headers: googleInteractionsHeaders(request.headers),
                        abortSignal: request.abortSignal
                    )
                    let response = try await config.streamRequest(httpRequest)
                    guard (200..<300).contains(response.statusCode) else {
                        let failure = try await bufferedHTTPResponse(from: response, request: httpRequest)
                        throw interactionsHTTPError(failure, request: httpRequest, body: body)
                    }
                    if !prepared.warnings.isEmpty {
                        continuation.yield(.streamStart(warnings: prepared.warnings))
                    }
                    continuation.yield(.requestMetadata(.init(body: body, headers: request.headers, url: httpRequest.url.absoluteString)))
                    var toolCalls = GoogleInteractionsStreamingToolCalls()
                    var content = GoogleInteractionsStreamingContent()
                    var hasFunctionCall = false
                    var sourceCounter = 0
                    var emittedSourceKeys: Set<String> = []
                    var didEmitFinish = false
                    var didReceiveStreamError = false
                    var interactionID: String?
                    for try await event in serverSentEvents(from: response.body) {
                        if event.data == "[DONE]" { break }
                        let raw = try decodeJSONBody(Data(event.data.utf8))
                        if request.includeRawChunks {
                            continuation.yield(.raw(raw))
                        }
                        if let providerError = googleInteractionsStreamProviderError(from: raw) {
                            didReceiveStreamError = true
                            continuation.yield(.providerError(providerError))
                            continue
                        }
                        let eventType = raw["event_type"]?.stringValue
                        let stepType = raw["step"]?["type"]?.stringValue
                        let defersBuiltinResultSources = eventType == "step.start"
                            && stepType.map { googleInteractionsBuiltinToolResultTypes.contains($0) } == true
                        if !defersBuiltinResultSources {
                            for source in googleInteractionsSources(from: raw, sourceCounter: &sourceCounter, emittedKeys: &emittedSourceKeys) {
                                continuation.yield(.source(source))
                            }
                        }
                        if let interaction = raw["interaction"] {
                            interactionID = interaction["id"]?.stringValue ?? interactionID
                            let metadata = googleInteractionsProviderMetadata(from: interaction)
                            if !metadata.isEmpty {
                                continuation.yield(.metadata(metadata))
                            }
                        }
                        if eventType == "step.start" {
                            for part in content.start(raw["step"], index: raw["index"]?.intValue, interactionID: interactionID) {
                                continuation.yield(part)
                            }
                        }
                        if eventType == "step.start", raw["step"]?["type"]?.stringValue == "function_call" {
                            hasFunctionCall = true
                            for part in toolCalls.start(
                                step: raw["step"],
                                index: raw["index"]?.intValue,
                                interactionID: interactionID
                            ) {
                                continuation.yield(part)
                            }
                        }
                        if eventType == "step.delta", let delta = raw["delta"] {
                            for part in content.delta(delta, index: raw["index"]?.intValue, interactionID: interactionID) {
                                continuation.yield(part)
                            }
                            if delta["type"]?.stringValue == "arguments_delta" {
                                hasFunctionCall = true
                                for part in toolCalls.delta(
                                    delta,
                                    index: raw["index"]?.intValue,
                                    interactionID: interactionID
                                ) {
                                    continuation.yield(part)
                                }
                            }
                        }
                        if eventType == "step.stop" {
                            for part in content.stop(
                                index: raw["index"]?.intValue,
                                sourceCounter: &sourceCounter,
                                emittedSourceKeys: &emittedSourceKeys
                            ) {
                                continuation.yield(part)
                            }
                            for part in toolCalls.stop(index: raw["index"]?.intValue) {
                                continuation.yield(part)
                            }
                        }
                        if eventType == "interaction.completed" || eventType == "interaction.failed" || eventType == "interaction.incomplete" || eventType == "interaction.cancelled" {
                            let interaction = raw["interaction"] ?? raw
                            for part in content.finishParts(
                                sourceCounter: &sourceCounter,
                                emittedSourceKeys: &emittedSourceKeys
                            ) {
                                continuation.yield(part)
                            }
                            continuation.yield(.finishMetadata(
                                reason: googleInteractionsFinishReason(status: interaction["status"]?.stringValue, hasFunctionCall: hasFunctionCall),
                                usage: googleInteractionsUsage(from: interaction),
                                providerMetadata: googleInteractionsProviderMetadata(from: interaction)
                            ))
                            didEmitFinish = true
                            break
                        }
                    }
                    if didReceiveStreamError, !didEmitFinish {
                        for part in content.finishParts(
                            sourceCounter: &sourceCounter,
                            emittedSourceKeys: &emittedSourceKeys
                        ) {
                            continuation.yield(part)
                        }
                        continuation.yield(.finishMetadata(
                            reason: "error",
                            usage: nil,
                            providerMetadata: [:]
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

    private func interactionsHTTPError(_ response: AIHTTPResponse, request: AIHTTPRequest, body: JSONValue) -> AIError {
        let error = apiCallError(provider: providerID, response: response)
        guard case var .apiCall(call) = error else { return error }
        call.url = request.url.absoluteString
        call.requestBody = body
        return .apiCall(call)
    }

    private func resolvedInteraction(_ raw: JSONValue, isBackground: Bool, requestHeaders: [String: String], abortSignal: AIAbortSignal?) async throws -> JSONValue {
        guard agent != nil || isBackground,
              !googleInteractionsIsTerminal(raw["status"]?.stringValue),
              let id = raw["id"]?.stringValue else {
            return raw
        }
        return try await pollInteraction(id: id, requestHeaders: requestHeaders, timeoutNanoseconds: googleInteractionsPollTimeout(raw: raw), abortSignal: abortSignal)
    }

    private func pollInteraction(id: String, requestHeaders: [String: String], timeoutNanoseconds: UInt64, abortSignal: AIAbortSignal?) async throws -> JSONValue {
        let started = DispatchTime.now().uptimeNanoseconds
        repeat {
            let response = try await config.transport.send(AIHTTPRequest(
                method: "GET",
                url: try requireURL("\(config.baseURL)/interactions/\(id)"),
                headers: try await config.authenticatedHeaders(googleInteractionsHeaders(requestHeaders)),
                abortSignal: abortSignal
            ))
            guard (200..<300).contains(response.statusCode) else {
                throw apiCallError(provider: providerID, response: response)
            }
            let raw = try response.jsonValue()
            if googleInteractionsIsTerminal(raw["status"]?.stringValue) {
                return raw
            }
            try await sleepWithAbortSignal(nanoseconds: 10_000_000, abortSignal: abortSignal)
        } while DispatchTime.now().uptimeNanoseconds - started < timeoutNanoseconds

        throw AIError.invalidResponse(provider: providerID, message: "Google Vertex Interactions polling timed out.")
    }
}

public final class GoogleVertexImageModel: ImageModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    private let config: GoogleVertexConfig

    init(modelID: String, config: GoogleVertexConfig) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func generateImage(_ request: ImageGenerationRequest) async throws -> ImageGenerationResult {
        if modelID.starts(with: "gemini-") {
            if request.mask != nil {
                throw AIError.invalidArgument(argument: "mask", message: "Gemini image models do not support mask-based image editing.")
            }
            if let count = request.count, count > 1 {
                throw AIError.invalidArgument(argument: "count", message: "Gemini image models do not support generating a set number of images per call. Use n=1 or omit the n parameter.")
            }
            let extraOptions = googleVertexImageProviderOptions(from: request.extraBody)
            var options = extraOptions
            options.merge(request.providerOptions["googleVertex"]?.objectValue ?? request.providerOptions["vertex"]?.objectValue ?? [:]) { _, providerValue in providerValue }
            options["responseModalities"] = ["IMAGE"]
            if let aspectRatio = request.aspectRatio ?? extraOptions["aspectRatio"]?.stringValue {
                var imageConfig = options["imageConfig"]?.objectValue ?? [:]
                imageConfig["aspectRatio"] = .string(aspectRatio)
                options["imageConfig"] = .object(imageConfig)
            }
            let prepared = try googleGenerateContentBody(LanguageModelRequest(
                messages: [.user(request.prompt)], seed: request.seed,
                providerOptions: ["googleVertex": .object(options)], extraBody: extraOptions
            ), modelID: modelID, providerID: providerID)
            var body = prepared.body.objectValue ?? [:]
            // Share the native image input conversion, including URL media types
            // and the caller's exact binary Data range, with the Google provider.
            body["contents"] = try GoogleGenerativeLanguageModel.imageGenerationContentBody(
                prompt: request.prompt, aspectRatio: request.aspectRatio, files: request.files
            )["contents"]
            let response = try await config.sendJSONResponse(path: "/models/\(modelID):generateContent", body: .object(body), headers: request.headers.mergingHeaders(prepared.headers), abortSignal: request.abortSignal)
            let raw = response.json
            let images = raw["candidates"]?[0]?["content"]?["parts"]?.arrayValue?.compactMap { part in
                part["inlineData"]?["data"]?.stringValue
            } ?? []
            var warnings = prepared.warnings
            if request.size != nil {
                warnings.append(AIWarning(type: "unsupported", feature: "size", message: "This model does not support the `size` option. Use `aspectRatio` instead."))
            }
            let usage = googleGenerateContentUsage(from: raw)
            let imageMetadata: JSONValue = .object([
                "images": .array(images.map { _ in .object([:]) }),
                "usageMetadata": usage?.rawValue
            ])
            return ImageGenerationResult(
                urls: [],
                base64Images: images,
                rawValue: raw,
                warnings: warnings,
                usage: usage,
                providerMetadata: ["googleVertex": imageMetadata, "vertex": imageMetadata],
                requestMetadata: imageGenerationRequestMetadata(request, body: .object(body)),
                responseMetadata: googleGenerateContentResponseMetadata(from: raw, response: response.response, modelID: modelID),
                isRetryable: googleGenerateContentFinishReason(from: raw, hasToolCalls: false) == "content-filter" ? false : nil
            )
        }

        let body = try googleVertexImageBody(for: request)
        let response = try await config.sendJSONResponse(path: "/models/\(modelID):predict", body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
        let raw = response.json
        let images = raw["predictions"]?.arrayValue?.compactMap { prediction in
            prediction["bytesBase64Encoded"]?.stringValue
        } ?? []
        return ImageGenerationResult(
            urls: [],
            base64Images: images,
            rawValue: raw,
            requestMetadata: imageGenerationRequestMetadata(request, body: .object(body)),
            responseMetadata: aiResponseMetadata(from: raw, response: response.response, modelID: modelID)
        )
    }
}

public final class GoogleVertexVideoModel: VideoModel, @unchecked Sendable {
    public let providerID: String
    public let modelID: String
    private let config: GoogleVertexConfig

    init(modelID: String, config: GoogleVertexConfig) {
        self.providerID = config.providerID
        self.modelID = modelID
        self.config = config
    }

    public func generateVideo(_ request: VideoGenerationRequest) async throws -> VideoGenerationResult {
        let options = googleVertexVideoProviderOptions(from: request)
        var warnings: [AIWarning] = []
        var instance: [String: JSONValue] = [:]
        if !request.prompt.isEmpty {
            instance["prompt"] = .string(request.prompt)
        }
        if let firstFrame = request.frameImages.first(where: { $0.frameType == .firstFrame }) {
            if let image = googleVertexVideoImage(firstFrame.image) {
                instance["image"] = image
            } else if firstFrame.image.url != nil {
                warnings.append(AIWarning(
                    type: "unsupported",
                    feature: "URL-based image input",
                    message: "Vertex AI video models require base64-encoded images or GCS URIs. URL will be ignored."
                ))
            }
        } else if let image = request.image {
            if image.url != nil {
                warnings.append(AIWarning(
                    type: "unsupported",
                    feature: "URL-based image input",
                    message: "Vertex AI video models require base64-encoded images or GCS URIs. URL will be ignored."
                ))
            } else if let image = googleVertexVideoImage(image) {
                instance["image"] = image
            }
        }
        if let lastFrame = request.frameImages.first(where: { $0.frameType == .lastFrame }), let image = googleVertexVideoImage(lastFrame.image) {
            instance["lastFrame"] = image
        }
        if !request.inputReferences.isEmpty {
            let referenceImages = request.inputReferences.compactMap(googleVertexVideoReferenceImage)
            if !referenceImages.isEmpty {
                instance["referenceImages"] = .array(referenceImages)
            }
        } else if let referenceImages = options["referenceImages"] {
            instance["referenceImages"] = referenceImages
        }

        var parameters: [String: JSONValue] = [:]
        if let count = request.count { parameters["sampleCount"] = .number(Double(count)) }
        if let aspectRatio = request.aspectRatio { parameters["aspectRatio"] = .string(aspectRatio) }
        if let resolution = request.resolution { parameters["resolution"] = .string(googleVertexVideoResolution(resolution)) }
        if let duration = request.durationSeconds { parameters["durationSeconds"] = .number(duration) }
        if let seed = request.seed { parameters["seed"] = .number(Double(seed)) }
        if let generateAudio = request.generateAudio ?? options["generateAudio"]?.boolValue {
            parameters["generateAudio"] = .bool(generateAudio)
        }
        parameters.merge(options.filter { key, value in
            !googleVertexVideoInternalOptionKeys.contains(key) && value != .null
        }) { _, new in new }
        var body: [String: JSONValue] = [
            "instances": .array([.object(instance)])
        ]
        if !parameters.isEmpty { body["parameters"] = .object(parameters) }
        let initialResponse = try await config.sendJSONResponse(path: "/models/\(modelID):predictLongRunning", body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
        let operationName = try googleVertexVideoOperationName(from: initialResponse.json, providerID: providerID)
        let finalResponse = try await googleVertexPollVideoOperation(
            initial: initialResponse,
            operationName: operationName,
            config: config,
            modelID: modelID,
            headers: request.headers,
            options: options,
            abortSignal: request.abortSignal
        )
        let raw = finalResponse.json
        let videos = raw["response"]?["videos"]?.arrayValue ?? raw["videos"]?.arrayValue ?? []
        guard !videos.isEmpty else {
            throw AIError.invalidResponse(provider: providerID, message: "No videos in Vertex video response.")
        }
        let urls = videos.compactMap { $0["gcsUri"]?.stringValue ?? $0["url"]?.stringValue }
        let base64Videos = videos.compactMap { $0["bytesBase64Encoded"]?.stringValue }
        guard !urls.isEmpty || !base64Videos.isEmpty else {
            throw AIError.invalidResponse(provider: providerID, message: "No valid videos in Vertex video response.")
        }
        let videoMetadata = JSONValue.object([
            "videos": .array(videos.map { video in
                .object([
                    "gcsUri": video["gcsUri"] ?? .null,
                    "mimeType": video["mimeType"] ?? .null
                ])
            })
        ])
        return VideoGenerationResult(
            urls: urls,
            base64Videos: base64Videos,
            operationID: operationName,
            rawValue: raw,
            warnings: warnings,
            providerMetadata: [
                "googleVertex": videoMetadata,
                "google-vertex": videoMetadata,
                "vertex": videoMetadata
            ],
            requestMetadata: videoGenerationRequestMetadata(request, body: .object(body)),
            responseMetadata: aiResponseMetadata(from: raw, response: finalResponse.response, modelID: modelID)
        )
    }
}

private func googleVertexUsesEmbedContentEndpoint(_ modelID: String) -> Bool {
    modelID == "gemini-embedding-2" || modelID == "gemini-embedding-2-preview"
}

private typealias GoogleVertexGenerateContentPreparedCall = GoogleGenerateContentPreparedCall

let googleVertexProviderMetadataNamespaces = ["googleVertex", "vertex"]

private func googleGenerateContentBody(_ request: LanguageModelRequest, modelID: String, providerID: String, isStreaming: Bool = false) throws -> GoogleVertexGenerateContentPreparedCall {
    try googleGenerateContentCall(
        for: request,
        modelID: modelID,
        providerID: providerID,
        isVertexProvider: true,
        isStreaming: isStreaming,
        supportsGoogleCloudStorageToolResults: googleSupportsFunctionResponseParts(modelID)
    )
}

private func googleVertexImageBody(for request: ImageGenerationRequest) throws -> [String: JSONValue] {
    let options = googleVertexImageProviderOptions(from: request.extraBody)
    if request.files.isEmpty {
        var body: [String: JSONValue] = [
            "instances": .array([.object(["prompt": .string(request.prompt)])])
        ]
        let parameters = googleVertexImagenParameters(for: request, options: options)
        if !parameters.isEmpty {
            body["parameters"] = .object(parameters)
        }
        return body
    }

    let edit = options["edit"]?.objectValue ?? [:]
    var referenceImages: [JSONValue] = []
    for (index, file) in request.files.enumerated() {
        referenceImages.append(.object([
            "referenceType": .string("REFERENCE_TYPE_RAW"),
            "referenceId": .number(Double(index + 1)),
            "referenceImage": .object([
                "bytesBase64Encoded": .string(try googleVertexImageEditBase64(file))
            ])
        ]))
    }
    if let mask = request.mask {
        var maskImageConfig: [String: JSONValue] = [
            "maskMode": edit["maskMode"] ?? .string("MASK_MODE_USER_PROVIDED")
        ]
        if let dilation = edit["maskDilation"] {
            maskImageConfig["dilation"] = dilation
        }
        referenceImages.append(.object([
            "referenceType": .string("REFERENCE_TYPE_MASK"),
            "referenceId": .number(Double(request.files.count + 1)),
            "referenceImage": .object([
                "bytesBase64Encoded": .string(try googleVertexImageEditBase64(mask))
            ]),
            "maskImageConfig": .object(maskImageConfig)
        ]))
    }

    var parameters = googleVertexImagenParameters(for: request, options: options)
    parameters["editMode"] = edit["mode"] ?? .string("EDIT_MODE_INPAINT_INSERTION")
    if let baseSteps = edit["baseSteps"] {
        parameters["editConfig"] = .object(["baseSteps": baseSteps])
    }

    return [
        "instances": .array([.object([
            "prompt": .string(request.prompt),
            "referenceImages": .array(referenceImages)
        ])]),
        "parameters": .object(parameters)
    ]
}

private func googleVertexImagenParameters(for request: ImageGenerationRequest, options: [String: JSONValue]) -> [String: JSONValue] {
    var parameters: [String: JSONValue] = ["sampleCount": .number(Double(request.count ?? 1))]
    if let aspectRatio = googleVertexImageAspectRatio(from: request) {
        parameters["aspectRatio"] = .string(aspectRatio)
    }
    parameters.merge(options.filter { key, _ in key != "edit" && key != "googleSearch" }) { _, new in new }
    if let seed = request.extraBody["seed"] {
        parameters["seed"] = seed
    }
    return parameters
}

private func googleVertexImageProviderOptions(from extraBody: [String: JSONValue]) -> [String: JSONValue] {
    if let googleVertex = extraBody["googleVertex"]?.objectValue {
        return googleVertex
    }
    if let vertex = extraBody["vertex"]?.objectValue {
        return vertex
    }
    return extraBody.filter { $0.key != "googleVertex" && $0.key != "vertex" }
}

private func googleVertexEmbeddingProviderOptions(from request: EmbeddingRequest) -> [String: JSONValue] {
    if let googleVertex = request.providerOptions["googleVertex"]?.objectValue {
        return googleVertex
    }
    if let vertex = request.providerOptions["vertex"]?.objectValue {
        return vertex
    }
    if let google = request.providerOptions["google"]?.objectValue {
        return google
    }
    return [:]
}

private func googleVertexTranscriptionProviderOptions(from request: AudioTranscriptionRequest) throws -> [String: JSONValue] {
    var options = request.extraBody
    if let googleVertex = request.providerOptions["googleVertex"] {
        guard let object = googleVertex.objectValue else {
            throw AIError.invalidArgument(argument: "providerOptions.googleVertex", message: "Google Vertex transcription provider options must be an object.")
        }
        options.merge(object) { _, new in new }
    } else if let vertex = request.providerOptions["vertex"] {
        guard let object = vertex.objectValue else {
            throw AIError.invalidArgument(argument: "providerOptions.vertex", message: "Google Vertex transcription provider options must be an object.")
        }
        options.merge(object) { _, new in new }
    } else if let google = request.providerOptions["google"] {
        guard let object = google.objectValue else {
            throw AIError.invalidArgument(argument: "providerOptions.google", message: "Google Vertex transcription provider options must be an object.")
        }
        options.merge(object) { _, new in new }
    }
    if let languageCodes = options["languageCodes"],
       languageCodes.arrayValue?.allSatisfy({ $0.stringValue != nil }) != true {
        throw AIError.invalidArgument(argument: "providerOptions.googleVertex.languageCodes", message: "Google Vertex languageCodes must be an array of strings.")
    }
    for key in ["enableAutomaticPunctuation", "enableWordTimeOffsets"] where options[key] != nil && options[key]?.boolValue == nil {
        throw AIError.invalidArgument(argument: "providerOptions.googleVertex.\(key)", message: "Google Vertex \(key) must be a boolean.")
    }
    if options["region"] != nil && options["region"]?.stringValue == nil {
        throw AIError.invalidArgument(argument: "providerOptions.googleVertex.region", message: "Google Vertex region must be a string.")
    }
    return options
}

private func googleVertexTranscriptionSegments(from results: [JSONValue]) -> [TranscriptionSegment] {
    results.flatMap { result in
        result["alternatives"]?[0]?["words"]?.arrayValue?.compactMap { word in
            guard let text = word["word"]?.stringValue,
                  let start = googleVertexDurationSeconds(word["startOffset"]?.stringValue),
                  let end = googleVertexDurationSeconds(word["endOffset"]?.stringValue) else {
                return nil
            }
            return TranscriptionSegment(text: text, startSecond: start, endSecond: end)
        } ?? []
    }
}

private func googleVertexDurationSeconds(_ value: String?) -> Double? {
    guard let value else { return nil }
    let trimmed = value.hasSuffix("s") ? String(value.dropLast()) : value
    return Double(trimmed)
}

private func googleVertexISO639Language(from value: String?) -> String? {
    guard let value else { return nil }
    let language = value.split(separator: "-").first.map(String.init) ?? value
    return language.count == 2 ? language : nil
}

private func googleVertexVideoProviderOptions(from request: VideoGenerationRequest) -> [String: JSONValue] {
    var options = request.extraBody
    if let googleVertex = request.providerOptions["googleVertex"]?.objectValue {
        options.merge(googleVertex) { _, new in new }
    } else if let vertex = request.providerOptions["vertex"]?.objectValue {
        options.merge(vertex) { _, new in new }
    }
    return options
}

private let googleVertexVideoInternalOptionKeys: Set<String> = [
    "generateAudio",
    "pollIntervalMs",
    "pollTimeoutMs",
    "referenceImages"
]

private enum GoogleVertexSpeechOutputFormat {
    case wav
    case pcm
}

private func googleVertexSpeechProviderOptions(from request: SpeechRequest) -> [String: JSONValue] {
    var options = request.extraBody
    if let googleVertex = request.extraBody["googleVertex"]?.objectValue {
        options = googleVertex
    } else if let vertex = request.extraBody["vertex"]?.objectValue {
        options = vertex
    }
    if let googleVertex = request.providerOptions["googleVertex"]?.objectValue {
        options.merge(googleVertex) { _, new in new }
    } else if let vertex = request.providerOptions["vertex"]?.objectValue {
        options.merge(vertex) { _, new in new }
    } else if let google = request.providerOptions["google"]?.objectValue {
        options.merge(google) { _, new in new }
    }
    return options.filter { $0.key != "google" && $0.key != "googleVertex" && $0.key != "vertex" }
}

private func googleVertexSpeechInlineData(from raw: JSONValue) -> (mimeType: String?, data: String?) {
    let parts = raw["candidates"]?[0]?["content"]?["parts"]?.arrayValue ?? []
    for part in parts {
        if let inlineData = part["inlineData"]?.objectValue {
            return (inlineData["mimeType"]?.stringValue, inlineData["data"]?.stringValue)
        }
    }
    return (nil, nil)
}

private func googleVertexSpeechSampleRate(from mimeType: String?) -> Int? {
    guard let mimeType else { return nil }
    for component in mimeType.split(separator: ";") {
        let trimmed = component.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("rate=") else { continue }
        return Int(trimmed.dropFirst("rate=".count))
    }
    return nil
}

private func googleVertexSpeechWAVData(fromPCM pcm: Data, sampleRate: Int) -> Data {
    let channelCount = 1
    let bitsPerSample = 16
    let byteRate = sampleRate * channelCount * bitsPerSample / 8
    let blockAlign = channelCount * bitsPerSample / 8
    var data = Data()
    data.append(Data("RIFF".utf8))
    googleVertexSpeechAppendUInt32LE(UInt32(36 + pcm.count), to: &data)
    data.append(Data("WAVE".utf8))
    data.append(Data("fmt ".utf8))
    googleVertexSpeechAppendUInt32LE(16, to: &data)
    googleVertexSpeechAppendUInt16LE(1, to: &data)
    googleVertexSpeechAppendUInt16LE(UInt16(channelCount), to: &data)
    googleVertexSpeechAppendUInt32LE(UInt32(sampleRate), to: &data)
    googleVertexSpeechAppendUInt32LE(UInt32(byteRate), to: &data)
    googleVertexSpeechAppendUInt16LE(UInt16(blockAlign), to: &data)
    googleVertexSpeechAppendUInt16LE(UInt16(bitsPerSample), to: &data)
    data.append(Data("data".utf8))
    googleVertexSpeechAppendUInt32LE(UInt32(pcm.count), to: &data)
    data.append(pcm)
    return data
}

private func googleVertexSpeechAppendUInt16LE(_ value: UInt16, to data: inout Data) {
    data.append(UInt8(value & 0xff))
    data.append(UInt8((value >> 8) & 0xff))
}

private func googleVertexSpeechAppendUInt32LE(_ value: UInt32, to data: inout Data) {
    data.append(UInt8(value & 0xff))
    data.append(UInt8((value >> 8) & 0xff))
    data.append(UInt8((value >> 16) & 0xff))
    data.append(UInt8((value >> 24) & 0xff))
}

private func googleVertexVideoImage(_ image: ImageInputFile) -> JSONValue? {
    if let data = image.data {
        return .object([
            "bytesBase64Encoded": .string(data.base64EncodedString()),
            "mimeType": .string(image.mediaType ?? "image/png")
        ])
    }
    if let url = image.url, url.hasPrefix("gs://") {
        return .object([
            "gcsUri": .string(url),
            "mimeType": .string(image.mediaType ?? googleVertexVideoMimeType(for: url))
        ])
    }
    return nil
}

private func googleVertexVideoReferenceImage(_ image: ImageInputFile) -> JSONValue? {
    guard let prepared = googleVertexVideoImage(image) else { return nil }
    return .object([
        "image": prepared,
        "referenceType": .string("asset")
    ])
}

private func googleVertexVideoMimeType(for url: String) -> String {
    let path = URL(string: url)?.path.lowercased() ?? url.lowercased()
    if path.hasSuffix(".jpg") || path.hasSuffix(".jpeg") {
        return "image/jpeg"
    }
    if path.hasSuffix(".webp") {
        return "image/webp"
    }
    return "image/png"
}

private func googleVertexVideoResolution(_ resolution: String) -> String {
    switch resolution {
    case "1280x720":
        return "720p"
    case "1920x1080":
        return "1080p"
    case "3840x2160":
        return "4k"
    default:
        return resolution
    }
}

private func googleVertexPollVideoOperation(
    initial: (json: JSONValue, response: AIHTTPResponse),
    operationName: String,
    config: GoogleVertexConfig,
    modelID: String,
    headers: [String: String],
    options: [String: JSONValue],
    abortSignal: AIAbortSignal?
) async throws -> (json: JSONValue, response: AIHTTPResponse) {
    var current = initial
    let pollIntervalNanoseconds = googleVertexVideoPollInterval(options)
    let pollTimeoutNanoseconds = googleVertexVideoPollTimeout(options)
    let started = DispatchTime.now().uptimeNanoseconds
    while current.json["done"]?.boolValue != true {
        if DispatchTime.now().uptimeNanoseconds - started > pollTimeoutNanoseconds {
            throw AIError.invalidResponse(provider: config.providerID, message: "Video generation timed out after \(pollTimeoutNanoseconds / 1_000_000)ms.")
        }
        try await sleepWithAbortSignal(nanoseconds: pollIntervalNanoseconds, abortSignal: abortSignal)
        current = try await config.sendJSONResponse(
            path: "/models/\(modelID):fetchPredictOperation",
            body: .object(["operationName": .string(operationName)]),
            headers: headers,
            abortSignal: abortSignal
        )
    }
    if let message = current.json["error"]?["message"]?.stringValue {
        throw AIError.invalidResponse(provider: config.providerID, message: "Video generation failed: \(message)")
    }
    return current
}

private func googleVertexVideoOperationName(from operation: JSONValue, providerID: String) throws -> String {
    guard let operationName = operation["name"]?.stringValue, !operationName.isEmpty else {
        throw AIError.invalidResponse(provider: providerID, message: "No operation name returned from Vertex video response.")
    }
    return operationName
}

private func googleVertexVideoPollInterval(_ options: [String: JSONValue]) -> UInt64 {
    let milliseconds = options["pollIntervalMs"]?.intValue ?? 10_000
    return UInt64(milliseconds) * 1_000_000
}

private func googleVertexVideoPollTimeout(_ options: [String: JSONValue]) -> UInt64 {
    let milliseconds = options["pollTimeoutMs"]?.intValue ?? 600_000
    return UInt64(milliseconds) * 1_000_000
}

private func googleVertexImageAspectRatio(from request: ImageGenerationRequest) -> String? {
    if let aspectRatio = request.extraBody["aspectRatio"]?.stringValue {
        return aspectRatio
    }
    if let size = request.size, size.contains(":") {
        return size
    }
    return nil
}

private func googleVertexImageEditBase64(_ file: ImageInputFile) throws -> String {
    if file.url != nil {
        throw AIError.invalidArgument(argument: "files", message: "URL-based images are not supported for Google Vertex image editing. Provide image data directly.")
    }
    guard let data = file.data else {
        throw AIError.invalidArgument(argument: "files", message: "Image file must contain data for Google Vertex image editing.")
    }
    return data.base64EncodedString()
}
