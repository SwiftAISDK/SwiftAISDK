import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIAlibaba

// @ai-sdk/alibaba 2.0.104, alibaba-video-model.test.ts. The fixture contains
// call arguments and assertions from the release, independent of the Swift model.
private func videoFixtures() throws -> JSONValue {
    let url = try #require(Bundle.module.url(forResource: "alibaba-video-model", withExtension: "json"))
    return try decodeJSONBody(Data(contentsOf: url))
}

private func videoModel(_ id: String, _ transport: RecordingTransport) throws -> any AsyncVideoModel {
    let provider = try AIProviders.alibaba(configuration: .init(
        apiKey: "test-api-key", headers: ["Authorization": "Bearer custom-key", "X-Custom": "value"], transport: transport
    ))
    return try #require(try provider.videoModel(id) as? any AsyncVideoModel)
}

private func file(_ value: JSONValue) throws -> ImageInputFile {
    if let url = value["url"]?.stringValue {
        return .init(url: url, mediaType: value["mediaType"]?.stringValue)
    }
    let data: Data
    if let encoded = value["data"]?.stringValue {
        data = try #require(Data(base64Encoded: encoded))
    } else {
        data = try Data(#require(value["data"]?.arrayValue).map { try #require($0.intValue.flatMap(UInt8.init(exactly:))) })
    }
    return .init(data: data, mediaType: try #require(value["mediaType"]?.stringValue))
}

private func videoRequest(_ input: JSONValue) throws -> VideoGenerationRequest {
    let frames = try (input["frameImages"]?.arrayValue ?? []).map { frame in
        let kind = try #require(frame["frameType"]?.stringValue)
        return VideoFrameImage(image: try file(#require(frame["image"])), frameType: try #require(VideoFrameType(rawValue: kind)))
    }
    return VideoGenerationRequest(
        prompt: try #require(input["prompt"]?.stringValue), aspectRatio: input["aspectRatio"]?.stringValue,
        durationSeconds: input["duration"]?.doubleValue, image: try input["image"].map(file),
        frameImages: frames, inputReferences: try (input["inputReferences"]?.arrayValue ?? []).map(file),
        resolution: input["resolution"]?.stringValue, fps: input["fps"]?.doubleValue,
        generateAudio: input["generateAudio"]?.boolValue, seed: input["seed"]?.intValue, count: input["n"]?.intValue,
        providerOptions: input["providerOptions"]?.objectValue ?? [:], headers: ["X-Request-Header": "request-value"]
    )
}

private func matches(_ actual: JSONValue?, _ pattern: JSONValue) -> Bool {
    if let substring = pattern["substring"]?.stringValue {
        return actual?.stringValue?.contains(substring) == true
    }
    if let fields = pattern.objectValue {
        return actual?.objectValue != nil && fields.allSatisfy { matches(actual?[$0.key], $0.value) }
    }
    return actual == pattern
}

private func assertVideoCall(_ check: JSONValue, results: [String: JSONValue], scenario: String) throws {
    func lookup(_ path: String) -> JSONValue? {
        path.split(separator: ".").reduce(Optional(JSONValue.object(results))) { $0?[String($1)] }
    }
    let path = try #require(check["path"]?.stringValue)
    let actual = lookup(path)
    let expected = check["value"]?["sameAs"]?.stringValue.flatMap(lookup) ?? check["value"]
    let ok: Bool
    switch check["assert"]?.stringValue {
    case "toEqual", "toStrictEqual", "toBe": ok = actual == expected
    case "toBeUndefined": ok = actual == nil
    case "toHaveProperty":
        let field = try #require(expected?.stringValue)
        ok = try #require(actual?.objectValue)[field] != nil
    case "toMatchObject": ok = matches(actual, try #require(expected))
    case "toContainEqual":
        let pattern = try #require(expected)
        ok = try #require(actual?.arrayValue).contains { matches($0, pattern) }
    default:
        Issue.record("Unknown assertion in \(scenario)")
        return
    }
    #expect(ok != (check["neg"]?.boolValue ?? false), "\(scenario), \(check), actual \(String(describing: actual))")
}

@Test func alibabaVideoStartRequestsAndWarnings() async throws {
    let fixtures = try videoFixtures()
    let creation = try encodeJSONBody(#require(fixtures["createTaskResponse"]))
    let cases = try #require(fixtures["cases"]?.arrayValue)
    #expect(cases.count == 78)
    for test in cases {
        var results: [String: JSONValue] = [:]
        for (index, call) in try #require(test["inputs"]?.arrayValue).enumerated() {
            let transport = RecordingTransport(response: .init(statusCode: 200, body: creation))
            let id = try #require(call["modelId"]?.stringValue)
            let model = try videoModel(id, transport)
            let request = try videoRequest(#require(call["input"]))
            let start = try await model.startVideoGeneration(.init(request: request))
            #expect(model.providerID == "alibaba.video")
            #expect(model.maxVideosPerCall == 1)
            #expect(start.operation == ["taskId": "task-abc-123"])
            #expect(start.responseMetadata.modelID == id)
            let calls = await transport.requests()
            try #require(calls.count == 1)
            let headers = normalizeHeaders(calls[0].headers)
            #expect(headers["x-dashscope-async"] == "enable")
            #expect(headers["x-custom"] == "value")
            #expect(headers["authorization"] == "Bearer custom-key")
            #expect(headers["x-request-header"] == "request-value")
            let warnings = start.warnings.map { warning -> JSONValue in
                var fields: [String: JSONValue] = ["type": .string(warning.type)]
                fields["feature"] = warning.feature.map(JSONValue.string)
                fields["details"] = warning.message.map(JSONValue.string)
                return .object(fields)
            }
            results[String(index)] = [
                "body": try decodeJSONBody(#require(calls[0].body)), "warnings": .array(warnings)
            ]
        }
        for check in try #require(test["checks"]?.arrayValue) {
            try assertVideoCall(check, results: results, scenario: #require(test["title"]?.stringValue))
        }
    }
}

private func status(
    _ payload: JSONValue, modelID: String = "wan2.6-t2v", task: String = "task-abc-123", encoded: String = "task-abc-123"
) async throws -> VideoGenerationOperationStatusResult {
    let transport = RecordingTransport(response: .init(
        statusCode: 200, headers: ["x-task": "done"], body: try encodeJSONBody(payload)
    ))
    let model = try videoModel(modelID, transport)
    let result = try await model.videoGenerationStatus(.init(operation: ["taskId": .string(task)]))
    let calls = await transport.requests()
    try #require(calls.count == 1)
    #expect(calls[0].url.absoluteString == "https://dashscope-intl.aliyuncs.com/api/v1/tasks/\(encoded)")
    return result
}

@Test func alibabaVideoStatusesAndTaskPaths() async throws {
    let succeeded = try #require(videoFixtures()["succeededTaskResponse"])
    for (task, encoded) in [("abc/../../internal", "abc%2F..%2F..%2Finternal"), (".", "%252E"), ("..", "%252E%252E")] {
        _ = try await status(succeeded, task: task, encoded: encoded)
    }
    let transport = RecordingTransport(response: jsonResponse(#"{"output":null,"request_id":"req-003"}"#))
    let model = try videoModel("wan2.6-t2v", transport)
    await #expect(throws: AIError.self) {
        try await model.startVideoGeneration(.init(request: .init(prompt: "A serene mountain lake at sunset with gentle ripples")))
    }
    for state in ["PENDING", "RUNNING", "FAILED", "CANCELED"] {
        var output: JSONValue = ["task_id": "task-abc-123", "task_status": .string(state)]
        if state == "FAILED" {
            output = ["task_id": "task-abc-123", "task_status": "FAILED", "message": "Content policy violation"]
        }
        switch try await status(["output": output, "request_id": .string("req-\(state.lowercased())")]) {
        case .pending:
            #expect(state == "PENDING" || state == "RUNNING")
        case .failed(let message, _, let metadata):
            #expect(state == "FAILED" || state == "CANCELED")
            #expect(metadata.modelID == "wan2.6-t2v")
            #expect(message.contains(state.lowercased()))
            if state == "FAILED" { #expect(message.contains("Content policy violation")) }
        case .completed:
            Issue.record("Unexpected completion for \(state)")
        }
    }
}

@Test func alibabaVideoCompletedTaskMetadata() async throws {
    let succeeded = try #require(videoFixtures()["succeededTaskResponse"])
    let before = Date()
    guard case .completed(let video) = try await status(succeeded) else {
        Issue.record("Expected completed task")
        return
    }
    #expect(video.urls == ["https://dashscope-result.oss.aliyuncs.com/output/video-001.mp4"])
    #expect(video.mediaType == "video/mp4")
    #expect(video.responseMetadata.modelID == "wan2.6-t2v")
    #expect(video.responseMetadata.headers["x-task"] == "done")
    #expect(try #require(video.responseMetadata.timestamp) >= before)
    #expect(video.providerMetadata == ["alibaba": [
        "taskId": "task-abc-123", "videoUrl": "https://dashscope-result.oss.aliyuncs.com/output/video-001.mp4",
        "actualPrompt": "An enhanced prompt with more cinematic details",
        "usage": ["duration": 5, "outputVideoDuration": 5, "resolution": 1080, "size": "1920x1080"]
    ]])
    var payload = try #require(succeeded.objectValue)
    payload["usage"] = [
        "duration": 12, "output_video_duration": 8, "input_video_duration": 4,
        "fps": 24, "SR": 720, "size": "1280x720", "ratio": "16:9"
    ]
    guard case .completed(let wan3) = try await status(.object(payload), modelID: "wan3.0-video") else {
        Issue.record("Expected completed Wan 3 task")
        return
    }
    #expect(wan3.providerMetadata["alibaba"]?["usage"] == [
        "duration": 12, "outputVideoDuration": 8, "inputVideoDuration": 4, "fps": 24,
        "resolution": 720, "size": "1280x720", "ratio": "16:9"
    ])
    var output = try #require(succeeded["output"]?.objectValue)
    output["video_url"] = "https://dashscope-result.oss.aliyuncs.com/out.mov"
    output["last_frame_url"] = "https://dashscope-result.oss.aliyuncs.com/last.jpg"
    var usage = try #require(succeeded["usage"]?.objectValue)
    usage["output_format"] = "mov"
    payload["usage"] = .object(usage)
    payload["output"] = .object(output)
    guard case .completed(let mov) = try await status(.object(payload), modelID: "happywan") else {
        Issue.record("Expected completed HappyWan task")
        return
    }
    #expect(mov.urls == ["https://dashscope-result.oss.aliyuncs.com/out.mov"])
    #expect(mov.mediaType == "video/quicktime")
    #expect(mov.providerMetadata["alibaba"]?["lastFrameUrl"] == "https://dashscope-result.oss.aliyuncs.com/last.jpg")
}
