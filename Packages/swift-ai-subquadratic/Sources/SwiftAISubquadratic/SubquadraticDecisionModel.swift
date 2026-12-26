import Foundation
import SwiftAIProvider
import SwiftAIProviderUtilities
import SwiftAITransport

struct SubquadraticDecisionModel: AIDecisionModelV4 {
    let modelID: String
    let http: AIProviderHTTPClient
    var providerID: String { http.providerID }
    let supportedQuestionTypes: [AIDecisionQuestionType] = [.choice, .score, .boolean]

    func doDecide(_ options: AIDecisionModelV4CallOptions) async throws -> AIDecisionModelV4Result {
        guard subquadraticQuestionCount.contains(options.questions.count) else {
            throw AIError.invalidArgument(argument: "questions", message: "SubQ decisions support 1 to 128 questions per request.")
        }
        let questions = try Dictionary(uniqueKeysWithValues: options.questions.map { id, question in
            (id, try encodeSubquadraticQuestion(question, id: id))
        })
        let (state, images) = try encodeSubquadraticState(options.state)
        var body: [String: JSONValue] = ["model": .string(modelID), "state": state, "questions": .object(questions)]
        if !images.isEmpty { body["images"] = .array(images) }
        let request = try http.request(path: "/systemone", modelID: modelID, body: .object(body), headers: options.headers, abortSignal: options.abortSignal)
        try options.abortSignal?.throwIfAborted()
        try Task.checkCancellation()
        let response = try await http.transport.send(request)
        try options.abortSignal?.throwIfAborted()
        try Task.checkCancellation()

        func apiError(_ message: String?, retryable: Bool? = nil) -> AIError {
            var error = AIAPICallError(
                provider: providerID,
                url: request.url.absoluteString,
                requestBody: .object(body),
                statusCode: response.statusCode,
                responseHeaders: response.headers,
                responseBody: response.bodyText,
                isRetryable: retryable
            )
            error.message = message
            return .apiCall(error)
        }

        guard (200..<300).contains(response.statusCode) else {
            let detail = (try? response.jsonValue())?["detail"]
            let type = detail?["error_type"]?.stringValue
            let message = detail?["message"]?.stringValue.map { message in
                type.map { "\(message) (\($0))" } ?? message
            }
            throw apiError(message)
        }

        let decoded: SubquadraticDecisionResponse
        let raw: JSONValue
        do {
            decoded = try JSONDecoder().decode(SubquadraticDecisionResponse.self, from: response.body)
            raw = try response.jsonValue()
        } catch {
            throw apiError("Invalid SubQ decision response.", retryable: false)
        }
        guard Set(decoded.answers.keys) == Set(options.questions.keys) else {
            throw AIError.invalidResponse(provider: providerID, message: "SubQ must return exactly one answer for every question.")
        }

        var warnings: [AIWarning] = []
        if options.maxOutputTokens != nil { warnings.append(.init(type: "unsupported", feature: "maxOutputTokens")) }
        if options.reasoning != nil { warnings.append(.init(type: "unsupported", feature: "reasoning")) }
        if let providerOptions = options.providerOptions["subquadratic"]?.objectValue {
            warnings += providerOptions.keys.sorted().map { .init(type: "unsupported", feature: "providerOptions.subquadratic.\($0)") }
        }
        return AIDecisionModelV4Result(
            answers: decoded.answers.mapValues(\.answer),
            usage: decoded.usage.map { .init(inputTokens: $0.inputTokens, outputTokens: $0.outputTokens) },
            warnings: warnings,
            providerMetadata: ["subquadratic": .object([
                "usage": decoded.usage == nil ? nil : raw["usage"],
                "confidence": .object(decoded.answers.compactMapValues { $0.confidence.map(JSONValue.number) }),
                "legend": .object(decoded.answers.compactMapValues { $0.legend.map(JSONValue.object) }),
            ])],
            response: AIResponseMetadata(modelID: decoded.model ?? modelID, headers: response.headers, body: raw)
        )
    }
}

let subquadraticQuestionCount = 1...128
let subquadraticChoiceCount = 2...255
let subquadraticScoreCount = 2...10

