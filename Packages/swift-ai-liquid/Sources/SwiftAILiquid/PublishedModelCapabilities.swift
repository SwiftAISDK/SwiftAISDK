import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func liquidModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/liquid@3.0.10 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "liquid",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "decision": {
            "capabilities": {
              "inputs": {
                "image": true
              },
              "maxAudioClips": 8,
              "maxChoiceOptions": 255,
              "maxImages": 8,
              "maxOutputTokens": false,
              "maxQuestions": 128,
              "maxScoreLevels": 10,
              "minChoiceOptions": 2,
              "minScoreLevels": 2,
              "questionTypes": {
                "boolean": true,
                "box": true,
                "choice": true,
                "score": true
              },
              "reasoning": false,
              "supportedQuestionTypes": [
                "choice",
                "score",
                "boolean",
                "box"
              ]
            },
            "operation": "decision"
          }
        },
        "modelIDs": [
          "d1.2",
          "d1.2-ultra"
        ]
      }
    ]
    """#
)
