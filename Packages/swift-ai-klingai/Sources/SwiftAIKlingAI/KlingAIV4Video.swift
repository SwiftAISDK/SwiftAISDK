import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities

func isKlingV4Video(_ id: String) -> Bool {
    guard !["-t2v", "-i2v", "-motion-control"].contains(where: id.hasSuffix),
          id.range(of: #"^kling-[0-9]+(?:\.[0-9]+)*(?:-[a-z0-9-]+)?$"#, options: [.regularExpression, .caseInsensitive]) != nil,
          let version = Int(id.dropFirst(6).prefix(while: \.isNumber)) else { return false }
    return version >= 4
}

private struct KlingVideoBody {
    let request: VideoGenerationRequest
    let model: String
    let options: [String: JSONValue]
    var warnings: [AIWarning] = []
    var preview: Bool { model == "kling-4.5-preview" }
    var flash: Bool { model.hasSuffix("-flash") }

    mutating func warn(_ feature: String, _ message: String, type: String = "unsupported") {
        warnings.append(.init(type: type, feature: feature, message: message))
    }

    mutating func contents() throws -> [JSONValue] {
        let prompt: JSONValue = ["type": "prompt", "text": .string(request.prompt)]
        let elements = options["elements"]?.arrayValue ?? []
        func element(_ value: JSONValue) -> JSONValue {
            ["type": "element", "element_id": value["elementId"] ?? .null, "id": value["id"] ?? .null]
        }
        if let explicit = options["contents"]?.arrayValue {
            if request.image != nil || !request.frameImages.isEmpty || !request.inputReferences.isEmpty || !elements.isEmpty {
                warn("providerOptions.klingai.contents", "providerOptions.klingai.contents overrides top-level image, frameImages, inputReferences, and elements.", type: "compatibility")
            }
            var items: [JSONValue] = []
            for item in explicit {
                let type = item["type"]?.stringValue ?? ""
                if type == "prompt" {
                    items.append(["type": "prompt", "text": item["text"] ?? .null])
                } else if (flash && ["last_frame", "middle_frame"].contains(type)) || (preview && !["first_frame", "last_frame"].contains(type)) {
                    warn("providerOptions.klingai.contents.\(type)", "\(model) does not support \(type); it was ignored.")
                } else if type == "element" {
                    items.append(element(item))
                } else {
                    var content: [String: JSONValue] = ["type": .string(type), "url": item["url"] ?? .null]
                    if let id = item["id"], id != .null { content["id"] = id }
                    items.append(.object(content))
                }
            }
            if !items.contains(where: { $0["type"] == "prompt" }) { items.insert(prompt, at: 0) }
            return items
        }

        var items = [prompt]
        let videoFrameWarning = "KlingAI does not accept video as a frame image; it was ignored."
        if let first = request.frameImages.first(where: { $0.frameType == .firstFrame })?.image ?? request.image {
            if first.mediaType?.lowercased().hasPrefix("video/") == true {
                warn("frameImages", videoFrameWarning)
            } else {
                items.append(["type": "first_frame", "url": try klingAIImageInput(from: first) ?? .null, "id": "frame_1"])
            }
        }
        var images = 0
        var videos = 0
        if preview && !request.inputReferences.isEmpty {
            warn("inputReferences", "\(model) does not support inputReferences; they were ignored.")
        }
        for file in preview ? [] : request.inputReferences {
            let mime = file.mediaType?.lowercased() ?? ""
            if mime.hasPrefix("audio/") {
                warn("inputReferences", "KlingAI 4.0 does not accept audio files in inputReferences.")
            } else if mime.hasPrefix("video/") {
                guard let url = file.url else {
                    warn("inputReferences", "KlingAI 4.0 video references require a URL; binary/base64 video input was ignored.")
                    continue
                }
                videos += 1
                let base = options["referenceVideoType"] == "base"
                if base && videos > 1 {
                    warn("providerOptions.klingai.referenceVideoType", "KlingAI 4.0 supports at most one base_video; additional reference videos were sent as feature_video.", type: "compatibility")
                }
                items.append(["type": base && videos == 1 ? "base_video" : "feature_video",
                              "url": .string(url), "id": .string("video_\(videos)")])
            } else {
                images += 1
                items.append(["type": "refer_image", "url": try klingAIImageInput(from: file) ?? .null, "id": .string("image_\(images)")])
            }
        }
        if preview && !elements.isEmpty {
            warn("providerOptions.klingai.elements", "\(model) does not support elements; they were ignored.")
        } else {
            items += elements.map(element)
        }
        if let last = request.frameImages.first(where: { $0.frameType == .lastFrame })?.image {
            if flash {
                warn("frameImages", "\(model) does not support last_frame; it was ignored.")
            } else if last.mediaType?.lowercased().hasPrefix("video/") == true {
                warn("frameImages", videoFrameWarning)
            } else {
                items.append(["type": "last_frame", "url": try klingAIImageInput(from: last) ?? .null, "id": "last_frame"])
            }
        } else if let tail = options["imageTail"] {
            if flash {
                warn("providerOptions.klingai.imageTail", "\(model) does not support imageTail (last_frame); it was ignored.")
            } else {
                items.append(["type": "last_frame", "url": tail, "id": "last_frame"])
            }
        }
        return items
    }

    private mutating func draft(webhook: String?) throws -> (path: String, body: JSONValue) {
        guard preview else {
            throw AIError.invalidArgument(argument: "endpoint", message: "The draft-to-video endpoint is only supported by kling-4.5-preview.")
        }
        guard let id = options["draftId"]?.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines), !id.isEmpty else {
            throw AIError.invalidArgument(argument: "draftId", message: "Kling 4.5 Preview draft-to-video requires a non-empty draftId.")
        }
        let ignored = [
            ("prompt", !request.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty),
            ("image", request.image != nil), ("frameImages", !request.frameImages.isEmpty),
            ("inputReferences", !request.inputReferences.isEmpty), ("contents", options["contents"] != nil),
            ("elements", options["elements"]?.arrayValue?.isEmpty == false), ("imageTail", options["imageTail"] != nil),
            ("duration", request.durationSeconds != nil), ("aspectRatio", request.aspectRatio != nil || options["aspectRatio"] != nil),
            ("promptMode", options["promptMode"] != nil), ("audio", options["audio"] != nil),
            ("referenceVideoType", options["referenceVideoType"] != nil)
        ]
        for (key, present) in ignored where present {
            let feature = ["contents", "elements", "imageTail", "promptMode", "audio", "referenceVideoType"].contains(key)
                ? "providerOptions.klingai." + key : key
            let origin = key == "duration" ? "duration" : key == "aspectRatio" ? "aspect ratio" : "parameters"
            let suffix = ["frameImages", "inputReferences", "elements"].contains(key) ? "they were" : "it was"
            warn(feature, "KlingAI draft-to-video reuses the original draft \(origin) and does not accept \(key); \(suffix) ignored.")
        }
        var body: [String: JSONValue] = ["draft_id": .string(id)]
        if let tier = options["resolution"]?.stringValue {
            if tier == "1080p" { body["settings"] = ["resolution": "1080p"] }
            else { warn("resolution", "KlingAI draft-to-video only supports \"1080p\" resolution; \"\(tier)\" was ignored.") }
        } else if let size = request.resolution {
            let dimensions = size.split(separator: "x").compactMap { Int($0) }
            if dimensions.count == 2 && dimensions.min() == 1080 { body["settings"] = ["resolution": "1080p"] }
            else { warn("resolution", "Resolution \(size) is not supported by KlingAI draft-to-video (only 1080p is supported); it was ignored.") }
        }
        body["options"] = klingRequestOptions(options, webhook: webhook)
        return ("/draft-to-video/\(encodePathSegment(model))", .object(body))
    }

    mutating func build(webhook: String?) throws -> (path: String, body: JSONValue) {
        if request.seed != nil { warn("seed", "KlingAI video models do not support seed for deterministic generation.") }
        if request.fps != nil { warn("fps", "KlingAI video models do not support custom FPS.") }
        if (request.count ?? 1) > 1 { warn("n", "KlingAI video models do not support generating multiple videos per call. Only 1 video will be generated.") }
        if request.generateAudio == false { warn("generateAudio", "KlingAI 4.0+ video models always generate audio and do not support disabling audio.") }
        let legacy = ["mode", "negativePrompt", "sound", "cfgScale", "cameraControl", "staticMask", "dynamicMasks",
                      "multiShot", "shotType", "multiPrompt", "elementList", "voiceList", "videoUrl", "characterOrientation", "keepOriginalSound"]
        for key in legacy where options[key] != nil {
            warn("providerOptions.klingai.\(key)", "providerOptions.klingai.\(key) is not supported by \(model).")
        }
        if preview && options["endpoint"] == "omni-video" {
            throw AIError.invalidArgument(argument: "endpoint", message: "Kling 4.5 Preview does not support the omni-video endpoint.")
        }
        if options["endpoint"] == "draft-to-video" || (preview && options["draftId"] != nil) {
            return try draft(webhook: webhook)
        }
        if options["draftId"] != nil {
            warn("providerOptions.klingai.draftId", "providerOptions.klingai.draftId is only supported by kling-4.5-preview; it was ignored.")
        }
        var items = try contents()
        let types = Set(items.compactMap { $0["type"]?.stringValue }).subtracting(["prompt"])
        var settings: [String: JSONValue] = [:]
        settings["resolution"] = options["resolution"]
        if let resolution = options["resolution"] {
            if preview && resolution != "480p" && resolution != "1080p" {
                throw AIError.invalidArgument(argument: "resolution", message: "Kling 4.5 Preview supports only 480p and 1080p resolutions.")
            }
            if !preview && resolution == "480p" {
                warn("providerOptions.klingai.resolution", "providerOptions.klingai.resolution \"480p\" is only supported by kling-4.5-preview; it was ignored.")
                settings["resolution"] = nil
            }
        } else if let size = request.resolution {
            let tiers = preview ? [480: "480p", 1080: "1080p"] : flash ? [720: "720p"] : [720: "720p", 1080: "1080p", 2160: "4k"]
            let dimensions = size.split(separator: "x").compactMap { Int($0) }
            if dimensions.count == 2, let shorter = dimensions.min(), let tier = tiers[shorter] {
                settings["resolution"] = .string(tier)
            } else {
                let supported = tiers.sorted { $0.key < $1.key }.map(\.value).joined(separator: ", ")
                warn("resolution", "Resolution \(size) does not map to a supported tier (\(supported)); the default resolution was used.")
            }
        }
        settings["duration"] = request.durationSeconds.map(JSONValue.number)
        var ratio = options["aspectRatio"]?.stringValue
        if ratio == nil, let requested = request.aspectRatio {
            let normalized = requested == "7:3" ? "21:9" : requested
            if ["21:9", "16:9", "9:16", "1:1", "4:3", "3:4", "adaptive"].contains(normalized) {
                ratio = normalized
            } else {
                warn("aspectRatio", "KlingAI video generation does not support aspect ratio \(requested); it was ignored.")
            }
        }
        let endpoint: String
        if let explicit = options["endpoint"]?.stringValue {
            endpoint = explicit
        } else if preview {
            endpoint = types.isEmpty ? "text-to-video" : "image-to-video"
        } else if !types.isDisjoint(with: ["refer_image", "feature_video", "base_video", "element"]) ||
                    options["audio"] != nil || ratio == "adaptive" || (!types.isEmpty && ratio != nil) {
            endpoint = "omni-video"
        } else {
            endpoint = types.isEmpty ? "text-to-video" : "image-to-video"
        }
        if preview && endpoint == "image-to-video" {
            let frames = items.compactMap { $0["type"]?.stringValue }.filter { $0 != "prompt" }
            guard frames.contains("first_frame") else {
                let message = frames.contains("last_frame") ? "Kling 4.5 Preview image-to-video requires a first frame; a last frame alone is not supported." : "Kling 4.5 Preview image-to-video requires exactly one first frame."
                throw AIError.invalidArgument(argument: "frameImages", message: message)
            }
            guard frames == ["first_frame"] || frames == ["first_frame", "last_frame"] else {
                throw AIError.invalidArgument(argument: "frameImages", message: "Kling 4.5 Preview image-to-video accepts one first_frame followed by at most one last_frame.")
            }
        }
        if preview && options["referenceVideoType"] != nil {
            warn("providerOptions.klingai.referenceVideoType", "\(model) does not support providerOptions.klingai.referenceVideoType; it was ignored.")
        }
        if let mode = options["promptMode"] {
            if preview { settings["prompt_mode"] = mode }
            else { warn("providerOptions.klingai.promptMode", "providerOptions.klingai.promptMode is only supported by kling-4.5-preview; it was ignored.") }
        }
        if flash && endpoint == "image-to-video" {
            for index in items.indices where items[index]["type"] == "first_frame" {
                var item = items[index].objectValue ?? [:]
                item.removeValue(forKey: "id")
                items[index] = .object(item)
            }
        }
        if endpoint == "omni-video" {
            settings["audio"] = options["audio"]
        } else if options["audio"] != nil {
            warn("providerOptions.klingai.audio", preview ? "\(model) does not support providerOptions.klingai.audio; it was ignored." : "providerOptions.klingai.audio is only supported on the omni-video endpoint.")
        }
        if let ratio {
            if endpoint == "image-to-video" {
                warn("aspectRatio", "KlingAI image-to-video does not support aspectRatio. The output dimensions are determined by the input image.")
            } else if endpoint == "text-to-video" && ratio == "adaptive" && !preview {
                warn("aspectRatio", "aspectRatio \"adaptive\" is only supported on the omni-video endpoint.")
            } else {
                settings["aspect_ratio"] = .string(ratio)
            }
        }
        var body: [String: JSONValue] = [:]
        if endpoint == "text-to-video" {
            if !types.isEmpty { warn("image", "KlingAI text-to-video does not accept image, video, or element inputs; they were ignored.") }
            body["prompt"] = items.first(where: { $0["type"] == "prompt" })?["text"] ?? .string(request.prompt)
        } else {
            body["contents"] = .array(items)
        }
        if !settings.isEmpty { body["settings"] = .object(settings) }
        body["options"] = klingRequestOptions(options, webhook: webhook)
        return ("/\(endpoint)/\(encodePathSegment(model))", .object(body))
    }
}

