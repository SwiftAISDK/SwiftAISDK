import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
import SwiftAIGoogle
@testable import SwiftAIGoogleVertex

@Suite struct GoogleVertexFileInspectionTests {
    @Test func generateContentPreservesSelectionsOnGoogleCloudStorageToolFiles() async throws {
        let transport = RecordingTransport(response: jsonResponse(
            #"{"candidates":[{"content":{"parts":[{"text":"done"}]},"finishReason":"STOP"}]}"#
        ))
        let provider = try makeProvider(transport)
        let options = GoogleFilePartOptions(documentMetadata: .init(startPage: 3, endPage: 4))
        let part: JSONValue = [
            "type": "file", "mediaType": "application/pdf",
            "data": ["type": "url", "url": "gs://test-bucket/report.pdf"],
            "providerOptions": ["googleVertex": options.jsonValue, "google": ["documentMetadata": ["startPage": 7]]]
        ]
        let result = AIToolResult(
            toolCallID: "call-1", toolName: "view_file", result: .null,
            modelOutput: ["type": "content", "value": [part]]
        )
        let model = try provider.languageModel("gemini-4-hydrogen")
        _ = try await model.generate(.init(messages: [.toolResult(result)]))
        let requests = await transport.requests()
        #expect(requests.count == 1)
        let body = try decodeJSONBody(try #require(requests.first?.body))
        let response = body["contents"]?[0]?["parts"]?[0]?["functionResponse"]
        let expected: JSONValue = [
            "fileData": ["mimeType": "application/pdf", "fileUri": "gs://test-bucket/report.pdf"],
            "documentMetadata": ["startPage": 3, "endPage": 4]
        ]
        #expect(response?["id"] == nil)
        #expect(response?["parts"] == [expected])
    }

    @Test func interactionsForwardsDocumentSelectionWithCallIDAndSignature() async throws {
        let transport = RecordingTransport(response: jsonResponse(
            #"{"id":"interaction-1","status":"completed","steps":[{"type":"model_output","content":[{"type":"text","text":"done"}]}]}"#
        ))
        let model = try makeProvider(transport).interactionsModel("gemini-4-hydrogen")
        let uri = "https://generativelanguage.googleapis.com/v1beta/files/inspection"
        let options = GoogleInteractionsFileOptions(
            resolution: .high, processing: .selection(.init(pageOptions: .init(startPage: 3, endPage: 4)))
        )
        let part: JSONValue = [
            "type": "file", "mediaType": "application/pdf",
            "data": ["type": "url", "url": .string(uri)],
            "providerOptions": ["google": options.jsonValue]
        ]
        let result = AIToolResult(
            toolCallID: "call-1", toolName: "view_file", result: .null, modelOutput: ["type": "content", "value": [part]],
            providerMetadata: ["google": ["signature": "proof"]]
        )
        let answer = try await model.generate(.init(messages: [.toolResult(result)]))
        let body = try decodeJSONBody(try #require((await transport.requests()).first?.body))
        let file: JSONValue = [
            "type": "document", "uri": .string(uri), "mime_type": "application/pdf", "resolution": "high",
            "processing": ["type": "static", "page_options": ["start_page": 3, "end_page": 4]]
        ]
        let expected: JSONValue = [
            "type": "function_result", "call_id": "call-1", "name": "view_file", "signature": "proof", "result": [file]
        ]
        #expect(body["input"] == [expected])
        #expect(isURLSupported(mediaType: "application/pdf", url: uri, supportedURLs: model.supportedURLs))
        #expect(answer.warnings.isEmpty)
    }

    @Test func vertexReplaysSignedMCPCallsWithGoogleToolNames() async throws {
        // Shared Google Interactions converter, 4.0.139 / Vertex 5.0.161.
        let transport = RecordingTransport(response: jsonResponse(#"""
        {"id":"interaction-1","status":"completed","steps":[
          {"type":"mcp_server_tool_call","id":"mcp-collision-1","name":"file_search","server_name":"docs",
           "arguments":{"query":"readme"},"signature":"mcp-call-sig"},
          {"type":"mcp_server_tool_result","call_id":"mcp-collision-1","name":"file_search",
           "result":{"matches":["README.md"]},"signature":"mcp-res-sig"}
        ]}
        """#))
        let model = try makeProvider(transport).interactionsModel("gemini-4-hydrogen")
        let first = try await model.generate(.init(messages: [.user("Search docs")]))
        guard case let .toolCall(call) = first.content.first, case let .toolResult(result) = first.content.last else {
            Issue.record("Expected MCP call and result")
            return
        }
        #expect(call.providerMetadata["google"]?["serverName"] == "docs")
        #expect(result.providerMetadata["google"]?["interactionId"] == "interaction-1")
        let answer = try await model.generate(.init(messages: [
            .user("Search docs"), .init(role: .assistant, content: [.toolCall(call), .toolResult(result)]), .user("Continue")
        ]))
        let body = try decodeJSONBody(try #require((await transport.requests()).last?.body))
        let expectedCall: JSONValue = ["type": "mcp_server_tool_call", "id": "mcp-collision-1", "name": "file_search",
                                        "server_name": "docs", "arguments": ["query": "readme"], "signature": "mcp-call-sig"]
        let expectedResult: JSONValue = ["type": "mcp_server_tool_result", "call_id": "mcp-collision-1", "name": "file_search",
                                          "server_name": "docs", "result": ["matches": ["README.md"]], "signature": "mcp-res-sig"]
        #expect(body["input"]?[1] == expectedCall)
        #expect(body["input"]?[2] == expectedResult)
        #expect(answer.warnings.isEmpty)
    }

    private func makeProvider(_ transport: RecordingTransport) throws -> GoogleVertexProvider {
        try AIProviders.googleVertex(configuration: .init(
            project: "test-project", location: "us-central1", accessToken: "token", transport: transport
        ))
    }
}
