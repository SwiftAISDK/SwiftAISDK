import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func klingaiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/klingai@4.0.103 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "klingai",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Kling 4.0 unified T2V, multi-keyframe I2V, and Omni multi-reference video (720p/1080p/4K, 3-30s, native audio)",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Audio is always generated natively; disabling audio is not supported."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": true,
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
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": true
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": true
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": true
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": false
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": false
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": false
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": true
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": false
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": false
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": true
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": true
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": true
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": true
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": false
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": false
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": false
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": false
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": false
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": true
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": true
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": false
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": false
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": false
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": false
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": false
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-4.0"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Kling 4.0 Flash fast T2V, first-frame I2V, and Omni multi-reference video (720p, 3-20s, native audio)",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Audio is always generated natively; disabling audio is not supported."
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
              "resolution": {
                "condition": "720p only."
              },
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": true
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": true
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": true
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": false
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": false
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": false
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": true
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": false
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": false
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": true
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": true
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": true
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": false
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": false
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": false
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": false
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": false
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": false
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": true
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": true
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": false
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": false
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": false
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": false
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": false
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-4.0-flash"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for text-to-video (including adaptive); image-to-video uses the first frame aspect ratio."
              },
              "description": "Kling 4.5 Preview T2V, first/last-frame I2V, and 480p-to-1080p Draft Mode (480p/1080p, 3-45s or prompt duration/30s default, native audio)",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Audio is always generated natively; disabling audio is not supported."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires a first frame; last frame alone is not supported."
                },
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": {
                "condition": "480p (draft) and 1080p."
              },
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": true
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": true
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": false
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": false
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": false
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": true
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": true
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": false
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": false
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": true
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": true
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": true
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": false
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": false
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": false
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": false
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": false
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": true
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": true
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": false
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": false
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": false
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": false
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": false
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-4.5-preview"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 9,
              "sizes": {
                "description": "2K, 4K, and 8K resolution tiers with aspect ratios 16:9, 9:16, 1:1, 4:3, 3:4, 3:2, 2:3, 21:9, or auto."
              }
            },
            "operation": "image",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated images. Overrides the top-level `aspectRatio` option and additionally supports `'auto'`.",
                "support": true
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous task status notifications.",
                "support": true
              },
              "elements": {
                "description": "Multi-image reference elements to include alongside reference images, referenced via `@id` in the prompt. Combined images and elements must not exceed 10.",
                "support": true
              },
              "externalTaskId": {
                "description": "User-defined external task ID.",
                "support": true
              },
              "fileIds": {
                "description": "Custom reference IDs corresponding by index to the top-level `files` array, used to reference images via `@id` in the prompt. Defaults to `'image_1'`, `'image_2'`, etc.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 2000 (2 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for image generation. Default: 300000 (5 minutes).",
                "support": true
              },
              "resolution": {
                "description": "Output image resolution tier (`'2k'`, `'4k'`, or `'8k'`). Defaults to `'2k'`.",
                "support": true
              },
              "resultType": {
                "description": "Output generation mode: `'single'` for independent images controlled by `n` (1-9), or `'series'` for a coordinated series controlled by `seriesAmount`.",
                "support": true
              },
              "seriesAmount": {
                "description": "Number of images to generate in `'series'` mode (integer 2-10 or `'auto'`). Only applies when `resultType` is `'series'`.",
                "support": {
                  "condition": "Only applies when `resultType` is `'series'`."
                }
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-image-4.0"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "Original V1 model, end-frame and motion brush in std/pro",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v1-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Original V1 model, supports camera control (std)",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v1-t2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "V1.5 generation, end-frame and motion brush in pro",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v1.5-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "V1.6 generation, end-frame in pro",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v1.6-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "V1.6 generation, std and pro",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v1.6-t2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "Master-quality generation",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2-master-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Master-quality generation",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2-master-t2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "V2.1 generation, end-frame in pro",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2.1-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "High-quality generation, pro only",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2.1-master-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "High-quality generation, pro only",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2.1-master-t2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "Optimized for speed, end-frame in pro",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2.5-turbo-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Optimized for speed, std and pro",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2.5-turbo-t2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "V2.6, sound and end-frame in pro mode",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2.6-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "description": "Transfers motion from a reference video to a character image",
              "duration": false,
              "fps": false,
              "generateAudio": false,
              "inputs": {
                "firstFrame": false,
                "image": true,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": false
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2.6-motion-control"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "V2.6, sound in pro mode",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v2.6-t2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported for multi-image-to-video requests."
              },
              "description": "Latest v3.0, multi-shot, element/voice control, sound (3-15s)",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": {
                  "condition": "Requires an end-frame-capable model and API mode."
                },
                "referenceImage": true,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v3.0-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "description": "Latest v3.0, enhanced facial consistency via element binding",
              "duration": false,
              "fps": false,
              "generateAudio": false,
              "inputs": {
                "firstFrame": false,
                "image": true,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": false
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v3.0-motion-control"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "description": "Latest v3.0, multi-shot, voice control, sound (3-15s)",
              "duration": true,
              "fps": false,
              "generateAudio": {
                "condition": "Requires a sound-capable model and API mode."
              },
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": false,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "aspectRatio": {
                "description": "Aspect ratio of the generated video for Kling 4.0+ models (`'21:9'`, `'16:9'`, `'9:16'`, `'1:1'`, `'4:3'`, `'3:4'`, or `'adaptive'`). Overrides top-level `aspectRatio`.",
                "support": false
              },
              "audio": {
                "description": "Audio handling mode for Kling 4.0+ Omni video generation (`'native'` or `'original'`). Defaults to `'native'`.",
                "support": false
              },
              "callbackUrl": {
                "description": "Callback URL for asynchronous Kling 4.0+ video task status notifications. Overrides top-level `webhookUrl` when both are provided.",
                "support": false
              },
              "cameraControl": {
                "description": "Camera movement control (Kling v1-v3). If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation (Kling v1.x). The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1].",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video for motion control (Kling v2.6-v3.0). - `'image'`: Same orientation as the person in the image. - `'video'`: Same orientation as the person in the video.",
                "support": "unknown"
              },
              "contents": {
                "description": "Explicit structured `contents` array for Kling 4.0+ image-to-video and Omni requests (supports `middle_frame`, custom `@id` names, and mixed media). Overrides top-level media inputs.",
                "support": false
              },
              "draftId": {
                "description": "Draft video output ID (`outputs[].id`) from a succeeded 480p draft task on `kling-4.5-preview`, used to render the final 1080p video via `/draft-to-video`. Only `'1080p'` resolution is accepted; any other resolution emits an unsupported warning and omits `settings`.",
                "support": false
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush (Kling v1-v3). Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0). Supports video character elements and multi-image elements.",
                "support": "unknown"
              },
              "elements": {
                "description": "Reference elements for Kling 4.0+ Omni video generation, referenced via `@id` in the prompt.",
                "support": false
              },
              "endpoint": {
                "description": "Explicit endpoint selection for Kling 4.0+ video models (`'text-to-video'`, `'image-to-video'`, `'omni-video'` on Kling 4.0, or `'draft-to-video'` on `kling-4.5-preview`). Auto-selected from inputs when omitted.",
                "support": false
              },
              "externalTaskId": {
                "description": "User-defined external task ID for Kling 4.0+ video tasks.",
                "support": false
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most legacy models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video for motion control (Kling v2.6-v3.0). Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode (Kling v1-v3). - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid (Kling v1-v3). Cannot exceed 2500 characters.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds for checking task status. Default: 5000 (5 seconds).",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "Maximum time in milliseconds to wait for video generation. Default: 600000 (10 minutes).",
                "support": "unknown"
              },
              "promptMode": {
                "description": "Prompt interpretation mode for `kling-4.5-preview` text-to-video and image-to-video (`'director'` or `'precision'`). `'precision'` requires Kling enterprise allowlisting and returns an error otherwise.",
                "support": false
              },
              "referenceVideoType": {
                "description": "Role for video files passed via `inputReferences` on Kling 4.0+ models (`'feature'` for `feature_video`, `'base'` for `base_video`). Defaults to `'feature'`.",
                "support": false
              },
              "resolution": {
                "description": "Output video resolution tier for Kling 4.0+ models (`'720p'`, `'1080p'`, or `'4k'` on `kling-4.0`; `'720p'` on `kling-4.0-flash`; `'480p'` or `'1080p'` on `kling-4.5-preview`; `'1080p'` only on `/draft-to-video` — any other resolution emits an unsupported warning and omits `settings`). Overrides top-level `resolution`.",
                "support": false
              },
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos (Kling v2.6-v3.0). Requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush (Kling v1-v3). Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video for motion control (Kling v2.6-v3.0). Supports .mp4/.mov, max 100MB, side lengths 340px-3850px, duration 3-30 seconds.",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt.",
                "support": "unknown"
              },
              "watermarkEnabled": {
                "description": "Whether to generate watermarked results simultaneously.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "kling-v3.0-t2v"
        ]
      }
    ]
    """#
)
