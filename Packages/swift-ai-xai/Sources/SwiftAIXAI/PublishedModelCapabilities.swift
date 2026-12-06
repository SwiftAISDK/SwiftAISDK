import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func xaiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/xai@5.0.57 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "xai",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false,
              "language": true,
              "outputFormats": [
                "mp3",
                "wav",
                "pcm",
                "mulaw",
                "alaw"
              ],
              "speed": true
            },
            "operation": "speech",
            "providerOptions": {
              "bitRate": {
                "description": "MP3 output bit rate.",
                "support": {
                  "condition": "Only supported for MP3 output."
                }
              },
              "optimizeStreamingLatency": {
                "description": "Trade quality for lower latency.",
                "support": true
              },
              "replace": {
                "description": "Spoken substitutions and pronunciation hints.",
                "support": true
              },
              "sampleRate": {
                "description": "Output audio sample rate.",
                "support": true
              },
              "textNormalization": {
                "description": "Normalize written text before synthesis.",
                "support": true
              },
              "withTimestamps": {
                "description": "Return character timings and audio duration.",
                "support": true
              }
            }
          },
          "transcription": {
            "capabilities": {
              "diarization": true,
              "duration": true,
              "language": true,
              "multichannel": true,
              "segments": {
                "condition": "Word-level timings only; separate caption segments are not supported."
              },
              "streaming": true,
              "transcription": true,
              "wordTimestamps": true
            },
            "operation": "transcription",
            "providerOptions": {
              "audioFormat": {
                "description": "Encoding of raw input audio.",
                "support": {
                  "condition": "Opus encoding is supported for streaming requests only."
                }
              },
              "channels": {
                "description": "Number of interleaved input audio channels.",
                "support": true
              },
              "diarize": {
                "description": "Enable speaker diarization.",
                "support": true
              },
              "fillerWords": {
                "description": "Include filler words in the transcript.",
                "support": true
              },
              "format": {
                "description": "Enable inverse text normalization.",
                "support": {
                  "condition": "Requires language and a request/response transcription request."
                }
              },
              "keyterm": {
                "description": "Terms to bias transcription toward.",
                "support": true
              },
              "language": {
                "description": "Language for inverse text normalization.",
                "support": true
              },
              "multichannel": {
                "description": "Transcribe each audio channel separately.",
                "support": true
              },
              "sampleRate": {
                "description": "Input audio sample rate.",
                "support": true
              },
              "streaming": {
                "description": "WebSocket streaming transcription settings.",
                "support": {
                  "condition": "Only supported for streaming transcription."
                }
              },
              "vadThreshold": {
                "description": "Voice activity detection threshold.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          ""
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
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "portableEfforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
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
              "include": {
                "description": "Additional output data to return.",
                "support": {
                  "condition": "Encrypted reasoning requires reasoning to be enabled; tool output data requires the corresponding tool."
                }
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": "unknown"
              },
              "maxTurns": {
                "description": "Maximum number of agentic tool-calling turns.",
                "support": true
              },
              "minP": {
                "description": "Minimum probability sampling threshold.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow parallel tool calls.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache affinity key for shared prompt prefixes.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable models.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Deprecated summary level; xAI ignores this setting.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "End-user identifier for policy violations.",
                "support": true
              },
              "serviceTier": {
                "description": "Default or priority processing tier.",
                "support": true
              },
              "store": {
                "description": "Store the input and response for later retrieval.",
                "support": true
              },
              "topLogprobs": {
                "description": "Number of token log probabilities to return.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for abuse monitoring.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-3",
          "grok-3-mini",
          "grok-4",
          "grok-4-1-fast-reasoning",
          "grok-4-fast-reasoning"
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
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high"
                ],
                "portableEfforts": [
                  "none",
                  "low",
                  "medium",
                  "high"
                ],
                "support": true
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
              "include": {
                "description": "Additional output data to return.",
                "support": {
                  "condition": "Encrypted reasoning requires reasoning to be enabled; tool output data requires the corresponding tool."
                }
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": "unknown"
              },
              "maxTurns": {
                "description": "Maximum number of agentic tool-calling turns.",
                "support": true
              },
              "minP": {
                "description": "Minimum probability sampling threshold.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow parallel tool calls.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache affinity key for shared prompt prefixes.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable models.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Deprecated summary level; xAI ignores this setting.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "End-user identifier for policy violations.",
                "support": true
              },
              "serviceTier": {
                "description": "Default or priority processing tier.",
                "support": true
              },
              "store": {
                "description": "Store the input and response for later retrieval.",
                "support": true
              },
              "topLogprobs": {
                "description": "Number of token log probabilities to return.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for abuse monitoring.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-4-1",
          "grok-code-fast-1"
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
                "efforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "portableEfforts": [
                  "none",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": {
                  "condition": "Requires an explicit low, medium, high, or xhigh reasoning effort; disabled by default."
                }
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
              "include": {
                "description": "Additional output data to return.",
                "support": {
                  "condition": "Encrypted reasoning requires reasoning to be enabled; tool output data requires the corresponding tool."
                }
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": "unknown"
              },
              "maxTurns": {
                "description": "Maximum number of agentic tool-calling turns.",
                "support": true
              },
              "minP": {
                "description": "Minimum probability sampling threshold.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow parallel tool calls.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache affinity key for shared prompt prefixes.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable models.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Deprecated summary level; xAI ignores this setting.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "End-user identifier for policy violations.",
                "support": true
              },
              "serviceTier": {
                "description": "Default or priority processing tier.",
                "support": true
              },
              "store": {
                "description": "Store the input and response for later retrieval.",
                "support": true
              },
              "topLogprobs": {
                "description": "Number of token log probabilities to return.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for abuse monitoring.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-4-1-fast-non-reasoning",
          "grok-4-fast-non-reasoning"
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
                "portableEfforts": [],
                "support": false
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
              "include": {
                "description": "Additional output data to return.",
                "support": {
                  "condition": "Tool output data requires the corresponding tool; encrypted reasoning is unavailable."
                }
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": "unknown"
              },
              "maxTurns": {
                "description": "Maximum number of agentic tool-calling turns.",
                "support": true
              },
              "minP": {
                "description": "Minimum probability sampling threshold.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow parallel tool calls.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache affinity key for shared prompt prefixes.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable models.",
                "support": false
              },
              "reasoningSummary": {
                "description": "Deprecated summary level; xAI ignores this setting.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "End-user identifier for policy violations.",
                "support": true
              },
              "serviceTier": {
                "description": "Default or priority processing tier.",
                "support": true
              },
              "store": {
                "description": "Store the input and response for later retrieval.",
                "support": true
              },
              "topLogprobs": {
                "description": "Number of token log probabilities to return.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for abuse monitoring.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-4.20-non-reasoning"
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
                "portableEfforts": [],
                "support": true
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
              "include": {
                "description": "Additional output data to return.",
                "support": {
                  "condition": "Encrypted reasoning requires reasoning to be enabled; tool output data requires the corresponding tool."
                }
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": "unknown"
              },
              "maxTurns": {
                "description": "Maximum number of agentic tool-calling turns.",
                "support": true
              },
              "minP": {
                "description": "Minimum probability sampling threshold.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow parallel tool calls.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache affinity key for shared prompt prefixes.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable models.",
                "support": false
              },
              "reasoningSummary": {
                "description": "Deprecated summary level; xAI ignores this setting.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "End-user identifier for policy violations.",
                "support": true
              },
              "serviceTier": {
                "description": "Default or priority processing tier.",
                "support": true
              },
              "store": {
                "description": "Store the input and response for later retrieval.",
                "support": true
              },
              "topLogprobs": {
                "description": "Number of token log probabilities to return.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for abuse monitoring.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-4.20-reasoning"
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
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "portableEfforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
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
              "include": {
                "description": "Additional output data to return.",
                "support": {
                  "condition": "Encrypted reasoning requires reasoning to be enabled; tool output data requires the corresponding tool."
                }
              },
              "logprobs": {
                "description": "Return token log probabilities.",
                "support": "unknown"
              },
              "maxTurns": {
                "description": "Maximum number of agentic tool-calling turns.",
                "support": true
              },
              "minP": {
                "description": "Minimum probability sampling threshold.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow parallel tool calls.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Cache affinity key for shared prompt prefixes.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable models.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Deprecated summary level; xAI ignores this setting.",
                "support": false
              },
              "safetyIdentifier": {
                "description": "End-user identifier for policy violations.",
                "support": true
              },
              "serviceTier": {
                "description": "Default or priority processing tier.",
                "support": true
              },
              "store": {
                "description": "Store the input and response for later retrieval.",
                "support": true
              },
              "topLogprobs": {
                "description": "Number of token log probabilities to return.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier for abuse monitoring.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-4.5",
          "grok-4.6",
          "grok-4.7"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "aspectRatios": [
                "1:1",
                "16:9",
                "9:16",
                "4:3",
                "3:4",
                "3:2",
                "2:3",
                "2:1",
                "1:2",
                "19.5:9",
                "9:19.5",
                "20:9",
                "9:20",
                "21:9",
                "5:2",
                "auto"
              ],
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 3,
              "resolutions": [
                "1k",
                "2k"
              ],
              "sizes": {
                "description": "Use aspectRatio and providerOptions.xai.resolution instead of size."
              }
            },
            "operation": "image",
            "providerOptions": {
              "aspect_ratio": {
                "description": "Output aspect ratio, unless aspectRatio is provided.",
                "support": true
              },
              "output_format": {
                "description": "Output image encoding.",
                "support": {
                  "condition": "jpeg output is verified at the default resolution; requesting png there still returns JPEG."
                }
              },
              "quality": {
                "description": "Output image quality.",
                "support": {
                  "condition": "Accepts low, medium, and high; auto is rejected. Quality differences were not verified."
                }
              },
              "resolution": {
                "description": "Output image resolution.",
                "support": true
              },
              "responseFormat": {
                "description": "Format in which xAI returns the generated images.",
                "support": true
              },
              "storageOptions": {
                "description": "Store the generated images in the xAI Files API.",
                "support": true
              },
              "sync_mode": {
                "description": "Wait for image generation to complete.",
                "support": true
              },
              "user": {
                "description": "End-user identifier.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-imagine-image"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "aspectRatios": [
                "1:1",
                "16:9",
                "9:16",
                "4:3",
                "3:4",
                "3:2",
                "2:3",
                "2:1",
                "1:2",
                "19.5:9",
                "9:19.5",
                "20:9",
                "9:20",
                "21:9",
                "5:2",
                "auto"
              ],
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 3,
              "resolutions": [
                "1k",
                "1.5k",
                "2k"
              ],
              "sizes": {
                "description": "Use aspectRatio and providerOptions.xai.resolution instead of size."
              }
            },
            "operation": "image",
            "providerOptions": {
              "aspect_ratio": {
                "description": "Output aspect ratio, unless aspectRatio is provided.",
                "support": true
              },
              "output_format": {
                "description": "Output image encoding.",
                "support": {
                  "condition": "jpeg output is verified at the default resolution; requesting png there still returns JPEG."
                }
              },
              "quality": {
                "description": "Output image quality.",
                "support": {
                  "condition": "Accepts low, medium, and auto; high is rejected. Quality differences were not verified."
                }
              },
              "resolution": {
                "description": "Output image resolution.",
                "support": true
              },
              "responseFormat": {
                "description": "Format in which xAI returns the generated images.",
                "support": true
              },
              "storageOptions": {
                "description": "Store the generated images in the xAI Files API.",
                "support": true
              },
              "sync_mode": {
                "description": "Wait for image generation to complete.",
                "support": true
              },
              "user": {
                "description": "End-user identifier.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-imagine-image-2.0"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "aspectRatios": [
                "1:1",
                "16:9",
                "9:16",
                "4:3",
                "3:4",
                "3:2",
                "2:3",
                "2:1",
                "1:2",
                "19.5:9",
                "9:19.5",
                "20:9",
                "9:20",
                "21:9",
                "5:2",
                "auto"
              ],
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 3,
              "resolutions": [
                "1k",
                "1.5k",
                "2k"
              ],
              "sizes": {
                "description": "Use aspectRatio and providerOptions.xai.resolution instead of size."
              }
            },
            "operation": "image",
            "providerOptions": {
              "aspect_ratio": {
                "description": "Output aspect ratio, unless aspectRatio is provided.",
                "support": true
              },
              "output_format": {
                "description": "Output image encoding.",
                "support": {
                  "condition": "jpeg output is verified at the default resolution; requesting png there still returns JPEG."
                }
              },
              "quality": {
                "description": "Output image quality.",
                "support": {
                  "condition": "Accepts low, medium, and high; auto is rejected. Quality differences were not verified."
                }
              },
              "resolution": {
                "description": "Output image resolution.",
                "support": true
              },
              "responseFormat": {
                "description": "Format in which xAI returns the generated images.",
                "support": true
              },
              "storageOptions": {
                "description": "Store the generated images in the xAI Files API.",
                "support": true
              },
              "sync_mode": {
                "description": "Wait for image generation to complete.",
                "support": true
              },
              "user": {
                "description": "End-user identifier.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-imagine-image-pro"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {},
            "operation": "video"
          }
        },
        "modelIDs": [
          "grok-imagine-video",
          "grok-imagine-video-1.5"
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
          "grok-voice-latest"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "diarization": true,
              "duration": true,
              "language": true,
              "multichannel": true,
              "segments": {
                "condition": "Word-level timings only; separate caption segments are not supported."
              },
              "streaming": true,
              "transcription": true,
              "wordTimestamps": true
            },
            "operation": "transcription",
            "providerOptions": {
              "audioFormat": {
                "description": "Encoding of raw input audio.",
                "support": {
                  "condition": "Opus encoding is supported for streaming requests only."
                }
              },
              "channels": {
                "description": "Number of interleaved input audio channels.",
                "support": true
              },
              "diarize": {
                "description": "Enable speaker diarization.",
                "support": true
              },
              "fillerWords": {
                "description": "Include filler words in the transcript.",
                "support": true
              },
              "format": {
                "description": "Enable inverse text normalization.",
                "support": {
                  "condition": "Requires language and a request/response transcription request."
                }
              },
              "keyterm": {
                "description": "Terms to bias transcription toward.",
                "support": true
              },
              "language": {
                "description": "Language for inverse text normalization.",
                "support": true
              },
              "multichannel": {
                "description": "Transcribe each audio channel separately.",
                "support": true
              },
              "sampleRate": {
                "description": "Input audio sample rate.",
                "support": true
              },
              "streaming": {
                "description": "WebSocket streaming transcription settings.",
                "support": {
                  "condition": "Only supported for streaming transcription."
                }
              },
              "vadThreshold": {
                "description": "Voice activity detection threshold.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "grok-voice-transcribe-2.0"
        ]
      }
    ]
    """#
)
