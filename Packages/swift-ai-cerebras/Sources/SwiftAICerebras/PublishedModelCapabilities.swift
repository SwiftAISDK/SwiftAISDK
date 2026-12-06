import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func cerebrasModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/cerebras@3.0.101 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "cerebras",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "support": true
              },
              "sampling": {
                "logprobs": true,
                "temperature": "unknown",
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": true
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "logitBias": {
                "description": "Bias token selection by token ID.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": true
              },
              "prediction": {
                "description": "Predicted output content.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache affinity key for shared prompts.",
                "support": true
              },
              "queueThreshold": {
                "description": "Maximum acceptable flex queue time.",
                "support": {
                  "condition": "Requires flex/auto on a preview-enabled dedicated endpoint."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable models.",
                "support": {
                  "condition": "Supported values depend on the reasoning model."
                }
              },
              "reasoningFormat": {
                "description": "Format of the returned reasoning.",
                "support": {
                  "condition": "Available formats depend on the reasoning model."
                }
              },
              "serviceTier": {
                "description": "Request processing tier.",
                "support": {
                  "condition": "Requires a preview-enabled dedicated endpoint."
                }
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response format."
                }
              },
              "topLogprobs": {
                "description": "Number of token log probabilities to return.",
                "support": true
              },
              "user": {
                "description": "End-user identifier for abuse monitoring.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "gemma-4-31b"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "support": true
              },
              "sampling": {
                "logprobs": true,
                "temperature": "unknown",
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": true
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "logitBias": {
                "description": "Bias token selection by token ID.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": true
              },
              "prediction": {
                "description": "Predicted output content.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache affinity key for shared prompts.",
                "support": true
              },
              "queueThreshold": {
                "description": "Maximum acceptable flex queue time.",
                "support": {
                  "condition": "Requires flex/auto on a preview-enabled dedicated endpoint."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable models.",
                "support": {
                  "condition": "Supported values depend on the reasoning model."
                }
              },
              "reasoningFormat": {
                "description": "Format of the returned reasoning.",
                "support": {
                  "condition": "Available formats depend on the reasoning model."
                }
              },
              "serviceTier": {
                "description": "Request processing tier.",
                "support": {
                  "condition": "Requires a preview-enabled dedicated endpoint."
                }
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response format."
                }
              },
              "topLogprobs": {
                "description": "Number of token log probabilities to return.",
                "support": true
              },
              "user": {
                "description": "End-user identifier for abuse monitoring.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "gpt-oss-120b"
        ]
      }
    ]
    """#
)
