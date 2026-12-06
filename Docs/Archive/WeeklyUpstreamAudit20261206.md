# Weekly upstream audit, 2026-12-06

Canonical source base `8cc76d688567b0fc73f7490d35741b06533e4d6b` on `main`. Canonical implementation `dc8154cc9d43964f83fbcb91c9378b3be992c0f9` passed hosted CI, modular publication, and public consumer verification.

The exact npm prefix returned 98 packages and npm search returned 79. The combined inventory contains 99 published packages and 4 repository placeholders.

The audit verified 114 release archives and 1809 matching tracked and initial-provider test snapshots. The outside-scope review verified 80 archives and 969 exact test snapshots.

[Structured evidence](WeeklyUpstreamAudit20261206.json) includes archive hashes, release refs, file dispositions and Swift tests.

## New provider and seeds

- `@ai-sdk/subquadratic@3.0.2` is published in Swift as Subquadratic 1.0.0 with native Chat Completions and System One Decision V4.
- Version-zero seeds with no portable implementation include `@ai-sdk/inception`, `@ai-sdk/spacexai`, `@ai-sdk/specification`, `@ai-sdk/tools`.

## Tracked npm packages

| Package | Prior | Latest | Changed test files | Disposition |
| --- | --- | --- | ---: | --- |
| `@ai-sdk/alibaba` | `2.0.95` | `2.0.99` | 6 | Send model-specific reasoning effort or token budgets, forward cache TTL and video content, and normalize supported video resolution tiers. |
| `@ai-sdk/amazon-bedrock` | `5.0.150` | `5.0.155` | 5 | Map Amazon Ergo Converse reasoning and sampling settings for US, global and ARN inference profiles. |
| `@ai-sdk/anthropic` | `4.0.111` | `4.0.115` | 1 | Replay provider tool calls, web search results and sources from resumed Messages content. Keep original raw events. |
| `@ai-sdk/anthropic-aws` | `2.0.104` | `2.0.108` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/assemblyai` | `3.0.88` | `3.0.92` | 2 | Add native realtime transcription, raw audio framing, finalized turns, options and usage. Escape provider warning values. |
| `@ai-sdk/azure` | `4.0.133` | `4.0.138` | 0 | Align the native request identity and keep the existing Azure MAI and OpenAI transcription routing under the stable Swift stream API. |
| `@ai-sdk/baseten` | `2.1.76` | `2.1.81` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/black-forest-labs` | `2.0.89` | `2.0.92` | 1 | Distinguish FLUX 3.1 Image and Klein, including dimensions, resolution presets, mode, seed and steps. |
| `@ai-sdk/bytedance` | `2.0.90` | `2.0.93` | 0 | Expose model capability descriptions and retain ByteDance’s own Swift request identity. |
| `@ai-sdk/cartesia` | `3.0.80` | `3.0.83` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/cerebras` | `3.0.97` | `3.0.101` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/cohere` | `4.0.88` | `4.0.91` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/deepgram` | `3.1.57` | `3.1.61` | 7 | Add Flux speech recognition and Aura and Flux streaming speech. Match repeated redaction and MIP opt-out on batch requests and escape warning values. |
| `@ai-sdk/deepinfra` | `3.0.97` | `3.0.102` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/deepseek` | `3.0.91` | `3.0.94` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/elevenlabs` | `3.0.90` | `3.0.93` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/fal` | `3.0.88` | `3.0.91` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/fireworks` | `3.0.100` | `3.0.104` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/fish-audio` | `3.0.63` | `3.0.66` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/gateway` | `4.0.157` | `4.0.163` | 3 | Add the server-executed Tako Contents tool with configuration, request serialization, input schema and output validation. |
| `@ai-sdk/gladia` | `3.0.86` | `3.0.89` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/gmicloud` | `3.0.68` | `3.0.73` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/google` | `4.0.128` | `4.0.133` | 8 | Add Gemini unary and Live transcription and streaming speech translation. Preserve Interactions system and tool updates, keep exact server tool IDs, and use the published tool-mixing capabilities. |
| `@ai-sdk/google-vertex` | `5.0.149` | `5.0.155` | 2 | Add multimodal embedding input, automatic per-value option slicing and per-modality usage. Reuse the Gemini Live transcription transport state machine. |
| `@ai-sdk/groq` | `4.0.88` | `4.0.91` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/heygen` | `3.0.29` | `3.0.32` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/huggingface` | `2.0.97` | `2.0.102` | 0 | Expose model capability descriptions and retain Hugging Face’s own Swift request identity. |
| `@ai-sdk/hume` | `3.0.85` | `3.0.88` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/klingai` | `4.0.89` | `4.0.92` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/liquid` | `3.0.3` | `3.0.6` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/lmnt` | `3.0.36` | `3.0.36` | 0 | The recorded npm baseline matches the current npm release. |
| `@ai-sdk/luma` | `3.0.88` | `3.0.91` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/mcp` | `2.0.106` | `2.0.110` | 3 | Forward error results with their error text or error JSON shape and preserve ordinary domain objects. |
| `@ai-sdk/minimax` | `3.0.88` | `3.0.92` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/mistral` | `4.0.91` | `4.0.95` | 3 | Send text, images and PDF content in Chat Completions tool results and preserve serialized content in Conversations. Preserve advertised model availability. |
| `@ai-sdk/moonshotai` | `3.0.97` | `3.0.100` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/open-responses` | `2.0.91` | `2.0.94` | 1 | Review declaration and dependency changes and align the native request identity. |
| `@ai-sdk/openai` | `4.0.125` | `4.0.130` | 4 | Add PCM streaming speech translation through the Realtime translations endpoint and expose model endpoint descriptions. |
| `@ai-sdk/openai-compatible` | `3.0.96` | `3.0.100` | 2 | Expose cache-write counts and exclude cache reads and writes from uncached input usage. |
| `@ai-sdk/parallel` | `3.0.13` | `3.0.16` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/perplexity` | `5.0.39` | `5.0.42` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/prodia` | `2.0.88` | `2.0.91` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/provider` | `4.0.39` | `4.0.40` | 0 | Map the stable upstream transcription types to the existing Swift protocol and stable core entry point. |
| `@ai-sdk/provider-utils` | `5.0.85` | `5.0.88` | 3 | Review binary WebSocket routing, model capability lookup and transcription envelope contracts against native Data transport and catalog decoding. |
| `@ai-sdk/quiverai` | `2.0.87` | `2.0.90` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/react` | `4.0.189` | `4.0.196` | 0 | Review the React-only useObject control flow and verify the existing SwiftUI edit and regenerate ordering through native queue tests. |
| `@ai-sdk/replicate` | `3.0.88` | `3.0.91` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/revai` | `3.0.85` | `3.0.88` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/scaledown` | `3.0.5` | `3.0.8` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/subquadratic` | `initial` | `3.0.2` | 0 | Port initial Chat Completions and native System One Decision V4 with release fixtures, factory and catalog entries. |
| `@ai-sdk/tencent` | `3.0.7` | `3.0.11` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/togetherai` | `3.0.98` | `3.0.103` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/topaz` | `3.0.32` | `3.0.35` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/typesafe-ai` | `3.0.44` | `3.0.47` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/vercel` | `3.0.30` | `3.0.30` | 0 | The recorded npm baseline matches the current npm release. |
| `@ai-sdk/voyage` | `2.0.87` | `2.0.90` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `@ai-sdk/xai` | `5.0.52` | `5.0.57` | 2 | Support URL image responses, xAI Files storage, per-image file metadata and warnings for unsupported batch storage or URL requests. |
| `@ai-sdk/zai` | `3.0.59` | `3.0.64` | 0 | Expose the published model capability lookup and align the native npm request identity. |
| `ai` | `7.0.184` | `7.1.1` | 18 | Expose the stable streaming transcription selector and streaming speech translation, preserve provider errors on empty results, add agent settings, preserve chat state on invalid regeneration and honor provider or callback-directed stream retry timing, and finalize realtime shutdown after transport closure. |

