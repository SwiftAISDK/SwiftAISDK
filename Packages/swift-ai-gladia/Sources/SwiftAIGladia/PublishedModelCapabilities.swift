import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func gladiaModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/gladia@3.0.89 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "gladia",
    groupsJSON: #"""
    [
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
              "audioToLlm": {
                "description": "Whether to send audio to a language model for processing.",
                "support": true
              },
              "audioToLlmConfig": {
                "description": "Configuration for audio to language model processing.",
                "support": true
              },
              "callback": {
                "description": "Whether to enable callback when transcription is complete.",
                "support": true
              },
              "callbackConfig": {
                "description": "Configuration for callback.",
                "support": true
              },
              "chapterization": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "codeSwitchingConfig": {
                "description": "Configuration for code switching.",
                "support": true
              },
              "contextPrompt": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "customMetadata": {
                "description": "Custom metadata to include with the transcription.",
                "support": true
              },
              "customSpelling": {
                "description": "Whether to enable custom spelling.",
                "support": true
              },
              "customSpellingConfig": {
                "description": "Configuration for custom spelling.",
                "support": true
              },
              "customVocabulary": {
                "description": "Custom vocabulary to improve transcription accuracy. Can be a boolean or an array of custom terms.",
                "support": true
              },
              "customVocabularyConfig": {
                "description": "Configuration for custom vocabulary.",
                "support": true
              },
              "detectLanguage": {
                "description": "Whether to automatically detect the language of the audio.",
                "support": true
              },
              "diarization": {
                "description": "Whether to enable speaker diarization (speaker identification).",
                "support": true
              },
              "diarizationConfig": {
                "description": "Configuration for diarization.",
                "support": true
              },
              "displayMode": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "enableCodeSwitching": {
                "description": "Whether to enable code switching (multiple languages in the same audio).",
                "support": true
              },
              "language": {
                "description": "Specific language for transcription.",
                "support": true
              },
              "languageConfig": {
                "description": "Language configuration for transcription.",
                "support": true
              },
              "moderation": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "nameConsistency": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "namedEntityRecognition": {
                "description": "Whether to enable named entity recognition.",
                "support": true
              },
              "piiRedaction": {
                "description": "Whether to enable PII redaction.",
                "support": true
              },
              "piiRedactionConfig": {
                "description": "Configuration for PII redaction.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "Interval between job status checks, in milliseconds; overrides the provider setting.",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum polling time in milliseconds; overrides the provider setting.",
                "support": true
              },
              "punctuationEnhanced": {
                "description": "Whether to enhance punctuation in the transcription.",
                "support": true
              },
              "sentences": {
                "description": "Whether to include sentence-level segmentation.",
                "support": true
              },
              "sentimentAnalysis": {
                "description": "Whether to perform sentiment analysis on the transcription.",
                "support": true
              },
              "structuredDataExtraction": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "structuredDataExtractionConfig": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "subtitles": {
                "description": "Whether to generate subtitles.",
                "support": true
              },
              "subtitlesConfig": {
                "description": "Configuration for subtitles generation.",
                "support": true
              },
              "summarization": {
                "description": "Whether to generate a summary of the transcription.",
                "support": true
              },
              "summarizationConfig": {
                "description": "Configuration for summarization.",
                "support": true
              },
              "translation": {
                "description": "Whether to translate the transcription.",
                "support": true
              },
              "translationConfig": {
                "description": "Configuration for translation.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "solaria-1"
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
              "audioToLlm": {
                "description": "Whether to send audio to a language model for processing.",
                "support": true
              },
              "audioToLlmConfig": {
                "description": "Configuration for audio to language model processing.",
                "support": true
              },
              "callback": {
                "description": "Whether to enable callback when transcription is complete.",
                "support": true
              },
              "callbackConfig": {
                "description": "Configuration for callback.",
                "support": true
              },
              "chapterization": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "codeSwitchingConfig": {
                "description": "Configuration for code switching.",
                "support": false
              },
              "contextPrompt": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "customMetadata": {
                "description": "Custom metadata to include with the transcription.",
                "support": true
              },
              "customSpelling": {
                "description": "Whether to enable custom spelling.",
                "support": true
              },
              "customSpellingConfig": {
                "description": "Configuration for custom spelling.",
                "support": true
              },
              "customVocabulary": {
                "description": "Custom vocabulary to improve transcription accuracy. Can be a boolean or an array of custom terms.",
                "support": true
              },
              "customVocabularyConfig": {
                "description": "Configuration for custom vocabulary.",
                "support": true
              },
              "detectLanguage": {
                "description": "Whether to automatically detect the language of the audio.",
                "support": false
              },
              "diarization": {
                "description": "Whether to enable speaker diarization (speaker identification).",
                "support": true
              },
              "diarizationConfig": {
                "description": "Configuration for diarization.",
                "support": true
              },
              "displayMode": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "enableCodeSwitching": {
                "description": "Whether to enable code switching (multiple languages in the same audio).",
                "support": false
              },
              "language": {
                "description": "Specific language for transcription.",
                "support": true
              },
              "languageConfig": {
                "description": "Language configuration for transcription.",
                "support": {
                  "condition": "Solaria-3 requires exactly one language and does not support code switching."
                }
              },
              "moderation": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "nameConsistency": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "namedEntityRecognition": {
                "description": "Whether to enable named entity recognition.",
                "support": true
              },
              "piiRedaction": {
                "description": "Whether to enable PII redaction.",
                "support": true
              },
              "piiRedactionConfig": {
                "description": "Configuration for PII redaction.",
                "support": true
              },
              "pollIntervalMs": {
                "description": "Interval between job status checks, in milliseconds; overrides the provider setting.",
                "support": true
              },
              "pollTimeoutMs": {
                "description": "Maximum polling time in milliseconds; overrides the provider setting.",
                "support": true
              },
              "punctuationEnhanced": {
                "description": "Whether to enhance punctuation in the transcription.",
                "support": true
              },
              "sentences": {
                "description": "Whether to include sentence-level segmentation.",
                "support": true
              },
              "sentimentAnalysis": {
                "description": "Whether to perform sentiment analysis on the transcription.",
                "support": true
              },
              "structuredDataExtraction": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "structuredDataExtractionConfig": {
                "description": "Deprecated and ignored with an unsupported warning.",
                "support": false
              },
              "subtitles": {
                "description": "Whether to generate subtitles.",
                "support": true
              },
              "subtitlesConfig": {
                "description": "Configuration for subtitles generation.",
                "support": true
              },
              "summarization": {
                "description": "Whether to generate a summary of the transcription.",
                "support": true
              },
              "summarizationConfig": {
                "description": "Configuration for summarization.",
                "support": true
              },
              "translation": {
                "description": "Whether to translate the transcription.",
                "support": true
              },
              "translationConfig": {
                "description": "Configuration for translation.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "solaria-3"
        ]
      }
    ]
    """#
)
