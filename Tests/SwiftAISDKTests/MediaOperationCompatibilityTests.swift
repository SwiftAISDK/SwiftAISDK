import Foundation
import Testing
@testable import SwiftAISDK

@Test func alibabaHappyWanResumeUsesNativeTaskAndFormat() async throws {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"output":{"task_id":"task-abc-123","task_status":"PENDING"}}"#),
        jsonResponse(#"{"output":{"task_id":"task-abc-123","task_status":"SUCCEEDED","video_url":"https://example.com/out.mov","output_format":"MOV","last_frame_url":"https://example.com/last.jpg"},"usage":{"output_format":"mp4"}}"#)
    ])
    let provider = try AIProviders.alibaba(settings: ProviderSettings(apiKey: "test-key", transport: transport))
    let model = try #require(try provider.videoModel("happywan-prime-us") as? any AsyncVideoModel)
    let start = try await model.startVideoGeneration(.init(request: .init(
        prompt: "Extend the clip",
        inputReferences: [.init(url: "https://example.com/asset", mediaType: "video/mp4")],
        providerOptions: ["alibaba": ["referenceTaskType": "extend", "returnLastFrame": true, "outputFormat": "mov"]]
    )))
    let operation = try decodeJSONBody(encodeJSONBody(start.operation))
    guard case .completed(let result) = try await model.videoGenerationStatus(.init(operation: operation)) else {
        Issue.record("Expected completed video")
        return
    }
    #expect(result.mediaType == "video/quicktime")
    #expect(result.providerMetadata["alibaba"]?["lastFrameUrl"] == "https://example.com/last.jpg")
    let calls = await transport.requests()
    try #require(calls.count == 2)
    let body = try decodeJSONBody(#require(calls[0].body))
    #expect(body["input"]?["media"] == [["type": "reference_video", "url": "https://example.com/asset"]])
    #expect(body["parameters"] == ["reference_task_type": "extend", "output_format": "mov", "return_last_frame": true])
    #expect(calls[1].url.absoluteString == "https://dashscope-intl.aliyuncs.com/api/v1/tasks/task-abc-123")
}

@Test func blackForestLabsFlux31UsesTypedReferences() async throws {
    let transport = RecordingTransport(response: jsonResponse(#"{"id":"req-123","polling_url":"https://api.example.com/poll"}"#))
    let provider = try AIProviders.blackForestLabs(settings: ProviderSettings(apiKey: "test-key", transport: transport))
    let model = try #require(try provider.videoModel("flux-3.1-video") as? any AsyncVideoModel)
    let start = try await model.startVideoGeneration(.init(request: .init(
        prompt: "A paper lantern",
        inputReferences: [.init(url: "https://example.com/sample", mediaType: "audio/mpeg")],
        resolution: "2560x1440", providerOptions: ["blackForestLabs": ["mode": "fast"]]
    )))
    #expect(start.operation["requestId"] == "req-123")
    let calls = await transport.requests()
    try #require(calls.count == 1)
    let body = try decodeJSONBody(#require(calls[0].body))
    #expect(body == [
        "prompt": "A paper lantern", "mode": "fast", "resolution": "qhd",
        "references": [["type": "audio", "url": "https://example.com/sample"]]
    ])
}
