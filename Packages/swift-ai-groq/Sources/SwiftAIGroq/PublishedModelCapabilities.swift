import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func groqModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/groq@4.0.91 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "groq",
    groupsJSON: #"""
    [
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
                "always": false,
                "disable": false,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": "unknown",
                "topK": false,
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": "unknown",
                "withFunctionTools": false
              },
              "tools": {
                "browserSearch": false,
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": {
                  "condition": "Disabled when JSON schema output is combined with function tools."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for supported models.",
                "support": "unknown"
              },
              "reasoningFormat": {
                "description": "How to expose reasoning in the response.",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response with structuredOutputs enabled."
                }
              },
              "structuredOutputs": {
                "description": "Use JSON schema response formatting.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for monitoring and abuse detection.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "deepseek-r1-distill-llama-70b",
          "deepseek-r1-distill-qwen-32b",
          "gemma2-9b-it",
          "llama-3.3-70b-versatile",
          "llama-guard-3-8b",
          "llama3-70b-8192",
          "llama3-8b-8192",
          "mixtral-8x7b-32768",
          "qwen-2.5-32b",
          "qwen-qwq-32b"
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
                "always": false,
                "disable": false,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": "unknown",
                "topK": false,
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": false,
                "withFunctionTools": false
              },
              "tools": {
                "browserSearch": false,
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": {
                  "condition": "Disabled when JSON schema output is combined with function tools."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for supported models.",
                "support": "unknown"
              },
              "reasoningFormat": {
                "description": "How to expose reasoning in the response.",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": false
              },
              "structuredOutputs": {
                "description": "Use JSON schema response formatting.",
                "support": false
              },
              "user": {
                "description": "End-user identifier for monitoring and abuse detection.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "llama-3.1-8b-instant"
        ]
      },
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
                "always": false,
                "disable": false,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": "unknown",
                "topK": false,
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": "unknown",
                "withFunctionTools": false
              },
              "tools": {
                "browserSearch": false,
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": {
                  "condition": "Disabled when JSON schema output is combined with function tools."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for supported models.",
                "support": "unknown"
              },
              "reasoningFormat": {
                "description": "How to expose reasoning in the response.",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response with structuredOutputs enabled."
                }
              },
              "structuredOutputs": {
                "description": "Use JSON schema response formatting.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for monitoring and abuse detection.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "meta-llama/llama-4-maverick-17b-128e-instruct",
          "meta-llama/llama-4-scout-17b-16e-instruct"
        ]
      },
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
                "always": false,
                "disable": false,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": "unknown",
                "topK": false,
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": "unknown",
                "withFunctionTools": false
              },
              "tools": {
                "browserSearch": false,
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language",
            "providerOptions": {
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": false
              },
              "reasoningEffort": {
                "description": "Reasoning effort for supported models.",
                "support": "unknown"
              },
              "reasoningFormat": {
                "description": "How to expose reasoning in the response.",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response with structuredOutputs enabled."
                }
              },
              "structuredOutputs": {
                "description": "Use JSON schema response formatting.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for monitoring and abuse detection.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "meta-llama/llama-guard-4-12b"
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
                "always": false,
                "disable": false,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": "unknown",
                "topK": false,
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": "unknown",
                "withFunctionTools": false
              },
              "tools": {
                "browserSearch": false,
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language",
            "providerOptions": {
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": false
              },
              "reasoningEffort": {
                "description": "Reasoning effort for supported models.",
                "support": "unknown"
              },
              "reasoningFormat": {
                "description": "How to expose reasoning in the response.",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response with structuredOutputs enabled."
                }
              },
              "structuredOutputs": {
                "description": "Use JSON schema response formatting.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for monitoring and abuse detection.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "meta-llama/llama-prompt-guard-2-22m",
          "meta-llama/llama-prompt-guard-2-86m"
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
                "always": false,
                "disable": false,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": "unknown",
                "topK": false,
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": true,
                "withFunctionTools": false
              },
              "tools": {
                "browserSearch": false,
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": {
                  "condition": "Disabled when JSON schema output is combined with function tools."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for supported models.",
                "support": "unknown"
              },
              "reasoningFormat": {
                "description": "How to expose reasoning in the response.",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response with structuredOutputs enabled."
                }
              },
              "structuredOutputs": {
                "description": "Use JSON schema response formatting.",
                "support": true
              },
              "user": {
                "description": "End-user identifier for monitoring and abuse detection.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "moonshotai/kimi-k2-instruct-0905"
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
                "always": true,
                "disable": false,
                "efforts": [
                  "low",
                  "medium",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": "unknown",
                "topK": false,
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": "unknown",
                "withFunctionTools": false
              },
              "tools": {
                "browserSearch": true,
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": {
                  "condition": "Disabled when JSON schema output is combined with function tools."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for supported models.",
                "support": true
              },
              "reasoningFormat": {
                "description": "How to expose reasoning in the response.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response with structuredOutputs enabled."
                }
              },
              "structuredOutputs": {
                "description": "Use JSON schema response formatting.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for monitoring and abuse detection.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "openai/gpt-oss-120b",
          "openai/gpt-oss-20b"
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
                "always": false,
                "disable": true,
                "efforts": [
                  "none",
                  "default"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": "unknown",
                "topK": false,
                "topP": "unknown"
              },
              "structuredOutput": {
                "jsonSchema": "unknown",
                "withFunctionTools": false
              },
              "tools": {
                "browserSearch": false,
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "parallelToolCalls": {
                "description": "Allow parallel function calls.",
                "support": {
                  "condition": "Disabled when JSON schema output is combined with function tools."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for supported models.",
                "support": true
              },
              "reasoningFormat": {
                "description": "How to expose reasoning in the response.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": {
                  "condition": "Requires a JSON schema response with structuredOutputs enabled."
                }
              },
              "structuredOutputs": {
                "description": "Use JSON schema response formatting.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for monitoring and abuse detection.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "qwen/qwen3.6-27b"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": {
                "condition": "Returned when responseFormat is 'verbose_json'."
              },
              "language": {
                "condition": "Returned when responseFormat is 'verbose_json'."
              },
              "segments": {
                "condition": "Returned when responseFormat is 'verbose_json'."
              },
              "streaming": false,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "language": {
                "description": "Input audio language in ISO-639-1 format.",
                "support": true
              },
              "prompt": {
                "description": "Text to guide the transcription.",
                "support": true
              },
              "responseFormat": {
                "description": "Transcription response format.",
                "support": true
              },
              "temperature": {
                "description": "Sampling temperature, between zero and one.",
                "support": true
              },
              "timestampGranularities": {
                "description": "Segment or word timestamp granularities.",
                "support": {
                  "condition": "Requires responseFormat: 'verbose_json'."
                }
              }
            }
          }
        },
        "modelIDs": [
          "whisper-large-v3",
          "whisper-large-v3-turbo"
        ]
      }
    ]
    """#
)
