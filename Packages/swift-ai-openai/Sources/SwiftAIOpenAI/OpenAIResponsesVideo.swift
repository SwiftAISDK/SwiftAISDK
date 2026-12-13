import Foundation
import SwiftAIProvider

/// Request-scoped pairing of metadata/read calls and their results across turns.
final class OpenAIVideoReplay {
    let name: String?
    let execution: String?
    private var kinds: [String: String] = [:]

    static var unsupported: AIError {
        invalid("Video understanding is only supported by gpt-6.3-astra in the Responses API.")
    }

    static func invalid(_ message: String) -> AIError {
        .invalidArgument(argument: "messages", message: message)
    }

    static func executionMode(_ value: JSONValue?) throws -> String? {
        guard let value else { return nil }
        guard value == "client" || value == "server" else { throw invalid("Invalid video read execution mode.") }
        return value.stringValue
    }

    init(tools: [String: JSONValue], supported: Bool) throws {
        let tool = tools.first { $0.value["id"] == "openai.video_read" }
        name = tool?.key
        if let tool {
            guard supported else { throw Self.unsupported }
            execution = try Self.executionMode(tool.value["args"]?["execution"]) ?? "server"
        } else { execution = nil }
    }

    private static func validFrames(_ frames: JSONValue?) -> Bool {
        guard let frames, frames != .null else { return true }
        guard frames["fps"]?.doubleValue != nil else { return false }
        for key in ["crop", "size"] {
            guard let value = frames[key], value != .null else { continue }
            let fields = key == "crop" ? ["x", "y", "width", "height"] : ["width", "height"]
            if !fields.allSatisfy({ value[$0]?.doubleValue != nil }) { return false }
        }
        return true
    }

    private static func validRead(_ input: JSONValue) -> Bool {
        guard input["status"] == "completed", input["start_seconds"]?.doubleValue != nil,
              input["end_seconds"]?.doubleValue != nil, let modalities = input["modalities"]?.arrayValue,
              modalities.allSatisfy({ $0 == "audio" || $0 == "frames" }), validFrames(input["frames"]) else { return false }
        return input["compression"] == nil || input["compression"] == .null || input["compression"]?.doubleValue != nil
    }

    func callItem(_ call: AIToolCall, itemID: String?) throws -> JSONValue {
        let input = openAIResponsesParsedToolArguments(call.arguments)
        guard let kind = input["type"]?.stringValue, kind == "metadata" || kind == "read",
              let mode = try Self.executionMode(input["execution"]) else {
            throw Self.invalid("Expected a video metadata or read call.")
        }
        var item: [String: JSONValue] = [
            "type": .string("video_\(kind)_call"), "call_id": .string(call.id),
            "id": .string(itemID ?? call.id), "execution": .string(mode)
        ]
        item["file_id"] = input["fileId"]
        item["video_id"] = input["videoId"]
        if kind == "read" {
            item["status"] = input["status"] ?? "completed"
            item["start_seconds"] = input["startSeconds"]
            item["end_seconds"] = input["endSeconds"]
            item["modalities"] = input["modalities"]
            item["frames"] = input["frames"]
            item["compression"] = input["compression"]
            guard Self.validRead(.object(item)) else { throw Self.invalid("Invalid video read call.") }
        }
        kinds[call.id] = kind
        return .object(item)
    }

    func resultItem(_ result: AIToolResult, hosted: Bool, itemID: String?) throws -> JSONValue {
        let expected = kinds[result.toolCallID]
        let value = result.modelOutput ?? result.result
        let input: JSONValue
        if value["type"] == "json", let json = value["value"] {
            input = json
        } else if result.isError || value["type"] == "error-text" || value["type"] == "error-json" {
            input = ["type": .string(expected ?? "read"), "output": "The requested video segment is unavailable."]
        } else if let text = value.stringValue ?? (value["type"] == "text" ? value["value"]?.stringValue : nil) {
            input = ["type": .string(expected ?? "read"), "output": .string(text)]
        } else { input = value }
        guard let kind = input["type"]?.stringValue, kind == "read" || kind == "metadata",
              hosted || expected == nil || expected == kind else {
            throw Self.invalid("Mismatched video tool result.")
        }
        var item: [String: JSONValue] = [
            "type": .string("video_\(kind)_call_output"), "call_id": .string(result.toolCallID),
            "execution": hosted ? "server" : "client"
        ]
        item["id"] = itemID.map(JSONValue.string)
        let output = input["output"]
        if kind == "read" {
            guard input["status"] == nil || input["status"] == "completed" else { throw Self.invalid("Incomplete video result.") }
            item["status"] = "completed"
            if let output, output.stringValue != nil {
                item["output"] = output
            } else {
                guard output == nil || output?.objectValue != nil else { throw Self.invalid("Invalid video read output.") }
                var body: [String: JSONValue] = [:]
                if let frames = output?["frames"] {
                    guard let list = frames.arrayValue else { throw Self.invalid("Invalid video frames.") }
                    body["frames"] = .array(try list.compactMap { frame -> JSONValue? in
                        guard let time = frame["timestampSeconds"], time.doubleValue != nil else { throw Self.invalid("Missing frame timestamp.") }
                        guard let url = frame["imageUrl"] else { return nil }
                        guard url.stringValue != nil else { throw Self.invalid("Invalid frame image URL.") }
                        return ["timestamp_seconds": time, "image_url": url]
                    })
                }
                if let audio = output?["audio"] {
                    guard let start = audio["startSeconds"], start.doubleValue != nil else { throw Self.invalid("Missing audio start time.") }
                    if let url = audio["audioUrl"] {
                        guard url.stringValue != nil else { throw Self.invalid("Invalid audio URL.") }
                        body["audio"] = ["start_seconds": start, "audio_url": url]
                    }
                }
                item["output"] = .object(body)
            }
        } else if hosted, output?.stringValue != nil {
            item["output"] = output
        } else {
            guard let output, output["durationSeconds"]?.doubleValue != nil, output["width"]?.doubleValue != nil,
                  output["height"]?.doubleValue != nil, output["hasAudio"]?.boolValue != nil,
                  (hosted && output["sourceFps"] == nil) || output["sourceFps"]?.doubleValue != nil else {
                throw Self.invalid("Invalid video metadata output.")
            }
            item["output"] = .object(["duration_seconds": output["durationSeconds"], "width": output["width"],
                                      "height": output["height"], "has_audio": output["hasAudio"], "source_fps": output["sourceFps"]])
        }
        return .object(item)
    }

