import Foundation
import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIMeta

private let prompt = "A watercolor painting of a red fox"

@Test func metaImages() async throws {
    let transport = try MetaTransport(fixture: "meta-image.1")
    let model = transport.provider().image("muse-image-1.0")
    #expect(model.specificationVersion == "v4")
    #expect(model.maxImagesPerCall == 10)
    #expect(model.supportsFileInputs == true)
    #expect(model.supportsMaskInputs == false)
    _ = try await model.generateImage(.init(prompt: prompt, size: "1792x1024", count: 2, headers: ["x-custom-header": "custom"]))
    let call = await transport.requests[0]
    #expect(call.url.absoluteString == "https://api.meta.ai/v1/images/generations")
    #expect(call.headers["authorization"] == "Bearer test-api-key")
    #expect(call.headers["content-type"] == "application/json")
    #expect(call.headers["x-custom-header"] == "custom")
    #expect(call.headers["user-agent"]?.contains("ai-sdk-meta/3.0.10") == true)
    #expect(try await transport.body() == ["model": "muse-image-1.0", "prompt": .string(prompt), "n": 2, "size": "1792x1024", "response_format": "b64_json"])

    let options = try MetaTransport(fixture: "meta-image.1")
    let result = try await options.provider().image("muse-image-1.0").generateImage(.init(
        prompt: prompt, providerOptions: ["meta": [
            "outputFormat": "png", "reasoningStrength": "low", "moderation": "low", "temperature": 0.4,
            "user": "user-1", "toolEnablement": ["enableImageSearch": false, "enableShell": true]
        ]]
    ))
    #expect(try await options.body() == [
        "model": "muse-image-1.0", "prompt": .string(prompt), "n": 1, "response_format": "b64_json",
        "output_format": "png", "reasoning_strength": "low", "moderation": "low", "temperature": 0.4,
        "user": "user-1", "tool_enablement": ["enable_image_search": false, "enable_shell": true]
    ])
    #expect(result.base64Images == ["UklGRnKXAQBXRUJQVlA4WAoAAAAEAAAAfwcA/wQAVlA4IBpMAQBw9wWdASqABwAF"])
    #expect(result.warnings.isEmpty)
    #expect(result.usage == TokenUsage(inputTokens: 4012, outputTokens: 638, totalTokens: 4650))
    #expect(result.providerMetadata == ["meta": ["images": [["created": 1796852784, "size": "1920x1280", "background": "opaque", "outputFormat": "webp"]]]])
    #expect(result.responseMetadata.timestamp == Date(timeIntervalSince1970: 1_767_225_600))
    #expect(result.responseMetadata.modelID == "muse-image-1.0")
    #expect(result.responseMetadata.headers["x-request-id"] == "req_abc123")
}

@Test func metaImageWarningsAndErrors() async throws {
    let revised: JSONValue = ["created": 1714502400, "data": [["b64_json": "base64-image-1", "revised_prompt": "A red fox."]]]
    let error: JSONValue = ["error": ["message": "moderation is not supported for this model", "type": "invalid_request_error",
                                     "param": "moderation", "code": "unsupported_parameter"]]
    let transport = MetaTransport([
        .init(statusCode: 200, headers: [:], body: try encodeJSONBody(revised)),
        .init(statusCode: 400, headers: [:], body: try encodeJSONBody(error))
    ])
    let model = transport.provider().image("muse-image-1.0")
    let result = try await model.generateImage(.init(prompt: prompt, aspectRatio: "16:9", seed: 123))
    #expect(result.providerMetadata == ["meta": ["images": [["revisedPrompt": "A red fox.", "created": 1714502400]]]])
    #expect(result.usage == nil)
    #expect(result.warnings == [
        .init(type: "unsupported", feature: "aspectRatio", message: "This model does not support aspect ratio. Use `size` instead, which sets the aspect ratio."),
        .init(type: "unsupported", feature: "seed")
    ])
    #expect(try await transport.body()["aspect_ratio"] == nil)
    do {
        _ = try await model.generateImage(.init(prompt: prompt))
        Issue.record("Expected HTTP 400")
    } catch AIError.apiCall(let failure) {
        #expect(failure.statusCode == 400)
        #expect(failure.message == "moderation is not supported for this model")
        #expect(!failure.isRetryable)
    }
}

@Test func metaImageEdit() async throws {
    let transport = try MetaTransport(fixture: "meta-image-edit.1")
    let model = transport.provider().image("muse-image-1.0")
    _ = try await model.generateImage(.init(prompt: "Add a red wool hat", files: [
        .init(data: Data([137, 80, 78, 71]), mediaType: "image/png"),
        .init(data: try #require(Data(base64Encoded: "UklGRg==")), mediaType: "image/webp"),
        .init(url: "https://example.com/mug.webp")
    ], providerOptions: ["meta": ["reasoningStrength": "low"]]))
    let call = await transport.requests[0]
    #expect(call.url.absoluteString == "https://api.meta.ai/v1/images/edits")
    #expect(call.headers["content-type"] == "application/json")
    #expect(try await transport.body() == [
        "model": "muse-image-1.0", "prompt": "Add a red wool hat", "n": 1, "response_format": "b64_json", "reasoning_strength": "low",
        "images": [["image_url": "data:image/png;base64,iVBORw=="], ["image_url": "data:image/webp;base64,UklGRg=="], ["image_url": "https://example.com/mug.webp"]]
    ])
    let masked = try MetaTransport(fixture: "meta-image-edit.1")
    let result = try await masked.provider().image("muse-image-1.0").generateImage(.init(
        prompt: prompt, files: [.init(url: "https://example.com/fox.png")], mask: .init(url: "https://example.com/mask.png")
    ))
    #expect(result.warnings == [.init(type: "unsupported", feature: "mask",
        message: "Meta image edits do not support masks. The mask is not sent, so the edit applies to the whole image.")])
    #expect(try await masked.body()["mask"] == nil)
}
