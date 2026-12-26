import SwiftAIProvider

public func metaModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

func metaReasoningEfforts(_ modelID: String) -> [String] {
    metaModelCapabilities(modelID)?.endpoints["responses"]?.capabilities["reasoning"]?["efforts"]?.arrayValue?.compactMap(\.stringValue)
        ?? ["minimal", "low", "medium", "high", "xhigh", "max"]
}

// Source: @ai-sdk/meta@3.0.10, meta-model-catalog.ts and getModelCapabilities.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "meta",
    groupsJSON: #"""
    [
      {
        "modelIDs": [
          "muse-wonder-1.0",
          "muse-spark-1.3",
          "muse-spark-1.3-contributor",
          "muse-ember-1.1",
          "muse-ember-1.0"
        ],
        "endpoints": {
          "responses": {
            "operation": "language",
            "capabilities": {
              "inputs": {
                "image": true,
                "audio": false
              },
              "objectGeneration": true,
              "tools": {
                "usage": true,
                "streaming": true
              },
              "reasoning": {
                "support": true,
                "efforts": [
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ]
              },
              "sampling": {
                "temperature": false,
                "topP": false,
                "logprobs": false
              }
            },
            "providerOptions": {
              "include": {
                "description": "Additional output to include, such as encrypted reasoning for stored responses.",
                "support": "unknown"
              },
              "instructions": {
                "description": "Developer-level instructions for the request.",
                "support": true
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the response.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow multiple tool calls in a single turn.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue from.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Groups similar requests to improve cache hit rates.",
                "support": true
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort. Reasoning cannot be disabled; `none` is sent as `minimal`.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary level. Defaults to `detailed`.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Stable end-user identifier for abuse detection.",
                "support": true
              },
              "store": {
                "description": "Store the response for later retrieval. Defaults to `false`.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "Role used for system messages.",
                "support": true
              }
            }
          }
        }
      },
      {
        "modelIDs": [
          "muse-spark-1.2",
          "muse-spark-1.2-contributor",
          "muse-spark-1.1"
        ],
        "endpoints": {
          "responses": {
            "operation": "language",
            "capabilities": {
              "inputs": {
                "image": true,
                "audio": false
              },
              "objectGeneration": true,
              "tools": {
                "usage": true,
                "streaming": true
              },
              "reasoning": {
                "support": true,
                "efforts": [
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ]
              },
              "sampling": {
                "temperature": false,
                "topP": false,
                "logprobs": false
              }
            },
            "providerOptions": {
              "include": {
                "description": "Additional output to include, such as encrypted reasoning for stored responses.",
                "support": "unknown"
              },
              "instructions": {
                "description": "Developer-level instructions for the request.",
                "support": true
              },
              "maxToolCalls": {
                "description": "Maximum number of built-in tool calls.",
                "support": true
              },
              "metadata": {
                "description": "Metadata to store with the response.",
                "support": true
              },
              "parallelToolCalls": {
                "description": "Allow multiple tool calls in a single turn.",
                "support": true
              },
              "previousResponseId": {
                "description": "Previous response ID to continue from.",
                "support": true
              },
              "promptCacheKey": {
                "description": "Groups similar requests to improve cache hit rates.",
                "support": true
              },
              "promptCacheRetention": {
                "description": "Prompt cache retention policy.",
                "support": true
              },
              "reasoningEffort": {
                "description": "Reasoning effort. Reasoning cannot be disabled; `none` is sent as `minimal`.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Reasoning summary level. Defaults to `detailed`.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Stable end-user identifier for abuse detection.",
                "support": true
              },
              "store": {
                "description": "Store the response for later retrieval. Defaults to `false`.",
                "support": true
              },
              "strictJsonSchema": {
                "description": "Use strict JSON schema validation.",
                "support": true
              },
              "systemMessageMode": {
                "description": "Role used for system messages.",
                "support": true
              }
            }
          }
        }
      },
      {
        "modelIDs": [
          "muse-image-1.0"
        ],
        "endpoints": {
          "image": {
            "operation": "image",
            "capabilities": {
              "sizes": {
                "description": "A `WxH` string that sets the aspect ratio. The output resolution is fixed."
              },
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 10
            },
            "providerOptions": {
              "outputFormat": {
                "description": "File type of the generated images.",
                "support": true
              },
              "reasoningStrength": {
                "description": "How much the image generator refines its output.",
                "support": true
              },
              "moderation": {
                "description": "Moderation level.",
                "support": {
                  "condition": "Only on models that enable moderation."
                }
              },
              "temperature": {
                "description": "Sampling temperature for the planning step.",
                "support": true
              },
              "user": {
                "description": "End-user identifier for abuse detection.",
                "support": true
              },
              "toolEnablement": {
                "description": "Tools the image generator may use before it renders.",
                "support": true
              }
            }
          }
        }
      },
      {
        "modelIDs": [
          "muse-video-2.0"
        ],
        "endpoints": {
          "video": {
            "operation": "video",
            "capabilities": {
              "inputs": {
                "text": true,
                "image": true,
                "firstFrame": {
                  "condition": "Sent as an ordinary reference image; steer its role in the prompt."
                },
                "lastFrame": false,
                "referenceImage": true,
                "referenceVideo": true
              },
              "generateAudio": {
                "condition": "Audio is always generated; disabling it is unsupported."
              },
              "aspectRatio": true,
              "resolution": true,
              "duration": true,
              "fps": {
                "condition": "Fixed at 24 fps."
              },
              "seed": false,
              "maxVideosPerCall": 1
            },
            "providerOptions": {
              "referenceImages": {
                "description": "Up to 20 reference images (`fileId` or `imageUrl`), named `@Image1`, `@Image2`, ... in the prompt.",
                "support": true
              },
              "referenceVideos": {
                "description": "Up to 5 reference videos (`videoUrl`, `fileId`, or `videoId`), named `@Video1`, `@Video2`, ... in the prompt.",
                "support": true
              },
              "referenceAudios": {
                "description": "Up to 5 reference voice or music clips (`audioUrl` or `fileId`), named `@Audio1`, `@Audio2`, ... in the prompt.",
                "support": true
              },
              "previousVideo": {
                "description": "A clip to continue from its final frame (`videoUrl`, `fileId`, or `videoId`).",
                "support": true
              },
              "ratio": {
                "description": "Output aspect ratio (`16:9`, `9:16`, `4:3`, `3:4`, `1:1`, or `21:9`). Overrides `aspectRatio`.",
                "support": true
              },
              "resolution": {
                "description": "Output resolution tier (`720p`). Overrides `resolution`.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Stable end-user identifier, up to 64 characters, for abuse detection.",
                "support": true
              }
            }
          }
        }
      },
      {
        "modelIDs": [
          "muse-realtime-voice-1.0"
        ],
        "endpoints": {
          "realtime": {
            "operation": "realtime",
            "capabilities": {
              "conversation": "turn-based",
              "transports": [
                "websocket"
              ],
              "connections": [
                "server-websocket"
              ]
            },
            "providerOptions": {
              "createResponse": {
                "description": "Reply as soon as a user turn ends. Set to `false` to wait for `response-create`.",
                "support": true
              },
              "delegation": {
                "description": "Who handles delegated work: `client` (your agent) or `responses` (a Muse model, with `web_search`).",
                "support": true
              },
              "delegationInstructions": {
                "description": "What the delegated backend can do.",
                "support": true
              },
              "maxOutputTokens": {
                "description": "Maximum tokens in each reply.",
                "support": true
              },
              "preseededHistory": {
                "description": "Earlier turns to start the conversation from.",
                "support": true
              },
              "safetyIdentifier": {
                "description": "Stable end-user identifier for abuse detection. Meta rejects `responses` delegation without it.",
                "support": true
              }
            }
          }
        }
      }
    ]
    """#
)
