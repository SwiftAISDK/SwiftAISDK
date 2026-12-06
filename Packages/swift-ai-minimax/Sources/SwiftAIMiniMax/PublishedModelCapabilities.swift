import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func minimaxModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/minimax@3.0.92 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "minimax",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "No frame images are supplied."
              },
              "duration": true,
              "fps": false,
              "generateAudio": false,
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "A first frame is also supplied."
                },
                "referenceImage": true,
                "referenceVideo": true,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aigcWatermark": {
                "description": "Whether to embed an AIGC watermark in the output. Defaults to `false`.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "Interval in milliseconds between task status polls. Default: 10000.",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to poll before timing out. Default: 600000.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio of the generated video. Overrides the top-level `aspectRatio`.",
                "support": true
              },
              "referenceAudioUrls": {
                "description": "Reference audio URLs for reference-to-video generation.",
                "support": true
              },
              "resolution": {
                "description": "Output resolution.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "MiniMax-H3"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 10,
              "sizes": {
                "description": "655,360 to 20,000,000 pixels, with aspect ratio from 1:3 to 3:1."
              }
            },
            "operation": "image",
            "providerOptions": {
              "area": {
                "description": "Output area: 1K, 2K, or 4K. Use without a pixel size.",
                "support": true
              },
              "disablePromptEnhanced": {
                "description": "Disable prompt enhancement for text-to-image requests.",
                "support": {
                  "condition": "Text-to-image requests only."
                }
              },
              "outputCompression": {
                "description": "JPEG or WebP compression quality, from 0 to 100.",
                "support": {
                  "condition": "JPEG or WebP output only."
                }
              },
              "outputFormat": {
                "description": "Output format: JPEG, PNG, or WebP.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "MiniMax-H3-Image",
          "MiniMax-H3-Image-Highspeed"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "No frame images are supplied."
              },
              "duration": true,
              "fps": false,
              "generateAudio": false,
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "A first frame is also supplied."
                },
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aigcWatermark": {
                "description": "Whether to embed an AIGC watermark in the output. Defaults to `false`.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "Interval in milliseconds between task status polls. Default: 10000.",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to poll before timing out. Default: 600000.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio of the generated video. Overrides the top-level `aspectRatio`.",
                "support": true
              },
              "referenceAudioUrls": {
                "description": "Reference audio URLs for reference-to-video generation.",
                "support": false
              },
              "resolution": {
                "description": "Output resolution.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "MiniMax-H3-Max"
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
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": true,
                "topP": true
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "effort": {
                "description": "Reasoning effort for MiniMax M3.1 and later models. Higher levels can use more reasoning tokens and increase latency. Defaults to the server's setting.",
                "support": true
              },
              "serviceTier": {
                "description": "Request admission tier (`standard` or `priority`), sent as `service_tier`. Priority admission is billed at 1.5x the standard price. Omit to use the API's default tier.",
                "support": true
              },
              "thinking": {
                "description": "thinking",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "minimax-m2",
          "minimax-m2.1",
          "minimax-m2.1-highspeed",
          "minimax-m2.5",
          "minimax-m2.5-highspeed",
          "minimax-m2.7",
          "minimax-m2.7-highspeed",
          "minimax-m3"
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
                "support": true
              },
              "sampling": {
                "logprobs": false,
                "temperature": true,
                "topP": true
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "effort": {
                "description": "Reasoning effort for MiniMax M3.1 and later models. Higher levels can use more reasoning tokens and increase latency. Defaults to the server's setting.",
                "support": true
              },
              "serviceTier": {
                "description": "Request admission tier (`standard` or `priority`), sent as `service_tier`. Priority admission is billed at 1.5x the standard price. Omit to use the API's default tier.",
                "support": true
              },
              "thinking": {
                "description": "thinking",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "minimax-m3.1-flash"
        ]
      }
    ]
    """#
)
