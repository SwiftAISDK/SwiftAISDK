import Foundation
import SwiftAIProvider
import SwiftAITransport

public struct MetaVideoContentDeliveryError: AIHTTPFailure, CustomStringConvertible {
    public let code = "content_unavailable"
    public let videoID: String
    public let videoMetadata: JSONValue
    public let providerMetadata: [String: JSONValue]
    public let apiCallError: AIAPICallError
    public var isRetryable: Bool { apiCallError.isRetryable }
    public var statusCode: Int { apiCallError.statusCode }
    public var description: String {
        "Meta video content download failed after completion for video \(videoID): \(apiCallError)"
    }
}

public struct MetaVideoModel: AsyncVideoModel {
    public let modelID: String
    public let providerID = "meta.video"
    public let specificationVersion = "v4"
    public let supportsUnaryVideoGeneration = false
    let settings: MetaProviderSettings

    public func startVideoGeneration(_ input: VideoGenerationOperationStartRequest) async throws -> VideoGenerationOperationStartResult {
        let request = input.request
        let prepared = try prepareVideo(request, modelID: modelID)
        let timestamp = settings.now()
        let client = settings.client(providerID)
        let http = try client.request(path: "/videos", modelID: modelID, body: prepared.body,
                                      headers: request.headers, abortSignal: request.abortSignal)
        let response = try await client.transport.send(http)
        guard (200..<300).contains(response.statusCode) else { throw metaError(response, provider: providerID, request: http) }
        let job = try response.jsonValue()
        guard let id = job["id"]?.stringValue, !id.isEmpty else {
            throw AIError.invalidResponse(provider: providerID, message: "Meta video API did not return a video id.")
        }
        let operation: JSONValue = [
            "videoId": .string(id), "referenceVideoCount": .number(Double(prepared.body["reference_videos"]?.arrayValue?.count ?? 0)),
            "hasPreviousVideo": .bool(prepared.body["previous_video"] != nil)
        ]
        let metadata = try jobMetadata(job, operation: operation, id: id)
        if job["status"] == "failed" {
            throw AIError.invalidResponse(provider: providerID, message: failureMessage(id, metadata["error"]))
        }
        return .init(operation: operation, warnings: prepared.warnings, providerMetadata: ["meta": metadata],
                     responseMetadata: .init(timestamp: timestamp, modelID: modelID, headers: response.headers, body: job))
    }

    public func videoGenerationStatus(_ request: VideoGenerationOperationStatusRequest) async throws -> VideoGenerationOperationStatusResult {
        let operation = request.operation
        guard let id = operation["videoId"]?.stringValue, !id.isEmpty,
              let count = operation["referenceVideoCount"]?.doubleValue, count >= 0, count.rounded() == count,
              operation["hasPreviousVideo"]?.boolValue != nil else {
            throw AIError.invalidArgument(argument: "operation", message: "Invalid Meta video operation.")
        }
        let timestamp = settings.now()
        let client = settings.client(providerID)
        let headers = try await client.resolvedHeaders(request.headers)
        let url = settings.baseURL + "/videos/" + encodePathSegment(id)
        func download(_ url: String) async throws -> AIHTTPResponse {
            let result = try await downloadURL(url, transport: settings.transport, headers: headers,
                                               abortSignal: request.abortSignal, trustedOrigin: settings.baseURL,
                                               credentialedOrigin: settings.baseURL)
            guard (200..<300).contains(result.statusCode) else { throw metaError(result, provider: providerID) }
            return result
        }
        let response = try await download(url)
        let job = try response.jsonValue()
        let metadata = try jobMetadata(job, operation: operation, id: id)
        let info = AIResponseMetadata(timestamp: timestamp, modelID: modelID, headers: response.headers, body: job)
        switch job["status"]?.stringValue {
        case "queued", "in_progress":
            return .pending(providerMetadata: ["meta": metadata], responseMetadata: info)
        case "failed":
            return .failed(message: failureMessage(id, metadata["error"]), providerMetadata: ["meta": metadata], responseMetadata: info)
        case "completed": break
        default:
            throw AIError.invalidResponse(provider: providerID, message: "Meta returned an unexpected video job status: \(job["status"]?.stringValue ?? "missing").")
        }
        var fields = metadata.objectValue ?? [:]
        fields["videos"] = [metadata]
        let providerMetadata = ["meta": JSONValue.object(fields)]
        let content: AIHTTPResponse
        do {
            content = try await download(url + "/content")
        } catch {
            try request.abortSignal?.throwIfAborted()
            if error is AIAbortError || error is CancellationError || (error as? URLError)?.code == .cancelled { throw error }
            var failure = (error as? AIError)?.apiCallError ?? AIAPICallError(
                provider: providerID, statusCode: 0, responseBody: String(describing: error), isRetryable: false
            )
            if failure.url == nil { failure.url = url + "/content" }
            throw MetaVideoContentDeliveryError(videoID: id, videoMetadata: metadata, providerMetadata: providerMetadata, apiCallError: failure)
        }
        let contentType = content.headerValue("content-type")?.components(separatedBy: ";").first?.trimmingCharacters(in: .whitespaces)
        return .completed(.init(
            urls: [], base64Videos: [content.body.base64EncodedString()], operationID: id,
            mediaType: contentType?.hasPrefix("video/") == true ? contentType : "video/mp4",
            rawValue: job, providerMetadata: providerMetadata, responseMetadata: info
        ))
    }

