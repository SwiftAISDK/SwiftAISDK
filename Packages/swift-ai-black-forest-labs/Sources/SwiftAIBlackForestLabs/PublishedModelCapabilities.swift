import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func blackForestLabsModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/black-forest-labs@2.0.96 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "black-forest-labs",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX.2 [flex] exposes `steps` and `guidance` so you can trade speed against quality",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-2-flex"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX.2 [klein] 4B, the smallest and cheapest open-weight FLUX.2 model",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-2-klein-4b"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX.2 [klein] 9B, an open-weight distilled model",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-2-klein-9b"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX.2 [max] for the highest prompt adherence and detail in the FLUX.2 family",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-2-max"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX.2 [pro] for text-to-image and reference-based editing in one endpoint",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-2-pro"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX 3 for text-to-image and editing with up to ten reference images and optional web grounding",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-3-image"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX 3 Image Klein for fast generation and editing, with open weights and exact output dimensions",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-3-image-klein"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Up to full-HD and 20 seconds, with synchronized audio. Text-to-video, keyframes, and video continuation.",
              "duration": true,
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": true,
                "referenceImage": false,
                "referenceVideo": true,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video. Takes precedence over the top-level `aspectRatio`, and unlike it can be set to `auto`. `9:21` requires FLUX 3.1 video.",
                "support": "unknown"
              },
              "draft": {
                "description": "Render a fast, lower-quality preview instead of the finished video. Defaults to `false`. `flux-3-video` only; use `mode: 'fast'` on FLUX 3.1 video.",
                "support": "unknown"
              },
              "draftCache": {
                "description": "Encrypted draft-cache bundle from a prior `draft` generation, which switches the request to draft-enhance mode: the bundle is replayed at full quality. `flux-3-video` only. Either the base64-encoded `.bin` downloaded from the draft's `draftCache` URL, or that URL itself while it is still in its expiry window.",
                "support": "unknown"
              },
              "keyframes": {
                "description": "Keyframes for image-to-video generation, for the shapes the top-level `image` and `frameImages` options cannot express: more than two images, or images pinned to a specific second. Takes precedence over both. One image opens the clip, two open and close it, and with more the extras are spaced evenly in between. Three or more plain images require an explicit `duration`. `flux-3-video` only.",
                "support": "unknown"
              },
              "mode": {
                "description": "Speed and quality trade-off for FLUX 3.1 video: `fast` returns sooner, `quality` gives the highest fidelity. Defaults to `quality`. Not supported by `flux-3-video`.",
                "support": "unknown"
              },
              "resolution": {
                "description": "Output resolution tier: `hd` or `fhd`, plus `qhd` and `uhd` on FLUX 3.1 video. Takes precedence over the top-level `resolution`, which is expressed as `{width}x{height}` and has to be mapped onto a tier.",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "Moderation strictness from 0 (strictest). Defaults to 2. FLUX 3 video accepts up to 4. FLUX 3.1 video accepts up to 6 with an approved organization moderation policy, and up to 4 otherwise. On FLUX 3 video, sexual content is capped at 3 and hate content at 2 regardless of the request, and any request carrying conditioning media is capped at 2.",
                "support": "unknown"
              },
              "version": {
                "description": "Model version to pin. Only `latest` is available today.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-3-video"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX 3.1 Image for text-to-image and editing with up to ten reference images, in fast or quality mode, up to 4K",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-3.1-image"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Up to 4K and 20 seconds, with synchronized audio, in fast or quality mode. Text-to-video, a start frame, and up to eight image, video, and audio references.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Audio is always generated; disabling it is unsupported."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": false,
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
              "aspectRatio": {
                "description": "Aspect ratio of the generated video. Takes precedence over the top-level `aspectRatio`, and unlike it can be set to `auto`. `9:21` requires FLUX 3.1 video.",
                "support": "unknown"
              },
              "draft": {
                "description": "Render a fast, lower-quality preview instead of the finished video. Defaults to `false`. `flux-3-video` only; use `mode: 'fast'` on FLUX 3.1 video.",
                "support": "unknown"
              },
              "draftCache": {
                "description": "Encrypted draft-cache bundle from a prior `draft` generation, which switches the request to draft-enhance mode: the bundle is replayed at full quality. `flux-3-video` only. Either the base64-encoded `.bin` downloaded from the draft's `draftCache` URL, or that URL itself while it is still in its expiry window.",
                "support": "unknown"
              },
              "keyframes": {
                "description": "Keyframes for image-to-video generation, for the shapes the top-level `image` and `frameImages` options cannot express: more than two images, or images pinned to a specific second. Takes precedence over both. One image opens the clip, two open and close it, and with more the extras are spaced evenly in between. Three or more plain images require an explicit `duration`. `flux-3-video` only.",
                "support": "unknown"
              },
              "mode": {
                "description": "Speed and quality trade-off for FLUX 3.1 video: `fast` returns sooner, `quality` gives the highest fidelity. Defaults to `quality`. Not supported by `flux-3-video`.",
                "support": "unknown"
              },
              "resolution": {
                "description": "Output resolution tier: `hd` or `fhd`, plus `qhd` and `uhd` on FLUX 3.1 video. Takes precedence over the top-level `resolution`, which is expressed as `{width}x{height}` and has to be mapped onto a tier.",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "Moderation strictness from 0 (strictest). Defaults to 2. FLUX 3 video accepts up to 4. FLUX 3.1 video accepts up to 6 with an approved organization moderation policy, and up to 4 otherwise. On FLUX 3 video, sexual content is capped at 3 and hate content at 2 regardless of the request, and any request carrying conditioning media is capped at 2.",
                "support": "unknown"
              },
              "version": {
                "description": "Model version to pin. Only `latest` is available today.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-3.1-video"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX.1 Kontext [max] with improved prompt adherence and typography generation",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-kontext-max"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX.1 Kontext [pro] handles both text and reference images as inputs, enabling targeted edits and complex transformations",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-kontext-pro"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Inpainting model for filling masked regions of images with new content",
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-pro-1.0-fill"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Fast, high-quality image generation from text.",
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-pro-1.1"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Ultra-fast, ultra high-resolution image creation",
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "grounding": {
                "description": "grounding",
                "support": "unknown"
              },
              "guidance": {
                "description": "guidance",
                "support": "unknown"
              },
              "height": {
                "description": "height",
                "support": "unknown"
              },
              "imagePrompt": {
                "description": "imagePrompt",
                "support": "unknown"
              },
              "imagePromptStrength": {
                "description": "imagePromptStrength",
                "support": "unknown"
              },
              "inputImage": {
                "description": "inputImage",
                "support": "unknown"
              },
              "inputImage10": {
                "description": "inputImage10",
                "support": "unknown"
              },
              "inputImage2": {
                "description": "inputImage2",
                "support": "unknown"
              },
              "inputImage3": {
                "description": "inputImage3",
                "support": "unknown"
              },
              "inputImage4": {
                "description": "inputImage4",
                "support": "unknown"
              },
              "inputImage5": {
                "description": "inputImage5",
                "support": "unknown"
              },
              "inputImage6": {
                "description": "inputImage6",
                "support": "unknown"
              },
              "inputImage7": {
                "description": "inputImage7",
                "support": "unknown"
              },
              "inputImage8": {
                "description": "inputImage8",
                "support": "unknown"
              },
              "inputImage9": {
                "description": "inputImage9",
                "support": "unknown"
              },
              "mode": {
                "description": "FLUX 3.1 Image speed and quality trade-off: `fast` or `quality`. Defaults to `quality`.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "pollIntervalMillis",
                "support": "unknown"
              },
              "pollTimeoutMillis": {
                "description": "pollTimeoutMillis",
                "support": "unknown"
              },
              "promptUpsampling": {
                "description": "promptUpsampling",
                "support": "unknown"
              },
              "raw": {
                "description": "raw",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "steps": {
                "description": "steps",
                "support": "unknown"
              },
              "version": {
                "description": "version",
                "support": "unknown"
              },
              "webhookSecret": {
                "description": "webhookSecret",
                "support": "unknown"
              },
              "webhookUrl": {
                "description": "webhookUrl",
                "support": "unknown"
              },
              "width": {
                "description": "width",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "flux-pro-1.1-ultra"
        ]
      }
    ]
    """#
)
