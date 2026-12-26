## Quick start

```swift
import SwiftAISDK

// Reads GOOGLE_VERTEX_PROJECT, GOOGLE_VERTEX_LOCATION and a credential
// from the environment (see Authentication below).
let provider = try AIProviders.googleVertex()
let model = try provider.languageModel("gemini-2.5-flash")
let result = try await model.generateText("Write a haiku about Swift.")
print(result.text)
```

With modular packages, `import SwiftAI` and `import SwiftAIGoogleVertex`, then call
`AIProviders.googleVertex(configuration: GoogleVertexProviderSettings(...))`. The
native factory requires the `configuration` argument; pass
`GoogleVertexProviderSettings()` to rely on the environment.

## Authentication

`GoogleVertexProvider` picks the first credential it finds, in this order:

1. `GoogleVertexProviderSettings.apiKeyProvider` (Express Mode, resolved before each request).
2. `apiKey`, or `GOOGLE_VERTEX_API_KEY` (Express Mode).
3. `accessToken`, or `GOOGLE_VERTEX_ACCESS_TOKEN`, then `GOOGLE_ACCESS_TOKEN` (OAuth bearer token).
4. `serviceAccount`, or `GOOGLE_CLIENT_EMAIL` plus `GOOGLE_PRIVATE_KEY` (and optional
   `GOOGLE_PRIVATE_KEY_ID`). The provider signs a JWT and exchanges it for an OAuth
   token before each request. Literal `\n` sequences in `GOOGLE_PRIVATE_KEY` are
   converted to newlines.

If none is present, creating the provider throws `AIError.missingAPIKey`.

**Express Mode** (API key) sends `x-goog-api-key` to
`https://aiplatform.googleapis.com/v1/publishers/google`; project and location are
not needed. Express Mode does not support tuned `endpoints/...` models,
Interactions, Chirp speech or Live transcription; those throw and ask for standard
Google Cloud credentials.

**OAuth and service accounts** need a project and location, from `project` /
`location` or `GOOGLE_VERTEX_PROJECT` / `GOOGLE_VERTEX_LOCATION`, unless you set
`baseURL`. There is no default location here. `global` uses
`aiplatform.googleapis.com`, `us` and `eu` use the regional `rep` hosts, and other
locations use `<location>-aiplatform.googleapis.com`.

```swift
let provider = try AIProviders.googleVertex(settings: GoogleVertexProviderSettings(
    project: "my-project",
    location: "us-central1",
    accessToken: accessToken
))
```

A static `accessToken` is not refreshed. Use a service account, or recreate the
provider when your token expires. Credentials for the hosted
[Claude](../googlevertex-anthropic/), [MaaS](../googlevertex-maas/) and
[xAI](../googlevertex-xai/) adapters work differently; see their guides.

### Rotating Express keys

Set `GoogleVertexProviderSettings.apiKeyProvider` to an async throwing closure. It
runs before every request, enables Express Mode, and must return a nonempty key.
The key is sent as `x-goog-api-key` after your custom headers.

## Gemini Decisions

Use an OAuth access token or service account with a project and location.
Decisions uses the location's `/decisions` endpoint. Express Mode keys are
rejected when creating the model.

```swift
let model = try provider.decisionModel("gemini-decision-2")
let result = try await model.doDecide(.init(
    state: [.text("The order shipped on Tuesday.")],
    questions: ["shipped": .boolean(instructions: "Has the order shipped?", criteria: nil)]
))
print(result.answers["shipped"] as Any)
```

## Gemini language models

`languageModel(_:)` uses Gemini `generateContent`. Model IDs that start with
`endpoints/` target tuned endpoints (OAuth only). Provider options are read from
the first present namespace: `googleVertex`, `vertex`, then `google`. Set
`cacheControl` to `["mode": "OFF"]` to opt out of implicit cache writes for
one request. Gemini
provider metadata (grounding, safety ratings, usage, thought signatures) is
returned under both `googleVertex` and `vertex`. HTTP(S) and `gs://` file URLs are
passed to Vertex without downloading them; file parts with provider references
are not supported on Vertex.

```swift
let result = try await model.generateText(
    "Summarize the release notes.",
    options: LanguageGenerationOptions(
        maxOutputTokens: 2_048,
        providerOptions: [
            "googleVertex": [
                "thinkingConfig": ["thinkingBudget": 1_024],
                "sharedRequestType": "priority",
            ],
        ]
    )
)
```

Useful keys: `thinkingConfig`, `safetySettings`, `cachedContent`,
`responseModalities`, `mediaResolution`, `imageConfig`, `labels`,
`retrievalConfig`, `structuredOutputs`, `audioTimestamp`,
`streamFunctionCallArguments` (Vertex only) and `continuationToken`.

- `sharedRequestType` and `requestType` become the `X-Vertex-AI-LLM-Shared-Request-Type`
  and `X-Vertex-AI-LLM-Request-Type` headers. `serviceTier` is a Gemini API option;
  Vertex drops it with a warning.
- Explicit `thinkingBudget` or `thinkingLevel` overrides the portable `reasoning`
  setting. Gemini 3 models that cannot disable thinking use their lowest level and
  warn when you ask for `none`. Gemini 4 Hydrogen and Neon support `xhigh` and use
  `low` as their minimum.
- Gemini behavior (structured JSON with tools, grounding, continuation) is shared
  with the [Google Generative AI provider](../google-generative-ai/).

### Long outputs

Responses that hit `CONTINUATION` are continued automatically within one call, and
usage is summed. When a call stops at `MAX_TOKENS` or a continued stream fails,
`providerMetadata["googleVertex"]` carries a `continuationToken`. To resume, send it in
provider options with the original prompt and a larger `maxOutputTokens`.
Continued calls also report `groundingMetadataPerRequest` there.

