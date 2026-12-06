import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func klingaiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/klingai@4.0.92 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "klingai",
    groupsJSON: #"""
    [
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
              "cameraControl": {
                "description": "Camera movement control. If not specified, the model will intelligently match based on the input text/images.",
                "support": "unknown"
              },
              "cfgScale": {
                "description": "Flexibility in video generation. The higher the value, the lower the model's flexibility, and the stronger the relevance to the user's prompt. Value range: [0, 1]. Kling-v2.x models do not support this parameter.",
                "support": "unknown"
              },
              "characterOrientation": {
                "description": "Orientation of the characters in the generated video. - `'image'`: Same orientation as the person in the image. Reference video duration max 10 seconds. - `'video'`: Same orientation as the person in the video. Reference video duration max 30 seconds.",
                "support": "unknown"
              },
              "dynamicMasks": {
                "description": "Dynamic brush configurations for I2V motion brush. Up to 6 groups, each with a mask and motion trajectories.",
                "support": "unknown"
              },
              "elementList": {
                "description": "Reference elements for element control (Kling v3.0+). Supports video character elements and multi-image elements. - I2V: Up to 3 reference elements. Cannot coexist with voiceList. - Motion Control: Currently only 1 element supported. When referencing an element, the generated video can only refer to the orientation of the person in the video.",
                "support": "unknown"
              },
              "imageTail": {
                "description": "End frame image for I2V start+end frame control. Supports image URL or raw base64-encoded image data. Requires `mode: 'pro'` for most models.",
                "support": "unknown"
              },
              "keepOriginalSound": {
                "description": "Whether to keep the original sound of the reference video. Default: `'yes'`.",
                "support": "unknown"
              },
              "mode": {
                "description": "Video generation mode. - `'std'`: Standard mode — cost-effective. - `'pro'`: Professional mode — higher quality but longer generation time.",
                "support": "unknown"
              },
              "multiPrompt": {
                "description": "Per-shot details for multi-shot video generation (Kling v3.0+). Required when multiShot is true and shotType is 'customize'. Up to 6 shots. Each shot has an index, prompt (max 512 chars), and duration in seconds. Shot durations must sum to the total duration.",
                "support": "unknown"
              },
              "multiShot": {
                "description": "Enable multi-shot video generation (Kling v3.0+). When true, the video is split into up to 6 storyboard shots with individual prompts and durations. When multiShot is true with shotType 'customize', multiPrompt is required. When multiShot is true, the main prompt parameter is ignored by the API.",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "Negative text prompt to specify what to avoid. Cannot exceed 2500 characters.",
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
              "shotType": {
                "description": "Storyboard method for multi-shot video generation (Kling v3.0+). Required when multiShot is true. - `'customize'`: User-defined shots via multiPrompt. - `'intelligence'`: Model auto-segments based on the main prompt.",
                "support": "unknown"
              },
              "sound": {
                "description": "Whether to generate sound simultaneously when generating videos. Only V2.6 and subsequent versions support this parameter, and requires `mode: 'pro'`.",
                "support": "unknown"
              },
              "staticMask": {
                "description": "Static brush mask image for I2V motion brush. Supports image URL or raw base64-encoded image data.",
                "support": "unknown"
              },
              "videoUrl": {
                "description": "URL of the reference video. The character actions in the generated video are consistent with the reference video. Supports .mp4/.mov, max 100MB, side lengths 340px–3850px, duration 3–30 seconds (depends on `characterOrientation`).",
                "support": "unknown"
              },
              "voiceList": {
                "description": "Voice references for voice control (Kling v3.0+). Up to 2 voice references. Referenced via `<<<voice_1>>>` template syntax in the prompt. When voiceList is used and the prompt references voice IDs, sound must be set to 'on'. Cannot coexist with elementList on the I2V endpoint.",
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
