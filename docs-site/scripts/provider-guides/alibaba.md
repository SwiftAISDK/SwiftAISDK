## Quick start

```swift
import SwiftAISDK

let provider = try AIProviders.alibaba()
let model = try provider.languageModel("qwen-plus")
let result = try await model.generateText("Explain DashScope in one sentence.")
print(result.text)
```

With modular packages, `import SwiftAI` and `import SwiftAIAlibaba`, then call
`AIProviders.alibaba(configuration: AlibabaProviderSettings(...))`. The native
factory requires the configuration argument; pass `AlibabaProviderSettings()` to
use environment credentials.

Requests go to the international DashScope OpenAI-compatible endpoint
(`https://dashscope-intl.aliyuncs.com/compatible-mode/v1`) unless you set
`baseURL`. `chatModel(...)` is an alias for `languageModel(...)`.

Embeddings and video use DashScope native endpoints with their own settings:
`embeddingBaseURL` (default `https://dashscope-intl.aliyuncs.com/api/v1`) and
`videoBaseURL` (default `https://dashscope-intl.aliyuncs.com`). They do not follow
`baseURL`, so set them too when you target another region. `includeUsage`
(default `true`) controls `stream_options.include_usage` on streaming chat calls.
The umbrella accepts the same options through
`AIProviders.alibaba(settings:videoBaseURL:embeddingBaseURL:includeUsage:)`; when
the umbrella leaves a URL unset, it keeps deriving it from a custom `baseURL`.

User messages accept text, images, audio and video. Supply inline audio with
`.data(mimeType: "audio/wav", data: bytes)` or a hosted recording with
`.providerReference(mimeType: "audio/mpeg", reference: ["alibaba": url])`.
The chat API takes the format separately from the audio data. For inline
`audio/*`, the SDK detects the subtype from the bytes. Unsupported file
types and provider file IDs throw `AIError.invalidArgument` before sending.

## Thinking and reasoning

Pass Alibaba options under `providerOptions["alibaba"]`:

```swift
let result = try await model.generateText(
    "Plan a three-day trip to Hangzhou.",
    options: LanguageGenerationOptions(
        providerOptions: [
            "alibaba": [
                "enableThinking": true,
                "thinkingBudget": 4096,
                "parallelToolCalls": false,
            ],
        ]
    )
)
```

- `enableThinking` (Boolean) and `thinkingBudget` (positive number) are sent as
  `enable_thinking` and `thinking_budget`. When set, they take precedence over the
  portable `reasoning` option.
- `reasoningEffort` sends a provider level as `reasoning_effort`. A portable
  `reasoning` level follows the model's supported levels and warns when it maps
  to another effort. For example, Qwen 3.7 maps `max` to `xhigh` and GLM 5.3
  accepts `low`, `high` and `max`.
- Older Qwen models use `enable_thinking` and a token budget. `none` disables
  thinking on these models. `minimal` through `max` use 2, 10, 30, 60, 90 and
  95 percent of 16,384 tokens with a 1,024 token minimum.
- `preserveThinking` (Boolean) replays assistant reasoning from earlier turns.
  It defaults to on for Qwen 3.6, 3.7 and 3.8 models such as `qwen3.8-flash`;
  otherwise only reasoning after the last user message is sent, and
  reasoning-only assistant turns are dropped.
- Invalid option types throw `AIError.invalidArgument` before the request.

Usage reports cache reads and writes from `prompt_tokens_details`.
When present, raw usage also includes the separate five-minute and one-hour
cache write counts.

## Prompt caching

Set `promptCacheOptions.mode` to `implicit` for an automatic breakpoint or
`explicit` for message and part cache markers. `promptCacheOptions.ttl` accepts
`5m` and `1h`.

Mark explicit cache breakpoints with `cacheControl` under the `alibaba` provider
metadata of a message or content part:

```swift
let system = AIMessage(
    role: .system,
    content: [.text(longInstructions)],
    providerMetadata: ["alibaba": ["cacheControl": ["type": "ephemeral"]]]
)
```

The marker is sent as `cache_control` on a text (or image) content block. A
part-level marker wins over the message-level one; a message-level marker on a
multi-part user or tool message applies to its last part. Alibaba honours at
most four breakpoints; additional markers are still sent and produce an `other`
warning.

