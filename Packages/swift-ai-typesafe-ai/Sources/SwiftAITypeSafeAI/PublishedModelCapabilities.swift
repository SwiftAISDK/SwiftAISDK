import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func typeSafeAiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/typesafe-ai@3.0.59 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "typesafe-ai",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "decision": {
            "capabilities": {
              "description": "Jev 1.13 release.",
              "inputs": {
                "image": true
              },
              "maxOutputTokens": false,
              "questionTypes": {
                "boolean": true,
                "box": true,
                "choice": true,
                "score": true
              },
              "reasoning": false
            },
            "operation": "decision",
            "providerOptions": {
              "insertReference": {
                "description": "Image file parts only: whether to insert the asset reference into state. False requires an explicit reference.",
                "support": {
                  "condition": "Image file parts only; false requires an explicit reference."
                }
              },
              "longContext": {
                "description": "Enable experimental long context mode with 262k tokens per request and per question; slower and less accurate than default mode.",
                "support": true
              },
              "reference": {
                "description": "Image file parts only: asset reference used to place the image in state, instructions, or criteria. Defaults to a generated unique ID.",
                "support": {
                  "condition": "Image file parts only; references must be nonempty and unique within a request."
                }
              }
            }
          }
        },
        "modelIDs": [
          "jev-1.13.0"
        ]
      },
      {
        "endpoints": {
          "decision": {
            "capabilities": {
              "description": "Jev 1.14 release.",
              "inputs": {
                "image": true
              },
              "maxOutputTokens": false,
              "questionTypes": {
                "boolean": true,
                "box": true,
                "choice": true,
                "score": true
              },
              "reasoning": false
            },
            "operation": "decision",
            "providerOptions": {
              "insertReference": {
                "description": "Image file parts only: whether to insert the asset reference into state. False requires an explicit reference.",
                "support": {
                  "condition": "Image file parts only; false requires an explicit reference."
                }
              },
              "longContext": {
                "description": "Enable experimental long context mode with 262k tokens per request and per question; slower and less accurate than default mode.",
                "support": true
              },
              "reference": {
                "description": "Image file parts only: asset reference used to place the image in state, instructions, or criteria. Defaults to a generated unique ID.",
                "support": {
                  "condition": "Image file parts only; references must be nonempty and unique within a request."
                }
              }
            }
          }
        },
        "modelIDs": [
          "jev-1.14.0"
        ]
      },
      {
        "endpoints": {
          "decision": {
            "capabilities": {
              "description": "Jev 1.16 long-term support (LTSafe) release.",
              "inputs": {
                "image": true
              },
              "maxOutputTokens": false,
              "questionTypes": {
                "boolean": true,
                "box": true,
                "choice": true,
                "score": true
              },
              "reasoning": false
            },
            "operation": "decision",
            "providerOptions": {
              "insertReference": {
                "description": "Image file parts only: whether to insert the asset reference into state. False requires an explicit reference.",
                "support": {
                  "condition": "Image file parts only; false requires an explicit reference."
                }
              },
              "longContext": {
                "description": "Enable experimental long context mode with 262k tokens per request and per question; slower and less accurate than default mode.",
                "support": true
              },
              "reference": {
                "description": "Image file parts only: asset reference used to place the image in state, instructions, or criteria. Defaults to a generated unique ID.",
                "support": {
                  "condition": "Image file parts only; references must be nonempty and unique within a request."
                }
              }
            }
          }
        },
        "modelIDs": [
          "jev-1.16.0"
        ]
      },
      {
        "endpoints": {
          "decision": {
            "capabilities": {
              "description": "Alias for the latest stable release.",
              "inputs": {
                "image": true
              },
              "maxOutputTokens": false,
              "questionTypes": {
                "boolean": true,
                "box": true,
                "choice": true,
                "score": true
              },
              "reasoning": false
            },
            "operation": "decision",
            "providerOptions": {
              "insertReference": {
                "description": "Image file parts only: whether to insert the asset reference into state. False requires an explicit reference.",
                "support": {
                  "condition": "Image file parts only; false requires an explicit reference."
                }
              },
              "longContext": {
                "description": "Enable experimental long context mode with 262k tokens per request and per question; slower and less accurate than default mode.",
                "support": true
              },
              "reference": {
                "description": "Image file parts only: asset reference used to place the image in state, instructions, or criteria. Defaults to a generated unique ID.",
                "support": {
                  "condition": "Image file parts only; references must be nonempty and unique within a request."
                }
              }
            }
          }
        },
        "modelIDs": [
          "jev-latest"
        ]
      },
      {
        "endpoints": {
          "decision": {
            "capabilities": {
              "description": "Alias for the latest release, including previews.",
              "inputs": {
                "image": true
              },
              "maxOutputTokens": false,
              "questionTypes": {
                "boolean": true,
                "box": true,
                "choice": true,
                "score": true
              },
              "reasoning": false
            },
            "operation": "decision",
            "providerOptions": {
              "insertReference": {
                "description": "Image file parts only: whether to insert the asset reference into state. False requires an explicit reference.",
                "support": {
                  "condition": "Image file parts only; false requires an explicit reference."
                }
              },
              "longContext": {
                "description": "Enable experimental long context mode with 262k tokens per request and per question; slower and less accurate than default mode.",
                "support": true
              },
              "reference": {
                "description": "Image file parts only: asset reference used to place the image in state, instructions, or criteria. Defaults to a generated unique ID.",
                "support": {
                  "condition": "Image file parts only; references must be nonempty and unique within a request."
                }
              }
            }
          }
        },
        "modelIDs": [
          "jev-preview"
        ]
      }
    ]
    """#
)
