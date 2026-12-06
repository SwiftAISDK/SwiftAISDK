import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func voyageModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/voyage@2.0.90 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "voyage",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "reranking": {
            "capabilities": {
              "documents": {
                "object": true,
                "text": true
              },
              "maxTokens": 8000,
              "topN": true
            },
            "operation": "reranking",
            "providerOptions": {
              "returnDocuments": {
                "description": "returnDocuments",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "rerank-1",
          "rerank-2-lite"
        ]
      },
      {
        "endpoints": {
          "reranking": {
            "capabilities": {
              "documents": {
                "object": true,
                "text": true
              },
              "maxTokens": 16000,
              "topN": true
            },
            "operation": "reranking",
            "providerOptions": {
              "returnDocuments": {
                "description": "returnDocuments",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "rerank-2"
        ]
      },
      {
        "endpoints": {
          "reranking": {
            "capabilities": {
              "documents": {
                "object": true,
                "text": true
              },
              "maxTokens": 32000,
              "topN": true
            },
            "operation": "reranking",
            "providerOptions": {
              "returnDocuments": {
                "description": "returnDocuments",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "rerank-2.5",
          "rerank-2.5-lite"
        ]
      },
      {
        "endpoints": {
          "reranking": {
            "capabilities": {
              "documents": {
                "object": true,
                "text": true
              },
              "maxTokens": 4000,
              "topN": true
            },
            "operation": "reranking",
            "providerOptions": {
              "returnDocuments": {
                "description": "returnDocuments",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "rerank-lite-1"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {},
            "operation": "embedding",
            "providerOptions": {
              "inputType": {
                "description": "inputType",
                "support": "unknown"
              },
              "outputDimension": {
                "description": "outputDimension",
                "support": "unknown"
              },
              "outputDtype": {
                "description": "outputDtype",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "voyage-2"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 1024,
              "maxEmbeddingsPerCall": 128,
              "maxTokens": 32000,
              "supportsParallelCalls": true
            },
            "operation": "embedding",
            "providerOptions": {
              "inputType": {
                "description": "inputType",
                "support": "unknown"
              },
              "outputDimension": {
                "description": "outputDimension",
                "support": "unknown"
              },
              "outputDtype": {
                "description": "outputDtype",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "voyage-3",
          "voyage-finance-2",
          "voyage-multilingual-2"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": true,
              "defaultDimensions": 1024,
              "dimensions": [
                256,
                512,
                1024,
                2048
              ],
              "maxEmbeddingsPerCall": 128,
              "maxTokens": 32000,
              "supportsParallelCalls": true
            },
            "operation": "embedding",
            "providerOptions": {
              "inputType": {
                "description": "inputType",
                "support": "unknown"
              },
              "outputDimension": {
                "description": "outputDimension",
                "support": "unknown"
              },
              "outputDtype": {
                "description": "outputDtype",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "voyage-3-large",
          "voyage-3.5",
          "voyage-3.5-lite",
          "voyage-4",
          "voyage-4-large",
          "voyage-4-lite",
          "voyage-4-nano",
          "voyage-code-3",
          "voyage-code-3.5"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 512,
              "maxEmbeddingsPerCall": 128,
              "maxTokens": 32000,
              "supportsParallelCalls": true
            },
            "operation": "embedding",
            "providerOptions": {
              "inputType": {
                "description": "inputType",
                "support": "unknown"
              },
              "outputDimension": {
                "description": "outputDimension",
                "support": "unknown"
              },
              "outputDtype": {
                "description": "outputDtype",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "voyage-3-lite"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 1536,
              "maxEmbeddingsPerCall": 128,
              "maxTokens": 16000,
              "supportsParallelCalls": true
            },
            "operation": "embedding",
            "providerOptions": {
              "inputType": {
                "description": "inputType",
                "support": "unknown"
              },
              "outputDimension": {
                "description": "outputDimension",
                "support": "unknown"
              },
              "outputDtype": {
                "description": "outputDtype",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "voyage-code-2"
        ]
      },
      {
        "endpoints": {
          "embedding": {
            "capabilities": {
              "customDimensions": "unknown",
              "defaultDimensions": 1024,
              "maxEmbeddingsPerCall": 128,
              "maxTokens": 16000,
              "supportsParallelCalls": true
            },
            "operation": "embedding",
            "providerOptions": {
              "inputType": {
                "description": "inputType",
                "support": "unknown"
              },
              "outputDimension": {
                "description": "outputDimension",
                "support": "unknown"
              },
              "outputDtype": {
                "description": "outputDtype",
                "support": "unknown"
              },
              "truncation": {
                "description": "truncation",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "voyage-law-2"
        ]
      }
    ]
    """#
)
