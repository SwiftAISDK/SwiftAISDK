import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func deepgramModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/deepgram@3.1.66 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "deepgram",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false
            },
            "operation": "speech",
            "providerOptions": {
              "bitRate": {
                "description": "Bitrate of the audio in bits per second. Can be a number or predefined enum value.",
                "support": true
              },
              "callback": {
                "description": "URL to which Deepgram would deliver the audio asynchronously. Deepgram answers callback requests with a JSON acknowledgement instead of audio, so `generateSpeech` rejects this option.",
                "support": false
              },
              "callbackMethod": {
                "description": "HTTP method by which the callback request will be made (POST or PUT).",
                "support": false
              },
              "container": {
                "description": "Container format for the output audio (mp3, wav, etc.).",
                "support": true
              },
              "encoding": {
                "description": "Encoding type for the audio output (linear16, mulaw, alaw, etc.).",
                "support": true
              },
              "expressivity": {
                "description": "Flux TTS only (beta): delivery register from -2 (calm) to 2 (animated).",
                "support": false
              },
              "mipOptOut": {
                "description": "Opts out requests from the Deepgram Model Improvement Program.",
                "support": true
              },
              "sampleRate": {
                "description": "Sample rate for the output audio in Hz (8000, 16000, 24000, 44100, 48000).",
                "support": true
              },
              "tag": {
                "description": "Label your requests for the purpose of identification during usage reporting.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "aura",
          "aura-2"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": {
                "condition": "Returned when automatic language detection is enabled and the API supplies detected_language."
              },
              "segments": true,
              "streaming": true,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "detectEntities": {
                "description": "Whether to detect and tag named entities in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "detectLanguage": {
                "description": "Whether to enable automatic language detection. When true, Deepgram will detect the language of the audio.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "diarize": {
                "description": "Whether to identify different speakers in the audio.",
                "support": true
              },
              "fillerWords": {
                "description": "Whether to include filler words (um, uh, etc.) in the transcript.",
                "support": true
              },
              "intents": {
                "description": "Whether to identify intents in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "keyterm": {
                "description": "Key terms to boost recognition of. Each list entry is sent as a separate `keyterm` parameter; a single string is one term.",
                "support": false
              },
              "language": {
                "description": "Language to use for transcription. If not specified, Deepgram defaults to English. Use `detectLanguage: true` to enable automatic language detection.",
                "support": true
              },
              "mipOptOut": {
                "description": "Opts out requests from the Deepgram Model Improvement Program.",
                "support": true
              },
              "paragraphs": {
                "description": "Whether to format the transcript into paragraphs.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "punctuate": {
                "description": "Whether to add punctuation to the transcript.",
                "support": true
              },
              "redact": {
                "description": "Specify terms or patterns to redact from the transcript. Can be a string or array of strings.",
                "support": true
              },
              "redactUsage": {
                "description": "Store `[REDACTED]` in Deepgram's usage records in place of the user-supplied text parameters (such as `keyterm`, `replace` and `search`). Does not change the transcription or the response.",
                "support": true
              },
              "replace": {
                "description": "Find and replace terms in the transcript, as `find:replacement`.",
                "support": true
              },
              "search": {
                "description": "Term or phrase to search for in the transcript.",
                "support": true
              },
              "sentiment": {
                "description": "Whether to analyze sentiment in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "smartFormat": {
                "description": "Whether to use smart formatting, which formats written-out numbers, dates, times, etc.",
                "support": true
              },
              "streaming": {
                "description": "Options for live transcription over the /v1/listen (Nova) and /v2/listen (Flux) WebSockets.",
                "support": {
                  "condition": "Streaming transcription only; the Flux turn options are ignored."
                }
              },
              "summarize": {
                "description": "Whether to generate a summary of the transcript. Use 'v2' for the latest version or false to disable.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "topics": {
                "description": "Whether to identify topics in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "uttSplit": {
                "description": "Minimum duration of silence (in seconds) to trigger a new utterance.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "utterances": {
                "description": "Whether to segment the transcript into utterances.",
                "support": {
                  "condition": "Batch transcription only."
                }
              }
            }
          }
        },
        "modelIDs": [
          "base",
          "base-conversationalai",
          "base-finance",
          "base-general",
          "base-meeting",
          "base-phonecall",
          "base-video",
          "base-voicemail"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": {
                "condition": "Returned when automatic language detection is enabled and the API supplies detected_language."
              },
              "segments": true,
              "streaming": true,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "detectEntities": {
                "description": "Whether to detect and tag named entities in the transcript.",
                "support": true
              },
              "detectLanguage": {
                "description": "Whether to enable automatic language detection. When true, Deepgram will detect the language of the audio.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "diarize": {
                "description": "Whether to identify different speakers in the audio.",
                "support": true
              },
              "fillerWords": {
                "description": "Whether to include filler words (um, uh, etc.) in the transcript.",
                "support": true
              },
              "intents": {
                "description": "Whether to identify intents in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "keyterm": {
                "description": "Key terms to boost recognition of. Each list entry is sent as a separate `keyterm` parameter; a single string is one term.",
                "support": false
              },
              "language": {
                "description": "Language to use for transcription. If not specified, Deepgram defaults to English. Use `detectLanguage: true` to enable automatic language detection.",
                "support": true
              },
              "mipOptOut": {
                "description": "Opts out requests from the Deepgram Model Improvement Program.",
                "support": true
              },
              "paragraphs": {
                "description": "Whether to format the transcript into paragraphs.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "punctuate": {
                "description": "Whether to add punctuation to the transcript.",
                "support": true
              },
              "redact": {
                "description": "Specify terms or patterns to redact from the transcript. Can be a string or array of strings.",
                "support": true
              },
              "redactUsage": {
                "description": "Store `[REDACTED]` in Deepgram's usage records in place of the user-supplied text parameters (such as `keyterm`, `replace` and `search`). Does not change the transcription or the response.",
                "support": true
              },
              "replace": {
                "description": "Find and replace terms in the transcript, as `find:replacement`.",
                "support": true
              },
              "search": {
                "description": "Term or phrase to search for in the transcript.",
                "support": true
              },
              "sentiment": {
                "description": "Whether to analyze sentiment in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "smartFormat": {
                "description": "Whether to use smart formatting, which formats written-out numbers, dates, times, etc.",
                "support": true
              },
              "streaming": {
                "description": "Options for live transcription over the /v1/listen (Nova) and /v2/listen (Flux) WebSockets.",
                "support": {
                  "condition": "Streaming transcription only; the Flux turn options are ignored."
                }
              },
              "summarize": {
                "description": "Whether to generate a summary of the transcript. Use 'v2' for the latest version or false to disable.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "topics": {
                "description": "Whether to identify topics in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "uttSplit": {
                "description": "Minimum duration of silence (in seconds) to trigger a new utterance.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "utterances": {
                "description": "Whether to segment the transcript into utterances.",
                "support": {
                  "condition": "Batch transcription only."
                }
              }
            }
          }
        },
        "modelIDs": [
          "enhanced",
          "enhanced-finance",
          "enhanced-general",
          "enhanced-meeting",
          "enhanced-phonecall",
          "nova",
          "nova-2",
          "nova-2-atc",
          "nova-2-automotive",
          "nova-2-conversationalai",
          "nova-2-drivethru",
          "nova-2-finance",
          "nova-2-general",
          "nova-2-medical",
          "nova-2-meeting",
          "nova-2-phonecall",
          "nova-2-video",
          "nova-2-voicemail",
          "nova-general",
          "nova-medical",
          "nova-phonecall"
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
                "description": "Bitrate of the audio in bits per second. Can be a number or predefined enum value.",
                "support": true
              },
              "callback": {
                "description": "URL to which Deepgram would deliver the audio asynchronously. Deepgram answers callback requests with a JSON acknowledgement instead of audio, so `generateSpeech` rejects this option.",
                "support": false
              },
              "callbackMethod": {
                "description": "HTTP method by which the callback request will be made (POST or PUT).",
                "support": false
              },
              "container": {
                "description": "Container format for the output audio (mp3, wav, etc.).",
                "support": true
              },
              "encoding": {
                "description": "Encoding type for the audio output (linear16, mulaw, alaw, etc.).",
                "support": true
              },
              "expressivity": {
                "description": "Flux TTS only (beta): delivery register from -2 (calm) to 2 (animated).",
                "support": true
              },
              "mipOptOut": {
                "description": "Opts out requests from the Deepgram Model Improvement Program.",
                "support": true
              },
              "sampleRate": {
                "description": "Sample rate for the output audio in Hz (8000, 16000, 24000, 44100, 48000).",
                "support": true
              },
              "tag": {
                "description": "Label your requests for the purpose of identification during usage reporting.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "flux"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": {
                "condition": "Computed from the audio that was sent; Flux reports no duration."
              },
              "language": true,
              "segments": true,
              "streaming": true,
              "transcription": false
            },
            "operation": "transcription",
            "providerOptions": {
              "detectEntities": {
                "description": "Whether to detect and tag named entities in the transcript.",
                "support": false
              },
              "detectLanguage": {
                "description": "Whether to enable automatic language detection. When true, Deepgram will detect the language of the audio.",
                "support": false
              },
              "diarize": {
                "description": "Whether to identify different speakers in the audio.",
                "support": false
              },
              "fillerWords": {
                "description": "Whether to include filler words (um, uh, etc.) in the transcript.",
                "support": false
              },
              "intents": {
                "description": "Whether to identify intents in the transcript.",
                "support": false
              },
              "keyterm": {
                "description": "Key terms to boost recognition of. Each list entry is sent as a separate `keyterm` parameter; a single string is one term.",
                "support": true
              },
              "language": {
                "description": "Language to use for transcription. If not specified, Deepgram defaults to English. Use `detectLanguage: true` to enable automatic language detection.",
                "support": false
              },
              "mipOptOut": {
                "description": "Opts out requests from the Deepgram Model Improvement Program.",
                "support": true
              },
              "paragraphs": {
                "description": "Whether to format the transcript into paragraphs.",
                "support": false
              },
              "punctuate": {
                "description": "Whether to add punctuation to the transcript.",
                "support": false
              },
              "redact": {
                "description": "Specify terms or patterns to redact from the transcript. Can be a string or array of strings.",
                "support": {
                  "condition": "Number redaction only (numbers, aggressive_numbers)."
                }
              },
              "redactUsage": {
                "description": "Store `[REDACTED]` in Deepgram's usage records in place of the user-supplied text parameters (such as `keyterm`, `replace` and `search`). Does not change the transcription or the response.",
                "support": true
              },
              "replace": {
                "description": "Find and replace terms in the transcript, as `find:replacement`.",
                "support": false
              },
              "search": {
                "description": "Term or phrase to search for in the transcript.",
                "support": false
              },
              "sentiment": {
                "description": "Whether to analyze sentiment in the transcript.",
                "support": false
              },
              "smartFormat": {
                "description": "Whether to use smart formatting, which formats written-out numbers, dates, times, etc.",
                "support": false
              },
              "streaming": {
                "description": "Options for live transcription over the /v1/listen (Nova) and /v2/listen (Flux) WebSockets.",
                "support": {
                  "condition": "Flux turn options only (eotThreshold, eagerEotThreshold, eotTimeoutMs, languageHints)."
                }
              },
              "summarize": {
                "description": "Whether to generate a summary of the transcript. Use 'v2' for the latest version or false to disable.",
                "support": false
              },
              "topics": {
                "description": "Whether to identify topics in the transcript.",
                "support": false
              },
              "uttSplit": {
                "description": "Minimum duration of silence (in seconds) to trigger a new utterance.",
                "support": false
              },
              "utterances": {
                "description": "Whether to segment the transcript into utterances.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "flux-general-en"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": {
                "condition": "Computed from the audio that was sent; Flux reports no duration."
              },
              "language": {
                "condition": "Returned when a language is detected."
              },
              "segments": true,
              "streaming": true,
              "transcription": false
            },
            "operation": "transcription",
            "providerOptions": {
              "detectEntities": {
                "description": "Whether to detect and tag named entities in the transcript.",
                "support": false
              },
              "detectLanguage": {
                "description": "Whether to enable automatic language detection. When true, Deepgram will detect the language of the audio.",
                "support": false
              },
              "diarize": {
                "description": "Whether to identify different speakers in the audio.",
                "support": false
              },
              "fillerWords": {
                "description": "Whether to include filler words (um, uh, etc.) in the transcript.",
                "support": false
              },
              "intents": {
                "description": "Whether to identify intents in the transcript.",
                "support": false
              },
              "keyterm": {
                "description": "Key terms to boost recognition of. Each list entry is sent as a separate `keyterm` parameter; a single string is one term.",
                "support": true
              },
              "language": {
                "description": "Language to use for transcription. If not specified, Deepgram defaults to English. Use `detectLanguage: true` to enable automatic language detection.",
                "support": {
                  "condition": "Used as a single language hint."
                }
              },
              "mipOptOut": {
                "description": "Opts out requests from the Deepgram Model Improvement Program.",
                "support": true
              },
              "paragraphs": {
                "description": "Whether to format the transcript into paragraphs.",
                "support": false
              },
              "punctuate": {
                "description": "Whether to add punctuation to the transcript.",
                "support": false
              },
              "redact": {
                "description": "Specify terms or patterns to redact from the transcript. Can be a string or array of strings.",
                "support": {
                  "condition": "Number redaction only (numbers, aggressive_numbers)."
                }
              },
              "redactUsage": {
                "description": "Store `[REDACTED]` in Deepgram's usage records in place of the user-supplied text parameters (such as `keyterm`, `replace` and `search`). Does not change the transcription or the response.",
                "support": true
              },
              "replace": {
                "description": "Find and replace terms in the transcript, as `find:replacement`.",
                "support": false
              },
              "search": {
                "description": "Term or phrase to search for in the transcript.",
                "support": false
              },
              "sentiment": {
                "description": "Whether to analyze sentiment in the transcript.",
                "support": false
              },
              "smartFormat": {
                "description": "Whether to use smart formatting, which formats written-out numbers, dates, times, etc.",
                "support": false
              },
              "streaming": {
                "description": "Options for live transcription over the /v1/listen (Nova) and /v2/listen (Flux) WebSockets.",
                "support": {
                  "condition": "Flux turn options only (eotThreshold, eagerEotThreshold, eotTimeoutMs, languageHints)."
                }
              },
              "summarize": {
                "description": "Whether to generate a summary of the transcript. Use 'v2' for the latest version or false to disable.",
                "support": false
              },
              "topics": {
                "description": "Whether to identify topics in the transcript.",
                "support": false
              },
              "uttSplit": {
                "description": "Minimum duration of silence (in seconds) to trigger a new utterance.",
                "support": false
              },
              "utterances": {
                "description": "Whether to segment the transcript into utterances.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "flux-general-multi"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": {
                "condition": "Returned when automatic language detection is enabled and the API supplies detected_language."
              },
              "segments": true,
              "streaming": true,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "detectEntities": {
                "description": "Whether to detect and tag named entities in the transcript.",
                "support": true
              },
              "detectLanguage": {
                "description": "Whether to enable automatic language detection. When true, Deepgram will detect the language of the audio.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "diarize": {
                "description": "Whether to identify different speakers in the audio.",
                "support": true
              },
              "fillerWords": {
                "description": "Whether to include filler words (um, uh, etc.) in the transcript.",
                "support": true
              },
              "intents": {
                "description": "Whether to identify intents in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "keyterm": {
                "description": "Key terms to boost recognition of. Each list entry is sent as a separate `keyterm` parameter; a single string is one term.",
                "support": true
              },
              "language": {
                "description": "Language to use for transcription. If not specified, Deepgram defaults to English. Use `detectLanguage: true` to enable automatic language detection.",
                "support": true
              },
              "mipOptOut": {
                "description": "Opts out requests from the Deepgram Model Improvement Program.",
                "support": true
              },
              "paragraphs": {
                "description": "Whether to format the transcript into paragraphs.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "punctuate": {
                "description": "Whether to add punctuation to the transcript.",
                "support": true
              },
              "redact": {
                "description": "Specify terms or patterns to redact from the transcript. Can be a string or array of strings.",
                "support": true
              },
              "redactUsage": {
                "description": "Store `[REDACTED]` in Deepgram's usage records in place of the user-supplied text parameters (such as `keyterm`, `replace` and `search`). Does not change the transcription or the response.",
                "support": true
              },
              "replace": {
                "description": "Find and replace terms in the transcript, as `find:replacement`.",
                "support": true
              },
              "search": {
                "description": "Term or phrase to search for in the transcript.",
                "support": true
              },
              "sentiment": {
                "description": "Whether to analyze sentiment in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "smartFormat": {
                "description": "Whether to use smart formatting, which formats written-out numbers, dates, times, etc.",
                "support": true
              },
              "streaming": {
                "description": "Options for live transcription over the /v1/listen (Nova) and /v2/listen (Flux) WebSockets.",
                "support": {
                  "condition": "Streaming transcription only; the Flux turn options are ignored."
                }
              },
              "summarize": {
                "description": "Whether to generate a summary of the transcript. Use 'v2' for the latest version or false to disable.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "topics": {
                "description": "Whether to identify topics in the transcript.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "uttSplit": {
                "description": "Minimum duration of silence (in seconds) to trigger a new utterance.",
                "support": {
                  "condition": "Batch transcription only."
                }
              },
              "utterances": {
                "description": "Whether to segment the transcript into utterances.",
                "support": {
                  "condition": "Batch transcription only."
                }
              }
            }
          }
        },
        "modelIDs": [
          "nova-3",
          "nova-3-general",
          "nova-3-medical"
        ]
      }
    ]
    """#
)
