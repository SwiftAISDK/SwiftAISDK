import Foundation
import SwiftAIProvider

/// Inworld validates only known fields and strips unrecognized object properties.
/// Request fields are optional unless required explicitly. Response fields can also be null.
indirect enum InworldField: Sendable {
    case string, number, boolean, integer(ClosedRange<Double>), range(ClosedRange<Double>)
    case choice(Set<String>), list(InworldField), object([String: InworldField]), required(InworldField)

    private static let positive = Self.integer(1...9_007_199_254_740_991)
    private static let labels = ["age", "gender", "emotion", "vocalStyle", "accent"]
    static let speech = Self.object([
        "sampleRate": .integer(8000...48000), "bitRate": positive,
        "deliveryMode": .choice(["STABLE", "BALANCED", "CREATIVE"]), "temperature": .range(0...2),
        "timestampType": .choice(["WORD", "CHARACTER"]), "applyTextNormalization": .choice(["ON", "OFF"]),
        "enhanceGeneration": .boolean, "enableCustomPronunciation": .boolean,
        "synthesisContext": .object([
            "previousRequests": .list(.object(["text": .required(.string)])),
            "reasoning": .choice(["REASONING_ON"]), "reasoningContext": .string
        ]),
        "pronunciationDictionarySettings": .object([
            "dictionaries": .required(.list(.object(["dictionary": .required(.string)])))
        ]),
        "lipsyncConfig": .object(["visemeSet": .choice(["OPENXR"])])
    ])
    static let transcription = Self.object([
        "audioEncoding": .choice(["AUTO_DETECT", "LINEAR16", "MP3", "OGG_OPUS", "FLAC", "MP4", "MXF", "WEBM"]),
        "language": .string, "sampleRate": positive, "numberOfChannels": positive,
        "prompts": .list(.string), "includeWordTimestamps": .boolean,
        "voiceProfile": .object([
            "enableVoiceProfile": .boolean, "topN": positive,
            "allowedLabels": .object(Dictionary(uniqueKeysWithValues: labels.map { ($0, .list(.string)) }))
        ])
    ])

    static let speechResponse = Self.object([
        "audioContent": .required(.string),
        "usage": .object(["processedCharactersCount": .number, "modelId": .string]),
        "reasoningInstruction": .string,
        "timestampInfo": .object([
            "wordAlignment": .object([
                "words": .list(.string), "wordStartTimeSeconds": .list(.number), "wordEndTimeSeconds": .list(.number),
                "phoneticDetails": .list(.object([
                    "wordIndex": .number, "isPartial": .boolean,
                    "phones": .list(.object([
                        "phoneSymbol": .string, "startTimeSeconds": .number, "durationSeconds": .number, "visemeSymbol": .string
                    ]))
                ]))
            ]),
            "characterAlignment": .object([
                "characters": .list(.string), "characterStartTimeSeconds": .list(.number), "characterEndTimeSeconds": .list(.number)
            ]),
            "lipsyncAlignment": .object([
                "visemes": .list(.string), "visemeStartTimeSeconds": .list(.number), "visemeEndTimeSeconds": .list(.number)
            ])
        ])
    ])
    static let transcriptionResponse = Self.object([
        "usage": .object(["transcribedAudioMs": .number, "modelId": .string]),
        "transcription": .object([
            "transcript": .string, "isFinal": .boolean,
            "wordTimestamps": .list(.object([
                "word": .string, "confidence": .number, "startTimeMs": .number, "endTimeMs": .number, "speaker": .number
            ])),
            "voiceProfile": .object(Dictionary(uniqueKeysWithValues: labels.map {
                ($0, .list(.object(["label": .string, "confidence": .number])))
            }))
        ])
    ])

    func options(_ namespace: JSONValue?) throws -> JSONValue {
        guard let namespace, namespace != .null else { return [:] }
        return try parse(namespace, path: "providerOptions.inworld", response: nil)
    }

    func parse(_ value: JSONValue, path: String = "response", response: String?) throws -> JSONValue {
        func invalid(_ field: String) -> AIError {
            if let response { return .invalidResponse(provider: response, message: "Invalid \(field).") }
            return .invalidArgument(argument: field, message: "Invalid Inworld option at \(field).")
        }
        switch (self, value) {
        case (.string, .string), (.boolean, .bool), (.number, .number): return value
        case let (.integer(range), .number(n)) where range.contains(n) && n.rounded() == n: return value
        case let (.range(range), .number(n)) where range.contains(n): return value
        case let (.choice(values), .string(s)) where values.contains(s): return value
        case let (.required(field), _): return try field.parse(value, path: path, response: response)
        case let (.list(field), .array(items)):
            return .array(try items.map { try field.parse($0, path: path, response: response) })
        case let (.object(fields), .object(input)):
            var output: [String: JSONValue] = [:]
            for (key, field) in fields {
                let child = "\(path).\(key)"
                if case .required = field {
                    guard let item = input[key] else { throw invalid(child) }
                    output[key] = try field.parse(item, path: child, response: response)
                } else if let item = input[key] {
                    output[key] = response != nil && item == .null ? .null : try field.parse(item, path: child, response: response)
                }
            }
            return .object(output)
        default: throw invalid(path)
        }
    }
}
