import Foundation
import SwiftAIProvider
import SwiftAIProviderUtilities

func deepgramTranscriptionSegments(from raw: JSONValue) -> [TranscriptionSegment] {
    transcriptionSegments(from: raw["results"]?["channels"]?[0]?["alternatives"]?[0]?["words"], textKey: "word")
}

private typealias Fields = [String: JSONValue]

// Empty arrays are meaningful. A nonempty list with no readable entries is absent.
private func readable(_ value: JSONValue?, map: (JSONValue) -> Fields?) -> [JSONValue]? {
    guard let source = value?.arrayValue else { return nil }
    let items = source.compactMap { map($0).map(JSONValue.object) }
    return !source.isEmpty && items.isEmpty ? nil : items
}

private func allowsNumber(_ value: JSONValue?) -> Bool {
    value == nil || value == .null || value?.doubleValue != nil
}

private func field(_ value: JSONValue?) -> JSONValue? {
    value == .null ? nil : value
}

func deepgramChannelMetadata(alternative: JSONValue, channel: Int, live: JSONValue? = nil) -> [String: JSONValue] {
    let index = JSONValue.number(Double(channel))
    var result: Fields = [:]
    if let labels = readable(alternative["words"], map: { word -> Fields? in
        guard word["word"]?.stringValue != nil, word["speaker"]?.doubleValue != nil,
              word["start"]?.doubleValue != nil, word["end"]?.doubleValue != nil,
              allowsNumber(word["speaker_confidence"]),
              field(word["punctuated_word"]) == nil || word["punctuated_word"]?.stringValue != nil else { return nil }
        var item: Fields = ["channelIndex": index]
        item["text"] = live == nil ? word["word"] : field(word["punctuated_word"]) ?? word["word"]
        item["speaker"] = word["speaker"]
        item["startSecond"] = word["start"]
        item["endSecond"] = word["end"]
        item["speakerConfidence"] = field(word["speaker_confidence"])
        return item
    }), !labels.isEmpty { result["speakerLabels"] = .array(labels) }

    let entities = field(live?["entities"]) ?? alternative["entities"]
    if let entries = readable(entities, map: { entity -> Fields? in
        guard entity["label"]?.stringValue != nil, entity["value"]?.stringValue != nil,
              entity["start_word"]?.doubleValue != nil, entity["end_word"]?.doubleValue != nil,
              allowsNumber(entity["confidence"]) else { return nil }
        var item: Fields = ["channelIndex": index]
        item["label"] = entity["label"]
        item["value"] = entity["value"]
        item["rawValue"] = entity["raw_value"]?.stringValue.map(JSONValue.string)
        item["confidence"] = field(entity["confidence"])
        item["startWord"] = entity["start_word"]
        item["endWord"] = entity["end_word"]
        return item
    }) { result["entities"] = .array(entries) }
    return result
}

private func sentiment(_ value: JSONValue?) -> Fields? {
    guard let label = value?["sentiment"], label.stringValue != nil,
          let score = value?["sentiment_score"], score.doubleValue != nil else { return nil }
    return ["sentiment": label, "sentimentScore": score]
}

private func featureSegments(_ block: JSONValue?, feature: String) -> [JSONValue]? {
    readable(block?["segments"]) { segment in
        guard let text = segment["text"], text.stringValue != nil,
              let first = segment["start_word"], first.doubleValue != nil,
              let last = segment["end_word"], last.doubleValue != nil else { return nil }
        var entry: Fields = ["text": text, "startWord": first, "endWord": last]
        if feature == "sentiments" {
            guard let values = sentiment(segment) else { return nil }
            entry.merge(values) { _, new in new }
        } else {
            let label = feature == "topics" ? "topic" : "intent"
            guard let values = readable(segment[feature], map: { item -> Fields? in
                guard let name = item[label], name.stringValue != nil,
                      let score = item["confidence_score"], score.doubleValue != nil else { return nil }
                return [label: name, "confidenceScore": score]
            }) else { return nil }
            entry[feature] = .array(values)
        }
        return entry
    }
}

