import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func tencentModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/tencent@3.0.11 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "tencent",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "chatCompletions": true,
              "inputs": {
                "audio": "unknown",
                "image": "unknown"
              },
              "objectGeneration": "unknown",
              "reasoning": {
                "support": "unknown"
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "tools": {
                "streaming": "unknown",
                "usage": "unknown"
              }
            },
            "operation": "language",
            "providerOptions": {
              "reasoningEffort": {
                "description": "Reasoning effort; support depends on the hosted model.",
                "support": "unknown"
              },
              "strictJsonSchema": {
                "description": "Strict response schema validation when supported by the hosted model.",
                "support": "unknown"
              },
              "textVerbosity": {
                "description": "Text verbosity; support depends on the hosted model.",
                "support": "unknown"
              },
              "user": {
                "description": "End-user identifier forwarded by the OpenAI-compatible chat adapter.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "deepseek-v4-pro-0813",
          "deepseek-v4.1-flash",
          "glm-5.2",
          "glm-5.3",
          "glm-5.3-flash",
          "hy-mt2-lite",
          "hy-mt2-plus",
          "hy-mt2-pro",
          "hy3",
          "hy4",
          "hy4-preview",
          "mimo-v2.6-flash",
          "mimo-v2.6-pro",
          "step-5-preview"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "duration": false,
              "fps": false,
              "generateAudio": {
                "condition": "Keeps or removes the original audio from the motion reference video."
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
              "assets": {
                "description": "VOD: materials registered with `CreateAigcMaterial`, referenced by their `asset://` URL. VOD requires assets for images that show real people. Sent after the other file inputs.",
                "support": false
              },
              "audio": {
                "description": "TokenHub Kling: audio track mode. `native` generates audio, `original` keeps the audio of a reference video (omni and motion control), `off` disables audio. Takes precedence over the top-level `generateAudio`.",
                "support": true
              },
              "characterOrientation": {
                "description": "TokenHub Kling motion control: whether the character orientation follows the image reference or the motion reference video. Required by the API for motion control models.",
                "support": true
              },
              "elements": {
                "description": "TokenHub Kling: custom elements (subjects) created through the TokenHub element API. `id` is required by motion control models and lets the prompt reference the element.",
                "support": {
                  "condition": "Image-to-video, omni, or motion control only."
                }
              },
              "enhancePrompt": {
                "description": "VOD: whether to optimize the prompt automatically.",
                "support": false
              },
              "enhanceSwitch": {
                "description": "VOD: whether to upscale output with video enhancement. Tencent enables enhancement by default when the resolution exceeds what the model renders natively.",
                "support": false
              },
              "extInfo": {
                "description": "VOD: reserved field for model-specific parameters, sent as-is.",
                "support": false
              },
              "externalTaskId": {
                "description": "TokenHub Kling: custom task ID, unique within the account.",
                "support": true
              },
              "inputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the input.",
                "support": false
              },
              "inputRegion": {
                "description": "VOD: where input files are stored. Tencent defaults to `Mainland`.",
                "support": false
              },
              "multiShot": {
                "description": "TokenHub Kling: whether a multi-shot prompt produces multi-shot output. Supported by `kling-video-v3` and `kling-video-v3-omni`.",
                "support": false
              },
              "negativePrompt": {
                "description": "VOD: prompt describing what the model should avoid.",
                "support": false
              },
              "offPeak": {
                "description": "VOD: whether to run the task in off-peak mode.",
                "support": false
              },
              "outputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the output.",
                "support": false
              },
              "personGeneration": {
                "description": "VOD: whether people and faces may be generated.",
                "support": false
              },
              "referenceVideoType": {
                "description": "How reference videos from `inputReferences` are used. `feature` uses them as a feature reference, `base` as a video to edit. Defaults to `feature`. TokenHub Kling omni and VOD Kling.",
                "support": false
              },
              "resolution": {
                "description": "Output resolution tier, sent as-is. Takes precedence over the top-level `resolution`. TokenHub Kling: `720p`, `1080p`, `4k`. VOD: e.g. `720P`, `1080P`, `2K`, `4K` depending on the model. Both backends.",
                "support": true
              },
              "sceneType": {
                "description": "VOD: scenario type, e.g. `motion_control`, `avatar_i2v` or `lip_sync` for Kling.",
                "support": false
              },
              "sessionContext": {
                "description": "VOD: context string passed through to callbacks.",
                "support": false
              },
              "sessionId": {
                "description": "VOD: deduplication identifier. A request that repeats an identifier used within the last three days fails.",
                "support": false
              },
              "tasksPriority": {
                "description": "VOD: task priority from -10 to 10.",
                "support": false
              },
              "voices": {
                "description": "TokenHub Kling omni: voices to use, referenced in the prompt as `@id`.",
                "support": false
              },
              "watermark": {
                "description": "Whether to add a watermark (TokenHub `watermark_info`, VOD `LogoAdd`). Both backends.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-video-motion-control-v2.6",
          "kling-video-motion-control-v3.0"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Text-to-video and omni generation only."
              },
              "duration": true,
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": true,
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
              "assets": {
                "description": "VOD: materials registered with `CreateAigcMaterial`, referenced by their `asset://` URL. VOD requires assets for images that show real people. Sent after the other file inputs.",
                "support": false
              },
              "audio": {
                "description": "TokenHub Kling: audio track mode. `native` generates audio, `original` keeps the audio of a reference video (omni and motion control), `off` disables audio. Takes precedence over the top-level `generateAudio`.",
                "support": true
              },
              "characterOrientation": {
                "description": "TokenHub Kling motion control: whether the character orientation follows the image reference or the motion reference video. Required by the API for motion control models.",
                "support": false
              },
              "elements": {
                "description": "TokenHub Kling: custom elements (subjects) created through the TokenHub element API. `id` is required by motion control models and lets the prompt reference the element.",
                "support": {
                  "condition": "Image-to-video, omni, or motion control only."
                }
              },
              "enhancePrompt": {
                "description": "VOD: whether to optimize the prompt automatically.",
                "support": false
              },
              "enhanceSwitch": {
                "description": "VOD: whether to upscale output with video enhancement. Tencent enables enhancement by default when the resolution exceeds what the model renders natively.",
                "support": false
              },
              "extInfo": {
                "description": "VOD: reserved field for model-specific parameters, sent as-is.",
                "support": false
              },
              "externalTaskId": {
                "description": "TokenHub Kling: custom task ID, unique within the account.",
                "support": true
              },
              "inputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the input.",
                "support": false
              },
              "inputRegion": {
                "description": "VOD: where input files are stored. Tencent defaults to `Mainland`.",
                "support": false
              },
              "multiShot": {
                "description": "TokenHub Kling: whether a multi-shot prompt produces multi-shot output. Supported by `kling-video-v3` and `kling-video-v3-omni`.",
                "support": true
              },
              "negativePrompt": {
                "description": "VOD: prompt describing what the model should avoid.",
                "support": false
              },
              "offPeak": {
                "description": "VOD: whether to run the task in off-peak mode.",
                "support": false
              },
              "outputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the output.",
                "support": false
              },
              "personGeneration": {
                "description": "VOD: whether people and faces may be generated.",
                "support": false
              },
              "referenceVideoType": {
                "description": "How reference videos from `inputReferences` are used. `feature` uses them as a feature reference, `base` as a video to edit. Defaults to `feature`. TokenHub Kling omni and VOD Kling.",
                "support": false
              },
              "resolution": {
                "description": "Output resolution tier, sent as-is. Takes precedence over the top-level `resolution`. TokenHub Kling: `720p`, `1080p`, `4k`. VOD: e.g. `720P`, `1080P`, `2K`, `4K` depending on the model. Both backends.",
                "support": true
              },
              "sceneType": {
                "description": "VOD: scenario type, e.g. `motion_control`, `avatar_i2v` or `lip_sync` for Kling.",
                "support": false
              },
              "sessionContext": {
                "description": "VOD: context string passed through to callbacks.",
                "support": false
              },
              "sessionId": {
                "description": "VOD: deduplication identifier. A request that repeats an identifier used within the last three days fails.",
                "support": false
              },
              "tasksPriority": {
                "description": "VOD: task priority from -10 to 10.",
                "support": false
              },
              "voices": {
                "description": "TokenHub Kling omni: voices to use, referenced in the prompt as `@id`.",
                "support": false
              },
              "watermark": {
                "description": "Whether to add a watermark (TokenHub `watermark_info`, VOD `LogoAdd`). Both backends.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-video-v3"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Text-to-video and omni generation only."
              },
              "duration": true,
              "fps": false,
              "generateAudio": true,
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
              "assets": {
                "description": "VOD: materials registered with `CreateAigcMaterial`, referenced by their `asset://` URL. VOD requires assets for images that show real people. Sent after the other file inputs.",
                "support": false
              },
              "audio": {
                "description": "TokenHub Kling: audio track mode. `native` generates audio, `original` keeps the audio of a reference video (omni and motion control), `off` disables audio. Takes precedence over the top-level `generateAudio`.",
                "support": true
              },
              "characterOrientation": {
                "description": "TokenHub Kling motion control: whether the character orientation follows the image reference or the motion reference video. Required by the API for motion control models.",
                "support": false
              },
              "elements": {
                "description": "TokenHub Kling: custom elements (subjects) created through the TokenHub element API. `id` is required by motion control models and lets the prompt reference the element.",
                "support": {
                  "condition": "Image-to-video, omni, or motion control only."
                }
              },
              "enhancePrompt": {
                "description": "VOD: whether to optimize the prompt automatically.",
                "support": false
              },
              "enhanceSwitch": {
                "description": "VOD: whether to upscale output with video enhancement. Tencent enables enhancement by default when the resolution exceeds what the model renders natively.",
                "support": false
              },
              "extInfo": {
                "description": "VOD: reserved field for model-specific parameters, sent as-is.",
                "support": false
              },
              "externalTaskId": {
                "description": "TokenHub Kling: custom task ID, unique within the account.",
                "support": true
              },
              "inputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the input.",
                "support": false
              },
              "inputRegion": {
                "description": "VOD: where input files are stored. Tencent defaults to `Mainland`.",
                "support": false
              },
              "multiShot": {
                "description": "TokenHub Kling: whether a multi-shot prompt produces multi-shot output. Supported by `kling-video-v3` and `kling-video-v3-omni`.",
                "support": true
              },
              "negativePrompt": {
                "description": "VOD: prompt describing what the model should avoid.",
                "support": false
              },
              "offPeak": {
                "description": "VOD: whether to run the task in off-peak mode.",
                "support": false
              },
              "outputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the output.",
                "support": false
              },
              "personGeneration": {
                "description": "VOD: whether people and faces may be generated.",
                "support": false
              },
              "referenceVideoType": {
                "description": "How reference videos from `inputReferences` are used. `feature` uses them as a feature reference, `base` as a video to edit. Defaults to `feature`. TokenHub Kling omni and VOD Kling.",
                "support": true
              },
              "resolution": {
                "description": "Output resolution tier, sent as-is. Takes precedence over the top-level `resolution`. TokenHub Kling: `720p`, `1080p`, `4k`. VOD: e.g. `720P`, `1080P`, `2K`, `4K` depending on the model. Both backends.",
                "support": true
              },
              "sceneType": {
                "description": "VOD: scenario type, e.g. `motion_control`, `avatar_i2v` or `lip_sync` for Kling.",
                "support": false
              },
              "sessionContext": {
                "description": "VOD: context string passed through to callbacks.",
                "support": false
              },
              "sessionId": {
                "description": "VOD: deduplication identifier. A request that repeats an identifier used within the last three days fails.",
                "support": false
              },
              "tasksPriority": {
                "description": "VOD: task priority from -10 to 10.",
                "support": false
              },
              "voices": {
                "description": "TokenHub Kling omni: voices to use, referenced in the prompt as `@id`.",
                "support": true
              },
              "watermark": {
                "description": "Whether to add a watermark (TokenHub `watermark_info`, VOD `LogoAdd`). Both backends.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-video-v3-omni"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Text-to-video and omni generation only."
              },
              "duration": true,
              "fps": false,
              "generateAudio": false,
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": true,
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
              "assets": {
                "description": "VOD: materials registered with `CreateAigcMaterial`, referenced by their `asset://` URL. VOD requires assets for images that show real people. Sent after the other file inputs.",
                "support": false
              },
              "audio": {
                "description": "TokenHub Kling: audio track mode. `native` generates audio, `original` keeps the audio of a reference video (omni and motion control), `off` disables audio. Takes precedence over the top-level `generateAudio`.",
                "support": false
              },
              "characterOrientation": {
                "description": "TokenHub Kling motion control: whether the character orientation follows the image reference or the motion reference video. Required by the API for motion control models.",
                "support": false
              },
              "elements": {
                "description": "TokenHub Kling: custom elements (subjects) created through the TokenHub element API. `id` is required by motion control models and lets the prompt reference the element.",
                "support": {
                  "condition": "Image-to-video, omni, or motion control only."
                }
              },
              "enhancePrompt": {
                "description": "VOD: whether to optimize the prompt automatically.",
                "support": false
              },
              "enhanceSwitch": {
                "description": "VOD: whether to upscale output with video enhancement. Tencent enables enhancement by default when the resolution exceeds what the model renders natively.",
                "support": false
              },
              "extInfo": {
                "description": "VOD: reserved field for model-specific parameters, sent as-is.",
                "support": false
              },
              "externalTaskId": {
                "description": "TokenHub Kling: custom task ID, unique within the account.",
                "support": true
              },
              "inputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the input.",
                "support": false
              },
              "inputRegion": {
                "description": "VOD: where input files are stored. Tencent defaults to `Mainland`.",
                "support": false
              },
              "multiShot": {
                "description": "TokenHub Kling: whether a multi-shot prompt produces multi-shot output. Supported by `kling-video-v3` and `kling-video-v3-omni`.",
                "support": false
              },
              "negativePrompt": {
                "description": "VOD: prompt describing what the model should avoid.",
                "support": false
              },
              "offPeak": {
                "description": "VOD: whether to run the task in off-peak mode.",
                "support": false
              },
              "outputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the output.",
                "support": false
              },
              "personGeneration": {
                "description": "VOD: whether people and faces may be generated.",
                "support": false
              },
              "referenceVideoType": {
                "description": "How reference videos from `inputReferences` are used. `feature` uses them as a feature reference, `base` as a video to edit. Defaults to `feature`. TokenHub Kling omni and VOD Kling.",
                "support": false
              },
              "resolution": {
                "description": "Output resolution tier, sent as-is. Takes precedence over the top-level `resolution`. TokenHub Kling: `720p`, `1080p`, `4k`. VOD: e.g. `720P`, `1080P`, `2K`, `4K` depending on the model. Both backends.",
                "support": true
              },
              "sceneType": {
                "description": "VOD: scenario type, e.g. `motion_control`, `avatar_i2v` or `lip_sync` for Kling.",
                "support": false
              },
              "sessionContext": {
                "description": "VOD: context string passed through to callbacks.",
                "support": false
              },
              "sessionId": {
                "description": "VOD: deduplication identifier. A request that repeats an identifier used within the last three days fails.",
                "support": false
              },
              "tasksPriority": {
                "description": "VOD: task priority from -10 to 10.",
                "support": false
              },
              "voices": {
                "description": "TokenHub Kling omni: voices to use, referenced in the prompt as `@id`.",
                "support": false
              },
              "watermark": {
                "description": "Whether to add a watermark (TokenHub `watermark_info`, VOD `LogoAdd`). Both backends.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-video-v3-turbo"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Text-to-video and omni generation only."
              },
              "duration": true,
              "fps": false,
              "generateAudio": false,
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
              "assets": {
                "description": "VOD: materials registered with `CreateAigcMaterial`, referenced by their `asset://` URL. VOD requires assets for images that show real people. Sent after the other file inputs.",
                "support": false
              },
              "audio": {
                "description": "TokenHub Kling: audio track mode. `native` generates audio, `original` keeps the audio of a reference video (omni and motion control), `off` disables audio. Takes precedence over the top-level `generateAudio`.",
                "support": false
              },
              "characterOrientation": {
                "description": "TokenHub Kling motion control: whether the character orientation follows the image reference or the motion reference video. Required by the API for motion control models.",
                "support": false
              },
              "elements": {
                "description": "TokenHub Kling: custom elements (subjects) created through the TokenHub element API. `id` is required by motion control models and lets the prompt reference the element.",
                "support": {
                  "condition": "Image-to-video, omni, or motion control only."
                }
              },
              "enhancePrompt": {
                "description": "VOD: whether to optimize the prompt automatically.",
                "support": false
              },
              "enhanceSwitch": {
                "description": "VOD: whether to upscale output with video enhancement. Tencent enables enhancement by default when the resolution exceeds what the model renders natively.",
                "support": false
              },
              "extInfo": {
                "description": "VOD: reserved field for model-specific parameters, sent as-is.",
                "support": false
              },
              "externalTaskId": {
                "description": "TokenHub Kling: custom task ID, unique within the account.",
                "support": true
              },
              "inputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the input.",
                "support": false
              },
              "inputRegion": {
                "description": "VOD: where input files are stored. Tencent defaults to `Mainland`.",
                "support": false
              },
              "multiShot": {
                "description": "TokenHub Kling: whether a multi-shot prompt produces multi-shot output. Supported by `kling-video-v3` and `kling-video-v3-omni`.",
                "support": false
              },
              "negativePrompt": {
                "description": "VOD: prompt describing what the model should avoid.",
                "support": false
              },
              "offPeak": {
                "description": "VOD: whether to run the task in off-peak mode.",
                "support": false
              },
              "outputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the output.",
                "support": false
              },
              "personGeneration": {
                "description": "VOD: whether people and faces may be generated.",
                "support": false
              },
              "referenceVideoType": {
                "description": "How reference videos from `inputReferences` are used. `feature` uses them as a feature reference, `base` as a video to edit. Defaults to `feature`. TokenHub Kling omni and VOD Kling.",
                "support": true
              },
              "resolution": {
                "description": "Output resolution tier, sent as-is. Takes precedence over the top-level `resolution`. TokenHub Kling: `720p`, `1080p`, `4k`. VOD: e.g. `720P`, `1080P`, `2K`, `4K` depending on the model. Both backends.",
                "support": true
              },
              "sceneType": {
                "description": "VOD: scenario type, e.g. `motion_control`, `avatar_i2v` or `lip_sync` for Kling.",
                "support": false
              },
              "sessionContext": {
                "description": "VOD: context string passed through to callbacks.",
                "support": false
              },
              "sessionId": {
                "description": "VOD: deduplication identifier. A request that repeats an identifier used within the last three days fails.",
                "support": false
              },
              "tasksPriority": {
                "description": "VOD: task priority from -10 to 10.",
                "support": false
              },
              "voices": {
                "description": "TokenHub Kling omni: voices to use, referenced in the prompt as `@id`.",
                "support": true
              },
              "watermark": {
                "description": "Whether to add a watermark (TokenHub `watermark_info`, VOD `LogoAdd`). Both backends.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "kling-video-v4"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Depends on the selected VOD model and scenario."
              },
              "duration": {
                "condition": "Depends on the selected VOD model and scenario."
              },
              "fps": false,
              "generateAudio": {
                "condition": "Depends on the selected VOD model and scenario."
              },
              "inputs": {
                "firstFrame": {
                  "condition": "Depends on the selected VOD model and scenario."
                },
                "image": {
                  "condition": "Depends on the selected VOD model and scenario."
                },
                "lastFrame": {
                  "condition": "Depends on the selected VOD model and scenario."
                },
                "referenceImage": {
                  "condition": "Depends on the selected VOD model and scenario."
                },
                "referenceVideo": {
                  "condition": "Depends on the selected VOD model and scenario."
                },
                "text": {
                  "condition": "Depends on the selected VOD model and scenario."
                }
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "assets": {
                "description": "VOD: materials registered with `CreateAigcMaterial`, referenced by their `asset://` URL. VOD requires assets for images that show real people. Sent after the other file inputs.",
                "support": true
              },
              "audio": {
                "description": "TokenHub Kling: audio track mode. `native` generates audio, `original` keeps the audio of a reference video (omni and motion control), `off` disables audio. Takes precedence over the top-level `generateAudio`.",
                "support": false
              },
              "characterOrientation": {
                "description": "TokenHub Kling motion control: whether the character orientation follows the image reference or the motion reference video. Required by the API for motion control models.",
                "support": false
              },
              "elements": {
                "description": "TokenHub Kling: custom elements (subjects) created through the TokenHub element API. `id` is required by motion control models and lets the prompt reference the element.",
                "support": false
              },
              "enhancePrompt": {
                "description": "VOD: whether to optimize the prompt automatically.",
                "support": true
              },
              "enhanceSwitch": {
                "description": "VOD: whether to upscale output with video enhancement. Tencent enables enhancement by default when the resolution exceeds what the model renders natively.",
                "support": true
              },
              "extInfo": {
                "description": "VOD: reserved field for model-specific parameters, sent as-is.",
                "support": true
              },
              "externalTaskId": {
                "description": "TokenHub Kling: custom task ID, unique within the account.",
                "support": false
              },
              "inputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the input.",
                "support": true
              },
              "inputRegion": {
                "description": "VOD: where input files are stored. Tencent defaults to `Mainland`.",
                "support": true
              },
              "multiShot": {
                "description": "TokenHub Kling: whether a multi-shot prompt produces multi-shot output. Supported by `kling-video-v3` and `kling-video-v3-omni`.",
                "support": false
              },
              "negativePrompt": {
                "description": "VOD: prompt describing what the model should avoid.",
                "support": true
              },
              "offPeak": {
                "description": "VOD: whether to run the task in off-peak mode.",
                "support": true
              },
              "outputComplianceCheck": {
                "description": "VOD: whether to run a compliance check on the output.",
                "support": true
              },
              "personGeneration": {
                "description": "VOD: whether people and faces may be generated.",
                "support": true
              },
              "referenceVideoType": {
                "description": "How reference videos from `inputReferences` are used. `feature` uses them as a feature reference, `base` as a video to edit. Defaults to `feature`. TokenHub Kling omni and VOD Kling.",
                "support": true
              },
              "resolution": {
                "description": "Output resolution tier, sent as-is. Takes precedence over the top-level `resolution`. TokenHub Kling: `720p`, `1080p`, `4k`. VOD: e.g. `720P`, `1080P`, `2K`, `4K` depending on the model. Both backends.",
                "support": true
              },
              "sceneType": {
                "description": "VOD: scenario type, e.g. `motion_control`, `avatar_i2v` or `lip_sync` for Kling.",
                "support": true
              },
              "sessionContext": {
                "description": "VOD: context string passed through to callbacks.",
                "support": true
              },
              "sessionId": {
                "description": "VOD: deduplication identifier. A request that repeats an identifier used within the last three days fails.",
                "support": true
              },
              "tasksPriority": {
                "description": "VOD: task priority from -10 to 10.",
                "support": true
              },
              "voices": {
                "description": "TokenHub Kling omni: voices to use, referenced in the prompt as `@id`.",
                "support": false
              },
              "watermark": {
                "description": "Whether to add a watermark (TokenHub `watermark_info`, VOD `LogoAdd`). Both backends.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "vod/Hailuo/2.3",
          "vod/Kling/2.6",
          "vod/Kling/3.0",
          "vod/Kling/3.0-Omni",
          "vod/Kling/3.0-turbo",
          "vod/VS/2.0",
          "vod/VS/2.0-fast",
          "vod/VS/2.0-mini",
          "vod/VS/2.5",
          "vod/Vidu/q3-pro"
        ]
      }
    ]
    """#
)
