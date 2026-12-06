import Foundation
import Testing
import SwiftAIProvider
import SwiftAITransport
@testable import SwiftAIBlackForestLabs

// black-forest-labs-image-model.test.ts, FLUX 3.1 Image and FLUX 3 Klein.
@Suite struct BlackForestLabsFlux31UpstreamTests {
    private let prompt = "A forest path"

    @Test func leavesDefaultsToEndpoint() async throws {
        let (body, result) = try await generate()
        #expect(body == ["prompt": .string(prompt)])
        #expect(result.warnings.isEmpty)
    }

    @Test(arguments: ["fast", "quality"])
    func sendsMode(_ mode: String) async throws {
        let (body, result) = try await generate(aspectRatio: "16:9", options: [
            "mode": .string(mode), "resolution": "2MP", "outputFormat": "png", "safetyTolerance": 3
        ])
        #expect(body == [
            "prompt": .string(prompt), "aspect_ratio": "16:9", "resolution": "2MP",
            "mode": .string(mode), "output_format": "png", "safety_tolerance": 3
        ])
        #expect(result.warnings.isEmpty)
    }

    @Test(arguments: ["1MP", "2MP", "4MP", "8MP", "12MP", "16MP", "1k", "2k", "4k",
                      "hd", "fhd", "qhd", "uhd", "match_first_image", "auto"])
    func sendsResolution(_ resolution: String) async throws {
        let (body, _) = try await generate(options: ["resolution": .string(resolution)])
        #expect(body == ["prompt": .string(prompt), "resolution": .string(resolution)])
    }

    @Test func prefersDimensionsToAspectRatioAndResolution() async throws {
        let (body, result) = try await generate(size: "2560x1080", aspectRatio: "21:9", options: ["resolution": "4k"])
        #expect(body == ["prompt": .string(prompt), "width": 2560, "height": 1080])
        #expect(result.warnings.isEmpty)
    }

    @Test func omitsSeedAndStepsWithWarnings() async throws {
        let (body, result) = try await generate(seed: 42, options: ["steps": 8, "grounding": true])
        #expect(body == ["prompt": .string(prompt)])
        #expect(result.warnings.compactMap(\.feature) == ["seed", "blackForestLabs.grounding", "blackForestLabs.steps"])
    }

    @Test(arguments: ["flux-3.2-image", "flux-4", "flux-4-image"])
    func usesLatestWireFormatForUnknownModel(_ modelID: String) async throws {
        let (body, result) = try await generate(modelID: modelID, seed: 42, options: ["mode": "fast", "resolution": "2MP"])
        #expect(body == ["prompt": .string(prompt), "resolution": "2MP", "mode": "fast"])
        #expect(result.warnings.compactMap(\.feature) == ["seed"])
    }

    @Test func usesKleinWireFormatForKleinVariantsAndWarnsOnMode() async throws {
        let (body, result) = try await generate(modelID: "flux-3-image-klein-2", seed: 42, options: ["steps": 8, "mode": "fast"])
        #expect(body == ["prompt": .string(prompt), "seed": 42, "steps": 8])
        #expect(result.warnings.compactMap(\.feature) == ["blackForestLabs.mode"])

        let (baseBody, baseResult) = try await generate(modelID: "flux-3-image", options: ["mode": "fast"])
        #expect(baseBody == ["prompt": .string(prompt)])
        #expect(baseResult.warnings.compactMap(\.feature) == ["blackForestLabs.mode"])
    }

    @Test func rejectsInvalidOptionsBeforeSubmission() async throws {
        let cases: [[String: JSONValue]] = [
            ["resolution": "1.5k"], ["resolution": "768sq"], ["mode": "turbo"],
            ["width": 256, "height": 256], ["width": 1024]
        ]
        for options in cases {
            let transport = RecordingTransport(responses: [])
            let provider = try AIProviders.blackForestLabs(configuration: .init(apiKey: "key", transport: transport))
            let model = try provider.imageModel("flux-3.1-image")
            await #expect(throws: AIError.self) {
                try await model.generateImage(.init(prompt: prompt, providerOptions: ["blackForestLabs": .object(options)]))
            }
            #expect(await transport.requests().isEmpty)
        }
    }

    private func generate(
        modelID: String = "flux-3.1-image", size: String? = nil, aspectRatio: String? = nil,
        seed: Int? = nil, options: [String: JSONValue] = [:]
    ) async throws -> (JSONValue, ImageGenerationResult) {
        let transport = RecordingTransport(responses: [
            jsonResponse(#"{"id":"request","polling_url":"https://api.example.com/v1/result"}"#),
            jsonResponse(#"{"status":"Ready","result":{"sample":"https://example.com/sample.png"}}"#),
            AIHTTPResponse(statusCode: 200, headers: ["content-type": "image/png"], body: Data("png".utf8))
        ])
        let provider = try AIProviders.blackForestLabs(configuration: .init(
            apiKey: "key", baseURL: "https://api.example.com/v1", transport: transport
        ))
        let model = try provider.imageModel(modelID)
        let result = try await model.generateImage(.init(
            prompt: prompt, size: size, aspectRatio: aspectRatio, seed: seed,
            providerOptions: ["blackForestLabs": .object(options)]
        ))
        let first = try #require(await transport.requests().first)
        #expect(first.url.absoluteString == "https://api.example.com/v1/\(modelID)")
        return (try decodeJSONBody(try #require(first.body)), result)
    }
}
