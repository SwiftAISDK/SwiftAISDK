import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIBlackForestLabs

// @ai-sdk/black-forest-labs 2.0.96, black-forest-labs-video-model.test.ts
private let prompt = "A white kitten chases a butterfly across a sunlit garden."
private let first = ImageInputFile(url: "https://cdn.example.com/first.png", mediaType: "image/png")
private let last = ImageInputFile(url: "https://cdn.example.com/last.png", mediaType: "image/png")
private let clip = ImageInputFile(url: "https://cdn.example.com/clip.mp4", mediaType: "video/mp4")

private func render(_ request: VideoGenerationRequest, model: String = "flux-3.1-video") async throws -> (JSONValue, [AIWarning]) {
    let transport = RecordingTransport(responses: [
        jsonResponse(#"{"id":"req-123","polling_url":"https://api.example.com/poll","cost":0.42,"input_mp":1.23,"output_mp":4.56}"#),
        jsonResponse(#"{"status":"Ready","result":{"sample":"https://api.example.com/output/video-001.mp4","seed":7,"duration":8}}"#)
    ])
    let provider = try AIProviders.blackForestLabs(configuration: .init(apiKey: "test-key", baseURL: "https://api.example.com/v1", transport: transport))
    var request = request
    request.extraBody = ["pollIntervalMillis": 1, "pollTimeoutMillis": 5000]
    let result = try await provider.videoModel(model).generateVideo(request)
    let calls = await transport.requests()
    try #require(calls.count == 2)
    #expect(calls[0].url.absoluteString == "https://api.example.com/v1/\(model)")
    #expect(calls[1].url.absoluteString == "https://api.example.com/poll?id=req-123")
    #expect(result.urls == ["https://api.example.com/output/video-001.mp4"])
    return (try decodeJSONBody(#require(calls[0].body)), result.warnings)
}

@Test func flux31AndLegacyVideoOptions() async throws {
    let fast: [String: JSONValue] = ["blackForestLabs": ["mode": "fast"]]
    let legacy = try await render(.init(prompt: prompt, providerOptions: fast), model: "flux-3-video")
    #expect(legacy.0 == ["prompt": .string(prompt), "mode": "t2v"])
    #expect(legacy.1 == [.init(type: "unsupported", feature: "mode", message: "FLUX 3 video does not support mode. Use providerOptions.blackForestLabs.draft for a fast preview. The mode option was ignored.")])
    let transport = RecordingTransport(response: jsonResponse("{}"))
    let client = try AIProviders.blackForestLabs(configuration: .init(apiKey: "test-key", transport: transport))
    await #expect(throws: AIError.self) {
        try await client.videoModel("flux-3-video").generateVideo(.init(prompt: prompt, providerOptions: ["blackForestLabs": ["resolution": "uhd"]]))
    }
    #expect(await transport.requests().isEmpty)
    let simple = try await render(.init(prompt: prompt))
    #expect(simple.0 == ["prompt": .string(prompt)])
    #expect(simple.1.isEmpty)
    let custom = try await render(.init(prompt: prompt, aspectRatio: "9:21", durationSeconds: 6,
        providerOptions: ["blackForestLabs": ["mode": "fast", "resolution": "uhd", "safetyTolerance": 6]]))
    #expect(custom.0 == ["prompt": .string(prompt), "mode": "fast", "aspect_ratio": "9:21", "duration": 6, "resolution": "uhd", "safety_tolerance": 6])
    #expect(custom.1.isEmpty)
    let future = try await render(.init(prompt: prompt, providerOptions: fast), model: "flux-3.2-video")
    #expect(future.0 == ["prompt": .string(prompt), "mode": "fast"])
    let ignored = try await render(.init(prompt: prompt, generateAudio: false, providerOptions: [
        "blackForestLabs": ["keyframes": ["https://cdn.example.com/a.png"], "draft": true, "draftCache": "YmluYXJ5"]
    ]))
    #expect(ignored.0 == ["prompt": .string(prompt)])
    #expect(ignored.1.map(\.feature) == ["generateAudio", "keyframes", "draft", "draftCache"])
}

@Test func flux31VideoResolutions() async throws {
    for (resolution, tier) in [("1440x1440", "fhd"), ("2560x1440", "qhd")] {
        let result = try await render(.init(prompt: prompt, resolution: resolution))
        #expect(result.0["resolution"] == .string(tier))
        #expect(result.1.isEmpty)
    }
    let mapped = try await render(.init(prompt: prompt, resolution: "1920x1088"))
    #expect(mapped.0["resolution"] == "fhd")
    #expect(mapped.1 == [.init(type: "compatibility", feature: "resolution", message: #"FLUX 3.1 video renders at "hd", "fhd", "qhd", or "uhd"; the requested resolution "1920x1088" was mapped to "fhd"."#)])
}

@Test func flux31VideoFramesAndReferences() async throws {
    let bytes = Data([97, 98, 99])
    let start = try await render(.init(prompt: prompt, image: .init(data: bytes, mediaType: "image/png")))
    #expect(start.0 == ["prompt": .string(prompt), "start_frame": "YWJj"])
    let frames = try await render(.init(prompt: prompt, frameImages: [
        .init(image: first, frameType: .firstFrame), .init(image: last, frameType: .lastFrame)
    ]))
    #expect(frames.0 == ["prompt": .string(prompt), "start_frame": .string(first.url!)])
    #expect(frames.1 == [.init(type: "unsupported", feature: "frameImages", message: "FLUX 3.1 video does not support a last_frame. The last_frame was ignored.")])
    let ordered = try await render(.init(prompt: prompt, inputReferences: [first, clip, .init(data: bytes, mediaType: "audio/mpeg")]))
    let expected: JSONValue = ["prompt": .string(prompt), "references": [
        ["type": "image", "url": .string(first.url!)], ["type": "video", "url": .string(clip.url!)],
        ["type": "audio", "base64": "data:audio/mpeg;base64,YWJj"]
    ]]
    #expect(ordered.0 == expected)
    #expect(ordered.1.isEmpty)
    let untyped = try await render(.init(prompt: prompt, inputReferences: [.init(url: "https://cdn.example.com/untyped")]))
    #expect(untyped.0 == ["prompt": .string(prompt), "references": [["type": "image", "url": "https://cdn.example.com/untyped"]]])
    #expect(untyped.1 == [.init(type: "compatibility", feature: "inputReferences", message: "FLUX 3.1 video needs the type of each reference, so the reference with no mediaType was sent as an image. Pass { url, mediaType } to send a video or audio reference.")])
    let combined = try await render(.init(prompt: prompt, image: first, inputReferences: [clip]))
    #expect(combined.0 == frames.0)
    #expect(combined.1 == [.init(type: "unsupported", feature: "inputReferences", message: "FLUX 3.1 video cannot combine a start frame with references. The references were ignored.")])
}
