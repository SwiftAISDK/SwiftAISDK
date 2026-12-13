## Quick start

```swift
import SwiftAISDK

let provider = try AIProviders.mistral() // reads MISTRAL_API_KEY
let model = try provider.languageModel("mistral-small-latest")
let result = try await model.generateText("Explain Swift optionals in one paragraph.")
print(result.text)
```

With modular packages, `import SwiftAI` and `import SwiftAIMistral`, then call
`AIProviders.mistral(configuration: MistralProviderSettings(...))`. The native
factory requires the `configuration` argument; pass `MistralProviderSettings()` to
read `MISTRAL_API_KEY`.

Streaming transcription and managed voice sessions exist only on the native
`MistralProvider`. To use them from the umbrella module, call
`AIProviders.mistral(configuration:)`.

## Chat models

For both chat responses and the final stream event, `usage.outputTokens`
includes reasoning. A response with 731 completion tokens and 92 reasoning
tokens reports 639 in `outputTextTokens` and 92 in `outputReasoningTokens`.
If the model omits the reasoning count or returns null, the reasoning field
stays nil and all completion tokens count as text. The original usage object
is available in `usage.rawValue`.

`languageModel(_:)` and `chatModel(_:)` use `/v1/chat/completions`. Provider
options go under `providerOptions["mistral"]`:

```swift
let result = try await model.generateText(
    "Solve 37 * 43 step by step.",
    options: LanguageGenerationOptions(
        reasoning: "high",
        providerOptions: ["mistral": ["safePrompt": true, "promptCacheKey": "math-v1"]]
    )
)
```

Supported keys: `reasoningEffort`, `safePrompt`, `parallelToolCalls`,
`structuredOutputs`, `strictJsonSchema`, `documentImageLimit`,
`documentPageLimit` and `promptCacheKey`.

- Portable `reasoning` maps to the nearest supported Mistral effort, preferring the
  lower level. `mistral.reasoningEffort` (`none`, `low`, `high`, `max`) takes
  precedence and is passed through unchanged.
- Unknown and future model IDs are treated as reasoning-capable. Known
  non-reasoning Codestral, Ministral, legacy Mistral Large and Voxtral IDs warn
  instead.
- `zai-glm-5`, `zai-glm-5-3`, `zai-glm-5-3-flash` and `zai-glm-latest` accept
  `low`, `high` and `max`; portable `none` maps to `low` with a warning. Large 4
  also accepts `medium`.
- With `structuredOutputs: false`, the JSON schema is added to the prompt instead
  of being sent as a response format. A schema plus application tools uses a
  synthetic JSON tool, and its arguments become the output text.
- User messages accept images and PDFs. Assistant thinking blocks are kept as
  reasoning.

## Conversations API

For Chat Completions, structured tool results can send text, images and PDFs.
Unsupported parts produce warnings and the supported parts retain their order.
Conversations sends the original content as a JSON string in `function.result`.

`conversation(_:)` uses `/conversations` with Mistral's hosted tools:

```swift
let agent = try provider.conversation("mistral-small-latest")
let result = try await agent.generateText(
    "Find recent astronomy news.",
    tools: LanguageToolOptions(rawTools: ["web_search": MistralTools.webSearch()])
)
print(result.text)
```

`MistralTools.webSearchPremium()` selects premium search. Each call is stateless
(`store: false`) and replays the full prompt; conversation and agent continuation
IDs are not exposed. Sources, usage and streaming events are converted to the
standard result shape.

## Embeddings

```swift
let embedder = try provider.embeddingModel("mistral-embed")
let result = try await embedder.embedMany(["alpha", "beta"])
```

`dimensions` is forwarded. `providerOptions["mistral"]` accepts `outputDimension`,
which overrides `dimensions`, and `outputDtype`.

## Speech

```swift
let speech = try provider.speechModel("voxtral-mini-tts-3")
let audio = try await speech.generateSpeech(
    "[emotion=happy] I like tomato soup.",
    voice: "gb_jane_neutral",
    providerOptions: ["mistral": [
        "expressiveness": 1.5,
        "phonemeHints": ["tomato": ["t", "ə", "m", "ɑ", "t", "oʊ"]],
    ]]
)
```

Voxtral 3 speech (`voxtral-mini-tts-3`, `voxtral-mini-tts-3-0`) accepts
`expressiveness` from 1 to 5 and `phonemeHints`, which maps words to nonempty arrays
of IPA phonemes. Inline delivery tags stay in the text. `refAudio` (a nonempty
string) clones a reference voice and takes precedence over `voice`. It is redacted
from the result's request metadata.

## Transcription

`transcriptionModel("voxtral-mini-transcribe-3")` (also
`voxtral-small-transcribe-3` and their `-3-0` and `-latest` aliases) uses
`/v1/audio/transcriptions`. Options under `providerOptions["mistral"]`:

- `returnLanguage: true` returns the detected language. It cannot be combined with
  a pinned `language`.
- `contextBias` takes nonempty phrases to bias recognition.
- `diarize` and `timestampGranularities` control speaker and timing output.
- Realtime-only options (`targetStreamingDelayMs`, `speakerReferences`,
  `turnDetection`) produce warnings in file transcription.

Language plus timestamps is rejected only for the legacy `voxtral-mini-2507`,
`voxtral-mini-2602` and `voxtral-mini-latest` IDs. Other IDs forward the
combination and let the API validate it.

### Streaming transcription

`streamingTranscriptionModel("voxtral-mini-transcribe-realtime-3")` (alias
`streamingTranscription`) streams PCM16 audio over a WebSocket at 16 kHz by
default. It waits for the handshake, sends 64 KiB frames with backpressure, and
finishes on `transcription.done`. Realtime options include `language`,
`contextBias`, `diarize`, `targetStreamingDelayMs` (80–1200, or 2400),
`speakerReferences` and `turnDetection`. Inject a transport with
`MistralProviderSettings(webSocketTransport:)`. See
[Transcribe](../../core/transcribe/).

## Managed voice sessions

`provider.voiceSessions.create(modelID:sessionConfiguration:)` and
`close(sessionID:)` manage `/audio/sessions` from your server. The returned
`MistralVoiceSession` has the `participantToken` and `serverURL` for a LiveKit
client. The SDK does not include LiveKit media, microphone or playback; use a
LiveKit client for that.

## Rotating API keys

To rotate keys, set `MistralProviderSettings.apiKeyProvider` to an async throwing
closure and pass it to `AIProviders.mistral(configuration:)`. It runs before every
chat, Conversations, embedding, speech, transcription and WebSocket request.