func deepgramTranscriptionMetadata(_ raw: JSONValue) -> [String: JSONValue] {
    let results = raw["results"]
    var content: Fields = [:]
    if let summary = results?["summary"]?.objectValue {
        let fields = summary.filter { ["short", "result"].contains($0.key) && $0.value != .null }
        if !fields.isEmpty && fields.values.allSatisfy({ $0.stringValue != nil }) { content["summary"] = .object(fields) }
    }
    for feature in ["topics", "intents", "sentiments"] {
        let segments = featureSegments(results?[feature], feature: feature)
        let average = feature == "sentiments" ? sentiment(results?[feature]?["average"]) : nil
        if segments != nil || average != nil {
            var item: Fields = ["segments": .array(segments ?? [])]
            item["average"] = average.map(JSONValue.object)
            content[feature] = .object(item)
        }
    }
    var labels: [JSONValue] = []
    var entities: [JSONValue] = []
    var hasEntities = false
    for (index, channel) in (results?["channels"]?.arrayValue ?? []).enumerated() {
        guard let alternative = channel["alternatives"]?[0] else { continue }
        let metadata = deepgramChannelMetadata(alternative: alternative, channel: index)
        if let entries = metadata["entities"]?.arrayValue {
            hasEntities = true
            entities.append(contentsOf: entries)
        }
        if let entries = metadata["speakerLabels"]?.arrayValue { labels.append(contentsOf: entries) }
    }
    if hasEntities { content["entities"] = .array(entities) }
    if !labels.isEmpty { content["speakerLabels"] = .array(labels) }
    if let utterances = readable(results?["utterances"], map: { entry -> Fields? in
        guard let text = entry["transcript"], text.stringValue != nil, let start = entry["start"], start.doubleValue != nil,
              let end = entry["end"], end.doubleValue != nil, allowsNumber(entry["channel"]),
              allowsNumber(entry["speaker"]), allowsNumber(entry["confidence"]) else { return nil }
        var item: Fields = ["channelIndex": field(entry["channel"]) ?? 0, "text": text, "startSecond": start, "endSecond": end]
        item["speaker"] = field(entry["speaker"])
        item["confidence"] = field(entry["confidence"])
        return item
    }) { content["utterances"] = .array(utterances) }

    var usage: Fields = [:]
    for feature in ["summary", "topics", "intents", "sentiment"] {
        guard let info = raw["metadata"]?["\(feature)_info"] else { continue }
        var tokens: Fields = [:]
        tokens["modelUuid"] = info["model_uuid"]?.stringValue.map(JSONValue.string)
        for key in ["input", "output"] {
            if let count = info["\(key)_tokens"]?.doubleValue, count.rounded() == count, (0...9_007_199_254_740_991).contains(count) {
                tokens["\(key)Tokens"] = .number(count)
            }
        }
        if !tokens.isEmpty { usage[feature] = .object(tokens) }
    }
    if !usage.isEmpty { content["usage"] = .object(usage) }
    return content
}

func deepgramResponseWarnings(_ raw: JSONValue) -> [AIWarning] {
    (raw["metadata"]?["warnings"]?.arrayValue ?? []).compactMap { entry in
        let message = entry["message"]?.stringValue.map(deepgramWarningValue)
        let parameter = entry["parameter"]?.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !parameter.isEmpty, entry["type"]?.stringValue?.hasPrefix("unsupported") == true {
            var option = ""
            for character in parameter {
                if option.last == "_", character.isASCII, character.isLowercase {
                    option.removeLast()
                    option += character.uppercased()
                } else { option.append(character) }
            }
            return .init(type: "unsupported", feature: "providerOptions.deepgram.\(deepgramWarningValue(option))", message: message)
        }
        guard let message else { return nil }
        let prefix = parameter.isEmpty ? "Deepgram" : "Deepgram \(deepgramWarningValue(parameter))"
        return .init(type: "other", message: "\(prefix): \(message)")
    }
}