## Swift release candidates

| Package | Published baseline | Candidate | Bump |
| --- | --- | --- | --- |
| `swift-ai-alibaba` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-amazon-bedrock` | 1.4.0 | 1.5.0 | minor |
| `swift-ai-anthropic` | 1.6.0 | 1.7.0 | minor |
| `swift-ai-anthropic-aws` | 1.4.0 | 1.5.0 | minor |
| `swift-ai-assemblyai` | 1.3.1 | 1.4.0 | minor |
| `swift-ai-azure` | 1.5.0 | 1.5.1 | patch |
| `swift-ai-baseten` | 1.3.0 | 1.4.0 | minor |
| `swift-ai-black-forest-labs` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-bytedance` | 1.1.0 | 1.2.0 | minor |
| `swift-ai-cartesia` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-cerebras` | 1.4.1 | 1.5.0 | minor |
| `swift-ai-cohere` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-core` | 1.8.0 | 1.9.0 | minor |
| `swift-ai-deepgram` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-deepinfra` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-deepseek` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-elevenlabs` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-fal` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-fireworks` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-fish-audio` | 1.1.4 | 1.2.0 | minor |
| `swift-ai-gateway` | 1.6.0 | 1.7.0 | minor |
| `swift-ai-gladia` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-gmicloud` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-google` | 1.6.0 | 1.7.0 | minor |
| `swift-ai-google-vertex` | 1.5.0 | 1.6.0 | minor |
| `swift-ai-groq` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-heygen` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-huggingface` | 1.2.0 | 1.3.0 | minor |
| `swift-ai-hume` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-klingai` | 1.1.5 | 1.2.0 | minor |
| `swift-ai-liquid` | 1.0.1 | 1.1.0 | minor |
| `swift-ai-luma` | 1.1.5 | 1.2.0 | minor |
| `swift-ai-mcp` | 1.5.0 | 1.5.1 | patch |
| `swift-ai-minimax` | 1.4.2 | 1.5.0 | minor |
| `swift-ai-mistral` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-moonshotai` | 1.3.1 | 1.4.0 | minor |
| `swift-ai-open-responses` | 1.1.4 | 1.2.0 | minor |
| `swift-ai-openai` | 1.6.0 | 1.7.0 | minor |
| `swift-ai-openai-compatible` | 1.4.2 | 1.4.3 | patch |
| `swift-ai-parallel` | 1.0.2 | 1.1.0 | minor |
| `swift-ai-perplexity` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-prodia` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-quiverai` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-replicate` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-revai` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-scaledown` | 1.1.1 | 1.2.0 | minor |
| `swift-ai-subquadratic` | initial | 1.0.0 | initial |
| `swift-ai-tencent` | 1.0.2 | 1.1.0 | minor |
| `swift-ai-togetherai` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-topaz` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-typesafe-ai` | 1.3.2 | 1.4.0 | minor |
| `swift-ai-ui` | 1.3.1 | 1.3.2 | patch |
| `swift-ai-voyage` | 1.2.2 | 1.3.0 | minor |
| `swift-ai-xai` | 1.5.0 | 1.6.0 | minor |
| `swift-ai-zai` | 1.2.2 | 1.3.0 | minor |

## Acceptance

- Full-local-10 passed 5,777 Swift tests across all 57 standalone roots and the compatibility suite (4,013 owning and 1,764 compatibility).
- The strict version check passed all 59 tracked or initial npm baselines. Generation, core and provider isolation, version resolution, the affected closure, and all 55 tooling tests passed.
- Astro reported zero errors and warnings and built 109 pages.
- Distribution-preview-6 reproduced all 57 exports and passed all 287 checks. It covered 57 standalone test suites, 57 minimum-version and 57 latest-version consumers, one mixed-version consumer, and one compatibility umbrella consumer.
- The QuiverAI failure in distribution-preview-5 selected OpenAI Compatible 1.1.0 on Core 1.9.0. The corrected minimum graph uses Open Responses 1.2.0, OpenAI 1.5.0, and OpenAI Compatible 1.4.0. The full rerun tested that graph.
- Canonical Swift 6.3.3 CI run 47611139457 passed on dc8154cc9d43964f83fbcb91c9378b3be992c0f9. The M3 test job passed 5,777 Swift tests, the iOS compile and the example builds. The source Pages deployment succeeded.
- Two production exports matched across 55 release units and 1,797 files. The publisher and independent checks verified 55 public annotated tags, Release targets, provenance hashes and standalone Swift CI runs.
- All 64 current public-tag consumers and 57 exact minimum-version consumers passed. The release set and its consumer evidence are recorded in Releases/sets/weekly-upstream-20261206.json and PublicConsumerVerification20261206.json.
- The SwiftAISDK 3.9.0 manifest passed 57 exact published dependency minima. Exact umbrella CI run 47618187075 passed on 7a44f33ddfa9f0efe0050ba723ca78076ba1a6c3 with Swift 6.3.3, 5,777 Swift tests, the iOS compile, and the example builds.
- The annotated SwiftAISDK 3.9.0 tag peels to the verified umbrella commit. GitHub Release 470964344 targets that commit. All 85 earlier root tag references were preserved.
- The ordinary 3.9.0 client, the preserved 2.8.1 client, and the exact 57-package public minimum client executed their offline checks. The published umbrella tag passed 1,764 Swift compatibility tests.
- GitHub Pages deployment 8322280710 passed on documentation commit 80688414e7f982ac88e7ff53641966e28b34e1a9. Live Zen readback confirmed the 3.9.0 install requirement, Subquadratic 1.0.0, streaming transcription and OpenAI speech translation. [GitHub Actions](https://github.com/SwiftAISDK/SwiftAISDK/actions/runs/47620828319)

Published ref and CI evidence is in [the release verification](ReleaseVerification20261206.json). See [the public consumer report](PublicConsumerVerification20261206.json) for the resolved versions and commits. The [umbrella consumer report](UmbrellaConsumerVerification20261206.json) records the exact published tag and dependency checks.

Paid live tests were skipped.
