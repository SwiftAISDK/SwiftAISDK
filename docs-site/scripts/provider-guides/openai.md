## Quick start

```swift
import SwiftAISDK

let provider = try AIProviders.openAI() // reads OPENAI_API_KEY
let model = try provider.languageModel("gpt-6.1-sol")
let result = try await model.generateText("Write one sentence about Swift concurrency.")
print(result.text)
```

With modular packages, `import SwiftAI` and `import SwiftAIOpenAI`, then call
`AIProviders.openAI(configuration: OpenAIProviderSettings(...))`. The native
`configuration` argument has a default, so `AIProviders.openAI()` also works there.

## Umbrella and native providers

| Factory | Returns | Settings |
| --- | --- | --- |
| `AIProviders.openAI(settings:)` (umbrella) | `OpenAICompatibleProvider` | `ProviderSettings` |
| `AIProviders.openAI(configuration:)` (native) | `OpenAIProvider` | `OpenAIProviderSettings` |

Both read `OPENAI_API_KEY` and `OPENAI_BASE_URL`, accept `organization` and
`project` (sent as `OpenAI-Organization` and `OpenAI-Project`), and expose the
same language, completion, embedding, image, speech, streaming translation,
transcription, decision, extraction, files, skills and batch surfaces. Native
settings accept `apiKeyProvider` and a reusable `webSocketTransport`. The native
provider exposes `streamingTranscriptionModel(_:)`.

## Language models

`openaiModelCapabilities(_:)` reads the published endpoint descriptions
without creating a provider. Use its `endpoints` to distinguish Responses,
Chat Completions and media capabilities for a model ID.

- `languageModel(_:)` and `responses(_:)` use the Responses API.
- `chatModel(_:)` (alias `chat(_:)`) uses Chat Completions.

To mark a cache breakpoint in Chat or Responses, set
`providerMetadata["openai"]["promptCacheBreakpoint"]` to `["mode": "explicit"]`
on the system message or a supported content part. GPT-5.6 supports these
breakpoints. For models with an explicit unsupported flag, such as GPT-5.5,
the SDK omits the breakpoints and returns a single warning.
- `completionModel(_:)` uses the legacy Completions API, for example with
  `gpt-3.5-turbo-instruct`.

Provider options go under `providerOptions["openai"]`:

```swift
let result = try await model.generateText(
    "Summarize this design document.",
    options: LanguageGenerationOptions(
        reasoning: "high",
        providerOptions: ["openai": [
            "store": false,
            "parallelToolCalls": false,
            "textVerbosity": "low",
        ]]
    )
)
```

Common Responses keys: `store`, `parallelToolCalls`, `reasoningEffort`,
`reasoningSummary`, `previousResponseId`, `conversation`, `serviceTier`,
`textVerbosity`, `include`, `maxToolCalls`, `promptCacheKey`,
`promptCacheOptions`, `safetyIdentifier`, `user`, `allowedTools` and
`strictJsonSchema`. `systemMessageMode` (`system`, `developer` or `remove`),
`passThroughUnsupportedFiles` and `includeWebSearchSources` control request
conversion and stay out of the request body. Images and PDFs work inline.
GPT-6.3 Astra also accepts inline audio. Use `passThroughUnsupportedFiles`
to send other inline files as generic files. Video always requires a reference.
The `imageDetail` option on a file part sets the
image `detail`. A `serviceTier` the model does not support (`flex`, or
`priority`/`fast`) is removed with a warning in both Responses and Chat.

### Reasoning

Portable `reasoning` maps to the nearest supported effort, rounding down, and never
silently disables reasoning. An explicit `reasoningEffort` is sent unchanged. On
reasoning models, `temperature` and `topP` are removed with warnings. Chat maps
`max` to the highest supported effort. Responses sends `max` to models that
support it. `gpt-6.3-astra`, `gpt-6.2-astra` and `gpt-6.2-sol` accept `low`, `medium`, `high`,
`xhigh` and `max` on Responses. Use Responses for function tools on models such as
GPT-6.2 Astra and Sol whose Chat Completions configuration requires disabling reasoning.
On `o3-mini` and `o4-mini`, portable `none` maps to `low` with a compatibility warning.

### Audio and video input

Only the exact model ID `gpt-6.3-astra` supports these inputs on Responses.
Chat Completions and dated aliases keep their existing capabilities.

