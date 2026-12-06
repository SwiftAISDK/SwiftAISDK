import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func topazModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/topaz@3.0.35 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "topaz",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "duration": false,
              "fps": true,
              "generateAudio": false,
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": true,
                "text": false
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "additionalFilters": {
                "description": "Extra `filters[]` entries to send alongside the model's own filter, e.g. a frame-interpolation filter. Each entry must include a `model` key.",
                "support": true
              },
              "auto": {
                "description": "Proteus: parameter estimation mode.",
                "support": true
              },
              "blur": {
                "description": "Proteus: sharpening, -1 to 1.",
                "support": true
              },
              "compression": {
                "description": "Proteus: compression artifact removal, -1 to 1.",
                "support": true
              },
              "details": {
                "description": "Proteus: detail recovery, -1 to 1.",
                "support": true
              },
              "fieldOrder": {
                "description": "Proteus: field order for interlaced input.",
                "support": true
              },
              "filter": {
                "description": "Escape hatch for filter settings this package does not model yet. Merged into the model's filter entry, taking precedence over the typed options below.",
                "support": {
                  "condition": "Overrides typed filter settings, including model selection; support depends on the resulting model."
                }
              },
              "focusFixLevel": {
                "description": "Proteus: focus-fix strength.",
                "support": true
              },
              "grain": {
                "description": "Proteus: grain amount, 0 to 0.1.",
                "support": true
              },
              "grainSigma": {
                "description": "Proteus: grain sigma, 0 to 1.",
                "support": true
              },
              "grainSize": {
                "description": "Proteus: grain size, 0 to 5.",
                "support": true
              },
              "grainType": {
                "description": "Proteus: grain model.",
                "support": true
              },
              "halo": {
                "description": "Proteus: halo suppression, -1 to 1.",
                "support": true
              },
              "noise": {
                "description": "Proteus: noise reduction, -1 to 1.",
                "support": true
              },
              "output": {
                "description": "Output dimensions, encoding, container, frame rate, and audio transfer settings.",
                "support": true
              },
              "preblur": {
                "description": "Proteus: pre-processing blur, -1 to 1.",
                "support": true
              },
              "prenoise": {
                "description": "Proteus: pre-processing noise reduction, 0 to 0.1.",
                "support": true
              },
              "recoverOriginalDetailValue": {
                "description": "Proteus: original detail recovery, 0 to 1.",
                "support": true
              },
              "sharpness": {
                "description": "Starlight: sharpening applied to the output, 1.0 to 5.0. Defaults to 5.0.",
                "support": false
              },
              "source": {
                "description": "Input video metadata and container settings.",
                "support": true
              },
              "videoBitDepth": {
                "description": "Starlight: output bit depth.",
                "support": false
              },
              "videoCodec": {
                "description": "Starlight: output video codec.",
                "support": false
              },
              "videoProfile": {
                "description": "Starlight: output chroma subsampling profile.",
                "support": false
              },
              "videoType": {
                "description": "Proteus: how the input frames are encoded.",
                "support": true
              },
              "watermark": {
                "description": "Starlight: whether to watermark the output. Defaults to `false`.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "proteus"
        ]
      },
      {
        "endpoints": {
          "video": {
            "capabilities": {
              "aspectRatio": false,
              "duration": false,
              "fps": true,
              "generateAudio": false,
              "inputs": {
                "firstFrame": false,
                "image": false,
                "lastFrame": false,
                "referenceImage": false,
                "referenceVideo": true,
                "text": false
              },
              "maxVideosPerCall": 1,
              "resolution": true,
              "seed": false
            },
            "operation": "video",
            "providerOptions": {
              "additionalFilters": {
                "description": "Extra `filters[]` entries to send alongside the model's own filter, e.g. a frame-interpolation filter. Each entry must include a `model` key.",
                "support": true
              },
              "auto": {
                "description": "Proteus: parameter estimation mode.",
                "support": false
              },
              "blur": {
                "description": "Proteus: sharpening, -1 to 1.",
                "support": false
              },
              "compression": {
                "description": "Proteus: compression artifact removal, -1 to 1.",
                "support": false
              },
              "details": {
                "description": "Proteus: detail recovery, -1 to 1.",
                "support": false
              },
              "fieldOrder": {
                "description": "Proteus: field order for interlaced input.",
                "support": false
              },
              "filter": {
                "description": "Escape hatch for filter settings this package does not model yet. Merged into the model's filter entry, taking precedence over the typed options below.",
                "support": {
                  "condition": "Overrides typed filter settings, including model selection; support depends on the resulting model."
                }
              },
              "focusFixLevel": {
                "description": "Proteus: focus-fix strength.",
                "support": false
              },
              "grain": {
                "description": "Proteus: grain amount, 0 to 0.1.",
                "support": false
              },
              "grainSigma": {
                "description": "Proteus: grain sigma, 0 to 1.",
                "support": false
              },
              "grainSize": {
                "description": "Proteus: grain size, 0 to 5.",
                "support": false
              },
              "grainType": {
                "description": "Proteus: grain model.",
                "support": false
              },
              "halo": {
                "description": "Proteus: halo suppression, -1 to 1.",
                "support": false
              },
              "noise": {
                "description": "Proteus: noise reduction, -1 to 1.",
                "support": false
              },
              "output": {
                "description": "Output dimensions, encoding, container, frame rate, and audio transfer settings.",
                "support": true
              },
              "preblur": {
                "description": "Proteus: pre-processing blur, -1 to 1.",
                "support": false
              },
              "prenoise": {
                "description": "Proteus: pre-processing noise reduction, 0 to 0.1.",
                "support": false
              },
              "recoverOriginalDetailValue": {
                "description": "Proteus: original detail recovery, 0 to 1.",
                "support": false
              },
              "sharpness": {
                "description": "Starlight: sharpening applied to the output, 1.0 to 5.0. Defaults to 5.0.",
                "support": true
              },
              "source": {
                "description": "Input video metadata and container settings.",
                "support": true
              },
              "videoBitDepth": {
                "description": "Starlight: output bit depth.",
                "support": true
              },
              "videoCodec": {
                "description": "Starlight: output video codec.",
                "support": true
              },
              "videoProfile": {
                "description": "Starlight: output chroma subsampling profile.",
                "support": true
              },
              "videoType": {
                "description": "Proteus: how the input frames are encoded.",
                "support": false
              },
              "watermark": {
                "description": "Starlight: whether to watermark the output. Defaults to `false`.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "starlight-precise-2.6"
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
                "description": "Output width and height from 1 to 32000 pixels."
              }
            },
            "operation": "image",
            "providerOptions": {
              "cropToFill": {
                "description": "Whether to crop the output to fill the requested dimensions. Defaults to `false`.",
                "support": true
              },
              "enhancementStrength": {
                "description": "How aggressively the model enhances the image. Defaults to `high`.",
                "support": true
              },
              "grain": {
                "description": "Whether to add grain to the output. Defaults to `false`.",
                "support": true
              },
              "grainDensity": {
                "description": "Grain intensity, 0.0 to 1.0. Defaults to 0.5.",
                "support": true
              },
              "grainModel": {
                "description": "Grain model. Defaults to `silver`.",
                "support": true
              },
              "grainSize": {
                "description": "Grain particle size, 1 to 5. Defaults to 1.",
                "support": true
              },
              "grainStrength": {
                "description": "Grain effect strength, 0.0 to 1.0. Defaults to 0.5.",
                "support": true
              },
              "inputHeight": {
                "description": "Height of the input image in pixels. Topaz infers this from the upload when omitted.",
                "support": true
              },
              "inputWidth": {
                "description": "Width of the input image in pixels. Topaz infers this from the upload when omitted.",
                "support": true
              },
              "outputFormat": {
                "description": "Output image format. Defaults to the Topaz API default.",
                "support": true
              },
              "outputHeight": {
                "description": "Height of the output image in pixels, 1 to 32000. Takes precedence over the height derived from the `size` call option.",
                "support": true
              },
              "outputWidth": {
                "description": "Width of the output image in pixels, 1 to 32000. Takes precedence over the width derived from the `size` call option.",
                "support": true
              },
              "pollIntervalMillis": {
                "description": "How often to poll the Topaz status endpoint, in milliseconds. Defaults to 2000.",
                "support": true
              },
              "pollTimeoutMillis": {
                "description": "How long to wait for the job to finish before failing, in milliseconds. Defaults to 600000 (10 minutes).",
                "support": true
              },
              "webhookUrl": {
                "description": "URL to receive job-status webhooks.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "wonder-3.5"
        ]
      }
    ]
    """#
)
