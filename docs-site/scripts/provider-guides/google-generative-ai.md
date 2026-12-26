## Quick start

```swift
import SwiftAISDK

let google = try AIProviders.google()
let model = try google.languageModel("gemini-2.5-flash")
let result = try await model.generateText("Explain how rainbows form in two sentences.")
print(result.text)
```

`AIProviders.google(settings:)` returns the native `GoogleGenerativeAIProvider`.
For a smaller dependency graph, use `import SwiftAI` and `import SwiftAIGoogle`
with `AIProviders.google(configuration: GoogleProviderSettings())`. The native
factory requires the configuration argument; rotating credentials need the
native settings.

The API key is read from `GOOGLE_GENERATIVE_AI_API_KEY`, then `GOOGLE_API_KEY`,
then `GEMINI_API_KEY`, and sent in the `x-goog-api-key` header. Requests go to
`https://generativelanguage.googleapis.com/v1beta` unless you set `baseURL`. For
Gemini on Google Cloud, use [Google Vertex AI](../google-vertex/).

## Models

| Factory | Use with |
| --- | --- |
| `languageModel(_:)` | Gemini GenerateContent: [Generate text](../../core/generate-text/), [Stream text](../../core/stream-text/), [Structured output](../../core/structured-output/), [Tools](../../core/tools/) |
| `interactionsModel(_:)`, `interactionsAgent(_:)` | Gemini Interactions API and hosted agents |
| `embeddingModel(_:)` | [Embeddings](../../core/embeddings/), for example `gemini-embedding-001` |
| `imageModel(_:)` | [Generate image](../../core/generate-image/) with Gemini image or Imagen models |
| `speechModel(_:)` | [Generate speech](../../core/generate-speech/) with Gemini TTS |
| `videoModel(_:)` | [Generate video](../../core/generate-video/) with Veo |
| `decisionModel(_:)`, `extractionModel(_:)`, `evaluationModel(_:)` | [Decide](../../core/decide/), [Extract](../../core/extract/), [Evaluate](../../core/evaluate/) |
| `realtimeModel(_:)` | [Realtime](../../core/realtime/) with Gemini Live |
| `files()` | [Files](../../core/files/) through the Gemini Files API |
| `experimentalBatch()` | [Batch text](../../core/batch-text/) |

Standalone transcription and reranking are not available and throw an
unsupported-model error.

## Provider options

GenerateContent reads these keys from `providerOptions["google"]`; other keys are
ignored:

`responseModalities`, `thinkingConfig`, `cachedContent`, `cacheControl`, `structuredOutputs`,
`safetySettings`, `threshold`, `audioTimestamp`, `labels`, `mediaResolution`,
`imageConfig`, `retrievalConfig`, `serviceTier` and `continuationToken`.

Set `cacheControl` to `["mode": "OFF"]` to opt out of implicit cache writes
for one request. The mode is case-sensitive.

```swift
let result = try await model.generateText(
    "Draft a product description for a hiking backpack.",
    options: LanguageGenerationOptions(providerOptions: [
        "google": [
            "thinkingConfig": ["thinkingBudget": 1024],
            "safetySettings": [
                ["category": "HARM_CATEGORY_HARASSMENT", "threshold": "BLOCK_ONLY_HIGH"],
            ],
        ],
    ])
)
```

- `responseModalities` accepts `TEXT`, `IMAGE` and `AUDIO`.
- `streamFunctionCallArguments`, `sharedRequestType` and `requestType` are Vertex
  options; here they are ignored with a warning.
- `serviceTier` is reported in provider metadata, falling back to the
  `x-gemini-service-tier` response header.

### Thinking

An explicit `thinkingConfig.thinkingBudget` or `thinkingConfig.thinkingLevel`
takes precedence over the portable `reasoning` option. Otherwise:

- Gemini 3 and newer map `reasoning` to a `thinkingLevel` (`low`, `medium`,
  `high`, and `minimal` or `xhigh` where the model supports them). Levels below a
  model's floor, such as `none` on models that cannot disable thinking, move up
  to the lowest supported level with a compatibility warning. Gemini 4 Hydrogen
  and Neon support `xhigh` and use `low` as their minimum.
