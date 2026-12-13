import SwiftAIProvider

/// Looks up a known Inworld model without resolving credentials.
public func inworldModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/inworld@3.0.1 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "inworld",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "customPronunciation": true,
              "deliveryMode": true,
              "instructions": false,
              "reasoning": true,
              "steering": true,
              "temperature": false
            },
            "operation": "speech",
            "providerOptions": {
              "applyTextNormalization": {
                "description": "Controls automatic text normalization for numbers, dates, times, and abbreviations (`ON` or `OFF`).",
                "support": true
              },
              "bitRate": {
                "description": "Bitrate in bits per second for compressed audio formats (`MP3`, `OGG_OPUS`). Defaults to 128000 on the API. Mapped to `audioConfig.bitRate`.",
                "support": {
                  "condition": "Applies to compressed formats (MP3 and OGG_OPUS) only."
                }
              },
              "deliveryMode": {
                "description": "Controls how varied the output is (`STABLE`, `BALANCED`, or `CREATIVE`). Only supported by `inworld-tts-2`; ignored on other models.",
                "support": true
              },
              "enableCustomPronunciation": {
                "description": "Applies workspace custom pronunciations saved in the Inworld Portal. Requires `inworld-tts-2` and a matching `language`. Do not combine with `pronunciationDictionarySettings`.",
                "support": true
              },
              "enhanceGeneration": {
                "description": "Applies denoising to the synthesized audio to reduce background noise and artifacts.",
                "support": true
              },
              "lipsyncConfig": {
                "description": "Requests viseme timing for lip-sync in `timestampInfo.lipsyncAlignment`. Passing an empty object enables lip-sync with the default `OPENXR` viseme set.",
                "support": true
              },
              "pronunciationDictionarySettings": {
                "description": "Selects saved pronunciation dictionaries by resource name in priority order. Requires `inworld-tts-2` and an explicit `language`. Do not combine with `enableCustomPronunciation`.",
                "support": true
              },
              "sampleRate": {
                "description": "Synthesis sample rate in Hz (8000 to 48000). Mapped to `audioConfig.sampleRateHertz`.",
                "support": true
              },
              "synthesisContext": {
                "description": "Context from earlier requests in the session (`previousRequests`) and optional steering reasoning (`reasoning`, `reasoningContext` on `inworld-tts-2`).",
                "support": true
              },
              "temperature": {
                "description": "Sampling temperature between 0 and 2 (default 1.0). Ignored on `inworld-tts-2` (use `deliveryMode` instead).",
                "support": false
              },
              "timestampType": {
                "description": "Controls timestamp alignment metadata returned with the audio (`WORD` or `CHARACTER`).",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "inworld-tts-2"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "customPronunciation": false,
              "deliveryMode": false,
              "instructions": false,
              "reasoning": false,
              "steering": false,
              "temperature": true
            },
            "operation": "speech",
            "providerOptions": {
              "applyTextNormalization": {
                "description": "Controls automatic text normalization for numbers, dates, times, and abbreviations (`ON` or `OFF`).",
                "support": true
              },
              "bitRate": {
                "description": "Bitrate in bits per second for compressed audio formats (`MP3`, `OGG_OPUS`). Defaults to 128000 on the API. Mapped to `audioConfig.bitRate`.",
                "support": {
                  "condition": "Applies to compressed formats (MP3 and OGG_OPUS) only."
                }
              },
              "deliveryMode": {
                "description": "Controls how varied the output is (`STABLE`, `BALANCED`, or `CREATIVE`). Only supported by `inworld-tts-2`; ignored on other models.",
                "support": false
              },
              "enableCustomPronunciation": {
                "description": "Applies workspace custom pronunciations saved in the Inworld Portal. Requires `inworld-tts-2` and a matching `language`. Do not combine with `pronunciationDictionarySettings`.",
                "support": false
              },
              "enhanceGeneration": {
                "description": "Applies denoising to the synthesized audio to reduce background noise and artifacts.",
                "support": true
              },
              "lipsyncConfig": {
                "description": "Requests viseme timing for lip-sync in `timestampInfo.lipsyncAlignment`. Passing an empty object enables lip-sync with the default `OPENXR` viseme set.",
                "support": true
              },
              "pronunciationDictionarySettings": {
                "description": "Selects saved pronunciation dictionaries by resource name in priority order. Requires `inworld-tts-2` and an explicit `language`. Do not combine with `enableCustomPronunciation`.",
                "support": false
              },
              "sampleRate": {
                "description": "Synthesis sample rate in Hz (8000 to 48000). Mapped to `audioConfig.sampleRateHertz`.",
                "support": true
              },
              "synthesisContext": {
                "description": "Context from earlier requests in the session (`previousRequests`) and optional steering reasoning (`reasoning`, `reasoningContext` on `inworld-tts-2`).",
                "support": {
                  "condition": "previousRequests is supported; reasoning and reasoningContext require inworld-tts-2."
                }
              },
              "temperature": {
                "description": "Sampling temperature between 0 and 2 (default 1.0). Ignored on `inworld-tts-2` (use `deliveryMode` instead).",
                "support": true
              },
              "timestampType": {
                "description": "Controls timestamp alignment metadata returned with the audio (`WORD` or `CHARACTER`).",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "inworld-tts-2-flash"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": false,
              "segments": {
                "condition": "Returned when includeWordTimestamps is true (the default)."
              },
              "streaming": false,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "audioEncoding": {
                "description": "Audio encoding sent in `transcribeConfig.audioEncoding` (`AUTO_DETECT`, `LINEAR16`, `MP3`, `OGG_OPUS`, `FLAC`, `MP4`, `MXF`, or `WEBM`). Defaults to `AUTO_DETECT`. The synchronous endpoint requires a container format (WAV, MP3, OGG, FLAC, M4A, or WebM).",
                "support": true
              },
              "includeWordTimestamps": {
                "description": "Whether to include per-word timing information in the response. Defaults to `true` in this provider so that `result.segments` is populated; set to `false` to disable.",
                "support": true
              },
              "language": {
                "description": "Language hint in ISO 639-1 or BCP-47 format (e.g. `en`, `en-US`). Biases recognition and constrains the output script for supported languages.",
                "support": {
                  "condition": "A hint only; the model detects the spoken language and does not return a detected language code."
                }
              },
              "numberOfChannels": {
                "description": "Number of audio channels. Optional for container formats where the channel count is read from the file header.",
                "support": true
              },
              "prompts": {
                "description": "Custom vocabulary terms (names, jargon, acronyms) that softly bias recognition (up to 100 prompts per request).",
                "support": true
              },
              "sampleRate": {
                "description": "Sample rate of the audio in Hz (`sampleRateHertz`). Optional for container formats where the sample rate is read from the file header.",
                "support": true
              },
              "voiceProfile": {
                "description": "Voice profile detection settings (`enableVoiceProfile`, `topN`, `allowedLabels`). Mapped to `transcribeConfig.voiceProfileConfig`.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "inworld/inworld-stt-1"
        ]
      }
    ]
    """#
)
