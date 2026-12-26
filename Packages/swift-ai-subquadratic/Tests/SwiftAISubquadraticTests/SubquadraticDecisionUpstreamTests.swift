import Foundation
import SwiftAIProvider
import SwiftAISubquadratic
import SwiftAITransport
import Testing

private let stateText = "I was charged twice for my subscription this month and nobody has answered my emails for a week. Fix this now."
private let departments: [String: JSONValue] = ["billing": "Payments, invoicing, refunds", "technical": "Bugs, outages, integrations", "sales": "Pricing, upgrades, new accounts"]
private let scoreLevels: [JSONValue] = ["Calm", "Frustrated", "Very angry"]
private let urgency: AIDecisionQuestion = .boolean(instructions: "Does this convey urgency?")
private let decisionQuestions: [String: AIDecisionQuestion] = [
    "department": .choice(instructions: "Which team should handle this?", criteria: departments),
    "is_urgent": urgency,
    "frustration": .score(instructions: "How frustrated is the customer?", criteria: scoreLevels),
]
private let decisionCall = AIDecisionModelV4CallOptions(state: [.text(stateText)], questions: decisionQuestions)
private let testPNG = Data([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])

@Suite struct SubquadraticDecisionUpstreamTests {
    private func prepare(_ fixture: JSONValue? = nil, status: Int = 200) throws -> (any AIDecisionModelV4, SubquadraticTestTransport) {
        let transport = try SubquadraticTestTransport(json: fixture ?? decodeJSONBody(subqFixture("decisions")), status: status)
        let provider = createSubquadratic(configuration: .init(apiKey: "test-key", baseURL: "https://example.com/v1/",
            headers: ["x-provider": "custom", "shared": "provider"], environment: [:], transport: transport))
        return (try provider.decisionModel("subq-snap-1.2"), transport)
    }

    @Test func sendsOneNativeRequestAndAppliesCallHeaders() async throws {
        let (model, transport) = try prepare()
        var options = decisionCall
        options.headers = ["shared": "call"]
        _ = try await model.doDecide(options)
        #expect(model.specificationVersion == "v4")
        #expect(model.providerID == "subquadratic.decision")
        #expect(model.modelID == "subq-snap-1.2")
        #expect(model.supportedQuestionTypes == [.choice, .score, .boolean])
        let request = try await transport.recordedRequest()
        #expect(request.url.absoluteString == "https://example.com/v1/systemone")
        #expect(request.headers["authorization"] == "Bearer test-key")
        #expect(request.headers["content-type"] == "application/json")
        #expect(request.headers["x-provider"] == "custom")
        #expect(request.headers["shared"] == "call")
        let expected: JSONValue = [
            "model": "subq-snap-1.2", "state": .string(stateText),
            "questions": [
                "department": ["type": "choice", "instructions": "Which team should handle this?", "criteria": .object(departments)],
                "is_urgent": ["type": "noul", "instructions": "Does this convey urgency?"],
                "frustration": ["type": "score", "instructions": "How frustrated is the customer?", "criteria": .array(scoreLevels)],
            ],
        ]
        #expect(try await transport.requestBody() == expected)
    }