- Gemini 2.5 maps `reasoning` to a `thinkingBudget`. `none` sends a budget of 0,
  except on Gemini 2.5 Pro, which uses its 128-token minimum.

Reasoning text is returned in `result.reasoning`, and thought signatures are
replayed from message history.

## Structured output and tools

JSON Schema output is converted to Gemini's OpenAPI-style schema, including
enums, constants, `minItems`/`maxItems` and local `$ref` expansion. A request can
combine JSON output with your own function tools: Gemini 3 automatic tool choice
uses native JSON output, and older models or forced tool choice use an internal
response tool whose arguments become the JSON text. Your real tool calls are kept
either way. Strict forced or named tools use `ANY` mode.

The published model catalog controls whether Gemini can mix your function tools
with Google tools. For models such as `gemini-3-pro-image-preview` and
`gemini-3.1-flash-image-preview`, a mixed request sends the Google tools and
reports a warning.

`GoogleTools` creates Gemini built-in tools:

```swift
let result = try await model.generate(LanguageModelRequest(
    messages: [.user("What happened in tech news today?")],
    tools: ["search": GoogleTools.googleSearch()]
))
print(result.sources)
```

Available tools: `googleSearch(searchTypes:timeRangeFilter:)`,
`enterpriseWebSearch()`, `googleMaps()`, `urlContext()`,
`fileSearch(fileSearchStoreNames:metadataFilter:topK:)`, `codeExecution()` and
`vertexRagStore(ragCorpus:topK:)`. Grounding sources appear in `result.sources`
and grounding details in `providerMetadata["google"]`. Tool failures and denials
are sent back as `functionResponse.error`. When a prompt is blocked, Gemini can
return `blockReason` and `blockReasonMessage` in
`providerMetadata["google"]["promptFeedback"]`.

## Long outputs and continuation

For models that return a `CONTINUATION` finish reason, GenerateContent continues
automatically: each request resends the prompt with the returned token, keeps
`maxOutputTokens` as a total budget, and appends the new content to the same
text (or stream). Usage sums every request; the first prompt's count is in
`providerMetadata["google"]["initialPromptTokenCount"]`, and
`groundingMetadataPerRequest` holds one grounding entry per request.

A response that stops at `MAX_TOKENS` exposes
`providerMetadata["google"]["continuationToken"]`. To resume, send the original
prompt with a larger `maxOutputTokens` and the token in
`providerOptions["google"]["continuationToken"]`. If a streamed continuation
fails, the stream reports the error and then finishes with the resumable token.

## Files and media input

Messages accept inline media and documents, URLs, and references
returned by `files()`, which uploads through the Gemini resumable upload API.

Use `GoogleFilePartOptions` to select document pages or layers, spreadsheet
cells or layers, audio offsets, and video frames or tracks on models that
support file inspection. Add the options to each file so multiple selections
can reuse the same upload.

```swift
import Foundation
import SwiftAISDK

let pdf = try Data(contentsOf: URL(fileURLWithPath: "handbook.pdf"))
let selection = GoogleFilePartOptions(
    mediaResolution: .high,
    documentMetadata: .init(startPage: 3, endPage: 4)
)
let message = AIMessage(role: .user, content: [
    .text("Summarize these pages."),
    .file(mimeType: "application/pdf", data: pdf,
          providerMetadata: ["google": selection.jsonValue]),
])
```

Use a `.providerReference` with the `google` key for a MIME-bearing Files API
URL. Gemini tool results can include the same options under each file's
`providerOptions.google` in a `content` model output. Page and sheet indexes
are one-based. GenerateContent audio and video offsets are duration strings
such as `"3.5s"`. `GoogleVideoMetadata` also accepts frame rates in `(0, 24]`.

For a remote video URL passed as `AIContentPart.imageURL`, include `mimeType: "video/mp4"` in the file options.
For GenerateContent video inputs, set `GoogleFilePartOptions(mediaProcessing: .agentic)`
to let Gemini navigate the timeline on demand. Use `.static` for fixed-rate
sampling or `.auto` to let Gemini choose. The setting travels with each file,
including video files returned by tools. Vertex requests accept the same
setting under `googleVertex` or `vertex`.

## Embeddings, images, speech and video

- Embeddings: up to 100 values per call. Set `taskType` and `outputDimensionality`
  under `providerOptions["google"]`; the shared `dimensions` argument also works.