    static func validateResponse(_ item: JSONValue, provider: String) throws {
        let type = item["type"]?.stringValue
        switch type {
        case "video_metadata_call", "video_metadata_call_output", "video_read_call", "video_read_call_output": break
        default: return
        }
        guard item["call_id"]?.stringValue != nil, item["id"]?.stringValue != nil,
              item["execution"] == "server" || item["execution"] == "client"
                || (type == "video_read_call" && (item["execution"] == nil || item["execution"] == .null)) else {
            throw AIError.invalidResponse(provider: provider, message: "Invalid video call identity.")
        }
        if type == "video_read_call", !validRead(item) {
            throw AIError.invalidResponse(provider: provider, message: "OpenAI returned an incomplete video read call.")
        }
        if type == "video_read_call_output", item["status"] != "completed" {
            throw AIError.invalidResponse(provider: provider, message: "OpenAI returned an incomplete video read output.")
        }
    }

    static func call(_ item: JSONValue, name: String, providerID: String) -> AIToolCall? {
        guard let id = item["call_id"]?.stringValue else { return nil }
        let read = item["type"] == "video_read_call"
        let mode = item["execution"]?.stringValue ?? (item["video_id"]?.stringValue == nil ? "server" : "client")
        var input: [String: JSONValue] = ["type": read ? "read" : "metadata", "execution": .string(mode)]
        input["fileId"] = item["file_id"]?.stringValue.map(JSONValue.string)
        input["videoId"] = item["video_id"]?.stringValue.map(JSONValue.string)
        if read {
            input["status"] = item["status"]
            input["startSeconds"] = item["start_seconds"]
            input["endSeconds"] = item["end_seconds"]
            input["modalities"] = item["modalities"]
            if let frames = item["frames"]?.objectValue { input["frames"] = .object(frames.filter { $0.value != .null }) }
            input["compression"] = item["compression"]?.doubleValue.map(JSONValue.number)
        }
        return AIToolCall(id: id, name: name, arguments: openAIResponsesJSONString(.object(input)) ?? "{}",
                          providerExecuted: mode == "server",
                          providerMetadata: openAIResponsesItemProviderMetadata(itemID: item["id"]?.stringValue, providerID: providerID),
                          rawValue: item)
    }

    static func result(_ item: JSONValue, name: String, providerID: String) -> AIToolResult? {
        guard let id = item["call_id"]?.stringValue, let mode = item["execution"] else { return nil }
        let read = item["type"] == "video_read_call_output"
        var result: [String: JSONValue] = ["type": read ? "read" : "metadata", "execution": mode]
        if read { result["status"] = item["status"] }
        if let output = item["output"], output != .null {
            if output.stringValue != nil {
                result["output"] = output
            } else if read {
                var body: [String: JSONValue] = [:]
                if let frames = output["frames"]?.arrayValue {
                    body["frames"] = .array(frames.map {
                        .object(["timestampSeconds": $0["timestamp_seconds"], "imageUrl": $0["image_url"]?.stringValue.map(JSONValue.string)])
                    })
                }
                if let audio = output["audio"]?.objectValue {
                    body["audio"] = .object(["startSeconds": audio["start_seconds"], "audioUrl": audio["audio_url"]?.stringValue.map(JSONValue.string)])
                }
                result["output"] = .object(body)
            } else {
                result["output"] = .object(["durationSeconds": output["duration_seconds"], "width": output["width"],
                                            "height": output["height"], "hasAudio": output["has_audio"],
                                            "sourceFps": output["source_fps"]?.doubleValue.map(JSONValue.number)])
            }
        } else if !read { result["output"] = "" }
        return AIToolResult(toolCallID: id, toolName: name, result: .object(result), providerExecuted: mode == "server",
                            providerMetadata: openAIResponsesItemProviderMetadata(itemID: item["id"]?.stringValue, providerID: providerID))
    }
}
