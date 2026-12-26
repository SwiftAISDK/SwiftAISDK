import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func mistralModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/mistral@4.0.107 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "mistral",
    groupsJSON: #"""
    [
      {
        "availability": {
          "reason": "The audit returned Invalid model on Chat and model currently not in use on Conversations. Historical capabilities are retained for compatibility.",
          "status": "deprecated"
        },
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "documentImageLimit": {
                "description": "Maximum document images. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "documentPageLimit": {
                "description": "Maximum document pages. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "promptCacheKey": {
                "description": "Cache affinity key. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable reasoning models.",
                "support": true
              },
              "safePrompt": {
                "description": "Inject a safety prompt. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "strictJsonSchema": {
                "description": "Whether to use strict JSON schema validation.",
                "support": true
              },
              "structuredOutputs": {
                "description": "Whether to send a JSON response schema.",
                "support": true
              }
            }
          },
          "conversation": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language"
          }
        },
        "modelIDs": [
          "labs-leanstral-1-5"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "documentImageLimit": {
                "description": "Maximum document images. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "documentPageLimit": {
                "description": "Maximum document pages. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "promptCacheKey": {
                "description": "Cache affinity key. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable reasoning models.",
                "support": true
              },
              "safePrompt": {
                "description": "Inject a safety prompt. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "strictJsonSchema": {
                "description": "Whether to use strict JSON schema validation.",
                "support": true
              },
              "structuredOutputs": {
                "description": "Whether to send a JSON response schema.",
                "support": true
              }
            }
          },
          "conversation": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language"
          }
        },
        "modelIDs": [
          "magistral-medium-latest",
          "mistral-medium-latest"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": {
                  "condition": "Image requests were accepted, but visual recognition was not verified by the audit."
                }
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "documentImageLimit": {
                "description": "Maximum document images. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "documentPageLimit": {
                "description": "Maximum document pages. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "promptCacheKey": {
                "description": "Cache affinity key. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable reasoning models.",
                "support": true
              },
              "safePrompt": {
                "description": "Inject a safety prompt. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "strictJsonSchema": {
                "description": "Whether to use strict JSON schema validation.",
                "support": true
              },
              "structuredOutputs": {
                "description": "Whether to send a JSON response schema.",
                "support": true
              }
            }
          },
          "conversation": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": {
                  "condition": "Image requests were accepted, but visual recognition was not verified by the audit."
                }
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language"
          }
        },
        "modelIDs": [
          "magistral-small-latest",
          "mistral-small-latest"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [],
                "support": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "documentImageLimit": {
                "description": "Maximum document images. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "documentPageLimit": {
                "description": "Maximum document pages. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "promptCacheKey": {
                "description": "Cache affinity key. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable reasoning models.",
                "support": false
              },
              "safePrompt": {
                "description": "Inject a safety prompt. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "strictJsonSchema": {
                "description": "Whether to use strict JSON schema validation.",
                "support": true
              },
              "structuredOutputs": {
                "description": "Whether to send a JSON response schema.",
                "support": true
              }
            }
          },
          "conversation": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [],
                "support": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language"
          }
        },
        "modelIDs": [
          "ministral-14b-latest",
          "ministral-8b-latest",
          "mistral-large-latest"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "low",
                  "high",
                  "max"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "documentImageLimit": {
                "description": "Maximum document images. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "documentPageLimit": {
                "description": "Maximum document pages. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "promptCacheKey": {
                "description": "Cache affinity key. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable reasoning models.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "safePrompt": {
                "description": "Inject a safety prompt. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "strictJsonSchema": {
                "description": "Whether to use strict JSON schema validation.",
                "support": true
              },
              "structuredOutputs": {
                "description": "Whether to send a JSON response schema.",
                "support": true
              }
            }
          },
          "conversation": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [],
                "support": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language"
          }
        },
        "modelIDs": [
          "mistral-5-flash",
          "mistral-5-nano"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [],
                "support": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "documentImageLimit": {
                "description": "Maximum document images. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "documentPageLimit": {
                "description": "Maximum document pages. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "promptCacheKey": {
                "description": "Cache affinity key. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable reasoning models.",
                "support": false
              },
              "safePrompt": {
                "description": "Inject a safety prompt. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "strictJsonSchema": {
                "description": "Whether to use strict JSON schema validation.",
                "support": true
              },
              "structuredOutputs": {
                "description": "Whether to send a JSON response schema.",
                "support": true
              }
            }
          },
          "conversation": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [],
                "support": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language"
          }
        },
        "modelIDs": [
          "voxtral-small-latest"
        ]
      },
      {
        "availability": {
          "reason": "The audit returned Invalid model on Chat and model currently not in use on Conversations. Historical capabilities are retained for compatibility.",
          "status": "deprecated"
        },
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "documentImageLimit": {
                "description": "Maximum document images. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "documentPageLimit": {
                "description": "Maximum document pages. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "parallelToolCalls": {
                "description": "Allow parallel function calls. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "promptCacheKey": {
                "description": "Cache affinity key. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort for configurable reasoning models.",
                "support": true
              },
              "safePrompt": {
                "description": "Inject a safety prompt. Chat API only.",
                "support": {
                  "condition": "Only supported on the Chat API."
                }
              },
              "strictJsonSchema": {
                "description": "Whether to use strict JSON schema validation.",
                "support": true
              },
              "structuredOutputs": {
                "description": "Whether to send a JSON response schema.",
                "support": true
              }
            }
          },
          "conversation": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": false
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "high"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                },
                "topP": {
                  "condition": "The API accepts this setting; its effect on sampling was not independently verified."
                }
              },
              "tools": {
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language"
          }
        },
        "modelIDs": [
          "zai-glm-5-2"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "transcription": {
            "capabilities": {
              "contextBias": true,
              "diarization": true,
              "duration": true,
              "language": true,
              "languageWithTimestamps": true,
              "segments": true,
              "streaming": false,
              "timestampGranularities": [
                "segment"
              ],
              "timestamps": true,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "contextBias": {
                "description": "Vocabulary and context to guide transcription.",
                "support": true
              },
              "diarize": {
                "description": "Identify speakers in the transcription.",
                "support": true
              },
              "language": {
                "description": "Language of the audio.",
                "support": true
              },
              "returnLanguage": {
                "description": "Return the detected language.",
                "support": {
                  "condition": "Only supported when language is not pinned."
                }
              },
              "speakerReferences": {
                "description": "Named audio clips for known speakers. Realtime only.",
                "support": false
              },
              "targetStreamingDelayMs": {
                "description": "Target transcription delay in milliseconds. Realtime only.",
                "support": false
              },
              "temperature": {
                "description": "Sampling temperature.",
                "support": true
              },
              "timestampGranularities": {
                "description": "Timestamp granularities to return.",
                "support": {
                  "condition": "Supported granularities: segment."
                }
              },
              "turnDetection": {
                "description": "Turn detection settings. Realtime only.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "voxtral-mini-transcribe-3-0",
          "voxtral-small-transcribe-3-0"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "transcription": {
            "capabilities": {
              "contextBias": {
                "condition": "Context bias entries must not contain commas or whitespace."
              },
              "diarization": true,
              "duration": true,
              "language": true,
              "languageWithTimestamps": false,
              "segments": true,
              "streaming": false,
              "timestampGranularities": [
                "segment",
                "word"
              ],
              "timestamps": true,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "contextBias": {
                "description": "Vocabulary and context to guide transcription.",
                "support": {
                  "condition": "Context bias entries must not contain commas or whitespace."
                }
              },
              "diarize": {
                "description": "Identify speakers in the transcription.",
                "support": true
              },
              "language": {
                "description": "Language of the audio.",
                "support": true
              },
              "returnLanguage": {
                "description": "Return the detected language.",
                "support": {
                  "condition": "Only supported when language is not pinned."
                }
              },
              "speakerReferences": {
                "description": "Named audio clips for known speakers. Realtime only.",
                "support": false
              },
              "targetStreamingDelayMs": {
                "description": "Target transcription delay in milliseconds. Realtime only.",
                "support": false
              },
              "temperature": {
                "description": "Sampling temperature.",
                "support": true
              },
              "timestampGranularities": {
                "description": "Timestamp granularities to return.",
                "support": {
                  "condition": "Only supported when language is not pinned."
                }
              },
              "turnDetection": {
                "description": "Turn detection settings. Realtime only.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "voxtral-mini-latest"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false,
              "nonStreaming": true,
              "outputFormats": [
                "pcm",
                "wav",
                "mp3",
                "flac",
                "opus"
              ],
              "referenceAudio": {
                "condition": "Reference audio must be at most 30 seconds long."
              },
              "savedVoices": true
            },
            "operation": "speech",
            "providerOptions": {
              "expressiveness": {
                "description": "Speech expressiveness, from 1 to 5.",
                "support": true
              },
              "phonemeHints": {
                "description": "Pronunciation hints as IPA phonemes.",
                "support": true
              },
              "refAudio": {
                "description": "Reference audio for voice cloning, overriding voice.",
                "support": {
                  "condition": "Reference audio must be at most 30 seconds long."
                }
              }
            }
          }
        },
        "modelIDs": [
          "voxtral-mini-tts-3-0"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false,
              "nonStreaming": true,
              "outputFormats": [
                "pcm",
                "wav",
                "mp3",
                "flac",
                "opus"
              ],
              "referenceAudio": true,
              "savedVoices": true
            },
            "operation": "speech",
            "providerOptions": {
              "expressiveness": {
                "description": "Speech expressiveness, from 1 to 5.",
                "support": false
              },
              "phonemeHints": {
                "description": "Pronunciation hints as IPA phonemes.",
                "support": false
              },
              "refAudio": {
                "description": "Reference audio for voice cloning, overriding voice.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "voxtral-mini-tts-2603"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": false,
              "defaultDimensions": 1024
            },
            "operation": "embedding",
            "providerOptions": {
              "metadata": {
                "description": "Metadata attached to the embedding request.",
                "support": true
              },
              "outputDimension": {
                "description": "Output embedding dimensions.",
                "support": false
              },
              "outputDtype": {
                "description": "Output embedding data type.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "mistral-embed"
        ]
      },
      {
        "availability": {
          "reason": "The model accepted requests in the 2026-12-03 audit.",
          "status": "active"
        },
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": true,
              "defaultDimensions": 1536
            },
            "operation": "embedding",
            "providerOptions": {
              "metadata": {
                "description": "Metadata attached to the embedding request.",
                "support": true
              },
              "outputDimension": {
                "description": "Output embedding dimensions.",
                "support": true
              },
              "outputDtype": {
                "description": "Output embedding data type.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "codestral-embed"
        ]
      }
    ]
    """#
)
