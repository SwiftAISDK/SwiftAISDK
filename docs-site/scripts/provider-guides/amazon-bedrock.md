## Quick start

```swift
import SwiftAISDK

let provider = try AIProviders.amazonBedrock(settings: AmazonBedrockProviderSettings(
    region: "us-east-1"
))
let model = try provider.languageModel("us.anthropic.claude-sonnet-5-5")
let result = try await model.generateText("Explain the Bedrock Converse API in one sentence.")
print(result.text)
```

`AIProviders.amazonBedrock()` with no arguments reads the region and credentials
from the environment. With modular packages, `import SwiftAI` and
`import SwiftAIAmazonBedrock`, then call
`AIProviders.amazonBedrock(configuration: AmazonBedrockProviderSettings(...))`;
the native factory requires the configuration argument.

Language models use the Bedrock Converse API. For Claude through the Anthropic
Messages format use [Amazon Bedrock (Anthropic models)](../amazon-bedrock-anthropic/);
for OpenAI-compatible Chat and Responses endpoints use
[Amazon Bedrock Mantle](../bedrock-mantle/). All three share
`AmazonBedrockProviderSettings` and the authentication rules below.

## Authentication

Credentials are resolved in this order; the first match wins:

1. `apiKeyProvider`: an async throwing closure called before every request,
   returning a Bedrock API key used as a bearer token. The value is trimmed and must
   be non-empty; a failure stops the request and does not fall back to SigV4.
2. `apiKey`, or `AWS_BEARER_TOKEN_BEDROCK`: a static bearer token.
3. `credentialProvider`: an async closure returning `AmazonBedrockCredentials`,
   used for SigV4 signing on every request.
4. `accessKeyID` and `secretAccessKey`, or `AWS_ACCESS_KEY_ID` and
   `AWS_SECRET_ACCESS_KEY`, with an optional `sessionToken` or `AWS_SESSION_TOKEN`.

If `AWS_BEARER_TOKEN_BEDROCK` is set in the environment, it takes precedence over a
`credentialProvider`. The provider does not run the AWS SDK credential chain
(profiles, SSO, instance metadata); load those credentials yourself and return them
from `credentialProvider`:

```swift
let provider = try AIProviders.amazonBedrock(settings: AmazonBedrockProviderSettings(
    region: "eu-central-1",
    credentialProvider: {
        // Your own credential source, for example an STS AssumeRole call.
        let credentials = try await loadTemporaryAWSCredentials()
        return AmazonBedrockCredentials(
            accessKeyID: credentials.accessKeyID,
            secretAccessKey: credentials.secretAccessKey,
            sessionToken: credentials.sessionToken
        )
    }
))
```

With `accessKeyID` and `secretAccessKey` both set in settings, this provider does
not read `AWS_SESSION_TOKEN`; pass `sessionToken` explicitly for temporary keys.
Header values with non-ASCII characters are sent but excluded from the signature.

### Region and endpoints

The region comes from `region`, then `AWS_REGION`, then `AWS_DEFAULT_REGION`, and
defaults to `us-east-1`. Endpoints use the partition's DNS suffix (for example
`amazonaws.com.cn` for `cn-` regions). Override them with `baseURL`, or with
`AWS_ENDPOINT_URL_BEDROCK_RUNTIME` (Converse, embeddings, images),
`AWS_ENDPOINT_URL_BEDROCK_AGENT_RUNTIME` (reranking) or `AWS_ENDPOINT_URL` (both).

## Provider options

Pass Converse options under `providerOptions["amazonBedrock"]`; the key `"bedrock"`
is also accepted and is ignored when `"amazonBedrock"` is present. Keys other than
the options below (for example `guardrailConfig`) are passed through to the
Converse request body unchanged.

```swift
let result = try await model.generateText(
    "Draft a short product description.",
    options: LanguageGenerationOptions(
        providerOptions: [
            "amazonBedrock": [
                "reasoningConfig": ["type": "enabled", "budgetTokens": 2_048],
                "guardrailConfig": [
                    "guardrailIdentifier": "my-guardrail",
                    "guardrailVersion": "1",
                ],
                "serviceTier": "priority",
            ],
        ]
    )
)
```

- `reasoningConfig`: `type` (`"enabled"`, `"adaptive"`, `"disabled"`),
  `budgetTokens`, `maxReasoningEffort`.
- `guardrailConfig`, `requestMetadata` (string values only), `serviceTier`
  (a string is sent as `["type": value]`).
- `additionalModelRequestFields`: model-specific fields passed through to Converse.
- `anthropicBeta`: Anthropic beta flags, sent as `additionalModelRequestFields.anthropic_beta`
  together with the betas required by Anthropic provider tools.
- `citations`: `["enabled": true]` turns on citations for all documents in the
  prompt; the same value in a document part's `amazonBedrock` provider metadata
  enables them for that document only.
