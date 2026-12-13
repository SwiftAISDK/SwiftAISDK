@testable import SwiftAIDeepgram
@testable import SwiftAI
@testable import SwiftAIProvider
@testable import SwiftAIProviderUtilities
@testable import SwiftAITransport
import Foundation
import Testing

// @ai-sdk/deepgram 3.1.66, deepgram-transcription-model.test.ts.
// The table preserves the release's response bodies, expected objects and Vitest snapshot.
@Test func deepgramIntelligenceReleaseResponses() async throws {
    let url = try #require(Bundle.module.url(forResource: "deepgram-intelligence", withExtension: "json"))
    let rows = try JSONDecoder().decode([JSONValue].self, from: Data(contentsOf: url))
    #expect(rows.count == 33)
    for row in rows {
        let title = try #require(row["title"]?.stringValue)
        let expected = try #require(row["expected"]?.objectValue)
        let body = try #require(row["body"])
        let transport = RecordingTransport(response: AIHTTPResponse(statusCode: 200, body: try JSONEncoder().encode(body)))
        let model = try DeepgramProvider(configuration: .init(apiKey: "test", transport: transport)).transcriptionModel("nova-3")
        let result = try await model.transcribe(.init(audio: Data([1, 2]), mimeType: "audio/wav",
                                                       providerOptions: row["options"]?.objectValue ?? [:]))
        if let text = expected["text"]?.stringValue { #expect(result.text == text, "\(title)") }
        if let value = expected["metadata"] {
            let metadata: JSONValue = result.providerMetadata.isEmpty ? .null : .object(result.providerMetadata)
            #expect(metadata == value, "\(title)")
        }
        if let usage = expected["usage"] { #expect(result.providerMetadata["deepgram"]?["usage"] == usage, "\(title)") }
        if let list = expected["segments"]?.arrayValue {
            let segments: [JSONValue] = result.segments.map {
                ["text": .string($0.text), "startSecond": .number($0.startSecond), "endSecond": .number($0.endSecond)]
            }
            #expect(segments == list, "\(title)")
        }
        if let list = expected["warnings"]?.arrayValue {
            let warnings = list.map { AIWarning(type: $0["type"]?.stringValue ?? "", feature: $0["feature"]?.stringValue,
                                                message: ($0["details"] ?? $0["message"])?.stringValue) }
            #expect(result.warnings == warnings, "\(title)")
        }
    }
}

@Test func deepgramIntelligenceLongTranscript() {
    let count = 250_000
    let words: [JSONValue] = (0..<count).map { index in
        let time = Double(index)
        return ["word": "hi", "start": .number(time), "end": .number(time + 0.5), "speaker": .number(Double(index % 2))]
    }
    let entities: [JSONValue] = (0..<count).map { index in
        ["label": "NAME", "value": "hi", "start_word": .number(Double(index)), "end_word": .number(Double(index + 1))]
    }
    let alternative: JSONValue = ["transcript": "hi", "words": .array(words), "entities": .array(entities)]
    let metadata = deepgramTranscriptionMetadata(["results": ["channels": [["alternatives": [alternative]]]]])
    #expect(metadata["speakerLabels"]?.arrayValue?.count == count)
    #expect(metadata["speakerLabels"]?.arrayValue?.last == [
        "channelIndex": 0, "text": "hi", "startSecond": 249999, "endSecond": 249999.5, "speaker": 1
    ])
    #expect(metadata["entities"]?.arrayValue?.count == count)
}

