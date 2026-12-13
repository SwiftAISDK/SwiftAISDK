import Foundation
import SwiftAIProvider
import SwiftAIInworld
import SwiftAITransport
import Testing

private let hello = "Hello, world!"
private let tts = "inworld-tts-2"
private let flash = "inworld-tts-2-flash"

@Test func inworldSpeechRequest() async throws {
    for base in ["https://api.inworld.ai", "https://custom.inworld.example"] {
        let http = try InworldTransport()
        let model = http.provider(base: base.contains("custom") ? base + "/" : nil).speech(tts)
        _ = try await model.speak(.init(text: hello, voice: "Ashley", headers: ["X-Custom-Request": "request-value"]))
        checkHeaders(try await http.last(), url: base + "/tts/v1/voice")
        let expected: JSONValue = [
            "text": "Hello, world!", "voiceId": "Ashley", "modelId": "inworld-tts-2", "audioConfig": ["audioEncoding": "MP3"]
        ]
        #expect(try await http.body() == expected)
    }
}

@Test func inworldInvalidVoiceAndOptionsFailBeforeSending() async throws {
    let http = try InworldTransport()
    let model = http.provider().speech(tts)
    for voice: String? in [nil, "   "] {
        do {
            _ = try await model.speak(.init(text: hello, voice: voice))
            Issue.record("Missing voice was accepted")
        } catch AIError.invalidArgument(let field, _) { #expect(field == "voice") }
    }
    for options: JSONValue in [["sampleRate": 7999], ["bitRate": 1.5], ["temperature": 2.1],
        ["synthesisContext": ["previousRequests": [[:]]]], ["lipsyncConfig": ["visemeSet": "bad"]]] {
        await #expect(throws: AIError.self) {
            _ = try await model.speak(.init(text: hello, voice: "Ashley", providerOptions: ["inworld": options]))
        }
    }
    #expect(await http.requests.isEmpty)
}

@Test func inworldEncodingsAndFallback() async throws {
    let http = try InworldTransport()
    let model = http.provider().speech(tts)
    for (format, encoding) in [
        ("mp3", "MP3"), ("wav", "WAV"), ("pcm", "PCM"), ("opus", "OGG_OPUS"), ("ogg", "OGG_OPUS"),
        ("flac", "FLAC"), ("mulaw", "MULAW"), ("alaw", "ALAW"), ("WAV", "WAV"), ("aac", "MP3")
    ] {
        let result = try await model.speak(.init(text: hello, voice: "Ashley", format: format))
        #expect(try await http.body()["audioConfig"]?["audioEncoding"]?.stringValue == encoding)
        if format == "aac" {
            #expect(result.warnings == [.init(type: "unsupported", feature: "outputFormat", message:
                "Inworld does not support the output format \"aac\". Falling back to mp3. Supported formats are mp3, wav, pcm, opus, ogg, flac, mulaw, alaw.")])
        } else { #expect(result.warnings.isEmpty) }
    }
}

@Test func inworldLanguageRateAndInstructions() async throws {
    let http = try InworldTransport()
    let model = http.provider().speech(tts)
    let french = try await model.speak(.init(text: "Bonjour!", voice: "Ashley", speed: 1.25, language: "fr-FR"))
    let expected: JSONValue = [
        "text": "Bonjour!", "voiceId": "Ashley", "modelId": "inworld-tts-2", "language": "fr-FR",
        "audioConfig": ["audioEncoding": "MP3", "speakingRate": 1.25]
    ]
    #expect(try await http.body() == expected)
    #expect(french.warnings.isEmpty)
    let automatic = try await model.speak(.init(text: hello, voice: "Ashley", language: "auto"))
    #expect(try await http.body()["language"] == nil)
    #expect(automatic.warnings.isEmpty)
    let directed = try await model.speak(.init(text: hello, voice: "Ashley", instructions: "Speak excitedly"))
    #expect(try await http.body()["text"]?.stringValue == hello)
    #expect(directed.warnings == [.init(type: "unsupported", feature: "instructions", message:
        "Inworld does not support the instructions parameter. For inworld-tts-2, write steering instructions inline in the text as [tags]. The instructions option was ignored.")])
}

@Test func inworldSpeechProviderOptions() async throws {
    let http = try InworldTransport()
    let model = http.provider().speech(tts)
    let context: JSONValue = [
        "previousRequests": [["text": "Earlier sentence."]], "reasoning": "REASONING_ON",
        "reasoningContext": "Exciting narration scene."
    ]
    let options: JSONValue = [
        "sampleRate": 24000, "bitRate": 128000, "deliveryMode": "CREATIVE", "timestampType": "WORD",
        "applyTextNormalization": "ON", "enhanceGeneration": true, "synthesisContext": context,
        "enableCustomPronunciation": true, "lipsyncConfig": ["visemeSet": "OPENXR"]
    ]
    let result = try await model.speak(.init(text: hello, voice: "Ashley", format: "opus", speed: 1.1,
        language: "en-US", providerOptions: ["inworld": options]))
    let expected: JSONValue = [
        "text": "Hello, world!", "voiceId": "Ashley", "modelId": "inworld-tts-2", "language": "en-US",
        "audioConfig": ["audioEncoding": "OGG_OPUS", "speakingRate": 1.1, "sampleRateHertz": 24000, "bitRate": 128000],
        "deliveryMode": "CREATIVE", "timestampType": "WORD", "applyTextNormalization": "ON",
        "enhanceGeneration": true, "synthesisContext": context, "enableCustomPronunciation": true,
        "lipsyncConfig": ["visemeSet": "OPENXR"]
    ]
    #expect(try await http.body() == expected)
    #expect(result.warnings.isEmpty)
    let dictionaries: JSONValue = ["dictionaries": [["dictionary": "workspaces/ws-123/pronunciationDictionaries/dict-456"]]]
    _ = try await model.speak(.init(text: "Hello, Inworld!", voice: "Ashley", language: "en-US",
        providerOptions: ["inworld": ["pronunciationDictionarySettings": dictionaries, "lipsyncConfig": [:]]]))
    #expect(try await http.body()["pronunciationDictionarySettings"] == dictionaries)
    #expect(try await http.body()["lipsyncConfig"] == [:])
}

