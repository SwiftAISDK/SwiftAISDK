## Quick start

```swift
import SwiftAISDK

let provider = AIProviders.meta(configuration: MetaProviderSettings())
let result = try await provider("muse-spark-1.3").generate(
    LanguageModelRequest(messages: [.user("Explain why the sky is blue.")])
)
print(result.text)
```

Set `META_API_KEY` on the server, pass `apiKey`, or supply an async
`apiKeyProvider` that resolves a fresh credential per request. The default
base URL is `https://api.meta.ai/v1`. Use `MetaProviderSettings` for a proxy,
custom headers and a transport. `metaModelCapabilities` returns the published
endpoint and option descriptions for known model IDs.

## Responses and history

Use `responses` or the callable provider for text and streams. The default
request asks for a detailed reasoning summary and sets `store` to false.
Preserve `providerMetadata["meta"]` when replaying turns, including the item
ID, phase and encrypted reasoning. Text before the last tool call is
commentary unless a phase is already set. Meta reasoning from older OpenAI
history is recognized by its `Q-PaDg` prefix.

`providerOptions["meta"]` takes precedence over `openai`. Set
`reasoningSummary` to null to omit the summary. Effort `none` maps to
`minimal` with a warning. For server-managed history, pass
`previousResponseId` and omit the encrypted reasoning include. Meta cannot
resolve assistant item references sent with `store: true` alone.

```swift
let search = try await provider.responses("muse-ember-1.1").generate(
    LanguageModelRequest(
        messages: [.user("Find the latest Swift release notes.")],
        tools: ["web_search": provider.tools.webSearch(searchContextSize: "low")]
    )
)
print(search.sources)
```

## Images and video

`image("muse-image-1.0")` generates up to ten images per request. Provide
`ImageInputFile` values for JSON edits. Use `size` for the aspect ratio.
Masks, seeds and the separate aspect ratio option produce warnings.
Meta options include `outputFormat`, `reasoningStrength`, `moderation`,
`temperature`, `user` and `toolEnablement`. Each result carries the
reported size, format, background and revised prompt when available.

```swift
let video = provider.video("muse-video-2.0")
let operation = try await video.startVideoGeneration(.init(
    request: .init(prompt: "A lighthouse at dawn", durationSeconds: 4,
                   providerOptions: ["meta": MetaVideoModelOptions(ratio: .widescreen).json])
))
let status = try await video.videoGenerationStatus(.init(operation: operation.operation))
```

Save the operation to resume polling. Each job generates one 720p video at
24 fps with audio. The first frame is a reference image. Add image, video
and audio references with `MetaVideoModelOptions`. A completed status
downloads the MP4 and returns base64 bytes and per-video metadata.
`MetaVideoContentDeliveryError` retains the completed job and HTTP retry
classification so you can retry status without starting a second render.

## Realtime voice

Use `experimentalRealtime("muse-realtime-voice-1.0")` on a trusted server.
The first session update contains the API key. Relay audio to clients and
keep the handshake on the server. The WebSocket takes 24 kHz PCM and
returns audio with transcripts. Use server VAD with a silence duration
of 200, 400, 600, 800 or 1000 ms, or disable turn detection for manual
commit. Set `createResponse` to false to request replies explicitly.
Delegation supports a client handler or a Responses model with web search.
Responses delegation requires a `safetyIdentifier`. Close the transport
to end the conversation.