    private func jobMetadata(_ job: JSONValue, operation: JSONValue, id: String) throws -> JSONValue {
        var seconds: JSONValue?
        if let value = job["seconds"], value != .null {
            let number = value.doubleValue ?? value.stringValue.flatMap { text in
                text.range(of: #"^[1-9][0-9]*$"#, options: .regularExpression) == nil ? nil : Double(text)
            }
            guard let number, number > 0, number <= 9_007_199_254_740_991, number.rounded() == number else {
                throw AIError.invalidResponse(provider: providerID, message: "Meta returned an invalid video duration (\"seconds\").")
            }
            seconds = .number(number)
        }
        var usage: [String: JSONValue] = [:]
        for (field, key) in [("output_video_seconds", "outputVideoSeconds"), ("input_video_seconds", "inputVideoSeconds"), ("input_images", "inputImages")] {
            guard let value = job["usage"]?[field], value != .null else { continue }
            guard let amount = value.doubleValue, amount.isFinite, amount >= 0 else {
                usage.removeAll()
                break
            }
            usage[key] = value
        }
        let error = job["error"]
        let reasons = error?["block_reasons"]?.arrayValue?.map { reason in
            JSONValue.object(["rule": reason["rule"], "contentType": reason["content_type"]].filter { $0.value != .null })
        }
        let details = JSONValue.object([
            "code": error?["code"], "message": error?["message"], "retryable": error?["retryable"],
            "blockReasons": reasons.map(JSONValue.array)
        ].filter { $0.value != .null })
        return .object([
            "id": .string(id), "status": job["status"], "seconds": seconds, "size": job["size"],
            "createdAt": job["created_at"], "completedAt": job["completed_at"],
            "referenceVideoCount": operation["referenceVideoCount"], "hasPreviousVideo": operation["hasPreviousVideo"],
            "usage": usage.isEmpty ? nil : .object(usage),
            "error": job["status"] == "failed" && details != [:] ? details : nil
        ].filter { $0.value != .null })
    }

    private func failureMessage(_ id: String, _ details: JSONValue?) -> String {
        let message = details?["message"]?.stringValue ?? ""
        var result = "Meta video generation failed"
        if message.isEmpty { result += " for video \(id)" }
        var qualifiers: [String] = []
        if let code = details?["code"]?.stringValue { qualifiers.append("code: \(code)") }
        if let retryable = details?["retryable"]?.boolValue { qualifiers.append("retryable: \(retryable)") }
        if !qualifiers.isEmpty { result += " (" + qualifiers.joined(separator: ", ") + ")" }
        if !message.isEmpty { result += ": " + message }
        let reasons = details?["blockReasons"]?.arrayValue?.map { reason in
            [reason["rule"]?.stringValue, reason["contentType"]?.stringValue].compactMap { $0 }.joined(separator: "/")
        }.filter { !$0.isEmpty } ?? []
        if !reasons.isEmpty { result += " [block reasons: " + reasons.joined(separator: ", ") + "]" }
        return result
    }
}
