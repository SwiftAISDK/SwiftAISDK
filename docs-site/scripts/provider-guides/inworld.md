## Quick start

```swift
import SwiftAISDK

let provider = AIProviders.inworld()
let speech = try await provider.speech("inworld-tts-2").speak(
    SpeechRequest(text: "Hello from the AI SDK!", voice: "Ashley")
)
print(speech.audio.count)
```

Copy the Base64 credential from the Inworld Portal to `INWORLD_API_KEY`.
The provider sends it directly with Basic authentication. You can also pass
`apiKey` or an async `apiKeyProvider` in `InworldProviderSettings`.

## Speech and timing

A nonblank voice is required. The default output is MP3. WAV, PCM, Opus,
OGG, FLAC, μ-law and A-law are also supported. Unknown formats produce a
warning and MP3 audio. For automatic language detection, omit `language`
or set it to `"auto"`. Write steering tags inline in the text for TTS 2.
The separate `instructions` parameter produces a warning.

Use `providerOptions["inworld"]` for `sampleRate` (8000–48000 Hz),
`bitRate`, `timestampType` (`WORD` or `CHARACTER`), `applyTextNormalization`,
`enhanceGeneration`, `synthesisContext` and `lipsyncConfig`.
TTS 2 accepts `deliveryMode`, reasoning and custom pronunciation dictionaries.
TTS 2 Flash accepts `temperature` and previous requests. Check `warnings`
for options omitted on the selected model. The result reports character usage
and can include alignment and reasoning under `providerMetadata["inworld"]`.

## Transcribe a recording

```swift
import Foundation
import SwiftAISDK

let audio = try Data(contentsOf: URL(fileURLWithPath: "sample.wav"))
let result = try await AIProviders.inworld().transcription().transcribe(
    AudioTranscriptionRequest(audio: audio, providerOptions: [
        "inworld": ["language": "en-US", "prompts": ["Inworld"]]
    ])
)
print(result.text, result.segments)
```

The synchronous model defaults to `inworld/inworld-stt-1`, automatic
encoding detection and word timestamps. Supply a container such as WAV
for raw PCM. Set `includeWordTimestamps` to false to disable word timings.
The language is a hint. The response can include duration, seconds of usage
and a requested `voiceProfile` in Inworld metadata. This endpoint has no stream.
