import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIMeta

private let prompt = "A lighthouse keeper climbs the spiral stairs at dawn."
private let operation: JSONValue = ["videoId": "video_abc123", "referenceVideoCount": 0, "hasPreviousVideo": false]
private let queued: JSONValue = [
    "type": "video", "id": "video_abc123", "object": "video", "model": "muse-video-2.0",
    "status": "queued", "progress": 0, "created_at": 1797465600, "size": "1280x720", "seconds": "10"
]
private let bytes = Data([0, 0, 0, 0x18, 0x66, 0x74, 0x79, 0x70])
private let mp4 = AIHTTPResponse(statusCode: 200, headers: ["content-type": "video/mp4"], body: bytes)
private let usage: JSONValue = ["output_video_seconds": 4, "input_video_seconds": 0, "input_images": 0]

private func job(_ changes: [String: JSONValue] = [:], status: Int = 200) throws -> AIHTTPResponse {
    let value = JSONValue.object((queued.objectValue ?? [:]).merging(changes) { _, new in new })
    return .init(statusCode: status, headers: ["x-request-id": "req_status_1"], body: try encodeJSONBody(value))
}

private func completed(_ usage: JSONValue?, seconds: JSONValue = "4") throws -> AIHTTPResponse {
    var fields: [String: JSONValue] = ["status": "completed", "progress": 100, "completed_at": 1797465655, "prompt": .string(prompt), "seconds": seconds]
    fields["usage"] = usage
    return try job(fields)
}

private func video(_ transport: MetaTransport) -> MetaVideoModel { transport.provider().video("muse-video-2.0") }

@Test func metaVideoStart() async throws {
    let transport = MetaTransport(try Array(repeating: job(), count: 9))
    let model = video(transport)
    #expect(model.specificationVersion == "v4")
    #expect(!model.supportsUnaryVideoGeneration)
    let result = try await model.startVideoGeneration(.init(request: .init(
        prompt: prompt, aspectRatio: "16:9", durationSeconds: 4, headers: ["x-custom-header": "custom"]
    )))
    let call = await transport.requests[0]
    #expect(call.url.absoluteString == "https://api.meta.ai/v1/videos")
    #expect(call.headers["authorization"] == "Bearer test-api-key")
    #expect(call.headers["content-type"] == "application/json")
    #expect(call.headers["x-custom-header"] == "custom")
    #expect(call.headers["user-agent"]?.contains("ai-sdk-meta/3.0.10") == true)
    #expect(try await transport.body() == ["model": "muse-video-2.0", "prompt": .string(prompt), "duration": 4, "ratio": "16:9"])
    #expect(result.operation == operation)
    #expect(result.warnings.isEmpty)
    #expect(result.providerMetadata == ["meta": ["id": "video_abc123", "status": "queued", "seconds": 10, "size": "1280x720",
                                                  "createdAt": 1797465600, "referenceVideoCount": 0, "hasPreviousVideo": false]])
    let frames = [("1280x720", "16:9"), ("720x1280", "9:16"), ("960x720", "4:3"), ("720x960", "3:4"), ("720x720", "1:1"), ("1680x720", "21:9")]
    for (index, (size, ratio)) in frames.enumerated() {
        let start = try await model.startVideoGeneration(.init(request: .init(prompt: prompt, resolution: size)))
        #expect(start.warnings.isEmpty)
        #expect(try await transport.body(index + 1) == ["model": "muse-video-2.0", "prompt": .string(prompt), "resolution": "720p", "ratio": .string(ratio)])
    }
    let fixed = try await model.startVideoGeneration(.init(request: .init(prompt: prompt, fps: 24, generateAudio: true)))
    #expect(fixed.warnings.isEmpty)
    let unsupported = try await model.startVideoGeneration(.init(request: .init(
        prompt: prompt, aspectRatio: "adaptive", resolution: "1920x1080", fps: 30, generateAudio: false, seed: 42, count: 2
    )))
    #expect(unsupported.warnings.allSatisfy { $0.type == "unsupported" })
    #expect(unsupported.warnings.map(\.feature) == ["n", "fps", "seed", "generateAudio", "resolution", "aspectRatio"])
    #expect(try await transport.body(8) == ["model": "muse-video-2.0", "prompt": .string(prompt)])
}

