import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func anthropicModelCapabilities(for modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/anthropic@4.0.128 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "anthropic",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": false,
                "canDisableAboveHighEffort": false,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_20251124 or computer_toolset_20260801."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-fable-5"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": false,
                "canDisableAboveHighEffort": false,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_20251124 or computer_toolset_20260801."
                },
                "forcedChoice": false,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": {
                  "condition": "Use auto or outputFormat; jsonTool is converted to outputFormat."
                }
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-fable-5-1"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": false,
                "canDisableAboveHighEffort": false,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_toolset_20260801."
                },
                "forcedChoice": false,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": true
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": {
                  "condition": "Use auto or outputFormat; jsonTool is converted to outputFormat."
                }
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-fable-5-2",
          "claude-opus-5-5",
          "claude-opus-5-6"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": false,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": false,
                "betweenTools": false,
                "budget": true,
                "canDisable": true,
                "canDisableAboveHighEffort": true,
                "efforts": [],
                "support": true,
                "supportsXhighEffort": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "Only supported when thinking is disabled."
                },
                "topK": {
                  "condition": "Only supported when thinking is disabled."
                },
                "topP": {
                  "condition": "Only supported when thinking is disabled."
                }
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": false,
                "computerUse": {
                  "condition": "Requires computer_20250124."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": false
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": {
                  "condition": "Use clear_tool_uses_20250919; compaction edits are unsupported."
                }
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": false
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": false
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": false
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": false
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-haiku-4-5",
          "claude-sonnet-4-5"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": true,
                "canDisableAboveHighEffort": false,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_toolset_20260801."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-haiku-5-5"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": false,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": false,
                "betweenTools": false,
                "budget": true,
                "canDisable": true,
                "canDisableAboveHighEffort": true,
                "efforts": [
                  "low",
                  "medium",
                  "high"
                ],
                "support": true,
                "supportsXhighEffort": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "Only supported when thinking is disabled."
                },
                "topK": {
                  "condition": "Only supported when thinking is disabled."
                },
                "topP": {
                  "condition": "Only supported when thinking is disabled."
                }
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": false,
                "computerUse": {
                  "condition": "Requires computer_20250124 or computer_20251124."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": false
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": {
                  "condition": "Use clear_tool_uses_20250919; compaction edits are unsupported."
                }
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": false
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": false
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": false
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-opus-4-5"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": true,
                "canDisable": true,
                "canDisableAboveHighEffort": true,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "Only supported when thinking is disabled."
                },
                "topK": {
                  "condition": "Only supported when thinking is disabled."
                },
                "topP": {
                  "condition": "Only supported when thinking is disabled."
                }
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": false,
                "computerUse": {
                  "condition": "Requires computer_20251124."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": false
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": true
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": false
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-opus-4-6"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": true,
                "canDisableAboveHighEffort": true,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": false,
                "computerUse": {
                  "condition": "Requires computer_20251124."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": false
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": true
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-opus-4-7"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": true,
                "canDisableAboveHighEffort": true,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_20251124 or computer_toolset_20260801."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": true
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-opus-4-8"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": true,
                "canDisableAboveHighEffort": false,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_20251124 or computer_toolset_20260801."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": true
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-opus-5"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": true,
                "canDisable": true,
                "canDisableAboveHighEffort": true,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "Only supported when thinking is disabled."
                },
                "topK": {
                  "condition": "Only supported when thinking is disabled."
                },
                "topP": {
                  "condition": "Only supported when thinking is disabled."
                }
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": false,
                "computerUse": {
                  "condition": "Requires computer_20251124."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": false
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": false
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-sonnet-4-6"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": true,
                "canDisableAboveHighEffort": true,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_20251124 or computer_toolset_20260801."
                },
                "forcedChoice": true,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": true
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-sonnet-5"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": true,
                "budget": false,
                "canDisable": false,
                "canDisableAboveHighEffort": false,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_toolset_20260801."
                },
                "forcedChoice": false,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": {
                  "condition": "Use auto or outputFormat; jsonTool is converted to outputFormat."
                }
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-sonnet-5-5"
        ]
      },
      {
        "endpoints": {
          "messages": {
            "capabilities": {
              "compaction": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "adaptive": true,
                "betweenTools": false,
                "budget": false,
                "canDisable": false,
                "canDisableAboveHighEffort": false,
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "support": true,
                "supportsXhighEffort": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topK": false,
                "topP": false
              },
              "structuredOutput": {
                "native": true
              },
              "tools": {
                "async": true,
                "computerUse": {
                  "condition": "Requires computer_toolset_20260801."
                },
                "forcedChoice": false,
                "streaming": true,
                "toolSearch": true,
                "usage": true,
                "webSearch": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "anthropicBeta": {
                "description": "Additional beta features to enable.",
                "support": true
              },
              "cacheControl": {
                "description": "Prompt cache control settings.",
                "support": true
              },
              "compaction": {
                "description": "On-demand conversation summary.",
                "support": true
              },
              "container": {
                "description": "Container and Agent Skills configuration.",
                "support": true
              },
              "contextManagement": {
                "description": "Server-side context management.",
                "support": true
              },
              "disableParallelToolUse": {
                "description": "Use at most one tool per response.",
                "support": true
              },
              "effort": {
                "description": "Effort spent on thinking, text, and tool calls.",
                "support": true
              },
              "fallbacks": {
                "description": "Server-side fallback models.",
                "support": true
              },
              "includePings": {
                "description": "Include transient ping events in streams.",
                "support": true
              },
              "inferenceGeo": {
                "description": "Where model inference runs.",
                "support": true
              },
              "mcpServers": {
                "description": "MCP servers to use in the request.",
                "support": true
              },
              "metadata": {
                "description": "Request metadata, such as a user ID.",
                "support": true
              },
              "midConversationSystemMessages": {
                "description": "Keep later system messages in the conversation.",
                "support": true
              },
              "safeguards": {
                "description": "Server-side safeguards to run.",
                "support": true
              },
              "sendReasoning": {
                "description": "Whether to send reasoning to the model.",
                "support": true
              },
              "serviceTier": {
                "description": "Service tier for the request.",
                "support": true
              },
              "speed": {
                "description": "Fast mode for faster output token speeds.",
                "support": false
              },
              "structuredOutputMode": {
                "description": "How structured outputs are generated.",
                "support": {
                  "condition": "Use auto or outputFormat; jsonTool is converted to outputFormat."
                }
              },
              "taskBudget": {
                "description": "Advisory token budget for an agentic task.",
                "support": "unknown"
              },
              "thinking": {
                "description": "Extended thinking configuration.",
                "support": true
              },
              "thread": {
                "description": "Create or continue a short-lived message thread.",
                "support": true
              },
              "toolStreaming": {
                "description": "Fine-grained streaming of tool inputs and outputs.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "claude-sonnet-5-6"
        ]
      }
    ]
    """#
)
