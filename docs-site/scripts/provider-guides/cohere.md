## Quick start

```swift
import SwiftAISDK

let provider = try AIProviders.cohere()
let model = try provider.languageModel("command-a-03-2025")
let result = try await model.generateText("Write a one-line product tagline.")
print(result.text)
```

With modular packages, `import SwiftAI` and `import SwiftAICohere`, then call
`AIProviders.cohere(configuration: CohereProviderSettings(...))`; the native
factory requires the configuration argument.

Requests use Cohere's v2 API at `https://api.cohere.com/v2` (`/chat`, `/embed`,
`/rerank` and `/audio/transcriptions`). `chatModel(...)` is an alias for `languageModel(...)`.

## Reasoning

```swift
let reasoner = try provider.languageModel("command-a-reasoning-08-2025")
let result = try await reasoner.generateText(
    "Plan a database migration.",
    options: LanguageGenerationOptions(
        providerOptions: ["cohere": ["thinking": ["type": "enabled", "tokenBudget": 2_000]]]
    )
)
print(result.reasoning)
```

`providerOptions["cohere"]["thinking"]` accepts `type` (`"enabled"` or
`"disabled"`) and `tokenBudget`, and takes precedence over portable `reasoning`.
Portable `reasoning` maps to a token budget out of 32,768 tokens; `"none"`
disables thinking. If a level cannot be mapped to a budget, thinking is enabled
without one and an unsupported-reasoning warning is returned.

## Documents and citations

Non-image file parts are sent as Cohere documents, decoded from `Data` as UTF-8,
with the file name as the title; the media type is not sent and document order is
preserved. Images are sent inline as data URLs (a partial `image` or `image/*`
type is resolved from the bytes), with an optional
`providerMetadata: ["cohere": ["detail": "low" | "high" | "auto"]]` on the image
part. File URLs must be downloaded first.

Responses include document citations as sources in generated and streamed
results. Citations that refer only to tool output stay in the raw response.

Chat options also include `safetyMode`, `citationOptions.mode`, `strictTools`,
`logprobs` and `priority`. Use `cohereModelCapabilities(_:)` to check support for
a model. Usage separates reasoning from output text tokens and reports cached
input tokens. Read `providerMetadata["cohere"]` for `billedUnits` and requested
token log probabilities. For streaming calls, inspect the finish metadata.
Cohere can bill fewer units than the total number of tokens in the request.

## Embeddings

```swift
let embedder = try provider.embeddingModel("embed-v4.0")
let result = try await embedder.embedMany(
    ["first document", "second document"],
    providerOptions: ["cohere": ["inputType": "search_document", "outputDimension": 1024]]
)
```

- `inputType`: `search_document`, `search_query` (default), `classification`,
  `clustering` or `image`.
- `embeddingType`: `float` (default), `int8`, `uint8`, `binary` or `ubinary`.
  Binary types return packed bytes as numbers.
- `outputDimension`: 256, 512, 768, 1024, 1536 or 2048; overrides the shared
  `dimensions` argument.
- `truncate`: `NONE`, `START` or `END`.

For mixed inputs, set `providerOptions["cohere"]["content"]` to one entry per
value. Each entry is an array of `text` or `image_url` parts or null for a
text-only value. Place a data URL in `image_url.url`. An empty input string
lets you send just the image. Automatic batching slices content alongside
values. Total usage includes image tokens when reported.

Up to 96 values are sent per request. See [Embeddings](../../core/embeddings/).

## Reranking

```swift
let reranker = try provider.rerankingModel("rerank-v3.5")
let ranked = try await reranker.rerank(
    query: "Which document explains provider options?",
    documents: ["Provider options carry provider-specific settings.", "Swift is a language."],
    topK: 1
)
```

`topK` is sent as `top_n`. Options: `maxTokensPerDoc` and `priority`. Object
documents are converted to JSON strings with a compatibility warning. See
[Rerank](../../core/rerank/).

For Rerank 5 models, set `providerOptions["cohere"]["relevantSpans"]` to
an empty object for defaults, or pass `threshold` and `maxSpans`. The
`relevantSpans` metadata follows ranking order and preserves document indices.

## Transcribe audio

```swift
import Foundation
import SwiftAISDK

let cohere = try AIProviders.cohere()
let model = try cohere.transcriptionModel("cohere-transcribe-2.0")
let audio = try Data(contentsOf: URL(fileURLWithPath: "recording.wav"))
let transcription = try await model.transcribe(AudioTranscriptionRequest(
    audio: audio,
    providerOptions: ["cohere": ["transcriptMode": "clean"]],
    timestampGranularities: [.word]
))
print(transcription.text, transcription.words?.count ?? 0)
```

Transcribe 2 and Nano default to automatic language detection. Only an
explicit language code returned by the API appears in the result. Older
models require a language code and do not return word timings. Word timestamps
appear in `words`. Segment timestamps produce a warning and `segments` stays
empty. Set `temperature` between 0 and 1 and select `verbatim` or `clean`
under `providerOptions["cohere"]`. Clean transcripts require Transcribe 2.

## Rotating credentials

`CohereProviderSettings` accepts an `apiKeyProvider` async throwing closure that
is called before each authenticated request. A supplier error stops the request
before it is sent.