// Shared expectations from the batch, Nova and Flux release suites.
@Test func deepgramIntelligenceQueries() async throws {
    let examples: [([String: JSONValue], String)] = [
        ([:], ""), (["keyterm": .null], ""), (["keyterm": []], ""),
        (["keyterm": ""], "&keyterm="), (["keyterm": "Jane Doe"], "&keyterm=Jane+Doe"),
        (["keyterm": ["Acme", ""]], "&keyterm=Acme"),
        (["keyterm": ["  ", "Acme", "\t"]], "&keyterm=Acme"),
        (["keyterm": [" Acme "]], "&keyterm=+Acme+"),
        (["keyterm": [""]], ""), (["keyterm": [" "]], ""),
        (["keyterm": ["Acme", "Jane Doe", "one, two", "R&D", "C++", "Zürich"]],
         "&keyterm=Acme&keyterm=Jane+Doe&keyterm=one%2C+two&keyterm=R%26D&keyterm=C%2B%2B&keyterm=Z%C3%BCrich"),
        (["redactUsage": true], "&redact_usage=true"), (["redactUsage": false], "&redact_usage=false"),
        (["redactUsage": .null], ""),
        (["keyterm": ["Acme", "Jane Doe"], "mipOptOut": true, "redactUsage": true],
         "&keyterm=Acme&keyterm=Jane+Doe&mip_opt_out=true&redact_usage=true"),
        (["detectEntities": true], "&detect_entities=true"), (["detectEntities": false], "&detect_entities=false"),
        (["detectEntities": .null], "")
    ]
    for (options, suffix) in examples {
        let transport = RecordingTransport(response: jsonResponse("{}"))
        let model = try DeepgramProvider(configuration: .init(apiKey: "test", transport: transport)).transcriptionModel("nova-3")
        let result = try await model.transcribe(.init(audio: Data([1]), mimeType: "audio/wav", providerOptions: ["deepgram": .object(options)]))
        #expect(result.warnings.isEmpty)
        let url = try #require(await transport.requests().first?.url)
        #expect(url.path == "/v1/listen")
        #expect(url.query == "model=nova-3" + suffix)
        for id in ["nova-3", "flux-general-en"] {
            let flux = id.hasPrefix("flux")
            let sockets = ParitySockets()
            let stream = try await parityStream(sockets, options: options, model: id)
            let collected = parityCollect(stream)
            let endpoint = try #require(await sockets.requests.first?.url)
            #expect(endpoint.path == (flux ? "/v2/listen" : "/v1/listen"))
            let tail = flux && options["detectEntities"] != nil ? "" : suffix
            #expect(endpoint.query == "model=\(id)&encoding=linear16&sample_rate=16000" + tail)
            sockets.socket.open()
            try await parityWait { await sockets.socket.sent.last == .text(deepgramCloseTranscription) }
            sockets.socket.serverClose()
            let parts = try await collected.value
            guard case let .streamStart(warnings) = parts.first else { Issue.record("Missing stream start"); continue }
            if flux && options["detectEntities"] == true {
                #expect(warnings.map(\.type) == ["unsupported"])
                #expect(warnings.map(\.feature) == ["providerOptions.deepgram.detectEntities"])
            } else { #expect(warnings.isEmpty) }
        }
    }
}

@Test func deepgramIntelligenceInvalidOptionsNeverConnect() async throws {
    let cases: [[String: JSONValue]] = [
        ["keyterm": ["Acme", 42]], ["redactUsage": "true"], ["redactUsage": 1], ["redactUsage": "yes"]
    ]
    for options in cases {
        let transport = RecordingTransport(response: jsonResponse("{}"))
        let model = try DeepgramProvider(configuration: .init(apiKey: "test", transport: transport)).transcriptionModel("nova-3")
        do {
            _ = try await model.transcribe(.init(audio: Data([1]), mimeType: "audio/wav", providerOptions: ["deepgram": .object(options)]))
            Issue.record("Invalid options accepted")
        } catch let AIError.invalidArgument(argument, _) { #expect(argument.hasPrefix("providerOptions")) }
        #expect(await transport.requests().isEmpty)
        for id in ["nova-3", "flux-general-en"] {
            let sockets = ParitySockets()
            do {
                _ = try await parityStream(sockets, options: options, model: id)
                Issue.record("Invalid options accepted")
            } catch let AIError.invalidArgument(argument, _) { #expect(argument.hasPrefix("providerOptions")) }
            #expect(await sockets.requests.isEmpty)
        }
    }
}

@Test func deepgramIntelligenceSpeechTags() async throws {
    for tags in [["tag1", "tag2"], []] {
        let transport = RecordingTransport(response: AIHTTPResponse(statusCode: 200, body: Data(count: 100)))
        let model = try DeepgramProvider(configuration: .init(apiKey: "test", transport: transport)).speechModel("aura-2")
        _ = try await model.speak(.init(text: "Hello, welcome to Deepgram!", voice: "helena",
                                         providerOptions: ["deepgram": ["tag": .array(tags.map(JSONValue.string))]]))
        let url = try #require(await transport.requests().first?.url)
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        #expect(items.filter { $0.name == "tag" }.compactMap(\.value) == tags)
    }
}

@Test func deepgramIntelligenceTranscriptionCatalog() throws {
    let ids = [
        "base", "base-conversationalai", "base-finance", "base-general", "base-meeting",
        "base-phonecall", "base-video", "base-voicemail", "enhanced", "enhanced-finance",
        "enhanced-general", "enhanced-meeting", "enhanced-phonecall", "flux-general-en", "flux-general-multi",
        "nova", "nova-2", "nova-2-atc", "nova-2-automotive", "nova-2-conversationalai",
        "nova-2-drivethru", "nova-2-finance", "nova-2-general", "nova-2-medical", "nova-2-meeting",
        "nova-2-phonecall", "nova-2-video", "nova-2-voicemail", "nova-3", "nova-3-general",
        "nova-3-medical", "nova-general", "nova-medical", "nova-phonecall",
    ]
    let nova = ids.filter { $0.hasPrefix("nova-3") }
    let flux = ids.filter { $0.hasPrefix("flux") }
    #expect(nova == ["nova-3", "nova-3-general", "nova-3-medical"])
    #expect(flux == ["flux-general-en", "flux-general-multi"])
    for id in ids {
        let options = try #require(deepgramModelCapabilities(id)?.endpoints["transcription"]?.providerOptions)
        #expect(options["keyterm"]?.support == (nova.contains(id) || flux.contains(id) ? .supported : .unsupported))
        let entities: AIModelFeatureSupport = flux.contains(id) ? .unsupported :
            (id.hasPrefix("base") ? .conditional("Batch transcription only.") : .supported)
        #expect(options["detectEntities"]?.support == entities)
        #expect(options["replace"]?.description == "Find and replace terms in the transcript, as `find:replacement`.")
    }
    #expect(deepgramModelCapabilities("nova-4-preview") == nil)
}

@Test func deepgramIntelligenceStreamingMetadata() async throws {
    func check(_ text: String = "Hello!", channel: Int = 0, words: JSONValue = [], entities: JSONValue? = nil,
               onAlternative: Bool = false, detect: Bool? = nil, expected: [String: JSONValue]) async throws {
        let sockets = ParitySockets()
        let stream = try await parityStream(sockets, options: detect.map { ["detectEntities": .bool($0)] })
        let collected = parityCollect(stream)
        sockets.socket.open()
        try await parityWait { await sockets.socket.sent.last == .text(deepgramCloseTranscription) }
        let url = try #require(await sockets.requests.first?.url)
        if let detect { #expect(url.query?.hasSuffix("&detect_entities=\(detect)") == true) }
        var alternative: [String: JSONValue] = ["transcript": .string(text), "words": words]
        if onAlternative { alternative["entities"] = entities }
        for final in [false, true] {
            var event: [String: JSONValue] = [
                "type": "Results", "is_final": .bool(final), "speech_final": .bool(final),
                "start": 0, "duration": 1.5, "channel_index": [.number(Double(channel)), 2],
                "channel": ["alternatives": [.object(alternative)]]
            ]
            if !onAlternative { event["entities"] = entities }
            sockets.socket.message(String(decoding: try JSONEncoder().encode(event), as: UTF8.self))
        }
        sockets.socket.message(#"{"type":"Metadata","duration":1.5}"#)
        let parts = try await collected.value
        #expect(parts.first == .streamStart(warnings: []))
        #expect(parts.contains(.transcriptPartial(id: nil, text: text, startSecond: 0, durationInSeconds: 1.5,
                                                  channelIndex: channel, providerMetadata: ["deepgram": ["speechFinal": false]])))
        var metadata = expected
        metadata["speechFinal"] = true
        #expect(parts.contains(.transcriptFinal(id: nil, text: text, startSecond: 0, endSecond: 1.5,
                                                channelIndex: channel, providerMetadata: ["deepgram": .object(metadata)])))
        guard case let .finish(result) = parts.last else { Issue.record("Missing final result"); return }
        #expect(result.text == text)
    }
    try await check("Hello! Acme.", channel: 1, words: [
        ["word": "hello", "punctuated_word": "Hello!", "start": 0.2, "end": 0.8, "speaker": 0],
        ["word": "acme", "punctuated_word": "Acme.", "start": 0.9, "end": 1.3, "speaker": 1]
    ], entities: [["label": "ORGANIZATION", "value": "Acme", "confidence": 0.9, "start_word": 1, "end_word": 2]],
    expected: [
        "entities": [["channelIndex": 1, "label": "ORGANIZATION", "value": "Acme", "confidence": 0.9, "startWord": 1, "endWord": 2]],
        "speakerLabels": [
            ["channelIndex": 1, "text": "Hello!", "startSecond": 0.2, "endSecond": 0.8, "speaker": 0],
            ["channelIndex": 1, "text": "Acme.", "startSecond": 0.9, "endSecond": 1.3, "speaker": 1]
        ]
    ])
    let entity: JSONValue = ["label": "NAME", "value": "Hello", "start_word": 0, "end_word": 1]
    let names: JSONValue = [["channelIndex": 0, "label": "NAME", "value": "Hello", "startWord": 0, "endWord": 1]]
    try await check(entities: [entity], onAlternative: true, expected: ["entities": names])
    let malformed: JSONValue = ["label": "NAME", "value": .null, "start_word": 0, "end_word": 1]
    let badWords: JSONValue = [["word": "hello", "punctuated_word": "Hello!", "start": 0.2, "end": 0.8, "speaker": "zero"]]
    try await check(words: badWords, entities: "unexpected", expected: [:])
    try await check(words: badWords, entities: [malformed, 42], expected: [:])
    try await check(words: [
        ["word": "hello", "punctuated_word": "Hello", "start": 0.2, "end": 0.5, "speaker": 0],
        ["word": "there", "start": 0.5, "end": 0.8, "speaker": "one"]
    ], entities: [["label": "NAME", "value": "Hello", "end_word": 1], entity, malformed,
                  ["label": "NAME", "value": "Hello", "start_word": "0", "end_word": "1"]],
    expected: ["entities": names, "speakerLabels": [["channelIndex": 0, "text": "Hello", "startSecond": 0.2, "endSecond": 0.5, "speaker": 0]]])
    try await check("Call Jane at Acme.", entities: [
        ["label": "NAME", "value": "Jane", "raw_value": "jane", "confidence": 0.98, "start_word": 1, "end_word": 2],
        ["label": "ORGANIZATION", "value": "Acme", "raw_value": "acme", "confidence": 0.95, "start_word": 3, "end_word": 4]
    ], detect: true, expected: ["entities": [
        ["channelIndex": 0, "label": "NAME", "value": "Jane", "rawValue": "jane", "confidence": 0.98, "startWord": 1, "endWord": 2],
        ["channelIndex": 0, "label": "ORGANIZATION", "value": "Acme", "rawValue": "acme", "confidence": 0.95, "startWord": 3, "endWord": 4]
    ]])
    try await check("Call Jane at Acme.", detect: false, expected: [:])
}
