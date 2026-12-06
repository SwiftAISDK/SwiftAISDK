import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func huggingFaceModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/huggingface@2.0.102 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "huggingface",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "responses": {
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
              "instructions": {
                "description": "instructions",
                "support": "unknown"
              },
              "metadata": {
                "description": "metadata",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "reasoningEffort",
                "support": "unknown"
              },
              "strictJsonSchema": {
                "description": "strictJsonSchema",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "Qwen/Qwen2.5-7B-Instruct",
          "Qwen/Qwen2.5-Coder-32B-Instruct",
          "Qwen/Qwen2.5-Coder-7B-Instruct",
          "Qwen/Qwen3-14B",
          "Qwen/Qwen3-30B-A3B",
          "Qwen/Qwen3-4B",
          "Qwen/Qwen3-8B",
          "Qwen/Qwen3-Coder-480B-A35B-Instruct-FP8",
          "deepseek-ai/DeepSeek-Prover-V2-671B",
          "deepseek-ai/DeepSeek-R1-0528",
          "deepseek-ai/DeepSeek-R1-Distill-Llama-8B",
          "deepseek-ai/DeepSeek-R1-Distill-Qwen-1.5B",
          "deepseek-ai/DeepSeek-R1-Distill-Qwen-14B",
          "deepseek-ai/DeepSeek-R1-Distill-Qwen-32B",
          "deepseek-ai/DeepSeek-R1-Distill-Qwen-7B",
          "google/gemma-2-9b-it",
          "meta-llama/Llama-3.1-405B-Instruct",
          "meta-llama/Llama-3.2-3B-Instruct",
          "meta-llama/Llama-4-Maverick-17B-128E-Instruct-FP8",
          "meta-llama/Llama-Guard-4-12B",
          "meta-llama/Meta-Llama-3-70B-Instruct",
          "meta-llama/Meta-Llama-3-8B-Instruct"
        ]
      },
      {
        "endpoints": {
          "responses": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "instructions": {
                "description": "instructions",
                "support": "unknown"
              },
              "metadata": {
                "description": "metadata",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "reasoningEffort",
                "support": "unknown"
              },
              "strictJsonSchema": {
                "description": "strictJsonSchema",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "Qwen/Qwen2.5-VL-7B-Instruct"
        ]
      },
      {
        "endpoints": {
          "responses": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "instructions": {
                "description": "instructions",
                "support": "unknown"
              },
              "metadata": {
                "description": "metadata",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "reasoningEffort",
                "support": "unknown"
              },
              "strictJsonSchema": {
                "description": "strictJsonSchema",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "Qwen/Qwen3-32B",
          "Qwen/Qwen3-Coder-480B-A35B-Instruct",
          "deepseek-ai/DeepSeek-R1",
          "deepseek-ai/DeepSeek-R1-Distill-Llama-70B",
          "deepseek-ai/DeepSeek-V3-0324",
          "deepseek-ai/DeepSeek-V3.1",
          "google/gemma-3-27b-it",
          "meta-llama/Llama-3.1-70B-Instruct",
          "meta-llama/Llama-3.1-8B-Instruct",
          "meta-llama/Llama-3.3-70B-Instruct",
          "meta-llama/Llama-4-Maverick-17B-128E-Instruct",
          "moonshotai/Kimi-K2-Instruct"
        ]
      }
    ]
    """#
)
