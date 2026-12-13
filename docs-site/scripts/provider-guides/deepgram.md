## Quick start

```swift
import Foundation
import SwiftAISDK

let provider = try AIProviders.deepgram()
let model = try provider.transcriptionModel("nova-3")

let audio = try Data(contentsOf: URL(fileURLWithPath: "meeting.wav"))
let result = try await model.transcribe(audio: audio, mimeType: "audio/wav")
print(result.text)
```

For a smaller dependency graph, use `import SwiftAI` and `import SwiftAIDeepgram`
with the native factory `AIProviders.deepgram(configuration: DeepgramProviderSettings())`.
The native factory requires the configuration argument; pass `DeepgramProviderSettings()`
to read `DEEPGRAM_API_KEY` from the environment. Streaming transcription is also
available from `AIProviders.deepgram()` through
`streamingTranscriptionModel(_:webSocketTransport:)`; rotating credentials are
available only on the native provider.

Requests authenticate with a `Token` authorization header.

## Transcription options

Audio is uploaded as a raw body to `/v1/listen`. Pass Deepgram features under
`providerOptions["deepgram"]` with camelCase keys; they are sent as snake_case
query parameters.

```swift
let result = try await model.transcribe(
    audio: audio,
    mimeType: "audio/wav",
    providerOptions: ["deepgram": [
        "smartFormat": true,
        "diarize": true,
        "detectLanguage": true,
        "utterances": true,
        "keyterm": ["Jane Doe", "Acme"],
        "redactUsage": true,
        "detectEntities": true,
    ]]
)
```

Supported keys: `language`, `detectLanguage`, `smartFormat`, `punctuate`,
`paragraphs`, `summarize` (`"v2"` or `false`), `topics`, `intents`, `sentiment`,
`detectEntities`, `redact` (string or array), `replace`, `search`, `keyterm`,
`diarize`, `utterances`, `uttSplit` `fillerWords`, `mipOptOut` and `redactUsage`. Invalid values fail before
the request is sent. Diarization is off unless you set `diarize: true`.

Results include text, word segments, the detected language (when Deepgram
returns `detected_language`) and the duration from `metadata.duration`. Usage is
reported in audio seconds (`result.usage?["seconds"]`), not tokens; both are
omitted when the response has no metadata duration.

For Nova-3 and Flux, pass `keyterm` as a string or a list. Each nonblank
list entry becomes a separate query parameter. `redactUsage` hides supplied
terms in Deepgram usage records. Use `redact` to redact transcript content.

Read `result.providerMetadata["deepgram"]` for `summary`, `topics`, `intents`,
`sentiments`, `utterances`, `entities` and `speakerLabels` when returned.
Speaker labels and entities include `channelIndex`. Per-feature model IDs and
token counts appear under `usage` in that object. Malformed optional records
are skipped. Response warnings follow request warnings in `result.warnings`.

## Speech

`speechModel(_:)` calls `/v1/speak`. Use a full Aura voice ID, or a voice family
(`aura`, `aura-2`) together with `voice` and an optional `language`:

```swift
let speech = try provider.speechModel("aura-2")
let audio = try await speech.generateSpeech(
    "Your order has shipped.",
    voice: "helena",
    format: "wav",
    language: "en"
)
```

With a family ID, `voice` is required and the model becomes
`<family>-<voice>-<language>` (language defaults to `en`; `auto` falls back to
`en` with a warning). A full ID such as `aura-2-helena-en` is used as-is.

- `format`: `mp3` (default), `wav`/`linear16`, `mulaw`, `alaw`, `opus`/`ogg`,
  `flac`, `aac`, `pcm`, or a sample-rate suffix such as `wav_24000` or `ogg_48000`.
  The SDK maps it to Deepgram's encoding, container and sample rate and drops
  combinations Deepgram rejects.
- `speed` is forwarded. `instructions` are not supported and produce a warning.
- `providerOptions["deepgram"]` accepts `encoding`, `container`, `sampleRate`,
  `bitRate`, `mipOptOut` and `tag`. Pass several tags as an array to send repeated `tag` parameters.
- `callback` is rejected before the request, because a callback response contains
  no audio. `callbackMethod` alone is ignored with a warning. Call the REST API
  directly if you need asynchronous callbacks.

Usage is reported in characters (`result.usage?["characters"]`).
Flux TTS uses `/v2/speak` and supports the `expressivity` option.
Use `streamingSpeechModel(_:)` with `flux` and a voice or with an Aura voice
ID to receive audio as text arrives. Set the raw encoding and rate with
`StreamingSpeechRequest.outputFormat`.

## Streaming transcription

On final Nova transcript parts, `providerMetadata["deepgram"]` includes the
returned `entities` and `speakerLabels`. Partial parts only carry `speechFinal`.
Set `detectEntities` for Nova or Enhanced. Base supports this option for
batch transcription only. Flux omits it and warns when enabled.

Nova streams over the v1 `/listen` WebSocket. Send raw PCM16
(`audio/pcm`), μ-law (`audio/pcmu`) or A-law (`audio/pcma`) with a positive sample
rate. Flux transcription models such as `flux-general-en` use `/v2/listen`
with turn-aware transcript events. Use Flux through the streaming selector.

```swift
import SwiftAI
import SwiftAIDeepgram

let deepgram = try AIProviders.deepgram(configuration: DeepgramProviderSettings())
let model = try deepgram.streamingTranscriptionModel("nova-3")
let audioPipe = AIStreamingAudioInput.makeStream()

let result = try await model.stream(StreamingTranscriptionRequest(
    audio: audioPipe.input,
    inputAudioFormat: AIStreamingAudioFormat(mediaType: "audio/pcm", sampleRate: 16_000),
    providerOptions: ["deepgram": ["streaming": [
        "interimResults": true,
        "endpointing": 300,
    ]]]
))
```

Feed audio through `audioPipe.writer` and read `result.stream` as shown in
[Transcribe](../../core/transcribe/). Streaming options live under
`deepgram.streaming`: `interimResults`, `endpointing` (non-negative integer or
`false`), `channels`, `multichannel`, `vadEvents` and `utteranceEndMs` (at least
1000) on Nova. Flux accepts turn settings such as `eotThreshold`,
`eagerEotThreshold` and `eotTimeoutMs`. Batch transcription ignores
`streaming` with a warning.

Credentials resolve once per connection, keepalive runs while input is open, and
finishing the input sends `CloseStream`. Cancelling the consumer closes the socket.
Set `includeRawChunks` on the request to receive unrecognized events. Inject a
custom socket with `DeepgramProviderSettings(webSocketTransport:)`.

## Rotating credentials

`DeepgramProviderSettings(apiKeyProvider:)` takes an async throwing closure that
is called before every authenticated request, so short-lived keys refresh without
recreating the provider. If the closure throws, the request is not sent.
