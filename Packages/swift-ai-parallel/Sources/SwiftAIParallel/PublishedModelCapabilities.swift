import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func parallelModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/parallel@3.0.16 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "parallel",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "decision": {
            "capabilities": {
              "inputs": {
                "image": false
              },
              "maxOutputTokens": false,
              "questionTypes": {
                "boolean": true,
                "box": false,
                "choice": true,
                "score": true
              },
              "reasoning": false
            },
            "operation": "decision",
            "providerOptions": {
              "includeExcerpts": {
                "description": "Include evidence excerpts in citations. Defaults to true.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "fast"
        ]
      }
    ]
    """#
)
