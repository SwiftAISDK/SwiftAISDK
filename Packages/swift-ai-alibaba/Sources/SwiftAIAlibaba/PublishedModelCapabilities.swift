import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func alibabaModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/alibaba@2.0.104 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "alibaba",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "audioMode": "Optional",
              "duration": true,
              "durationRange": "2-45s",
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
              "resolutionTiers": [
                "480P",
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": true
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": true
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": true
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": true
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": true
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": false
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "happywan",
          "happywan-prime",
          "happywan-prime-us"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": "unknown"
              },
              "objectGeneration": true,
              "reasoning": {
                "portableEfforts": [],
                "preserved": false,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": true,
                "topP": true
              },
              "structuredOutput": {
                "jsonSchema": false
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "enableThinking": {
                "description": "Enable thinking/reasoning mode for supported models. When enabled, the model generates reasoning content before the response.",
                "support": "unknown"
              },
              "parallelToolCalls": {
                "description": "Whether to enable parallel function calling during tool use.",
                "support": true
              },
              "preserveThinking": {
                "description": "Whether to preserve reasoning from previous assistant messages. When enabled, historical reasoning is sent separately as `reasoning_content` and Alibaba receives `preserve_thinking: true`. Defaults to `true` for models that support preserved thinking; set to `false` to opt out.",
                "support": false
              },
              "promptCacheOptions": {
                "description": "Request-level prompt cache settings, sent as `prompt_cache_options`. `mode: implicit` places an automatic cache breakpoint at the end of the input; `mode: explicit` caches only at `cacheControl` breakpoints. `ttl` (`5m` or `1h`, default `5m`) applies to every breakpoint in the request.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort level, sent as `reasoning_effort` as given: `none`, `minimal`, `low`, `medium`, `high`, `xhigh`, or `max`. Some models reject values they do not support, and some reject it together with `thinkingBudget`. `none` disables thinking on models that can turn it off.",
                "support": "unknown"
              },
              "thinkingBudget": {
                "description": "Maximum number of reasoning tokens to generate.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "qwen-coder",
          "qwen-flash",
          "qwen-plus",
          "qwen-plus-latest",
          "qwen-turbo",
          "qwen-turbo-latest",
          "qwen3-14b",
          "qwen3-235b-a22b",
          "qwen3-235b-a22b-thinking-2507",
          "qwen3-30b-a3b",
          "qwen3-30b-a3b-thinking-2507",
          "qwen3-32b",
          "qwen3-coder-flash",
          "qwen3-coder-plus",
          "qwen3-max",
          "qwen3-max-preview",
          "qwen3-next-80b-a3b-thinking",
          "qwq-32b",
          "qwq-plus",
          "qwq-plus-latest"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": "unknown"
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "portableEfforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "preserved": true,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": true,
                "topP": true
              },
              "structuredOutput": {
                "jsonSchema": true
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "enableThinking": {
                "description": "Enable thinking/reasoning mode for supported models. When enabled, the model generates reasoning content before the response.",
                "support": "unknown"
              },
              "parallelToolCalls": {
                "description": "Whether to enable parallel function calling during tool use.",
                "support": true
              },
              "preserveThinking": {
                "description": "Whether to preserve reasoning from previous assistant messages. When enabled, historical reasoning is sent separately as `reasoning_content` and Alibaba receives `preserve_thinking: true`. Defaults to `true` for models that support preserved thinking; set to `false` to opt out.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Request-level prompt cache settings, sent as `prompt_cache_options`. `mode: implicit` places an automatic cache breakpoint at the end of the input; `mode: explicit` caches only at `cacheControl` breakpoints. `ttl` (`5m` or `1h`, default `5m`) applies to every breakpoint in the request.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort level, sent as `reasoning_effort` as given: `none`, `minimal`, `low`, `medium`, `high`, `xhigh`, or `max`. Some models reject values they do not support, and some reject it together with `thinkingBudget`. `none` disables thinking on models that can turn it off.",
                "support": "unknown"
              },
              "thinkingBudget": {
                "description": "Maximum number of reasoning tokens to generate.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "qwen3.7-max"
        ]
      },
      {
        "endpoints": {
          "chat": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": "unknown"
              },
              "objectGeneration": true,
              "reasoning": {
                "efforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "portableEfforts": [
                  "none",
                  "minimal",
                  "low",
                  "medium",
                  "high",
                  "xhigh",
                  "max"
                ],
                "preserved": true,
                "support": "unknown"
              },
              "sampling": {
                "logprobs": false,
                "temperature": true,
                "topP": true
              },
              "structuredOutput": {
                "jsonSchema": true
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "enableThinking": {
                "description": "Enable thinking/reasoning mode for supported models. When enabled, the model generates reasoning content before the response.",
                "support": "unknown"
              },
              "parallelToolCalls": {
                "description": "Whether to enable parallel function calling during tool use.",
                "support": true
              },
              "preserveThinking": {
                "description": "Whether to preserve reasoning from previous assistant messages. When enabled, historical reasoning is sent separately as `reasoning_content` and Alibaba receives `preserve_thinking: true`. Defaults to `true` for models that support preserved thinking; set to `false` to opt out.",
                "support": true
              },
              "promptCacheOptions": {
                "description": "Request-level prompt cache settings, sent as `prompt_cache_options`. `mode: implicit` places an automatic cache breakpoint at the end of the input; `mode: explicit` caches only at `cacheControl` breakpoints. `ttl` (`5m` or `1h`, default `5m`) applies to every breakpoint in the request.",
                "support": "unknown"
              },
              "reasoningEffort": {
                "description": "Reasoning effort level, sent as `reasoning_effort` as given: `none`, `minimal`, `low`, `medium`, `high`, `xhigh`, or `max`. Some models reject values they do not support, and some reject it together with `thinkingBudget`. `none` disables thinking on models that can turn it off.",
                "support": "unknown"
              },
              "thinkingBudget": {
                "description": "Maximum number of reasoning tokens to generate.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "qwen4-max"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": true,
              "defaultDimensions": 1024,
              "dimensions": [
                512,
                768,
                1024
              ],
              "maxEmbeddingsPerCall": 10,
              "supportsParallelCalls": false
            },
            "operation": "embedding",
            "providerOptions": {
              "dimension": {
                "description": "The dimension of the output embedding vectors. Defaults to 1024. `text-embedding-v4` also supports 1536 and 2048 dimensions.",
                "support": true
              },
              "outputType": {
                "description": "The output vector type. Defaults to `dense`. Sparse-only output is not supported by the AI SDK embedding interface, which requires dense number arrays.",
                "support": true
              },
              "textType": {
                "description": "Differentiates query text from document text for asymmetric retrieval tasks. Defaults to `document`.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "text-embedding-v3"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": true,
              "defaultDimensions": 1024,
              "dimensions": [
                64,
                128,
                256,
                512,
                768,
                1024,
                1536,
                2048
              ],
              "maxEmbeddingsPerCall": 10,
              "supportsParallelCalls": false
            },
            "operation": "embedding",
            "providerOptions": {
              "dimension": {
                "description": "The dimension of the output embedding vectors. Defaults to 1024. `text-embedding-v4` also supports 1536 and 2048 dimensions.",
                "support": true
              },
              "outputType": {
                "description": "The output vector type. Defaults to `dense`. Sparse-only output is not supported by the AI SDK embedding interface, which requires dense number arrays.",
                "support": true
              },
              "textType": {
                "description": "Differentiates query text from document text for asymmetric retrieval tasks. Defaults to `document`.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "text-embedding-v4"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "audioMode": "Yes",
              "duration": true,
              "durationRange": "5s, 10s",
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "resolutionTiers": [
                "480P",
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": true
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": false
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": false
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": false
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": true
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan2.5-t2v-preview"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "audioMode": "Yes",
              "duration": true,
              "durationRange": "2-15s",
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "resolutionTiers": [
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": true
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": false
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": false
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": false
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": true
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan2.6-i2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "audioMode": "Optional",
              "duration": true,
              "durationRange": "2-15s",
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": true,
                "image": true,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "resolutionTiers": [
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": true
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": false
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": false
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": false
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": true
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan2.6-i2v-flash"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "audioMode": "Yes",
              "duration": true,
              "durationRange": "2-10s",
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": true,
                "referenceVideo": true,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "resolutionTiers": [
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": true
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": false
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": false
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": false
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": true
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan2.6-r2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "audioMode": "Optional",
              "duration": true,
              "durationRange": "2-10s",
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": true,
                "referenceVideo": true,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "resolutionTiers": [
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": true
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": false
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": false
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": false
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": true
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan2.6-r2v-flash"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "audioMode": "Yes",
              "duration": true,
              "durationRange": "2-15s",
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "resolutionTiers": [
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": true
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": false
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": false
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": false
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": false
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": true
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan2.6-t2v"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "audioMode": "Yes",
              "duration": true,
              "durationRange": "2-10s (with video ref), 2-15s",
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": true,
                "image": false,
                "lastFrame": false,
                "referenceImage": true,
                "referenceVideo": true,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "resolutionTiers": [
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": false
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": true
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": true
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": false
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": false
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": false
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan2.7-r2v",
          "wan2.7-r2v-2026-06-12"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
              "audioMode": "Yes",
              "duration": true,
              "durationRange": "2-15s",
              "fps": false,
              "generateAudio": true,
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "resolutionTiers": [
                "720P",
                "1080P"
              ],
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": false
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": true
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": false
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": true
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": false
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": false
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": false
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan2.7-t2v",
          "wan2.7-t2v-2026-06-12"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": true,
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
              "seed": true
            },
            "operation": "video",
            "providerOptions": {
              "audio": {
                "description": "Enable audio generation (wan2.6 I2V/R2V and wan3 models; wan2.7 models always generate audio). Defaults to true on wan3.",
                "support": true
              },
              "audioUrl": {
                "description": "URL to audio file for audio-video sync (WAV/MP3, 3-30s, max 15MB).",
                "support": true
              },
              "media": {
                "description": "Explicit media array (wan2.7 and wan3 models). Overrides the automatic mapping from `inputReferences` and `frameImages`. Use `Image 1`, `Video 1`, etc. in prompts to reference media items (images, videos, and audio are counted separately, in array order). `reference_audio`, `file`, and `link` are wan3-only. `file` and `link` have no top-level call option, so they can only be passed here; audio references can also be passed as `inputReferences` with an `audio/*` media type. wan3 also rejects mixing `reference_*`/`file`/`link` with `first_frame`/`last_frame`.",
                "support": true
              },
              "negativePrompt": {
                "description": "Negative prompt to specify what to avoid (max 500 chars).",
                "support": true
              },
              "outputFormat": {
                "description": "Output container for wan3 models such as HappyWan. Defaults to `mp4`.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "Polling interval in milliseconds. Defaults to 5000 (5 seconds).",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum wait time in milliseconds for video generation. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "promptExtend": {
                "description": "Enable prompt extension/rewriting for better generation. Defaults to true.",
                "support": true
              },
              "ratio": {
                "description": "Aspect ratio (wan2.7 text-to-video and reference-to-video models, and every wan3 generation). `adaptive` and `21:9` are wan3-only, and `adaptive` is its default.",
                "support": true
              },
              "referenceTaskType": {
                "description": "Task type for wan3 models such as HappyWan. `auto` (the default) infers the task from the media. `edit` changes an input video and requires `ratio: 'adaptive'` and `duration: -1`. `extend` continues an input video and requires `ratio: 'adaptive'`. Text-to-video and image-to-video requests must use `auto`.",
                "support": true
              },
              "referenceUrls": {
                "description": "Reference URLs for reference-to-video mode (wan2.6 models). Array of URLs to images (0-5) and/or videos (0-3), max 5 total. Use character identifiers (character1, character2) in prompts to reference them.",
                "support": {
                  "condition": "Reference-to-video generation using the legacy media protocol."
                }
              },
              "returnLastFrame": {
                "description": "Return the last frame of the generated video as a JPEG (wan3 models such as HappyWan). Its URL is returned as `providerMetadata.alibaba.lastFrameUrl`. Defaults to false.",
                "support": true
              },
              "shotType": {
                "description": "Shot type: 'single' for single-shot or 'multi' for multi-shot narrative (wan2.6 and earlier; wan2.7 models describe shot structure in the prompt).",
                "support": false
              },
              "watermark": {
                "description": "Whether to add watermark to generated video. Defaults to false.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wan3.0-video"
        ]
      }
    ]
    """#
)
