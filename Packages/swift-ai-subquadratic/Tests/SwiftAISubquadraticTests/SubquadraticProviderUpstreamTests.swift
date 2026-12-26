import SwiftAIProvider
import SwiftAISubquadratic
import Testing

@Suite struct SubquadraticProviderUpstreamTests {
    private let decisionCall = AIDecisionModelV4CallOptions(
        state: [.text("Refund me.")], questions: ["refund": .boolean(instructions: "Refund request?")]
    )

    @Test func createsChatAndDecisionModelsAndRejectsUnsupportedKinds() throws {
        let provider = createSubquadratic(configuration: .init(environment: [:]))
        #expect(provider.specificationVersion == "v4")
        let called = provider("subq-savant-1.4")
        #expect(called.providerID == "subquadratic.chat")
        #expect(called.modelID == "subq-savant-1.4")
        #expect(called.supportedURLs.isEmpty)
        #expect(provider.chatModel("subq-savant-latest").providerID == "subquadratic.chat")
        #expect(provider.languageModel("subq-savant-1.4").providerID == "subquadratic.chat")
        let decision = try provider.decisionModel("subq-snap-1.2")
        #expect(decision.providerID == "subquadratic.decision")
        #expect(decision.modelID == "subq-snap-1.2")
        #expect(throws: AIError.unsupportedModel(provider: "subquadratic", capability: .embedding, modelID: "other")) {
            _ = try provider.embeddingModel("other")
        }
        #expect(throws: AIError.unsupportedModel(provider: "subquadratic", capability: .image, modelID: "other")) {
            _ = try provider.imageModel("other")
        }
    }

    @Test(arguments: [true, false]) func usesExplicitOrEnvironmentKey(explicit: Bool) async throws {
        let transport = try SubquadraticTestTransport(json: ["answers": ["refund": ["type": "noul", "noul": 0.9]]])
        let provider = createSubquadratic(configuration: .init(apiKey: explicit ? "explicit-key" : nil,
            environment: ["SUBQUADRATIC_API_KEY": "env-key"], transport: transport))
        let result = try await provider.decisionModel("subq-snap-latest").doDecide(decisionCall)
        #expect(result.usage == nil)
        #expect(result.response?.modelID == "subq-snap-latest")
        let request = try await transport.recordedRequest()
        #expect(request.url.absoluteString == "https://api.subq.ai/v1/systemone")
        #expect(request.headers["authorization"] == (explicit ? "Bearer explicit-key" : "Bearer env-key"))
        #expect(request.headers["user-agent"]?.contains("ai-sdk-subquadratic/3.0.15") == true)
        #expect(try await transport.requestBody()["model"] == "subq-snap-latest")
    }

    @Test func usesDefaultAndCustomChatEndpoints() async throws {
        let transport = SubquadraticTestTransport(body: try subqFixture("chat-completion"))
        _ = try await subqChat(transport).generate(.init(messages: [.user("Hi")]))
        let custom = createSubquadratic(configuration: .init(apiKey: "test-key", baseURL: "https://example.com/v1/",
            headers: ["x-custom": "value"], environment: [:], transport: transport))
        _ = try await custom("subq-savant-1.4").generate(.init(messages: [.user("Hi")]))
        let requests = await transport.requests
        #expect(requests.map(\.url.absoluteString) == ["https://api.subq.ai/v1/chat/completions", "https://example.com/v1/chat/completions"])
        let second = try #require(requests.last)
        #expect(second.headers["authorization"] == "Bearer test-key")
        #expect(second.headers["x-custom"] == "value")
        #expect(second.headers["user-agent"]?.contains("ai-sdk-subquadratic/3.0.15") == true)
    }

    @Test func defersFailedCredentialLookupUntilRequest() async throws {
        let transport = SubquadraticTestTransport(body: try subqFixture("chat-completion"))
        let provider = createSubquadratic(configuration: .init(environment: [:], transport: transport))
        let expected = AIError.missingAPIKey(provider: "subquadratic", environmentVariables: ["SUBQUADRATIC_API_KEY"])
        await #expect(throws: expected) { _ = try await provider.decisionModel("subq-snap-1.2").doDecide(decisionCall) }
        await #expect(throws: expected) { _ = try await provider("subq-savant-1.4").generate(.init(messages: subqPrompt)) }
        #expect(await transport.requests.isEmpty)
    }

    @Test func capabilityLookupIsIndependentOfCredentials() {
        let chat = subquadraticModelCapabilities("subq-savant-latest")
        #expect(chat?.provider == "subquadratic")
        #expect(chat?.endpoints["chat"]?.capabilities["structuredOutput"]?["jsonSchema"] == true)
        #expect(chat?.endpoints["chat"]?.providerOptions?["reasoningEffort"]?.support == .conditional("`none` and `null` are rejected."))
        let decision = subquadraticModelCapabilities("subq-snap-1.2")
        #expect(decision?.endpoints["decision"]?.capabilities["maxQuestions"] == 128)
        #expect(decision?.endpoints["decision"]?.capabilities["questionTypes"]?["box"] == false)
        #expect(subquadraticModelCapabilities("custom") == nil)
    }
}
