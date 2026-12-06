import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIXAI

// xai-image-model.test.ts, URL response and storageOptions cases.
@Suite struct XAIImageStorageUpstreamTests {
    @Test(arguments: ["b64_json", "url"])
    func sendsStorageOptionsAndReturnsFileOutput(_ format: String) async throws {
        let url = "https://example.com/first-image.jpg"
        let imageFields = format == "url" ? #""url":"https://example.com/first-image.jpg""# : #""b64_json":"dGVzdA==""#
        let response = jsonResponse("""
            {"data":[{\(imageFields),"file_output":{"file_id":"file_123","filename":"otter.jpg","expires_at":1800003600,"public_url":"https://files-cdn.example.com/token/file_123.jpg","public_url_expires_at":1800003600}}]}
            """)
        let transport = RecordingTransport(responses: [response, .init(statusCode: 200, headers: [:], body: Data("first-image".utf8))])
        let model = try AIProviders.xAI(configuration: .init(apiKey: "test-api-key", baseURL: "https://api.example.com", transport: transport))
            .imageModel("grok-imagine-image")
        let result = try await model.generateImage(.init(prompt: "An otter", count: 1, providerOptions: ["xai": [
            "responseFormat": .string(format), "storageOptions": ["filename": "otter.jpg", "expiresAfter": 3600, "publicUrl": true]
        ]]))
        let requests = await transport.requests()
        let body = try decodeJSONBody(try #require(requests.first?.body))
        #expect(body == [
            "model": "grok-imagine-image", "prompt": "An otter", "n": 1, "response_format": .string(format),
            "storage_options": ["filename": "otter.jpg", "expires_after": 3600, "public_url": true]
        ])
        #expect(result.base64Images == [format == "url" ? Data("first-image".utf8).base64EncodedString() : "dGVzdA=="])
        let image = try #require(result.providerMetadata["xai"]?["images"]?[0])
        #expect(image["url"] == (format == "url" ? .string(url) : nil))
        #expect(image["fileOutput"] == [
            "fileId": "file_123", "filename": "otter.jpg", "expiresAt": 1_800_003_600,
            "publicUrl": "https://files-cdn.example.com/token/file_123.jpg", "publicUrlExpiresAt": 1_800_003_600
        ])
        if format == "url" {
            #expect(requests.map(\.method) == ["POST", "GET"])
            #expect(requests.last?.url.absoluteString == url)
            #expect(requests.last?.headers["authorization"] == nil)
        }
    }

    @Test func validatesStorageExpiryAndPreservesPublicURLConfiguration() throws {
        let expected: JSONValue = ["filename": "otter.jpg", "public_url": ["expires_after": 7200]]
        let options = try xaiValidateImageProviderOptions(["storageOptions": ["filename": "otter.jpg", "publicUrl": ["expiresAfter": 7200]]])
        #expect(options["storageOptions"] == expected)
        for expiresAfter: JSONValue in [3599, 2_592_001, 3600.5] {
            #expect(throws: AIError.self) {
                try xaiValidateImageProviderOptions(["storageOptions": ["filename": "otter.jpg", "expiresAfter": expiresAfter]])
            }
        }
    }

    @Test(arguments: ["responseFormat", "storageOptions"])
    func keepsBatchBase64AndWarnsForUnsupportedOptions(_ key: String) async throws {
        let transport = RecordingTransport(responses: [
            jsonResponse(#"{"id":"file_123","filename":"batch.jsonl"}"#),
            jsonResponse(#"{"batch_id":"batch_123","name":"ai-sdk-text-batch","create_time":"2026-08-25T12:00:00Z","expire_time":"2099-08-26T12:00:00Z","state":{"num_requests":2,"num_pending":2,"num_success":0,"num_error":0,"num_cancelled":0}}"#)
        ])
        let options: [String: JSONValue] = key == "responseFormat"
            ? [key: "url"] : [key: ["filename": "panda.jpg", "publicUrl": true]]
        let request = ImageBatchRequest(id: "image-1", modelID: "grok-imagine-image",
                                        request: .init(prompt: "A red panda", count: 1, providerOptions: ["xai": .object(options)]))
        let provider = try AIProviders.xAI(configuration: .init(apiKey: "test-api-key", transport: transport))
        let result = try await provider.experimentalBatch().startBatch(.init(requests: [.image(request)]))
        let upload = try #require(await transport.requests().first?.body)
        let line = try #require(String(decoding: upload, as: UTF8.self).split(whereSeparator: \.isNewline)
            .first { $0.hasPrefix("{") && $0.contains("custom_id") })
        let envelope = try decodeJSONBody(Data(line.utf8))
        #expect(envelope["body"] == ["model": "grok-imagine-image", "prompt": "A red panda", "n": 1, "response_format": "b64_json"])
        let message = key == "responseFormat" ? "Batch image requests always use `b64_json`." : nil
        #expect(result.warnings == [.init(requestID: "image-1",
            warning: .init(type: "unsupported", feature: "providerOptions.xai.\(key)", message: message))])
    }

    @Test func editsImagesAndKeepsPerImageStorageAndPublicURLFailures() async throws {
        let transport = RecordingTransport(response: jsonResponse(
            #"{"data":[{"b64_json":"dGVzdA==","file_output":{"file_id":"file_1","filename":"dog.png","public_url_error":"Public URL unavailable"}},{"b64_json":"dGVzdA==","storage_error":"Failed to store file"}]}"#
        ))
        let model = try AIProviders.xAI(configuration: .init(apiKey: "test-api-key", baseURL: "https://api.example.com", transport: transport))
            .imageModel("grok-imagine-image")
        let result = try await model.generateImage(.init(
            prompt: "Turn the cat into a dog", count: 2, files: [.init(url: "https://example.com/input.png")],
            providerOptions: ["xai": ["storageOptions": ["filename": "dog.png", "publicUrl": ["expiresAfter": 7200]]]]
        ))
        let request = try #require(await transport.requests().first)
        #expect(request.url.absoluteString == "https://api.example.com/images/edits")
        let wire = try decodeJSONBody(try #require(request.body))
        #expect(wire["image"] == ["url": "https://example.com/input.png", "type": "image_url"])
        #expect(wire["storage_options"] == ["filename": "dog.png", "public_url": ["expires_after": 7200]])
        #expect(result.base64Images == ["dGVzdA==", "dGVzdA=="])
        #expect(result.providerMetadata["xai"]?["images"] == [
            ["fileOutput": ["fileId": "file_1", "filename": "dog.png", "publicUrlError": "Public URL unavailable"]],
            ["storageError": "Failed to store file"]
        ])
    }
}
