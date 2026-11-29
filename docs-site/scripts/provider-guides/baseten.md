## Quick start

```swift
import SwiftAISDK

let provider = try AIProviders.baseten()
let model = try provider.languageModel("deepseek-ai/DeepSeek-V3-0324")
let result = try await model.generateText("Explain Baseten Model APIs in one sentence.")
print(result.text)
```

With modular packages, `import SwiftAI` and `import SwiftAIBaseten`, then call
`AIProviders.baseten(configuration: BasetenProviderSettings(...))`; the native
factory requires the configuration argument.

Without a `modelURL`, chat requests go to the Baseten Model APIs at
`https://inference.baseten.co/v1`. Responses include streamed usage, and JSON
Schema structured output is sent natively. `chatModel(...)` is an alias for
`languageModel(...)`.

## Dedicated deployments

Set `modelURL` to call your own deployment instead of Model APIs:

```swift
let provider = try AIProviders.baseten(settings: ProviderSettings(
    modelURL: "https://model-abc.api.baseten.co/environments/production/sync/v1"
))
let model = try provider.languageModel()
```

- Chat requires a `/sync/v1` URL. `/predict` URLs are rejected.
- `languageModel()` and `chatModel()` without an ID use the deployment's default
  model.

## Embeddings

Embeddings are only available for dedicated deployments and require a `/sync` or
`/sync/v1` `modelURL` (`/v1` is appended to `/sync`):

```swift
let provider = try AIProviders.baseten(settings: ProviderSettings(
    modelURL: "https://model-abc.api.baseten.co/environments/production/sync"
))
let embedder = try provider.embeddingModel()
let result = try await embedder.embedMany(["first", "second"])
```

Each request carries at most 128 values: `embedMany` splits larger inputs, and a
direct `embed` call with more than 128 values throws
`AITooManyEmbeddingValuesForCallError`. Calling `embeddingModel` without a
suitable `modelURL` throws `AIError.invalidArgument`.

## System One decisions

Create a Decision V4 model with `decisionModel(...)` and pass it to
[`AI.experimentalDecide`](../../core/decide/).
Decision requests always use the Model APIs `/systemone` endpoint. Set
`baseURL` to change the API prefix. The provider uses `modelURL` for chat and
embeddings on dedicated deployments.

```swift
import SwiftAISDK

let provider = try AIProviders.baseten(configuration: BasetenProviderSettings())
let model = provider.decisionModel("decision-models/baseten-bison-latest")
let result = try await AI.experimentalDecide(
    model: model,
    state: "I was charged twice for my subscription. Please refund the duplicate.",
    questions: [
        "team": .choice(instructions: "Which team should handle this?",
                        criteria: ["billing": "Charges and refunds", "engineering": "Bugs and outages"]),
        "refund": .boolean(instructions: "Is the customer asking for a refund?"),
        "urgency": .score(instructions: "How urgent is the ticket?",
                          criteria: ["Can wait", "Handle today", "Blocking revenue"])
    ]
)

if case let .boolean(probability)? = result.answers["refund"] {
    print(probability)
}
```

Choice returns the selected label and a probability distribution. Score returns
a fractional position on the zero-based scale and its probability distribution.
Boolean returns the probability of true. When you pass Boolean criteria, the
provider fills any missing outcome with `null` to use Baseten's default.
`providerMetadata["baseten"]` holds Choice and Score confidence and the Score
legends by question ID. Reported input tokens include image tokens.

Use `.parts(...)` with ordered text, JSON and JPEG, PNG or WebP evidence.
When the state includes an image, the adapter sends a single user message and
renders JSON parts as text. Otherwise a single text, JSON object or JSON array
is sent as-is and multiple parts are joined with newlines. For a file URL,
`AI.experimentalDecide` downloads the image before encoding it inline. A
direct `doDecide` call forwards the URL for Baseten to fetch.

Each request supports up to 16 images and 512 options. Choice questions accept
1–255 options and Score questions accept 1–10 levels. Each Boolean question
counts as two options. Box questions, audio, video and provider-native file
references are unsupported. The adapter omits `maxOutputTokens`, `reasoning`
and `providerOptions["baseten"]` and returns warnings when they are supplied.

The published IDs include `decision-models/baseten-groundhog-latest`,
`decision-models/baseten-mammoth-27b-latest`,
`decision-models/baseten-elephant-9b-latest` and
`decision-models/baseten-joey-2b-latest`. The factory also accepts custom IDs.

## Provider options

Options under `providerOptions["baseten"]` (or `providerOptions["openaiCompatible"]`)
follow the [OpenAI-compatible](../openai-compatible/) chat options, for example
`reasoningEffort`. Portable `reasoning` is mapped to `reasoning_effort`.

For the Model APIs model `deepseek-ai/DeepSeek-V4-Pro-0813`, JSON output combined
with reasoning (the default) is not constrained by the server: the adapter omits
`response_format`, injects JSON instructions into a system message and returns a
compatibility warning. Set `reasoning` to `"none"` to keep native JSON mode.

## Rotating credentials

`BasetenProviderSettings` accepts an `apiKeyProvider` async throwing closure that
is called before each authenticated request. A supplier error stops the request
before it is sent.
