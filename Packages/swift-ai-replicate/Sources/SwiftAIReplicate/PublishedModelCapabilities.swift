import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func replicateModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/replicate@3.0.91 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "replicate",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance_scale": {
                "description": "Guidance scale for classifier-free guidance. Higher values make the output more closely match the prompt.",
                "support": "unknown"
              },
              "maxPollAttempts": {
                "description": "Maximum number of polling attempts before giving up. Defaults to 240 attempts.",
                "support": "unknown"
              },
              "maxWaitTimeInSeconds": {
                "description": "Maximum time in seconds to wait for the prediction to complete in sync mode. By default, Replicate uses sync mode with a 60-second timeout. - When not specified: Uses default 60-second sync wait (`prefer: wait`) - When set to a positive number: Uses that duration (`prefer: wait=N`)",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid in the generation.",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "Number of denoising steps. More steps = higher quality but slower.",
                "support": "unknown"
              },
              "output_format": {
                "description": "Output image format.",
                "support": "unknown"
              },
              "output_quality": {
                "description": "Output image quality (1-100). Only applies to jpg and webp.",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "Interval in milliseconds between polling attempts when the prediction does not complete within the synchronous wait duration. Defaults to 500 milliseconds.",
                "support": "unknown"
              },
              "strength": {
                "description": "Strength of the transformation for img2img (0-1). Lower values keep more of the original image.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/flux-1.1-pro",
          "black-forest-labs/flux-1.1-pro-ultra",
          "black-forest-labs/flux-dev",
          "black-forest-labs/flux-pro",
          "black-forest-labs/flux-schnell",
          "bytedance/sdxl-lightning-4step",
          "fofr/aura-flow",
          "fofr/latent-consistency-model",
          "fofr/realvisxl-v3-multi-controlnet-lora",
          "fofr/sdxl-emoji",
          "fofr/sdxl-multi-controlnet-lora",
          "ideogram-ai/ideogram-v2",
          "ideogram-ai/ideogram-v2-turbo",
          "lucataco/dreamshaper-xl-turbo",
          "lucataco/open-dalle-v1.1",
          "lucataco/realvisxl-v2.0",
          "lucataco/realvisxl2-lcm",
          "luma/photon",
          "luma/photon-flash",
          "nvidia/sana",
          "playgroundai/playground-v2.5-1024px-aesthetic",
          "recraft-ai/recraft-v3",
          "recraft-ai/recraft-v3-svg",
          "stability-ai/stable-diffusion-3.5-large",
          "stability-ai/stable-diffusion-3.5-large-turbo",
          "stability-ai/stable-diffusion-3.5-medium",
          "tstramer/material-diffusion"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 8,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance_scale": {
                "description": "Guidance scale for classifier-free guidance. Higher values make the output more closely match the prompt.",
                "support": "unknown"
              },
              "maxPollAttempts": {
                "description": "Maximum number of polling attempts before giving up. Defaults to 240 attempts.",
                "support": "unknown"
              },
              "maxWaitTimeInSeconds": {
                "description": "Maximum time in seconds to wait for the prediction to complete in sync mode. By default, Replicate uses sync mode with a 60-second timeout. - When not specified: Uses default 60-second sync wait (`prefer: wait`) - When set to a positive number: Uses that duration (`prefer: wait=N`)",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid in the generation.",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "Number of denoising steps. More steps = higher quality but slower.",
                "support": "unknown"
              },
              "output_format": {
                "description": "Output image format.",
                "support": "unknown"
              },
              "output_quality": {
                "description": "Output image quality (1-100). Only applies to jpg and webp.",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "Interval in milliseconds between polling attempts when the prediction does not complete within the synchronous wait duration. Defaults to 500 milliseconds.",
                "support": "unknown"
              },
              "strength": {
                "description": "Strength of the transformation for img2img (0-1). Lower values keep more of the original image.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/flux-2-dev",
          "black-forest-labs/flux-2-pro"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": true,
              "maskInput": true,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "guidance_scale": {
                "description": "Guidance scale for classifier-free guidance. Higher values make the output more closely match the prompt.",
                "support": "unknown"
              },
              "maxPollAttempts": {
                "description": "Maximum number of polling attempts before giving up. Defaults to 240 attempts.",
                "support": "unknown"
              },
              "maxWaitTimeInSeconds": {
                "description": "Maximum time in seconds to wait for the prediction to complete in sync mode. By default, Replicate uses sync mode with a 60-second timeout. - When not specified: Uses default 60-second sync wait (`prefer: wait`) - When set to a positive number: Uses that duration (`prefer: wait=N`)",
                "support": "unknown"
              },
              "negative_prompt": {
                "description": "Negative prompt to guide what to avoid in the generation.",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "Number of denoising steps. More steps = higher quality but slower.",
                "support": "unknown"
              },
              "output_format": {
                "description": "Output image format.",
                "support": "unknown"
              },
              "output_quality": {
                "description": "Output image quality (1-100). Only applies to jpg and webp.",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "Interval in milliseconds between polling attempts when the prediction does not complete within the synchronous wait duration. Defaults to 500 milliseconds.",
                "support": "unknown"
              },
              "strength": {
                "description": "Strength of the transformation for img2img (0-1). Lower values keep more of the original image.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "black-forest-labs/flux-fill-dev",
          "black-forest-labs/flux-fill-pro"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported by the selected model."
              },
              "duration": {
                "condition": "Supported by the selected model."
              },
              "fps": {
                "condition": "Supported by the selected model."
              },
              "generateAudio": false,
              "inputs": {
                "firstFrame": false,
                "image": {
                  "condition": "Supported by the selected model."
                },
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "resolution": {
                "condition": "Supported by the selected model."
              },
              "seed": {
                "condition": "Supported by the selected model."
              }
            },
            "operation": "video",
            "providerOptions": {
              "cond_aug": {
                "description": "cond_aug",
                "support": "unknown"
              },
              "decoding_t": {
                "description": "decoding_t",
                "support": "unknown"
              },
              "frames_per_second": {
                "description": "frames_per_second",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "Guidance scale for classifier-free guidance. Higher values make the output more closely match the prompt.",
                "support": "unknown"
              },
              "maxWaitTimeInSeconds": {
                "description": "Maximum time in seconds to wait for the prediction to complete in sync mode. By default, Replicate uses sync mode with a 60-second timeout. - When not specified: Uses default 60-second sync wait (`prefer: wait`) - When set to a positive number: Uses that duration (`prefer: wait=N`)",
                "support": "unknown"
              },
              "motion_bucket_id": {
                "description": "motion_bucket_id",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "Number of denoising steps. More steps = higher quality but slower.",
                "support": "unknown"
              },
              "pollIntervalMs": {
                "description": "pollIntervalMs",
                "support": "unknown"
              },
              "pollTimeoutMs": {
                "description": "pollTimeoutMs",
                "support": "unknown"
              },
              "prompt_optimizer": {
                "description": "prompt_optimizer",
                "support": "unknown"
              },
              "sizing_strategy": {
                "description": "sizing_strategy",
                "support": "unknown"
              },
              "video_length": {
                "description": "video_length",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "minimax/video-01",
          "minimax/video-01:6c1e4171-288a-4ca2-a738-894f0e87699d",
          "stability-ai/stable-video-diffusion:3f0457e4619daac51203dedb472816fd4af51f3149fa7a9e0b5ffcf1b8172438"
        ]
      }
    ]
    """#
)
