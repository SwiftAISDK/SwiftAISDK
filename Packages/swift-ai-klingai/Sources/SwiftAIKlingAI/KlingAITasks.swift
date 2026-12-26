import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities

struct KlingTaskEnvelope<Payload: Decodable>: Decodable {
    let code: Double
    let message: String
    let requestId: String?
    let data: Payload?

    static func decode(_ response: AIHTTPResponse, provider: String) throws -> Self {
        guard (200..<300).contains(response.statusCode) else {
            throw klingAIHTTPStatusError(provider: provider, response: response)
        }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            return try decoder.decode(Self.self, from: response.body)
        } catch {
            throw AIError.invalidResponse(provider: provider, message: "Invalid KlingAI task response. \(error)")
        }
    }
}

private struct KlingCreatedTask: Decodable {
    let id: String
    let status, externalId: String?
    let createTime, updateTime: Double?
}

struct KlingTask: Decodable {
    struct Output: Decodable {
        let type: String
        let id, url, watermarkUrl, duration, groupId: String?
    }

    struct Usage: Decodable {
        let inputDuration, outputDuration: String?

        var metadata: JSONValue? {
            var result: [String: JSONValue] = [:]
            for (key, value) in [("inputDuration", inputDuration), ("outputDuration", outputDuration)] {
                if let value, let seconds = Double(value.trimmingCharacters(in: .whitespacesAndNewlines)),
                   seconds.isFinite, seconds >= 0 {
                    result[key] = .number(seconds)
                }
            }
            return result.isEmpty ? nil : .object(result)
        }
    }

    struct Charge: Decodable {
        let chargeType, cashType, amount, currency, packageType, listPrice: String?

        var metadata: JSONValue {
            let fields = ["chargeType": chargeType, "cashType": cashType, "amount": amount,
                          "currency": currency, "packageType": packageType, "listPrice": listPrice]
            return .object(fields.compactMapValues { $0.map(JSONValue.string) })
        }
    }

    let id, status: String
    let message, externalId: String?
    let createTime, updateTime: Double?
    let outputs: [Output]?
    let usage: Usage?
    let billing: [Charge]?

    var errorMessage: String { message.flatMap { $0.isEmpty ? nil : $0 } ?? "Unknown error" }

    var metadata: [String: JSONValue] {
        var result: [String: JSONValue] = ["taskId": .string(id)]
        if let billing, !billing.isEmpty { result["billing"] = .array(billing.map(\.metadata)) }
        return result
    }

    func files(_ type: String) -> [(output: Output, url: String)] {
        (outputs ?? []).compactMap { output in
            guard output.type == type, let url = output.url, !url.isEmpty else { return nil }
            return (output, url)
        }
    }
}

extension KlingAIModelConfiguration {
    func createTask(path: String, model: String, provider: String, body: JSONValue, headers: [String: String],
                    signal: AIAbortSignal?) async throws -> (id: String, metadata: AIResponseMetadata) {
        try signal?.throwIfAborted()
        let response = try await transport.send(request(path: path, modelID: model, body: body, headers: headers, abortSignal: signal))
        let envelope = try KlingTaskEnvelope<KlingCreatedTask>.decode(response, provider: provider)
        guard envelope.code == 0 else {
            let kind = provider == "klingai.video" ? "video" : "image"
            throw AIError.invalidResponse(provider: provider, message: "KlingAI \(kind) generation failed (code \(NSNumber(value: envelope.code))): \(envelope.message)")
        }
        guard let id = envelope.data?.id, !id.isEmpty else {
            throw AIError.invalidResponse(provider: provider, message: "No task id returned from KlingAI API. Response: \(response.bodyText)")
        }
        return (id, aiResponseMetadata(from: try response.jsonValue(), response: response, modelID: model))
    }

    func queryTask(_ id: String, provider: String, headers extra: [String: String], signal: AIAbortSignal?,
                   timeout: AIAbortSignal? = nil) async throws -> (task: KlingTask?, code: Double, message: String, response: AIHTTPResponse) {
        let url = try providerURL("\(baseURL)/tasks", queryParams: ["task_ids": id])
        let client: any AITransport
        if let timeout {
            client = KlingPollTransport(transport: transport, timeout: timeout)
        } else {
            client = transport
        }
        let response = try await downloadURL(url.absoluteString, transport: client,
            headers: headers.mergingHeaders(extra), abortSignal: signal, trustedOrigin: baseURL, credentialedOrigin: baseURL)
        let envelope = try KlingTaskEnvelope<[KlingTask]>.decode(response, provider: provider)
        return (envelope.data?.first { $0.id == id }, envelope.code, envelope.message, response)
    }
}