- `structuredOutputMode`: `"auto"` (default), `"outputFormat"` or `"jsonTool"` for
  Claude models.

`frequencyPenalty`, `presencePenalty` and `seed` are not supported by Converse and
produce warnings. `temperature` is clamped to the 0–1 range.

### Reasoning

Claude Opus and Sonnet 5.6 use adaptive thinking with `drop_block` prefix
recovery. Converse adds the thinking binding beta to the supplied beta list.
For strict tools, streaming waits for the final stop reason before delivering
calls. A `schema_enforcement_failed` stop produces an error finish reason.

Cited `text/plain` documents use a UTF-8 text source, including tool results.
Without citations, Converse sends the document as bytes.

Portable `reasoning` is translated per model family:

- Claude models with adaptive thinking get `adaptive` thinking with a
  `maxReasoningEffort`; older Claude models get an `enabled` budget. `"none"`
  disables thinking, or selects the lowest supported mode with a warning on
  models that cannot disable it. Effort above `high` is lowered where unsupported.
- OpenAI models on Bedrock and Amazon Nova 2 Lite receive `maxReasoningEffort`;
  GPT-OSS and Nova accept only `low`, `medium` and `high`; other levels map to the
  closest supported level with a warning.
- Amazon Ergo Converse models accept `low`, `medium`, `high`, `xhigh` and
  `max` in `reasoning.effort`. The SDK maps `none` and `minimal` to `low`
  and warns. Temperature, topP and stop sequences produce warnings and are
  omitted on Ergo. This applies to model IDs and inference profile ARNs.
- Other models ignore portable reasoning with a warning; use `reasoningConfig`.

Explicit `reasoningConfig` values take precedence over the portable setting.

### Structured output

Recognized Claude generations that support it receive native JSON Schema output
and strict tool definitions. Unknown Claude IDs use JSON instructions in automatic
mode, and models that reject native output (such as Claude Sonnet 4.6 and Haiku
4.5) use a JSON response tool. Your own tools are kept alongside the JSON tool.

### Prompt caching and guarded content

Add a cache point after a message or content part through its provider metadata:
`["amazonBedrock": ["cachePoint": ["type": "default"]]]`. Text parts can be sent as
guardrail-evaluated content with `["amazonBedrock": ["guardContent": true]]`, and
optional `guardContentQualifiers` (`grounding_source`, `query`, `guard_content`).

### Inputs

Prompts can include images (including case-sensitive `s3://` sources), documents
and video from inline data or S3. Document names are sanitized and made unique
within a request.

### Model settings

Pass `AmazonBedrockChatModelSettings(modelFamily: .anthropic)` to
`languageModel(_:settings:)` when you use an application inference profile ARN
whose model family cannot be inferred from the ID. ARN model IDs are
percent-encoded in request paths.

## Embeddings

```swift
let embedder = try provider.embeddingModel("amazon.titan-embed-text-v2:0")
let embedding = try await embedder.embed("Hello", dimensions: 512)
```

The family is inferred from the model ID (Titan, Cohere or Nova); pass
`AmazonBedrockEmbeddingModelSettings(modelFamily:)` for ARN IDs. Options under
`providerOptions["amazonBedrock"]`:

- Titan: `dimensions` (256, 512, 1024), `normalize`. One value per call.
- Cohere: `inputType` (default `search_query`), `truncate`, `outputDimension`
  (256, 512, 1024, 1536). Up to 96 values per call.
- Nova: `embeddingPurpose` (default `GENERIC_INDEX`), `embeddingDimension`
  (256, 384, 1024 or 3072; default 1024), `truncate` (default `END`). One value per call.

The shared `dimensions` argument is used when the family-specific option is absent.

## Image generation

```swift
let images = try provider.imageModel("amazon.nova-canvas-v1:0")
let result = try await images.generateImage("A lighthouse at dusk", size: "1024x1024")
```

Use `size` rather than `aspectRatio`. Options: `quality`, `cfgScale`, `seed`,
`negativeText`, `style`. With input images, `taskType` selects `IMAGE_VARIATION`
(default), `INPAINTING` (default when a mask or `maskPrompt` is given),
`OUTPAINTING` (with `outPaintingMode`) or `BACKGROUND_REMOVAL`;
`similarityStrength` tunes variations.

## Reranking

```swift
let reranker = try provider.rerankingModel("cohere.rerank-v3-5:0")
let ranked = try await reranker.rerank(
    query: "How do I rotate credentials?",
    documents: ["Use apiKeyProvider.", "Bedrock supports guardrails."],
    topK: 1
)
```

Reranking calls the Bedrock Agent Runtime `/rerank` endpoint. `topK` maps to
`numberOfResults`; `additionalModelRequestFields` and `nextToken` are accepted as
provider options.
