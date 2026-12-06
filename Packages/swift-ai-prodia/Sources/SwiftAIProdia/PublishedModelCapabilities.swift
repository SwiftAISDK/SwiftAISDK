import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func prodiaModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/prodia@2.0.91 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "prodia",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Fast FLUX Schnell model for text-to-image generation",
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Output width and height in pixels, configured with size or providerOptions.prodia."
              }
            },
            "operation": "image",
            "providerOptions": {
              "height": {
                "description": "Height of the output image in pixels.",
                "support": "unknown"
              },
              "loras": {
                "description": "Augment the output with a LoRa model.",
                "support": "unknown"
              },
              "progressive": {
                "description": "When using JPEG output, return a progressive JPEG.",
                "support": "unknown"
              },
              "steps": {
                "description": "Amount of computational iterations to run. More is typically higher quality.",
                "support": "unknown"
              },
              "stylePreset": {
                "description": "Apply a visual theme to your output image.",
                "support": "unknown"
              },
              "width": {
                "description": "Width of the output image in pixels.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "inference.flux-fast.schnell.txt2img.v2"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX Schnell model for text-to-image generation",
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Output width and height in pixels, configured with size or providerOptions.prodia."
              }
            },
            "operation": "image",
            "providerOptions": {
              "height": {
                "description": "Height of the output image in pixels.",
                "support": "unknown"
              },
              "loras": {
                "description": "Augment the output with a LoRa model.",
                "support": "unknown"
              },
              "progressive": {
                "description": "When using JPEG output, return a progressive JPEG.",
                "support": "unknown"
              },
              "steps": {
                "description": "Amount of computational iterations to run. More is typically higher quality.",
                "support": "unknown"
              },
              "stylePreset": {
                "description": "Apply a visual theme to your output image.",
                "support": "unknown"
              },
              "width": {
                "description": "Width of the output image in pixels.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "inference.flux.schnell.txt2img.v2"
        ]
      },
      {
        "endpoints": {
          "language": {
            "capabilities": {
              "imageGeneration": true,
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": false,
              "reasoning": {
                "support": false
              },
              "sampling": {
                "logprobs": false,
                "temperature": false,
                "topP": false
              },
              "textGeneration": false,
              "tools": {
                "streaming": false,
                "usage": false
              }
            },
            "operation": "language",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio for the output image.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "inference.nano-banana.img2img.v2"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "duration": false,
              "fps": false,
              "generateAudio": false,
              "inputs": {
                "firstFrame": false,
                "image": true,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": {
                "condition": "Configured through providerOptions.prodia.resolution."
              },
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "resolution": {
                "description": "Video resolution (e.g. \"480p\", \"720p\").",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "inference.wan2-2.lightning.img2vid.v0"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "duration": false,
              "fps": false,
              "generateAudio": false,
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": {
                "condition": "Configured through providerOptions.prodia.resolution."
              },
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "resolution": {
                "description": "Video resolution (e.g. \"480p\", \"720p\").",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "inference.wan2-2.lightning.txt2vid.v0"
        ]
      }
    ]
    """#
)
