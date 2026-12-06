import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func zaiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/zai@3.0.64 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "zai",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": "unknown"
              },
              "objectGeneration": "unknown",
              "reasoning": {
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "tools": {
                "streaming": "unknown",
                "usage": "unknown"
              }
            },
            "operation": "language",
            "providerOptions": {
              "doSample": {
                "description": "Enables or disables sampling. When disabled, temperature and topP do not take effect.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Controls reasoning effort for GLM-5.2 and later models.",
                "support": "unknown"
              },
              "requestId": {
                "description": "A caller-provided request identifier between 6 and 64 characters.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Controls model thinking and whether reasoning from earlier turns is kept.",
                "support": "unknown"
              },
              "toolStream": {
                "description": "Enables incremental function-call argument streaming on supported models.",
                "support": "unknown"
              },
              "userId": {
                "description": "A non-sensitive end-user identifier between 6 and 128 characters.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "autoglm-phone-multilingual",
          "glm-4-32b-0414-128k",
          "glm-4.5",
          "glm-4.5-air",
          "glm-4.5-airx",
          "glm-4.5-flash",
          "glm-4.5-x",
          "glm-4.5v",
          "glm-4.6",
          "glm-4.6v",
          "glm-4.6v-flash",
          "glm-4.6v-flashx",
          "glm-4.7",
          "glm-4.7-flash",
          "glm-4.7-flashx",
          "glm-5",
          "glm-5-turbo",
          "glm-5.1",
          "glm-5.2",
          "glm-5.3",
          "glm-5.3-flash",
          "glm-5v-turbo"
        ]
      }
    ]
    """#
)
