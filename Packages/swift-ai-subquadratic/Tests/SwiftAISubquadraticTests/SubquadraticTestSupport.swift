import Foundation
import SwiftAIProvider
import SwiftAISubquadratic
import SwiftAITransport
import Testing

// Fixtures copied from @ai-sdk/subquadratic@3.0.2, release 768cd3ac4d4940cfe989a32d48dd3701d2ab835e.
func subqFixture(_ name: String, extension suffix: String = "json") throws -> Data {
    try Data(contentsOf: #require(Bundle.module.url(forResource: name, withExtension: suffix)))
}

actor SubquadraticTestTransport: AIStreamingTransport {
    private let response: AIHTTPResponse
    private(set) var requests: [AIHTTPRequest] = []

    init(body: Data, status: Int = 200, headers: [String: String] = ["content-type": "application/json", "x-trace": "trace-1"]) {
        response = AIHTTPResponse(statusCode: status, headers: headers, body: body)
    }

    init(json: JSONValue, status: Int = 200) throws {
        self.init(body: try encodeJSONBody(json), status: status)
    }

    func send(_ request: AIHTTPRequest) async throws -> AIHTTPResponse {
        requests.append(request)
        return response
    }

    func stream(_ request: AIHTTPRequest) async throws -> AIHTTPStreamResponse {
        requests.append(request)
        let data = response.body
        return AIHTTPStreamResponse(statusCode: response.statusCode, headers: response.headers, body: AsyncThrowingStream { continuation in
            continuation.yield(data)
            continuation.finish()
        })
    }

    func recordedRequest() throws -> AIHTTPRequest {
        #expect(requests.count == 1)
        return try #require(requests.first)
    }

    func requestBody() throws -> JSONValue {
        let request = try recordedRequest()
        return try decodeJSONBody(#require(request.body))
    }
}

let subqPrompt = [AIMessage.user("What is 17*23? Reply with only the number.")]

func subqChat(_ transport: SubquadraticTestTransport) -> any LanguageModel {
    createSubquadratic(configuration: .init(apiKey: "test-key", environment: [:], transport: transport))("subq-savant-1.4")
}
