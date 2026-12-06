import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func togetheraiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/togetherai@3.0.103 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "togetherai",
    groupsJSON: #"""
    [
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
          "Alibaba-NLP/gte-modernbert-base"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {},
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
          "WhereIsAI/UAE-Large-V1",
          "bert-base-uncased",
          "sentence-transformers/msmarco-bert-base-dot-v5",
          "togethercomputer/m2-bert-80M-2k-retrieval",
          "togethercomputer/m2-bert-80M-32k-retrieval",
          "togethercomputer/m2-bert-80M-8k-retrieval"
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
          "BAAI/bge-large-en-v1.5"
        ]
      },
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
                "jsonSchema": false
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
          "Gryphe/MythoMax-L2-13b",
          "NousResearch/Nous-Hermes-2-Mixtral-8x7B-DPO",
          "Qwen/QwQ-32B-Preview",
          "Qwen/Qwen2-72B-Instruct",
          "Qwen/Qwen2.5-72B-Instruct-Turbo",
          "Qwen/Qwen2.5-7B-Instruct-Turbo",
          "databricks/dbrx-instruct",
          "deepseek-ai/DeepSeek-V3",
          "deepseek-ai/deepseek-llm-67b-chat",
          "google/gemma-2-27b-it",
          "google/gemma-2-9b-it",
          "google/gemma-2b-it",
          "meta-llama/Llama-2-13b-chat-hf",
          "meta-llama/Llama-3-70b-chat-hf",
          "meta-llama/Llama-3-8b-chat-hf",
          "meta-llama/Llama-3.2-3B-Instruct-Turbo",
          "meta-llama/Llama-3.3-70B-Instruct-Turbo",
          "meta-llama/Meta-Llama-3-70B-Instruct-Lite",
          "meta-llama/Meta-Llama-3-70B-Instruct-Turbo",
          "meta-llama/Meta-Llama-3-8B-Instruct-Lite",
          "meta-llama/Meta-Llama-3-8B-Instruct-Turbo",
          "meta-llama/Meta-Llama-3.1-405B-Instruct-Turbo",
          "meta-llama/Meta-Llama-3.1-70B-Instruct-Turbo",
          "meta-llama/Meta-Llama-3.1-8B-Instruct-Turbo",
          "microsoft/WizardLM-2-8x22B",
          "mistralai/Mistral-7B-Instruct-v0.1",
          "mistralai/Mistral-7B-Instruct-v0.2",
          "mistralai/Mistral-7B-Instruct-v0.3",
          "mistralai/Mixtral-8x22B-Instruct-v0.1",
          "mistralai/Mixtral-8x7B-Instruct-v0.1",
          "nvidia/Llama-3.1-Nemotron-70B-Instruct-HF",
          "upstage/SOLAR-10.7B-Instruct-v1.0"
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
          "Meta-Llama/Llama-Guard-7b",
          "codellama/CodeLlama-34b-Instruct-hf",
          "meta-llama/Llama-2-70b-hf",
          "mistralai/Mistral-7B-v0.1",
          "mistralai/Mixtral-8x7B-v0.1"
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
                "jsonSchema": false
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
          "MiniMaxAI/MiniMax-M2.5",
          "deepseek-ai/DeepSeek-V3.1",
          "openai/gpt-oss-20b",
          "zai-org/GLM-5"
        ]
      },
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
                "jsonSchema": false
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
          },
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
          "Qwen/Qwen2.5-Coder-32B-Instruct"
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
                "jsonSchema": false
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
          "Qwen/Qwen3.5-397B-A17B",
          "meta-llama/Llama-4-Maverick-17B-128E-Instruct-FP8",
          "moonshotai/Kimi-K2.5"
        ]
      },
      {
        "endpoints": {
          "reranking": {
            "capabilities": {
              "documents": {
                "object": true,
                "text": true
              },
              "topN": true
            },
            "operation": "reranking",
            "providerOptions": {
              "rankFields": {
                "description": "List of keys in the JSON Object document to rank by. Defaults to use all supplied keys for ranking.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "Salesforce/Llama-Rank-v1",
          "mixedbread-ai/Mxbai-Rerank-Large-V2"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "diffusion": true,
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit width and height; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "disable_safety_checker": {
                "description": "Disable the safety checker for image generation. When true, the API will not reject images flagged as potentially NSFW. Not available for Flux Schnell Free and Flux Pro models.",
                "support": true
              },
              "guidance": {
                "description": "Guidance scale for image generation.",
                "support": true
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid.",
                "support": true
              },
              "steps": {
                "description": "Number of generation steps. Higher values can improve quality.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.1-canny",
          "black-forest-labs/FLUX.1-depth",
          "black-forest-labs/FLUX.1-redux"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "diffusion": true,
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit width and height; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "disable_safety_checker": {
                "description": "Disable the safety checker for image generation. When true, the API will not reject images flagged as potentially NSFW. Not available for Flux Schnell Free and Flux Pro models.",
                "support": true
              },
              "guidance": {
                "description": "Guidance scale for image generation.",
                "support": true
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid.",
                "support": true
              },
              "steps": {
                "description": "Number of generation steps. Higher values can improve quality.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.1-dev",
          "black-forest-labs/FLUX.1-dev-lora",
          "black-forest-labs/FLUX.1-pro",
          "black-forest-labs/FLUX.1-schnell",
          "black-forest-labs/FLUX.1-schnell-Free",
          "black-forest-labs/FLUX.1.1-pro",
          "black-forest-labs/FLUX.2-dev",
          "stabilityai/stable-diffusion-xl-base-1.0"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "diffusion": true,
              "editingDescription": "Development and experimentation",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit width and height; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "disable_safety_checker": {
                "description": "Disable the safety checker for image generation. When true, the API will not reject images flagged as potentially NSFW. Not available for Flux Schnell Free and Flux Pro models.",
                "support": true
              },
              "guidance": {
                "description": "Guidance scale for image generation.",
                "support": true
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid.",
                "support": true
              },
              "steps": {
                "description": "Number of generation steps. Higher values can improve quality.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.1-kontext-dev"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "diffusion": true,
              "editingDescription": "Maximum image fidelity",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit width and height; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "disable_safety_checker": {
                "description": "Disable the safety checker for image generation. When true, the API will not reject images flagged as potentially NSFW. Not available for Flux Schnell Free and Flux Pro models.",
                "support": true
              },
              "guidance": {
                "description": "Guidance scale for image generation.",
                "support": true
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid.",
                "support": true
              },
              "steps": {
                "description": "Number of generation steps. Higher values can improve quality.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.1-kontext-max"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "diffusion": true,
              "editingDescription": "Production quality, balanced speed",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit width and height; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "disable_safety_checker": {
                "description": "Disable the safety checker for image generation. When true, the API will not reject images flagged as potentially NSFW. Not available for Flux Schnell Free and Flux Pro models.",
                "support": true
              },
              "guidance": {
                "description": "Guidance scale for image generation.",
                "support": true
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid.",
                "support": true
              },
              "steps": {
                "description": "Number of generation steps. Higher values can improve quality.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.1-kontext-pro"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "diffusion": true,
              "editingDescription": "Single-image editing with adjustable steps and guidance",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit width and height; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "disable_safety_checker": {
                "description": "Disable the safety checker for image generation. When true, the API will not reject images flagged as potentially NSFW. Not available for Flux Schnell Free and Flux Pro models.",
                "support": true
              },
              "guidance": {
                "description": "Guidance scale for image generation.",
                "support": true
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid.",
                "support": true
              },
              "steps": {
                "description": "Number of generation steps. Higher values can improve quality.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.2-flex"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "diffusion": true,
              "editingDescription": "High fidelity single-image editing",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit width and height; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "disable_safety_checker": {
                "description": "Disable the safety checker for image generation. When true, the API will not reject images flagged as potentially NSFW. Not available for Flux Schnell Free and Flux Pro models.",
                "support": true
              },
              "guidance": {
                "description": "Guidance scale for image generation.",
                "support": true
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid.",
                "support": true
              },
              "steps": {
                "description": "Number of generation steps. Higher values can improve quality.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/FLUX.2-pro"
        ]
      },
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
          "deepseek-ai/DeepSeek-V4-Flash-0731"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "diffusion": false,
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Explicit width and height; accepted dimensions depend on the model."
              }
            },
            "operation": "image",
            "providerOptions": {
              "disable_safety_checker": {
                "description": "Disable the safety checker for image generation. When true, the API will not reject images flagged as potentially NSFW. Not available for Flux Schnell Free and Flux Pro models.",
                "support": false
              },
              "guidance": {
                "description": "Guidance scale for image generation.",
                "support": false
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid.",
                "support": false
              },
              "steps": {
                "description": "Number of generation steps. Higher values can improve quality.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "google/gemini-3-pro-image"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 1024,
              "maxTokens": 514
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
          "intfloat/multilingual-e5-large-instruct"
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
          "openai/gpt-oss-120b"
        ]
      }
    ]
    """#
)
