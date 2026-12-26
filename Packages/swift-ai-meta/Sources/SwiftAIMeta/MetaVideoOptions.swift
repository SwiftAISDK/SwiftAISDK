import Foundation
import SwiftAIProvider

public enum MetaVideoRatio: String, CaseIterable, Sendable {
    case widescreen = "16:9", portrait = "9:16", landscape = "4:3", vertical = "3:4", square = "1:1", cinema = "21:9"
}

public enum MetaVideoResolution: String, Sendable { case hd = "720p" }

public enum MetaVideoImageReference: Sendable {
    case fileID(String), imageURL(String)
    var json: JSONValue {
        switch self {
        case let .fileID(id): return ["fileId": .string(id)]
        case let .imageURL(url): return ["imageUrl": .string(url)]
        }
    }
}

public enum MetaVideoVideoReference: Sendable {
    case fileID(String), videoURL(String), videoID(String)
    var json: JSONValue {
        switch self {
        case let .fileID(id): return ["fileId": .string(id)]
        case let .videoURL(url): return ["videoUrl": .string(url)]
        case let .videoID(id): return ["videoId": .string(id)]
        }
    }
}

public enum MetaVideoAudioReference: Sendable {
    case fileID(String), audioURL(String)
    var json: JSONValue {
        switch self {
        case let .fileID(id): return ["fileId": .string(id)]
        case let .audioURL(url): return ["audioUrl": .string(url)]
        }
    }
}

public struct MetaVideoModelOptions: Sendable {
    public var referenceImages: [MetaVideoImageReference]
    public var referenceVideos: [MetaVideoVideoReference]
    public var referenceAudios: [MetaVideoAudioReference]
    public var previousVideo: MetaVideoVideoReference?
    public var ratio: MetaVideoRatio?
    public var resolution: MetaVideoResolution?
    public var safetyIdentifier: String?

    public init(
        referenceImages: [MetaVideoImageReference] = [], referenceVideos: [MetaVideoVideoReference] = [],
        referenceAudios: [MetaVideoAudioReference] = [], previousVideo: MetaVideoVideoReference? = nil,
        ratio: MetaVideoRatio? = nil, resolution: MetaVideoResolution? = nil, safetyIdentifier: String? = nil
    ) {
        self.referenceImages = referenceImages
        self.referenceVideos = referenceVideos
        self.referenceAudios = referenceAudios
        self.previousVideo = previousVideo
        self.ratio = ratio
        self.resolution = resolution
        self.safetyIdentifier = safetyIdentifier
    }

    public var json: JSONValue {
        .object([
            "referenceImages": .array(referenceImages.map(\.json)), "referenceVideos": .array(referenceVideos.map(\.json)),
            "referenceAudios": .array(referenceAudios.map(\.json)), "previousVideo": previousVideo?.json,
            "ratio": ratio.map { .string($0.rawValue) }, "resolution": resolution.map { .string($0.rawValue) },
            "safetyIdentifier": safetyIdentifier.map(JSONValue.string)
        ])
    }
}

private let frameRatios = [
    "1280x720": "16:9", "720x1280": "9:16", "960x720": "4:3",
    "720x960": "3:4", "720x720": "1:1", "1680x720": "21:9"
]