```swift
import Foundation
import SwiftAI
import SwiftAIOpenAI

let provider = try AIProviders.openAI(configuration: .init())
let model = try provider.languageModel("gpt-6.3-astra")
let pcm = try Data(contentsOf: URL(fileURLWithPath: "sample.pcm"))
let format = OpenAIResponsesFilePartOptions(
    audioFormat: .pcm(sampleRate: 16000),
    promptCacheBreakpoint: ["mode": "explicit", "ttl": "30m"]
)
let message = AIMessage(role: .user, content: [
    .file(mimeType: "audio/pcm", data: pcm, providerMetadata: format.providerMetadata()),
    .providerReference(mimeType: "video/mp4", reference: ["openai": "file-abc123"]),
    .text("At what point in the video does this sound occur?")
])
let answer = try await model.generate(.init(
    messages: [message], tools: ["inspect_video": OpenAITools.videoRead()]
))
print(answer.text)
```

Replace `file-abc123` with an uploaded video ID. For audio, use inline data
or a Files API reference. WAV, MPEG, MP4, WebM and Ogg containers work without
format settings. Raw PCM must be mono signed 16-bit little-endian with an
integer sample rate from 8,000 to 48,000 Hz. To pass a legacy file ID, use
`try format.uploadedFile(mimeType: "audio/pcm", fileID: "file-audio123")`.
Remote URLs and inline video bytes are unsupported. Video references omit
cache breakpoints and report a warning.

For local video, register `OpenAITools.videoRead(execution: .client)` and pass
a local video ID in the provider reference. The application handles calls
under the registered tool name. A `metadata` result supplies `durationSeconds`,
`width`, `height`, `sourceFps` and `hasAudio` in `output`. A `read` result can
return timestamped frames with `imageUrl` and audio with `startSeconds` and
`audioUrl`. Preserve call IDs and item metadata when replaying history.
Omit `previousResponseId`. Client execution defaults to `store: false` when
there is no conversation. Both modes require a single video read tool and
matching execution modes on the reference and tool.

Adapters using `OpenAIModelConfiguration` can set `providerOptionsName` to
select the options and response metadata key. Request options fall back to
`openai` when that key is absent. Set
`supportsEncryptedReasoningWithPreviousResponseId` to `false` to suppress
automatic `reasoning.encrypted_content` on continuations. Explicit includes
are preserved.

### Structured output

JSON schemas are normalized for OpenAI's strict mode. Chat and Responses send a
schema as `json_schema` (strict by default) and a schemaless JSON format as
`json_object`. Function tools default to `strict: false`. For JSON responses, the last `final_answer` message becomes
`structuredOutputText`, while `text` keeps every message, drafts included.

### Prompt caching

`promptCacheOptions` accepts `mode` (`implicit` or `explicit`), `ttl` (`30m` or
`12h`) and `prewarm: true`. A prewarm call can return no text and zero output
tokens. Cache-write totals are reported in `TokenUsage`. A system message or a
user text, image or file part can set a breakpoint through
`providerMetadata["openai"]["promptCacheBreakpoint"]`.

### Interrupted streams