- Images: Gemini image models (such as `gemini-2.5-flash-image`) use
  GenerateContent and accept input images; Imagen models (such as
  `imagen-3.0-generate-002`) use `:predict`. The request `aspectRatio` is merged
  with any `imageConfig` you pass.
- Speech: `speechModel("gemini-2.5-flash-preview-tts")` returns WAV by default
  (Gemini's PCM wrapped in a WAV header); `format: "pcm"` returns raw 16-bit PCM
  with a warning. The default voice is `Kore`; custom voice IDs are rejected.
  Use `providerOptions["google"]["multiSpeakerVoiceConfig"]` for several
  speakers. The sample rate is in `providerMetadata["google"]["sampleRate"]`.
- Video: `videoModel("veo-3.1-generate-preview")` starts a long-running operation
  and polls every 10 seconds for up to 10 minutes; change this with
  `pollIntervalMs` and `pollTimeoutMs` under `providerOptions["google"]`.

### Editing and enlarging images

`gemini-nano-banana-3` accepts image input. Its supported reasoning levels
are `minimal`, `medium` and `high`. Both `none` and `low` map to `minimal`.
To constrain an edit in GenerateContent, mark the original image and the
binary PNG mask on their file parts. White mask pixels may change.

```swift
let base = GoogleFilePartOptions(imageReferenceType: .baseImage)
let mask = GoogleFilePartOptions(imageReferenceType: .mask)
let edit = AIMessage(role: .user, content: [
    .file(mimeType: "image/png", data: originalPNG, providerMetadata: ["google": base.jsonValue]),
    .file(mimeType: "image/png", data: maskPNG, providerMetadata: ["google": mask.jsonValue]),
    .text("Replace the mug inside the mask.")
])
```

Under `providerOptions["google"]["imageConfig"]`, use `imageSize: "8K"`
with `task: "UPSCALE"` to enlarge an image. `SVG_LAYERING` requests a
layered SVG and preview. `background` accepts `AUTO`, `TRANSPARENT` or
`OPAQUE`. The separate image model API accepts image inputs and rejects
a standalone mask argument.

## Interactions API

`interactionsModel(_:)` uses the Interactions API, and `interactionsAgent(_:)`
calls a hosted agent such as `deep-research`:

```swift
let agent = google.interactionsAgent("deep-research")
let report = try await agent.generateText("Survey recent work on solid-state batteries.")
```

Interactions supports function and built-in tools, reasoning, response history,
file input and streaming. The portable `reasoning` option maps to
`thinking_level`; `providerOptions["google"]["thinkingLevel"]` takes precedence.
Agent calls ignore generation controls and warn about each dropped setting.
Requests with `background: true` are polled until they finish.

Attach `GoogleInteractionsFileOptions` under a file's `providerMetadata["google"]`
to select its rendering resolution, document pages, spreadsheet cells, or a
media clip. Select a clip with numeric offsets in seconds. Per-file resolution
takes precedence over the request's `mediaResolution` for images, documents,
and video. Malformed inspection options fail before sending the request.
Use `GoogleInteractionsFileOptions(processing: .auto)` to let Gemini choose
how to process a video. `gemini-helium` supports thinking levels from
`minimal` through `xhigh` and accepts system input in Interactions.
For an image edit use `GoogleInteractionsFileOptions(referenceType: .baseImage)`
and `.mask`. A reference on a non-image part produces a warning. An image
entry in `responseFormat` accepts `imageSize: "8K"` and `background` set
to `auto`, `transparent` or `opaque`. The separate `imageTask` option
selects `upscale` or `svg_layering`. Hosted agents ignore it with a warning.

Client tool results are sent as top-level `function_result` steps. Their ordered
`result` content can include documents and audio along with text, images, and
video when the model supports those inputs.

Keep assistant tool calls and results together when sending history again.
For Google Search, Maps, URL context, file search, code execution and MCP,
the SDK replays the native steps. Their `google` metadata retains the
interaction ID, signatures, search type and MCP server name when supplied.
A server name disambiguates an MCP tool named `file_search` from Google's
own tool. Unknown provider-executed steps are dropped with a warning.

On supported models such as `gemini-4-carbon`, a system message following
conversation history becomes a `system_input` step before the next user turn.
Set `providerMetadata["google"]["systemInput"]` to `true` to emit an explicit
update before the first local user message in a stateful request. Use
`addedTools` and `removedTools` for active registered functions. A function
with `providerOptions["google"]["omitFromRequestTools"]` starts deferred.

Pass `GoogleTools.mcpServer(name:url:headers:allowedTools:)` in a request's tools
to connect a remote MCP server from an Interactions model. Gemini sends these
headers to the connector, and SDK telemetry masks each connector header value.
Raw request metadata and API error diagnostics retain the header values.

## Decisions and extraction

Set `providerOptions["google"]["mediaResolution"]` to `low`, `medium`, `high`
or `ultra_high` for visual evidence. An image, PDF or video can override the
default with its own `providerOptions["google"]["resolution"]`. Audio ignores
the default and rejects a per-file resolution.

```swift
let decision = try await AI.experimentalDecide(
    model: try google.decisionModel("gemini-decision-1"),
    state: .text("The package arrived cracked."),
    questions: ["damaged": .boolean(instructions: "Is the package damaged?")]
)

let extraction = try await AI.experimentalExtract(
    model: try google.extractionModel("gemini-3.8-flash"),
    state: .text("The invoice total is 42 EUR."),
    fields: ["total": .init(type: .number, unit: "EUR")]
)
```

`gemini-decision-*` IDs use Google's native decisions endpoint (Choice, Score and
Boolean questions; Box and provider file references are rejected). Other IDs
passed to `decisionModel(_:)` use a Gemini structured-generation adapter, which
also supports Box. Use `nativeDecisionModel(_:)` to send any other ID to the native
endpoint.

