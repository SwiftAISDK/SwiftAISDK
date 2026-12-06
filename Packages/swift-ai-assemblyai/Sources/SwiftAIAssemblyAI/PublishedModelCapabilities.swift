import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func assemblyaiModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/assemblyai@3.0.92 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "assemblyai",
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
              "audioEndAt": {
                "description": "End time of the audio in milliseconds.",
                "support": true
              },
              "audioStartFrom": {
                "description": "Start time of the audio in milliseconds.",
                "support": true
              },
              "autoChapters": {
                "description": "Whether to automatically generate chapters for the transcription.",
                "support": true
              },
              "autoHighlights": {
                "description": "Whether to automatically generate highlights for the transcription.",
                "support": true
              },
              "boostParam": {
                "description": "Boost parameter for word boost (used with `wordBoost`). Allowed values: 'low', 'default', 'high'.",
                "support": false
              },
              "contentSafety": {
                "description": "Whether to enable content safety filtering.",
                "support": true
              },
              "contentSafetyConfidence": {
                "description": "Confidence threshold for content safety filtering (25-100).",
                "support": true
              },
              "customSpelling": {
                "description": "Custom spelling rules for the transcription.",
                "support": true
              },
              "disfluencies": {
                "description": "Whether to include filler words (um, uh, etc.) in the transcription.",
                "support": true
              },
              "domain": {
                "description": "Enable a domain-specific model to improve accuracy for specialized terminology. Currently supports `'medical-v1'` (Medical Mode).",
                "support": {
                  "condition": "Requires a model and account with Medical Mode enabled."
                }
              },
              "entityDetection": {
                "description": "Whether to enable entity detection.",
                "support": true
              },
              "filterProfanity": {
                "description": "Whether to filter profanity from the transcription.",
                "support": true
              },
              "formatText": {
                "description": "Whether to format text with punctuation and capitalization.",
                "support": true
              },
              "iabCategories": {
                "description": "Whether to enable IAB categories detection.",
                "support": true
              },
              "keytermsPrompt": {
                "description": "Domain-specific keyterms to boost recognition for (max 6 words per phrase). Replaces `wordBoost` for newer models: supported by `assemblyai-stt-3-7` and `universal-3-5-pro` (and `universal-2` when metaphone is enabled for the account).",
                "support": true
              },
              "languageCode": {
                "description": "Language code for the transcription.",
                "support": true
              },
              "languageConfidenceThreshold": {
                "description": "Confidence threshold for language detection.",
                "support": true
              },
              "languageDetection": {
                "description": "Whether to enable language detection.",
                "support": true
              },
              "languageDetectionOptions": {
                "description": "Options for automatic language detection.",
                "support": true
              },
              "multichannel": {
                "description": "Whether to process audio as multichannel.",
                "support": true
              },
              "prompt": {
                "description": "Provide natural-language context (up to 1,500 words) to steer the model. Only supported by `assemblyai-stt-3-7` and `universal-3-5-pro`.",
                "support": true
              },
              "punctuate": {
                "description": "Whether to add punctuation to the transcription.",
                "support": true
              },
              "redactPii": {
                "description": "Whether to redact personally identifiable information (PII).",
                "support": true
              },
              "redactPiiAudio": {
                "description": "Whether to redact PII in the audio file.",
                "support": true
              },
              "redactPiiAudioOptions": {
                "description": "Options for PII-redacted audio files. Requires `redactPiiAudio`.",
                "support": {
                  "condition": "Requires redactPiiAudio."
                }
              },
              "redactPiiAudioQuality": {
                "description": "Audio format for PII redaction.",
                "support": true
              },
              "redactPiiPolicies": {
                "description": "List of PII types to redact.",
                "support": true
              },
              "redactPiiReturnUnredacted": {
                "description": "Return the original unredacted transcript alongside the redacted one. Requires `redactPii`.",
                "support": {
                  "condition": "Requires redactPii."
                }
              },
              "redactPiiSub": {
                "description": "Substitution method for redacted PII.",
                "support": true
              },
              "redactStaticEntities": {
                "description": "Map of user-defined labels to exact terms to redact, e.g. `{ INTERNAL_TOOL: ['Bearclaw'] }`. Applied on top of standard PII redaction using `redactPiiSub`. Requires `redactPii`.",
                "support": {
                  "condition": "Requires redactPii."
                }
              },
              "removeAudioTags": {
                "description": "Remove inline annotations from rich transcripts. `'all'` removes all inline annotations; `'speaker'` removes only speaker cues. AssemblyAI-STT-3.7 and Universal-3 Pro models.",
                "support": true
              },
              "sentimentAnalysis": {
                "description": "Whether to enable sentiment analysis.",
                "support": true
              },
              "speakerLabels": {
                "description": "Whether to identify different speakers in the audio.",
                "support": true
              },
              "speakerOptions": {
                "description": "Options for speaker diarization, e.g. a range of possible speakers.",
                "support": true
              },
              "speakersExpected": {
                "description": "Number of speakers expected in the audio.",
                "support": true
              },
              "speechThreshold": {
                "description": "Threshold for speech detection (0-1).",
                "support": true
              },
              "streaming": {
                "description": "Streaming session settings for realtime models (turn detection, keyterms, languages, diarization, redaction).",
                "support": false
              },
              "summarization": {
                "description": "Whether to generate a summary of the transcription.",
                "support": true
              },
              "summaryModel": {
                "description": "Model to use for summarization.",
                "support": true
              },
              "summaryType": {
                "description": "Type of summary to generate.",
                "support": true
              },
              "temperature": {
                "description": "Sampling temperature (0-1) controlling randomness. AssemblyAI-STT-3.7 and Universal-3 Pro models.",
                "support": true
              },
              "webhookAuthHeaderName": {
                "description": "Name of the authentication header for webhook requests.",
                "support": true
              },
              "webhookAuthHeaderValue": {
                "description": "Value of the authentication header for webhook requests.",
                "support": true
              },
              "webhookUrl": {
                "description": "URL to send webhook notifications to.",
                "support": true
              },
              "wordBoost": {
                "description": "List of words to boost recognition for.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "assemblyai-stt-3-7",
          "universal-3-5-pro"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": true,
              "segments": true,
              "streaming": true,
              "transcription": false
            },
            "operation": "transcription",
            "providerOptions": {
              "audioEndAt": {
                "description": "End time of the audio in milliseconds.",
                "support": false
              },
              "audioStartFrom": {
                "description": "Start time of the audio in milliseconds.",
                "support": false
              },
              "autoChapters": {
                "description": "Whether to automatically generate chapters for the transcription.",
                "support": false
              },
              "autoHighlights": {
                "description": "Whether to automatically generate highlights for the transcription.",
                "support": false
              },
              "boostParam": {
                "description": "Boost parameter for word boost (used with `wordBoost`). Allowed values: 'low', 'default', 'high'.",
                "support": false
              },
              "contentSafety": {
                "description": "Whether to enable content safety filtering.",
                "support": false
              },
              "contentSafetyConfidence": {
                "description": "Confidence threshold for content safety filtering (25-100).",
                "support": false
              },
              "customSpelling": {
                "description": "Custom spelling rules for the transcription.",
                "support": false
              },
              "disfluencies": {
                "description": "Whether to include filler words (um, uh, etc.) in the transcription.",
                "support": false
              },
              "domain": {
                "description": "Enable a domain-specific model to improve accuracy for specialized terminology. Currently supports `'medical-v1'` (Medical Mode).",
                "support": false
              },
              "entityDetection": {
                "description": "Whether to enable entity detection.",
                "support": false
              },
              "filterProfanity": {
                "description": "Whether to filter profanity from the transcription.",
                "support": false
              },
              "formatText": {
                "description": "Whether to format text with punctuation and capitalization.",
                "support": false
              },
              "iabCategories": {
                "description": "Whether to enable IAB categories detection.",
                "support": false
              },
              "keytermsPrompt": {
                "description": "Domain-specific keyterms to boost recognition for (max 6 words per phrase). Replaces `wordBoost` for newer models: supported by `assemblyai-stt-3-7` and `universal-3-5-pro` (and `universal-2` when metaphone is enabled for the account).",
                "support": false
              },
              "languageCode": {
                "description": "Language code for the transcription.",
                "support": false
              },
              "languageConfidenceThreshold": {
                "description": "Confidence threshold for language detection.",
                "support": false
              },
              "languageDetection": {
                "description": "Whether to enable language detection.",
                "support": false
              },
              "languageDetectionOptions": {
                "description": "Options for automatic language detection.",
                "support": false
              },
              "multichannel": {
                "description": "Whether to process audio as multichannel.",
                "support": false
              },
              "prompt": {
                "description": "Provide natural-language context (up to 1,500 words) to steer the model. Only supported by `assemblyai-stt-3-7` and `universal-3-5-pro`.",
                "support": false
              },
              "punctuate": {
                "description": "Whether to add punctuation to the transcription.",
                "support": false
              },
              "redactPii": {
                "description": "Whether to redact personally identifiable information (PII).",
                "support": false
              },
              "redactPiiAudio": {
                "description": "Whether to redact PII in the audio file.",
                "support": false
              },
              "redactPiiAudioOptions": {
                "description": "Options for PII-redacted audio files. Requires `redactPiiAudio`.",
                "support": false
              },
              "redactPiiAudioQuality": {
                "description": "Audio format for PII redaction.",
                "support": false
              },
              "redactPiiPolicies": {
                "description": "List of PII types to redact.",
                "support": false
              },
              "redactPiiReturnUnredacted": {
                "description": "Return the original unredacted transcript alongside the redacted one. Requires `redactPii`.",
                "support": false
              },
              "redactPiiSub": {
                "description": "Substitution method for redacted PII.",
                "support": false
              },
              "redactStaticEntities": {
                "description": "Map of user-defined labels to exact terms to redact, e.g. `{ INTERNAL_TOOL: ['Bearclaw'] }`. Applied on top of standard PII redaction using `redactPiiSub`. Requires `redactPii`.",
                "support": false
              },
              "removeAudioTags": {
                "description": "Remove inline annotations from rich transcripts. `'all'` removes all inline annotations; `'speaker'` removes only speaker cues. AssemblyAI-STT-3.7 and Universal-3 Pro models.",
                "support": false
              },
              "sentimentAnalysis": {
                "description": "Whether to enable sentiment analysis.",
                "support": false
              },
              "speakerLabels": {
                "description": "Whether to identify different speakers in the audio.",
                "support": false
              },
              "speakerOptions": {
                "description": "Options for speaker diarization, e.g. a range of possible speakers.",
                "support": false
              },
              "speakersExpected": {
                "description": "Number of speakers expected in the audio.",
                "support": false
              },
              "speechThreshold": {
                "description": "Threshold for speech detection (0-1).",
                "support": false
              },
              "streaming": {
                "description": "Streaming session settings for realtime models (turn detection, keyterms, languages, diarization, redaction).",
                "support": true
              },
              "summarization": {
                "description": "Whether to generate a summary of the transcription.",
                "support": false
              },
              "summaryModel": {
                "description": "Model to use for summarization.",
                "support": false
              },
              "summaryType": {
                "description": "Type of summary to generate.",
                "support": false
              },
              "temperature": {
                "description": "Sampling temperature (0-1) controlling randomness. AssemblyAI-STT-3.7 and Universal-3 Pro models.",
                "support": false
              },
              "webhookAuthHeaderName": {
                "description": "Name of the authentication header for webhook requests.",
                "support": false
              },
              "webhookAuthHeaderValue": {
                "description": "Value of the authentication header for webhook requests.",
                "support": false
              },
              "webhookUrl": {
                "description": "URL to send webhook notifications to.",
                "support": false
              },
              "wordBoost": {
                "description": "List of words to boost recognition for.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "assemblyai-stt-3-7-realtime",
          "assemblyai-stt-3-7-realtime-agent",
          "universal-3-6-pro"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "bitRate": {
                "description": "MP3 bit rate in bits per second. MP3 output only.",
                "support": {
                  "condition": "MP3 output only."
                }
              },
              "container": {
                "description": "Output container: `'raw'` for the encoded samples alone or `'wav'` for a WAV file. Requires a `pcm_*` encoding.",
                "support": {
                  "condition": "Requires a pcm_* encoding."
                }
              },
              "encoding": {
                "description": "Audio encoding of the output (`'pcm_s16le'`, `'pcm_mulaw'`, `'pcm_alaw'`, or `'mp3'`). Overrides the encoding derived from `outputFormat`.",
                "support": true
              },
              "sampleRate": {
                "description": "Sample rate of the output audio in Hz (8000, 16000, 22050, 24000, 44100, 48000).",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "assemblyai-tts-1"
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
              "audioEndAt": {
                "description": "End time of the audio in milliseconds.",
                "support": true
              },
              "audioStartFrom": {
                "description": "Start time of the audio in milliseconds.",
                "support": true
              },
              "autoChapters": {
                "description": "Whether to automatically generate chapters for the transcription.",
                "support": true
              },
              "autoHighlights": {
                "description": "Whether to automatically generate highlights for the transcription.",
                "support": true
              },
              "boostParam": {
                "description": "Boost parameter for word boost (used with `wordBoost`). Allowed values: 'low', 'default', 'high'.",
                "support": true
              },
              "contentSafety": {
                "description": "Whether to enable content safety filtering.",
                "support": true
              },
              "contentSafetyConfidence": {
                "description": "Confidence threshold for content safety filtering (25-100).",
                "support": true
              },
              "customSpelling": {
                "description": "Custom spelling rules for the transcription.",
                "support": true
              },
              "disfluencies": {
                "description": "Whether to include filler words (um, uh, etc.) in the transcription.",
                "support": true
              },
              "domain": {
                "description": "Enable a domain-specific model to improve accuracy for specialized terminology. Currently supports `'medical-v1'` (Medical Mode).",
                "support": {
                  "condition": "Requires a model and account with Medical Mode enabled."
                }
              },
              "entityDetection": {
                "description": "Whether to enable entity detection.",
                "support": true
              },
              "filterProfanity": {
                "description": "Whether to filter profanity from the transcription.",
                "support": true
              },
              "formatText": {
                "description": "Whether to format text with punctuation and capitalization.",
                "support": true
              },
              "iabCategories": {
                "description": "Whether to enable IAB categories detection.",
                "support": true
              },
              "keytermsPrompt": {
                "description": "Domain-specific keyterms to boost recognition for (max 6 words per phrase). Replaces `wordBoost` for newer models: supported by `assemblyai-stt-3-7` and `universal-3-5-pro` (and `universal-2` when metaphone is enabled for the account).",
                "support": {
                  "condition": "Supported by Universal-2 when enabled for the account; use AssemblyAI-STT-3.7 otherwise."
                }
              },
              "languageCode": {
                "description": "Language code for the transcription.",
                "support": true
              },
              "languageConfidenceThreshold": {
                "description": "Confidence threshold for language detection.",
                "support": true
              },
              "languageDetection": {
                "description": "Whether to enable language detection.",
                "support": true
              },
              "languageDetectionOptions": {
                "description": "Options for automatic language detection.",
                "support": true
              },
              "multichannel": {
                "description": "Whether to process audio as multichannel.",
                "support": true
              },
              "prompt": {
                "description": "Provide natural-language context (up to 1,500 words) to steer the model. Only supported by `assemblyai-stt-3-7` and `universal-3-5-pro`.",
                "support": false
              },
              "punctuate": {
                "description": "Whether to add punctuation to the transcription.",
                "support": true
              },
              "redactPii": {
                "description": "Whether to redact personally identifiable information (PII).",
                "support": true
              },
              "redactPiiAudio": {
                "description": "Whether to redact PII in the audio file.",
                "support": true
              },
              "redactPiiAudioOptions": {
                "description": "Options for PII-redacted audio files. Requires `redactPiiAudio`.",
                "support": {
                  "condition": "Requires redactPiiAudio."
                }
              },
              "redactPiiAudioQuality": {
                "description": "Audio format for PII redaction.",
                "support": true
              },
              "redactPiiPolicies": {
                "description": "List of PII types to redact.",
                "support": true
              },
              "redactPiiReturnUnredacted": {
                "description": "Return the original unredacted transcript alongside the redacted one. Requires `redactPii`.",
                "support": {
                  "condition": "Requires redactPii."
                }
              },
              "redactPiiSub": {
                "description": "Substitution method for redacted PII.",
                "support": true
              },
              "redactStaticEntities": {
                "description": "Map of user-defined labels to exact terms to redact, e.g. `{ INTERNAL_TOOL: ['Bearclaw'] }`. Applied on top of standard PII redaction using `redactPiiSub`. Requires `redactPii`.",
                "support": {
                  "condition": "Requires redactPii."
                }
              },
              "removeAudioTags": {
                "description": "Remove inline annotations from rich transcripts. `'all'` removes all inline annotations; `'speaker'` removes only speaker cues. AssemblyAI-STT-3.7 and Universal-3 Pro models.",
                "support": false
              },
              "sentimentAnalysis": {
                "description": "Whether to enable sentiment analysis.",
                "support": true
              },
              "speakerLabels": {
                "description": "Whether to identify different speakers in the audio.",
                "support": true
              },
              "speakerOptions": {
                "description": "Options for speaker diarization, e.g. a range of possible speakers.",
                "support": true
              },
              "speakersExpected": {
                "description": "Number of speakers expected in the audio.",
                "support": true
              },
              "speechThreshold": {
                "description": "Threshold for speech detection (0-1).",
                "support": true
              },
              "streaming": {
                "description": "Streaming session settings for realtime models (turn detection, keyterms, languages, diarization, redaction).",
                "support": false
              },
              "summarization": {
                "description": "Whether to generate a summary of the transcription.",
                "support": true
              },
              "summaryModel": {
                "description": "Model to use for summarization.",
                "support": true
              },
              "summaryType": {
                "description": "Type of summary to generate.",
                "support": true
              },
              "temperature": {
                "description": "Sampling temperature (0-1) controlling randomness. AssemblyAI-STT-3.7 and Universal-3 Pro models.",
                "support": false
              },
              "webhookAuthHeaderName": {
                "description": "Name of the authentication header for webhook requests.",
                "support": true
              },
              "webhookAuthHeaderValue": {
                "description": "Value of the authentication header for webhook requests.",
                "support": true
              },
              "webhookUrl": {
                "description": "URL to send webhook notifications to.",
                "support": true
              },
              "wordBoost": {
                "description": "List of words to boost recognition for.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "universal-2"
        ]
      }
    ]
    """#
)