@Test func metaVideoReferences() async throws {
    let transport = MetaTransport([try job(), try job()])
    let model = video(transport)
    let options = MetaVideoModelOptions(
        referenceImages: [.fileID("file-img-1"), .imageURL("https://example.com/cat.png")],
        referenceVideos: [.videoID("video_prev_1"), .fileID("file-vid-2"), .videoURL("https://example.com/clip.mp4")],
        referenceAudios: [.fileID("file-aud-1"), .audioURL("https://example.com/voice.wav")],
        previousVideo: .videoID("video_shot_1"), ratio: .portrait, resolution: .hd, safetyIdentifier: "user-hash-123"
    )
    let result = try await model.startVideoGeneration(.init(request: .init(
        prompt: prompt, aspectRatio: "16:9", durationSeconds: 6, resolution: "1280x720", providerOptions: ["meta": options.json]
    )))
    #expect(result.warnings.isEmpty)
    #expect(result.operation == ["videoId": "video_abc123", "referenceVideoCount": 3, "hasPreviousVideo": true])
    #expect(result.providerMetadata["meta"]?["referenceVideoCount"] == 3)
    #expect(result.providerMetadata["meta"]?["hasPreviousVideo"] == true)
    #expect(try await transport.body() == [
        "model": "muse-video-2.0", "prompt": .string(prompt), "duration": 6, "ratio": "9:16", "resolution": "720p",
        "safety_identifier": "user-hash-123", "reference_images": [["file_id": "file-img-1"], ["image_url": "https://example.com/cat.png"]],
        "reference_videos": [["video_id": "video_prev_1"], ["file_id": "file-vid-2"], ["video_url": "https://example.com/clip.mp4"]],
        "reference_audios": [["file_id": "file-aud-1"], ["audio_url": "https://example.com/voice.wav"]], "previous_video": ["video_id": "video_shot_1"]
    ])
    let image = ImageInputFile(data: Data([137, 80, 78, 71]), mediaType: "image/png")
    let mixed = try await model.startVideoGeneration(.init(request: .init(
        prompt: prompt, image: image, frameImages: [.init(image: image, frameType: .firstFrame),
            .init(image: .init(url: "https://example.com/last.png", mediaType: "image/png"), frameType: .lastFrame)],
        inputReferences: [.init(url: "https://example.com/ref-img.png", mediaType: "image/png"),
                          .init(url: "https://example.com/ref-vid.mp4", mediaType: "video/mp4"),
                          .init(url: "https://example.com/ref-aud.wav", mediaType: "audio/wav"),
                          .init(url: "https://example.com/untyped-ref.png"), .init(url: "https://example.com/doc.pdf", mediaType: "application/pdf")],
        providerOptions: ["meta": ["referenceImages": [["fileId": "file-img-extra"]], "referenceVideos": [["videoId": "video_extra"]],
                                   "referenceAudios": [["fileId": "file-aud-extra"]]]]
    )))
    #expect(mixed.operation["referenceVideoCount"] == 2)
    #expect(mixed.warnings.map(\.type) == ["unsupported", "compatibility", "unsupported"])
    #expect(mixed.warnings.map(\.feature) == ["frameImages", "inputReferences", "inputReferences"])
    #expect(try await transport.body(1) == [
        "model": "muse-video-2.0", "prompt": .string(prompt),
        "reference_images": [["image_url": "data:image/png;base64,iVBORw=="], ["image_url": "https://example.com/ref-img.png"],
                             ["image_url": "https://example.com/untyped-ref.png"], ["file_id": "file-img-extra"]],
        "reference_videos": [["video_url": "https://example.com/ref-vid.mp4"], ["video_id": "video_extra"]],
        "reference_audios": [["audio_url": "https://example.com/ref-aud.wav"], ["file_id": "file-aud-extra"]]
    ])
}

