import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func gmicloudModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/gmicloud@3.0.73 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "gmicloud",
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
              "echo": {
                "description": "Echo back the prompt in addition to the completion.",
                "support": "unknown"
              },
              "logitBias": {
                "description": "Modify the likelihood of specified tokens appearing in the completion.\n\nAccepts a JSON object that maps tokens (specified by their token ID in\nthe GPT tokenizer) to an associated bias value from -100 to 100.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort for reasoning models. Defaults to `medium`.\n\nSet to `null` to send `\"reasoning_effort\": null`, for providers that treat\nan explicit `null` differently from an omitted field.",
                "support": "unknown"
              },
              "strictJsonSchema": {
                "description": "Whether to use strict JSON schema validation.\nWhen true, the model uses constrained decoding to guarantee schema compliance.\nOnly used when the provider supports structured outputs and a schema is provided.",
                "support": "unknown"
              },
              "suffix": {
                "description": "The suffix that comes after a completion of inserted text.",
                "support": "unknown"
              },
              "textVerbosity": {
                "description": "Controls the verbosity of the generated text. Defaults to `medium`.",
                "support": "unknown"
              },
              "user": {
                "description": "A unique identifier representing your end-user, which can help providers to\nmonitor and detect abuse.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "MiniMaxAI/MiniMax-M3",
          "Qwen/Qwen3.8-Max",
          "deepseek-ai/DeepSeek-V4-Flash-0731",
          "moonshotai/kimi-k3",
          "zai-org/GLM-5.2-FP8"
        ]
      }
    ]
    """#
)
