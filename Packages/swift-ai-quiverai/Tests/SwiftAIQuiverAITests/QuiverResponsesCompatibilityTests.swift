import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
import Testing
@testable import SwiftAIQuiverAI

@Test func quiverArrow25SamplingIsModelSpecific() async throws {
    let response = jsonResponse(#"{"id":"resp-q","status":"completed","output_text":"arrow answer"}"#)
    let transport = RecordingTransport(responses: [response, response])
    let provider = try AIProviders.quiverAI(configuration: .init(apiKey: "quiver-key", transport: transport))
    var request = LanguageModelRequest(messages: [.user("Draw")], temperature: 0.4, topP: 0.9, presencePenalty: 0)
    let base = try await provider.languageModel("arrow-2.5").generate(request)
    request.maxOutputTokens = 125_000
    let telos = try await provider.languageModel("arrow-2.5-telos").generate(request)
    let bodies = try await transport.requests().map { try decodeJSONBody(#require($0.body)) }
    #expect(bodies[0]["model"] == "arrow-2.5")
    #expect(bodies[0]["temperature"] == 0.4 && bodies[0]["top_p"] == 0.9 && bodies[0]["presence_penalty"] == 0)
    #expect(bodies[1]["temperature"] == nil && bodies[1]["top_p"] == nil && bodies[1]["presence_penalty"] == nil)
    #expect(bodies[1]["model"] == "arrow-2.5-telos")
    #expect(bodies[1]["max_output_tokens"] == 125_000)
    #expect(base.warnings.isEmpty)
    #expect(telos.warnings == ["temperature", "topP", "presencePenalty"].map { AIWarning(type: "unsupported", feature: $0) })
    for (operation, key) in [("generate", "temperature"), ("generate", "topP"), ("generate", "presencePenalty"),
                              ("vectorize", "topP"), ("animate", "temperature"), ("edit", "temperature")] {
        let model = try provider.imageModel("arrow-2.5-telos")
        await #expect(throws: AIError.invalidArgument(argument: "providerOptions.quiverai." + key, message: "QuiverAI model \"arrow-2.5-telos\" does not support \(key).")) {
            try await model.generateImage(.init(prompt: "Draw", providerOptions: ["quiverai": .object(["operation": .string(operation), key: 0])]))
        }
    }
    #expect(await transport.requests().count == 2)
}

@Test func quiverArrow25TelosStreamPreservesBudgetAndWarnings() async throws {
    let transport = RecordingTransport(response: sseResponse("data: [DONE]\n\n"))
    let provider = try AIProviders.quiverAI(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel("arrow-2.5-telos")
    let request = LanguageModelRequest(messages: [.user("Draw")],
        temperature: 0.4, topP: 0.9, presencePenalty: 0, maxOutputTokens: 125_000)
    var warnings: [AIWarning]?
    for try await part in model.stream(request) {
        if case let .streamStart(values) = part { warnings = values }
    }
    let body = try decodeJSONBody(#require(await transport.requests().first?.body))
    #expect(body["model"] == "arrow-2.5-telos")
    #expect(body["max_output_tokens"] == 125_000)
    #expect(body["temperature"] == nil && body["top_p"] == nil && body["presence_penalty"] == nil)
    #expect(warnings == ["temperature", "topP", "presencePenalty"].map { AIWarning(type: "unsupported", feature: $0) })
}

@Test(arguments: ["arrow-2.5", "arrow-2.5-telos"])
func quiverArrow25CatalogPreservesBothEndpoints(_ modelID: String) throws {
    let model = try #require(quiveraiModelCapabilities(modelID))
    let responses = try #require(model.endpoints["responses"])
    let image = try #require(model.endpoints["image"])
    let sampling = modelID == "arrow-2.5"
    #expect(responses.capabilities["inputs"] == ["image": true, "audio": false])
    #expect(responses.capabilities["reasoning"]?["support"] == true)
    #expect(responses.capabilities["sampling"]?["temperature"] == .bool(sampling))
    #expect(responses.capabilities["sampling"]?["topP"] == .bool(sampling))
    #expect(image.capabilities["fileInput"] == true)
    #expect(image.capabilities["maskInput"] == false)
    #expect(image.capabilities["animation"] == true)
    #expect(image.capabilities["editing"]?["condition"]?.stringValue?.contains("svg_edit") == true)
    #expect(image.providerOptions?["temperature"]?.support == (sampling ? .supported : .unsupported))
    for name in ["topP", "presencePenalty"] {
        let support = try #require(image.providerOptions?[name]?.support)
        if sampling {
            guard case .conditional = support else { Issue.record("Expected conditional \(name) support"); continue }
        } else { #expect(support == .unsupported) }
    }
}


@Test func quiverPreservesResponseErrorMetadataInGenerateAndStream() async throws {
    let failed = #"{"id":"resp-q","status":"failed","output":[],"error":{"code":"service_unavailable","message":"Try again later.","status_code":503}}"#
    let event = #"{"type":"response.failed","sequence_number":0,"response":\#(failed)}"#
    let transport = RecordingTransport(responses: [jsonResponse(failed), sseResponse("data: \(event)\n\ndata: [DONE]\n\n")])
    let provider = try AIProviders.quiverAI(configuration: .init(apiKey: "test-api-key", transport: transport))
    let model = try provider.languageModel("arrow-2")
    let request = LanguageModelRequest(messages: [.user("Create an icon.")])
    do {
        _ = try await model.generate(request)
        Issue.record("Expected the failed response to throw")
    } catch AIError.apiCall(let error) {
        #expect(error.message == "Try again later.")
        #expect(try decodeJSONBody(Data(error.responseBody.utf8))["error"]?["code"] == "service_unavailable")
        #expect(error.statusCode == 503)
        #expect(error.isRetryable)
    }
    var errors: [AIStreamProviderError] = []
    for try await part in model.stream(request) {
        if let error = part.streamProviderError { errors.append(error) }
    }
    let error = try #require(errors.first)
    #expect(error.message == "Try again later.")
    #expect(error.code == "service_unavailable")
    #expect(error.statusCode == 503)
}

@Test func WeeklyProviderGroupB20260927QuiverArrowUsesResponsesAndCustomTools() async throws {
    let transport = RecordingTransport(response: jsonResponse(#"{"id":"resp-q","status":"completed","output_text":"arrow answer"}"#))
    let provider = try AIProviders.quiverAI(configuration: QuiverAIProviderSettings(apiKey: "quiver-key", transport: transport))
    let result = try await provider.languageModel("arrow-2").generate(LanguageModelRequest(
        messages: [.user("Draw")],
        responseFormat: .json(schema: ["type": "object"], name: "drawing"),
        tools: ["draw": QuiverAITools.customTool(name: "draw", format: QuiverAITools.textFormat())],
        providerOptions: ["quiverai": ["reasoningEffort": "xhigh", "reasoningSummary": "auto"]]
    ))
    let request = try #require(await transport.requests().first)
    let body = try decodeJSONBody(try #require(request.body))
    #expect(request.url.absoluteString == "https://api.quiver.ai/v1/responses")
    #expect(request.headers["user-agent"] == "ai-sdk-quiverai/2.0.103")
    #expect(body["tools"]?[0]?["type"]?.stringValue == "custom")
    #expect(body["reasoning"]?["effort"]?.stringValue == "xhigh")
    #expect(body["reasoning"]?["summary"]?.stringValue == "auto")
    #expect(body["text"] == nil)
    #expect(result.text == "arrow answer")
    #expect(result.warnings.contains { $0.feature == "responseFormat" })

    let responseErrorTransport = RecordingTransport(response: jsonResponse(#"{"error":{"message":"slow down","status_code":429}}"#))
    let responseErrorProvider = try AIProviders.quiverAI(configuration: QuiverAIProviderSettings(apiKey: "quiver-key", transport: responseErrorTransport))
    do {
        _ = try await responseErrorProvider.languageModel("arrow-2").generate(.init(messages: [.user("Draw")]))
        Issue.record("Expected Quiver response error to throw")
    } catch let error as AIError {
        guard case let .apiCall(apiError) = error else {
            Issue.record("Expected Quiver API call error, received \(error)")
            return
        }
        #expect(apiError.statusCode == 429)
        #expect(apiError.isRetryable)
        #expect(apiError.responseBody.contains("status_code"))
    }

    let fractionalStatusTransport = RecordingTransport(response: jsonResponse(#"{"error":{"message":"bad fractional status","status_code":429.5}}"#))
    let fractionalStatusProvider = try AIProviders.quiverAI(configuration: QuiverAIProviderSettings(
        apiKey: "quiver-key",
        transport: fractionalStatusTransport
    ))
    do {
        _ = try await fractionalStatusProvider.languageModel("arrow-2").generate(.init(messages: [.user("Draw")]))
        Issue.record("Expected Quiver fractional response status to throw")
    } catch let error as AIError {
        guard case let .apiCall(apiError) = error else {
            Issue.record("Expected Quiver fractional-status API call error, received \(error)")
            return
        }
        #expect(apiError.statusCode == 400)
        #expect(apiError.isRetryable == false)
        #expect(apiError.responseBody.contains("429.5"))
    }

    let failedResponse = AIHTTPResponse(
        statusCode: 409,
        headers: ["content-type": "application/json"],
        body: Data(#"{"status":409,"code":"conflict","message":"conflict","request_id":"req-1"}"#.utf8)
    )
    let failedTransport = RecordingTransport(response: failedResponse)
    let failedProvider = try AIProviders.quiverAI(configuration: QuiverAIProviderSettings(apiKey: "quiver-key", transport: failedTransport))
    do {
        _ = try await failedProvider.languageModel("arrow-2").generate(.init(messages: [.user("Draw")]))
        Issue.record("Expected Quiver failed HTTP response to throw")
    } catch let error as AIError {
        guard case let .apiCall(apiError) = error else {
            Issue.record("Expected Quiver failed-response API call error, received \(error)")
            return
        }
        #expect(apiError.statusCode == 409)
        #expect(apiError.isRetryable == false)
        #expect(apiError.responseBody == "conflict")
    }
}