## Structured output

`qwen3.7-plus`, `qwen3.7-flash`, `qwen3.7-max`, `qwen3.8-max`, `qwen3.8-flash`
and their dated variants receive a native JSON Schema response format. Other
models fall back to JSON Object mode: the schema is injected into the system
message, validated locally, and a compatibility warning is returned. See
[Structured output](../../core/structured-output/).

## Embeddings

```swift
let embedder = try provider.embeddingModel("text-embedding-v4")
let embedding = try await embedder.embed(
    "Hello",
    providerOptions: ["alibaba": ["textType": "query", "outputType": "dense&sparse"]]
)
```

- `textType`: `"query"` or `"document"`.
- `dimension`: positive number; overrides the shared `dimensions` argument.
- `outputType`: `"dense"` or `"dense&sparse"`. Sparse vectors are returned in
  `providerMetadata["alibaba"]["sparseEmbeddings"]`. `"sparse"` alone is rejected
  because results must contain dense vectors.

## Video generation

```swift
let video = try provider.videoModel("wan2.6-t2v")
let result = try await video.generateVideo(
    "A paper boat drifting down a rainy street",
    resolution: "1280x720",
    providerOptions: ["alibaba": ["promptExtend": true, "watermark": false]]
)
print(result.urls)
```

Video requests are submitted as tasks and polled until they finish. The request
protocol is chosen from the Wan version in the model ID:

- `wan2.6` and earlier (including `wanx2.1` IDs) use legacy size fields.
  `aspectRatio` is unsupported; use `resolution`.
- Later Wan 2.x models (for example `wan2.7-t2v`) use the tiered protocol and
  accept `ratio`, except image-to-video.
- Wan 3 and later (for example `wan3.0-video`), and unrecognized future IDs, use
  the all-in-one media protocol with `media`, resolution, aspect ratio and audio.

Video provider options: `negativePrompt`, `audioUrl`, `promptExtend`, `watermark`,
`audio`, `shotType` (`"single"` or `"multi"`), `referenceUrls`, `media`, `ratio`
(`adaptive`, `21:9`, `16:9`, `9:16`, `1:1`, `4:3`, `3:4`), `pollIntervalMs` (default
5 seconds) and `pollTimeoutMs` (default 10 minutes). Custom `fps` and more than
one video per call produce warnings. See [Generate video](../../core/generate-video/).

### HappyWan and resumable tasks

`happywan`, `happywan-prime` and `happywan-prime-us` use the Wan 3
protocol. Give each reference a media type, especially for signed URLs without
an extension. Images and audio accept inline data. Videos require URLs.
An explicit `media` array overrides automatic reference and frame mapping.

```swift
let editor = try provider.videoModel("happywan")
let job = try await AI.startVideo(model: editor, request: .init(
    prompt: "Change the sky to sunset",
    durationSeconds: -1,
    inputReferences: [
        ImageInputFile(url: "https://example.com/scene.mp4", mediaType: "video/mp4")
    ],
    providerOptions: ["alibaba": [
        "ratio": "adaptive", "referenceTaskType": "edit",
        "returnLastFrame": true, "outputFormat": "mov"
    ]]
))
let status = try await AI.getVideoStatus(model: editor, operation: job.operation)
if case .completed(let clip) = status {
    print(clip.urls, clip.providerMetadata["alibaba"]?["lastFrameUrl"] as Any)
}
```

Save `job.operation` and check it again while the status is pending. Each
status call makes one request. `referenceTaskType` accepts `auto`,
`reference`, `edit` or `extend`. Use `adaptive` for edits and extensions. An edit also
requires `durationSeconds: -1`. Text and image generation use `auto`.
`outputFormat` accepts `mp4` or
`mov`. MOV video has media type `video/quicktime`. Older protocols warn
and skip the task type, last-frame and format options. Wan 2.7 also skips
audio references.

## Rotating credentials

`AlibabaProviderSettings` accepts an `apiKeyProvider` async throwing closure that
is called before each authenticated request, so short-lived keys can refresh
without recreating the provider. A supplier error stops the request before it is
sent.
