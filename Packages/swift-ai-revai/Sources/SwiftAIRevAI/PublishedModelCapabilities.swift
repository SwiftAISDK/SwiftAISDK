import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func revaiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/revai@3.0.88 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "revai",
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
              "custom_vocabularies": {
                "description": "Custom vocabularies to use for the transcription.",
                "support": true
              },
              "custom_vocabulary_id": {
                "description": "ID of a custom vocabulary to use for the transcription.",
                "support": true
              },
              "delete_after_seconds": {
                "description": "Number of seconds after which the job will be automatically deleted.",
                "support": true
              },
              "diarization_type": {
                "description": "Type of diarization to use.",
                "support": true
              },
              "filter_profanity": {
                "description": "Whether to filter profanity from the transcription.",
                "support": true
              },
              "forced_alignment": {
                "description": "Whether to perform forced alignment.",
                "support": true
              },
              "language": {
                "description": "Language of the audio content.",
                "support": true
              },
              "metadata": {
                "description": "Optional metadata string to associate with the transcription job.",
                "support": true
              },
              "notification_config": {
                "description": "Configuration for webhook notifications when job is complete.",
                "support": true
              },
              "remove_atmospherics": {
                "description": "Whether to remove atmospheric sounds from the transcription.",
                "support": true
              },
              "remove_disfluencies": {
                "description": "Whether to remove disfluencies (um, uh, etc.) from the transcription.",
                "support": true
              },
              "rush": {
                "description": "Whether to prioritize the job for faster processing.",
                "support": {
                  "condition": "Only available for the human transcriber option; unavailable for HIPAA accounts."
                }
              },
              "segments_to_transcribe": {
                "description": "Specific segments of the audio to transcribe.",
                "support": true
              },
              "skip_diarization": {
                "description": "Whether to skip speaker diarization.",
                "support": true
              },
              "skip_postprocessing": {
                "description": "Whether to skip post-processing steps.",
                "support": {
                  "condition": "English and Spanish only."
                }
              },
              "skip_punctuation": {
                "description": "Whether to skip adding punctuation to the transcription.",
                "support": true
              },
              "speaker_channels_count": {
                "description": "Number of speaker channels in the audio.",
                "support": {
                  "condition": "English, Spanish, and French only."
                }
              },
              "speaker_names": {
                "description": "Names to assign to speakers in the transcription.",
                "support": true
              },
              "speakers_count": {
                "description": "Expected number of speakers in the audio.",
                "support": {
                  "condition": "English, Spanish, and French only."
                }
              },
              "strict_custom_vocabulary": {
                "description": "Whether to strictly enforce custom vocabulary.",
                "support": true
              },
              "summarization_config": {
                "description": "Configuration for generating a summary of the transcription.",
                "support": true
              },
              "test_mode": {
                "description": "Whether to run the job in test mode.",
                "support": true
              },
              "translation_config": {
                "description": "Configuration for translating the transcription.",
                "support": true
              },
              "verbatim": {
                "description": "Whether to include filler words and false starts in the transcription.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "fusion",
          "low_cost",
          "machine"
        ]
      }
    ]
    """#
)
