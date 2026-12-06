import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func fireworksModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/fireworks@3.0.104 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "fireworks",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "size": true,
              "sizes": {
                "description": "Explicit width and height."
              }
            },
            "operation": "image",
            "providerOptions": {
              "cfg_scale": {
                "description": "Guidance scale for legacy image_generation models.",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "Classifier-free guidance scale for the image diffusion process.",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "Number of denoising steps for the image generation process.",
                "support": "unknown"
              },
              "output_format": {
                "description": "Desired output image format.",
                "support": "unknown"
              },
              "prompt_upsampling": {
                "description": "Whether Fireworks should automatically modify the prompt for more creative generation.",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "Moderation tolerance level for inputs and outputs.",
                "support": "unknown"
              },
              "steps": {
                "description": "Number of generation steps for legacy image_generation models.",
                "support": "unknown"
              },
              "webhook_secret": {
                "description": "Secret for webhook signature verification.",
                "support": "unknown"
              },
              "webhook_url": {
                "description": "URL to receive webhook notifications for async Kontext requests.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "accounts/fireworks/models/SSD-1B",
          "accounts/fireworks/models/japanese-stable-diffusion-xl",
          "accounts/fireworks/models/playground-v2-1024px-aesthetic",
          "accounts/fireworks/models/playground-v2-5-1024px-aesthetic",
          "accounts/fireworks/models/stable-diffusion-xl-1024-v1-0"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": true
              },
              "tools": {
                "streaming": false,
                "usage": false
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
              "promptCacheKey": {
                "description": "A stable key for routing requests with shared prompt prefixes to the same prompt cache.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort for reasoning models. Defaults to `medium`.\n\nSet to `null` to send `\"reasoning_effort\": null`, for providers that treat\nan explicit `null` differently from an omitted field.",
                "support": "unknown"
              },
              "reasoningHistory": {
                "description": "reasoningHistory",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Use Fireworks Priority serving path for higher reliability during peak traffic.",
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
              "thinking": {
                "description": "thinking",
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
          "accounts/fireworks/models/deepseek-r1",
          "accounts/fireworks/models/qwen-qwq-32b-preview",
          "accounts/fireworks/models/qwq-32b"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": true
              },
              "tools": {
                "streaming": false,
                "usage": true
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
              "promptCacheKey": {
                "description": "A stable key for routing requests with shared prompt prefixes to the same prompt cache.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort for reasoning models. Defaults to `medium`.\n\nSet to `null` to send `\"reasoning_effort\": null`, for providers that treat\nan explicit `null` differently from an omitted field.",
                "support": "unknown"
              },
              "reasoningHistory": {
                "description": "reasoningHistory",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Use Fireworks Priority serving path for higher reliability during peak traffic.",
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
              "thinking": {
                "description": "thinking",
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
          "accounts/fireworks/models/deepseek-v3",
          "accounts/fireworks/models/kimi-k2-instruct",
          "accounts/fireworks/models/kimi-k2-thinking",
          "accounts/fireworks/models/llama-v3p1-8b-instruct",
          "accounts/fireworks/models/llama-v3p2-3b-instruct",
          "accounts/fireworks/models/llama-v3p3-70b-instruct",
          "accounts/fireworks/models/minimax-m2",
          "accounts/fireworks/models/mixtral-8x22b-instruct",
          "accounts/fireworks/models/mixtral-8x7b-instruct",
          "accounts/fireworks/models/mixtral-8x7b-instruct-hf",
          "accounts/fireworks/models/qwen2p5-72b-instruct",
          "accounts/fireworks/models/qwen2p5-coder-32b-instruct",
          "accounts/fireworks/models/yi-large"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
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
              "echo": {
                "description": "Echo back the prompt in addition to the completion.",
                "support": "unknown"
              },
              "logitBias": {
                "description": "Modify the likelihood of specified tokens appearing in the completion.\n\nAccepts a JSON object that maps tokens (specified by their token ID in\nthe GPT tokenizer) to an associated bias value from -100 to 100.",
                "support": "unknown"
              },
              "promptCacheKey": {
                "description": "A stable key for routing requests with shared prompt prefixes to the same prompt cache.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort for reasoning models. Defaults to `medium`.\n\nSet to `null` to send `\"reasoning_effort\": null`, for providers that treat\nan explicit `null` differently from an omitted field.",
                "support": "unknown"
              },
              "reasoningHistory": {
                "description": "reasoningHistory",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Use Fireworks Priority serving path for higher reliability during peak traffic.",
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
              "thinking": {
                "description": "thinking",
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
          "accounts/fireworks/models/firefunction-v1",
          "accounts/fireworks/models/llama-v3p1-405b-instruct"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "size": false,
              "sizes": {
                "description": "Aspect ratio; explicit sizes are not supported."
              }
            },
            "operation": "image",
            "providerOptions": {
              "cfg_scale": {
                "description": "Guidance scale for legacy image_generation models.",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "Classifier-free guidance scale for the image diffusion process.",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "Number of denoising steps for the image generation process.",
                "support": "unknown"
              },
              "output_format": {
                "description": "Desired output image format.",
                "support": "unknown"
              },
              "prompt_upsampling": {
                "description": "Whether Fireworks should automatically modify the prompt for more creative generation.",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "Moderation tolerance level for inputs and outputs.",
                "support": "unknown"
              },
              "steps": {
                "description": "Number of generation steps for legacy image_generation models.",
                "support": "unknown"
              },
              "webhook_secret": {
                "description": "Secret for webhook signature verification.",
                "support": "unknown"
              },
              "webhook_url": {
                "description": "URL to receive webhook notifications for async Kontext requests.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "accounts/fireworks/models/flux-1-dev-fp8",
          "accounts/fireworks/models/flux-1-schnell-fp8"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "size": false,
              "sizes": {
                "description": "Aspect ratio; explicit sizes are not supported."
              }
            },
            "operation": "image",
            "providerOptions": {
              "cfg_scale": {
                "description": "Guidance scale for legacy image_generation models.",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "Classifier-free guidance scale for the image diffusion process.",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "Number of denoising steps for the image generation process.",
                "support": "unknown"
              },
              "output_format": {
                "description": "Desired output image format.",
                "support": "unknown"
              },
              "prompt_upsampling": {
                "description": "Whether Fireworks should automatically modify the prompt for more creative generation.",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "Moderation tolerance level for inputs and outputs.",
                "support": "unknown"
              },
              "steps": {
                "description": "Number of generation steps for legacy image_generation models.",
                "support": "unknown"
              },
              "webhook_secret": {
                "description": "Secret for webhook signature verification.",
                "support": "unknown"
              },
              "webhook_url": {
                "description": "URL to receive webhook notifications for async Kontext requests.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "accounts/fireworks/models/flux-kontext-max",
          "accounts/fireworks/models/flux-kontext-pro"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": true
              },
              "tools": {
                "streaming": false,
                "usage": true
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
              "promptCacheKey": {
                "description": "A stable key for routing requests with shared prompt prefixes to the same prompt cache.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort for reasoning models. Defaults to `medium`.\n\nSet to `null` to send `\"reasoning_effort\": null`, for providers that treat\nan explicit `null` differently from an omitted field.",
                "support": "unknown"
              },
              "reasoningHistory": {
                "description": "reasoningHistory",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Use Fireworks Priority serving path for higher reliability during peak traffic.",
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
              "thinking": {
                "description": "thinking",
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
          "accounts/fireworks/models/kimi-k2p6",
          "accounts/fireworks/models/llama-v3p2-11b-vision-instruct"
        ]
      },
      {
        "endpoints": {
          "completion": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": false
              },
              "objectGeneration": false,
              "reasoning": {
                "support": false
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "tools": {
                "streaming": false,
                "usage": false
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
              "suffix": {
                "description": "The suffix that comes after a completion of inserted text.",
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
          "accounts/fireworks/models/llama-v2-34b-code",
          "accounts/fireworks/models/llama-v3-8b-instruct"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": true
              },
              "tools": {
                "streaming": false,
                "usage": false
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
              "promptCacheKey": {
                "description": "A stable key for routing requests with shared prompt prefixes to the same prompt cache.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort for reasoning models. Defaults to `medium`.\n\nSet to `null` to send `\"reasoning_effort\": null`, for providers that treat\nan explicit `null` differently from an omitted field.",
                "support": "unknown"
              },
              "reasoningHistory": {
                "description": "reasoningHistory",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Use Fireworks Priority serving path for higher reliability during peak traffic.",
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
              "thinking": {
                "description": "thinking",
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
          "accounts/fireworks/models/qwen2-vl-72b-instruct"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "size": false,
              "sizes": {
                "description": "Aspect ratio; explicit sizes are not supported."
              }
            },
            "operation": "image",
            "providerOptions": {
              "cfg_scale": {
                "description": "Guidance scale for legacy image_generation models.",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "Classifier-free guidance scale for the image diffusion process.",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "Number of denoising steps for the image generation process.",
                "support": "unknown"
              },
              "output_format": {
                "description": "Desired output image format.",
                "support": "unknown"
              },
              "prompt_upsampling": {
                "description": "Whether Fireworks should automatically modify the prompt for more creative generation.",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "Moderation tolerance level for inputs and outputs.",
                "support": "unknown"
              },
              "steps": {
                "description": "Number of generation steps for legacy image_generation models.",
                "support": "unknown"
              },
              "webhook_secret": {
                "description": "Secret for webhook signature verification.",
                "support": "unknown"
              },
              "webhook_url": {
                "description": "URL to receive webhook notifications for async Kontext requests.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "accounts/stability/models/sd3",
          "accounts/stability/models/sd3-medium",
          "accounts/stability/models/sd3-turbo"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 768,
              "maxTokens": 8192
            },
            "operation": "embedding",
            "providerOptions": {
              "dimensions": {
                "description": "The number of dimensions the resulting output embeddings should have.\nOnly supported in text-embedding-3 and later models.",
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
          "nomic-ai/nomic-embed-text-v1.5"
        ]
      }
    ]
    """#
)
