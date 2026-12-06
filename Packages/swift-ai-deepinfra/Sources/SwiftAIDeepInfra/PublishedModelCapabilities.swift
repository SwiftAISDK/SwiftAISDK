import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func deepInfraModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/deepinfra@3.0.102 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "deepinfra",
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
              "structuredOutput": {
                "jsonSchema": true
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
          "01-ai/Yi-34B-Chat",
          "Austism/chronos-hermes-13b-v2",
          "Gryphe/MythoMax-L2-13b",
          "Gryphe/MythoMax-L2-13b-turbo",
          "HuggingFaceH4/zephyr-orpo-141b-A35b-v0.1",
          "KoboldAI/LLaMA2-13B-Tiefighter",
          "NousResearch/Hermes-3-Llama-3.1-405B",
          "Phind/Phind-CodeLlama-34B-v2",
          "Qwen/Qwen2-72B-Instruct",
          "Qwen/Qwen2.5-7B-Instruct",
          "Qwen/Qwen2.5-Coder-7B",
          "Sao10K/L3-70B-Euryale-v2.1",
          "Sao10K/L3-8B-Lunaris-v1",
          "Sao10K/L3.1-70B-Euryale-v2.2",
          "bigcode/starcoder2-15b",
          "bigcode/starcoder2-15b-instruct-v0.1",
          "codellama/CodeLlama-34b-Instruct-hf",
          "codellama/CodeLlama-70b-Instruct-hf",
          "cognitivecomputations/dolphin-2.6-mixtral-8x7b",
          "cognitivecomputations/dolphin-2.9.1-llama-3-70b",
          "databricks/dbrx-instruct",
          "deepinfra/airoboros-70b",
          "google/gemma-1.1-7b-it",
          "google/gemma-2-27b-it",
          "lizpreciatior/lzlv_70b_fp16_hf",
          "mattshumer/Reflection-Llama-3.1-70B",
          "meta-llama/Llama-2-13b-chat-hf",
          "meta-llama/Llama-2-70b-chat-hf",
          "meta-llama/Llama-2-7b-chat-hf",
          "meta-llama/Llama-3.2-1B-Instruct",
          "meta-llama/Llama-3.2-3B-Instruct",
          "meta-llama/Meta-Llama-3-70B-Instruct",
          "meta-llama/Meta-Llama-3-8B-Instruct",
          "microsoft/Phi-3-medium-4k-instruct",
          "microsoft/WizardLM-2-7B",
          "mistralai/Mistral-7B-Instruct-v0.1",
          "mistralai/Mistral-7B-Instruct-v0.2",
          "mistralai/Mistral-7B-Instruct-v0.3",
          "mistralai/Mistral-Nemo-Instruct-2407",
          "mistralai/Mixtral-8x22B-Instruct-v0.1",
          "mistralai/Mixtral-8x22B-v0.1",
          "nvidia/Nemotron-4-340B-Instruct",
          "openbmb/MiniCPM-Llama3-V-2_5",
          "openchat/openchat-3.6-8b",
          "openchat/openchat_3.5"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 768,
              "maxTokens": 512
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
          "BAAI/bge-base-en-v1.5",
          "intfloat/e5-base-v2",
          "sentence-transformers/multi-qa-mpnet-base-dot-v1",
          "shibing624/text2vec-base-chinese",
          "thenlper/gte-base"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 1024,
              "maxTokens": 512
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
          "BAAI/bge-large-en-v1.5",
          "intfloat/e5-large-v2",
          "intfloat/multilingual-e5-large",
          "thenlper/gte-large"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 1024,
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
          "BAAI/bge-m3"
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
          "Qwen/QwQ-32B-Preview",
          "Qwen/Qwen2-7B-Instruct",
          "Qwen/Qwen2.5-Coder-32B-Instruct"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "Qwen/Qwen-Image-Edit"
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
          "Qwen/Qwen2.5-72B-Instruct",
          "deepseek-ai/DeepSeek-V3",
          "meta-llama/Llama-3.3-70B-Instruct",
          "meta-llama/Llama-3.3-70B-Instruct-Turbo",
          "meta-llama/Meta-Llama-3.1-405B-Instruct",
          "meta-llama/Meta-Llama-3.1-70B-Instruct",
          "meta-llama/Meta-Llama-3.1-70B-Instruct-Turbo",
          "meta-llama/Meta-Llama-3.1-8B-Instruct"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Size",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Optimized for anatomical accuracy",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX-1-dev"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Size",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Fast generation in 1-4 steps",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX-1-schnell"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Size",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Latest state-of-art model with superior prompt following",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX-1.1-pro"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Size",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Flagship Flux model",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX-pro"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Size",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Image editing and transformation model",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.1-Kontext-dev"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Size",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Professional image editing and transformation",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.1-Kontext-pro"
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
              "objectGeneration": false,
              "reasoning": {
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
          "deepseek-ai/DeepSeek-R1",
          "deepseek-ai/DeepSeek-R1-Distill-Llama-70B",
          "deepseek-ai/DeepSeek-R1-Turbo",
          "google/codegemma-7b-it",
          "google/gemma-2-9b-it",
          "microsoft/WizardLM-2-8x22B"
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
          "meta-llama/Llama-3.2-11B-Vision-Instruct",
          "meta-llama/Llama-3.2-90B-Vision-Instruct"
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
              "objectGeneration": false,
              "reasoning": {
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
          "meta-llama/Llama-4-Maverick-17B-128E-Instruct-FP8",
          "meta-llama/Llama-4-Scout-17B-16E-Instruct"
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
          "meta-llama/Meta-Llama-3.1-8B-Instruct-Turbo",
          "mistralai/Mixtral-8x7B-Instruct-v0.1",
          "nvidia/Llama-3.1-Nemotron-70B-Instruct"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 384,
              "maxTokens": 256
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
          "sentence-transformers/all-MiniLM-L12-v2",
          "sentence-transformers/all-MiniLM-L6-v2"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 768,
              "maxTokens": 384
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
          "sentence-transformers/all-mpnet-base-v2"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 512,
              "maxTokens": 77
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
          "sentence-transformers/clip-ViT-B-32",
          "sentence-transformers/clip-ViT-B-32-multilingual-v1"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 384,
              "maxTokens": 128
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
          "sentence-transformers/paraphrase-MiniLM-L6-v2"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Aspect Ratio",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Premium quality base model, 8B parameters",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "stabilityai/sd3.5"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Aspect Ratio",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Balanced 2.5B parameter model",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "stabilityai/sd3.5-medium"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "dimensionSpecification": "Aspect Ratio",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "notes": "Optimized for fast generation",
              "sizes": {
                "description": "Explicit size or aspect ratio; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "negative_prompt",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "quality": {
                "description": "quality",
                "support": "unknown"
              },
              "response_format": {
                "description": "response_format",
                "support": "unknown"
              },
              "style": {
                "description": "style",
                "support": "unknown"
              },
              "user": {
                "description": "user",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "stabilityai/sdxl-turbo"
        ]
      }
    ]
    """#
)
