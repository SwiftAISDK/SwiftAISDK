import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
@testable import SwiftAIOpenAI

// openai-batch.test.ts, @ai-sdk/openai@4.0.125.
@Suite struct OpenAIReleasedBatchRetentionTests {
    private let france = AIBatchRequest.text(.init(
        id: "france",
        modelID: "gpt-5.6",
        request: .init(messages: [.user("What is the capital of France?")])
    ))

    @Test(arguments: [172_800, 3_600, 2_592_000])
    func sendsOutputExpiryAsCreatedAtSeconds(_ seconds: Int) async throws {
        try await assertStartOutputExpiry(
            providerName: nil, options: ["openai": ["outputFileExpiresAfter": .number(Double(seconds))]],
            expectedSeconds: seconds
        )
    }

    @Test(arguments: [
        (["azure": ["outputFileExpiresAfter": 3_600]], 3_600),
        (["openai": ["outputFileExpiresAfter": 7_200]], 7_200),
        (["azure": ["outputFileExpiresAfter": 3_600], "openai": ["outputFileExpiresAfter": 7_200]], 3_600)
    ] as [([String: JSONValue], Int)])
    func followsAzureNamespaceAndFallback(_ options: [String: JSONValue], _ seconds: Int) async throws {
        try await assertStartOutputExpiry(providerName: "azure", options: options, expectedSeconds: seconds)
    }

    @Test(arguments: [3_599.0, 2_592_001.0, 3_600.5])
    func rejectsInvalidOutputExpiryBeforeUpload(_ seconds: Double) async throws {
        let transport = RecordingTransport(response: jsonResponse(#"{"id":"file-input"}"#))
        let provider = try OpenAIProvider(configuration: .init(apiKey: "test-api-key", transport: transport))
        await #expect(throws: AIError.invalidArgument(
            argument: "providerOptions.openai.outputFileExpiresAfter",
            message: "outputFileExpiresAfter must be an integer from 3600 through 2592000."
        )) {
            _ = try await provider.experimentalBatch().startBatch(.init(
                requests: [france], providerOptions: ["openai": ["outputFileExpiresAfter": .number(seconds)]]
            ))
        }
        #expect(await transport.requests().isEmpty)
    }

    @Test(arguments: [
        ("file-output", "file-errors"), ("file-output", nil), (nil, "file-errors"), ("", "file-errors"), ("", ""), (nil, nil)
    ] as [(String?, String?)])
    func exposesOnlyUsableFileIDsOnStatusAndList(_ outputFileID: String?, _ errorFileID: String?) async throws {
        var batch: [String: JSONValue] = [
            "id": "batch_123", "status": outputFileID == nil && errorFileID == nil ? "in_progress" : "completed",
            "request_counts": ["total": 2, "completed": outputFileID == nil ? 0 : 1, "failed": outputFileID == nil ? 2 : 1]
        ]
        // The final case exercises a response with missing properties.
        if outputFileID != nil || errorFileID != nil {
            batch["output_file_id"] = outputFileID.map(JSONValue.string) ?? .null
            batch["error_file_id"] = errorFileID.map(JSONValue.string) ?? .null
        }
        let batchBody = JSONValue.object(batch)
        let listed: JSONValue = ["data": .array([batchBody]), "has_more": false]
        let transport = RecordingTransport(responses: [
            jsonResponse(String(decoding: try encodeJSONBody(batchBody), as: UTF8.self)),
            jsonResponse(String(decoding: try encodeJSONBody(listed), as: UTF8.self))
        ])
        let provider = try OpenAIProvider(configuration: .init(apiKey: "test-api-key", transport: transport))
        let model = provider.experimentalBatch()
        let status = try await model.getBatchStatus(.init(batchID: "batch_123"))
        let page = try await model.listBatches(.init())
        var expected: [String: JSONValue] = [:]
        if let outputFileID, !outputFileID.isEmpty { expected["outputFileId"] = .string(outputFileID) }
        if let errorFileID, !errorFileID.isEmpty { expected["errorFileId"] = .string(errorFileID) }
        let expectedMetadata: [String: JSONValue] = expected.isEmpty ? [:] : ["openai": .object(expected)]
        #expect(status.providerMetadata == expectedMetadata)
        #expect(status.requestCounts == AIBatchRequestCounts(
            total: 2, pending: 0, completed: outputFileID == nil ? 0 : 1, failed: outputFileID == nil ? 2 : 1
        ))
        let listedBatch = try #require(page.batches.first)
        #expect(listedBatch.batchID == "batch_123")
        #expect(listedBatch.status == status)
        #expect(page.providerMetadata.isEmpty)
    }

    private func assertStartOutputExpiry(
        providerName: String?,
        options: [String: JSONValue],
        expectedSeconds: Int
    ) async throws {
        let transport = RecordingTransport(responses: [
            jsonResponse(#"{"id":"file-input"}"#),
            jsonResponse(#"{"id":"batch_123","status":"validating","output_file_id":"file-output","error_file_id":"file-errors"}"#)
        ])
        let provider = try OpenAIProvider(configuration: .init(
            apiKey: "test-api-key", transport: transport, name: providerName
        ))
        let started = try await provider.experimentalBatch().startBatch(
            .init(requests: [france], providerOptions: options)
        )
        let requests = await transport.requests()
        #expect(requests.count == 2)
        let create = try decodeJSONBody(#require(requests.last?.body))
        #expect(create == [
            "input_file_id": "file-input",
            "endpoint": "/v1/responses",
            "completion_window": "24h",
            "output_expires_after": ["anchor": "created_at", "seconds": .number(Double(expectedSeconds))]
        ])
        #expect(started.status.providerMetadata.isEmpty)
        #expect(started.providerMetadata == ["openai": ["inputFileId": "file-input"]])
    }
}