@Test func metaVideoPolling() async throws {
    let transport = MetaTransport([try job(), try job(["status": "in_progress"]), try completed(usage), mp4])
    let model = video(transport)
    for status in ["queued", "in_progress"] {
        guard case let .pending(_, metadata, _) = try await model.videoGenerationStatus(.init(operation: operation)) else {
            Issue.record("Expected pending"); return
        }
        #expect(metadata == ["meta": ["id": "video_abc123", "status": .string(status), "seconds": 10, "size": "1280x720",
                                       "createdAt": 1797465600, "referenceVideoCount": 0, "hasPreviousVideo": false]])
    }
    guard case let .completed(result) = try await model.videoGenerationStatus(.init(operation: operation)) else {
        Issue.record("Expected completed"); return
    }
    let calls = await transport.requests
    #expect(calls.count == 4)
    #expect(calls[2].url.absoluteString == "https://api.meta.ai/v1/videos/video_abc123")
    #expect(calls[3].url.absoluteString == "https://api.meta.ai/v1/videos/video_abc123/content")
    #expect(calls[3].headers["authorization"] == "Bearer test-api-key")
    #expect(result.base64Videos == [bytes.base64EncodedString()])
    #expect(result.mediaType == "video/mp4")
    #expect(result.warnings.isEmpty)
    #expect(result.responseMetadata.headers["x-request-id"] == "req_status_1")
    let expected: JSONValue = ["id": "video_abc123", "status": "completed", "seconds": 4, "size": "1280x720",
        "createdAt": 1797465600, "completedAt": 1797465655, "referenceVideoCount": 0, "hasPreviousVideo": false,
        "usage": ["outputVideoSeconds": 4, "inputVideoSeconds": 0, "inputImages": 0]]
    #expect(result.providerMetadata["meta"]?["videos"] == [expected])
    for (key, field) in try #require(expected.objectValue) { #expect(result.providerMetadata["meta"]?[key] == field) }
}

@Test func metaVideoMalformedJobs() async throws {
    let malformed: [JSONValue?] = [nil, "malformed-string", 42, [], ["output_video_seconds": "4", "input_video_seconds": 0],
                                    ["output_video_seconds": -1, "input_video_seconds": 0], ["input_images": "1"]]
    for value in malformed {
        let transport = MetaTransport([try completed(value), mp4])
        guard case let .completed(result) = try await video(transport).videoGenerationStatus(.init(operation: operation)) else {
            Issue.record("Expected completed"); return
        }
        #expect(result.providerMetadata["meta"]?["id"] == "video_abc123")
        #expect(result.providerMetadata["meta"]?["seconds"] == 4)
        #expect(result.providerMetadata["meta"]?["usage"] == nil)
    }
    let invalid: [JSONValue] = ["0", "-4", "4.5", "0x10", "1e2", "04", " 4 ", "", "abc", 0, -4, 4.5]
    for value in invalid {
        let transport = MetaTransport([try completed(usage, seconds: value)])
        await #expect(throws: AIError.self) { _ = try await video(transport).videoGenerationStatus(.init(operation: operation)) }
        #expect(await transport.requests.count == 1)
    }
    let transport = MetaTransport([try job(["status": "cancelled"])])
    for invalidOperation: JSONValue in [.null, [:], ["videoId": ""]] {
        await #expect(throws: AIError.self) { _ = try await video(transport).videoGenerationStatus(.init(operation: invalidOperation)) }
        #expect(await transport.requests.isEmpty)
    }
    await #expect(throws: AIError.self) { _ = try await video(transport).videoGenerationStatus(.init(operation: operation)) }
}

@Test func metaVideoRedirectsAndDelivery() async throws {
    let cdn = "https://cdn.example.com/videos/video_abc123.mp4"
    let storage = "https://storage.example.net/blobs/video_abc123.mp4"
    let transport = MetaTransport([try completed(usage), .init(statusCode: 302, headers: ["location": cdn], body: Data()),
                                  .init(statusCode: 302, headers: ["location": storage], body: Data()), mp4])
    guard case let .completed(result) = try await video(transport).videoGenerationStatus(.init(operation: operation, headers: ["x-custom-header": "secret-header"])) else {
        Issue.record("Expected MP4"); return
    }
    #expect(result.base64Videos == [bytes.base64EncodedString()])
    let calls = await transport.requests
    #expect(calls[1].headers["authorization"] == "Bearer test-api-key")
    #expect(calls[1].headers["x-custom-header"] == "secret-header")
    #expect(calls[2].url.absoluteString == cdn)
    #expect(calls[3].url.absoluteString == storage)
    for call in calls.dropFirst(2) {
        #expect(call.headers["authorization"] == nil)
        #expect(call.headers["x-custom-header"] == nil)
    }
    for (status, message) in [(404, "Video content expired."), (503, "Storage outage.")] {
        let failed = MetaTransport([try completed(["output_video_seconds": 4, "input_video_seconds": 12, "input_images": 1]),
                                    .init(statusCode: status, headers: [:], body: try encodeJSONBody(["error": ["message": .string(message), "type": "invalid_request_error"]]))])
        do {
            _ = try await video(failed).videoGenerationStatus(.init(operation: ["videoId": "video_abc123", "referenceVideoCount": 2, "hasPreviousVideo": true]))
            Issue.record("Expected content delivery failure")
        } catch let failure as MetaVideoContentDeliveryError {
            #expect(failure.code == "content_unavailable")
            #expect(failure.videoID == "video_abc123")
            #expect(failure.statusCode == status)
            #expect(failure.isRetryable == (status == 503))
            #expect(failure.providerMetadata["meta"]?["videos"] == [failure.videoMetadata])
            #expect(failure.videoMetadata["usage"] == ["outputVideoSeconds": 4, "inputVideoSeconds": 12, "inputImages": 1])
            #expect(failure.description.contains(message))
        }
    }
}