func prepareVideo(_ request: VideoGenerationRequest, modelID: String) throws -> (body: JSONValue, warnings: [AIWarning]) {
    let options = request.providerOptions["meta"] ?? [:]
    let ratios = MetaVideoRatio.allCases.map(\.rawValue)
    guard options.objectValue != nil,
          options["ratio"] == nil || ratios.contains(options["ratio"]?.stringValue ?? ""),
          options["resolution"] == nil || options["resolution"] == "720p",
          options["safetyIdentifier"] == nil || (options["safetyIdentifier"]?.stringValue?.utf16.count ?? 65) <= 64 else {
        throw AIError.invalidArgument(argument: "providerOptions.meta", message: "Invalid Meta video ratio, resolution or safety identifier.")
    }
    var warnings: [AIWarning] = []
    func warn(_ feature: String, _ message: String) {
        warnings.append(.init(type: "unsupported", feature: feature, message: message))
    }
    if (request.count ?? 1) > 1 { warn("n", "Meta video models generate one video per call. Only 1 video will be generated.") }
    if let fps = request.fps, fps != 24 { warn("fps", "Meta video models generate video at a fixed 24 fps.") }
    if request.seed != nil { warn("seed", "Meta video models do not support seed.") }
    if request.generateAudio == false { warn("generateAudio", "Meta video models always generate audio alongside the video.") }

    let frame = request.resolution.flatMap { frameRatios[$0] }
    var resolution = options["resolution"]
    if let size = request.resolution {
        if frame != nil || size.lowercased() == "720p" {
            resolution = "720p"
        } else {
            let detail = resolution == nil
                ? " (1280x720, 720x1280, 960x720, 720x960, 720x720, 1680x720)."
                : "; providerOptions.meta.resolution (\"720p\") was used instead."
            warn("resolution", "Unsupported resolution \"\(size)\". Meta Muse Video 2 only supports 720p" + detail)
        }
    }
    var ratio = options["ratio"]?.stringValue
    if ratio == nil, let aspect = request.aspectRatio {
        if ratios.contains(aspect) { ratio = aspect }
        else { warn("aspectRatio", "Unsupported aspect ratio \"\(aspect)\". Meta Muse Video 2 supports \(ratios.joined(separator: ", ")).") }
    }
    var images: [JSONValue] = []
    var videos: [JSONValue] = []
    var audios: [JSONValue] = []
    let first = request.frameImages.first { $0.frameType == .firstFrame }
    if request.frameImages.contains(where: { $0.frameType == .lastFrame }) {
        warn("frameImages", "Meta video models do not support last_frame conditioning. The last_frame was ignored.")
    }
    if let file = first?.image ?? request.image {
        if let type = file.mediaType, !type.lowercased().hasPrefix("image/") {
            let field = first == nil ? "image" : "first_frame"
            warn(first == nil ? "image" : "frameImages",
                 "Meta video models only accept an image for \(field); the \"\(type)\" input was ignored. Pass video or audio clips via inputReferences or providerOptions.meta.")
        } else {
            images.append(["image_url": .string(try convertImageModelFileToDataURI(file))])
        }
    }
    for file in request.inputReferences {
        switch file.mediaType?.lowercased().components(separatedBy: "/").first {
        case "image", nil:
            if file.mediaType == nil {
                warnings.append(.init(type: "compatibility", feature: "inputReferences",
                    message: "Meta routes inputReferences by mediaType; the reference without a mediaType was sent as an image. Pass { data, mediaType } to send a video or audio reference."))
            }
            images.append(["image_url": .string(try convertImageModelFileToDataURI(file))])
        case "video": videos.append(["video_url": .string(try convertImageModelFileToDataURI(file))])
        case "audio": audios.append(["audio_url": .string(try convertImageModelFileToDataURI(file))])
        default:
            warn("inputReferences", "Meta video models only accept image, video, and audio references; the \"\(file.mediaType ?? "")\" reference was ignored.")
        }
    }
    let videoKeys = ["videoId": "video_id", "videoUrl": "video_url", "fileId": "file_id"]
    func reference(_ value: JSONValue, keys: [String: String]) throws -> JSONValue {
        guard let object = value.objectValue, object.count == 1, let (key, item) = object.first,
              let wire = keys[key], item.stringValue?.isEmpty == false else {
            throw AIError.invalidArgument(argument: "providerOptions.meta", message: "Expected a single nonempty Meta reference.")
        }
        return .object([wire: item])
    }
    func references(_ field: String, keys: [String: String]) throws -> [JSONValue] {
        guard let value = options[field] else { return [] }
        guard let list = value.arrayValue else { throw AIError.invalidArgument(argument: field, message: "Expected an array.") }
        return try list.map { try reference($0, keys: keys) }
    }
    images += try references("referenceImages", keys: ["fileId": "file_id", "imageUrl": "image_url"])
    videos += try references("referenceVideos", keys: videoKeys)
    audios += try references("referenceAudios", keys: ["fileId": "file_id", "audioUrl": "audio_url"])
    let previous = try options["previousVideo"].map { try reference($0, keys: videoKeys) }
    return (.object([
        "model": .string(modelID), "prompt": .string(request.prompt), "duration": request.durationSeconds.map(JSONValue.number),
        "ratio": (ratio ?? frame).map(JSONValue.string), "resolution": resolution, "safety_identifier": options["safetyIdentifier"],
        "reference_images": images.isEmpty ? nil : .array(images), "reference_videos": videos.isEmpty ? nil : .array(videos),
        "reference_audios": audios.isEmpty ? nil : .array(audios), "previous_video": previous
    ]), warnings)
}