### File inspection

Use `GoogleFilePartOptions.jsonValue` under a file part's `googleVertex`
provider metadata to select document pages, spreadsheet cells, audio offsets,
or video frames and tracks on supported Gemini models. The converter also
accepts the `vertex` and `google` namespaces. Page and sheet indexes are
one-based and media offsets are duration strings such as `"3.5s"`. Gemini
models that support multimodal function results accept these controls on file
parts of tool results, including supported Cloud Storage URLs.

### Tool-result downloads

Remote files in tool results are downloaded through your transport, without the
Express Mode key, up to 7 MiB each by default. Change the limit with
`toolResultDownloads: GoogleVertexToolResultDownloadSettings(maxBytes:)`.

## Interactions

`interactionsModel("gemini-omni-flash-preview")` and `interactionsAgent(_:)` use
the location-scoped Interactions API. They need OAuth or service-account
credentials. Background interactions are polled until they finish.

Use `GoogleInteractionsFileOptions` under the file's `google` provider metadata
for per-file resolution or page, sheet, and clip selections when the model
supports them. For image edits, mark the original and mask with
`referenceType: .baseImage` and `referenceType: .mask`. GenerateContent
uses `GoogleFilePartOptions(imageReferenceType:)` instead.
Client tool results use top-level `function_result` steps, so their
document and audio content can travel with their call ID and signature.

When replaying assistant history, preserve each built-in tool call and
result with its `google` metadata. Vertex uses the shared Interactions
converter for signatures, search type, MCP server name and error status.
The server name distinguishes an MCP tool from a Google tool of the same name.

Pass `GoogleVertexTools.mcpServer(name:url:headers:allowedTools:)` in the
request's `tools` to connect a remote MCP server from an Interactions model.
Gemini uses `headers` to authenticate to the connector, and SDK telemetry
replaces each header value with `[redacted]`. Raw request metadata and the
request diagnostics on provider errors retain the header values.

## Embeddings

```swift
let embedder = try provider.embeddingModel("text-embedding-005")
let result = try await embedder.embedMany(
    ["alpha", "beta"],
    providerOptions: ["googleVertex": ["taskType": "RETRIEVAL_DOCUMENT"]]
)
```

Standard models accept up to 250 values per call. `gemini-embedding-2` and
`gemini-embedding-2-preview` use `embedContent` and accept one value per call.
Options: `taskType`, `title`, `outputDimensionality` (overrides `dimensions`) and
`autoTruncate`.

Give each value its optional media parts in
`providerOptions["googleVertex"]["content"]`. Use `null` for a text-only
value and keep the content array aligned with the input values.
`gemini-embedding-2` merges images, documents, audio and video with text.
Look for per-modality counts in `providerMetadata["googleVertex"]["usageMetadata"]`.
Predict endpoints warn and send the text value alone.

## Images

IDs that start with `gemini-` (for example `gemini-nano-banana-2.1`) use
`generateContent` image output. It takes one input image (binary or `gs://`), no
masks, and uses the typed aspect ratio together with provider `imageConfig`. Imagen
IDs such as `imagen-3.0-generate-002` use the `predict` endpoint. Swift keeps
Imagen, which the JS Vertex provider no longer includes.

## Video

```swift
let video = try provider.videoModel("veo-2.0-generate-001")
let result = try await video.generateVideo(
    "A slow aerial shot over a forest.",
    providerOptions: ["googleVertex": ["pollIntervalMs": 5_000]]
)
```

Veo supports first and last frame images, `referenceImages`, and `generateAudio`;
the top-level `generateAudio` argument takes precedence. Polling defaults to every
10 seconds, with a 10-minute timeout (`pollIntervalMs`, `pollTimeoutMs`).

## Speech

- `chirp*` IDs (for example `chirp-3-hd`) use Cloud Text-to-Speech, which needs
  OAuth or service-account credentials. They return LINEAR16 as WAV, and `speed` sets
  the speaking rate.
- Other IDs (for example `gemini-2.5-flash-tts`) use Gemini TTS. Output is
  WAV-wrapped PCM by default; `format: "pcm"` returns raw 16-bit PCM with a warning.
  Use `multiSpeakerVoiceConfig` in provider options for several speakers.
  `providerMetadata["googleVertex"]` reports `sampleRate` and `mimeType`.

## Transcription

- IDs that start with `gemini` (for example `gemini-3.5-transcribe`) send inline
  audio to `generateContent`. Word timings are requested unless disabled.
- Other IDs (for example `chirp_3`) use Cloud Speech-to-Text v2 and need a project.
  Options include `region`, `languageCodes`, `enableWordTimeOffsets` and
  `enableAutomaticPunctuation`.
- `streamingTranscriptionModel("gemini-3.5-transcribe-live")` streams 16 kHz PCM over
  a regional WebSocket. It needs OAuth credentials with a project and location, and
  interim text can change before final segments arrive. To inject a WebSocket
  transport, use `GoogleVertexProvider(settings:webSocketTransport:)`.

Live transcription uses server voice activity detection by default. Each
completed speech segment is emitted as a final transcript. After the caller
ends audio input, the stream can finish when the server reports that the
last segment reached the end of the audio. If audio ends in silence and there
is no terminal event, the stream finishes after a quiet grace period.

For push-to-talk, set `streaming.automaticActivityDetection.disabled` to `true`
under the selected provider namespace. The SDK brackets the audio with activity
start and end messages, so the server transcribes the whole input as one turn.

Transcription options use the first present namespace of `googleVertex`, `vertex`
and `google`. See [Transcribe](../../core/transcribe/).
