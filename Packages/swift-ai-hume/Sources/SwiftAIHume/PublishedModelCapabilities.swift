import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func humeModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/hume@3.0.88 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "hume",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": true,
              "outputFormats": [
                "mp3",
                "pcm",
                "wav"
              ],
              "speed": true
            },
            "operation": "speech",
            "providerOptions": {
              "context": {
                "description": "Context for the speech synthesis request. Can be either a generationId for retrieving a previous generation, or a list of utterances to synthesize.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          ""
        ]
      }
    ]
    """#
)
