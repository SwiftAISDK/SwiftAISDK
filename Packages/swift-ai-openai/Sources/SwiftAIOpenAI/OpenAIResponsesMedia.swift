import Foundation
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAIOpenAICompatible

public enum OpenAIVideoExecution: String, Sendable {
    case server, client
}

extension OpenAITools {
    /// Client execution returns metadata and read calls for the application to fulfill.
    public static func videoRead(execution: OpenAIVideoExecution = .server) -> JSONValue {
        providerTool(id: "openai.video_read", name: "video_read", args: ["execution": .string(execution.rawValue)])
    }
}

public enum OpenAIResponsesAudioFormat: Sendable {
    case wav, mpeg, mp4, webm, ogg
    case pcm(sampleRate: Int)

    var json: JSONValue {
        switch self {
        case .pcm(let rate): ["type": "audio/pcm", "sampleRate": .number(Double(rate))]
        case .wav: ["type": "audio/wav"]
        case .mpeg: ["type": "audio/mpeg"]
        case .mp4: ["type": "audio/mp4"]
        case .webm: ["type": "audio/webm"]
        case .ogg: ["type": "audio/ogg"]
        }
    }
}

public struct OpenAIResponsesFilePartOptions: Sendable {
    public var execution: OpenAIVideoExecution?
    public var audioFormat: OpenAIResponsesAudioFormat?
    public var promptCacheBreakpoint: JSONValue?

    public init(execution: OpenAIVideoExecution? = nil, audioFormat: OpenAIResponsesAudioFormat? = nil,
                promptCacheBreakpoint: JSONValue? = nil) {
        self.execution = execution
        self.audioFormat = audioFormat
        self.promptCacheBreakpoint = promptCacheBreakpoint
    }

    public func providerMetadata(key: String = "openai") -> [String: JSONValue] {
        [key: .object([
            "execution": execution.map { .string($0.rawValue) },
            "audioFormat": audioFormat?.json,
            "promptCacheBreakpoint": promptCacheBreakpoint
        ])]
    }

    /// Adapt a legacy Files API ID without interpreting arbitrary binary data as an ID.
    public func uploadedFile(mimeType: String, fileID: String, key: String = "openai") throws -> AIContentPart {
        guard fileID.hasPrefix("file-"), execution != .client else {
            throw AIError.invalidArgument(argument: "fileID", message: "Use an uploaded file ID for server execution or a provider reference for a client video ID.")
        }
        return .providerReference(mimeType: mimeType, reference: [key: fileID], providerMetadata: providerMetadata(key: key))
    }
}

extension OpenAIVideoReplay {
    func mediaPart(_ part: AIContentPart, modelID: String, providerID: String, passThrough: Bool,
                   warnings: inout [AIWarning]) throws -> JSONValue? {
        let mime: String
        let metadata: [String: JSONValue]
        let reference: AIProviderReference?
        let data: Data?
        switch part {
        case let .data(type, bytes, options), let .file(type, bytes, _, options):
            (mime, metadata, reference, data) = (type, options, nil, bytes)
        case let .providerReference(type, ref, _, options):
            (mime, metadata, reference, data) = (type, options, ref, nil)
        default: return nil
        }
        let mediaType = String(mime.prefix { $0 != ";" }).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let family = mediaType.prefix { $0 != "/" }
        guard family == "video" || family == "audio" else { return nil }
        let caps = openAILanguageModelCapabilities(modelID)
        if family == "video", !caps.supportsVideoUnderstanding { throw Self.unsupported }
        if family == "audio", !caps.supportsAudioUnderstanding {
            if passThrough { return nil }
            throw Self.invalid("Audio understanding is only supported by gpt-6.3-astra in the Responses API.")
        }
        let namespace = openAICompatibleProviderMetadataNamespace(providerID)
        let options = metadata[namespace] ?? metadata["openai"]
        let requested = try Self.executionMode(options?["execution"])
        let breakpoint = options?["promptCacheBreakpoint"]
        if let breakpoint {
            guard breakpoint["mode"] == "explicit",
                  breakpoint["ttl"] == nil || breakpoint["ttl"] == "30m" || breakpoint["ttl"] == "12h" else {
                throw Self.invalid("Invalid promptCacheBreakpoint on media input.")
            }
        }
        let fileID = try reference.map { try resolveProviderReference($0, provider: namespace) }
        if let fileID, URL(string: fileID)?.scheme?.lowercased().hasPrefix("http") == true {
            throw Self.invalid("Remote media URLs are unsupported. Supply an uploaded file or a client video ID.")
        }
        if family == "video" {
            guard let fileID else { throw Self.invalid("Video inputs require a Files API or client video reference.") }
            if let requested, let execution, requested != execution {
                throw Self.invalid("Video reference execution \"\(requested)\" does not match video_read tool execution \"\(execution)\".")
            }
            let mode = requested ?? execution ?? "server"
            if breakpoint != nil {
                warnings.append(AIWarning(type: "unsupported", feature: "promptCacheBreakpoint on video inputs",
                                          message: "OpenAI input_video_reference items do not support prompt_cache_breakpoint."))
            }
            return .object(["type": "input_video_reference", "execution": .string(mode),
                            mode == "server" ? "file_id" : "video_id": .string(fileID)])
        }
        let format = options?["audioFormat"]
        var input: [String: JSONValue] = ["type": "input_audio"]
        let type: String?
        switch mediaType {
        case "audio/wave", "audio/x-wav": type = "audio/wav"
        case "audio/mp3": type = "audio/mpeg"
        case "audio/m4a", "audio/x-m4a": type = "audio/mp4"
        case "audio", "audio/*":
            type = format?["type"]?.stringValue ?? data.flatMap { detectMediaType(data: $0, topLevelType: "audio") }
        default: type = mediaType
        }
        let supported = ["audio/wav", "audio/mpeg", "audio/mp4", "audio/webm", "audio/ogg", "audio/pcm"]
        if let type, !supported.contains(type) { throw Self.invalid("Unsupported audio media type \(type).") }
        if let format {
            guard let declared = format["type"]?.stringValue, supported.contains(declared),
                  type == nil || type == declared else {
                throw Self.invalid("Conflicting audio media type and audioFormat.")
            }
            input["format"] = ["type": .string(declared)]
        }
        if type == "audio/pcm" {
            guard let rate = format?["sampleRate"]?.doubleValue, (8000...48000).contains(rate), rate.rounded() == rate else {
                throw Self.invalid("Raw PCM audio requires audioFormat with type audio/pcm and an integer sampleRate between 8000 and 48000 Hz.")
            }
            input["format"] = ["type": "audio/pcm", "sample_rate": .number(rate)]
        }
        if let data, let type {
            input["audio_url"] = .string("data:\(type);base64,\(data.base64EncodedString())")
        } else if let fileID {
            input["file_id"] = .string(fileID)
        } else { throw Self.invalid("Could not determine the audio media type.") }
        input["prompt_cache_breakpoint"] = breakpoint
        return .object(input)
    }
}