Responses overload errors before content starts can use the request retry
budget even after the server has accepted the stream. Terminal account or
quota errors surface without consuming another attempt. See
[stream retry behavior](../../core/stream-text/#retry-behavior).

A Chat, Completion or Responses stream that ends without a completion signal
finishes with reason `interrupted`. Keep the partial output and decide whether to
retry; tool execution and automatic continuation stop for that response.

## Hosted tools

`OpenAITools` provides Responses tools, including `webSearch`, `fileSearch`,
`codeInterpreter`, `imageGeneration`, `mcp`, `shell`, `localShell`,
`applyPatch`, `computer`, `toolSearch` and `programmaticToolCalling`.

```swift
let result = try await model.generateText(
    "What changed in the latest Swift release?",
    tools: LanguageToolOptions(rawTools: ["web_search": OpenAITools.webSearch()])
)
print(result.sources)
```

`webSearchPreview` is deprecated; use `webSearch`. Citations are available on
the text content separately from `result.sources`. To limit which tools the model
may call, set `allowedTools` in provider options.

For image search, use `OpenAITools.webSearch(searchContentTypes: ["image", "text"],
imageSettings: ["maxResults": 3, "caption": true])`. Responses requests include
`web_search_call.results` automatically for image searches. Read the tool result's
`results` array for `imageResult` and `textResult` entries. An image result
includes `imageUrl` and `sourceWebsiteUrl`, with optional dimensions, thumbnail
and caption. The SDK can replay these results with `store: false`.

## Embeddings, images, speech and transcription

```swift
let embedder = try provider.embeddingModel("text-embedding-3-small")
let vectors = try await embedder.embedMany(["alpha", "beta"])

let image = try provider.imageModel("gpt-image-1")
let picture = try await image.generateImage("A lighthouse at dusk", size: "1024x1024")

let tts = try provider.speechModel("gpt-4o-mini-tts")
let speech = try await tts.generateSpeech("Hello!", voice: "alloy")
```

- Image edits take `files` and an optional `mask`. Input URLs are downloaded
  through your transport.
- Transcription models include `whisper-1`, `gpt-4o-transcribe` and
  `gpt-4o-transcribe-diarize`. Whisper defaults to `verbose_json`, and diarization
  to `diarized_json`. Shared `timestampGranularities` requests word and segment
  timings, which only `verbose_json` returns. `providerMetadata["openai"]["languages"]`
  lists the detected languages.
- Native streaming transcription uses `streamingTranscriptionModel(_:)` with
  `gpt-transcribe`, `gpt-live-transcribe`, `gpt-realtime-whisper`, `whisper-1`,
  `gpt-4o-transcribe` or `gpt-4o-mini-transcribe`. See
  [Transcribe](../../core/transcribe/).
  Set `providerOptions["openai"]["prompt"]` for audio context on all of these
  models except `gpt-realtime-whisper`. Only `gpt-transcribe` and
  `gpt-live-transcribe` accept `keywords` in a stream. Unsupported hints
  produce warnings in the first stream event.

## Streaming speech translation

```swift
let openai = try AIProviders.openAI()
let model = try openai.speechTranslation("gpt-realtime-translate")
let result = AI.streamSpeechTranslation(
    model: model,
    request: .init(
        audio: audioPipe.input,
        inputAudioFormat: .init(mediaType: "audio/pcm", sampleRate: 24_000),
        targetLanguage: "es"
    )
)
for try await part in try result.fullStream {
    if case let .outputTextDelta(_, delta, _) = part { print(delta, terminator: "") }
}
let translation = try await result.translationText
```

The socket accepts and emits 24 kHz PCM16. Use the stream to receive both
translated audio and source and translated text. Set up the input with
`AIStreamingAudioInput.makeStream()` for incremental audio.
The umbrella factory accepts a custom transport through
`speechTranslation(_:webSocketTransport:)`.

## Decisions, extraction and realtime

- `decisionModel("gpt-6-luna")` uses the native `/decisions` endpoint with
  [`AI.experimentalDecide`](../../core/decide/). It ignores `maxOutputTokens` and
  `reasoning`, with a warning.
- `extractionModel(_:)` extracts typed fields through Responses; see
  [Extract](../../core/extract/).
- `experimentalRealtime("gpt-realtime")` opens a turn-based WebSocket. Use
  `api: .realtime` or `api: .live` to override model-based selection. A
  transcription session sends its model in the session update. Video frames
  are ignored on the turn-based endpoint. To issue a short-lived token on
  your server, call `try await model.doCreateClientSecret(.init(expiresAfterSeconds: 60))`.
  Keep the API key on the server. Live requires a server connection.
- `experimentalRealtime("gpt-live-1.2")` opens an OpenAI Live server WebSocket
  session. The factory also supports `gpt-live-1` and `gpt-live-1.1`. Set
  `providerOptions["openai"]["speechEagerness"]` to `low`, `medium` or `high`
  to control reply timing. See [Realtime](../../core/realtime/).
  Browser WebRTC is not available.

## Files, skills and batch

`files()` uploads, lists, downloads and deletes files; `skills()` manages skills
for the shell tool. `experimentalBatch()` and `batchLanguageModel(_:)` run
Responses Batch jobs. `batchResultDownloads` limits each downloaded result line
to 64 MiB by default. See [Files](../../core/files/) and
[Batch text](../../core/batch-text/).

Set `providerOptions["openai"]["outputFileExpiresAfter"]` on batch start to retain
the output and error files for 3,600 to 2,592,000 seconds from file creation.
Omit the setting to use the provider default. Status and each listed batch's
status include any known file IDs under `providerMetadata["openai"]` as
`outputFileId` and `errorFileId`. Download a file before its retention window ends.

Responses streaming accepts individual SSE events up to 512 MiB to handle
completion events that repeat generated images.

## Advanced features

### Mid-conversation configuration updates

`providerOptions["openai"]["textFormat"]` sets the initial Responses text format
separately from output parsing. To change settings partway through the history,
insert an empty system message whose `providerMetadata["openai"]` carries
`reasoningEffortUpdate` (`none`, `low`, `medium`, `high`, `xhigh`, `max`),
`textFormatUpdate` or `additionalTools`. It is sent at that position:

```swift
let update = AIMessage(
    role: .system,
    content: [],
    providerMetadata: ["openai": ["reasoningEffortUpdate": "low"]]
)
```

Format and effort updates need a supported configuration-update model, such as
GPT-5.6 Sol or GPT-6 Astra, in standard reasoning mode, without
automatic compaction or `truncation: "auto"`; otherwise they throw before sending.
Updates cannot be in consecutive messages, so put a format change and an effort
change in the same empty message. Non-empty system messages with these keys throw.

### Tools loaded during a conversation

Set `providerMetadata["openai"]["additionalTools"]` on an empty system message or
an ordinary `AIToolResult`. Responses inserts the selected tools at the system
message's position or immediately after the tool result.

Register every tool you want to load in the current request's `tools`. For
function tools, `providerOptions.openai.omitFromRequestTools: true` keeps the
function registered while omitting it from the top-level tool list. Use automatic
tool choice for those functions.

Each history entry selects the registered definition by type and name. Functions
still require object `parameters` in history, and namespaces require a
`description` and a nonempty `tools` list. The provider uses the registered
description, schema, strictness, deferred loading and custom format. A namespace
loads only the registered members named in its entry. Unregistered entries and
conflicting `strict` or `defer_loading` values produce warnings.

Functions that restrict `allowedCallers` are skipped. A request with
`allowedTools` can load eligible function and custom tools in its allow-list.
Namespace entries are skipped while that list applies.

### Prompt-cache diagnostics

Set `promptCacheOptions.comparisonResponseId` to an earlier response ID to request
cache comparison diagnostics. Unary, streaming and batch results return the raw
fields in `providerMetadata["openai"]["promptCacheDiagnostics"]`.

### Input transformations

OpenAI can change input before generation, for example by removing a reasoning
item because its prefix, model or end user differs. On a generation result,
stream finish or successful batch item, read
`providerMetadata["openai"]["inputTransformations"]`. Each entry has `type`,
`action`, `reason` and an optional `id`. An empty array is preserved when sent.
A missing or null field leaves the metadata key absent. A stream that reports a
failure after output begins can include transformations in its finish metadata.

### Decision evidence limits

Decisions send JSON objects, and nonempty arrays of objects, as native
`input_json` when they nest at most 32 levels deep, contain at most 10,000 values
and encode to at most 256 KiB of UTF-8. Larger or other values are sent as JSON
text. Image evidence accepts PNG, JPEG, WebP and GIF. `promptCacheKey` is
supported in Decisions provider options.

### GPT Image controls

Image provider options accept `complexity` (`low`, `medium`, `high`),
`safetyIdentifier` (up to 128 characters), `outputFormat`, `outputCompression`,
`inputFidelity` and, for edits, `markup`. Generation can output `gif`, with
`frameCount` (2–64) and `frameDurationMs` (20–2000). Edits reject `gif` output and
ignore frame settings. `markup` can be a base64 data URL or a URL that is
downloaded; it cannot be combined with `mask`. Invalid values throw before the
request is sent. Image files, masks and markup are downloaded through your transport.

GPT Image 2.6 also accepts `outputFormat: "svg"` for generation and editing.
Use `maxImagesPerCall: 1` for several SVGs. Projects with SVG author selection
can set `svg.model` and `svg.reasoning.effort`. Read the returned MIME type
from `mediaTypes` and the author model's token counts from
`providerMetadata["openai"]?["images"]?[0]?["svgUsage"]`.

### MCP tunnels

`OpenAITools.mcp(serverLabel:..., tunnelID:)` connects through a secure tunnel.
Each MCP tool needs exactly one target: `serverURL`, `connectorID`, or `tunnelID`
alone. Combining `tunnelID` with the others throws.

### Shell output limits

Shell tool calls keep `action.timeoutMs` and `action.maxOutputLength` when OpenAI
returns them, and shell results expose `maxOutputLength`. Replaying history with
`store: false`, or sending a tool result, keeps that limit. Shell calls in container
environments are marked provider-executed; calls for local execution stay client calls.
`OpenAITools.shellAllowlistNetworkPolicy(allowedDomains:domainSecrets:)` and
`shellDisabledNetworkPolicy()` control container network access.

### Telemetry redaction

OpenAI tool credentials, such as MCP authorization, are removed from telemetry
copies. The request and response values returned to your app are unchanged.

## Rotating API keys

To rotate keys, set `OpenAIProviderSettings.apiKeyProvider` to an async throwing
closure and pass it to `AIProviders.openAI(configuration:)`. It runs before every
authenticated request and WebSocket connection, including Files, Skills and Batch.
Explicit authorization headers still take precedence.
