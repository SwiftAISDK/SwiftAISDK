import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func openaiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/openai@4.0.144 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "openai",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": true,
              "inputs": {
                "audio": true,
                "image": true,
                "video": true
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "async": true,
                "streaming": true,
                "usage": true,
                "videoRead": true,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": false
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": true
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": false
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": true
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-6.3-astra"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": true,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "async": true,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": false
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": true
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": false
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": true
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-6.2-astra",
          "gpt-6.2-sol"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": true,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": true,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": false
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": true
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": false
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": true
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-6-astra",
          "gpt-6.1-sol"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": true,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": true,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": true
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": false
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": true
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-6.1-terra",
          "gpt-6-sol"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "decision": {
            "capabilities": {
              "inputs": {
                "image": true
              },
              "maxOutputTokens": false,
              "questionTypes": {
                "boolean": true,
                "box": false,
                "choice": true,
                "score": true
              },
              "reasoning": false
            },
            "operation": "decision"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": true,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": false
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": true,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": true
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": false
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": true
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-6-luna"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": true,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": true,
                "options": true,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs requires reasoning effort none."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": true
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": {
                  "condition": "Only 24h retention."
                }
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": true
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.6",
          "gpt-5.6-luna",
          "gpt-5.6-sol",
          "gpt-5.6-terra"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs requires reasoning effort none."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": {
                  "condition": "Only 24h retention."
                }
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": {
                  "condition": "Only standard mode."
                }
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.5"
        ]
      },
      {
        "endpoints": {
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs is not supported."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": false
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": {
                  "condition": "Only pro mode."
                }
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "flex and ultrafast are not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.4-pro"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs requires reasoning effort none."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": {
                  "condition": "Only standard mode."
                }
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.4",
          "gpt-5.4-mini",
          "gpt-5.4-nano"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "medium"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": true
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "medium"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Not supported by Chat Completions while reasoning; Responses support is model-dependent."
                },
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Not supported by Chat Completions while reasoning; Responses support is model-dependent."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.3-chat-latest",
          "gpt-5.2-chat-latest",
          "gpt-5.1-chat-latest"
        ]
      },
      {
        "endpoints": {
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs is not supported."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": false
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": {
                  "condition": "Only auto and current_turn."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": {
                  "condition": "Only pro mode."
                }
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.2-pro"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": true
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs requires reasoning effort none."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": {
                  "condition": "Only auto and current_turn."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": {
                  "condition": "Only standard mode."
                }
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.2"
        ]
      },
      {
        "endpoints": {
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Chat Completions requires reasoning effort none; Responses support is model-dependent."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Chat Completions requires reasoning effort none; Responses support is model-dependent."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.1-codex-mini",
          "gpt-5.1-codex"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": true
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Only when reasoning effort is none."
                },
                "temperature": {
                  "condition": "Only when reasoning effort is none."
                },
                "topP": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs requires reasoning effort none."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Only when reasoning effort is none."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": {
                  "condition": "Only auto and current_turn."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": {
                  "condition": "Only standard mode."
                }
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5.1"
        ]
      },
      {
        "endpoints": {
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs is not supported."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": false
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "flex is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5-pro"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "minimal",
                  "low",
                  "medium",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": true
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "minimal",
                  "low",
                  "medium",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": {
                  "condition": "message.output_text.logprobs is not supported."
                }
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": false
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": {
                  "condition": "Only auto and current_turn."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": {
                  "condition": "Only standard mode."
                }
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5",
          "gpt-5-mini",
          "gpt-5-nano"
        ]
      },
      {
        "endpoints": {
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": {
                  "condition": "Not supported by Chat Completions while reasoning; Responses support is model-dependent."
                },
                "temperature": false,
                "topP": false
              },
              "serviceTiers": {
                "flex": true,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": {
                  "condition": "Not supported by Chat Completions while reasoning; Responses support is model-dependent."
                }
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": true
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5-codex"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": false,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "support": false
              },
              "sampling": {
                "logprobs": true,
                "temperature": true,
                "topP": true
              },
              "serviceTiers": {
                "flex": false,
                "priority": false
              },
              "tools": {
                "streaming": false,
                "usage": false,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": false,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "support": false
              },
              "sampling": {
                "logprobs": true,
                "temperature": true,
                "topP": true
              },
              "serviceTiers": {
                "flex": false,
                "priority": false
              },
              "tools": {
                "async": false,
                "streaming": false,
                "usage": false,
                "videoRead": false,
                "withReasoning": false
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": false
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": true
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": false
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": false
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": false
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": false
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": false
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": true
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-5-chat-latest"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "support": false
              },
              "sampling": {
                "logprobs": true,
                "temperature": true,
                "topP": true
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "support": false
              },
              "sampling": {
                "logprobs": true,
                "temperature": true,
                "topP": true
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": false
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": true
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": false
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": false
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": false
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": {
                  "condition": "ultrafast is not supported."
                }
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": {
                  "condition": "Only medium verbosity."
                }
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-4.1",
          "gpt-4.1-mini",
          "gpt-4o",
          "gpt-4o-mini"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "support": false
              },
              "sampling": {
                "logprobs": true,
                "temperature": true,
                "topP": true
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "streaming": true,
                "usage": true,
                "withReasoning": false
              }
            },
            "operation": "language"
          },
          "responses": {
            "capabilities": {
              "configurationUpdates": false,
              "inputs": {
                "audio": false,
                "image": true,
                "video": false
              },
              "objectGeneration": true,
              "promptCache": {
                "breakpoints": false,
                "options": false,
                "retention": true
              },
              "reasoning": {
                "support": false
              },
              "sampling": {
                "logprobs": true,
                "temperature": true,
                "topP": true
              },
              "serviceTiers": {
                "flex": false,
                "priority": true
              },
              "tools": {
                "async": false,
                "streaming": true,
                "usage": true,
                "videoRead": false,
                "withReasoning": false
              }
            },
            "operation": "language",
            "providerOptions": {
              "allowedTools": {
                "description": "Restrict callable tools to a subset.",
                "support": true
              },
              "compactionTrigger": {
                "description": "Request explicit compaction.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context compaction.",
                "support": true
              },
              "conversation": {
                "description": "OpenAI Conversation ID to continue.",
                "support": true
              },
              "forceReasoning": {
                "description": "Treat the model as a reasoning model.",
                "support": true
              },
              "include": {
                "description": "Extra fields to include in the response.",
                "support": true
              },
              "includeWebSearchSources": {
                "description": "Include web search action sources.",
                "support": true
              },
              "instructions": {
                "description": "Instructions for the model.",
                "support": true
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": true
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the generation.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Whether to use parallel tool calls.",
                "support": true
              },
              "passThroughUnsupportedFiles": {
                "description": "Send non-image file types as generic input files.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache key for prompt caching.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Prompt cache mode, TTL, prewarm, and diagnostics.",
                "support": false
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningContext": {
                "description": "Which reasoning items can be used.",
                "support": false
              },
              "reasoningEffort": {
                "description": "Reasoning effort.",
                "support": false
              },
              "reasoningEffortUpdate": {
                "description": "Reasoning effort update from this response onward.",
                "support": false
              },
              "reasoningMode": {
                "description": "Standard or pro reasoning mode.",
                "support": false
              },
              "reasoningSummary": {
                "description": "Reasoning summary output.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "Identifier for safety monitoring.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "store": {
                "description": "Whether to store the generation.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "System message role override.",
                "support": true
              },
              "textFormat": {
                "description": "Stable request-level text format.",
                "support": true
              },
              "textVerbosity": {
                "description": "Verbosity of text responses.",
                "support": {
                  "condition": "Only medium verbosity."
                }
              },
              "truncation": {
                "description": "Output truncation behavior.",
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
          "gpt-4.1-nano"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": true,
              "defaultDimensions": 3072
            },
            "operation": "embedding"
          }
        },
        "modelIDs": [
          "text-embedding-3-large"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": true,
              "defaultDimensions": 1536
            },
            "operation": "embedding"
          }
        },
        "modelIDs": [
          "text-embedding-3-small"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": false,
              "defaultDimensions": 1536
            },
            "operation": "embedding"
          }
        },
        "modelIDs": [
          "text-embedding-ada-002"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "complexity": true,
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 10,
              "outputFormats": [
                "png",
                "jpeg",
                "webp",
                "gif",
                "svg"
              ],
              "sizes": {
                "description": "Standard presets and custom dimensions"
              }
            },
            "operation": "image"
          }
        },
        "modelIDs": [
          "gpt-image-2.6-flare",
          "gpt-image-2.6-sunburst"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "complexity": false,
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 10,
              "outputFormats": [
                "png",
                "jpeg",
                "webp"
              ],
              "sizes": {
                "description": "Standard presets and custom dimensions"
              }
            },
            "operation": "image"
          }
        },
        "modelIDs": [
          "gpt-image-2.5-flare",
          "gpt-image-2.5-sunburst",
          "gpt-image-2",
          "gpt-image-2.5-flare-2026-09-08",
          "gpt-image-2.5-sunburst-2026-09-08"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "complexity": false,
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 10,
              "outputFormats": [
                "png",
                "jpeg",
                "webp"
              ],
              "sizes": [
                "1024x1024",
                "1536x1024",
                "1024x1536"
              ]
            },
            "operation": "image"
          }
        },
        "modelIDs": [
          "gpt-image-1.5",
          "gpt-image-1-mini",
          "gpt-image-1"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "complexity": false,
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "outputFormats": [
                "png"
              ],
              "sizes": [
                "1024x1024",
                "1792x1024",
                "1024x1792"
              ]
            },
            "operation": "image"
          }
        },
        "modelIDs": [
          "dall-e-3"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "complexity": false,
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 10,
              "outputFormats": [
                "png"
              ],
              "sizes": [
                "256x256",
                "512x512",
                "1024x1024"
              ]
            },
            "operation": "image"
          }
        },
        "modelIDs": [
          "dall-e-2"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": true,
              "segments": true,
              "streaming": true,
              "streamingDelay": false,
              "streamingKeywords": false,
              "streamingPrompt": true,
              "transcription": true
            },
            "operation": "transcription"
          }
        },
        "modelIDs": [
          "whisper-1"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": false,
              "language": false,
              "segments": false,
              "streaming": true,
              "streamingDelay": false,
              "streamingKeywords": false,
              "streamingPrompt": true,
              "transcription": true
            },
            "operation": "transcription"
          }
        },
        "modelIDs": [
          "gpt-4o-mini-transcribe",
          "gpt-4o-transcribe"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": false,
              "segments": true,
              "streaming": false,
              "streamingDelay": false,
              "streamingKeywords": false,
              "streamingPrompt": false,
              "transcription": true
            },
            "operation": "transcription"
          }
        },
        "modelIDs": [
          "gpt-4o-transcribe-diarize"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": true,
              "segments": false,
              "streaming": true,
              "streamingDelay": false,
              "streamingKeywords": true,
              "streamingPrompt": true,
              "transcription": true
            },
            "operation": "transcription"
          }
        },
        "modelIDs": [
          "gpt-transcribe"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": false,
              "language": false,
              "segments": false,
              "streaming": true,
              "streamingDelay": true,
              "streamingKeywords": true,
              "streamingPrompt": true,
              "transcription": false
            },
            "operation": "transcription"
          }
        },
        "modelIDs": [
          "gpt-live-transcribe"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": false,
              "language": false,
              "segments": false,
              "streaming": true,
              "streamingDelay": true,
              "streamingKeywords": false,
              "streamingPrompt": false,
              "transcription": false
            },
            "operation": "transcription"
          }
        },
        "modelIDs": [
          "gpt-realtime-whisper"
        ]
      },
      {
        "endpoints": {
          "speechTranslation": {
            "capabilities": {
              "sourceTranscript": true,
              "translatedAudio": true,
              "translatedText": true
            },
            "operation": "speechTranslation"
          }
        },
        "modelIDs": [
          "gpt-realtime-translate"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false
            },
            "operation": "speech"
          }
        },
        "modelIDs": [
          "tts-1",
          "tts-1-hd"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": true
            },
            "operation": "speech"
          }
        },
        "modelIDs": [
          "gpt-4o-mini-tts"
        ]
      },
      {
        "endpoints": {
          "live": {
            "capabilities": {
              "connections": [
                "server-websocket",
                "webrtc"
              ],
              "conversation": "continuous",
              "transports": [
                "websocket",
                "webrtc"
              ]
            },
            "operation": "realtime"
          }
        },
        "modelIDs": [
          "gpt-live-1",
          "gpt-live-1.1",
          "gpt-live-1.2"
        ]
      },
      {
        "endpoints": {
          "realtime": {
            "capabilities": {
              "connections": [
                "client-secret-websocket",
                "server-websocket"
              ],
              "conversation": "turn-based",
              "transports": [
                "websocket"
              ]
            },
            "operation": "realtime"
          }
        },
        "modelIDs": [
          "gpt-realtime"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "complexity": false,
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 10,
              "outputFormats": [
                "png",
                "jpeg",
                "webp"
              ],
              "sizes": {
                "description": "Unknown"
              }
            },
            "operation": "image"
          }
        },
        "modelIDs": [
          "chatgpt-image-latest"
        ]
      }
    ]
    """#
)
