@testable import SwiftAIOpenAICompatible
@testable import SwiftAI
@testable import SwiftAIProvider
@testable import SwiftAIProviderUtilities
@testable import SwiftAITransport
import Foundation
import Testing
@testable import SwiftAIOpenAI

@Test(arguments: [true, false])
func openAIWebSearchReplaysImageResultsWithoutStorage(_ includeAction: Bool) async throws {
    let action: JSONValue = ["type": "search", "query": "Golden Gate Bridge sunset", "queries": ["Golden Gate Bridge sunset"]]
    let id = includeAction ? "ws_image_results" : "ws_results_only"
    let image: JSONValue = includeAction ? [
        "type": "imageResult", "imageUrl": "https://cdn.example/golden-gate.jpg", "sourceWebsiteUrl": "https://example.com/golden-gate",
        "thumbnailUrl": "https://cdn.example/golden-gate-thumb.jpg", "caption": "Golden Gate Bridge at sunset",
        "imageWidth": 2400, "imageHeight": 1600, "thumbnailWidth": 640, "thumbnailHeight": 427
    ] : ["type": "imageResult", "imageUrl": "https://cdn.example/eiffel.jpg", "sourceWebsiteUrl": "https://example.com/eiffel", "caption": "Eiffel Tower at sunset"]
    let text: JSONValue = ["type": "textResult", "url": "https://example.com/article", "title": "Golden Gate Bridge", "snippet": "Scenic sunset viewpoints."]
    var payload: [String: JSONValue] = ["results": includeAction ? [image, text] : [image]]
    if includeAction { payload["action"] = action }
    let value: JSONValue = .object(payload)
    let tool = AIToolResult(toolCallID: id, toolName: "web_search", result: ["type": "json", "value": value])
    let transport = RecordingTransport(response: jsonResponse(#"{"id":"resp-1","status":"completed","output_text":"done"}"#))
    let model = try OpenAIProvider(configuration: .init(apiKey: "key", transport: transport)).responses("gpt-6-luna")
    let result = try await model.generate(.init(messages: [.init(role: .assistant, content: [.toolResult(tool)])], extraBody: ["store": false]))
    #expect(result.warnings.isEmpty)
    let body = try decodeJSONBody(#require(await transport.requests().first?.body))
    let wire: JSONValue = includeAction ? [
        ["type": "image_result", "image_url": "https://cdn.example/golden-gate.jpg", "source_website_url": "https://example.com/golden-gate",
         "thumbnail_url": "https://cdn.example/golden-gate-thumb.jpg", "caption": "Golden Gate Bridge at sunset",
         "image_width": 2400, "image_height": 1600, "thumbnail_width": 640, "thumbnail_height": 427],
        ["type": "text_result", "url": "https://example.com/article", "title": "Golden Gate Bridge", "snippet": "Scenic sunset viewpoints."]
    ] : [["type": "image_result", "image_url": "https://cdn.example/eiffel.jpg", "source_website_url": "https://example.com/eiffel", "caption": "Eiffel Tower at sunset"]]
    var expected: [String: JSONValue] = ["type": "web_search_call", "id": .string(id), "status": "completed", "results": wire]
    if includeAction { expected["action"] = action }
    #expect(body["input"] == [.object(expected)])
}

@Test func openAIResponsesReplaysProviderExecutedSearchWithStorageDisabledLikeUpstream() async throws {
    let transport = RecordingTransport(response: jsonResponse(#"{"id":"resp-1","status":"completed","output_text":"done"}"#))
    let provider = try AIProviders.openAI(configuration: OpenAIProviderSettings(apiKey: "test-key", transport: transport))
    let model = try provider.languageModel("gpt-5.1")

    let result = try await model.generate(LanguageModelRequest(
        messages: [
            AIMessage(role: .assistant, content: [
                .text("Let me search for recent news from San Francisco."),
                .toolCall(AIToolCall(
                    id: "ws_67cf2b3051e88190b006770db6fdb13d",
                    name: "web_search",
                    arguments: #"{"query":"San Francisco major news events June 22 2025"}"#,
                    providerExecuted: true
                )),
                .toolResult(AIToolResult(
                    toolCallID: "ws_67cf2b3051e88190b006770db6fdb13d",
                    toolName: "web_search",
                    result: [
                        "type": "json",
                        "value": [
                            "action": [
                                "type": "search",
                                "query": "San Francisco major news events June 22 2025"
                            ],
                            "sources": [
                                [
                                    "type": "url",
                                    "url": "https://patch.com/california/san-francisco/calendar"
                                ]
                            ]
                        ]
                    ]
                )),
                .text("Based on the search results, several significant events took place in San Francisco yesterday (June 22, 2025).")
            ])
        ],
        extraBody: ["store": false]
    ))

    let body = try decodeJSONBody(try #require((await transport.requests()).first?.body))
    let input = try #require(body["input"]?.arrayValue)
    #expect(input.count == 3)
    #expect(input[0]["role"]?.stringValue == "assistant")
    #expect(input[0]["content"]?.stringValue == "Let me search for recent news from San Francisco.")
    #expect(input[1]["type"] == "web_search_call")
    #expect(input[1]["id"] == "ws_67cf2b3051e88190b006770db6fdb13d")
    #expect(input[1]["action"]?["query"] == "San Francisco major news events June 22 2025")
    #expect(input[2]["role"]?.stringValue == "assistant")
    #expect(input[2]["content"]?.stringValue == "Based on the search results, several significant events took place in San Francisco yesterday (June 22, 2025).")
    #expect(result.warnings.isEmpty)
}

@Test func openAIResponsesSkipsExecutionDeniedAssistantToolResultsLikeUpstream() async throws {
    let transport = RecordingTransport(response: jsonResponse(#"{"id":"resp-1","status":"completed","output_text":"done"}"#))
    let provider = try AIProviders.openAI(configuration: OpenAIProviderSettings(apiKey: "test-key", transport: transport))
    let model = try provider.languageModel("gpt-5.1")

    let result = try await model.generate(LanguageModelRequest(
        messages: [
            AIMessage(role: .assistant, content: [
                .text("I need approval before running that tool."),
                .toolResult(AIToolResult(
                    toolCallID: "ws_denied_123",
                    toolName: "web_search",
                    result: ["type": "execution-denied", "reason": "User denied the tool execution"]
                )),
                .toolResult(AIToolResult(
                    toolCallID: "ws_denied_json_123",
                    toolName: "web_search",
                    result: [
                        "type": "json",
                        "value": [
                            "type": "execution-denied",
                            "reason": "User denied the tool execution"
                        ]
                    ]
                )),
                .text("The tool was not run.")
            ])
        ],
        extraBody: ["store": false]
    ))

    let body = try decodeJSONBody(try #require((await transport.requests()).first?.body))
    let input = try #require(body["input"]?.arrayValue)
    #expect(input.count == 2)
    #expect(input[0]["content"]?.stringValue == "I need approval before running that tool.")
    #expect(input[1]["content"]?.stringValue == "The tool was not run.")
    #expect(result.warnings.isEmpty)
}