private func encodeSubquadraticQuestion(_ question: AIDecisionQuestion, id: String) throws -> JSONValue {
    if question.type == .box { throw AIDecisionUnsupportedFunctionalityError(functionality: "SubQ decision Box questions") }
    guard question.instructions != .null else {
        throw AIError.invalidArgument(argument: "questions.\(id).instructions", message: "SubQ decision questions require instructions.")
    }
    var fields: [String: JSONValue] = ["type": .string(question.type.rawValue), "instructions": question.instructions]
    switch question {
    case let .boolean(_, criteria):
        fields["type"] = "noul"
        if let criteria { fields["criteria"] = .object(criteria) }
    case let .choice(_, criteria):
        guard subquadraticChoiceCount.contains(criteria.count) else {
            throw AIError.invalidArgument(argument: "questions.\(id).criteria", message: "SubQ Choice questions support 2 to 255 options.")
        }
        fields["criteria"] = .object(criteria)
    case let .score(_, criteria):
        guard subquadraticScoreCount.contains(criteria.count) else {
            throw AIError.invalidArgument(argument: "questions.\(id).criteria", message: "SubQ Score questions support 2 to 10 levels.")
        }
        fields["criteria"] = .array(criteria)
    case .box:
        break
    }
    return .object(fields)
}

private func encodeSubquadraticState(_ parts: [AIDecisionStatePart]) throws -> (JSONValue, [JSONValue]) {
    var values: [JSONValue] = []
    var images: [JSONValue] = []
    for part in parts {
        switch part {
        case let .text(text): values.append(.string(text))
        case let .json(value): values.append(value)
        case let .file(mediaType, data, _, _):
            images.append(try encodeSubquadraticImage(mediaType: mediaType, data: data))
        }
    }

    guard let first = values.first else { return (.null, images) }
    if values.count == 1, first.stringValue != nil || first.objectValue != nil || first.arrayValue != nil {
        return (first, images)
    }
    let text = try values.map { value in
        if let text = value.stringValue { return text }
        return String(decoding: try encodeJSONBody(value), as: UTF8.self)
    }.joined(separator: "\n")
    return (.string(text), images)
}

private func encodeSubquadraticImage(mediaType: String, data: AIDecisionFileData) throws -> JSONValue {
    guard topLevelMediaType(mediaType) == "image" else {
        throw AIDecisionUnsupportedFunctionalityError(functionality: "SubQ decision file media type: \(mediaType)")
    }
    let base64: String
    switch data {
    case let .data(bytes): base64 = bytes.base64EncodedString()
    case let .base64(string): base64 = string
    case .url: throw AIDecisionUnsupportedFunctionalityError(functionality: "SubQ decision file input: url")
    case .reference: throw AIDecisionUnsupportedFunctionalityError(functionality: "SubQ decision file input: reference")
    }
    let type = isFullMediaType(mediaType) ? mediaType : detectMediaType(base64: base64, topLevelType: "image")
    guard let type, ["image/jpeg", "image/png", "image/webp"].contains(type) else {
        throw AIDecisionUnsupportedFunctionalityError(functionality: "SubQ decision image media type: \(type ?? mediaType)")
    }
    return ["mediaType": .string(type), "base64": .string(base64)]
}

private struct SubquadraticDecisionResponse: Decodable {
    let model: String?
    let answers: [String: NativeAnswer]
    let usage: Usage?

    struct Usage: Decodable {
        let inputTokens: Int?
        let outputTokens: Int?
        let details: Details?
        struct Details: Decodable {
            let multimodalTokens: [String: Double]?
            enum CodingKeys: String, CodingKey { case multimodalTokens = "multimodal_tokens" }
        }
        enum CodingKeys: String, CodingKey {
            case inputTokens = "input_tokens", outputTokens = "output_tokens", details = "input_tokens_details"
        }
    }

    struct NativeAnswer: Decodable {
        let answer: AIDecisionAnswer
        let confidence: Double?
        let legend: [String: JSONValue]?

        private enum Kind: String, Decodable { case noul, choice, score }
        private enum Key: String, CodingKey { case type, noul, choice, score, probabilities, confidence, legend }

        init(from decoder: any Decoder) throws {
            let values = try decoder.container(keyedBy: Key.self)
            let kind = try values.decode(Kind.self, forKey: .type)
            if kind == .noul {
                answer = .boolean(probability: try values.decode(Probability.self, forKey: .noul).value)
                confidence = nil
                legend = nil
                return
            }
            let probabilities = try values.decode([String: Probability].self, forKey: .probabilities).mapValues(\.value)
            confidence = try values.decodeIfPresent(Probability.self, forKey: .confidence)?.value
            if kind == .choice {
                answer = .choice(choice: try values.decode(String.self, forKey: .choice), probabilities: probabilities)
                legend = nil
            } else {
                answer = .score(score: try values.decode(Double.self, forKey: .score), probabilities: probabilities)
                legend = try values.decodeIfPresent([String: JSONValue].self, forKey: .legend)
            }
        }
    }

    private struct Probability: Decodable {
        let value: Double
        init(from decoder: any Decoder) throws {
            let field = try decoder.singleValueContainer()
            value = try field.decode(Double.self)
            guard (0...1).contains(value) else {
                throw DecodingError.dataCorruptedError(in: field, debugDescription: "Expected a probability between zero and one.")
            }
        }
    }
}