    @Test func mapsAnswersConfidenceLegendsUsageAndResponse() async throws {
        let fixture = try decodeJSONBody(subqFixture("decisions"))
        let (model, _) = try prepare(fixture)
        let result = try await model.doDecide(decisionCall)
        let answers = try #require(fixture["answers"]?.objectValue)
        let department = try #require(answers["department"])
        let frustration = try #require(answers["frustration"])
        let departmentProbabilities = try #require(department["probabilities"]?.objectValue).compactMapValues(\.doubleValue)
        let frustrationProbabilities = try #require(frustration["probabilities"]?.objectValue).compactMapValues(\.doubleValue)
        let probability = try #require(answers["is_urgent"]?["noul"]?.doubleValue)
        let score = try #require(frustration["score"]?.doubleValue)
        let expected: [String: AIDecisionAnswer] = ["department": .choice(choice: "billing", probabilities: departmentProbabilities),
            "is_urgent": .boolean(probability: probability), "frustration": .score(score: score, probabilities: frustrationProbabilities)]
        #expect(result.answers == expected)
        #expect(result.rounding == nil)
        #expect(result.usage == .init(inputTokens: 177, outputTokens: 0))
        #expect(result.warnings.isEmpty)
        let metadata: JSONValue = [
            "usage": ["input_tokens": 177, "output_tokens": 0],
            "confidence": ["department": try #require(department["confidence"]), "frustration": try #require(frustration["confidence"])],
            "legend": ["frustration": try #require(frustration["legend"])],
        ]
        #expect(result.providerMetadata == ["subquadratic": metadata])
        #expect(result.response?.modelID == "subq-snap-1.2")
        #expect(result.response?.headers["x-trace"] == "trace-1")
        #expect(result.response?.body == fixture)
    }

    @Test func sendsImagesAsPlainBase64AndCombinesOtherState() async throws {
        let (model, transport) = try prepare(decodeJSONBody(subqFixture("decisions-image")))
        let parts: [AIDecisionStatePart] = [.text("Classify the animal."), .file(mediaType: "image", data: .data(testPNG)),
            .file(mediaType: "image/webp", data: .base64("UklGRg==")), .json(["source": "upload"])]
        let questions: [String: AIDecisionQuestion] = ["animal": .choice(instructions: "Which animal is shown?", criteria: ["cat": .null, "dog": .null, "bird": .null])]
        let result = try await model.doDecide(.init(state: parts, questions: questions))
        let body = try await transport.requestBody()
        #expect(body["state"] == "Classify the animal.\n{\"source\":\"upload\"}")
        #expect(body["images"] == [["mediaType": "image/png", "base64": "iVBORw0KGgo="], ["mediaType": "image/webp", "base64": "UklGRg=="]])
        #expect(result.usage == .init(inputTokens: 345, outputTokens: 0))
        #expect(result.providerMetadata["subquadratic"]?["usage"] == [
            "input_tokens": 345, "output_tokens": 0, "input_tokens_details": ["multimodal_tokens": ["image": 64]]
        ])
    }

    @Test func omitsMissingDecisionUsage() async throws {
        var fixture = try #require(decodeJSONBody(subqFixture("decisions")).objectValue)
        fixture.removeValue(forKey: "usage")
        let (model, _) = try prepare(.object(fixture))
        let result = try await model.doDecide(decisionCall)
        #expect(result.usage == nil)
        #expect(result.providerMetadata["subquadratic"]?["usage"] == nil)
    }

