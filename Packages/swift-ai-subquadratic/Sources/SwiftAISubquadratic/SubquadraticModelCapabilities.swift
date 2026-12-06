import SwiftAIProvider

/// Reads the published SubQ catalog without creating a provider or making a request.
public func subquadraticModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    let endpoints: [String: AIModelCapabilityDescription.Endpoint]
    switch modelID {
    case "subq-savant-1.4", "subq-savant-latest": endpoints = ["chat": chatCapabilities]
    case "subq-snap-1.2", "subq-snap-latest": endpoints = ["decision": decisionCapabilities]
    default: return nil
    }
    return AIModelCapabilityDescription(provider: "subquadratic", modelID: modelID, endpoints: endpoints)
}

private let chatCapabilities = AIModelCapabilityDescription.Endpoint(
    operation: "language",
    capabilities: [
        "inputs": ["image": true, "audio": false],
        "objectGeneration": true,
        "tools": ["usage": true, "streaming": true],
        "reasoning": ["support": true, "efforts": ["low", "high", "max"]],
        "sampling": ["temperature": ["condition": "Only 1; other values are omitted."], "topP": true, "logprobs": false],
        "structuredOutput": ["jsonSchema": true],
    ],
    providerOptions: [
        "user": .init(description: "A unique identifier representing your end-user, which can help providers to\nmonitor and detect abuse.", support: .supported),
        "reasoningEffort": .init(description: "Reasoning effort sent as `reasoning_effort`, unchanged. SubQ accepts `low`, `high`, and `max`; `minimal`, `medium`, and `xhigh` run as `low`, `high`, and `max`. Reasoning cannot be disabled.", support: .conditional("`none` and `null` are rejected.")),
        "textVerbosity": .init(description: "Controls the verbosity of the generated text. Defaults to `medium`.", support: .supported),
        "strictJsonSchema": .init(description: "Whether to use strict JSON schema validation.\nWhen true, the model uses constrained decoding to guarantee schema compliance.\nOnly used when a schema is provided.", support: .supported),
    ]
)

private let decisionCapabilities = AIModelCapabilityDescription.Endpoint(
    operation: "decision",
    capabilities: [
        "questionTypes": ["boolean": true, "choice": true, "score": true, "box": false],
        "inputs": ["image": true],
        "reasoning": false,
        "maxOutputTokens": false,
        "supportedQuestionTypes": ["choice", "score", "boolean"],
        "maxQuestions": .number(Double(subquadraticQuestionCount.upperBound)),
        "minChoiceOptions": .number(Double(subquadraticChoiceCount.lowerBound)),
        "maxChoiceOptions": .number(Double(subquadraticChoiceCount.upperBound)),
        "minScoreLevels": .number(Double(subquadraticScoreCount.lowerBound)),
        "maxScoreLevels": .number(Double(subquadraticScoreCount.upperBound)),
    ]
)
