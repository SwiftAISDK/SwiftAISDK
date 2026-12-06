import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func lumaModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/luma@3.0.91 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "luma",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "High-quality image generation with superior prompt understanding",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "images": {
                "description": "Per-image configuration array. Each entry corresponds to an image in `prompt.images`. Allows setting individual weights for each reference image.",
                "support": "unknown"
              },
              "maxPollAttempts": {
                "description": "Override the maximum number of polling attempts (default 120).",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "Override the polling interval in milliseconds (default 500).",
                "support": "unknown"
              },
              "referenceType": {
                "description": "The type of image reference to use when providing input images. - `image`: Guide generation using reference images (up to 4). Default. - `style`: Apply a specific style from reference image(s). - `character`: Create consistent characters from reference images (up to 4). - `modify_image`: Transform a single input image with prompt guidance.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "photon-1"
        ]
      },
      {
        "endpoints": {
          "image": {
            "capabilities": {
              "description": "Faster generation optimized for speed while maintaining quality",
              "fileInput": true,
              "maskInput": false,
              "maxImagesPerCall": 1,
              "sizes": {
                "description": "Accepted size or aspect ratio depends on the model and operation."
              }
            },
            "operation": "image",
            "providerOptions": {
              "images": {
                "description": "Per-image configuration array. Each entry corresponds to an image in `prompt.images`. Allows setting individual weights for each reference image.",
                "support": "unknown"
              },
              "maxPollAttempts": {
                "description": "Override the maximum number of polling attempts (default 120).",
                "support": "unknown"
              },
              "pollIntervalMillis": {
                "description": "Override the polling interval in milliseconds (default 500).",
                "support": "unknown"
              },
              "referenceType": {
                "description": "The type of image reference to use when providing input images. - `image`: Guide generation using reference images (up to 4). Default. - `style`: Apply a specific style from reference image(s). - `character`: Create consistent characters from reference images (up to 4). - `modify_image`: Transform a single input image with prompt guidance.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "photon-flash-1"
        ]
      }
    ]
    """#
)
