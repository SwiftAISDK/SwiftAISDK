import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func falModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/fal@3.0.91 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "fal",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "bria/text-to-image/3.2",
          "fal-ai/bria/text-to-image/base",
          "fal-ai/bria/text-to-image/fast",
          "fal-ai/bria/text-to-image/hd",
          "fal-ai/flux-kontext-lora/text-to-image",
          "fal-ai/wan/v2.2-5b/text-to-image"
        ]
      },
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
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/aura-sr",
          "fal-ai/bria/background/remove",
          "fal-ai/bria/eraser",
          "fal-ai/bria/product-shot",
          "fal-ai/bria/reimagine",
          "fal-ai/ccsr",
          "fal-ai/clarity-upscaler",
          "fal-ai/creative-upscaler",
          "fal-ai/esrgan",
          "fal-ai/fashn/tryon/v1.6",
          "fal-ai/flux-general",
          "fal-ai/flux-general/differential-diffusion",
          "fal-ai/flux-general/rf-inversion",
          "fal-ai/flux-pro/v1.1",
          "fal-ai/flux-pro/v1.1-ultra",
          "fal-ai/flux-pro/v1.1-ultra-finetuned",
          "fal-ai/flux-pro/v1.1-ultra/redux",
          "fal-ai/flux-pro/v1.1/redux",
          "fal-ai/flux/dev/redux",
          "fal-ai/flux/krea",
          "fal-ai/flux/krea/redux",
          "fal-ai/flux/schnell",
          "fal-ai/flux/schnell/redux",
          "fal-ai/ideogram/character/edit",
          "fal-ai/ideogram/character/remix",
          "fal-ai/imagen4/preview",
          "fal-ai/luma-photon",
          "fal-ai/luma-photon/flash",
          "fal-ai/object-removal",
          "fal-ai/sana/sprint",
          "fal-ai/sana/v1.5/1.6b",
          "fal-ai/sana/v1.5/4.8b",
          "fal-ai/sky-raccoon"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Dreamina showcases superior picture effects with improvements in aesthetics, precise and diverse styles, and rich details",
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/bytedance/dreamina/v3.1/text-to-image"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "description": "Directly generates realistic dialogue from transcripts with audio conditioning for emotion control. Produces natural nonverbals like laughter and throat clearing",
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "audio_setting": {
                "description": "audio_setting",
                "support": "unknown"
              },
              "language_boost": {
                "description": "language_boost",
                "support": "unknown"
              },
              "pronunciation_dict": {
                "description": "pronunciation_dict",
                "support": "unknown"
              },
              "voice_setting": {
                "description": "voice_setting",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/dia-tts"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "description": "Clone dialog voices from a sample audio and generate dialogs from text prompts",
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "audio_setting": {
                "description": "audio_setting",
                "support": "unknown"
              },
              "language_boost": {
                "description": "language_boost",
                "support": "unknown"
              },
              "pronunciation_dict": {
                "description": "pronunciation_dict",
                "support": "unknown"
              },
              "voice_setting": {
                "description": "voice_setting",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/dia-tts/voice-clone"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/flux-2/edit",
          "fal-ai/flux-general/image-to-image",
          "fal-ai/flux-lora/image-to-image",
          "fal-ai/flux/dev/image-to-image",
          "fal-ai/flux/krea/image-to-image",
          "fal-ai/recraft/v3/image-to-image"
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
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/flux-general/inpainting",
          "fal-ai/flux-lora/inpainting"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Super fast endpoint for FLUX.1 with LoRA support",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/flux-lora"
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
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/flux-pro/kontext"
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
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/flux-pro/kontext/max"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "FLUX.1 [dev] model for high-quality image generation",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/flux/dev"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Generate consistent character appearances across multiple images. Maintain facial features, proportions, and distinctive traits",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/ideogram/character"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "description": "Generate speech from text prompts and different voices",
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "audio_setting": {
                "description": "audio_setting",
                "support": "unknown"
              },
              "language_boost": {
                "description": "language_boost",
                "support": "unknown"
              },
              "pronunciation_dict": {
                "description": "pronunciation_dict",
                "support": "unknown"
              },
              "voice_setting": {
                "description": "voice_setting",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/minimax/speech-02-hd"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "description": "Generate fast speech from text prompts and different voices",
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "audio_setting": {
                "description": "audio_setting",
                "support": "unknown"
              },
              "language_boost": {
                "description": "language_boost",
                "support": "unknown"
              },
              "pronunciation_dict": {
                "description": "pronunciation_dict",
                "support": "unknown"
              },
              "voice_setting": {
                "description": "voice_setting",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/minimax/speech-02-turbo"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "description": "Clone a voice from a sample audio and generate speech from text prompts",
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "audio_setting": {
                "description": "audio_setting",
                "support": "unknown"
              },
              "language_boost": {
                "description": "language_boost",
                "support": "unknown"
              },
              "pronunciation_dict": {
                "description": "pronunciation_dict",
                "support": "unknown"
              },
              "voice_setting": {
                "description": "voice_setting",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/minimax/voice-clone"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "description": "Design a personalized voice from a text description and generate speech from text prompts",
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "audio_setting": {
                "description": "audio_setting",
                "support": "unknown"
              },
              "language_boost": {
                "description": "language_boost",
                "support": "unknown"
              },
              "pronunciation_dict": {
                "description": "pronunciation_dict",
                "support": "unknown"
              },
              "voice_setting": {
                "description": "voice_setting",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/minimax/voice-design"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Unified image generation model for Image Editing, Personalized Image Generation, Virtual Try-On, Multi Person Generation and more",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/omnigen-v2"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Qwen-Image foundation model with significant advances in complex text rendering and precise image editing",
              "fileInput": "unknown",
              "maskInput": "unknown",
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/qwen-image"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "SOTA in image generation with vector art and brand style capabilities",
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/recraft/v3/text-to-image"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "High-resolution, photorealistic images with fine-grained detail",
              "fileInput": false,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "acceleration": {
                "description": "acceleration",
                "support": "unknown"
              },
              "enableSafetyChecker": {
                "description": "enableSafetyChecker",
                "support": "unknown"
              },
              "enable_safety_checker": {
                "description": "enable_safety_checker",
                "support": "unknown"
              },
              "guidanceScale": {
                "description": "guidanceScale",
                "support": "unknown"
              },
              "guidance_scale": {
                "description": "guidance_scale",
                "support": "unknown"
              },
              "imageUrl": {
                "description": "imageUrl",
                "support": "unknown"
              },
              "image_url": {
                "description": "image_url",
                "support": "unknown"
              },
              "maskUrl": {
                "description": "maskUrl",
                "support": "unknown"
              },
              "mask_url": {
                "description": "mask_url",
                "support": "unknown"
              },
              "numInferenceSteps": {
                "description": "numInferenceSteps",
                "support": "unknown"
              },
              "num_inference_steps": {
                "description": "num_inference_steps",
                "support": "unknown"
              },
              "outputFormat": {
                "description": "outputFormat",
                "support": "unknown"
              },
              "output_format": {
                "description": "output_format",
                "support": "unknown"
              },
              "safetyTolerance": {
                "description": "safetyTolerance",
                "support": "unknown"
              },
              "safety_tolerance": {
                "description": "safety_tolerance",
                "support": "unknown"
              },
              "strength": {
                "description": "strength",
                "support": "unknown"
              },
              "syncMode": {
                "description": "syncMode",
                "support": "unknown"
              },
              "sync_mode": {
                "description": "sync_mode",
                "support": "unknown"
              },
              "useMultipleImages": {
                "description": "When true, converts multiple input images to `image_urls` array instead of `image_url` string.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "fal-ai/wan/v2.2-a14b/text-to-image"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": {
                "condition": "Supported by the selected model endpoint."
              },
              "duration": {
                "condition": "Supported by the selected model endpoint."
              },
              "fps": false,
              "generateAudio": false,
              "inputs": {
                "firstFrame": false,
                "image": {
                  "condition": "Supported by the selected model endpoint."
                },
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": false,
                "text": true
              },
              "resolution": {
                "condition": "Configured with providerOptions.fal.resolution."
              },
              "seed": {
                "condition": "Supported by the selected model endpoint."
              }
            },
            "operation": "video",
            "providerOptions": {
              "loop": {
                "description": "loop",
                "support": "unknown"
              },
              "motionStrength": {
                "description": "motionStrength",
                "support": "unknown"
              },
              "negativePrompt": {
                "description": "negativePrompt",
                "support": "unknown"
              },
              "promptOptimizer": {
                "description": "promptOptimizer",
                "support": "unknown"
              },
              "resolution": {
                "description": "resolution",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "hunyuan-video",
          "luma-dream-machine",
          "luma-ray-2",
          "luma-ray-2-flash",
          "minimax-video",
          "minimax-video-01"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "description": "Generate expressive, natural speech with Resemble AI's Chatterbox. Features unique emotion control, instant voice cloning from short audio, and built-in watermarking",
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "audio_setting": {
                "description": "audio_setting",
                "support": "unknown"
              },
              "language_boost": {
                "description": "language_boost",
                "support": "unknown"
              },
              "pronunciation_dict": {
                "description": "pronunciation_dict",
                "support": "unknown"
              },
              "voice_setting": {
                "description": "voice_setting",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "resemble-ai/chatterboxhd/text-to-speech"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": true,
              "segments": true,
              "streaming": false,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "batchSize": {
                "description": "Default value: 64",
                "support": "unknown"
              },
              "chunkLevel": {
                "description": "Level of the chunks to return. Either segment or word. Default value: \"segment\"",
                "support": "unknown"
              },
              "diarize": {
                "description": "Whether to diarize the audio file. Defaults to true.",
                "support": "unknown"
              },
              "language": {
                "description": "Language of the audio file. If set to null, the language will be automatically detected. Defaults to null. If translate is selected as the task, the audio will be translated to English, regardless of the language selected.",
                "support": "unknown"
              },
              "numSpeakers": {
                "description": "Number of speakers in the audio file. Defaults to null. If not provided, the number of speakers will be automatically detected.",
                "support": "unknown"
              },
              "version": {
                "description": "Version of the model to use. All of the models are the Whisper large variant. Default value: \"3\"",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "whisper",
          "wizper"
        ]
      }
    ]
    """#
)
