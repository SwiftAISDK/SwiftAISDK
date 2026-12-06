import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
@_spi(Vertex) import SwiftAIGoogle

/// Gemini transcription through Vertex generateContent and its authenticated Live API.
public struct GoogleVertexGeminiTranscriptionModel: TranscriptionModel, StreamingTranscriptionModel, Sendable {
    public var providerID: String { config.providerID }
    public let modelID: String
    private let config: GoogleVertexConfig
    private let webSocketTransport: any AIDuplexWebSocketTransport
    private let finishGraceMilliseconds: Int
    init(modelID: String, config: GoogleVertexConfig, webSocketTransport: any AIDuplexWebSocketTransport, finishGraceMilliseconds: Int = 3_000) {
        self.modelID = modelID; self.config = config; self.webSocketTransport = webSocketTransport; self.finishGraceMilliseconds = finishGraceMilliseconds
    }

    public func transcribe(_ request: AudioTranscriptionRequest) async throws -> TranscriptionResult {
        guard !modelID.contains("-live") else { throw AIError.invalidArgument(argument: "modelID", message: "Model '\(modelID)' only supports streaming transcription. Use streamingTranscriptionModel, or a unary model such as gemini-3.5-transcribe.") }
        let timestamp = config.date()
        var options = try googleGeminiTranscriptionOptions(request.providerOptions, namespaces: ["googleVertex", "vertex", "google"])
        options.removeValue(forKey: "streaming")
        var warnings: [AIWarning] = []
        let wantsWord = request.timestampGranularities?.contains(.word) == true
        if wantsWord && options["wordTimestamp"] == false { warnings.append(AIWarning(type: "unsupported", feature: "timestampGranularities", message: "The provider wordTimestamp option is false and overrides the requested word timings.")) }
        if request.timestampGranularities?.contains(.segment) == true { warnings.append(AIWarning(type: "unsupported", feature: "timestampGranularities", message: "Vertex Gemini transcription returns word timings and does not provide separate caption segments.")) }
        if wantsWord && options["wordTimestamp"] == nil { options["wordTimestamp"] = true }
        var body: [String: JSONValue] = ["contents": .array([.object(["role": "user", "parts": .array([.object(["inlineData": .object(["mimeType": .string(request.mimeType), "data": .string(request.audio.base64EncodedString())])])])])])]
        if !options.isEmpty { body["generationConfig"] = .object(["audioTranscriptionConfig": .object(options)]) }
        let response = try await config.sendJSONResponse(path: "/models/\(modelID):generateContent", body: .object(body), headers: request.headers, abortSignal: request.abortSignal)
        let raw = response.json
        let parts = raw["candidates"]?[0]?["content"]?["parts"]?.arrayValue ?? []
        let plain = parts.compactMap { $0["text"]?.stringValue }.joined()
        let text = plain.isEmpty ? parts.compactMap { $0["audioTranscription"]?["text"]?.stringValue }.joined() : plain
        var language: String?
        var words: [TranscriptionSegment] = []
        for part in parts {
            let transcription = part["audioTranscription"]
            language = language ?? transcription?["languageCode"]?.stringValue
            for word in transcription?["words"]?.arrayValue ?? [] {
                guard let text = word["word"]?.stringValue, let start = googleTranscriptionOffset(word["startOffset"]?.stringValue), let end = googleTranscriptionOffset(word["endOffset"]?.stringValue) else { continue }
                words.append(.init(text: text, startSecond: start, endSecond: end))
            }
        }
        if wantsWord && options["wordTimestamp"] != false && words.isEmpty && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { warnings.append(AIWarning(type: "other", message: "The Vertex Gemini transcription response omitted the requested word timings.")) }
        let usage = raw["usageMetadata"]?.objectValue
        return TranscriptionResult(text: text, rawValue: raw, segments: words, language: language, warnings: warnings, providerMetadata: usage.map { ["google": .object(["usageMetadata": .object($0)])] } ?? [:], requestMetadata: .init(body: .object(body), headers: request.headers, url: config.baseURL + "/models/\(modelID):generateContent"), responseMetadata: .init(timestamp: timestamp, modelID: modelID, headers: response.response.headers, body: raw), usage: usage, words: words.isEmpty ? nil : words)
    }

    public func stream(_ request: StreamingTranscriptionRequest) async throws -> StreamingTranscriptionResult {
        do {
            try request.abortSignal?.throwIfAborted()
            guard modelID.contains("-live") else { throw AIError.invalidArgument(argument: "modelID", message: "Model '\(modelID)' does not support streaming transcription. Use a Live model such as gemini-3.5-transcribe-live.") }
            guard request.inputAudioFormat.mediaType == "audio/pcm", request.inputAudioFormat.sampleRate == nil || request.inputAudioFormat.sampleRate == 16_000 else { throw AIError.invalidArgument(argument: "inputAudioFormat", message: "The Gemini Live transcription API only supports 16kHz 16-bit PCM input audio.") }
            guard !config.usesAPIKey, let project = config.project, !project.isEmpty, let location = config.location, !location.isEmpty else { throw AIError.invalidArgument(argument: "credentials", message: "Vertex Live transcription requires project, location and OAuth Bearer credentials.") }
            try validateHostnamePart(location, argument: "location")
            var options = try googleGeminiTranscriptionOptions(request.providerOptions, namespaces: ["googleVertex", "vertex", "google"])
            let manualActivityDetection = options.removeValue(forKey: "streaming")?["automaticActivityDetection"]?["disabled"] == true
            let host: String
            if location == "global" { host = "aiplatform.googleapis.com" }
            else if location == "eu" || location == "us" { host = "aiplatform.\(location).rep.googleapis.com" }
            else { host = "\(location)-aiplatform.googleapis.com" }
            let url = try requireURL("wss://\(host)/ws/google.cloud.aiplatform.v1.LlmBidiService/BidiGenerateContent")
            var setup: [String: JSONValue] = [
                "model": .string("projects/\(project)/locations/\(location)/publishers/google/models/\(modelID)"),
                "inputAudioTranscription": .object(options)
            ]
            if manualActivityDetection {
                setup["realtimeInputConfig"] = ["automaticActivityDetection": ["disabled": true]]
            }
            let headers = try await config.authenticatedHeaders(request.headers)
            try request.abortSignal?.throwIfAborted()
            let connection = try await webSocketTransport.connect(.init(url: url, headers: headers, abortSignal: request.abortSignal))
            return googleLiveTranscriptionResult(connection: connection, request: request, setup: .object(setup),
                providerID: providerID, serviceName: "Vertex Live", manualActivityDetection: manualActivityDetection,
                finishGraceMilliseconds: finishGraceMilliseconds, timestamp: config.date(), modelID: modelID,
                requestURL: url.absoluteString)
        } catch {
            request.audio.cancelFromConsumer()
            throw error
        }
    }
}