@Test func inworldModelSpecificOptions() async throws {
    let http = try InworldTransport()
    func generate(_ id: String, _ options: JSONValue, language: String? = nil) async throws -> [AIWarning] {
        try await http.provider().speech(id).speak(.init(text: hello, voice: "Ashley", language: language,
            providerOptions: ["inworld": options])).warnings
    }
    let main = try await generate(tts, ["temperature": 1.2])
    #expect(try await http.body()["temperature"] == nil)
    #expect(main == [.init(type: "unsupported", feature: "providerOptions.inworld.temperature",
        message: "Inworld ignores temperature on inworld-tts-2. Use deliveryMode instead.")])
    let fast = try await generate(flash, ["deliveryMode": "STABLE", "temperature": 0.8])
    #expect(try await http.body()["modelId"]?.stringValue == flash)
    #expect(try await http.body()["temperature"] == 0.8)
    #expect(try await http.body()["deliveryMode"] == nil)
    #expect(fast == [.init(type: "unsupported", feature: "providerOptions.inworld.deliveryMode",
        message: "Inworld ignores deliveryMode on inworld-tts-2-flash. It is only supported by inworld-tts-2.")])
    let context = try await generate(flash, [
        "synthesisContext": ["previousRequests": [["text": "Earlier line."]], "reasoning": "REASONING_ON",
                             "reasoningContext": "A calm narrator."],
        "enableCustomPronunciation": true,
        "pronunciationDictionarySettings": ["dictionaries": [["dictionary": "workspaces/w/pronunciationDictionaries/d"]]]
    ], language: "en")
    #expect(try await http.body()["synthesisContext"] == ["previousRequests": [["text": "Earlier line."]]])
    #expect(try await http.body()["enableCustomPronunciation"] == nil)
    #expect(try await http.body()["pronunciationDictionarySettings"] == nil)
    let unsupported = ["synthesisContext.reasoning", "synthesisContext.reasoningContext",
                       "enableCustomPronunciation", "pronunciationDictionarySettings"]
    let expected = unsupported.map { AIWarning(type: "unsupported", feature: "providerOptions.inworld.\($0)",
        message: "\($0) is only supported by inworld-tts-2 and was not sent for inworld-tts-2-flash.") }
    #expect(context == expected)
    let onlyReasoning = try await generate(flash, ["synthesisContext": ["reasoning": "REASONING_ON"]])
    #expect(onlyReasoning.count == 1)
    #expect(try await http.body()["synthesisContext"] == nil)
    let future = try await generate("inworld-tts-future", ["deliveryMode": "BALANCED", "temperature": 0.9])
    #expect(future.isEmpty)
    #expect(try await http.body()["modelId"] == "inworld-tts-future")
    #expect(try await http.body()["temperature"] == 0.9)
    #expect(try await http.body()["deliveryMode"] == "BALANCED")
}

@Test func inworldSpeechFixtures() async throws {
    let phrase = "Hello from the AI SDK!"
    let cases: [(String, String, JSONValue, Int?)] = [
        ("tts-default", phrase, [:], 22), ("tts-word-timestamps", phrase, ["timestampType": "WORD"], 22),
        ("tts-character-timestamps", "Hello!", ["timestampType": "CHARACTER"], 6),
        ("tts-lipsync-reasoning", "We finally made it home after a long day.",
         ["synthesisContext": ["reasoning": "REASONING_ON"], "lipsyncConfig": ["visemeSet": "OPENXR"]], 41),
        ("tts-no-speakable-text", "...", [:], nil)
    ]
    for (name, text, options, count) in cases {
        let http = try InworldTransport(name)
        let raw = try http.response.jsonValue()
        let result = try await http.provider().speech(tts).speak(.init(text: text, voice: "Ashley", providerOptions: ["inworld": options]))
        #expect(result.audio == Data(base64Encoded: try #require(raw["audioContent"]?.stringValue)))
        #expect(result.responseMetadata == AIResponseMetadata(
            timestamp: inworldDate, modelID: tts, headers: ["x-request-id": "req-123"], body: raw))
        #expect(result.requestMetadata.body == (try await http.body()))
        if name == "tts-default" {
            let expected: JSONValue = [
                "text": .string(phrase), "voiceId": "Ashley", "modelId": "inworld-tts-2", "audioConfig": ["audioEncoding": "MP3"]
            ]
            #expect(result.requestMetadata.body == expected)
        }
        if let count {
            #expect(result.usage == ["characters": .number(Double(count))])
            var metadata: [String: JSONValue] = ["processedCharactersCount": .number(Double(count))]
            if name != "tts-default" { let info: JSONValue = try #require(raw["timestampInfo"]); metadata["timestampInfo"] = info }
            if name == "tts-lipsync-reasoning" {
                metadata["reasoningInstruction"] = "Exhausted but euphoric, like a traveler collapsing onto their own bed."
            }
            #expect(result.providerMetadata == ["inworld": .object(metadata)])
            #expect(result.providerMetadata["inworld"]?["autoSteerInstruction"] == nil)
        } else {
            #expect(result.audio.isEmpty)
            #expect(result.usage == nil)
            #expect(result.providerMetadata.isEmpty)
        }
    }
}
