import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIKlingAI

// Fixtures retain the literal inputs and expected wire bodies from @ai-sdk/klingai 4.0.96.
private func fixture(_ name: String) throws -> JSONValue {
    let url = try #require(Bundle.module.url(forResource: name, withExtension: "json"))
    return try decodeJSONBody(Data(contentsOf: url))
}

private func response(_ value: JSONValue?) throws -> AIHTTPResponse {
    AIHTTPResponse(statusCode: 200, headers: ["content-type": "application/json"], body: try encodeJSONBody(#require(value)))
}

private func input(_ file: JSONValue) -> ImageInputFile {
    if let url = file["url"]?.stringValue {
        return ImageInputFile(url: url, mediaType: file["mediaType"]?.stringValue)
    }
    let bytes = file["data"]?.arrayValue?.compactMap { $0.intValue.flatMap(UInt8.init(exactly:)) } ?? []
    return ImageInputFile(data: Data(bytes), mediaType: file["mediaType"]?.stringValue ?? "image/png",
                          providerOptions: file["providerOptions"]?.objectValue ?? [:])
}

private let base = "https://api-singapore.klingai.com"
private let timestamp = Date(timeIntervalSince1970: 1_796_083_200)
private let imageID = "kling-image-4.0"
private let imageBytes = Data([137, 80, 78, 71, 1, 2, 3])
private let imageResult = AIHTTPResponse(statusCode: 200, headers: ["content-type": "image/png"], body: imageBytes)
private let redirect = AIHTTPResponse(statusCode: 302, headers: ["Location": "http://169.254.169.254/latest/meta-data/"], body: Data())
private let videoOperation: JSONValue = ["taskId": "v4-task-987", "endpointPath": "/omni-video/kling-4.0", "apiVersion": "v4"]

private func provider(_ transport: any AITransport, url: String? = nil) throws -> KlingAIProvider {
    var settings = KlingAIProviderSettings(apiKey: "test-api-key", baseURL: url, environment: [:], transport: transport)
    settings.currentDate = { timestamp }
    return try KlingAIProvider(configuration: settings)
}

private func video(_ transport: any AITransport, id: String = "kling-4.0", url: String? = nil) throws -> any AsyncVideoModel {
    try #require(try provider(transport, url: url).videoModel(id) as? any AsyncVideoModel)
}

@Test func klingV4AuthenticationAndAliases() async throws {
    let missing = AIError.missingAPIKey(provider: "klingai", environmentVariables: ["KLINGAI_API_KEY"])
    let transport = RecordingTransport(response: jsonResponse("{}"))
    for settings in [
        KlingAIProviderSettings(accessKey: "ak", secretKey: "sk", environment: [:], transport: transport),
        KlingAIProviderSettings(environment: ["KLINGAI_ACCESS_KEY": "ak", "KLINGAI_SECRET_KEY": "sk"], transport: transport)
    ] {
        #expect(throws: missing) { try resolveKlingAIAuth(settings: settings, apiKeyOnly: true) }
        let client = try KlingAIProvider(configuration: settings)
        await #expect(throws: missing) { try await client.image(imageID).generateImage(.init(prompt: "test")) }
        let model = try #require(try client.videoModel("kling-4.0") as? any AsyncVideoModel)
        await #expect(throws: missing) { try await model.startVideoGeneration(.init(request: .init(prompt: "test"))) }
    }
    #expect(await transport.requests().isEmpty)
    let env = ["KLINGAI_API_KEY": "env-api-key"]
    #expect(try resolveKlingAIAuth(settings: .init(accessKey: "ak", secretKey: "sk", environment: env), apiKeyOnly: true) == .bearerToken("env-api-key"))
    #expect(try resolveKlingAIAuth(settings: .init(apiKey: "explicit-api-key", environment: env), apiKeyOnly: true) == .bearerToken("explicit-api-key"))
    #expect(try resolveKlingAIAuth(settings: .init(environment: env), apiKeyOnly: true) == .bearerToken("env-api-key"))
    let client = try provider(transport)
    #expect(client.supportedCapabilities == [.image, .video])
    for model in [try client.image(imageID), try client.imageModel(imageID)] {
        #expect(model.providerID == "klingai.image")
        #expect(model.modelID == imageID)
        #expect(model.maxImagesPerCall == 9)
        #expect(await model.supportsFileInputs == true)
        #expect(await model.supportsMaskInputs == false)
    }
}

@Test(arguments: 0..<4)
func klingV4ImageRequests(_ index: Int) async throws {
    let f = try fixture("klingai-image-model")
    let row = try #require(f["calls"]?[index])
    let args = try #require(row["input"])
    let second = Data([137, 80, 78, 71, 4, 5, 6])
    let series: JSONValue = ["code": 0, "message": "SUCCEED", "data": [
        ["id": "img-task-123", "status": "succeeded", "outputs": [
            ["type": "image", "url": f["TEST_IMAGE_URL_1"]!, "group_id": "grp-1"],
            ["type": "image", "url": f["TEST_IMAGE_URL_2"]!, "group_id": "grp-1"]
        ]]
    ]]
    let transport = RecordingTransport(responses: [
        try response(f["createTaskResponse"]), try response(index == 2 ? series : f["succeededTaskResponse"]),
        imageResult, AIHTTPResponse(statusCode: 200, headers: ["content-type": "image/png"], body: second)
    ])
    let model = try provider(transport).imageModel(imageID)
    let result = try await model.generateImage(.init(
        prompt: try #require(args["prompt"]?.stringValue), size: args["size"]?.stringValue,
        aspectRatio: args["aspectRatio"]?.stringValue, seed: args["seed"]?.intValue, count: args["n"]?.intValue,
        files: (args["files"]?.arrayValue ?? []).map(input), providerOptions: args["providerOptions"]?.objectValue ?? [:]))
    let requests = await transport.requests()
    try #require(requests.count == (index == 2 ? 4 : 3))
    #expect(requests[0].url.absoluteString == base + "/image-generation/kling-4.0")
    #expect(try decodeJSONBody(#require(requests[0].body)) == row["expected"])
    #expect(requests[1].url.absoluteString == base + "/tasks?task_ids=img-task-123")
    #expect(requests[2].url.absoluteString == f["TEST_IMAGE_URL_1"]?.stringValue)
    #expect(requests.prefix(2).allSatisfy { $0.headers["authorization"] == "Bearer test-api-key" })
    #expect(requests.dropFirst(2).allSatisfy { $0.headers["authorization"] == nil })
    #expect(result.base64Images == (index == 2 ? [imageBytes, second] : [imageBytes]).map { $0.base64EncodedString() })
    #expect(result.responseMetadata.timestamp == timestamp)
    #expect(result.responseMetadata.modelID == imageID)
    let expectedWarnings = [[], [], ["n"], ["size", "seed", "aspectRatio"]]
    #expect(result.warnings.map(\.feature) == expectedWarnings[index])
    #expect(result.warnings.allSatisfy { $0.type == "unsupported" })
    let details = result.providerMetadata["klingai"]
    switch index {
    case 0: #expect(JSONValue.object(result.providerMetadata) == row["metadata"])
    case 1:
        #expect(details?["inputReferenceCount"] == 3)
        #expect(details?["images"]?[0]?["inputReferenceCount"] == 3)
    case 2: #expect(details?["images"] == row["metadata"])
    default: break
    }
}

@Test(arguments: 0..<17)
func klingV4VideoStart(_ index: Int) async throws {
    let data = try fixture("klingai-v4-video")
    let row = try #require(data["calls"]?[index])
    let args = try #require(row["input"])
    let model = try #require(row["model"]?.stringValue)
    let transport = RecordingTransport(response: index == 16
        ? jsonResponse(#"{"code":0,"message":"SUCCEED","data":{"task_id":"legacy-123"}}"#)
        : try response(data["createV4TaskResponse"]))
    let frames = (args["frameImages"]?.arrayValue ?? []).map { entry in
        VideoFrameImage(image: input(entry["image"]!), frameType: VideoFrameType(rawValue: entry["frameType"]!.stringValue!)!)
    }
    let request = VideoGenerationRequest(prompt: try #require(args["prompt"]?.stringValue),
        aspectRatio: args["aspectRatio"]?.stringValue, durationSeconds: args["duration"]?.doubleValue,
        image: args["image"].map(input), frameImages: frames,
        inputReferences: (args["inputReferences"]?.arrayValue ?? []).map(input),
        resolution: args["resolution"]?.stringValue, generateAudio: args["generateAudio"]?.boolValue,
        count: args["n"]?.intValue, providerOptions: args["providerOptions"]?.objectValue ?? [:])
    let result = try await video(transport, id: model).startVideoGeneration(.init(request: request, webhookURL: args["webhookUrl"]?.stringValue))
    let sent = try #require(await transport.requests().first)
    let body = try decodeJSONBody(#require(sent.body))
    if index == 16 {
        for (key, value) in try #require(row["expected"]?.objectValue) { #expect(body[key] == value) }
        #expect(result.operation["apiVersion"] == nil)
        return
    }
    let routes = ["text", "image", "omni", "omni", "image", "text", "text", "text", "image", "image",
                  "image", "image", "text", "omni", "text", "text"]
    let route = routes[index] == "omni" ? "omni-video" : routes[index] + "-to-video"
    let path = "/\(route)/\(model)"
    #expect(sent.url.absoluteString == base + path)
    if let expected = row["expected"] { #expect(body == expected) }
    #expect(result.operation == ["taskId": "v4-task-987", "endpointPath": .string(path), "apiVersion": "v4"])
    let warnings = [5: ["resolution"], 7: ["generateAudio", "providerOptions.klingai.mode"], 9: ["frameImages"],
                    10: ["providerOptions.klingai.contents.middle_frame", "providerOptions.klingai.contents.last_frame"],
                    11: ["providerOptions.klingai.imageTail"], 14: ["aspectRatio"]]
    #expect(result.warnings.map(\.feature) == (warnings[index] ?? []))
    #expect(result.warnings.allSatisfy { $0.type == "unsupported" })
}

@Test func klingV45PreviewDraftAndFinalVideo() async throws {
    let created = try response(fixture("klingai-v4-video")["createV4TaskResponse"])
    let transport = RecordingTransport(responses: [created, created, created])
    let model = try video(transport, id: "kling-4.5-preview")
    let draft = try await model.startVideoGeneration(.init(request: .init(
        prompt: "A city", aspectRatio: "adaptive", durationSeconds: 45, resolution: "848x480",
        providerOptions: ["klingai": ["promptMode": "precision"]]
    )))
    #expect(draft.warnings.isEmpty)
    let final = try await model.startVideoGeneration(.init(request: .init(
        prompt: "", resolution: "1920x1080", providerOptions: ["klingai": ["draftId": " draft-1 "]]
    )))
    #expect(final.warnings.isEmpty)
    let ignored = try await model.startVideoGeneration(.init(request: .init(
        prompt: "", providerOptions: ["klingai": ["draftId": "draft-1", "resolution": "480p"]]
    )))
    #expect(ignored.warnings.map(\.feature) == ["resolution"])
    let requests = await transport.requests()
    #expect(requests.map(\.url.path) == ["/text-to-video/kling-4.5-preview", "/draft-to-video/kling-4.5-preview", "/draft-to-video/kling-4.5-preview"])
    let bodies = try requests.map { try decodeJSONBody(#require($0.body)) }
    #expect(bodies[0] == ["prompt": "A city", "settings": ["resolution": "480p", "aspect_ratio": "adaptive", "duration": 45, "prompt_mode": "precision"]])
    #expect(bodies[1] == ["draft_id": "draft-1", "settings": ["resolution": "1080p"]])
    #expect(bodies[2] == ["draft_id": "draft-1"])
}

@Test func klingV45PreviewRejectsUnsupportedEndpointsAndFrames() async throws {
    let transport = RecordingTransport(response: jsonResponse("{}"))
    let model = try video(transport, id: "kling-4.5-preview")
    for options: JSONValue in [["endpoint": "omni-video"], ["draftId": "  "], ["endpoint": "draft-to-video"], ["resolution": "4k"]] {
        await #expect(throws: AIError.self) {
            try await model.startVideoGeneration(.init(request: .init(prompt: "", providerOptions: ["klingai": options])))
        }
    }
    await #expect(throws: AIError.self) {
        try await model.startVideoGeneration(.init(request: .init(prompt: "test", frameImages: [
            .init(image: .init(url: "https://example.com/end.png"), frameType: .lastFrame)
        ])))
    }
    #expect(await transport.requests().isEmpty)
}

@Test func klingV4VideoStatus() async throws {
    let fixture = try fixture("klingai-v4-video")
    let transport = RecordingTransport(response: try response(fixture["succeededV4TaskResponse"]))
    let model = try video(transport)
    let status = try await model.videoGenerationStatus(.init(operation: videoOperation))
    #expect(await transport.requests().first?.url.absoluteString == base + "/tasks?task_ids=v4-task-987")
    guard case let .completed(result) = status else { Issue.record("Expected video completion"); return }
    let url = "https://cdn.klingai.example/output/video-4.0.mp4"
    #expect(result.urls == [url])
    #expect(result.mediaType == "video/mp4")
    let expected: JSONValue = [
        "taskId": "v4-task-987", "videos": [["id": "vid-001", "url": .string(url),
            "watermarkUrl": "https://cdn.klingai.example/output/video-4.0-wm.mp4", "duration": "5.04"]],
        "usage": ["inputDuration": 6.25, "outputDuration": 5],
        "billing": [["chargeType": "unit", "amount": "10.125", "packageType": "video"]]
    ]
    #expect(result.providerMetadata == ["klingai": expected])
    for state in ["submitted", "processing", "failed", "cancelled", "empty", "mismatched"] {
        let task: JSONValue = ["id": state == "mismatched" ? "other" : "v4-task-987",
            "status": .string(state), "message": "Content moderation failed"]
        let response = try response(["code": 0, "message": "SUCCEED", "data": .array(state == "empty" ? [] : [task])])
        let status = try await video(RecordingTransport(response: response)).videoGenerationStatus(.init(operation: videoOperation))
        switch status {
        case .pending: #expect(["submitted", "processing"].contains(state))
        case .failed(let message, _, _):
            #expect(["failed", "cancelled", "empty", "mismatched"].contains(state))
            #expect(message.contains("v4-task-987"))
            if state == "failed" { #expect(message.contains("Content moderation failed")) }
            if state == "cancelled" { #expect(message.contains("cancelled")) }
        case .completed: Issue.record("Unexpected success for \(state)")
        }
    }
    let unsafe = RecordingTransport(response: redirect)
    await #expect(throws: blockedRedirect) {
        try await video(unsafe, url: "http://localhost:3000").videoGenerationStatus(.init(operation: videoOperation))
    }
    await #expect(throws: AIError.unsupportedModel(provider: "klingai", capability: .video, modelID: imageID)) {
        try await video(transport, id: imageID).startVideoGeneration(.init(request: .init(prompt: "test")))
    }
}

private let blockedRedirect = AIError.invalidArgument(argument: "url", message: "URL with IP address 169.254.169.254 is not allowed.")

@Test func klingV4ImagePollingAndAbortSignal() async throws {
    let f = try fixture("klingai-image-model")
    let missing = jsonResponse(#"{"code":0,"message":"SUCCEED","data":[]}"#)
    let processing = jsonResponse(#"{"code":0,"message":"SUCCEED","data":[{"id":"img-task-123","status":"processing"}]}"#)
    let submitted = jsonResponse(#"{"code":0,"message":"SUCCEED","data":[{"id":"img-task-123","status":"submitted"}]}"#)
    for (prompt, polls) in [("A quiet forest", [processing]), ("A flower", [missing, missing]), ("A quiet pond", []),
                            ("Consecutive misses reset", [missing, missing, submitted, missing, missing])] {
        let responses = [try response(f["createTaskResponse"])] + polls + [try response(f["succeededTaskResponse"]), imageResult]
        let transport = RecordingTransport(responses: responses)
        let controller = AIAbortController()
        let model = try provider(transport).imageModel("kling-4.0")
        let result = try await model.generateImage(.init(prompt: prompt, providerOptions: ["klingai": ["pollIntervalMs": 1]],
                                                        abortSignal: controller.signal))
        let requests = await transport.requests()
        #expect(requests.first?.url.absoluteString == base + "/image-generation/kling-4.0")
        #expect(requests.filter { $0.url.path == "/tasks" }.count == polls.count + 1)
        #expect(result.base64Images == [imageBytes.base64EncodedString()])
    }
}

@Test func klingV4ImageFailures() async throws {
    let f = try fixture("klingai-image-model")
    let created = try response(f["createTaskResponse"])
    let success = try response(f["succeededTaskResponse"])
    let local = RecordingTransport(response: created)
    let model = try provider(local).imageModel(imageID)
    await #expect(throws: AIError.invalidArgument(argument: "mask", message: "KlingAI image masks are not supported.")) {
        try await model.generateImage(.init(prompt: "Edit", mask: .init(url: "https://example.com/mask.png")))
    }
    await #expect(throws: AIError.invalidArgument(argument: "prompt", message: "KlingAI image generation requires a non-empty prompt.")) {
        try await model.generateImage(.init(prompt: "   "))
    }
    #expect(await local.requests().isEmpty)
    let missing = jsonResponse(#"{"code":0,"message":"SUCCEED","data":[]}"#)
    let failed = jsonResponse(#"{"code":0,"message":"SUCCEED","data":[{"id":"img-task-123","status":"failed","message":"Content safety policy triggered"}]}"#)
    let cancelled = jsonResponse(#"{"code":0,"message":"SUCCEED","data":[{"id":"img-task-123","status":"cancelled"}]}"#)
    for (prompt, reply, count, message) in [
        ("A flower", missing, 3, "Task img-task-123 not found in KlingAI image status response."),
        ("Blocked", failed, 1, "Image generation failed for task img-task-123: Content safety policy triggered"),
        ("Cancelled", cancelled, 1, "Unexpected status \"cancelled\" for KlingAI image task img-task-123.")
    ] {
        let transport = RecordingTransport(responses: [created, reply])
        let model = try provider(transport).imageModel(imageID)
        await #expect(throws: AIError.invalidResponse(provider: "klingai.image", message: message)) {
            try await model.generateImage(.init(prompt: prompt, providerOptions: ["klingai": ["pollIntervalMs": 1]]))
        }
        #expect(await transport.requests().count == count + 1)
    }
    let unsafe = RecordingTransport(responses: [created, success, redirect])
    await #expect(throws: blockedRedirect) {
        try await provider(unsafe).imageModel(imageID).generateImage(.init(prompt: "Test redirect guard"))
    }
    #expect(await unsafe.requests().count == 3)
    let tooBig = AIHTTPResponse(statusCode: 200, headers: ["content-type": "image/png", "content-length": String(101 * 1024 * 1024)], body: Data([1]))
    let oversized = RecordingTransport(responses: [created, success, tooBig])
    await #expect(throws: AIDownloadError.self) {
        try await provider(oversized).imageModel(imageID).generateImage(.init(prompt: "Oversized image"))
    }
}

private struct SlowFailure: FixtureDownloadTransport {
    let created: AIHTTPResponse
    func send(_ request: AIHTTPRequest) async throws -> AIHTTPResponse {
        if request.url.path.hasPrefix("/image-generation/") { return created }
        try await Task.sleep(nanoseconds: 25_000_000)
        return jsonResponse(#"{"code":0,"message":"SUCCEED","data":[{"id":"img-task-123","status":"failed","message":"Provider rejected prompt"}]}"#)
    }
}

@Test func klingV4ProviderFailureWinsAgainstExpiredTimer() async throws {
    let transport = SlowFailure(created: try response(fixture("klingai-image-model")["createTaskResponse"]))
    let model = try provider(transport).imageModel(imageID)
    let expected = AIError.invalidResponse(provider: "klingai.image", message: "Image generation failed for task img-task-123: Provider rejected prompt")
    await #expect(throws: expected) {
        try await model.generateImage(.init(prompt: "Slow fail", providerOptions: ["klingai": ["pollIntervalMs": 1, "pollTimeoutMs": 5]]))
    }
}
