import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func byteDanceModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/bytedance@2.0.105 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "bytedance",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Text-to-image, single/multi image-to-image, interactive editing (markers). Sizes: 1K, 2K. Formats: png, jpeg. Up to 10 references.",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "name": "Seedream 5.0 Pro",
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "maxImages": {
                "description": "Maximum number of images to generate when `sequentialImageGeneration` is `'auto'`. The number of input reference images plus generated images must not exceed the model's limit.",
                "support": "unknown"
              },
              "optimizePromptMode": {
                "description": "Prompt optimization mode. `seedream-4-0` supports both `'standard'` and `'fast'`; other models support `'standard'` only.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "Format of the generated image file. Supported by `seedream-5-0` and `dola-seedream-5-0-pro`; `seedream-4-5` / `seedream-4-0` always return `jpeg`.",
                "support": "unknown"
              },
              "sequentialImageGeneration": {
                "description": "Set to `'auto'` to generate a batch of related images (e.g. storyboards or brand visuals). Defaults to `'disabled'` (single image).",
                "support": "unknown"
              },
              "size": {
                "description": "A resolution level (e.g. `1K`, `2K`, `3K`, `4K`) as an alternative to passing pixel dimensions via the top-level `size` parameter. When set, this overrides the top-level `size`. Available levels vary by model.",
                "support": "unknown"
              },
              "watermark": {
                "description": "Whether to add an \"AI generated\" watermark to the bottom-right corner of the output image.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "dola-seedream-5-0-pro-260628"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V, reference videos (up to 3), reference audio (up to 3), audio-video sync. Duration: 4-15s. Resolution: 480p, 720p, 1080p, 4k.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 2.0",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": false
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "dreamina-seedance-2-0-260128"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V, reference videos (up to 3), reference audio (up to 3), audio-video sync. Optimized for speed. Duration: 4-15s. Resolution: 480p, 720p.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 2.0 Fast",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": false
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "dreamina-seedance-2-0-fast-260128"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V, reference videos (up to 3), reference audio (up to 3), audio-video sync. Duration: 4-15s. Resolution: 480p, 720p.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 2.0 Mini",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": false
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "dreamina-seedance-2-0-mini-260615"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V (first frame), I2V (first+last frame), reference images (up to 30), videos (up to 10), and audio (up to 10), video editing and extension, audio-video sync, draft mode. Duration: 4-30s. Resolution: 480p, 720p, 1080p, 4k.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 2.5",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": true
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "dreamina-seedance-2-5-260628"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V (first frame), I2V (first+last frame), reference images (up to 10), videos (up to 5), and audio (up to 5), video editing and extension, audio-video sync. Duration: 4-30s. Resolution: 480p, 720p.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 2.5 Flash",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": true
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "dreamina-seedance-2-5-flash-261115"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V (first frame), I2V (first+last frame), reference images (up to 30), videos (up to 10), and audio (up to 10), video editing and extension, audio-video sync. Duration: 4-30s. Resolution: 720p, 1080p, 4k.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 2.6",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": true
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "dreamina-seedance-2-6-261215"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "I2V (first frame), I2V (first+last frame), multi-reference images (1-4). Duration: 2-12s. Resolution: 480p, 720p.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 1.0 Lite (I2V)",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": false
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "seedance-1-0-lite-i2v-250428"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Text-to-video only. Duration: 2-12s. Resolution: 480p, 720p, 1080p.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 1.0 Lite (T2V)",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": false
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "seedance-1-0-lite-t2v-250428"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V (first frame), I2V (first+last frame). Duration: 2-12s. Resolution: 480p, 720p, 1080p.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 1.0 Pro",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": false
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "seedance-1-0-pro-250528"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V (first frame). Optimized for speed and cost. Duration: 2-12s.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 1.0 Pro Fast",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": false
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "seedance-1-0-pro-fast-251015"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "T2V, I2V (first frame), I2V (first+last frame), audio-video sync, draft mode. Duration: 4-12s. Resolution: 480p, 720p, 1080p.",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires an audio-capable Seedance model."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "image": {
                  "condition": "Requires an image-capable Seedance model."
                },
                "lastFrame": {
                  "condition": "Requires a model supporting first and last frames."
                },
                "referenceImage": {
                  "condition": "Requires a model supporting reference images."
                },
                "referenceVideo": {
                  "condition": "Requires Seedance 2.0 or later."
                },
                "text": true
              },
              "maxVideosPerCall": 1,
              "name": "Seedance 1.5 Pro",
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "cameraFixed": {
                "description": "cameraFixed",
                "support": "unknown"
              },
              "draft": {
                "description": "draft",
                "support": "unknown"
              },
              "generateAudio": {
                "description": "generateAudio",
                "support": "unknown"
              },
              "lastFrameImage": {
                "description": "lastFrameImage",
                "support": "unknown"
              },
              "omniReferenceTaskType": {
                "description": "Task type for an omni reference request (`auto`, `reference`, `edit`, or `extend`). Seedance 2.5 and later only.",
                "support": false
              },
              "outputFormat": {
                "description": "Container format of the generated video (`mp4` or `mov`). Seedance 2.5 and later only.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "referenceAudio": {
                "description": "referenceAudio",
                "support": "unknown"
              },
              "referenceImages": {
                "description": "referenceImages",
                "support": "unknown"
              },
              "referenceVideos": {
                "description": "referenceVideos",
                "support": "unknown"
              },
              "returnLastFrame": {
                "description": "returnLastFrame",
                "support": "unknown"
              },
              "serviceTier": {
                "description": "serviceTier",
                "support": "unknown"
              },
              "watermark": {
                "description": "watermark",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "seedance-1-5-pro-251215"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Text-to-image, single/multi image-to-image, batch generation, fast prompt mode. Sizes: 1K, 2K, 4K. Format: jpeg. Up to 14 references.",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "name": "Seedream 4.0",
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "maxImages": {
                "description": "Maximum number of images to generate when `sequentialImageGeneration` is `'auto'`. The number of input reference images plus generated images must not exceed the model's limit.",
                "support": "unknown"
              },
              "optimizePromptMode": {
                "description": "Prompt optimization mode. `seedream-4-0` supports both `'standard'` and `'fast'`; other models support `'standard'` only.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "Format of the generated image file. Supported by `seedream-5-0` and `dola-seedream-5-0-pro`; `seedream-4-5` / `seedream-4-0` always return `jpeg`.",
                "support": "unknown"
              },
              "sequentialImageGeneration": {
                "description": "Set to `'auto'` to generate a batch of related images (e.g. storyboards or brand visuals). Defaults to `'disabled'` (single image).",
                "support": "unknown"
              },
              "size": {
                "description": "A resolution level (e.g. `1K`, `2K`, `3K`, `4K`) as an alternative to passing pixel dimensions via the top-level `size` parameter. When set, this overrides the top-level `size`. Available levels vary by model.",
                "support": "unknown"
              },
              "watermark": {
                "description": "Whether to add an \"AI generated\" watermark to the bottom-right corner of the output image.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "seedream-4-0-250828"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Text-to-image, single/multi image-to-image, batch generation. Sizes: 2K, 4K. Format: jpeg. Up to 14 references.",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "name": "Seedream 4.5",
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "maxImages": {
                "description": "Maximum number of images to generate when `sequentialImageGeneration` is `'auto'`. The number of input reference images plus generated images must not exceed the model's limit.",
                "support": "unknown"
              },
              "optimizePromptMode": {
                "description": "Prompt optimization mode. `seedream-4-0` supports both `'standard'` and `'fast'`; other models support `'standard'` only.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "Format of the generated image file. Supported by `seedream-5-0` and `dola-seedream-5-0-pro`; `seedream-4-5` / `seedream-4-0` always return `jpeg`.",
                "support": "unknown"
              },
              "sequentialImageGeneration": {
                "description": "Set to `'auto'` to generate a batch of related images (e.g. storyboards or brand visuals). Defaults to `'disabled'` (single image).",
                "support": "unknown"
              },
              "size": {
                "description": "A resolution level (e.g. `1K`, `2K`, `3K`, `4K`) as an alternative to passing pixel dimensions via the top-level `size` parameter. When set, this overrides the top-level `size`. Available levels vary by model.",
                "support": "unknown"
              },
              "watermark": {
                "description": "Whether to add an \"AI generated\" watermark to the bottom-right corner of the output image.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "seedream-4-5-251128"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Text-to-image, single/multi image-to-image, batch generation. Sizes: 2K, 3K, 4K. Formats: png, jpeg. Up to 14 references.",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "name": "Seedream 5.0 Lite",
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "maxImages": {
                "description": "Maximum number of images to generate when `sequentialImageGeneration` is `'auto'`. The number of input reference images plus generated images must not exceed the model's limit.",
                "support": "unknown"
              },
              "optimizePromptMode": {
                "description": "Prompt optimization mode. `seedream-4-0` supports both `'standard'` and `'fast'`; other models support `'standard'` only.",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "Format of the generated image file. Supported by `seedream-5-0` and `dola-seedream-5-0-pro`; `seedream-4-5` / `seedream-4-0` always return `jpeg`.",
                "support": "unknown"
              },
              "sequentialImageGeneration": {
                "description": "Set to `'auto'` to generate a batch of related images (e.g. storyboards or brand visuals). Defaults to `'disabled'` (single image).",
                "support": "unknown"
              },
              "size": {
                "description": "A resolution level (e.g. `1K`, `2K`, `3K`, `4K`) as an alternative to passing pixel dimensions via the top-level `size` parameter. When set, this overrides the top-level `size`. Available levels vary by model.",
                "support": "unknown"
              },
              "watermark": {
                "description": "Whether to add an \"AI generated\" watermark to the bottom-right corner of the output image.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "seedream-5-0-260128",
          "seedream-5-0-lite-260128"
        ]
      }
    ]
    """#
)