    @Test(arguments: [true, false]) func sendsSingleObjectOrNullForImageOnly(useImage: Bool) async throws {
        let fixture = try decodeJSONBody(subqFixture("decisions"))
        let (model, transport) = try prepare(["answers": ["is_urgent": try #require(fixture["answers"]?["is_urgent"])]])
        let state: JSONValue = ["message": "Refund me"]
        let parts: [AIDecisionStatePart] = useImage ? [.file(mediaType: "image/png", data: .data(testPNG))] : [.json(state)]
        _ = try await model.doDecide(.init(state: parts, questions: ["is_urgent": urgency]))
        #expect(try await transport.requestBody()["state"] == (useImage ? .null : state))
    }

    @Test(arguments: [
        AIDecisionStatePart.file(mediaType: "image/gif", data: .base64("R0lGOD==")),
        .file(mediaType: "image", data: .data(Data([1, 2, 3]))),
        .file(mediaType: "audio/wav", data: .base64("UklGRg==")),
        .file(mediaType: "image/png", data: .url(URL(string: "https://example.com/a.png")!)),
    ]) func rejectsUnsupportedMediaBeforeHTTP(state: AIDecisionStatePart) async throws {
        let (model, transport) = try prepare()
        await #expect(throws: AIDecisionUnsupportedFunctionalityError.self) {
            _ = try await model.doDecide(.init(state: [state], questions: decisionQuestions))
        }
        #expect(await transport.requests.isEmpty)
    }

    @Test func rejectsBoxBeforeHTTP() async throws {
        let (model, transport) = try prepare()
        await #expect(throws: AIDecisionUnsupportedFunctionalityError.self) {
            _ = try await model.doDecide(.init(state: [.text(stateText)], questions: ["subject": .box(instructions: "The animal.")]))
        }
        #expect(await transport.requests.isEmpty)
    }

    @Test(arguments: [0, 1, 2, 3, 4, 5, 6]) func rejectsInvalidQuestionLimits(which: Int) async throws {
        let largeQuestions = Dictionary(uniqueKeysWithValues: (0..<129).map { (String($0), urgency) })
        let largeChoices = Dictionary(uniqueKeysWithValues: (0..<256).map { (String($0), JSONValue.null) })
        let cases: [[String: AIDecisionQuestion]] = [
            [:], largeQuestions, ["is_urgent": .boolean(criteria: ["true": "Urgent"])],
            ["department": .choice(instructions: "Which team should handle this?", criteria: ["billing": .null])],
            ["department": .choice(instructions: "Which team should handle this?", criteria: largeChoices)],
            ["frustration": .score(instructions: "How frustrated is the customer?", criteria: ["Calm"])],
            ["frustration": .score(instructions: "How frustrated is the customer?", criteria: (0..<11).map { .string(String($0)) })],
        ]
        let (model, transport) = try prepare()
        do {
            _ = try await model.doDecide(.init(state: [.text(stateText)], questions: cases[which]))
            Issue.record("Expected invalid question arguments")
        } catch AIError.invalidArgument {
            #expect(await transport.requests.isEmpty)
        }
    }

    @Test func sendsBooleanCriteriaAndPreservesNullChoiceAndScoreCriteria() async throws {
        let (model, transport) = try prepare()
        _ = try await model.doDecide(.init(state: [.text(stateText)], questions: [
            "department": .choice(instructions: "Which team?", criteria: ["billing": .null, "technical": .null]),
            "is_urgent": .boolean(instructions: "Urgent?", criteria: ["true": "Needs action today"]),
            "frustration": .score(instructions: "How frustrated?", criteria: ["Calm", .null, "Very angry"]),
        ]))
        let expected: JSONValue = [
            "department": ["type": "choice", "instructions": "Which team?", "criteria": ["billing": .null, "technical": .null]],
            "is_urgent": ["type": "noul", "instructions": "Urgent?", "criteria": ["true": "Needs action today"]],
            "frustration": ["type": "score", "instructions": "How frustrated?", "criteria": ["Calm", .null, "Very angry"]],
        ]
        #expect(try await transport.requestBody()["questions"] == expected)
    }

    @Test func warnsAboutUnsupportedSettingsWithoutAddingWireFields() async throws {
        let (model, transport) = try prepare()
        var options = decisionCall
        options.maxOutputTokens = 10
        options.reasoning = "low"
        options.providerOptions = ["subquadratic": ["temperature": 0]]
        let result = try await model.doDecide(options)
        #expect(result.warnings == ["maxOutputTokens", "reasoning", "providerOptions.subquadratic.temperature"].map { .init(type: "unsupported", feature: $0) })
        let fields = try await transport.requestBody().objectValue ?? [:]
        #expect(Set(fields.keys) == ["model", "state", "questions"])
    }

    @Test(arguments: [0, 1, 2]) func rejectsMissingOrUnexpectedAnswerIDs(which: Int) async throws {
        var body = try #require(try decodeJSONBody(subqFixture("decisions")).objectValue)
        var answers = try #require(body["answers"]?.objectValue)
        switch which {
        case 0: answers.removeAll()
        case 1: answers["extra"] = answers["is_urgent"]
        default: answers["is_urgent"] = nil
        }
        body["answers"] = .object(answers)
        let (model, _) = try prepare(.object(body))
        await #expect(throws: AIError.invalidResponse(provider: "subquadratic.decision", message: "SubQ must return exactly one answer for every question.")) {
            _ = try await model.doDecide(decisionCall)
        }
    }

    @Test(arguments: [0, 1, 2]) func rejectsMalformedNativeResponses(which: Int) async throws {
        var body = try #require(try decodeJSONBody(subqFixture("decisions")).objectValue)
        var answers = try #require(body["answers"]?.objectValue)
        switch which {
        case 0: answers["is_urgent"] = ["type": "noul", "noul": 1.01]
        case 1: answers["department"] = ["type": "choice", "choice": "technical"]
        default: answers["is_urgent"] = ["type": "text", "text": "yes"]
        }
        body["answers"] = .object(answers)
        let (model, _) = try prepare(.object(body))
        do {
            _ = try await model.doDecide(decisionCall)
            Issue.record("Expected an invalid response error")
        } catch AIError.apiCall(let error) {
            #expect(error.statusCode == 200)
            #expect(error.message == "Invalid SubQ decision response.")
            #expect(!error.isRetryable)
        }
    }

    @Test func preservesSubquadraticErrorMessageAndType() async throws {
        let (model, _) = try prepare(["detail": ["error_type": "validation_error", "message": "Unknown model 'subq-snap-x'."]], status: 422)
        do {
            _ = try await model.doDecide(decisionCall)
            Issue.record("Expected HTTP 422")
        } catch AIError.apiCall(let error) {
            #expect(error.message == "Unknown model 'subq-snap-x'. (validation_error)")
            #expect(error.statusCode == 422)
        }
    }
}