extension KlingAIVideoModel {
    func startV4(_ input: VideoGenerationOperationStartRequest) async throws -> (result: VideoGenerationOperationStartResult, body: JSONValue, options: [String: JSONValue]) {
        let resolved = try klingAIProviderOptions(from: input.request)
        let options = try klingOptions(resolved.passthrough.merging(resolved.known) { _, value in value }, image: false)
        var builder = KlingVideoBody(request: input.request, model: modelID, options: options)
        let (path, body) = try builder.build(webhook: input.webhookURL)
        let created = try await config.forV4().createTask(path: path, model: modelID, provider: providerID,
            body: body, headers: input.request.headers, signal: input.request.abortSignal)
        return (.init(operation: ["taskId": .string(created.id), "endpointPath": .string(path), "apiVersion": "v4"],
                      warnings: builder.warnings, responseMetadata: created.metadata), body, options)
    }

    func statusV4(_ input: VideoGenerationOperationStatusRequest) async throws -> VideoGenerationOperationStatusResult {
        guard let id = input.operation["taskId"]?.stringValue, !id.isEmpty else {
            throw AIError.invalidArgument(argument: "operation", message: "KlingAI 4.0 requires a taskId.")
        }
        let result = try await config.forV4().queryTask(id, provider: providerID, headers: input.headers, signal: input.abortSignal)
        let raw = try result.response.jsonValue()
        let metadata = aiResponseMetadata(from: raw, response: result.response, modelID: modelID)
        guard result.code == 0 else {
            return .failed(message: "Video generation status query failed (code \(NSNumber(value: result.code))): \(result.message)", responseMetadata: metadata)
        }
        guard let task = result.task else {
            return .failed(message: "Task \(id) not found in KlingAI status response.", responseMetadata: metadata)
        }
        switch task.status {
        case "submitted", "processing": return .pending(responseMetadata: metadata)
        case "failed": return .failed(message: "Video generation failed (task \(id)): \(task.errorMessage)", responseMetadata: metadata)
        case "succeeded":
            let files = task.files("video")
            guard !files.isEmpty else {
                throw AIError.invalidResponse(provider: providerID, message: "No videos in response. Response: \(raw)")
            }
            var details = task.metadata
            details["usage"] = task.usage?.metadata
            details["videos"] = .array(files.map { output, url in
                var video: [String: JSONValue] = ["id": .string(output.id ?? ""), "url": .string(url)]
                if let watermark = output.watermarkUrl, !watermark.isEmpty { video["watermarkUrl"] = .string(watermark) }
                if let duration = output.duration, !duration.isEmpty { video["duration"] = .string(duration) }
                return .object(video)
            })
            return .completed(.init(urls: files.map(\.url), operationID: id, mediaType: "video/mp4", rawValue: raw,
                                    providerMetadata: ["klingai": .object(details)], responseMetadata: metadata))
        default:
            return .failed(message: "Unexpected status \"\(task.status)\" for KlingAI task \(id).", responseMetadata: metadata)
        }
    }

    func generateV4(_ request: VideoGenerationRequest) async throws -> VideoGenerationResult {
        let (started, body, options) = try await startV4(.init(request: request))
        let timeout = Int((options["pollTimeoutMs"]?.doubleValue ?? 600_000).rounded(.up))
        let interval = Int((options["pollIntervalMs"]?.doubleValue ?? 5_000).rounded(.up))
        let deadline = AIAbortController()
        let timer = setAbortTimeout(abortController: deadline, label: "KlingAI video", timeoutMilliseconds: timeout)
        defer { timer?.cancel() }
        let signal = mergeAbortSignals(request.abortSignal, deadline.signal)
        while true {
            try await delay(interval, abortSignal: signal)
            switch try await statusV4(.init(operation: started.operation, headers: request.headers, abortSignal: signal)) {
            case .pending: continue
            case .failed(let message, _, _): throw AIError.invalidResponse(provider: providerID, message: message)
            case .completed(var result):
                result.warnings = started.warnings
                result.requestMetadata = videoGenerationRequestMetadata(request, body: body)
                return result
            }
        }
    }
}