// A transport may return a provider failure while its deadline fires. Let the caller
// inspect that response before treating the next poll or delay as timed out.
private struct KlingPollTransport: AITransport {
    let transport: any AITransport
    let timeout: AIAbortSignal

    private func timed(_ request: AIHTTPRequest) throws -> AIHTTPRequest {
        try timeout.throwIfAborted()
        var request = request
        request.abortSignal = mergeAbortSignals(request.abortSignal, timeout)
        return request
    }

    func send(_ request: AIHTTPRequest) async throws -> AIHTTPResponse {
        try await transport.send(timed(request))
    }

    func sendValidatedDownload(_ request: AIHTTPRequest) async throws -> AIHTTPResponse {
        try await transport.sendValidatedDownload(timed(request))
    }
}

func klingRequestOptions(_ options: [String: JSONValue], webhook: String? = nil) -> JSONValue? {
    var result: [String: JSONValue] = [:]
    result["callback_url"] = options["callbackUrl"] ?? webhook.map(JSONValue.string)
    result["external_task_id"] = options["externalTaskId"]
    if let watermark = options["watermarkEnabled"] { result["watermark_info"] = ["enabled": watermark] }
    return result.isEmpty ? nil : .object(result)
}

func klingOptions(_ input: [String: JSONValue], image: Bool) throws -> [String: JSONValue] {
    let options = input.filter { $0.value != .null }
    func invalid(_ key: String) -> AIError {
        .invalidArgument(argument: "providerOptions.klingai.\(key)", message: "Invalid KlingAI \(key) option.")
    }
    let enums: [String: [String]] = image ? [
        "resolution": ["2k", "4k", "8k"], "resultType": ["single", "series"],
        "aspectRatio": ["16:9", "9:16", "1:1", "4:3", "3:4", "3:2", "2:3", "21:9", "auto"]
    ] : [
        "resolution": ["480p", "720p", "1080p", "4k"], "promptMode": ["director", "precision"], "audio": ["native", "original"],
        "aspectRatio": ["21:9", "16:9", "9:16", "1:1", "4:3", "3:4", "adaptive"],
        "endpoint": ["text-to-video", "image-to-video", "omni-video", "draft-to-video"], "referenceVideoType": ["feature", "base"]
    ]
    for (key, value) in options {
        if let allowed = enums[key], !allowed.contains(value.stringValue ?? "") { throw invalid(key) }
        switch key {
        case "pollIntervalMs", "pollTimeoutMs":
            guard let ms = value.doubleValue, ms.isFinite, ms > 0, ms < Double(Int.max) else { throw invalid(key) }
        case "callbackUrl", "externalTaskId", "draftId":
            guard value.stringValue != nil else { throw invalid(key) }
        case "watermarkEnabled":
            guard value.boolValue != nil else { throw invalid(key) }
        case "elements":
            guard let entries = value.arrayValue, entries.allSatisfy({
                $0["elementId"]?.stringValue != nil && $0["id"]?.stringValue != nil
            }) else { throw invalid(key) }
        case "fileIds" where image:
            guard let ids = value.arrayValue, ids.allSatisfy({ $0.stringValue != nil }) else { throw invalid(key) }
        case "seriesAmount" where image:
            if value == "auto" { continue }
            guard let n = value.doubleValue, n.rounded() == n, (2...10).contains(n) else { throw invalid(key) }
        case "contents" where !image:
            guard let entries = value.arrayValue else { throw invalid(key) }
            for item in entries {
                switch item["type"]?.stringValue {
                case "prompt": guard item["text"]?.stringValue != nil else { throw invalid(key) }
                case "element": guard item["elementId"]?.stringValue != nil, item["id"]?.stringValue != nil else { throw invalid(key) }
                case "first_frame", "middle_frame", "last_frame", "refer_image", "feature_video", "base_video":
                    guard item["url"]?.stringValue != nil else { throw invalid(key) }
                    if let id = item["id"], id != .null, id.stringValue == nil { throw invalid(key) }
                default: throw invalid(key)
                }
            }
        default: break
        }
    }
    return options
}
