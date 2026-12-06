import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func fishAudioModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/fish-audio@3.0.66 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "fish-audio",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false,
              "multiSpeaker": false,
              "normalizeLoudness": false
            },
            "operation": "speech",
            "providerOptions": {
              "chunkLength": {
                "description": "Text segment size for processing.",
                "support": true
              },
              "conditionOnPreviousChunks": {
                "description": "Reuse prior audio as context for voice consistency across chunks.",
                "support": true
              },
              "earlyStopThreshold": {
                "description": "Early-stop threshold used in batch processing.",
                "support": true
              },
              "features": {
                "description": "Request-scoped flags passed through to the inference backend, e.g. `['quality-guard']`.",
                "support": true
              },
              "latency": {
                "description": "Latency/quality tradeoff. `normal` gives the best quality, `balanced` reduces latency, and `low` is the fastest.",
                "support": true
              },
              "maxNewTokens": {
                "description": "Maximum audio tokens to generate per text chunk.",
                "support": true
              },
              "minChunkLength": {
                "description": "Minimum characters before splitting into a new chunk.",
                "support": true
              },
              "mp3Bitrate": {
                "description": "Bitrate in kbps for mp3 output. Ignored for other formats.",
                "support": {
                  "condition": "MP3 output only."
                }
              },
              "normalize": {
                "description": "Text normalization for English and Chinese. Helps stability with numbers.",
                "support": true
              },
              "normalizeLoudness": {
                "description": "Loudness normalization. Supported by the S2 family (`s2-pro` and `s2.1-pro`). Fish Audio accepts it on `s1` but ignores it, so the provider emits a warning in that case.",
                "support": false
              },
              "opusBitrate": {
                "description": "Bitrate in bps for opus output, where `-1000` selects automatic. Ignored for other formats.",
                "support": {
                  "condition": "Opus output only."
                }
              },
              "referenceId": {
                "description": "Voice model ID(s). A single ID selects one speaker; an array enables multi-speaker dialogue (S2-Pro models), in which case the text must mark turns with speaker tokens such as `<|speaker:0|>`. The speaker index maps to the position in this array. Takes precedence over the top-level `voice` option.",
                "support": {
                  "condition": "A string selects one voice; arrays require a multi-speaker S2 Pro model and speaker tokens in the prompt."
                }
              },
              "repetitionPenalty": {
                "description": "Values above 1.0 discourage repeated audio patterns.",
                "support": true
              },
              "sampleRate": {
                "description": "Output sample rate in Hz. Falls back to the format default when unset (44100 Hz for wav/pcm/mp3, 48000 Hz for opus).",
                "support": true
              },
              "temperature": {
                "description": "Governs expressiveness. Higher values are more varied, lower values more consistent.",
                "support": true
              },
              "topP": {
                "description": "Controls diversity via nucleus sampling.",
                "support": true
              },
              "volume": {
                "description": "Volume offset in dB. Negative values are quieter.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "s1"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false,
              "multiSpeaker": true,
              "normalizeLoudness": true
            },
            "operation": "speech",
            "providerOptions": {
              "chunkLength": {
                "description": "Text segment size for processing.",
                "support": true
              },
              "conditionOnPreviousChunks": {
                "description": "Reuse prior audio as context for voice consistency across chunks.",
                "support": true
              },
              "earlyStopThreshold": {
                "description": "Early-stop threshold used in batch processing.",
                "support": true
              },
              "features": {
                "description": "Request-scoped flags passed through to the inference backend, e.g. `['quality-guard']`.",
                "support": true
              },
              "latency": {
                "description": "Latency/quality tradeoff. `normal` gives the best quality, `balanced` reduces latency, and `low` is the fastest.",
                "support": true
              },
              "maxNewTokens": {
                "description": "Maximum audio tokens to generate per text chunk.",
                "support": true
              },
              "minChunkLength": {
                "description": "Minimum characters before splitting into a new chunk.",
                "support": true
              },
              "mp3Bitrate": {
                "description": "Bitrate in kbps for mp3 output. Ignored for other formats.",
                "support": {
                  "condition": "MP3 output only."
                }
              },
              "normalize": {
                "description": "Text normalization for English and Chinese. Helps stability with numbers.",
                "support": true
              },
              "normalizeLoudness": {
                "description": "Loudness normalization. Supported by the S2 family (`s2-pro` and `s2.1-pro`). Fish Audio accepts it on `s1` but ignores it, so the provider emits a warning in that case.",
                "support": true
              },
              "opusBitrate": {
                "description": "Bitrate in bps for opus output, where `-1000` selects automatic. Ignored for other formats.",
                "support": {
                  "condition": "Opus output only."
                }
              },
              "referenceId": {
                "description": "Voice model ID(s). A single ID selects one speaker; an array enables multi-speaker dialogue (S2-Pro models), in which case the text must mark turns with speaker tokens such as `<|speaker:0|>`. The speaker index maps to the position in this array. Takes precedence over the top-level `voice` option.",
                "support": {
                  "condition": "A string selects one voice; arrays require a multi-speaker S2 Pro model and speaker tokens in the prompt."
                }
              },
              "repetitionPenalty": {
                "description": "Values above 1.0 discourage repeated audio patterns.",
                "support": true
              },
              "sampleRate": {
                "description": "Output sample rate in Hz. Falls back to the format default when unset (44100 Hz for wav/pcm/mp3, 48000 Hz for opus).",
                "support": true
              },
              "temperature": {
                "description": "Governs expressiveness. Higher values are more varied, lower values more consistent.",
                "support": true
              },
              "topP": {
                "description": "Controls diversity via nucleus sampling.",
                "support": true
              },
              "volume": {
                "description": "Volume offset in dB. Negative values are quieter.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "s2-pro",
          "s2.1-pro"
        ]
      },
      {
        "endpoints": {
          "speech": {
            "capabilities": {
              "instructions": false,
              "multiSpeaker": "unknown",
              "normalizeLoudness": "unknown"
            },
            "operation": "speech",
            "providerOptions": {
              "chunkLength": {
                "description": "Text segment size for processing.",
                "support": true
              },
              "conditionOnPreviousChunks": {
                "description": "Reuse prior audio as context for voice consistency across chunks.",
                "support": true
              },
              "earlyStopThreshold": {
                "description": "Early-stop threshold used in batch processing.",
                "support": true
              },
              "features": {
                "description": "Request-scoped flags passed through to the inference backend, e.g. `['quality-guard']`.",
                "support": true
              },
              "latency": {
                "description": "Latency/quality tradeoff. `normal` gives the best quality, `balanced` reduces latency, and `low` is the fastest.",
                "support": true
              },
              "maxNewTokens": {
                "description": "Maximum audio tokens to generate per text chunk.",
                "support": true
              },
              "minChunkLength": {
                "description": "Minimum characters before splitting into a new chunk.",
                "support": true
              },
              "mp3Bitrate": {
                "description": "Bitrate in kbps for mp3 output. Ignored for other formats.",
                "support": {
                  "condition": "MP3 output only."
                }
              },
              "normalize": {
                "description": "Text normalization for English and Chinese. Helps stability with numbers.",
                "support": true
              },
              "normalizeLoudness": {
                "description": "Loudness normalization. Supported by the S2 family (`s2-pro` and `s2.1-pro`). Fish Audio accepts it on `s1` but ignores it, so the provider emits a warning in that case.",
                "support": "unknown"
              },
              "opusBitrate": {
                "description": "Bitrate in bps for opus output, where `-1000` selects automatic. Ignored for other formats.",
                "support": {
                  "condition": "Opus output only."
                }
              },
              "referenceId": {
                "description": "Voice model ID(s). A single ID selects one speaker; an array enables multi-speaker dialogue (S2-Pro models), in which case the text must mark turns with speaker tokens such as `<|speaker:0|>`. The speaker index maps to the position in this array. Takes precedence over the top-level `voice` option.",
                "support": {
                  "condition": "A string selects one voice; arrays require a multi-speaker S2 Pro model and speaker tokens in the prompt."
                }
              },
              "repetitionPenalty": {
                "description": "Values above 1.0 discourage repeated audio patterns.",
                "support": true
              },
              "sampleRate": {
                "description": "Output sample rate in Hz. Falls back to the format default when unset (44100 Hz for wav/pcm/mp3, 48000 Hz for opus).",
                "support": true
              },
              "temperature": {
                "description": "Governs expressiveness. Higher values are more varied, lower values more consistent.",
                "support": true
              },
              "topP": {
                "description": "Controls diversity via nucleus sampling.",
                "support": true
              },
              "volume": {
                "description": "Volume offset in dB. Negative values are quieter.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "s2.1-pro-free"
        ]
      },
      {
        "endpoints": {
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": true,
              "segments": {
                "condition": "Returned unless ignoreTimestamps is true."
              },
              "streaming": false,
              "transcription": true
            },
            "operation": "transcription",
            "providerOptions": {
              "ignoreTimestamps": {
                "description": "Whether to skip precise timestamps. Mirrors the Fish Audio `ignore_timestamps` parameter, whose API default is `true`. This provider defaults it to `false` so that `result.segments` is populated. Fish Audio documents an added latency cost for audio shorter than 30 seconds; set this to `true` to trade segments for that latency.",
                "support": true
              },
              "language": {
                "description": "Language of the audio. A hint only. Fish Audio passes it to the model, but auto-detection is authoritative and overrides it, so this changes neither the transcript nor the reported language. The detected language is reported as `result.language`.",
                "support": {
                  "condition": "A hint only; automatic detection remains authoritative."
                }
              }
            }
          }
        },
        "modelIDs": [
          "transcribe-1"
        ]
      }
    ]
    """#
)
