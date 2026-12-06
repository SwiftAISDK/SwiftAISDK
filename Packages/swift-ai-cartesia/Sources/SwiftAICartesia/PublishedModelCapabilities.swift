import SwiftAIProvider

/// Endpoint metadata from the published npm model catalog. No credentials are required.
public func cartesiaModelCapabilities(_ modelID: String) -> AIModelCapabilityDescription? {
    publishedModelCatalog.description(for: modelID)
}

// Source: @ai-sdk/cartesia@3.0.83 published model capability lookup.
private let publishedModelCatalog = try! AIModelCapabilityCatalog(
    provider: "cartesia",
    groupsJSON: #"""
    [
      {
        "endpoints": {
          "realtime": {
            "capabilities": {
              "connections": [
                "client-secret-websocket"
              ],
              "conversation": "continuous",
              "keyterms": true,
              "transcription": true,
              "transports": [
                "websocket"
              ],
              "turnDetection": true
            },
            "operation": "realtime",
            "providerOptions": {}
          },
          "transcription": {
            "capabilities": {
              "duration": true,
              "language": true,
              "segments": false,
              "streaming": true,
              "transcription": false
            },
            "operation": "transcription",
            "providerOptions": {
              "language": {
                "description": "The language of the audio (ISO 639-1 code). Defaults to English.",
                "support": {
                  "condition": "Streaming transcription currently supports English only."
                }
              },
              "streaming": {
                "description": "Options for realtime Ink 2 transcription over WebSocket.",
                "support": true
              },
              "timestampGranularities": {
                "description": "The timestamp granularities to populate. Currently only `word` is supported.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "ink-2"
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
              "language": {
                "description": "The language of the audio (ISO 639-1 code). Defaults to English.",
                "support": true
              },
              "streaming": {
                "description": "Options for realtime Ink 2 transcription over WebSocket.",
                "support": false
              },
              "timestampGranularities": {
                "description": "The timestamp granularities to populate. Currently only `word` is supported.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "ink-whisper"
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
                "description": "Bitrate for mp3 output in bits per second (e.g. 32000, 64000, 128000, 192000).",
                "support": true
              },
              "container": {
                "description": "Container format for the output audio (raw, wav, mp3).",
                "support": true
              },
              "emotion": {
                "description": "Emotion of the generated speech. Beta, works best with English. Sonic 3 and newer.",
                "support": false
              },
              "encoding": {
                "description": "Encoding type for the audio output (pcm_f32le, pcm_s16le, pcm_mulaw, pcm_alaw).",
                "support": true
              },
              "language": {
                "description": "The language to generate speech in (ISO 639-1 code).",
                "support": true
              },
              "locale": {
                "description": "The regional locale code to generate speech in (e.g. 'en-GB', 'es-MX'). Supported for Sonic 3.6 and later.",
                "support": {
                  "condition": "Requires Sonic 3.6 or later; cannot be combined with language."
                }
              },
              "normalization": {
                "description": "Controls text normalization ('auto', 'off', or a language or locale code).",
                "support": true
              },
              "pronunciationDictionaryId": {
                "description": "ID of a pronunciation dictionary created with the Cartesia API. Sonic 3 and newer.",
                "support": false
              },
              "sampleRate": {
                "description": "Sample rate for the output audio in Hz (e.g. 8000, 16000, 22050, 24000, 44100, 48000).",
                "support": true
              },
              "speed": {
                "description": "Controls the speed of the generated speech.",
                "support": true
              },
              "volume": {
                "description": "Volume of the generated speech, between 0.5 and 2. Sonic 3 and newer.",
                "support": false
              }
            }
          }
        },
        "modelIDs": [
          "sonic-2",
          "sonic-turbo"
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
                "description": "Bitrate for mp3 output in bits per second (e.g. 32000, 64000, 128000, 192000).",
                "support": true
              },
              "container": {
                "description": "Container format for the output audio (raw, wav, mp3).",
                "support": true
              },
              "emotion": {
                "description": "Emotion of the generated speech. Beta, works best with English. Sonic 3 and newer.",
                "support": true
              },
              "encoding": {
                "description": "Encoding type for the audio output (pcm_f32le, pcm_s16le, pcm_mulaw, pcm_alaw).",
                "support": true
              },
              "language": {
                "description": "The language to generate speech in (ISO 639-1 code).",
                "support": true
              },
              "locale": {
                "description": "The regional locale code to generate speech in (e.g. 'en-GB', 'es-MX'). Supported for Sonic 3.6 and later.",
                "support": {
                  "condition": "Requires Sonic 3.6 or later; cannot be combined with language."
                }
              },
              "normalization": {
                "description": "Controls text normalization ('auto', 'off', or a language or locale code).",
                "support": true
              },
              "pronunciationDictionaryId": {
                "description": "ID of a pronunciation dictionary created with the Cartesia API. Sonic 3 and newer.",
                "support": true
              },
              "sampleRate": {
                "description": "Sample rate for the output audio in Hz (e.g. 8000, 16000, 22050, 24000, 44100, 48000).",
                "support": true
              },
              "speed": {
                "description": "Controls the speed of the generated speech.",
                "support": true
              },
              "volume": {
                "description": "Volume of the generated speech, between 0.5 and 2. Sonic 3 and newer.",
                "support": true
              }
            }
          }
        },
        "modelIDs": [
          "sonic-3",
          "sonic-3.5"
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
                "description": "Bitrate for mp3 output in bits per second (e.g. 32000, 64000, 128000, 192000).",
                "support": true
              },
              "container": {
                "description": "Container format for the output audio (raw, wav, mp3).",
                "support": true
              },
              "emotion": {
                "description": "Emotion of the generated speech. Beta, works best with English. Sonic 3 and newer.",
                "support": "unknown"
              },
              "encoding": {
                "description": "Encoding type for the audio output (pcm_f32le, pcm_s16le, pcm_mulaw, pcm_alaw).",
                "support": true
              },
              "language": {
                "description": "The language to generate speech in (ISO 639-1 code).",
                "support": true
              },
              "locale": {
                "description": "The regional locale code to generate speech in (e.g. 'en-GB', 'es-MX'). Supported for Sonic 3.6 and later.",
                "support": {
                  "condition": "Requires Sonic 3.6 or later; cannot be combined with language."
                }
              },
              "normalization": {
                "description": "Controls text normalization ('auto', 'off', or a language or locale code).",
                "support": true
              },
              "pronunciationDictionaryId": {
                "description": "ID of a pronunciation dictionary created with the Cartesia API. Sonic 3 and newer.",
                "support": "unknown"
              },
              "sampleRate": {
                "description": "Sample rate for the output audio in Hz (e.g. 8000, 16000, 22050, 24000, 44100, 48000).",
                "support": true
              },
              "speed": {
                "description": "Controls the speed of the generated speech.",
                "support": true
              },
              "volume": {
                "description": "Volume of the generated speech, between 0.5 and 2. Sonic 3 and newer.",
                "support": "unknown"
              }
            }
          }
        },
        "modelIDs": [
          "sonic-latest"
        ]
      }
    ]
    """#
)