## Transcription and speech translation

Use `transcriptionModel("gemini-3.5-transcribe")` to transcribe recorded audio
through Interactions. `providerOptions["google"]` accepts `languageCodes`,
`customVocabulary`, `mode`, `diarization` and `wordTimestamp`.
`streamingTranscriptionModel("gemini-3.5-transcribe-live")` accepts 16 kHz
PCM16 and returns partial and final segments across a Gemini Live connection.

Use `speechTranslation("gemini-3.5-live-translate-preview")` with
`AI.streamSpeechTranslation` to translate 16 kHz PCM16 into 24 kHz PCM16 and
text. Supply a target language and use the `echoTargetLanguage` Google option
when needed. The model detects the source language.

## Realtime

`realtimeModel("gemini-3.8-live")` connects to Gemini Live over WebSockets. Use
`AIRealtimeSession.connectServer(model:sessionConfiguration:)` on a trusted server,
or an ephemeral client secret on devices. Conversation sessions are supported;
transcription-only sessions are rejected before connecting. Usage is available
from `event.usage`.

### Live Interactions

Select the Interactions endpoint on a trusted server. Start a fresh model for
each connection so turn IDs and function names stay local to the session.

```swift
let model = try google.realtimeModel("gemini-3.8-live", api: .interactions)
let session = try await AIRealtimeSession.connectServer(
    model: model, sessionConfiguration: .init(voice: "Kore")
)
```

The first session update creates an interaction with `store: false`. Turn-based
sessions accept text and audio, and support push-to-talk with
`turnDetection: .init(type: .disabled)`. Set `conversation: .continuous` for
automatic turn-taking and continuous audio. Use `appendVideoFrame(_:mediaType:)`
to send a frame. Closing the session completes the interaction.

## Batches

`experimentalBatch()` runs Gemini batch jobs, including tool content and input
file metadata. Result rows are limited to 64 MiB each by default; change it with
`GoogleProviderSettings(batchResultDownloads: AIBatchResultDownloadSettings(maxLineBytes:))`.

Google's batch endpoint does not reliably enforce JSON schemas. Use
`responseFormat: .json()` for JSON mode. If your shared request carries a schema,
set `providerOptions["google"]["structuredOutputs"]` to `false` to omit it from
the wire request, then validate the batch results locally.

## Rotating credentials

`GoogleProviderSettings(apiKeyProvider:)` takes an async throwing closure that is
called before every authenticated request, including continuation requests, batch
operations, file uploads and processing polls. Upload URLs that do not need a key
receive none. If the closure throws, the request is not sent.
