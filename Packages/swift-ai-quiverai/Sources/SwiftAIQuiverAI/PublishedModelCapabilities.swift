import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func quiveraiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/quiverai@2.0.103 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "quiverai",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "animation": false,
              "editing": false,
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 16,
              "sizes": {
                "description": "SVG canvas dimensions are set through attributes; size and aspectRatio are ignored."
              }
            },
            "operation": "image",
            "providerOptions": {
              "attributes": {
                "description": "SVG root attributes requested for generation or vectorization.",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              },
              "autoCrop": {
                "description": "Whether to auto-crop the input image before vectorization. Only used when `operation` is `vectorize`.",
                "support": {
                  "condition": "Vectorize only."
                }
              },
              "instructions": {
                "description": "Extra style guidance for prompt-based generation.",
                "support": {
                  "condition": "Generate only."
                }
              },
              "maxOutputTokens": {
                "description": "Maximum number of output tokens (1 - 65536 for Arrow 2 and 2.5 SVG endpoints). The legacy upper bound of 131072 is retained for other model IDs.",
                "support": true
              },
              "maxReviewSteps": {
                "description": "Maximum number of edit review and redo steps (0-5).",
                "support": false
              },
              "operation": {
                "description": "The operation to perform. Defaults to `generate`. - `generate`: Text-to-SVG generation. Requires `prompt`. - `vectorize`: Convert an input raster image into an SVG. Requires a single image in `prompt.images` / `files`. - `animate`: Animate an input SVG. Requires a single SVG in `prompt.images` / `files`; the text prompt is optional. - `edit`: Edit a single SVG from `prompt.images` using `prompt.text` as the required instruction.",
                "support": {
                  "condition": "Generate and vectorize use image models; animate and edit require an Arrow 2 or 2.5 model, including Telos variants."
                }
              },
              "orchestratorMaxOutputTokens": {
                "description": "Provider orchestrator token budget for SVG editing (1-65536).",
                "support": false
              },
              "presencePenalty": {
                "description": "Presence penalty (-2 to 2).",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort applied to generation or vectorization.",
                "support": true
              },
              "referenceImages": {
                "description": "Optional reference images for SVG editing. Use `prepareQuiverAIImageReference` to convert binary inputs.",
                "support": false
              },
              "shallowMaxOutputTokens": {
                "description": "Provider shallow edit token budget for SVG editing (1-65536).",
                "support": false
              },
              "targetSize": {
                "description": "Target canvas size in pixels for vectorization (128 - 4096). Only used when `operation` is `vectorize`.",
                "support": {
                  "condition": "Vectorize only."
                }
              },
              "temperature": {
                "description": "Sampling temperature (0-2).",
                "support": true
              },
              "topP": {
                "description": "Nucleus sampling top-p (0-1).",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              }
            }
          }
        },
        "modelIDs": [
          "arrow-1",
          "arrow-1.1",
          "arrow-1.1-max"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "animation": true,
              "editing": {
                "condition": "Requires the API key's model inventory to include the svg_edit operation."
              },
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 16,
              "sizes": {
                "description": "SVG canvas dimensions are set through attributes; size and aspectRatio are ignored."
              }
            },
            "operation": "image",
            "providerOptions": {
              "attributes": {
                "description": "SVG root attributes requested for generation or vectorization.",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              },
              "autoCrop": {
                "description": "Whether to auto-crop the input image before vectorization. Only used when `operation` is `vectorize`.",
                "support": {
                  "condition": "Vectorize only."
                }
              },
              "instructions": {
                "description": "Extra style guidance for prompt-based generation.",
                "support": {
                  "condition": "Generate only."
                }
              },
              "maxOutputTokens": {
                "description": "Maximum number of output tokens (1 - 65536 for Arrow 2 and 2.5 SVG endpoints). The legacy upper bound of 131072 is retained for other model IDs.",
                "support": true
              },
              "maxReviewSteps": {
                "description": "Maximum number of edit review and redo steps (0-5).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "operation": {
                "description": "The operation to perform. Defaults to `generate`. - `generate`: Text-to-SVG generation. Requires `prompt`. - `vectorize`: Convert an input raster image into an SVG. Requires a single image in `prompt.images` / `files`. - `animate`: Animate an input SVG. Requires a single SVG in `prompt.images` / `files`; the text prompt is optional. - `edit`: Edit a single SVG from `prompt.images` using `prompt.text` as the required instruction.",
                "support": {
                  "condition": "Generate and vectorize use image models; animate and edit require an Arrow 2 or 2.5 model, including Telos variants."
                }
              },
              "orchestratorMaxOutputTokens": {
                "description": "Provider orchestrator token budget for SVG editing (1-65536).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "presencePenalty": {
                "description": "Presence penalty (-2 to 2).",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort applied to generation or vectorization.",
                "support": true
              },
              "referenceImages": {
                "description": "Optional reference images for SVG editing. Use `prepareQuiverAIImageReference` to convert binary inputs.",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "shallowMaxOutputTokens": {
                "description": "Provider shallow edit token budget for SVG editing (1-65536).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "targetSize": {
                "description": "Target canvas size in pixels for vectorization (128 - 4096). Only used when `operation` is `vectorize`.",
                "support": {
                  "condition": "Vectorize only."
                }
              },
              "temperature": {
                "description": "Sampling temperature (0-2).",
                "support": true
              },
              "topP": {
                "description": "Nucleus sampling top-p (0-1).",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              }
            }
          },
          "responses": {
            "capabilities": {
              "inputs": {
                "audio": "unknown",
                "image": "unknown"
              },
              "objectGeneration": false,
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": "unknown",
                "topP": "unknown"
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "reasoningEffort": {
                "description": "Controls the amount of reasoning used by the model.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Requests the model's safe reasoning summary.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "arrow-2",
          "arrow-2-telos"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "animation": true,
              "editing": {
                "condition": "Requires the API key's model inventory to include the svg_edit operation."
              },
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 16,
              "sizes": {
                "description": "SVG canvas dimensions are set through attributes; size and aspectRatio are ignored."
              }
            },
            "operation": "image",
            "providerOptions": {
              "attributes": {
                "description": "SVG root attributes requested for generation or vectorization.",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              },
              "autoCrop": {
                "description": "Whether to auto-crop the input image before vectorization. Only used when `operation` is `vectorize`.",
                "support": {
                  "condition": "Vectorize only."
                }
              },
              "instructions": {
                "description": "Extra style guidance for prompt-based generation.",
                "support": {
                  "condition": "Generate only."
                }
              },
              "maxOutputTokens": {
                "description": "Maximum number of output tokens (1 - 65536 for Arrow 2 and 2.5 SVG endpoints). The legacy upper bound of 131072 is retained for other model IDs.",
                "support": true
              },
              "maxReviewSteps": {
                "description": "Maximum number of edit review and redo steps (0-5).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "operation": {
                "description": "The operation to perform. Defaults to `generate`. - `generate`: Text-to-SVG generation. Requires `prompt`. - `vectorize`: Convert an input raster image into an SVG. Requires a single image in `prompt.images` / `files`. - `animate`: Animate an input SVG. Requires a single SVG in `prompt.images` / `files`; the text prompt is optional. - `edit`: Edit a single SVG from `prompt.images` using `prompt.text` as the required instruction.",
                "support": {
                  "condition": "Generate and vectorize use image models; animate and edit require an Arrow 2 or 2.5 model, including Telos variants."
                }
              },
              "orchestratorMaxOutputTokens": {
                "description": "Provider orchestrator token budget for SVG editing (1-65536).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "presencePenalty": {
                "description": "Presence penalty (-2 to 2).",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              },
              "reasoningEffort": {
                "description": "Reasoning effort applied to generation or vectorization.",
                "support": true
              },
              "referenceImages": {
                "description": "Optional reference images for SVG editing. Use `prepareQuiverAIImageReference` to convert binary inputs.",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "shallowMaxOutputTokens": {
                "description": "Provider shallow edit token budget for SVG editing (1-65536).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "targetSize": {
                "description": "Target canvas size in pixels for vectorization (128 - 4096). Only used when `operation` is `vectorize`.",
                "support": {
                  "condition": "Vectorize only."
                }
              },
              "temperature": {
                "description": "Sampling temperature (0-2).",
                "support": true
              },
              "topP": {
                "description": "Nucleus sampling top-p (0-1).",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              }
            }
          },
          "responses": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": false,
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": "unknown",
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
              "reasoningEffort": {
                "description": "Controls the amount of reasoning used by the model.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Requests the model's safe reasoning summary.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "arrow-2.5"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "animation": true,
              "editing": {
                "condition": "Requires the API key's model inventory to include the svg_edit operation."
              },
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 16,
              "sizes": {
                "description": "SVG canvas dimensions are set through attributes; size and aspectRatio are ignored."
              }
            },
            "operation": "image",
            "providerOptions": {
              "attributes": {
                "description": "SVG root attributes requested for generation or vectorization.",
                "support": {
                  "condition": "Generate and vectorize only."
                }
              },
              "autoCrop": {
                "description": "Whether to auto-crop the input image before vectorization. Only used when `operation` is `vectorize`.",
                "support": {
                  "condition": "Vectorize only."
                }
              },
              "instructions": {
                "description": "Extra style guidance for prompt-based generation.",
                "support": {
                  "condition": "Generate only."
                }
              },
              "maxOutputTokens": {
                "description": "Maximum number of output tokens (1 - 65536 for Arrow 2 and 2.5 SVG endpoints). The legacy upper bound of 131072 is retained for other model IDs.",
                "support": true
              },
              "maxReviewSteps": {
                "description": "Maximum number of edit review and redo steps (0-5).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "operation": {
                "description": "The operation to perform. Defaults to `generate`. - `generate`: Text-to-SVG generation. Requires `prompt`. - `vectorize`: Convert an input raster image into an SVG. Requires a single image in `prompt.images` / `files`. - `animate`: Animate an input SVG. Requires a single SVG in `prompt.images` / `files`; the text prompt is optional. - `edit`: Edit a single SVG from `prompt.images` using `prompt.text` as the required instruction.",
                "support": {
                  "condition": "Generate and vectorize use image models; animate and edit require an Arrow 2 or 2.5 model, including Telos variants."
                }
              },
              "orchestratorMaxOutputTokens": {
                "description": "Provider orchestrator token budget for SVG editing (1-65536).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "presencePenalty": {
                "description": "Presence penalty (-2 to 2).",
                "support": false
              },
              "reasoningEffort": {
                "description": "Reasoning effort applied to generation or vectorization.",
                "support": true
              },
              "referenceImages": {
                "description": "Optional reference images for SVG editing. Use `prepareQuiverAIImageReference` to convert binary inputs.",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "shallowMaxOutputTokens": {
                "description": "Provider shallow edit token budget for SVG editing (1-65536).",
                "support": {
                  "condition": "Edit only, with SVG editing enabled for the API key."
                }
              },
              "targetSize": {
                "description": "Target canvas size in pixels for vectorization (128 - 4096). Only used when `operation` is `vectorize`.",
                "support": {
                  "condition": "Vectorize only."
                }
              },
              "temperature": {
                "description": "Sampling temperature (0-2).",
                "support": false
              },
              "topP": {
                "description": "Nucleus sampling top-p (0-1).",
                "support": false
              }
            }
          },
          "responses": {
            "capabilities": {
              "inputs": {
                "audio": false,
                "image": true
              },
              "objectGeneration": false,
              "reasoning": {
                "efforts": [
                  "low",
                  "medium",
                  "high",
                  "xhigh"
                ],
                "support": true
              },
              "sampling": {
                "logprobs": "unknown",
                "temperature": false,
                "topP": false
              },
              "tools": {
                "streaming": true,
                "usage": true
              }
            },
            "operation": "language",
            "providerOptions": {
              "reasoningEffort": {
                "description": "Controls the amount of reasoning used by the model.",
                "support": true
              },
              "reasoningSummary": {
                "description": "Requests the model's safe reasoning summary.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "arrow-2.5-telos"
        ]
      }
    ]
    """#
)
