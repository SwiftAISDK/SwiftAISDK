import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func scaleDownModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/scaledown@3.0.12 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "scaledown",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "decision": {
            "capabilities": {},
            "operation": "decision"
          }
        },
        "modelIDs": [
          "classify",
          "classify-1"
        ]
      },
      {
        "endpoints": {
          "extraction": {
            "capabilities": {},
            "operation": "extraction"
          }
        },
        "modelIDs": [
          "extract",
          "extract-1"
        ]
      }
    ]
    """#
)
