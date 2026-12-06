import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIMistral

// convert-to-mistral-chat-messages.test.ts and convert-to-mistral-conversation-inputs.test.ts.
@Suite struct MistralMultimodalToolResultUpstreamTests {
    @Test func convertsToolTextImagesAndPDFDataAndURLs() throws {
        let value: [JSONValue] = [
            ["type": "text", "text": "Here is the result:"],
            ["type": "file", "data": ["type": "data", "data": "base64data"], "mediaType": "image/png"],
            ["type": "file", "data": ["type": "url", "url": "https://example.com/document.pdf"], "mediaType": "application/pdf"],
            ["type": "file", "data": ["type": "data", "data": [0, 1, 2, 3]], "mediaType": "application/pdf"],
            ["type": "file", "data": ["type": "url", "url": "https://example.com/image.png"], "mediaType": "image/png"]
        ]
        let result = try mistralMessagesJSON([message(value)])
        let content: JSONValue = [
            ["type": "text", "text": "Here is the result:"],
            ["type": "image_url", "image_url": "data:image/png;base64,base64data"],
            ["type": "document_url", "document_url": "https://example.com/document.pdf"],
            ["type": "document_url", "document_url": "data:application/pdf;base64,AAECAw=="],
            ["type": "image_url", "image_url": "https://example.com/image.png"]
        ]
        #expect(result.messages == [["role": "tool", "name": "read-file", "tool_call_id": "tool-call-id-pdf", "content": content]])
        #expect(result.warnings.isEmpty)
    }

    @Test func dropsUnsupportedPartsInSourceOrderAndKeepsSupportedText() throws {
        let result = try mistralMessagesJSON([message([
            ["type": "file", "data": ["type": "reference", "reference": ["mistral": "file"]], "mediaType": "application/pdf"],
            ["type": "file", "data": ["type": "text", "text": "sample"], "mediaType": "text/plain"],
            ["type": "custom", "content": "example"],
            ["type": "file", "data": ["type": "url", "url": "https://example.com/audio"], "mediaType": "audio/wav"],
            ["type": "text", "text": "Keep this."]
        ])])
        #expect(result.messages.first?["content"] == [["type": "text", "text": "Keep this."]])
        #expect(result.warnings == [
            .init(type: "other", message: "unsupported tool content part type: file with data type: reference"),
            .init(type: "other", message: "unsupported tool content part type: file with data type: text"),
            .init(type: "other", message: "unsupported custom tool content part"),
            .init(type: "other", message: "unsupported tool content part type: file with media type: audio/wav")
        ])
    }

    @Test func conversationsRetainJSONRepresentationOfToolContent() throws {
        let value: [JSONValue] = [
            ["type": "text", "text": "Here is the result:"],
            ["type": "file", "data": ["type": "data", "data": "base64data"], "mediaType": "image/png"]
        ]
        let result = try mistralConversationInputs([message(value)], mapping: MistralConversationToolMapping(tools: [:]))
        let serialized = try #require(result.inputs.first?["result"]?.stringValue)
        #expect(result.inputs.first?["type"] == "function.result")
        #expect(try decodeJSONBody(.init(serialized.utf8)) == .array(value))
    }

    private func message(_ parts: [JSONValue]) -> AIMessage {
        .toolResult(.init(toolCallID: "tool-call-id-pdf", toolName: "read-file", result: .null,
                          modelOutput: ["type": "content", "value": .array(parts)]))
    }
}