@Test func metaVideoFailureAndAbort() async throws {
    let serverError: JSONValue = ["error": ["message": "Reference image rejected by content policy.", "type": "invalid_request_error",
                                            "param": "reference_images", "code": "content_policy_violation"]]
    let transport = MetaTransport([
        .init(statusCode: 400, headers: [:], body: try encodeJSONBody(serverError)), try job(["id": .null])
    ])
    do {
        _ = try await video(transport).startVideoGeneration(.init(request: .init(prompt: prompt)))
        Issue.record("Expected policy failure")
    } catch AIError.apiCall(let error) {
        #expect(error.statusCode == 400)
        #expect(error.message == "Reference image rejected by content policy.")
        #expect(!error.isRetryable)
        #expect(try decodeJSONBody(Data(error.responseBody.utf8)) == serverError)
    }
    await #expect(throws: AIError.self) { _ = try await video(transport).startVideoGeneration(.init(request: .init(prompt: prompt))) }
    let policy: JSONValue = ["code": "content_policy_violation", "retryable": false, "message": "The generated video was blocked by content policy.",
                             "block_reasons": [["rule": "known_entity", "content_type": "known_character"]]]
    let overloaded: JSONValue = ["code": "service_overloaded", "message": "The service is too busy to start the render.", "retryable": true]
    let failures = MetaTransport([try job(["status": "failed", "error": policy]), try job(["status": "failed", "error": overloaded])])
    for (error, expected) in [
        (policy, "Meta video generation failed (code: content_policy_violation, retryable: false): The generated video was blocked by content policy. [block reasons: known_entity/known_character]"),
        (overloaded, "Meta video generation failed (code: service_overloaded, retryable: true): The service is too busy to start the render.")
    ] {
        guard case let .failed(message, metadata, _) = try await video(failures).videoGenerationStatus(.init(operation: operation)) else {
            Issue.record("Expected failure"); return
        }
        #expect(message == expected)
        #expect(metadata["meta"]?["error"]?["code"] == error["code"])
        #expect(metadata["meta"]?["error"]?["retryable"] == error["retryable"])
        if error == policy {
            #expect(metadata["meta"]?["error"]?["blockReasons"] == [["rule": "known_entity", "contentType": "known_character"]])
        }
    }
    let controller = AIAbortController()
    let stalled = StalledMetaVideoTransport()
    let model = createMeta(configuration: .init(apiKey: "test-api-key", transport: stalled)).video("muse-video-2.0")
    let started = try await model.startVideoGeneration(.init(request: .init(prompt: prompt)))
    let task = Task { try await model.videoGenerationStatus(.init(operation: started.operation, abortSignal: controller.signal)) }
    await stalled.waitForContent()
    controller.abort(reason: "The operation was aborted.", reasonName: "AbortError")
    await #expect(throws: AIAbortError(reason: "The operation was aborted.", reasonName: "AbortError")) { _ = try await task.value }
    #expect(await stalled.paths == ["/v1/videos", "/v1/videos/video_abc123", "/v1/videos/video_abc123/content"])
}

private actor StalledMetaVideoTransport: AITransport {
    var paths: [String] = []
    private var waiter: CheckedContinuation<Void, Never>?

    func waitForContent() async {
        if paths.count == 3 { return }
        await withCheckedContinuation { waiter = $0 }
    }

    func send(_ request: AIHTTPRequest) async throws -> AIHTTPResponse {
        paths.append(request.url.path)
        if paths.count == 1 { return try job() }
        if paths.count == 2 { return try completed(usage) }
        waiter?.resume()
        let signal = try #require(request.abortSignal)
        _ = await signal.waitUntilAborted()
        throw AIError.apiCall(provider: "meta.video", statusCode: 503, body: "Body read aborted")
    }
}
