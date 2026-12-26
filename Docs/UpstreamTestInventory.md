# Upstream Test Inventory

Generated inventory of test/spec files from the upstream Vercel AI SDK monorepo.
Use it as a review checklist before porting behavior into SwiftAISDK; do not copy tests mechanically when the Swift public surface differs.

## Snapshot

- Generated at: 2026-12-26T05:03:19.985Z
- Upstream ref: `f4c3032cce263d949347549d5e4d0404d63e91c5`
- Upstream commit: [`f4c3032cce26`](https://github.com/vercel/ai/tree/f4c3032cce263d949347549d5e4d0404d63e91c5)
- Commit line: `f4c3032cce263d949347549d5e4d0404d63e91c5 2026-12-23T22:05:41Z Version Packages (#26737)`
- Total upstream test/spec files: 1372
- Package/example groups with tests: 95
- Groups tracked by SwiftAISDK ledger/core snapshot: 59
- Groups not tracked locally: 36

## Maintenance Plan

1. Refresh this inventory during the weekly upstream check after version discovery.
2. For each package being ported, inspect every upstream test file listed under that package before editing Swift code.
3. Translate behavior assertions into idiomatic Swift tests, preserving local API differences and existing transport/test helpers.
4. Record intentionally skipped upstream tests in the package sync report when they cover JS-only runtime, framework UI hooks, codemods, or product surfaces SwiftAISDK does not expose.
5. Keep the inventory commit SHA in reports so future diffs can distinguish test drift from implementation drift.

## Tracked Package Matrix

| Package group | Upstream package | Baseline | Kind | Upstream tests | Local evidence |
| --- | --- | --- | --- | ---: | --- |
| `ai` | `ai` | `7.1.5` | core | 214 | Packages/swift-ai-core/Porting/upstream-tests-ai.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `alibaba` | `@ai-sdk/alibaba` | `2.0.104` | provider | 12 | Packages/swift-ai-alibaba/Porting/upstream-tests.json and Tests/SwiftAISDKTests/MediaOperationCompatibilityTests.swift |
| `amazon-bedrock` | `@ai-sdk/amazon-bedrock` | `5.0.161` | provider | 28 | AIProviders.amazonBedrock, AIProviders.amazonBedrockAnthropic, AIProviders.bedrockMantle, AmazonBedrockModels.swift, AmazonBedrockTests.swift, AnthropicBedrockUpstream202609Tests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `anthropic` | `@ai-sdk/anthropic` | `4.0.120` | provider | 29 | Packages/swift-ai-anthropic/Porting/upstream-tests.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `anthropic-aws` | `@ai-sdk/anthropic-aws` | `2.0.113` | provider | 3 | Packages/swift-ai-anthropic-aws/Porting/upstream-tests.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `assemblyai` | `@ai-sdk/assemblyai` | `3.0.96` | provider | 4 | AIProviders.assemblyAI, AssemblyAITranscriptionModel, AssemblyAIProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `azure` | `@ai-sdk/azure` | `4.0.142` | provider | 8 | AIProviders.azure, AzureOpenAIProvider, AzureOpenAITools, AlibabaProdiaAzureQuiverTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `baseten` | `@ai-sdk/baseten` | `2.1.86` | provider | 4 | AIProviders.baseten, OpenAICompatibleProvider, BasetenProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `black-forest-labs` | `@ai-sdk/black-forest-labs` | `2.0.96` | provider | 4 | Packages/swift-ai-black-forest-labs/Porting/upstream-tests.json and Tests/SwiftAISDKTests/MediaOperationCompatibilityTests.swift |
| `bytedance` | `@ai-sdk/bytedance` | `2.0.97` | provider | 4 | AIProviders.byteDance, ByteDanceVideoModel, AsyncVideoModel, ByteDanceProviderTests.swift, ByteDanceAsyncVideoUpstreamParityTests.swift, MediaStatusRedirectUpstreamTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `cartesia` | `@ai-sdk/cartesia` | `3.0.87` | provider | 5 | AIProviders.cartesia, CartesiaProvider, CartesiaSpeechModel, CartesiaTranscriptionModel, CartesiaStreamingTranscriptionModel, Cartesia*Tests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `cerebras` | `@ai-sdk/cerebras` | `3.0.106` | provider | 2 | AIProviders.cerebras, CerebrasLanguageModel, CerebrasProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `cohere` | `@ai-sdk/cohere` | `4.0.97` | provider | 10 | CohereTranscriptionTests.swift, CohereDecemberUpstreamTests.swift and existing package suites. See Packages/swift-ai-cohere/Porting/upstream-tests.json. |
| `deepgram` | `@ai-sdk/deepgram` | `3.1.66` | provider | 9 | Packages/swift-ai-deepgram/Porting/upstream-tests.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `deepinfra` | `@ai-sdk/deepinfra` | `3.0.107` | provider | 3 | AIProviders.deepInfra, OpenAICompatibleProvider, DeepInfraProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `deepseek` | `@ai-sdk/deepseek` | `3.0.98` | provider | 11 | AIProviders.deepSeek, DeepSeekLanguageModel, DeepSeekFileClient, DeepSeekProviderTests.swift, DeepSeekVisionAndFilesUpstreamParityTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `elevenlabs` | `@ai-sdk/elevenlabs` | `3.0.97` | provider | 7 | AIProviders.elevenLabs, ElevenLabsSpeechModel, ElevenLabsTranscriptionModel, ElevenLabsProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `fal` | `@ai-sdk/fal` | `3.0.95` | provider | 7 | AIProviders.fal, FalMediaProviderTests.swift, FalProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `fireworks` | `@ai-sdk/fireworks` | `3.0.109` | provider | 3 | AIProviders.fireworks, FireworksProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `fish-audio` | `@ai-sdk/fish-audio` | `3.0.70` | provider | 5 | AIProviders.fishAudio, FishAudioProvider, FishAudioSpeechModel, FishAudioTranscriptionModel, FishAudio*Tests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `gateway` | `@ai-sdk/gateway` | `4.0.167` | provider | 40 | Packages/swift-ai-gateway/Porting/upstream-tests.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `gladia` | `@ai-sdk/gladia` | `3.0.93` | provider | 4 | AIProviders.gladia, GladiaTranscriptionModel, GladiaProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `gmicloud` | `@ai-sdk/gmicloud` | `3.0.78` | provider | 3 | AIProviders.gmiCloud, GMICloudProvider, OpenAICompatibleChatModel, GMICloudProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `google` | `@ai-sdk/google` | `4.0.139` | provider | 43 | Packages/swift-ai-google/Porting/upstream-tests.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `google-vertex` | `@ai-sdk/google-vertex` | `5.0.161` | provider | 28 | Packages/swift-ai-google-vertex/Porting/upstream-tests.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `groq` | `@ai-sdk/groq` | `4.0.95` | provider | 8 | AIProviders.groq, GroqLanguageModel, GroqTranscriptionModel, GroqProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `heygen` | `@ai-sdk/heygen` | `3.0.36` | provider | 4 | AIProviders.heyGen, HeyGenVideoModel, HeyGenVideoModelOptions, HeyGenVideoAsset, HeyGen*Tests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `huggingface` | `@ai-sdk/huggingface` | `2.0.107` | provider | 3 | AIProviders.huggingFace, HuggingFaceProvider, HuggingFaceResponsesLanguageModel, HuggingFaceProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `hume` | `@ai-sdk/hume` | `3.0.92` | provider | 3 | AIProviders.hume, HumeSpeechModel, HumeProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `inworld` | `@ai-sdk/inworld` | `3.0.1` | provider | 5 | Packages/swift-ai-inworld/Porting/upstream-tests.json |
| `klingai` | `@ai-sdk/klingai` | `4.0.96` | provider | 6 | KlingAIV4Tests.swift, KlingAIProviderTests.swift and Packages/swift-ai-klingai/Porting/upstream-tests.json |
| `liquid` | `@ai-sdk/liquid` | `3.0.10` | provider | 3 | Packages/swift-ai-liquid/Porting/map.json; Packages/swift-ai-liquid/Porting/upstream-tests.json; Liquid*UpstreamTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `lmnt` | `@ai-sdk/lmnt` | `3.0.36` | provider | 0 | AIProviders.lmnt, LMNTSpeechModel, LMNTProviderTests.swift |
| `luma` | `@ai-sdk/luma` | `3.0.95` | provider | 3 | AIProviders.luma, LumaImageModel, LumaProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `mcp` | `@ai-sdk/mcp` | `2.0.115` | provider | 23 | Packages/swift-ai-mcp/Porting/upstream-tests.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `meta` | `@ai-sdk/meta` | `3.0.10` | provider | 7 | Packages/swift-ai-meta/Porting/upstream-tests.json |
| `minimax` | `@ai-sdk/minimax` | `3.0.97` | provider | 5 | AIProviders.miniMax, MiniMaxProvider, AnthropicLanguageModel, MiniMaxVideoModel, MiniMaxProviderTests.swift, MediaStatusRedirectUpstreamTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `mistral` | `@ai-sdk/mistral` | `4.0.99` | provider | 16 | AIProviders.mistral, MistralLanguageModel, MistralEmbeddingModel, MistralTranscriptionModel, MistralSpeechModel, PerplexityMistralUpstreamTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `moonshotai` | `@ai-sdk/moonshotai` | `3.0.104` | provider | 7 | AIProviders.moonshotAI, MoonshotLanguageModel, MoonshotAIProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `open-responses` | `@ai-sdk/open-responses` | `2.0.99` | provider | 5 | AIProviders.openResponses, ResponsesRequestMode.openResponses, OpenResponsesTools, ResponsesEndpointTests.swift, OpenAIResponsesMessageConversionTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `openai` | `@ai-sdk/openai` | `4.0.134` | provider | 42 | Packages/swift-ai-openai/Porting/upstream-tests.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `openai-compatible` | `@ai-sdk/openai-compatible` | `3.0.105` | provider | 11 | AIProviders.openAICompatible, OpenAICompatibleProvider, OpenAICompatibleTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `parallel` | `@ai-sdk/parallel` | `3.0.20` | provider | 1 | Packages/swift-ai-parallel/Porting/map.json; Packages/swift-ai-parallel/Porting/integration.json; ParallelRequestUpstreamTests.swift; ParallelResponseUpstreamTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `perplexity` | `@ai-sdk/perplexity` | `5.0.47` | provider | 7 | AIProviders.perplexity, PerplexityLanguageModel, PerplexitySonarLanguageModel, PerplexityEmbeddingModel, PerplexityDecisionModel, WeeklyPerplexity20261023Tests.swift, PerplexityMistralUpstreamTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `prodia` | `@ai-sdk/prodia` | `2.0.95` | provider | 5 | AIProviders.prodia, ProdiaLanguageModel, ProdiaMediaModel, ProdiaProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `provider` | `@ai-sdk/provider` | `4.0.40` | core | 2 | Docs/CoreV6Parity.md; 2026-11-01 delta: Docs/Archive/WeeklyUpstreamAudit20261101.json; 2026-11-08 delta: Docs/Archive/WeeklyUpstreamAudit20261108.json; 2026-11-14 delta: Docs/Archive/WeeklyUpstreamAudit20261114.json; 2026-11-22 delta: Docs/Archive/WeeklyUpstreamAudit20261122.json; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `provider-utils` | `@ai-sdk/provider-utils` | `5.0.92` | core | 101 | Packages/swift-ai-core/Porting/upstream-tests-provider-utils.json and Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `quiverai` | `@ai-sdk/quiverai` | `2.0.95` | provider | 5 | AIProviders.quiverAI, OpenAICompatibleResponsesModel, QuiverAITools, QuiverAIImageModel, QuiverAIProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `react` | `@ai-sdk/react` | `4.0.201` | core | 13 | Docs/CoreV6Parity.md; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `replicate` | `@ai-sdk/replicate` | `3.0.95` | provider | 5 | AIProviders.replicate, ReplicateImageModel, ReplicateVideoModel, ReplicateProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `revai` | `@ai-sdk/revai` | `3.0.92` | provider | 3 | AIProviders.revAI, RevAITranscriptionModel, RevAIProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `scaledown` | `@ai-sdk/scaledown` | `3.0.12` | provider | 2 | Packages/swift-ai-scaledown/Porting/upstream-tests.json; ScaleDownDecisionUpstreamTests.swift; ScaleDownExtractionUpstreamTests.swift; ScaleDownNativeTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `subquadratic` | `@ai-sdk/subquadratic` | `3.0.7` | provider | 4 | Packages/swift-ai-subquadratic/Porting/upstream-tests.json; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `tencent` | `@ai-sdk/tencent` | `3.0.16` | provider | 4 | Packages/swift-ai-tencent/Porting/upstream-tests.json; Packages/swift-ai-tencent/Porting/integration.json; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `togetherai` | `@ai-sdk/togetherai` | `3.0.108` | provider | 3 | AIProviders.togetherAI, TogetherAIImageModel, TogetherAIRerankingModel, TogetherAIProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `topaz` | `@ai-sdk/topaz` | `3.0.39` | provider | 4 | AIProviders.topaz, TopazImageModel, TopazVideoModel, TopazProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `typesafe-ai` | `@ai-sdk/typesafe-ai` | `3.0.51` | provider | 3 | AIProviders.typeSafeAI, TypeSafeAIProvider, TypeSafeAIEvaluationModel, TypeSafeAIDecisionModel, TypeSafeAIDecisionModelOptions, WeeklyCore20261018Tests.swift, TypesafeAIProviderTests.swift, DecisionProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `vercel` | `@ai-sdk/vercel` | `3.0.30` | provider | 0 | AIProviders.vercel, VercelProvider, ProviderRegistryVercelTests.swift |
| `voyage` | `@ai-sdk/voyage` | `2.0.94` | provider | 4 | AIProviders.voyage, VoyageEmbeddingModel, VoyageRerankingModel, VoyageProviderOptionSchemaTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `xai` | `@ai-sdk/xai` | `5.0.62` | provider | 18 | AIProviders.xAI, XAIResponses.swift, XAIResponsesBatchLanguageModel.swift, XAITools, XAIImageModel, XAIVideoModel, XAIProviderTests.swift, ProviderGroupBUpstreamParity20260831Tests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |
| `zai` | `@ai-sdk/zai` | `3.0.69` | provider | 3 | AIProviders.zai, ZAIProvider, ZAILanguageModel, ZAIProviderTests.swift; 2026-12-13 delta: Docs/Archive/WeeklyUpstreamAudit20261213.json |

## Untracked Upstream Groups With Tests

These are visible in the upstream monorepo but are not currently tracked in the SwiftAISDK provider ledger or core snapshot. Most are framework adapters, codemods, harnesses, examples, or tooling packages.

| Group | Tests |
| --- | ---: |
| `angular` | 3 |
| `code-mode` | 9 |
| `codemod` | 87 |
| `devtools` | 9 |
| `examples/ai-e2e-next` | 6 |
| `examples/ai-functions` | 28 |
| `harness` | 120 |
| `harness-acp` | 36 |
| `harness-ai-sdk` | 9 |
| `harness-claude-code` | 11 |
| `harness-cline` | 10 |
| `harness-codex` | 13 |
| `harness-cursor` | 2 |
| `harness-deepagents` | 14 |
| `harness-fx` | 18 |
| `harness-github-copilot` | 3 |
| `harness-grok-build` | 3 |
| `harness-opencode` | 6 |
| `harness-pi` | 16 |
| `langchain` | 4 |
| `llamaindex` | 1 |
| `otel` | 12 |
| `policy-opa` | 10 |
| `rsc` | 7 |
| `sandbox-just-bash` | 4 |
| `sandbox-vercel` | 5 |
| `svelte` | 3 |
| `test-server` | 1 |
| `tool-bash` | 2 |
| `tool-web-fetch` | 3 |
| `tools` | 21 |
| `tui` | 9 |
| `valibot` | 1 |
| `vue` | 4 |
| `workflow` | 52 |
| `workflow-harness` | 2 |

## Test Files By Group

### `ai (ai@7.1.5)`

- [`packages/ai/internal/index.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/internal/index.test.ts)
- [`packages/ai/src/agent/create-agent-ui-stream-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/agent/create-agent-ui-stream-response.test.ts)
- [`packages/ai/src/agent/create-agent-ui-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/agent/create-agent-ui-stream.test.ts)
- [`packages/ai/src/agent/default-stop-condition.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/agent/default-stop-condition.test.ts)
- [`packages/ai/src/agent/pipe-agent-ui-stream-to-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/agent/pipe-agent-ui-stream-to-response.test.ts)
- [`packages/ai/src/agent/tool-loop-agent-steering.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/agent/tool-loop-agent-steering.test.ts)
- [`packages/ai/src/agent/tool-loop-agent.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/agent/tool-loop-agent.test.ts)
- [`packages/ai/src/batch/batch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/batch/batch.test.ts)
- [`packages/ai/src/decide/decide.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/decide/decide.test.ts)
- [`packages/ai/src/decide/deprecated-aliases.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/decide/deprecated-aliases.test.ts)
- [`packages/ai/src/embed/embed-dimensions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/embed/embed-dimensions.test.ts)
- [`packages/ai/src/embed/embed-many.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/embed/embed-many.test.ts)
- [`packages/ai/src/embed/embed.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/embed/embed.test.ts)
- [`packages/ai/src/error/decision-refusal-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/error/decision-refusal-error.test.ts)
- [`packages/ai/src/error/decision-unsupported-question-type-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/error/decision-unsupported-question-type-error.test.ts)
- [`packages/ai/src/error/extraction-refusal-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/error/extraction-refusal-error.test.ts)
- [`packages/ai/src/error/extraction-unsupported-field-type-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/error/extraction-unsupported-field-type-error.test.ts)
- [`packages/ai/src/error/stream-provider-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/error/stream-provider-error.test.ts)
- [`packages/ai/src/extract/extract.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/extract/extract.test.ts)
- [`packages/ai/src/generate-image/generate-image.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-image/generate-image.test.ts)
- [`packages/ai/src/generate-object/generate-object.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-object/generate-object.test.ts)
- [`packages/ai/src/generate-object/inject-json-instruction.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-object/inject-json-instruction.test.ts)
- [`packages/ai/src/generate-object/output-strategy.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-object/output-strategy.test.ts)
- [`packages/ai/src/generate-object/stream-object.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-object/stream-object.test.ts)
- [`packages/ai/src/generate-speech/generate-speech.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-speech/generate-speech.test.ts)
- [`packages/ai/src/generate-speech/generated-audio-file.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-speech/generated-audio-file.test.ts)
- [`packages/ai/src/generate-speech/stream-speech.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-speech/stream-speech.test.ts)
- [`packages/ai/src/generate-text/approved-tool-call-concurrency.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/approved-tool-call-concurrency.test.ts)
- [`packages/ai/src/generate-text/array-output-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/array-output-stream.test.ts)
- [`packages/ai/src/generate-text/calculate-tokens-per-second.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/calculate-tokens-per-second.test.ts)
- [`packages/ai/src/generate-text/citations.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/citations.test.ts)
- [`packages/ai/src/generate-text/collect-tool-approvals.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/collect-tool-approvals.test.ts)
- [`packages/ai/src/generate-text/empty-text-provider-metadata.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/empty-text-provider-metadata.test.ts)
- [`packages/ai/src/generate-text/execute-tool-call.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/execute-tool-call.test.ts)
- [`packages/ai/src/generate-text/execute-tools-from-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/execute-tools-from-stream.test.ts)
- [`packages/ai/src/generate-text/filter-active-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/filter-active-tools.test.ts)
- [`packages/ai/src/generate-text/generate-text-steering-interrupt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/generate-text-steering-interrupt.test.ts)
- [`packages/ai/src/generate-text/generate-text-steering.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/generate-text-steering.test.ts)
- [`packages/ai/src/generate-text/generate-text.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/generate-text.test.ts)
- [`packages/ai/src/generate-text/generated-file-download.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/generated-file-download.test.ts)
- [`packages/ai/src/generate-text/generated-file.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/generated-file.test.ts)
- [`packages/ai/src/generate-text/invoke-tool-callbacks-from-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/invoke-tool-callbacks-from-stream.test.ts)
- [`packages/ai/src/generate-text/on-warning.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/on-warning.test.ts)
- [`packages/ai/src/generate-text/output-declaration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/output-declaration.test.ts)
- [`packages/ai/src/generate-text/output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/output.test.ts)
- [`packages/ai/src/generate-text/parse-tool-call.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/parse-tool-call.test.ts)
- [`packages/ai/src/generate-text/prompt-download-cancellation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/prompt-download-cancellation.test.ts)
- [`packages/ai/src/generate-text/prune-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/prune-messages.test.ts)
- [`packages/ai/src/generate-text/resolve-tool-approval.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/resolve-tool-approval.test.ts)
- [`packages/ai/src/generate-text/restricted-telemetry-dispatcher.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/restricted-telemetry-dispatcher.test.ts)
- [`packages/ai/src/generate-text/smooth-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/smooth-stream.test.ts)
- [`packages/ai/src/generate-text/steering.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/steering.test.ts)
- [`packages/ai/src/generate-text/stop-condition.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stop-condition.test.ts)
- [`packages/ai/src/generate-text/stopped-by.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stopped-by.test.ts)
- [`packages/ai/src/generate-text/stream-content-accumulator.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stream-content-accumulator.test.ts)
- [`packages/ai/src/generate-text/stream-language-model-call.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stream-language-model-call.test.ts)
- [`packages/ai/src/generate-text/stream-text-retry-delay.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stream-text-retry-delay.test.ts)
- [`packages/ai/src/generate-text/stream-text-steering-interrupt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stream-text-steering-interrupt.test.ts)
- [`packages/ai/src/generate-text/stream-text-steering.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stream-text-steering.test.ts)
- [`packages/ai/src/generate-text/stream-text-timeout.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stream-text-timeout.test.ts)
- [`packages/ai/src/generate-text/stream-text-with-minimal-retention.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stream-text-with-minimal-retention.test.ts)
- [`packages/ai/src/generate-text/stream-text.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/stream-text.test.ts)
- [`packages/ai/src/generate-text/sum-token-counts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/sum-token-counts.test.ts)
- [`packages/ai/src/generate-text/to-response-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/to-response-messages.test.ts)
- [`packages/ai/src/generate-text/tool-approval-follow-up.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/tool-approval-follow-up.test.ts)
- [`packages/ai/src/generate-text/tool-approval-signature.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/tool-approval-signature.test.ts)
- [`packages/ai/src/generate-text/tool-call-concurrency.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/tool-call-concurrency.test.ts)
- [`packages/ai/src/generate-text/tool-fingerprint.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/tool-fingerprint.test.ts)
- [`packages/ai/src/generate-text/validate-tool-approvals.node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/validate-tool-approvals.node.test.ts)
- [`packages/ai/src/generate-text/validate-tool-approvals.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/validate-tool-approvals.test.ts)
- [`packages/ai/src/generate-text/validate-tool-context.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-text/validate-tool-context.test.ts)
- [`packages/ai/src/generate-video/generate-video.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-video/generate-video.test.ts)
- [`packages/ai/src/generate-video/start-video.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/generate-video/start-video.test.ts)
- [`packages/ai/src/global.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/global.test.ts)
- [`packages/ai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/lazy-schemas.test.ts)
- [`packages/ai/src/logger/deprecations.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/logger/deprecations.test.ts)
- [`packages/ai/src/logger/log-warnings.node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/logger/log-warnings.node.test.ts)
- [`packages/ai/src/logger/log-warnings.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/logger/log-warnings.test.ts)
- [`packages/ai/src/messages/compaction-integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/messages/compaction-integration.test.ts)
- [`packages/ai/src/messages/group-message-exchanges.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/messages/group-message-exchanges.test.ts)
- [`packages/ai/src/messages/map-tool-results.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/messages/map-tool-results.test.ts)
- [`packages/ai/src/messages/summary-message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/messages/summary-message.test.ts)
- [`packages/ai/src/messages/token-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/messages/token-usage.test.ts)
- [`packages/ai/src/messages/validate-model-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/messages/validate-model-messages.test.ts)
- [`packages/ai/src/middleware/add-tool-input-examples-middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/add-tool-input-examples-middleware.test.ts)
- [`packages/ai/src/middleware/default-embedding-settings-middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/default-embedding-settings-middleware.test.ts)
- [`packages/ai/src/middleware/default-instructions-middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/default-instructions-middleware.test.ts)
- [`packages/ai/src/middleware/default-settings-middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/default-settings-middleware.test.ts)
- [`packages/ai/src/middleware/extract-json-middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/extract-json-middleware.test.ts)
- [`packages/ai/src/middleware/extract-reasoning-middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/extract-reasoning-middleware.test.ts)
- [`packages/ai/src/middleware/simulate-streaming-middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/simulate-streaming-middleware.test.ts)
- [`packages/ai/src/middleware/wrap-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/wrap-embedding-model.test.ts)
- [`packages/ai/src/middleware/wrap-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/wrap-image-model.test.ts)
- [`packages/ai/src/middleware/wrap-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/wrap-language-model.test.ts)
- [`packages/ai/src/middleware/wrap-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/middleware/wrap-provider.test.ts)
- [`packages/ai/src/model/as-embedding-model-v3.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-embedding-model-v3.test.ts)
- [`packages/ai/src/model/as-embedding-model-v4.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-embedding-model-v4.test.ts)
- [`packages/ai/src/model/as-image-model-v3.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-image-model-v3.test.ts)
- [`packages/ai/src/model/as-image-model-v4.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-image-model-v4.test.ts)
- [`packages/ai/src/model/as-language-model-v3.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-language-model-v3.test.ts)
- [`packages/ai/src/model/as-language-model-v4.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-language-model-v4.test.ts)
- [`packages/ai/src/model/as-provider-v4.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-provider-v4.test.ts)
- [`packages/ai/src/model/as-reranking-model-v4.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-reranking-model-v4.test.ts)
- [`packages/ai/src/model/as-speech-model-v3.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-speech-model-v3.test.ts)
- [`packages/ai/src/model/as-speech-model-v4.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-speech-model-v4.test.ts)
- [`packages/ai/src/model/as-transcription-model-v3.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-transcription-model-v3.test.ts)
- [`packages/ai/src/model/as-transcription-model-v4.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-transcription-model-v4.test.ts)
- [`packages/ai/src/model/as-video-model-v4.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/as-video-model-v4.test.ts)
- [`packages/ai/src/model/resolve-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/model/resolve-model.test.ts)
- [`packages/ai/src/prompt/clone-model-message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/clone-model-message.test.ts)
- [`packages/ai/src/prompt/convert-to-language-model-prompt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/convert-to-language-model-prompt.test.ts)
- [`packages/ai/src/prompt/convert-to-language-model-prompt.validation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/convert-to-language-model-prompt.validation.test.ts)
- [`packages/ai/src/prompt/create-tool-model-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/create-tool-model-output.test.ts)
- [`packages/ai/src/prompt/cross-realm-content.node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/cross-realm-content.node.test.ts)
- [`packages/ai/src/prompt/data-content.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/data-content.test.ts)
- [`packages/ai/src/prompt/file-part-data.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/file-part-data.test.ts)
- [`packages/ai/src/prompt/message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/message.test.ts)
- [`packages/ai/src/prompt/normalize-stream-provider-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/normalize-stream-provider-error.test.ts)
- [`packages/ai/src/prompt/prepare-language-model-call-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/prepare-language-model-call-options.test.ts)
- [`packages/ai/src/prompt/prepare-tool-choice.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/prepare-tool-choice.test.ts)
- [`packages/ai/src/prompt/prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/prepare-tools.test.ts)
- [`packages/ai/src/prompt/standardize-prompt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/prompt/standardize-prompt.test.ts)
- [`packages/ai/src/realtime/browser-realtime-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/browser-realtime-transport.test.ts)
- [`packages/ai/src/realtime/browser-realtime-webrtc.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/browser-realtime-webrtc.test.ts)
- [`packages/ai/src/realtime/connect-realtime.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/connect-realtime.test.ts)
- [`packages/ai/src/realtime/realtime-client-runtime.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-client-runtime.test.ts)
- [`packages/ai/src/realtime/realtime-command-tracker.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-command-tracker.test.ts)
- [`packages/ai/src/realtime/realtime-event-channel.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-event-channel.test.ts)
- [`packages/ai/src/realtime/realtime-event-reducer.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-event-reducer.test.ts)
- [`packages/ai/src/realtime/realtime-lifecycle.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-lifecycle.test.ts)
- [`packages/ai/src/realtime/realtime-live-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-live-session.test.ts)
- [`packages/ai/src/realtime/realtime-live-websocket.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-live-websocket.test.ts)
- [`packages/ai/src/realtime/realtime-provider-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-provider-transport.test.ts)
- [`packages/ai/src/realtime/realtime-review-regressions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-review-regressions.test.ts)
- [`packages/ai/src/realtime/realtime-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/realtime/realtime-session.test.ts)
- [`packages/ai/src/registry/custom-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/registry/custom-provider.test.ts)
- [`packages/ai/src/registry/decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/registry/decision-model.test.ts)
- [`packages/ai/src/registry/extraction-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/registry/extraction-model.test.ts)
- [`packages/ai/src/registry/provider-registry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/registry/provider-registry.test.ts)
- [`packages/ai/src/rerank/rerank.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/rerank/rerank.test.ts)
- [`packages/ai/src/telemetry/create-telemetry-dispatcher.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/telemetry/create-telemetry-dispatcher.test.ts)
- [`packages/ai/src/telemetry/get-request-origin.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/telemetry/get-request-origin.test.ts)
- [`packages/ai/src/telemetry/telemetry-registry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/telemetry/telemetry-registry.test.ts)
- [`packages/ai/src/telemetry/tracing-channel-publisher.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/telemetry/tracing-channel-publisher.test.ts)
- [`packages/ai/src/telemetry/tracing-channel.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/telemetry/tracing-channel.test.ts)
- [`packages/ai/src/test/mock-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/test/mock-embedding-model.test.ts)
- [`packages/ai/src/test/mock-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/test/mock-language-model.test.ts)
- [`packages/ai/src/text-stream/create-text-stream-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/text-stream/create-text-stream-response.test.ts)
- [`packages/ai/src/text-stream/pipe-text-stream-to-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/text-stream/pipe-text-stream-to-response.test.ts)
- [`packages/ai/src/text-stream/to-text-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/text-stream/to-text-stream.test.ts)
- [`packages/ai/src/tool-search/prepare-tool-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/tool-search/prepare-tool-search.test.ts)
- [`packages/ai/src/tool-search/tool-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/tool-search/tool-search.test.ts)
- [`packages/ai/src/transcribe/stream-transcribe.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/transcribe/stream-transcribe.test.ts)
- [`packages/ai/src/transcribe/transcribe.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/transcribe/transcribe.test.ts)
- [`packages/ai/src/translate/stream-translate.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/translate/stream-translate.test.ts)
- [`packages/ai/src/types/usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/types/usage.test.ts)
- [`packages/ai/src/ui-message-stream/create-sse-stream-with-keep-alive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/create-sse-stream-with-keep-alive.test.ts)
- [`packages/ai/src/ui-message-stream/create-ui-message-stream-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/create-ui-message-stream-response.test.ts)
- [`packages/ai/src/ui-message-stream/create-ui-message-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/create-ui-message-stream.test.ts)
- [`packages/ai/src/ui-message-stream/get-response-ui-message-id.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/get-response-ui-message-id.test.ts)
- [`packages/ai/src/ui-message-stream/handle-ui-message-stream-finish.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/handle-ui-message-stream-finish.test.ts)
- [`packages/ai/src/ui-message-stream/pipe-ui-message-stream-to-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/pipe-ui-message-stream-to-response.test.ts)
- [`packages/ai/src/ui-message-stream/read-ui-message-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/read-ui-message-stream.test.ts)
- [`packages/ai/src/ui-message-stream/to-ui-message-chunk.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/to-ui-message-chunk.test.ts)
- [`packages/ai/src/ui-message-stream/to-ui-message-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/to-ui-message-stream.test.ts)
- [`packages/ai/src/ui-message-stream/ui-message-chunks.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/ui-message-chunks.test.ts)
- [`packages/ai/src/ui-message-stream/ui-message-stream-cancellation.node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui-message-stream/ui-message-stream-cancellation.node.test.ts)
- [`packages/ai/src/ui/call-completion-api.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/call-completion-api.test.ts)
- [`packages/ai/src/ui/chat.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/chat.test.ts)
- [`packages/ai/src/ui/convert-file-list-to-file-ui-parts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/convert-file-list-to-file-ui-parts.test.ts)
- [`packages/ai/src/ui/convert-to-model-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/convert-to-model-messages.test.ts)
- [`packages/ai/src/ui/direct-chat-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/direct-chat-transport.test.ts)
- [`packages/ai/src/ui/http-chat-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/http-chat-transport.test.ts)
- [`packages/ai/src/ui/last-assistant-message-is-complete-with-approval-responses.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/last-assistant-message-is-complete-with-approval-responses.test.ts)
- [`packages/ai/src/ui/last-assistant-message-is-complete-with-tool-calls.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/last-assistant-message-is-complete-with-tool-calls.test.ts)
- [`packages/ai/src/ui/process-text-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/process-text-stream.test.ts)
- [`packages/ai/src/ui/process-ui-message-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/process-ui-message-stream.test.ts)
- [`packages/ai/src/ui/transform-text-to-ui-message-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/transform-text-to-ui-message-stream.test.ts)
- [`packages/ai/src/ui/ui-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/ui-messages.test.ts)
- [`packages/ai/src/ui/validate-ui-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/validate-ui-messages.test.ts)
- [`packages/ai/src/ui/websocket-chat-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/ui/websocket-chat-transport.test.ts)
- [`packages/ai/src/upload-file/upload-file.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/upload-file/upload-file.test.ts)
- [`packages/ai/src/upload-skill/upload-skill.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/upload-skill/upload-skill.test.ts)
- [`packages/ai/src/util/array-output-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/array-output-stream.test.ts)
- [`packages/ai/src/util/async-iterable-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/async-iterable-stream.test.ts)
- [`packages/ai/src/util/canonical-hash.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/canonical-hash.test.ts)
- [`packages/ai/src/util/cosine-similarity.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/cosine-similarity.test.ts)
- [`packages/ai/src/util/create-id-map.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/create-id-map.test.ts)
- [`packages/ai/src/util/create-stitchable-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/create-stitchable-stream.test.ts)
- [`packages/ai/src/util/data-url.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/data-url.test.ts)
- [`packages/ai/src/util/download/create-download.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/download/create-download.test.ts)
- [`packages/ai/src/util/download/download-function.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/download/download-function.test.ts)
- [`packages/ai/src/util/download/download.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/download/download.test.ts)
- [`packages/ai/src/util/fix-json.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/fix-json.test.ts)
- [`packages/ai/src/util/get-own.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/get-own.test.ts)
- [`packages/ai/src/util/get-potential-start-index.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/get-potential-start-index.test.ts)
- [`packages/ai/src/util/is-caused-by-abort.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/is-caused-by-abort.test.ts)
- [`packages/ai/src/util/is-deep-equal-data.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/is-deep-equal-data.test.ts)
- [`packages/ai/src/util/is-node-runtime.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/is-node-runtime.test.ts)
- [`packages/ai/src/util/merge-abort-signals.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/merge-abort-signals.test.ts)
- [`packages/ai/src/util/merge-callbacks.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/merge-callbacks.test.ts)
- [`packages/ai/src/util/merge-objects.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/merge-objects.test.ts)
- [`packages/ai/src/util/normalize-json-value.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/normalize-json-value.test.ts)
- [`packages/ai/src/util/notify.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/notify.test.ts)
- [`packages/ai/src/util/parse-partial-json.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/parse-partial-json.test.ts)
- [`packages/ai/src/util/prepare-headers.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/prepare-headers.test.ts)
- [`packages/ai/src/util/prepare-retries.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/prepare-retries.test.ts)
- [`packages/ai/src/util/retry-with-exponential-backoff.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/retry-with-exponential-backoff.test.ts)
- [`packages/ai/src/util/serial-job-executor.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/serial-job-executor.test.ts)
- [`packages/ai/src/util/set-abort-timeout.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/set-abort-timeout.test.ts)
- [`packages/ai/src/util/set-own.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/set-own.test.ts)
- [`packages/ai/src/util/simulate-readable-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/simulate-readable-stream.test.ts)
- [`packages/ai/src/util/split-array.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/split-array.test.ts)
- [`packages/ai/src/util/write-to-server-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/ai/src/util/write-to-server-response.test.ts)

### `alibaba (@ai-sdk/alibaba@2.0.104)`

- [`packages/alibaba/src/alibaba-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/alibaba-chat-language-model.test.ts)
- [`packages/alibaba/src/alibaba-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/alibaba-embedding-model.test.ts)
- [`packages/alibaba/src/alibaba-model-catalog.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/alibaba-model-catalog.test.ts)
- [`packages/alibaba/src/alibaba-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/alibaba-prepare-tools.test.ts)
- [`packages/alibaba/src/alibaba-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/alibaba-provider.test.ts)
- [`packages/alibaba/src/alibaba-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/alibaba-video-model.test.ts)
- [`packages/alibaba/src/convert-alibaba-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/convert-alibaba-usage.test.ts)
- [`packages/alibaba/src/convert-to-alibaba-chat-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/convert-to-alibaba-chat-messages.test.ts)
- [`packages/alibaba/src/get-cache-control.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/get-cache-control.test.ts)
- [`packages/alibaba/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/lazy-schemas.test.ts)
- [`packages/alibaba/src/supports-json-schema-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/supports-json-schema-output.test.ts)
- [`packages/alibaba/src/supports-preserved-thinking.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/alibaba/src/supports-preserved-thinking.test.ts)

### `amazon-bedrock (@ai-sdk/amazon-bedrock@5.0.161)`

- [`packages/amazon-bedrock/src/amazon-bedrock-anthropic-model-support.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-anthropic-model-support.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-api-types.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-api-types.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-chat-language-model-event-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-chat-language-model-event-stream.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-chat-language-model-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-chat-language-model-options.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-chat-language-model.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-embedding-model.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-error.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-event-stream-decoder.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-event-stream-decoder.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-event-stream-response-handler.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-event-stream-response-handler.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-image-model.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-model-catalog.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-model-catalog.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-native-structured-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-native-structured-output.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-prepare-tools.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-provider.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-sigv4-fetch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-sigv4-fetch.test.ts)
- [`packages/amazon-bedrock/src/amazon-bedrock-usage-raw.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/amazon-bedrock-usage-raw.test.ts)
- [`packages/amazon-bedrock/src/anthropic/amazon-bedrock-anthropic-fetch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/anthropic/amazon-bedrock-anthropic-fetch.test.ts)
- [`packages/amazon-bedrock/src/anthropic/amazon-bedrock-anthropic-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/anthropic/amazon-bedrock-anthropic-provider.test.ts)
- [`packages/amazon-bedrock/src/anthropic/amazon-bedrock-anthropic-structured-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/anthropic/amazon-bedrock-anthropic-structured-output.test.ts)
- [`packages/amazon-bedrock/src/convert-amazon-bedrock-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/convert-amazon-bedrock-usage.test.ts)
- [`packages/amazon-bedrock/src/convert-to-amazon-bedrock-chat-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/convert-to-amazon-bedrock-chat-messages.test.ts)
- [`packages/amazon-bedrock/src/inject-fetch-headers.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/inject-fetch-headers.test.ts)
- [`packages/amazon-bedrock/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/lazy-schemas.test.ts)
- [`packages/amazon-bedrock/src/mantle/bedrock-mantle-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/mantle/bedrock-mantle-provider.test.ts)
- [`packages/amazon-bedrock/src/normalize-tool-call-id.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/normalize-tool-call-id.test.ts)
- [`packages/amazon-bedrock/src/region-validation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/region-validation.test.ts)
- [`packages/amazon-bedrock/src/reranking/amazon-bedrock-reranking-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/reranking/amazon-bedrock-reranking-model.test.ts)
- [`packages/amazon-bedrock/src/resolve-amazon-bedrock-base-url.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/amazon-bedrock/src/resolve-amazon-bedrock-base-url.test.ts)

### `angular`

- [`packages/angular/src/lib/chat.ng.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/angular/src/lib/chat.ng.test.ts)
- [`packages/angular/src/lib/completion.ng.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/angular/src/lib/completion.ng.test.ts)
- [`packages/angular/src/lib/structured-object.ng.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/angular/src/lib/structured-object.ng.test.ts)

### `anthropic (@ai-sdk/anthropic@4.0.120)`

- [`packages/anthropic/src/anthropic-batch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-batch.test.ts)
- [`packages/anthropic/src/anthropic-claude-5-6.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-claude-5-6.test.ts)
- [`packages/anthropic/src/anthropic-decision.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-decision.test.ts)
- [`packages/anthropic/src/anthropic-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-error.test.ts)
- [`packages/anthropic/src/anthropic-extraction.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-extraction.test.ts)
- [`packages/anthropic/src/anthropic-forced-tool-structured-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-forced-tool-structured-output.test.ts)
- [`packages/anthropic/src/anthropic-json-response-tool-fallback.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-json-response-tool-fallback.test.ts)
- [`packages/anthropic/src/anthropic-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-language-model.test.ts)
- [`packages/anthropic/src/anthropic-mcp-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-mcp-telemetry.test.ts)
- [`packages/anthropic/src/anthropic-message-lifecycle.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-message-lifecycle.test.ts)
- [`packages/anthropic/src/anthropic-message-threads.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-message-threads.test.ts)
- [`packages/anthropic/src/anthropic-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-prepare-tools.test.ts)
- [`packages/anthropic/src/anthropic-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-provider.test.ts)
- [`packages/anthropic/src/anthropic-service-tier.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-service-tier.test.ts)
- [`packages/anthropic/src/anthropic-unknown-model-max-output-tokens.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/anthropic-unknown-model-max-output-tokens.test.ts)
- [`packages/anthropic/src/convert-anthropic-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/convert-anthropic-usage.test.ts)
- [`packages/anthropic/src/convert-to-anthropic-prompt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/convert-to-anthropic-prompt.test.ts)
- [`packages/anthropic/src/files/anthropic-files.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/files/anthropic-files.test.ts)
- [`packages/anthropic/src/has-circular-schema-reference.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/has-circular-schema-reference.test.ts)
- [`packages/anthropic/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/lazy-schemas.test.ts)
- [`packages/anthropic/src/map-anthropic-usage-iteration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/map-anthropic-usage-iteration.test.ts)
- [`packages/anthropic/src/redact-anthropic-request-credentials.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/redact-anthropic-request-credentials.test.ts)
- [`packages/anthropic/src/sanitize-json-schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/sanitize-json-schema.test.ts)
- [`packages/anthropic/src/skills/anthropic-skills.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/skills/anthropic-skills.test.ts)
- [`packages/anthropic/src/supports-native-structured-output-schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/supports-native-structured-output-schema.test.ts)
- [`packages/anthropic/src/tool/bash_20241022.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/tool/bash_20241022.test.ts)
- [`packages/anthropic/src/tool/bash_20250124.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/tool/bash_20250124.test.ts)
- [`packages/anthropic/src/tool/computer-toolset_20260801.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/tool/computer-toolset_20260801.test.ts)
- [`packages/anthropic/src/tool/wait_20261101.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic/src/tool/wait_20261101.test.ts)

### `anthropic-aws (@ai-sdk/anthropic-aws@2.0.113)`

- [`packages/anthropic-aws/src/anthropic-aws-fetch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic-aws/src/anthropic-aws-fetch.test.ts)
- [`packages/anthropic-aws/src/anthropic-aws-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic-aws/src/anthropic-aws-provider.test.ts)
- [`packages/anthropic-aws/src/region-validation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/anthropic-aws/src/region-validation.test.ts)

### `assemblyai (@ai-sdk/assemblyai@3.0.96)`

- [`packages/assemblyai/src/assemblyai-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/assemblyai/src/assemblyai-error.test.ts)
- [`packages/assemblyai/src/assemblyai-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/assemblyai/src/assemblyai-speech-model.test.ts)
- [`packages/assemblyai/src/assemblyai-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/assemblyai/src/assemblyai-transcription-model.test.ts)
- [`packages/assemblyai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/assemblyai/src/lazy-schemas.test.ts)

### `azure (@ai-sdk/azure@4.0.142)`

- [`packages/azure/src/azure-image-download-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/azure/src/azure-image-download-auth.test.ts)
- [`packages/azure/src/azure-mai-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/azure/src/azure-mai-image-model.test.ts)
- [`packages/azure/src/azure-mai-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/azure/src/azure-mai-transcription-model.test.ts)
- [`packages/azure/src/azure-model-id.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/azure/src/azure-model-id.test.ts)
- [`packages/azure/src/azure-openai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/azure/src/azure-openai-provider.test.ts)
- [`packages/azure/src/azure-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/azure/src/azure-speech-model.test.ts)
- [`packages/azure/src/azure-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/azure/src/azure-transcription-model.test.ts)
- [`packages/azure/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/azure/src/lazy-schemas.test.ts)

### `baseten (@ai-sdk/baseten@2.1.86)`

- [`packages/baseten/src/baseten-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/baseten/src/baseten-chat-language-model.test.ts)
- [`packages/baseten/src/baseten-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/baseten/src/baseten-decision-model.test.ts)
- [`packages/baseten/src/baseten-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/baseten/src/baseten-embedding-model.test.ts)
- [`packages/baseten/src/baseten-provider.unit.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/baseten/src/baseten-provider.unit.test.ts)

### `black-forest-labs (@ai-sdk/black-forest-labs@2.0.96)`

- [`packages/black-forest-labs/src/black-forest-labs-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/black-forest-labs/src/black-forest-labs-image-model.test.ts)
- [`packages/black-forest-labs/src/black-forest-labs-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/black-forest-labs/src/black-forest-labs-provider.test.ts)
- [`packages/black-forest-labs/src/black-forest-labs-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/black-forest-labs/src/black-forest-labs-video-model.test.ts)
- [`packages/black-forest-labs/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/black-forest-labs/src/lazy-schemas.test.ts)

### `bytedance (@ai-sdk/bytedance@2.0.97)`

- [`packages/bytedance/src/bytedance-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/bytedance/src/bytedance-image-model.test.ts)
- [`packages/bytedance/src/bytedance-model-catalog.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/bytedance/src/bytedance-model-catalog.test.ts)
- [`packages/bytedance/src/bytedance-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/bytedance/src/bytedance-video-model.test.ts)
- [`packages/bytedance/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/bytedance/src/lazy-schemas.test.ts)

### `cartesia (@ai-sdk/cartesia@3.0.87)`

- [`packages/cartesia/src/cartesia-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cartesia/src/cartesia-error.test.ts)
- [`packages/cartesia/src/cartesia-realtime-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cartesia/src/cartesia-realtime-model.test.ts)
- [`packages/cartesia/src/cartesia-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cartesia/src/cartesia-speech-model.test.ts)
- [`packages/cartesia/src/cartesia-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cartesia/src/cartesia-transcription-model.test.ts)
- [`packages/cartesia/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cartesia/src/lazy-schemas.test.ts)

### `cerebras (@ai-sdk/cerebras@3.0.106)`

- [`packages/cerebras/src/cerebras-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cerebras/src/cerebras-chat-language-model.test.ts)
- [`packages/cerebras/src/cerebras-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cerebras/src/cerebras-provider.test.ts)

### `code-mode`

- [`packages/code-mode/src/approval-continuation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/approval-continuation.test.ts)
- [`packages/code-mode/src/core.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/core.test.ts)
- [`packages/code-mode/src/e2e/code-mode-haiku.e2e.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/e2e/code-mode-haiku.e2e.test.ts)
- [`packages/code-mode/src/exceptions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/exceptions.test.ts)
- [`packages/code-mode/src/run-compatibility.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/run-compatibility.test.ts)
- [`packages/code-mode/src/tool-invocation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/tool-invocation.test.ts)
- [`packages/code-mode/src/tool-prompt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/tool-prompt.test.ts)
- [`packages/code-mode/src/tool-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/tool-search.test.ts)
- [`packages/code-mode/src/utils/options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/code-mode/src/utils/options.test.ts)

### `codemod`

- [`packages/codemod/scripts/scaffold-codemod.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/scripts/scaffold-codemod.test.ts)
- [`packages/codemod/src/test/add-await-converttomodelmessages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/add-await-converttomodelmessages.test.ts)
- [`packages/codemod/src/test/create-transformer.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/create-transformer.test.ts)
- [`packages/codemod/src/test/flatten-streamtext-file-properties.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/flatten-streamtext-file-properties.test.ts)
- [`packages/codemod/src/test/import-LanguageModelV2-from-provider-package.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/import-LanguageModelV2-from-provider-package.test.ts)
- [`packages/codemod/src/test/move-include-raw-chunks-to-include.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/move-include-raw-chunks-to-include.test.ts)
- [`packages/codemod/src/test/move-maxsteps-to-stopwhen.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/move-maxsteps-to-stopwhen.test.ts)
- [`packages/codemod/src/test/move-tool-invocations-to-parts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/move-tool-invocations-to-parts.test.ts)
- [`packages/codemod/src/test/not-implemented.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/not-implemented.test.ts)
- [`packages/codemod/src/test/remove-ai-stream-methods-from-stream-text-result.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-ai-stream-methods-from-stream-text-result.test.ts)
- [`packages/codemod/src/test/remove-anthropic-facade.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-anthropic-facade.test.ts)
- [`packages/codemod/src/test/remove-await-fn.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-await-fn.test.ts)
- [`packages/codemod/src/test/remove-deprecated-provider-registry-exports.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-deprecated-provider-registry-exports.test.ts)
- [`packages/codemod/src/test/remove-experimental-active-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-active-tools.test.ts)
- [`packages/codemod/src/test/remove-experimental-ai-fn-exports.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-ai-fn-exports.test.ts)
- [`packages/codemod/src/test/remove-experimental-custom-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-custom-provider.test.ts)
- [`packages/codemod/src/test/remove-experimental-generate-image.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-generate-image.test.ts)
- [`packages/codemod/src/test/remove-experimental-message-types.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-message-types.test.ts)
- [`packages/codemod/src/test/remove-experimental-prepare-step.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-prepare-step.test.ts)
- [`packages/codemod/src/test/remove-experimental-streamdata.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-streamdata.test.ts)
- [`packages/codemod/src/test/remove-experimental-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-tool.test.ts)
- [`packages/codemod/src/test/remove-experimental-useassistant.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-experimental-useassistant.test.ts)
- [`packages/codemod/src/test/remove-google-facade.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-google-facade.test.ts)
- [`packages/codemod/src/test/remove-is-tool-or-dynamic-tool-uipart.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-is-tool-or-dynamic-tool-uipart.test.ts)
- [`packages/codemod/src/test/remove-isxxxerror.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-isxxxerror.test.ts)
- [`packages/codemod/src/test/remove-media-content-part-type.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-media-content-part-type.test.ts)
- [`packages/codemod/src/test/remove-metadata-with-headers.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-metadata-with-headers.test.ts)
- [`packages/codemod/src/test/remove-mistral-facade.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-mistral-facade.test.ts)
- [`packages/codemod/src/test/remove-openai-facade.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-openai-facade.test.ts)
- [`packages/codemod/src/test/remove-tool-call-options-type.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/remove-tool-call-options-type.test.ts)
- [`packages/codemod/src/test/rename-IDGenerator-to-IdGenerator.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-IDGenerator-to-IdGenerator.test.ts)
- [`packages/codemod/src/test/rename-addtoolresult-to-addtooloutput.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-addtoolresult-to-addtooloutput.test.ts)
- [`packages/codemod/src/test/rename-call-settings-type.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-call-settings-type.test.ts)
- [`packages/codemod/src/test/rename-converttocoremessages-to-converttomodelmessages-v6.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-converttocoremessages-to-converttomodelmessages-v6.test.ts)
- [`packages/codemod/src/test/rename-converttocoremessages-to-converttomodelmessages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-converttocoremessages-to-converttomodelmessages.test.ts)
- [`packages/codemod/src/test/rename-core-message-to-model-message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-core-message-to-model-message.test.ts)
- [`packages/codemod/src/test/rename-datastream-methods-to-uimessage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-datastream-methods-to-uimessage.test.ts)
- [`packages/codemod/src/test/rename-experimental-context-to-context.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-context-to-context.test.ts)
- [`packages/codemod/src/test/rename-experimental-generate-speech.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-generate-speech.test.ts)
- [`packages/codemod/src/test/rename-experimental-include-to-include.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-include-to-include.test.ts)
- [`packages/codemod/src/test/rename-experimental-on-finish-to-on-end.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-on-finish-to-on-end.test.ts)
- [`packages/codemod/src/test/rename-experimental-on-start-to-on-start.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-on-start-to-on-start.test.ts)
- [`packages/codemod/src/test/rename-experimental-on-step-start-to-on-step-start.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-on-step-start-to-on-step-start.test.ts)
- [`packages/codemod/src/test/rename-experimental-on-tool-call-finish-to-on-tool-execution-end.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-on-tool-call-finish-to-on-tool-execution-end.test.ts)
- [`packages/codemod/src/test/rename-experimental-on-tool-call-start-to-on-tool-execution-start.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-on-tool-call-start-to-on-tool-execution-start.test.ts)
- [`packages/codemod/src/test/rename-experimental-telemetry-to-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-telemetry-to-telemetry.test.ts)
- [`packages/codemod/src/test/rename-experimental-transcribe.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-experimental-transcribe.test.ts)
- [`packages/codemod/src/test/rename-format-stream-part.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-format-stream-part.test.ts)
- [`packages/codemod/src/test/rename-full-stream-to-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-full-stream-to-stream.test.ts)
- [`packages/codemod/src/test/rename-google-generative-ai-to-google.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-google-generative-ai-to-google.test.ts)
- [`packages/codemod/src/test/rename-message-to-ui-message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-message-to-ui-message.test.ts)
- [`packages/codemod/src/test/rename-mock-v2-to-v3.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-mock-v2-to-v3.test.ts)
- [`packages/codemod/src/test/rename-on-embed-finish-to-on-embed-end.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-on-embed-finish-to-on-embed-end.test.ts)
- [`packages/codemod/src/test/rename-on-finish-to-on-end.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-on-finish-to-on-end.test.ts)
- [`packages/codemod/src/test/rename-on-rerank-finish-to-on-rerank-end.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-on-rerank-finish-to-on-rerank-end.test.ts)
- [`packages/codemod/src/test/rename-on-step-finish-to-on-step-end.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-on-step-finish-to-on-step-end.test.ts)
- [`packages/codemod/src/test/rename-parse-stream-part.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-parse-stream-part.test.ts)
- [`packages/codemod/src/test/rename-pipedatastreamtoresponse-to-pipeuimessagestreamtoresponse.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-pipedatastreamtoresponse-to-pipeuimessagestreamtoresponse.test.ts)
- [`packages/codemod/src/test/rename-step-count-is.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-step-count-is.test.ts)
- [`packages/codemod/src/test/rename-system-to-instructions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-system-to-instructions.test.ts)
- [`packages/codemod/src/test/rename-text-embedding-to-embedding.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-text-embedding-to-embedding.test.ts)
- [`packages/codemod/src/test/rename-todatastreamresponse-to-touimessagestreamresponse.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-todatastreamresponse-to-touimessagestreamresponse.test.ts)
- [`packages/codemod/src/test/rename-tool-call-options-to-tool-execution-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-tool-call-options-to-tool-execution-options.test.ts)
- [`packages/codemod/src/test/rename-tool-parameters-to-inputschema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-tool-parameters-to-inputschema.test.ts)
- [`packages/codemod/src/test/rename-vertex-provider-metadata-key.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rename-vertex-provider-metadata-key.test.ts)
- [`packages/codemod/src/test/replace-anthropic-cache-creation-input-tokens.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-anthropic-cache-creation-input-tokens.test.ts)
- [`packages/codemod/src/test/replace-baseurl.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-baseurl.test.ts)
- [`packages/codemod/src/test/replace-cached-input-tokens.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-cached-input-tokens.test.ts)
- [`packages/codemod/src/test/replace-continuation-steps.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-continuation-steps.test.ts)
- [`packages/codemod/src/test/replace-datastream-to-uimessagestream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-datastream-to-uimessagestream.test.ts)
- [`packages/codemod/src/test/replace-experimental-output-with-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-experimental-output-with-output.test.ts)
- [`packages/codemod/src/test/replace-fal-snake-case.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-fal-snake-case.test.ts)
- [`packages/codemod/src/test/replace-image-message-part-with-file.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-image-message-part-with-file.test.ts)
- [`packages/codemod/src/test/replace-langchain-toaistream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-langchain-toaistream.test.ts)
- [`packages/codemod/src/test/replace-nanoid.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-nanoid.test.ts)
- [`packages/codemod/src/test/replace-reasoning-tokens.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-reasoning-tokens.test.ts)
- [`packages/codemod/src/test/replace-roundtrips-with-maxsteps.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-roundtrips-with-maxsteps.test.ts)
- [`packages/codemod/src/test/replace-textdelta-with-text.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-textdelta-with-text.test.ts)
- [`packages/codemod/src/test/replace-token-usage-types.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-token-usage-types.test.ts)
- [`packages/codemod/src/test/replace-usechat-api-with-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-usechat-api-with-transport.test.ts)
- [`packages/codemod/src/test/replace-usechat-input-with-state.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-usechat-input-with-state.test.ts)
- [`packages/codemod/src/test/replace-zod-import-with-v3.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/replace-zod-import-with-v3.test.ts)
- [`packages/codemod/src/test/require-createIdGenerator-size-argument.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/require-createIdGenerator-size-argument.test.ts)
- [`packages/codemod/src/test/restructure-file-stream-parts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/restructure-file-stream-parts.test.ts)
- [`packages/codemod/src/test/rewrite-framework-imports.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/rewrite-framework-imports.test.ts)
- [`packages/codemod/src/test/test-utils.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/test-utils.test.ts)
- [`packages/codemod/src/test/wrap-tomodeloutput-parameter.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/codemod/src/test/wrap-tomodeloutput-parameter.test.ts)

### `cohere (@ai-sdk/cohere@4.0.97)`

- [`packages/cohere/src/cohere-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/cohere-chat-language-model.test.ts)
- [`packages/cohere/src/cohere-chat-provider-metadata.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/cohere-chat-provider-metadata.test.ts)
- [`packages/cohere/src/cohere-citations.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/cohere-citations.test.ts)
- [`packages/cohere/src/cohere-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/cohere-embedding-model.test.ts)
- [`packages/cohere/src/cohere-model-capabilities.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/cohere-model-capabilities.test.ts)
- [`packages/cohere/src/cohere-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/cohere-prepare-tools.test.ts)
- [`packages/cohere/src/convert-to-cohere-chat-prompt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/convert-to-cohere-chat-prompt.test.ts)
- [`packages/cohere/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/lazy-schemas.test.ts)
- [`packages/cohere/src/reranking/cohere-reranking-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/reranking/cohere-reranking-model.test.ts)
- [`packages/cohere/src/transcription/cohere-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/cohere/src/transcription/cohere-transcription-model.test.ts)

### `deepgram (@ai-sdk/deepgram@3.1.66)`

- [`packages/deepgram/src/deepgram-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/deepgram-error.test.ts)
- [`packages/deepgram/src/deepgram-flux-streaming-transcription.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/deepgram-flux-streaming-transcription.test.ts)
- [`packages/deepgram/src/deepgram-model-catalog.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/deepgram-model-catalog.test.ts)
- [`packages/deepgram/src/deepgram-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/deepgram-speech-model.test.ts)
- [`packages/deepgram/src/deepgram-speech-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/deepgram-speech-stream.test.ts)
- [`packages/deepgram/src/deepgram-streaming-transcription.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/deepgram-streaming-transcription.test.ts)
- [`packages/deepgram/src/deepgram-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/deepgram-transcription-model.test.ts)
- [`packages/deepgram/src/deepgram-warning-text.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/deepgram-warning-text.test.ts)
- [`packages/deepgram/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepgram/src/lazy-schemas.test.ts)

### `deepinfra (@ai-sdk/deepinfra@3.0.107)`

- [`packages/deepinfra/src/deepinfra-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepinfra/src/deepinfra-chat-language-model.test.ts)
- [`packages/deepinfra/src/deepinfra-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepinfra/src/deepinfra-image-model.test.ts)
- [`packages/deepinfra/src/deepinfra-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepinfra/src/deepinfra-provider.test.ts)

### `deepseek (@ai-sdk/deepseek@3.0.98)`

- [`packages/deepseek/src/chat/convert-to-deepseek-chat-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/chat/convert-to-deepseek-chat-messages.test.ts)
- [`packages/deepseek/src/chat/convert-to-deepseek-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/chat/convert-to-deepseek-usage.test.ts)
- [`packages/deepseek/src/chat/deepseek-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/chat/deepseek-chat-language-model.test.ts)
- [`packages/deepseek/src/chat/deepseek-internal-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/chat/deepseek-internal-options.test.ts)
- [`packages/deepseek/src/chat/deepseek-lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/chat/deepseek-lazy-schemas.test.ts)
- [`packages/deepseek/src/chat/deepseek-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/chat/deepseek-prepare-tools.test.ts)
- [`packages/deepseek/src/chat/deepseek-raw-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/chat/deepseek-raw-usage.test.ts)
- [`packages/deepseek/src/chat/is-deepseek-v4-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/chat/is-deepseek-v4-model.test.ts)
- [`packages/deepseek/src/files/deepseek-files.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/files/deepseek-files.test.ts)
- [`packages/deepseek/src/responses/convert-to-deepseek-responses-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/responses/convert-to-deepseek-responses-input.test.ts)
- [`packages/deepseek/src/responses/deepseek-responses-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/deepseek/src/responses/deepseek-responses-language-model.test.ts)

### `devtools`

- [`packages/devtools/src/db.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/src/db.test.ts)
- [`packages/devtools/src/integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/src/integration.test.ts)
- [`packages/devtools/src/middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/src/middleware.test.ts)
- [`packages/devtools/src/serialize.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/src/serialize.test.ts)
- [`packages/devtools/src/viewer/client/media-components.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/src/viewer/client/media-components.test.ts)
- [`packages/devtools/src/viewer/client/media.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/src/viewer/client/media.test.ts)
- [`packages/devtools/src/viewer/client/theme.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/src/viewer/client/theme.test.ts)
- [`packages/devtools/src/viewer/server.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/src/viewer/server.test.ts)
- [`packages/devtools/tests/e2e/theme.e2e.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/devtools/tests/e2e/theme.e2e.test.ts)

### `elevenlabs (@ai-sdk/elevenlabs@3.0.97)`

- [`packages/elevenlabs/src/elevenlabs-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/elevenlabs/src/elevenlabs-error.test.ts)
- [`packages/elevenlabs/src/elevenlabs-model-capabilities.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/elevenlabs/src/elevenlabs-model-capabilities.test.ts)
- [`packages/elevenlabs/src/elevenlabs-music-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/elevenlabs/src/elevenlabs-music-response.test.ts)
- [`packages/elevenlabs/src/elevenlabs-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/elevenlabs/src/elevenlabs-speech-model.test.ts)
- [`packages/elevenlabs/src/elevenlabs-speech-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/elevenlabs/src/elevenlabs-speech-stream.test.ts)
- [`packages/elevenlabs/src/elevenlabs-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/elevenlabs/src/elevenlabs-transcription-model.test.ts)
- [`packages/elevenlabs/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/elevenlabs/src/lazy-schemas.test.ts)

### `examples/ai-e2e-next`

- [`examples/ai-e2e-next/app/api/chat/mcp-elicitation/respond/route.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-e2e-next/app/api/chat/mcp-elicitation/respond/route.test.ts)
- [`examples/ai-e2e-next/app/api/chat/mcp-with-auth/route.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-e2e-next/app/api/chat/mcp-with-auth/route.test.ts)
- [`examples/ai-e2e-next/app/api/chat/openai-local-shell/route.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-e2e-next/app/api/chat/openai-local-shell/route.test.ts)
- [`examples/ai-e2e-next/app/api/code-execution-files/container-download-routes.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-e2e-next/app/api/code-execution-files/container-download-routes.test.ts)
- [`examples/ai-e2e-next/app/api/code-execution-files/download-routes.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-e2e-next/app/api/code-execution-files/download-routes.test.ts)
- [`examples/ai-e2e-next/tests/websocket/chat.spec.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-e2e-next/tests/websocket/chat.spec.ts)

### `examples/ai-functions`

- [`examples/ai-functions/src/e2e/amazon-bedrock-anthropic.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/amazon-bedrock-anthropic.test.ts)
- [`examples/ai-functions/src/e2e/amazon-bedrock.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/amazon-bedrock.test.ts)
- [`examples/ai-functions/src/e2e/anthropic.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/anthropic.test.ts)
- [`examples/ai-functions/src/e2e/azure.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/azure.test.ts)
- [`examples/ai-functions/src/e2e/baseten.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/baseten.test.ts)
- [`examples/ai-functions/src/e2e/cerebras.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/cerebras.test.ts)
- [`examples/ai-functions/src/e2e/cohere.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/cohere.test.ts)
- [`examples/ai-functions/src/e2e/deepinfra.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/deepinfra.test.ts)
- [`examples/ai-functions/src/e2e/deepseek.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/deepseek.test.ts)
- [`examples/ai-functions/src/e2e/fireworks.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/fireworks.test.ts)
- [`examples/ai-functions/src/e2e/gateway.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/gateway.test.ts)
- [`examples/ai-functions/src/e2e/google-vertex-anthropic.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/google-vertex-anthropic.test.ts)
- [`examples/ai-functions/src/e2e/google-vertex.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/google-vertex.test.ts)
- [`examples/ai-functions/src/e2e/google.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/google.test.ts)
- [`examples/ai-functions/src/e2e/groq.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/groq.test.ts)
- [`examples/ai-functions/src/e2e/huggingface.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/huggingface.test.ts)
- [`examples/ai-functions/src/e2e/luma.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/luma.test.ts)
- [`examples/ai-functions/src/e2e/mistral.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/mistral.test.ts)
- [`examples/ai-functions/src/e2e/openai.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/openai.test.ts)
- [`examples/ai-functions/src/e2e/perplexity.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/perplexity.test.ts)
- [`examples/ai-functions/src/e2e/raw-chunks.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/raw-chunks.test.ts)
- [`examples/ai-functions/src/e2e/togetherai.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/togetherai.test.ts)
- [`examples/ai-functions/src/e2e/xai.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/e2e/xai.test.ts)
- [`examples/ai-functions/src/lib/anthropic-local-fs-memory-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/lib/anthropic-local-fs-memory-tool.test.ts)
- [`examples/ai-functions/src/lib/apply-patch-file-editor.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/lib/apply-patch-file-editor.test.ts)
- [`examples/ai-functions/src/lib/create-model-id-alias-fetch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/lib/create-model-id-alias-fetch.test.ts)
- [`examples/ai-functions/src/realtime/openai/live-relay-connection.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/realtime/openai/live-relay-connection.test.ts)
- [`examples/ai-functions/src/reproduction/guarded-fetch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/examples/ai-functions/src/reproduction/guarded-fetch.test.ts)

### `fal (@ai-sdk/fal@3.0.95)`

- [`packages/fal/src/fal-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fal/src/fal-error.test.ts)
- [`packages/fal/src/fal-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fal/src/fal-image-model.test.ts)
- [`packages/fal/src/fal-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fal/src/fal-provider.test.ts)
- [`packages/fal/src/fal-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fal/src/fal-speech-model.test.ts)
- [`packages/fal/src/fal-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fal/src/fal-transcription-model.test.ts)
- [`packages/fal/src/fal-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fal/src/fal-video-model.test.ts)
- [`packages/fal/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fal/src/lazy-schemas.test.ts)

### `fireworks (@ai-sdk/fireworks@3.0.109)`

- [`packages/fireworks/src/fireworks-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fireworks/src/fireworks-chat-language-model.test.ts)
- [`packages/fireworks/src/fireworks-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fireworks/src/fireworks-image-model.test.ts)
- [`packages/fireworks/src/fireworks-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fireworks/src/fireworks-provider.test.ts)

### `fish-audio (@ai-sdk/fish-audio@3.0.70)`

- [`packages/fish-audio/src/fish-audio-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fish-audio/src/fish-audio-error.test.ts)
- [`packages/fish-audio/src/fish-audio-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fish-audio/src/fish-audio-provider.test.ts)
- [`packages/fish-audio/src/fish-audio-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fish-audio/src/fish-audio-speech-model.test.ts)
- [`packages/fish-audio/src/fish-audio-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fish-audio/src/fish-audio-transcription-model.test.ts)
- [`packages/fish-audio/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/fish-audio/src/lazy-schemas.test.ts)

### `gateway (@ai-sdk/gateway@4.0.167)`

- [`packages/gateway/scripts/generate-model-settings.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/scripts/generate-model-settings.test.ts)
- [`packages/gateway/src/errors/as-gateway-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/errors/as-gateway-error.test.ts)
- [`packages/gateway/src/errors/create-gateway-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/errors/create-gateway-error.test.ts)
- [`packages/gateway/src/errors/extract-api-call-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/errors/extract-api-call-response.test.ts)
- [`packages/gateway/src/errors/gateway-error-types.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/errors/gateway-error-types.test.ts)
- [`packages/gateway/src/errors/parse-auth-method.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/errors/parse-auth-method.test.ts)
- [`packages/gateway/src/gateway-batch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-batch.test.ts)
- [`packages/gateway/src/gateway-byok-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-byok-telemetry.test.ts)
- [`packages/gateway/src/gateway-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-decision-model.test.ts)
- [`packages/gateway/src/gateway-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-embedding-model.test.ts)
- [`packages/gateway/src/gateway-extraction-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-extraction-model.test.ts)
- [`packages/gateway/src/gateway-fetch-metadata.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-fetch-metadata.test.ts)
- [`packages/gateway/src/gateway-generation-info.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-generation-info.test.ts)
- [`packages/gateway/src/gateway-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-image-model.test.ts)
- [`packages/gateway/src/gateway-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-language-model.test.ts)
- [`packages/gateway/src/gateway-model-catalog.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-model-catalog.test.ts)
- [`packages/gateway/src/gateway-model-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-model-options.test.ts)
- [`packages/gateway/src/gateway-provider-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-provider-options.test.ts)
- [`packages/gateway/src/gateway-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-provider.test.ts)
- [`packages/gateway/src/gateway-realtime-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-realtime-auth.test.ts)
- [`packages/gateway/src/gateway-realtime-model-live.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-realtime-model-live.test.ts)
- [`packages/gateway/src/gateway-realtime-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-realtime-model.test.ts)
- [`packages/gateway/src/gateway-reranking-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-reranking-model.test.ts)
- [`packages/gateway/src/gateway-speech-model-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-speech-model-stream.test.ts)
- [`packages/gateway/src/gateway-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-speech-model.test.ts)
- [`packages/gateway/src/gateway-spend-report.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-spend-report.test.ts)
- [`packages/gateway/src/gateway-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-transcription-model.test.ts)
- [`packages/gateway/src/gateway-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-video-model.test.ts)
- [`packages/gateway/src/gateway-webhook.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/gateway-webhook.test.ts)
- [`packages/gateway/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/lazy-schemas.test.ts)
- [`packages/gateway/src/redact-gateway-request-credentials.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/redact-gateway-request-credentials.test.ts)
- [`packages/gateway/src/tool/browserbase-fetch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/tool/browserbase-fetch.test.ts)
- [`packages/gateway/src/tool/browserbase-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/tool/browserbase-search.test.ts)
- [`packages/gateway/src/tool/deepseek-fetch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/tool/deepseek-fetch.test.ts)
- [`packages/gateway/src/tool/deepseek-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/tool/deepseek-search.test.ts)
- [`packages/gateway/src/tool/gateway-tool-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/tool/gateway-tool-error.test.ts)
- [`packages/gateway/src/tool/parallel-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/tool/parallel-search.test.ts)
- [`packages/gateway/src/tool/tako-contents.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/tool/tako-contents.test.ts)
- [`packages/gateway/src/tool/tako-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/tool/tako-search.test.ts)
- [`packages/gateway/src/vercel-environment.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gateway/src/vercel-environment.test.ts)

### `gladia (@ai-sdk/gladia@3.0.93)`

- [`packages/gladia/src/gladia-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gladia/src/gladia-error.test.ts)
- [`packages/gladia/src/gladia-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gladia/src/gladia-transcription-model.test.ts)
- [`packages/gladia/src/gladia-transcription-options-resolution.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gladia/src/gladia-transcription-options-resolution.test.ts)
- [`packages/gladia/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gladia/src/lazy-schemas.test.ts)

### `gmicloud (@ai-sdk/gmicloud@3.0.78)`

- [`packages/gmicloud/src/gmicloud-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gmicloud/src/gmicloud-chat-language-model.test.ts)
- [`packages/gmicloud/src/gmicloud-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gmicloud/src/gmicloud-error.test.ts)
- [`packages/gmicloud/src/gmicloud-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/gmicloud/src/gmicloud-provider.test.ts)

### `google (@ai-sdk/google@4.0.139)`

- [`packages/google/src/convert-google-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/convert-google-usage.test.ts)
- [`packages/google/src/convert-to-google-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/convert-to-google-messages.test.ts)
- [`packages/google/src/download-tool-result-files.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/download-tool-result-files.test.ts)
- [`packages/google/src/get-model-path.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/get-model-path.test.ts)
- [`packages/google/src/google-batch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-batch.test.ts)
- [`packages/google/src/google-decision.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-decision.test.ts)
- [`packages/google/src/google-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-embedding-model.test.ts)
- [`packages/google/src/google-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-error.test.ts)
- [`packages/google/src/google-extraction.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-extraction.test.ts)
- [`packages/google/src/google-file-inspection.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-file-inspection.test.ts)
- [`packages/google/src/google-files.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-files.test.ts)
- [`packages/google/src/google-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-image-model.test.ts)
- [`packages/google/src/google-json-accumulator.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-json-accumulator.test.ts)
- [`packages/google/src/google-language-model-stream-order.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-language-model-stream-order.test.ts)
- [`packages/google/src/google-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-language-model.test.ts)
- [`packages/google/src/google-model-capabilities.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-model-capabilities.test.ts)
- [`packages/google/src/google-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-prepare-tools.test.ts)
- [`packages/google/src/google-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-provider.test.ts)
- [`packages/google/src/google-speech-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-speech-input.test.ts)
- [`packages/google/src/google-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-speech-model.test.ts)
- [`packages/google/src/google-supported-file-url.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-supported-file-url.test.ts)
- [`packages/google/src/google-tool-choice-none.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-tool-choice-none.test.ts)
- [`packages/google/src/google-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-tools.test.ts)
- [`packages/google/src/google-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/google-video-model.test.ts)
- [`packages/google/src/interactions/build-google-interactions-stream-transform.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/build-google-interactions-stream-transform.test.ts)
- [`packages/google/src/interactions/convert-to-google-interactions-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/convert-to-google-interactions-input.test.ts)
- [`packages/google/src/interactions/extract-google-interactions-sources.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/extract-google-interactions-sources.test.ts)
- [`packages/google/src/interactions/google-interactions-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/google-interactions-language-model.test.ts)
- [`packages/google/src/interactions/map-google-interactions-finish-reason.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/map-google-interactions-finish-reason.test.ts)
- [`packages/google/src/interactions/parse-google-interactions-outputs.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/parse-google-interactions-outputs.test.ts)
- [`packages/google/src/interactions/poll-google-interactions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/poll-google-interactions.test.ts)
- [`packages/google/src/interactions/prepare-google-interactions-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/prepare-google-interactions-tools.test.ts)
- [`packages/google/src/interactions/stream-google-interactions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/interactions/stream-google-interactions.test.ts)
- [`packages/google/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/lazy-schemas.test.ts)
- [`packages/google/src/realtime/google-realtime-event-mapper.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/realtime/google-realtime-event-mapper.test.ts)
- [`packages/google/src/realtime/google-realtime-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/realtime/google-realtime-model.test.ts)
- [`packages/google/src/realtime/interactions/google-interactions-realtime-event-mapper.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/realtime/interactions/google-interactions-realtime-event-mapper.test.ts)
- [`packages/google/src/realtime/interactions/google-interactions-realtime-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/realtime/interactions/google-interactions-realtime-model.test.ts)
- [`packages/google/src/redact-google-tool-credentials.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/redact-google-tool-credentials.test.ts)
- [`packages/google/src/sanitize-response-json-schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/sanitize-response-json-schema.test.ts)
- [`packages/google/src/speech-translation/google-speech-translation-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/speech-translation/google-speech-translation-model.test.ts)
- [`packages/google/src/structured-output-with-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/structured-output-with-tools.test.ts)
- [`packages/google/src/transcription/google-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google/src/transcription/google-transcription-model.test.ts)

### `google-vertex (@ai-sdk/google-vertex@5.0.161)`

- [`packages/google-vertex/src/anthropic/edge/google-vertex-anthropic-provider-edge.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/anthropic/edge/google-vertex-anthropic-provider-edge.test.ts)
- [`packages/google-vertex/src/anthropic/google-vertex-anthropic-labels.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/anthropic/google-vertex-anthropic-labels.test.ts)
- [`packages/google-vertex/src/anthropic/google-vertex-anthropic-provider-node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/anthropic/google-vertex-anthropic-provider-node.test.ts)
- [`packages/google-vertex/src/anthropic/google-vertex-anthropic-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/anthropic/google-vertex-anthropic-provider.test.ts)
- [`packages/google-vertex/src/anthropic/google-vertex-anthropic-structured-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/anthropic/google-vertex-anthropic-structured-output.test.ts)
- [`packages/google-vertex/src/edge/google-vertex-auth-edge.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/edge/google-vertex-auth-edge.test.ts)
- [`packages/google-vertex/src/edge/google-vertex-provider-edge.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/edge/google-vertex-provider-edge.test.ts)
- [`packages/google-vertex/src/gemini-transcription/google-vertex-gemini-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/gemini-transcription/google-vertex-gemini-transcription-model.test.ts)
- [`packages/google-vertex/src/google-vertex-auth-google-auth-library.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-auth-google-auth-library.test.ts)
- [`packages/google-vertex/src/google-vertex-cloud-tts-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-cloud-tts-speech-model.test.ts)
- [`packages/google-vertex/src/google-vertex-download-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-download-auth.test.ts)
- [`packages/google-vertex/src/google-vertex-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-embedding-model.test.ts)
- [`packages/google-vertex/src/google-vertex-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-image-model.test.ts)
- [`packages/google-vertex/src/google-vertex-interactions-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-interactions-language-model.test.ts)
- [`packages/google-vertex/src/google-vertex-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-language-model.test.ts)
- [`packages/google-vertex/src/google-vertex-location-validation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-location-validation.test.ts)
- [`packages/google-vertex/src/google-vertex-provider-base.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-provider-base.test.ts)
- [`packages/google-vertex/src/google-vertex-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-provider.test.ts)
- [`packages/google-vertex/src/google-vertex-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-transcription-model.test.ts)
- [`packages/google-vertex/src/google-vertex-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/google-vertex-video-model.test.ts)
- [`packages/google-vertex/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/lazy-schemas.test.ts)
- [`packages/google-vertex/src/maas/edge/google-vertex-maas-provider-edge.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/maas/edge/google-vertex-maas-provider-edge.test.ts)
- [`packages/google-vertex/src/maas/google-vertex-maas-provider-node-download.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/maas/google-vertex-maas-provider-node-download.test.ts)
- [`packages/google-vertex/src/maas/google-vertex-maas-provider-node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/maas/google-vertex-maas-provider-node.test.ts)
- [`packages/google-vertex/src/maas/google-vertex-maas-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/maas/google-vertex-maas-provider.test.ts)
- [`packages/google-vertex/src/xai/edge/google-vertex-xai-provider-edge.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/xai/edge/google-vertex-xai-provider-edge.test.ts)
- [`packages/google-vertex/src/xai/google-vertex-xai-provider-node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/xai/google-vertex-xai-provider-node.test.ts)
- [`packages/google-vertex/src/xai/google-vertex-xai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/google-vertex/src/xai/google-vertex-xai-provider.test.ts)

### `groq (@ai-sdk/groq@4.0.95)`

- [`packages/groq/src/convert-groq-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/groq/src/convert-groq-usage.test.ts)
- [`packages/groq/src/convert-to-groq-chat-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/groq/src/convert-to-groq-chat-messages.test.ts)
- [`packages/groq/src/groq-chat-language-model-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/groq/src/groq-chat-language-model-options.test.ts)
- [`packages/groq/src/groq-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/groq/src/groq-chat-language-model.test.ts)
- [`packages/groq/src/groq-lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/groq/src/groq-lazy-schemas.test.ts)
- [`packages/groq/src/groq-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/groq/src/groq-prepare-tools.test.ts)
- [`packages/groq/src/groq-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/groq/src/groq-transcription-model.test.ts)
- [`packages/groq/src/structured-output-with-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/groq/src/structured-output-with-tools.test.ts)

### `harness`

- [`packages/harness/src/agent/create-harness-sandbox-template.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/create-harness-sandbox-template.test.ts)
- [`packages/harness/src/agent/get-harness-error-message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/get-harness-error-message.test.ts)
- [`packages/harness/src/agent/harness-agent-tool-approval-continuation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/harness-agent-tool-approval-continuation.test.ts)
- [`packages/harness/src/agent/harness-agent-tool-result-continuation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/harness-agent-tool-result-continuation.test.ts)
- [`packages/harness/src/agent/harness-agent.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/harness-agent.test.ts)
- [`packages/harness/src/agent/internal/bootstrap-recipe.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/bootstrap-recipe.test.ts)
- [`packages/harness/src/agent/internal/denied-tool-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/denied-tool-output.test.ts)
- [`packages/harness/src/agent/internal/on-bootstrap-marker.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/on-bootstrap-marker.test.ts)
- [`packages/harness/src/agent/internal/run-prompt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/run-prompt.test.ts)
- [`packages/harness/src/agent/internal/sandbox-bootstrap.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/sandbox-bootstrap.test.ts)
- [`packages/harness/src/agent/internal/strip-work-dir.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/strip-work-dir.test.ts)
- [`packages/harness/src/agent/internal/to-harness-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/to-harness-stream.test.ts)
- [`packages/harness/src/agent/internal/translate-stream-part.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/translate-stream-part.test.ts)
- [`packages/harness/src/agent/internal/turn-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/turn-telemetry.test.ts)
- [`packages/harness/src/agent/internal/validate-tool-call.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/internal/validate-tool-call.test.ts)
- [`packages/harness/src/agent/observability/file-reporter.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/observability/file-reporter.test.ts)
- [`packages/harness/src/agent/telemetry-integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/telemetry-integration.test.ts)
- [`packages/harness/src/agent/v2/durable-agent-registry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/durable-agent-registry.test.ts)
- [`packages/harness/src/agent/v2/harness-agent-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/harness-agent-session.test.ts)
- [`packages/harness/src/agent/v2/harness-agent.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/harness-agent.test.ts)
- [`packages/harness/src/agent/v2/in-memory-world.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/in-memory-world.test.ts)
- [`packages/harness/src/agent/v2/internal/bootstrap-sandbox.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/bootstrap-sandbox.test.ts)
- [`packages/harness/src/agent/v2/internal/builtin-tool-approval-policy.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/builtin-tool-approval-policy.test.ts)
- [`packages/harness/src/agent/v2/internal/builtin-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/builtin-tools.test.ts)
- [`packages/harness/src/agent/v2/internal/classify-drive-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/classify-drive-error.test.ts)
- [`packages/harness/src/agent/v2/internal/create-drive-context.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-drive-context.test.ts)
- [`packages/harness/src/agent/v2/internal/create-drive-lifecycle.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-drive-lifecycle.test.ts)
- [`packages/harness/src/agent/v2/internal/create-effect-function.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-effect-function.test.ts)
- [`packages/harness/src/agent/v2/internal/create-execute-tool-functions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-execute-tool-functions.test.ts)
- [`packages/harness/src/agent/v2/internal/create-finish-functions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-finish-functions.test.ts)
- [`packages/harness/src/agent/v2/internal/create-gate-builtin-tool-function.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-gate-builtin-tool-function.test.ts)
- [`packages/harness/src/agent/v2/internal/create-log.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-log.test.ts)
- [`packages/harness/src/agent/v2/internal/create-scoped-sandbox-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-scoped-sandbox-session.test.ts)
- [`packages/harness/src/agent/v2/internal/create-stop-when-tracker.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-stop-when-tracker.test.ts)
- [`packages/harness/src/agent/v2/internal/create-storage-encryption.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-storage-encryption.test.ts)
- [`packages/harness/src/agent/v2/internal/create-store.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-store.test.ts)
- [`packages/harness/src/agent/v2/internal/create-stream-writer.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/create-stream-writer.test.ts)
- [`packages/harness/src/agent/v2/internal/drive-process.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/drive-process.test.ts)
- [`packages/harness/src/agent/v2/internal/durable-agent-queue.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/durable-agent-queue.test.ts)
- [`packages/harness/src/agent/v2/internal/harness-stream-text-result.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/harness-stream-text-result.test.ts)
- [`packages/harness/src/agent/v2/internal/in-band-fence.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/in-band-fence.test.ts)
- [`packages/harness/src/agent/v2/internal/is-valid-harness-agent-log-event.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/is-valid-harness-agent-log-event.test.ts)
- [`packages/harness/src/agent/v2/internal/match-bash-command.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/match-bash-command.test.ts)
- [`packages/harness/src/agent/v2/internal/match-file-path-glob.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/match-file-path-glob.test.ts)
- [`packages/harness/src/agent/v2/internal/read-response-record-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/read-response-record-stream.test.ts)
- [`packages/harness/src/agent/v2/internal/report-turn-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/report-turn-telemetry.test.ts)
- [`packages/harness/src/agent/v2/internal/resolve-authentication.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/resolve-authentication.test.ts)
- [`packages/harness/src/agent/v2/internal/resolve-sandbox-canonical-paths.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/resolve-sandbox-canonical-paths.test.ts)
- [`packages/harness/src/agent/v2/internal/sandbox-lifecycle.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/sandbox-lifecycle.test.ts)
- [`packages/harness/src/agent/v2/internal/session-drives.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/session-drives.test.ts)
- [`packages/harness/src/agent/v2/internal/start-drive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/start-drive.test.ts)
- [`packages/harness/src/agent/v2/internal/step-performance.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/step-performance.test.ts)
- [`packages/harness/src/agent/v2/internal/tool-filtering.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/tool-filtering.test.ts)
- [`packages/harness/src/agent/v2/internal/translate-stream-part.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/translate-stream-part.test.ts)
- [`packages/harness/src/agent/v2/internal/user-message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/user-message.test.ts)
- [`packages/harness/src/agent/v2/internal/utils.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/utils.test.ts)
- [`packages/harness/src/agent/v2/internal/workflow-name.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/agent/v2/internal/workflow-name.test.ts)
- [`packages/harness/src/bridge/bridge-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/bridge/bridge-auth.test.ts)
- [`packages/harness/src/bridge/disk-replay.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/bridge/disk-replay.integration.test.ts)
- [`packages/harness/src/bridge/harness-bridge-capability-unsupported-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/bridge/harness-bridge-capability-unsupported-error.test.ts)
- [`packages/harness/src/bridge/index.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/bridge/index.test.ts)
- [`packages/harness/src/bridge/is-record.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/bridge/is-record.test.ts)
- [`packages/harness/src/bridge/is-write-protected-path.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/bridge/is-write-protected-path.test.ts)
- [`packages/harness/src/bridge/reconnect.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/bridge/reconnect.integration.test.ts)
- [`packages/harness/src/errors/harness-adapter-contract-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/errors/harness-adapter-contract-error.test.ts)
- [`packages/harness/src/errors/harness-cancellation-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/errors/harness-cancellation-error.test.ts)
- [`packages/harness/src/errors/harness-capability-unsupported-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/errors/harness-capability-unsupported-error.test.ts)
- [`packages/harness/src/errors/harness-effect-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/errors/harness-effect-error.test.ts)
- [`packages/harness/src/errors/harness-history-unavailable-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/errors/harness-history-unavailable-error.test.ts)
- [`packages/harness/src/errors/harness-invalid-drive-state-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/errors/harness-invalid-drive-state-error.test.ts)
- [`packages/harness/src/errors/harness-sandbox-authentication-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/errors/harness-sandbox-authentication-error.test.ts)
- [`packages/harness/src/next/discover-durable-agent-modules.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/next/discover-durable-agent-modules.test.ts)
- [`packages/harness/src/next/with-durable-harness-agent.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/next/with-durable-harness-agent.test.ts)
- [`packages/harness/src/utils/ai-gateway-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/ai-gateway-auth.test.ts)
- [`packages/harness/src/utils/authentication-environment.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/authentication-environment.test.ts)
- [`packages/harness/src/utils/bridge-asset.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/bridge-asset.test.ts)
- [`packages/harness/src/utils/bridge-auth-protocol.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/bridge-auth-protocol.test.ts)
- [`packages/harness/src/utils/bridge-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/bridge-auth.test.ts)
- [`packages/harness/src/utils/bridge-endpoint.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/bridge-endpoint.test.ts)
- [`packages/harness/src/utils/bridge-ready.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/bridge-ready.test.ts)
- [`packages/harness/src/utils/bridge-user-message-submitter.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/bridge-user-message-submitter.test.ts)
- [`packages/harness/src/utils/bridge-web-socket.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/bridge-web-socket.test.ts)
- [`packages/harness/src/utils/classify-disk-log.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/classify-disk-log.test.ts)
- [`packages/harness/src/utils/convert-harness-tool-model-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/convert-harness-tool-model-output.test.ts)
- [`packages/harness/src/utils/credential-forwarding.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/credential-forwarding.test.ts)
- [`packages/harness/src/utils/extract-harness-prompt-content.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/extract-harness-prompt-content.test.ts)
- [`packages/harness/src/utils/harness-state-directory-path.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/harness-state-directory-path.test.ts)
- [`packages/harness/src/utils/is-sandbox-write-protected-path.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/is-sandbox-write-protected-path.test.ts)
- [`packages/harness/src/utils/native-subscription/jwt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/native-subscription/jwt.test.ts)
- [`packages/harness/src/utils/native-subscription/linux-secret-service.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/native-subscription/linux-secret-service.test.ts)
- [`packages/harness/src/utils/native-subscription/macos-keychain.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/native-subscription/macos-keychain.test.ts)
- [`packages/harness/src/utils/native-subscription/should-resolve-native.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/native-subscription/should-resolve-native.test.ts)
- [`packages/harness/src/utils/native-subscription/windows-credential-manager.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/native-subscription/windows-credential-manager.test.ts)
- [`packages/harness/src/utils/normalize-harness-tool-model-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/normalize-harness-tool-model-output.test.ts)
- [`packages/harness/src/utils/oauth-access-token.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/oauth-access-token.test.ts)
- [`packages/harness/src/utils/os.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/os.test.ts)
- [`packages/harness/src/utils/resolve-sandbox-default-working-directory.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/resolve-sandbox-default-working-directory.test.ts)
- [`packages/harness/src/utils/sandbox-channel-keepalive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/sandbox-channel-keepalive.test.ts)
- [`packages/harness/src/utils/sandbox-channel.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/sandbox-channel.test.ts)
- [`packages/harness/src/utils/sandbox-credential-brokering.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/sandbox-credential-brokering.test.ts)
- [`packages/harness/src/utils/sandbox-home-dir.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/sandbox-home-dir.test.ts)
- [`packages/harness/src/utils/shell-quote.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/shell-quote.test.ts)
- [`packages/harness/src/utils/sleep.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/sleep.test.ts)
- [`packages/harness/src/utils/stop-previous-bridge.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/stop-previous-bridge.test.ts)
- [`packages/harness/src/utils/v2/format-tool-execution-value-text.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/v2/format-tool-execution-value-text.test.ts)
- [`packages/harness/src/utils/v2/glob-matcher.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/v2/glob-matcher.test.ts)
- [`packages/harness/src/utils/v2/harness-state-directory.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/v2/harness-state-directory.test.ts)
- [`packages/harness/src/utils/v2/list-mcp-tools-bounded.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/v2/list-mcp-tools-bounded.test.ts)
- [`packages/harness/src/utils/v2/map-reasoning-to-harness-effort.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/v2/map-reasoning-to-harness-effort.test.ts)
- [`packages/harness/src/utils/v2/merge-skills.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/v2/merge-skills.test.ts)
- [`packages/harness/src/utils/v2/read-work-dir-instructions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/v2/read-work-dir-instructions.test.ts)
- [`packages/harness/src/utils/v2/read-work-dir-skills.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/v2/read-work-dir-skills.test.ts)
- [`packages/harness/src/utils/write-instructions.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/write-instructions.test.ts)
- [`packages/harness/src/utils/write-protected-path-matching.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/write-protected-path-matching.test.ts)
- [`packages/harness/src/utils/write-skills.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/utils/write-skills.test.ts)
- [`packages/harness/src/v1/harness-v1-bridge-protocol.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/v1/harness-v1-bridge-protocol.test.ts)
- [`packages/harness/src/v1/harness-v1-questions-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/v1/harness-v1-questions-tool.test.ts)
- [`packages/harness/src/v1/harness-v1-stream-part.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/v1/harness-v1-stream-part.test.ts)
- [`packages/harness/src/v2/harness-v2-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/v2/harness-v2-usage.test.ts)
- [`packages/harness/src/vercel/create-durable-harness-agent-vercel-functions-config.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness/src/vercel/create-durable-harness-agent-vercel-functions-config.test.ts)

### `harness-acp`

- [`packages/harness-acp/src/acp-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/acp-auth.test.ts)
- [`packages/harness-acp/src/acp-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/acp-harness.test.ts)
- [`packages/harness-acp/src/v1/acp-v1-bootstrap.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/acp-v1-bootstrap.test.ts)
- [`packages/harness-acp/src/v1/acp-v1-lifecycle.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/acp-v1-lifecycle.test.ts)
- [`packages/harness-acp/src/v1/acp-v1-prompt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/acp-v1-prompt.test.ts)
- [`packages/harness-acp/src/v1/acp-v1-settings.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/acp-v1-settings.test.ts)
- [`packages/harness-acp/src/v1/acp-v1-skills.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/acp-v1-skills.test.ts)
- [`packages/harness-acp/src/v1/bridge/acp-diagnostics.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/acp-diagnostics.test.ts)
- [`packages/harness-acp/src/v1/bridge/acp-stream-capture.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/acp-stream-capture.test.ts)
- [`packages/harness-acp/src/v1/bridge/acp-v1-bridge-environment.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/acp-v1-bridge-environment.test.ts)
- [`packages/harness-acp/src/v1/bridge/agent-stderr-monitor.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/agent-stderr-monitor.test.ts)
- [`packages/harness-acp/src/v1/bridge/builtin-tool-approval.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/builtin-tool-approval.test.ts)
- [`packages/harness-acp/src/v1/bridge/canonical-json-fingerprint.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/canonical-json-fingerprint.test.ts)
- [`packages/harness-acp/src/v1/bridge/create-emit-stream-event.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/create-emit-stream-event.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-call-resolver.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-call-resolver.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-correlation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-correlation.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-mcp-definition.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-mcp-definition.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-mcp-http.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-mcp-http.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-mcp-server.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-mcp-server.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-mcp.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-mcp.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-relay-authorization.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-relay-authorization.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-relay-client.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-relay-client.test.ts)
- [`packages/harness-acp/src/v1/bridge/host-tool-relay.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/host-tool-relay.test.ts)
- [`packages/harness-acp/src/v1/bridge/index.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/index.test.ts)
- [`packages/harness-acp/src/v1/bridge/instruction-mapping.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/instruction-mapping.test.ts)
- [`packages/harness-acp/src/v1/bridge/merge-observed-tool-call.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/merge-observed-tool-call.test.ts)
- [`packages/harness-acp/src/v1/bridge/model-mapping.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/model-mapping.test.ts)
- [`packages/harness-acp/src/v1/bridge/permission-controller.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/permission-controller.test.ts)
- [`packages/harness-acp/src/v1/bridge/permission-mode.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/permission-mode.test.ts)
- [`packages/harness-acp/src/v1/bridge/profile-values.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/profile-values.test.ts)
- [`packages/harness-acp/src/v1/bridge/protocol-configuration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/protocol-configuration.test.ts)
- [`packages/harness-acp/src/v1/bridge/recovered-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/recovered-session.test.ts)
- [`packages/harness-acp/src/v1/bridge/refresh-host-tool-catalog.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/refresh-host-tool-catalog.test.ts)
- [`packages/harness-acp/src/v1/bridge/resolve-acp-model-id.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/resolve-acp-model-id.test.ts)
- [`packages/harness-acp/src/v1/bridge/session-lifecycle.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/session-lifecycle.test.ts)
- [`packages/harness-acp/src/v1/bridge/stream-translator.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-acp/src/v1/bridge/stream-translator.test.ts)

### `harness-ai-sdk`

- [`packages/harness-ai-sdk/src/ai-sdk-compaction.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/ai-sdk-compaction.test.ts)
- [`packages/harness-ai-sdk/src/ai-sdk-drive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/ai-sdk-drive.test.ts)
- [`packages/harness-ai-sdk/src/ai-sdk-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/ai-sdk-harness.test.ts)
- [`packages/harness-ai-sdk/src/ai-sdk-log-state.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/ai-sdk-log-state.test.ts)
- [`packages/harness-ai-sdk/src/ai-sdk-rejected-tool-calls.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/ai-sdk-rejected-tool-calls.test.ts)
- [`packages/harness-ai-sdk/src/ai-sdk-skills.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/ai-sdk-skills.test.ts)
- [`packages/harness-ai-sdk/src/builtin-tools/builtin-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/builtin-tools/builtin-tools.test.ts)
- [`packages/harness-ai-sdk/src/builtin-tools/file-tool-paths.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/builtin-tools/file-tool-paths.test.ts)
- [`packages/harness-ai-sdk/src/builtin-tools/tool-search-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-ai-sdk/src/builtin-tools/tool-search-tool.test.ts)

### `harness-claude-code`

- [`packages/harness-claude-code/src/claude-code-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-auth.test.ts)
- [`packages/harness-claude-code/src/claude-code-binary.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-binary.test.ts)
- [`packages/harness-claude-code/src/claude-code-builtin-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-builtin-tools.test.ts)
- [`packages/harness-claude-code/src/claude-code-drive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-drive.test.ts)
- [`packages/harness-claude-code/src/claude-code-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-harness.test.ts)
- [`packages/harness-claude-code/src/claude-code-host-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-host-tools.test.ts)
- [`packages/harness-claude-code/src/claude-code-mcp.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-mcp.test.ts)
- [`packages/harness-claude-code/src/claude-code-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-messages.test.ts)
- [`packages/harness-claude-code/src/claude-code-process.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-process.test.ts)
- [`packages/harness-claude-code/src/claude-code-question-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-question-tool.test.ts)
- [`packages/harness-claude-code/src/claude-code-stream-parts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-claude-code/src/claude-code-stream-parts.test.ts)

### `harness-cline`

- [`packages/harness-cline/src/cline-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-auth.test.ts)
- [`packages/harness-cline/src/cline-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-harness.test.ts)
- [`packages/harness-cline/src/cline-mcp.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-mcp.test.ts)
- [`packages/harness-cline/src/cline-remote-ops.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-remote-ops.test.ts)
- [`packages/harness-cline/src/cline-resume-state.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-resume-state.test.ts)
- [`packages/harness-cline/src/cline-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-session.test.ts)
- [`packages/harness-cline/src/cline-skills.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-skills.test.ts)
- [`packages/harness-cline/src/cline-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-tools.test.ts)
- [`packages/harness-cline/src/cline-translate.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-translate.test.ts)
- [`packages/harness-cline/src/cline-utils.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cline/src/cline-utils.test.ts)

### `harness-codex`

- [`packages/harness-codex/src/codex-app-server.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-app-server.test.ts)
- [`packages/harness-codex/src/codex-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-auth.test.ts)
- [`packages/harness-codex/src/codex-background-work.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-background-work.test.ts)
- [`packages/harness-codex/src/codex-binary.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-binary.test.ts)
- [`packages/harness-codex/src/codex-builtin-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-builtin-tools.test.ts)
- [`packages/harness-codex/src/codex-command.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-command.test.ts)
- [`packages/harness-codex/src/codex-drive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-drive.test.ts)
- [`packages/harness-codex/src/codex-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-harness.test.ts)
- [`packages/harness-codex/src/codex-host-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-host-tools.test.ts)
- [`packages/harness-codex/src/codex-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-input.test.ts)
- [`packages/harness-codex/src/codex-mcp.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-mcp.test.ts)
- [`packages/harness-codex/src/codex-question-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-question-tool.test.ts)
- [`packages/harness-codex/src/codex-stream-parts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-codex/src/codex-stream-parts.test.ts)

### `harness-cursor`

- [`packages/harness-cursor/src/cursor-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cursor/src/cursor-harness.test.ts)
- [`packages/harness-cursor/src/cursor-subscription.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-cursor/src/cursor-subscription.test.ts)

### `harness-deepagents`

- [`packages/harness-deepagents/src/bridge/approvals.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/approvals.test.ts)
- [`packages/harness-deepagents/src/bridge/create-emit-stream-event.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/create-emit-stream-event.test.ts)
- [`packages/harness-deepagents/src/bridge/index.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/index.test.ts)
- [`packages/harness-deepagents/src/bridge/json-schema-to-zod.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/json-schema-to-zod.test.ts)
- [`packages/harness-deepagents/src/bridge/local-shell-backend.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/local-shell-backend.test.ts)
- [`packages/harness-deepagents/src/bridge/mcp-tool-errors.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/mcp-tool-errors.integration.test.ts)
- [`packages/harness-deepagents/src/bridge/mcp-tool-errors.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/mcp-tool-errors.test.ts)
- [`packages/harness-deepagents/src/bridge/permission-paths.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/permission-paths.test.ts)
- [`packages/harness-deepagents/src/bridge/persistent-memory-saver.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/persistent-memory-saver.test.ts)
- [`packages/harness-deepagents/src/bridge/repository-resources.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/repository-resources.test.ts)
- [`packages/harness-deepagents/src/bridge/tool-filtering.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/bridge/tool-filtering.test.ts)
- [`packages/harness-deepagents/src/deepagents-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/deepagents-auth.test.ts)
- [`packages/harness-deepagents/src/deepagents-bridge-protocol.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/deepagents-bridge-protocol.test.ts)
- [`packages/harness-deepagents/src/deepagents-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-deepagents/src/deepagents-harness.test.ts)

### `harness-fx`

- [`packages/harness-fx/src/fx-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-auth.test.ts)
- [`packages/harness-fx/src/fx-builtin-tool-specs.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-builtin-tool-specs.test.ts)
- [`packages/harness-fx/src/fx-drive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-drive.test.ts)
- [`packages/harness-fx/src/fx-engine-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-engine-tools.test.ts)
- [`packages/harness-fx/src/fx-file-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-file-tools.test.ts)
- [`packages/harness-fx/src/fx-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-harness.test.ts)
- [`packages/harness-fx/src/fx-log-state.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-log-state.test.ts)
- [`packages/harness-fx/src/fx-mcp.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-mcp.test.ts)
- [`packages/harness-fx/src/fx-model-response.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-model-response.test.ts)
- [`packages/harness-fx/src/fx-model-runtime.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-model-runtime.test.ts)
- [`packages/harness-fx/src/fx-sandbox-home.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-sandbox-home.test.ts)
- [`packages/harness-fx/src/fx-sandbox-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-sandbox-output.test.ts)
- [`packages/harness-fx/src/fx-search-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-search-tools.test.ts)
- [`packages/harness-fx/src/fx-shell-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-shell-tool.test.ts)
- [`packages/harness-fx/src/fx-sse.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-sse.test.ts)
- [`packages/harness-fx/src/fx-stream-parts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-stream-parts.test.ts)
- [`packages/harness-fx/src/fx-tool-results.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-tool-results.test.ts)
- [`packages/harness-fx/src/fx-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-fx/src/fx-usage.test.ts)

### `harness-github-copilot`

- [`packages/harness-github-copilot/src/github-copilot-gateway-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-github-copilot/src/github-copilot-gateway-model.test.ts)
- [`packages/harness-github-copilot/src/github-copilot-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-github-copilot/src/github-copilot-harness.test.ts)
- [`packages/harness-github-copilot/src/github-copilot-subscription.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-github-copilot/src/github-copilot-subscription.test.ts)

### `harness-grok-build`

- [`packages/harness-grok-build/src/grok-build-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-grok-build/src/grok-build-harness.test.ts)
- [`packages/harness-grok-build/src/grok-build-question-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-grok-build/src/grok-build-question-tool.test.ts)
- [`packages/harness-grok-build/src/grok-build-subscription.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-grok-build/src/grok-build-subscription.test.ts)

### `harness-opencode`

- [`packages/harness-opencode/src/opencode-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-opencode/src/opencode-auth.test.ts)
- [`packages/harness-opencode/src/opencode-drive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-opencode/src/opencode-drive.test.ts)
- [`packages/harness-opencode/src/opencode-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-opencode/src/opencode-harness.test.ts)
- [`packages/harness-opencode/src/opencode-question-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-opencode/src/opencode-question-tool.test.ts)
- [`packages/harness-opencode/src/opencode-sandbox.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-opencode/src/opencode-sandbox.test.ts)
- [`packages/harness-opencode/src/opencode-shell-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-opencode/src/opencode-shell-tool.test.ts)

### `harness-pi`

- [`packages/harness-pi/src/pi-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-auth.test.ts)
- [`packages/harness-pi/src/pi-bash-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-bash-tool.test.ts)
- [`packages/harness-pi/src/pi-builtin-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-builtin-tools.test.ts)
- [`packages/harness-pi/src/pi-drive.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-drive.test.ts)
- [`packages/harness-pi/src/pi-grep-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-grep-tool.test.ts)
- [`packages/harness-pi/src/pi-harness.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-harness.test.ts)
- [`packages/harness-pi/src/pi-log-state.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-log-state.test.ts)
- [`packages/harness-pi/src/pi-mcp.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-mcp.test.ts)
- [`packages/harness-pi/src/pi-model-runtime.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-model-runtime.test.ts)
- [`packages/harness-pi/src/pi-read-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-read-tool.test.ts)
- [`packages/harness-pi/src/pi-sandbox-operations.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-sandbox-operations.test.ts)
- [`packages/harness-pi/src/pi-stream-parts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-stream-parts.test.ts)
- [`packages/harness-pi/src/pi-system-prompt.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-system-prompt.test.ts)
- [`packages/harness-pi/src/pi-tool-results.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-tool-results.test.ts)
- [`packages/harness-pi/src/pi-tool-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-tool-search.test.ts)
- [`packages/harness-pi/src/pi-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/harness-pi/src/pi-usage.test.ts)

### `heygen (@ai-sdk/heygen@3.0.36)`

- [`packages/heygen/src/heygen-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/heygen/src/heygen-decision-model.test.ts)
- [`packages/heygen/src/heygen-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/heygen/src/heygen-provider.test.ts)
- [`packages/heygen/src/heygen-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/heygen/src/heygen-video-model.test.ts)
- [`packages/heygen/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/heygen/src/lazy-schemas.test.ts)

### `huggingface (@ai-sdk/huggingface@2.0.107)`

- [`packages/huggingface/src/huggingface-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/huggingface/src/huggingface-provider.test.ts)
- [`packages/huggingface/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/huggingface/src/lazy-schemas.test.ts)
- [`packages/huggingface/src/responses/huggingface-responses-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/huggingface/src/responses/huggingface-responses-language-model.test.ts)

### `hume (@ai-sdk/hume@3.0.92)`

- [`packages/hume/src/hume-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/hume/src/hume-error.test.ts)
- [`packages/hume/src/hume-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/hume/src/hume-speech-model.test.ts)
- [`packages/hume/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/hume/src/lazy-schemas.test.ts)

### `inworld (@ai-sdk/inworld@3.0.1)`

- [`packages/inworld/src/inworld-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/inworld/src/inworld-error.test.ts)
- [`packages/inworld/src/inworld-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/inworld/src/inworld-provider.test.ts)
- [`packages/inworld/src/inworld-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/inworld/src/inworld-speech-model.test.ts)
- [`packages/inworld/src/inworld-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/inworld/src/inworld-transcription-model.test.ts)
- [`packages/inworld/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/inworld/src/lazy-schemas.test.ts)

### `klingai (@ai-sdk/klingai@4.0.96)`

- [`packages/klingai/src/klingai-auth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/klingai/src/klingai-auth.test.ts)
- [`packages/klingai/src/klingai-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/klingai/src/klingai-image-model.test.ts)
- [`packages/klingai/src/klingai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/klingai/src/klingai-provider.test.ts)
- [`packages/klingai/src/klingai-v4-video.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/klingai/src/klingai-v4-video.test.ts)
- [`packages/klingai/src/klingai-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/klingai/src/klingai-video-model.test.ts)
- [`packages/klingai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/klingai/src/lazy-schemas.test.ts)

### `langchain`

- [`packages/langchain/src/adapter.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/langchain/src/adapter.test.ts)
- [`packages/langchain/src/stream-callbacks.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/langchain/src/stream-callbacks.test.ts)
- [`packages/langchain/src/transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/langchain/src/transport.test.ts)
- [`packages/langchain/src/utils.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/langchain/src/utils.test.ts)

### `liquid (@ai-sdk/liquid@3.0.10)`

- [`packages/liquid/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/liquid/src/lazy-schemas.test.ts)
- [`packages/liquid/src/liquid-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/liquid/src/liquid-decision-model.test.ts)
- [`packages/liquid/src/liquid-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/liquid/src/liquid-provider.test.ts)

### `llamaindex`

- [`packages/llamaindex/src/llamaindex-adapter.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/llamaindex/src/llamaindex-adapter.test.ts)

### `luma (@ai-sdk/luma@3.0.95)`

- [`packages/luma/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/luma/src/lazy-schemas.test.ts)
- [`packages/luma/src/luma-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/luma/src/luma-image-model.test.ts)
- [`packages/luma/src/luma-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/luma/src/luma-provider.test.ts)

### `mcp (@ai-sdk/mcp@2.0.115)`

- [`packages/mcp/src/index.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/index.test.ts)
- [`packages/mcp/src/tool/create-mcp-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/create-mcp-tools.test.ts)
- [`packages/mcp/src/tool/json-rpc-message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/json-rpc-message.test.ts)
- [`packages/mcp/src/tool/mcp-app-fingerprint.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-app-fingerprint.test.ts)
- [`packages/mcp/src/tool/mcp-apps.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-apps.test.ts)
- [`packages/mcp/src/tool/mcp-client.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-client.test.ts)
- [`packages/mcp/src/tool/mcp-event-webhook.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-event-webhook.test.ts)
- [`packages/mcp/src/tool/mcp-events-adapter-creation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-events-adapter-creation.test.ts)
- [`packages/mcp/src/tool/mcp-events-adapter.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-events-adapter.test.ts)
- [`packages/mcp/src/tool/mcp-events.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-events.test.ts)
- [`packages/mcp/src/tool/mcp-http-headers.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-http-headers.test.ts)
- [`packages/mcp/src/tool/mcp-http-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-http-transport.test.ts)
- [`packages/mcp/src/tool/mcp-input-required.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-input-required.test.ts)
- [`packages/mcp/src/tool/mcp-sse-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-sse-transport.test.ts)
- [`packages/mcp/src/tool/mcp-stdio/create-child-process.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-stdio/create-child-process.test.ts)
- [`packages/mcp/src/tool/mcp-stdio/get-environment.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-stdio/get-environment.test.ts)
- [`packages/mcp/src/tool/mcp-stdio/mcp-stdio-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/mcp-stdio/mcp-stdio-transport.test.ts)
- [`packages/mcp/src/tool/oauth-credential-invalidation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/oauth-credential-invalidation.test.ts)
- [`packages/mcp/src/tool/oauth-discovery-runtime.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/oauth-discovery-runtime.test.ts)
- [`packages/mcp/src/tool/oauth.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/oauth.test.ts)
- [`packages/mcp/src/tool/types.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/types.test.ts)
- [`packages/mcp/src/tool/webmcp-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/tool/webmcp-transport.test.ts)
- [`packages/mcp/src/util/oauth.util.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mcp/src/util/oauth.util.test.ts)

### `meta (@ai-sdk/meta@3.0.10)`

- [`packages/meta/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/meta/src/lazy-schemas.test.ts)
- [`packages/meta/src/meta-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/meta/src/meta-image-model.test.ts)
- [`packages/meta/src/meta-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/meta/src/meta-provider.test.ts)
- [`packages/meta/src/meta-responses-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/meta/src/meta-responses-language-model.test.ts)
- [`packages/meta/src/meta-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/meta/src/meta-video-model.test.ts)
- [`packages/meta/src/prepare-meta-responses-call-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/meta/src/prepare-meta-responses-call-options.test.ts)
- [`packages/meta/src/realtime/meta-realtime-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/meta/src/realtime/meta-realtime-model.test.ts)

### `minimax (@ai-sdk/minimax@3.0.97)`

- [`packages/minimax/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/minimax/src/lazy-schemas.test.ts)
- [`packages/minimax/src/minimax-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/minimax/src/minimax-chat-language-model.test.ts)
- [`packages/minimax/src/minimax-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/minimax/src/minimax-image-model.test.ts)
- [`packages/minimax/src/minimax-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/minimax/src/minimax-provider.test.ts)
- [`packages/minimax/src/minimax-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/minimax/src/minimax-video-model.test.ts)

### `mistral (@ai-sdk/mistral@4.0.99)`

- [`packages/mistral/src/convert-mistral-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/convert-mistral-usage.test.ts)
- [`packages/mistral/src/convert-to-mistral-chat-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/convert-to-mistral-chat-messages.test.ts)
- [`packages/mistral/src/convert-to-mistral-conversation-inputs.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/convert-to-mistral-conversation-inputs.test.ts)
- [`packages/mistral/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/lazy-schemas.test.ts)
- [`packages/mistral/src/map-mistral-finish-reason.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/map-mistral-finish-reason.test.ts)
- [`packages/mistral/src/mistral-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-chat-language-model.test.ts)
- [`packages/mistral/src/mistral-conversation-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-conversation-language-model.test.ts)
- [`packages/mistral/src/mistral-conversation-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-conversation-prepare-tools.test.ts)
- [`packages/mistral/src/mistral-embedding-model-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-embedding-model-options.test.ts)
- [`packages/mistral/src/mistral-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-embedding-model.test.ts)
- [`packages/mistral/src/mistral-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-prepare-tools.test.ts)
- [`packages/mistral/src/mistral-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-speech-model.test.ts)
- [`packages/mistral/src/mistral-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-transcription-model.test.ts)
- [`packages/mistral/src/mistral-transcription-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/mistral-transcription-stream.test.ts)
- [`packages/mistral/src/realtime/mistral-realtime-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/realtime/mistral-realtime-model.test.ts)
- [`packages/mistral/src/realtime/mistral-realtime-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/mistral/src/realtime/mistral-realtime-transport.test.ts)

### `moonshotai (@ai-sdk/moonshotai@3.0.104)`

- [`packages/moonshotai/src/convert-moonshotai-chat-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/moonshotai/src/convert-moonshotai-chat-usage.test.ts)
- [`packages/moonshotai/src/convert-to-moonshotai-chat-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/moonshotai/src/convert-to-moonshotai-chat-messages.test.ts)
- [`packages/moonshotai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/moonshotai/src/lazy-schemas.test.ts)
- [`packages/moonshotai/src/moonshotai-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/moonshotai/src/moonshotai-chat-language-model.test.ts)
- [`packages/moonshotai/src/moonshotai-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/moonshotai/src/moonshotai-prepare-tools.test.ts)
- [`packages/moonshotai/src/moonshotai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/moonshotai/src/moonshotai-provider.test.ts)
- [`packages/moonshotai/src/normalize-json-schema-for-mfjs.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/moonshotai/src/normalize-json-schema-for-mfjs.test.ts)

### `open-responses (@ai-sdk/open-responses@2.0.99)`

- [`packages/open-responses/src/open-responses-extension.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/open-responses/src/open-responses-extension.test.ts)
- [`packages/open-responses/src/open-responses-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/open-responses/src/open-responses-provider.test.ts)
- [`packages/open-responses/src/responses/convert-to-open-responses-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/open-responses/src/responses/convert-to-open-responses-input.test.ts)
- [`packages/open-responses/src/responses/map-open-responses-finish-reason.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/open-responses/src/responses/map-open-responses-finish-reason.test.ts)
- [`packages/open-responses/src/responses/open-responses-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/open-responses/src/responses/open-responses-language-model.test.ts)

### `openai (@ai-sdk/openai@4.0.134)`

- [`packages/openai/src/chat/convert-openai-chat-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/chat/convert-openai-chat-usage.test.ts)
- [`packages/openai/src/chat/convert-to-openai-chat-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/chat/convert-to-openai-chat-messages.test.ts)
- [`packages/openai/src/chat/openai-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/chat/openai-chat-language-model.test.ts)
- [`packages/openai/src/chat/openai-chat-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/chat/openai-chat-prepare-tools.test.ts)
- [`packages/openai/src/completion/openai-completion-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/completion/openai-completion-language-model.test.ts)
- [`packages/openai/src/embedding/openai-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/embedding/openai-embedding-model.test.ts)
- [`packages/openai/src/files/openai-files.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/files/openai-files.test.ts)
- [`packages/openai/src/image/openai-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/image/openai-image-model.test.ts)
- [`packages/openai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/lazy-schemas.test.ts)
- [`packages/openai/src/live/openai-live-event-mapper.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/live/openai-live-event-mapper.test.ts)
- [`packages/openai/src/live/openai-live-session-config.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/live/openai-live-session-config.test.ts)
- [`packages/openai/src/live/openai-realtime-model-live.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/live/openai-realtime-model-live.test.ts)
- [`packages/openai/src/normalize-openai-json-schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/normalize-openai-json-schema.test.ts)
- [`packages/openai/src/openai-batch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/openai-batch.test.ts)
- [`packages/openai/src/openai-decision.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/openai-decision.test.ts)
- [`packages/openai/src/openai-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/openai-error.test.ts)
- [`packages/openai/src/openai-extraction.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/openai-extraction.test.ts)
- [`packages/openai/src/openai-forward-compatible-defaults.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/openai-forward-compatible-defaults.test.ts)
- [`packages/openai/src/openai-language-model-capabilities.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/openai-language-model-capabilities.test.ts)
- [`packages/openai/src/openai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/openai-provider.test.ts)
- [`packages/openai/src/openai-stream-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/openai-stream-error.test.ts)
- [`packages/openai/src/realtime/openai-realtime-event-mapper.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/realtime/openai-realtime-event-mapper.test.ts)
- [`packages/openai/src/realtime/openai-realtime-factory.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/realtime/openai-realtime-factory.test.ts)
- [`packages/openai/src/realtime/openai-realtime-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/realtime/openai-realtime-model.test.ts)
- [`packages/openai/src/remove-unsupported-prompt-cache-breakpoints.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/remove-unsupported-prompt-cache-breakpoints.test.ts)
- [`packages/openai/src/responses/convert-to-openai-responses-input-tool-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/convert-to-openai-responses-input-tool-search.test.ts)
- [`packages/openai/src/responses/convert-to-openai-responses-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/convert-to-openai-responses-input.test.ts)
- [`packages/openai/src/responses/expand-parallel-tool-call.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/expand-parallel-tool-call.test.ts)
- [`packages/openai/src/responses/openai-responses-api.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-api.test.ts)
- [`packages/openai/src/responses/openai-responses-audio.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-audio.test.ts)
- [`packages/openai/src/responses/openai-responses-computer.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-computer.test.ts)
- [`packages/openai/src/responses/openai-responses-input-transformations.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-input-transformations.test.ts)
- [`packages/openai/src/responses/openai-responses-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-language-model.test.ts)
- [`packages/openai/src/responses/openai-responses-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-prepare-tools.test.ts)
- [`packages/openai/src/responses/openai-responses-prompt-cache-diagnostics.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-prompt-cache-diagnostics.test.ts)
- [`packages/openai/src/responses/openai-responses-reasoning-effort-update.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-reasoning-effort-update.test.ts)
- [`packages/openai/src/responses/openai-responses-text-format-update.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-text-format-update.test.ts)
- [`packages/openai/src/responses/openai-responses-video.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/responses/openai-responses-video.test.ts)
- [`packages/openai/src/skills/openai-skills.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/skills/openai-skills.test.ts)
- [`packages/openai/src/speech-translation/openai-speech-translation-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/speech-translation/openai-speech-translation-model.test.ts)
- [`packages/openai/src/speech/openai-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/speech/openai-speech-model.test.ts)
- [`packages/openai/src/transcription/openai-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai/src/transcription/openai-transcription-model.test.ts)

### `openai-compatible (@ai-sdk/openai-compatible@3.0.105)`

- [`packages/openai-compatible/src/chat/convert-openai-compatible-chat-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/chat/convert-openai-compatible-chat-usage.test.ts)
- [`packages/openai-compatible/src/chat/convert-to-openai-compatible-chat-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/chat/convert-to-openai-compatible-chat-messages.test.ts)
- [`packages/openai-compatible/src/chat/openai-compatible-chat-content-array.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/chat/openai-compatible-chat-content-array.test.ts)
- [`packages/openai-compatible/src/chat/openai-compatible-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/chat/openai-compatible-chat-language-model.test.ts)
- [`packages/openai-compatible/src/chat/openai-compatible-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/chat/openai-compatible-prepare-tools.test.ts)
- [`packages/openai-compatible/src/completion/openai-compatible-completion-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/completion/openai-compatible-completion-language-model.test.ts)
- [`packages/openai-compatible/src/embedding/openai-compatible-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/embedding/openai-compatible-embedding-model.test.ts)
- [`packages/openai-compatible/src/image/openai-compatible-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/image/openai-compatible-image-model.test.ts)
- [`packages/openai-compatible/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/lazy-schemas.test.ts)
- [`packages/openai-compatible/src/openai-compatible-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/openai-compatible-provider.test.ts)
- [`packages/openai-compatible/src/utils/to-camel-case.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/openai-compatible/src/utils/to-camel-case.test.ts)

### `otel`

- [`packages/otel/src/finish-reason-status.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/finish-reason-status.test.ts)
- [`packages/otel/src/gen-ai-format-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/gen-ai-format-messages.test.ts)
- [`packages/otel/src/legacy-open-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/legacy-open-telemetry.test.ts)
- [`packages/otel/src/open-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/open-telemetry.test.ts)
- [`packages/otel/src/record-span.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/record-span.test.ts)
- [`packages/otel/src/redact-tool-definition.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/redact-tool-definition.test.ts)
- [`packages/otel/src/sanitize-attribute-value.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/sanitize-attribute-value.test.ts)
- [`packages/otel/src/select-attributes.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/select-attributes.test.ts)
- [`packages/otel/src/select-telemetry-attributes.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/select-telemetry-attributes.test.ts)
- [`packages/otel/src/server-attributes.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/server-attributes.test.ts)
- [`packages/otel/src/stringify-for-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/stringify-for-telemetry.test.ts)
- [`packages/otel/src/tool-credential-redaction.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/otel/src/tool-credential-redaction.test.ts)

### `parallel (@ai-sdk/parallel@3.0.20)`

- [`packages/parallel/src/parallel-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/parallel/src/parallel-decision-model.test.ts)

### `perplexity (@ai-sdk/perplexity@5.0.47)`

- [`packages/perplexity/src/convert-perplexity-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/perplexity/src/convert-perplexity-usage.test.ts)
- [`packages/perplexity/src/convert-to-perplexity-decision-state.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/perplexity/src/convert-to-perplexity-decision-state.test.ts)
- [`packages/perplexity/src/convert-to-perplexity-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/perplexity/src/convert-to-perplexity-input.test.ts)
- [`packages/perplexity/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/perplexity/src/lazy-schemas.test.ts)
- [`packages/perplexity/src/perplexity-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/perplexity/src/perplexity-decision-model.test.ts)
- [`packages/perplexity/src/perplexity-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/perplexity/src/perplexity-embedding-model.test.ts)
- [`packages/perplexity/src/perplexity-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/perplexity/src/perplexity-language-model.test.ts)

### `policy-opa`

- [`packages/policy-opa/examples/git-in-bash/parse-git-invocation.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/examples/git-in-bash/parse-git-invocation.test.ts)
- [`packages/policy-opa/src/opa/http-policy-client.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/opa/http-policy-client.test.ts)
- [`packages/policy-opa/src/opa/normalize-opa-decision.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/opa/normalize-opa-decision.test.ts)
- [`packages/policy-opa/src/opa/opa-capability-middleware.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/opa/opa-capability-middleware.test.ts)
- [`packages/policy-opa/src/opa/opa-policy.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/opa/opa-policy.integration.test.ts)
- [`packages/policy-opa/src/opa/opa-policy.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/opa/opa-policy.test.ts)
- [`packages/policy-opa/src/opa/wasm-policy-client.evaluate.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/opa/wasm-policy-client.evaluate.test.ts)
- [`packages/policy-opa/src/opa/wasm-policy-client.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/opa/wasm-policy-client.test.ts)
- [`packages/policy-opa/src/shadow.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/shadow.test.ts)
- [`packages/policy-opa/src/wrap-mcp-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/policy-opa/src/wrap-mcp-tools.test.ts)

### `prodia (@ai-sdk/prodia@2.0.95)`

- [`packages/prodia/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/prodia/src/lazy-schemas.test.ts)
- [`packages/prodia/src/prodia-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/prodia/src/prodia-image-model.test.ts)
- [`packages/prodia/src/prodia-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/prodia/src/prodia-language-model.test.ts)
- [`packages/prodia/src/prodia-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/prodia/src/prodia-provider.test.ts)
- [`packages/prodia/src/prodia-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/prodia/src/prodia-video-model.test.ts)

### `provider (@ai-sdk/provider@4.0.40)`

- [`packages/provider/src/errors/get-error-message.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider/src/errors/get-error-message.test.ts)
- [`packages/provider/src/serializable-value/is-serializable-value.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider/src/serializable-value/is-serializable-value.test.ts)

### `provider-utils (@ai-sdk/provider-utils@5.0.92)`

- [`packages/provider-utils/src/add-additional-properties-to-json-schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/add-additional-properties-to-json-schema.test.ts)
- [`packages/provider-utils/src/as-array.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/as-array.test.ts)
- [`packages/provider-utils/src/cancel-response-body.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/cancel-response-body.test.ts)
- [`packages/provider-utils/src/connect-to-websocket.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/connect-to-websocket.test.ts)
- [`packages/provider-utils/src/convert-async-iterator-to-readable-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/convert-async-iterator-to-readable-stream.test.ts)
- [`packages/provider-utils/src/convert-image-model-file-to-data-uri.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/convert-image-model-file-to-data-uri.test.ts)
- [`packages/provider-utils/src/convert-inline-file-data-to-uint8-array.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/convert-inline-file-data-to-uint8-array.test.ts)
- [`packages/provider-utils/src/convert-json-response-tool-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/convert-json-response-tool-stream.test.ts)
- [`packages/provider-utils/src/convert-to-form-data.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/convert-to-form-data.test.ts)
- [`packages/provider-utils/src/create-null-language-model-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/create-null-language-model-usage.test.ts)
- [`packages/provider-utils/src/create-provider-stream-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/create-provider-stream-error.test.ts)
- [`packages/provider-utils/src/create-text-output-capture.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/create-text-output-capture.test.ts)
- [`packages/provider-utils/src/create-tool-name-mapping.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/create-tool-name-mapping.test.ts)
- [`packages/provider-utils/src/cross-realm-file-data.node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/cross-realm-file-data.node.test.ts)
- [`packages/provider-utils/src/decision-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/decision-language-model.test.ts)
- [`packages/provider-utils/src/delay.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/delay.test.ts)
- [`packages/provider-utils/src/delayed-promise.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/delayed-promise.test.ts)
- [`packages/provider-utils/src/delete-from-api.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/delete-from-api.test.ts)
- [`packages/provider-utils/src/detect-media-type.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/detect-media-type.test.ts)
- [`packages/provider-utils/src/download-blob.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/download-blob.test.ts)
- [`packages/provider-utils/src/encode-path-segment.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/encode-path-segment.test.ts)
- [`packages/provider-utils/src/extract-lines.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/extract-lines.test.ts)
- [`packages/provider-utils/src/extraction-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/extraction-language-model.test.ts)
- [`packages/provider-utils/src/fetch-untrusted-url.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/fetch-untrusted-url.test.ts)
- [`packages/provider-utils/src/fetch-with-validated-redirects.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/fetch-with-validated-redirects.test.ts)
- [`packages/provider-utils/src/filter-nullable.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/filter-nullable.test.ts)
- [`packages/provider-utils/src/generate-id.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/generate-id.test.ts)
- [`packages/provider-utils/src/get-from-api.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/get-from-api.test.ts)
- [`packages/provider-utils/src/get-runtime-environment-user-agent.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/get-runtime-environment-user-agent.test.ts)
- [`packages/provider-utils/src/handle-fetch-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/handle-fetch-error.test.ts)
- [`packages/provider-utils/src/inject-json-instruction.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/inject-json-instruction.test.ts)
- [`packages/provider-utils/src/is-abort-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/is-abort-error.test.ts)
- [`packages/provider-utils/src/is-browser-runtime.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/is-browser-runtime.test.ts)
- [`packages/provider-utils/src/is-json-serializable.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/is-json-serializable.test.ts)
- [`packages/provider-utils/src/is-provider-reference.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/is-provider-reference.test.ts)
- [`packages/provider-utils/src/is-record.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/is-record.test.ts)
- [`packages/provider-utils/src/is-same-origin.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/is-same-origin.test.ts)
- [`packages/provider-utils/src/is-url-supported.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/is-url-supported.test.ts)
- [`packages/provider-utils/src/is-valid-hostname-part.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/is-valid-hostname-part.test.ts)
- [`packages/provider-utils/src/json-binary-field-scanner.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/json-binary-field-scanner.test.ts)
- [`packages/provider-utils/src/map-reasoning-to-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/map-reasoning-to-provider.test.ts)
- [`packages/provider-utils/src/media-type-to-extension.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/media-type-to-extension.test.ts)
- [`packages/provider-utils/src/normalize-batch-request-counts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/normalize-batch-request-counts.test.ts)
- [`packages/provider-utils/src/normalize-headers.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/normalize-headers.test.ts)
- [`packages/provider-utils/src/parse-json-event-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/parse-json-event-stream.test.ts)
- [`packages/provider-utils/src/parse-json.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/parse-json.test.ts)
- [`packages/provider-utils/src/post-multipart-stream-to-api.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/post-multipart-stream-to-api.test.ts)
- [`packages/provider-utils/src/post-to-api.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/post-to-api.test.ts)
- [`packages/provider-utils/src/read-response-with-size-limit.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/read-response-with-size-limit.test.ts)
- [`packages/provider-utils/src/remove-undefined-entries.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/remove-undefined-entries.test.ts)
- [`packages/provider-utils/src/resolve-full-media-type.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/resolve-full-media-type.test.ts)
- [`packages/provider-utils/src/resolve-provider-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/resolve-provider-options.test.ts)
- [`packages/provider-utils/src/resolve-provider-reference.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/resolve-provider-reference.test.ts)
- [`packages/provider-utils/src/resolve.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/resolve.test.ts)
- [`packages/provider-utils/src/response-handler.node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/response-handler.node.test.ts)
- [`packages/provider-utils/src/response-handler.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/response-handler.test.ts)
- [`packages/provider-utils/src/schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/schema.test.ts)
- [`packages/provider-utils/src/secure-json-parse.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/secure-json-parse.test.ts)
- [`packages/provider-utils/src/serializable-value.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/serializable-value.test.ts)
- [`packages/provider-utils/src/serialize-model-options.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/serialize-model-options.test.ts)
- [`packages/provider-utils/src/speech-stream-envelope.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/speech-stream-envelope.test.ts)
- [`packages/provider-utils/src/streaming-tool-call-argument-state.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/streaming-tool-call-argument-state.test.ts)
- [`packages/provider-utils/src/streaming-tool-call-tracker.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/streaming-tool-call-tracker.test.ts)
- [`packages/provider-utils/src/stringify-with-bigint-and-cycles.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/stringify-with-bigint-and-cycles.test.ts)
- [`packages/provider-utils/src/strip-file-extension.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/strip-file-extension.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parse-def.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parse-def.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/array.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/array.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/bigint.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/bigint.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/branded.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/branded.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/catch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/catch.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/date.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/date.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/default.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/default.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/effects.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/effects.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/intersection.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/intersection.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/map.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/map.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/native-enum.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/native-enum.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/nullable.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/nullable.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/number.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/number.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/object.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/object.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/optional.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/optional.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/pipe.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/pipe.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/promise.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/promise.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/readonly.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/readonly.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/record.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/record.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/set.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/set.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/string.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/string.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/tuple.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/tuple.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/union.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/parsers/union.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/refs.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/refs.test.ts)
- [`packages/provider-utils/src/to-json-schema/zod3-to-json-schema/zod3-to-json-schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/to-json-schema/zod3-to-json-schema/zod3-to-json-schema.test.ts)
- [`packages/provider-utils/src/transcription-stream-envelope.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/transcription-stream-envelope.test.ts)
- [`packages/provider-utils/src/types/executable-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/types/executable-tool.test.ts)
- [`packages/provider-utils/src/types/execute-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/types/execute-tool.test.ts)
- [`packages/provider-utils/src/uint8-utils.node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/uint8-utils.node.test.ts)
- [`packages/provider-utils/src/uint8-utils.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/uint8-utils.test.ts)
- [`packages/provider-utils/src/validate-base-url.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/validate-base-url.test.ts)
- [`packages/provider-utils/src/validate-download-url.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/validate-download-url.test.ts)
- [`packages/provider-utils/src/validate-types.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/validate-types.test.ts)
- [`packages/provider-utils/src/websocket.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/websocket.test.ts)
- [`packages/provider-utils/src/with-user-agent-suffix.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/with-user-agent-suffix.test.ts)
- [`packages/provider-utils/src/without-trailing-slash.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/provider-utils/src/without-trailing-slash.test.ts)

### `quiverai (@ai-sdk/quiverai@2.0.95)`

- [`packages/quiverai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/quiverai/src/lazy-schemas.test.ts)
- [`packages/quiverai/src/prepare-quiverai-image-reference.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/quiverai/src/prepare-quiverai-image-reference.test.ts)
- [`packages/quiverai/src/quiverai-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/quiverai/src/quiverai-image-model.test.ts)
- [`packages/quiverai/src/quiverai-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/quiverai/src/quiverai-language-model.test.ts)
- [`packages/quiverai/src/quiverai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/quiverai/src/quiverai-provider.test.ts)

### `react (@ai-sdk/react@4.0.201)`

- [`packages/react/src/chat.react.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/chat.react.test.ts)
- [`packages/react/src/mcp-apps/app-frame.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/mcp-apps/app-frame.test.tsx)
- [`packages/react/src/mcp-apps/bridge.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/mcp-apps/bridge.test.ts)
- [`packages/react/src/mcp-apps/sandbox.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/mcp-apps/sandbox.test.ts)
- [`packages/react/src/mcp-apps/utils.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/mcp-apps/utils.test.ts)
- [`packages/react/src/use-chat.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/use-chat.ui.test.tsx)
- [`packages/react/src/use-completion.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/use-completion.ui.test.tsx)
- [`packages/react/src/use-object.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/use-object.ui.test.tsx)
- [`packages/react/src/use-realtime-live.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/use-realtime-live.test.tsx)
- [`packages/react/src/use-realtime-runtime.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/use-realtime-runtime.test.tsx)
- [`packages/react/src/use-realtime-ssr.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/use-realtime-ssr.test.tsx)
- [`packages/react/src/use-realtime-websocket.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/use-realtime-websocket.test.tsx)
- [`packages/react/src/use-realtime.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/react/src/use-realtime.test.tsx)

### `replicate (@ai-sdk/replicate@3.0.95)`

- [`packages/replicate/src/cancel-prediction.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/replicate/src/cancel-prediction.test.ts)
- [`packages/replicate/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/replicate/src/lazy-schemas.test.ts)
- [`packages/replicate/src/replicate-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/replicate/src/replicate-image-model.test.ts)
- [`packages/replicate/src/replicate-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/replicate/src/replicate-provider.test.ts)
- [`packages/replicate/src/replicate-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/replicate/src/replicate-video-model.test.ts)

### `revai (@ai-sdk/revai@3.0.92)`

- [`packages/revai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/revai/src/lazy-schemas.test.ts)
- [`packages/revai/src/revai-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/revai/src/revai-error.test.ts)
- [`packages/revai/src/revai-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/revai/src/revai-transcription-model.test.ts)

### `rsc`

- [`packages/rsc/src/ai-state.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/rsc/src/ai-state.test.ts)
- [`packages/rsc/src/shared-client/context.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/rsc/src/shared-client/context.ui.test.tsx)
- [`packages/rsc/src/stream-ui/stream-ui.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/rsc/src/stream-ui/stream-ui.ui.test.tsx)
- [`packages/rsc/src/streamable-ui/create-streamable-ui.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/rsc/src/streamable-ui/create-streamable-ui.ui.test.tsx)
- [`packages/rsc/src/streamable-value/create-streamable-value.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/rsc/src/streamable-value/create-streamable-value.test.tsx)
- [`packages/rsc/src/streamable-value/read-streamable-value.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/rsc/src/streamable-value/read-streamable-value.ui.test.tsx)
- [`packages/rsc/tests/e2e/spec/streamable.e2e.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/rsc/tests/e2e/spec/streamable.e2e.test.ts)

### `sandbox-just-bash`

- [`packages/sandbox-just-bash/src/just-bash-network-sandbox-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-just-bash/src/just-bash-network-sandbox-session.test.ts)
- [`packages/sandbox-just-bash/src/just-bash-sandbox-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-just-bash/src/just-bash-sandbox-session.test.ts)
- [`packages/sandbox-just-bash/src/just-bash-sandbox.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-just-bash/src/just-bash-sandbox.test.ts)
- [`packages/sandbox-just-bash/src/utils.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-just-bash/src/utils.test.ts)

### `sandbox-vercel`

- [`packages/sandbox-vercel/src/utils.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-vercel/src/utils.test.ts)
- [`packages/sandbox-vercel/src/vercel-network-policy-manager.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-vercel/src/vercel-network-policy-manager.test.ts)
- [`packages/sandbox-vercel/src/vercel-network-policy-response-rules.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-vercel/src/vercel-network-policy-response-rules.test.ts)
- [`packages/sandbox-vercel/src/vercel-sandbox-session.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-vercel/src/vercel-sandbox-session.test.ts)
- [`packages/sandbox-vercel/src/vercel-sandbox.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/sandbox-vercel/src/vercel-sandbox.test.ts)

### `scaledown (@ai-sdk/scaledown@3.0.12)`

- [`packages/scaledown/src/scaledown-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/scaledown/src/scaledown-decision-model.test.ts)
- [`packages/scaledown/src/scaledown-extraction-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/scaledown/src/scaledown-extraction-model.test.ts)

### `subquadratic (@ai-sdk/subquadratic@3.0.7)`

- [`packages/subquadratic/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/subquadratic/src/lazy-schemas.test.ts)
- [`packages/subquadratic/src/subquadratic-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/subquadratic/src/subquadratic-chat-language-model.test.ts)
- [`packages/subquadratic/src/subquadratic-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/subquadratic/src/subquadratic-decision-model.test.ts)
- [`packages/subquadratic/src/subquadratic-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/subquadratic/src/subquadratic-provider.test.ts)

### `svelte`

- [`packages/svelte/src/chat.svelte.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/svelte/src/chat.svelte.test.ts)
- [`packages/svelte/src/completion.svelte.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/svelte/src/completion.svelte.test.ts)
- [`packages/svelte/src/structured-object.svelte.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/svelte/src/structured-object.svelte.test.ts)

### `tencent (@ai-sdk/tencent@3.0.16)`

- [`packages/tencent/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tencent/src/lazy-schemas.test.ts)
- [`packages/tencent/src/tencent-cloud-api.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tencent/src/tencent-cloud-api.test.ts)
- [`packages/tencent/src/tencent-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tencent/src/tencent-provider.test.ts)
- [`packages/tencent/src/tencent-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tencent/src/tencent-video-model.test.ts)

### `test-server`

- [`packages/test-server/src/with-vitest.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/test-server/src/with-vitest.test.ts)

### `togetherai (@ai-sdk/togetherai@3.0.108)`

- [`packages/togetherai/src/reranking/togetherai-reranking-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/togetherai/src/reranking/togetherai-reranking-model.test.ts)
- [`packages/togetherai/src/togetherai-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/togetherai/src/togetherai-image-model.test.ts)
- [`packages/togetherai/src/togetherai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/togetherai/src/togetherai-provider.test.ts)

### `tool-bash`

- [`packages/tool-bash/src/bash-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tool-bash/src/bash-tool.test.ts)
- [`packages/tool-bash/src/index.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tool-bash/src/index.test.ts)

### `tool-web-fetch`

- [`packages/tool-web-fetch/src/domain-filter.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tool-web-fetch/src/domain-filter.test.ts)
- [`packages/tool-web-fetch/src/index.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tool-web-fetch/src/index.test.ts)
- [`packages/tool-web-fetch/src/web-fetch-tool.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tool-web-fetch/src/web-fetch-tool.test.ts)

### `tools`

- [`tools/integration-tests/src/azure/mai-image.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/azure/mai-image.integration.test.ts)
- [`tools/integration-tests/src/gateway/byok-telemetry.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/gateway/byok-telemetry.integration.test.ts)
- [`tools/integration-tests/src/google-vertex/tool-result-files.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/google-vertex/tool-result-files.integration.test.ts)
- [`tools/integration-tests/src/google/embed-many.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/google/embed-many.integration.test.ts)
- [`tools/integration-tests/src/google/streamed-tool-order.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/google/streamed-tool-order.integration.test.ts)
- [`tools/integration-tests/src/meta/generate-video.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/meta/generate-video.integration.test.ts)
- [`tools/integration-tests/src/open-responses/generate-text.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/open-responses/generate-text.integration.test.ts)
- [`tools/integration-tests/src/openai/additional-tools.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/openai/additional-tools.integration.test.ts)
- [`tools/integration-tests/src/openai/decisions.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/openai/decisions.integration.test.ts)
- [`tools/integration-tests/src/openai/reasoning-effort-update.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/openai/reasoning-effort-update.integration.test.ts)
- [`tools/integration-tests/src/openai/text-format-update.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/openai/text-format-update.integration.test.ts)
- [`tools/integration-tests/src/openai/tracing-channel.integration.node.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/openai/tracing-channel.integration.node.test.ts)
- [`tools/integration-tests/src/quiverai/generate-image.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/quiverai/generate-image.integration.test.ts)
- [`tools/integration-tests/src/quiverai/stream-errors.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/quiverai/stream-errors.integration.test.ts)
- [`tools/integration-tests/src/stream-provider-error.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/stream-provider-error.integration.test.ts)
- [`tools/integration-tests/src/unsupported-box.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/integration-tests/src/unsupported-box.integration.test.ts)
- [`tools/verifiers/api.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/verifiers/api.test.ts)
- [`tools/verifiers/internal/discovery.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/verifiers/internal/discovery.test.ts)
- [`tools/verifiers/internal/file.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/verifiers/internal/file.test.ts)
- [`tools/verifiers/internal/input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/verifiers/internal/input.test.ts)
- [`tools/verifiers/internal/output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/tools/verifiers/internal/output.test.ts)

### `topaz (@ai-sdk/topaz@3.0.39)`

- [`packages/topaz/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/topaz/src/lazy-schemas.test.ts)
- [`packages/topaz/src/topaz-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/topaz/src/topaz-image-model.test.ts)
- [`packages/topaz/src/topaz-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/topaz/src/topaz-provider.test.ts)
- [`packages/topaz/src/topaz-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/topaz/src/topaz-video-model.test.ts)

### `tui`

- [`packages/tui/src/agent-tui.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/agent-tui.integration.test.ts)
- [`packages/tui/src/agent-tui.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/agent-tui.test.ts)
- [`packages/tui/src/tui/layout.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/tui/layout.test.ts)
- [`packages/tui/src/tui/markdown.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/tui/markdown.test.ts)
- [`packages/tui/src/tui/sanitize-terminal-text.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/tui/sanitize-terminal-text.test.ts)
- [`packages/tui/src/tui/terminal-frame-buffer.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/tui/terminal-frame-buffer.test.ts)
- [`packages/tui/src/tui/terminal-renderer-security.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/tui/terminal-renderer-security.test.ts)
- [`packages/tui/src/tui/terminal-renderer.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/tui/terminal-renderer.test.ts)
- [`packages/tui/src/util/print-stream.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/tui/src/util/print-stream.test.ts)

### `typesafe-ai (@ai-sdk/typesafe-ai@3.0.51)`

- [`packages/typesafe-ai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/typesafe-ai/src/lazy-schemas.test.ts)
- [`packages/typesafe-ai/src/typesafe-ai-decision-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/typesafe-ai/src/typesafe-ai-decision-model.test.ts)
- [`packages/typesafe-ai/src/typesafe-ai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/typesafe-ai/src/typesafe-ai-provider.test.ts)

### `valibot`

- [`packages/valibot/src/standard-json-schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/valibot/src/standard-json-schema.test.ts)

### `voyage (@ai-sdk/voyage@2.0.94)`

- [`packages/voyage/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/voyage/src/lazy-schemas.test.ts)
- [`packages/voyage/src/reranking/voyage-reranking-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/voyage/src/reranking/voyage-reranking-model.test.ts)
- [`packages/voyage/src/voyage-embedding-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/voyage/src/voyage-embedding-model.test.ts)
- [`packages/voyage/src/voyage-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/voyage/src/voyage-provider.test.ts)

### `vue`

- [`packages/vue/src/chat.vue.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/vue/src/chat.vue.ui.test.tsx)
- [`packages/vue/src/use-chat.ui.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/vue/src/use-chat.ui.test.ts)
- [`packages/vue/src/use-completion.ui.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/vue/src/use-completion.ui.test.ts)
- [`packages/vue/src/use-object.ui.test.tsx`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/vue/src/use-object.ui.test.tsx)

### `workflow`

- [`packages/workflow/src/do-generate-step.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/do-generate-step.test.ts)
- [`packages/workflow/src/do-stream-step.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/do-stream-step.test.ts)
- [`packages/workflow/src/generate-video.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/generate-video.integration.test.ts)
- [`packages/workflow/src/generate-video.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/generate-video.test.ts)
- [`packages/workflow/src/language-model-prompt-to-model-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/language-model-prompt-to-model-messages.test.ts)
- [`packages/workflow/src/model-call-iterator.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/model-call-iterator.test.ts)
- [`packages/workflow/src/model-call-payload.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/model-call-payload.integration.test.ts)
- [`packages/workflow/src/model-call-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/model-call-telemetry.test.ts)
- [`packages/workflow/src/model-call-timeouts.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/model-call-timeouts.test.ts)
- [`packages/workflow/src/serializable-schema.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/serializable-schema.test.ts)
- [`packages/workflow/src/stream-outbox.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/stream-outbox.test.ts)
- [`packages/workflow/src/to-ui-message-chunk.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/to-ui-message-chunk.test.ts)
- [`packages/workflow/src/tool-callback-messages.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/tool-callback-messages.test.ts)
- [`packages/workflow/src/workflow-agent-abort-reason.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-abort-reason.test.ts)
- [`packages/workflow/src/workflow-agent-approval-resources.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-approval-resources.test.ts)
- [`packages/workflow/src/workflow-agent-approval.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-approval.integration.test.ts)
- [`packages/workflow/src/workflow-agent-approval.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-approval.test.ts)
- [`packages/workflow/src/workflow-agent-async-generator-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-async-generator-tools.test.ts)
- [`packages/workflow/src/workflow-agent-boundaries.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-boundaries.integration.test.ts)
- [`packages/workflow/src/workflow-agent-compat.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-compat.test.ts)
- [`packages/workflow/src/workflow-agent-concurrency.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-concurrency.test.ts)
- [`packages/workflow/src/workflow-agent-content-retention.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-content-retention.test.ts)
- [`packages/workflow/src/workflow-agent-contract.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-contract.test.ts)
- [`packages/workflow/src/workflow-agent-default-step-limit.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-default-step-limit.integration.test.ts)
- [`packages/workflow/src/workflow-agent-default-step-limit.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-default-step-limit.test.ts)
- [`packages/workflow/src/workflow-agent-e2e.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-e2e.integration.test.ts)
- [`packages/workflow/src/workflow-agent-empty-text-metadata.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-empty-text-metadata.test.ts)
- [`packages/workflow/src/workflow-agent-generate.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-generate.test.ts)
- [`packages/workflow/src/workflow-agent-model-factory.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-model-factory.integration.test.ts)
- [`packages/workflow/src/workflow-agent-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-model.test.ts)
- [`packages/workflow/src/workflow-agent-prepare-step.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-prepare-step.test.ts)
- [`packages/workflow/src/workflow-agent-refine-tool-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-refine-tool-input.test.ts)
- [`packages/workflow/src/workflow-agent-response-format.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-response-format.test.ts)
- [`packages/workflow/src/workflow-agent-stream-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-stream-error.test.ts)
- [`packages/workflow/src/workflow-agent-stream-invalid-tool-calls.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-stream-invalid-tool-calls.test.ts)
- [`packages/workflow/src/workflow-agent-stream-step-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-stream-step-model.test.ts)
- [`packages/workflow/src/workflow-agent-telemetry-contexts.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-telemetry-contexts.integration.test.ts)
- [`packages/workflow/src/workflow-agent-telemetry.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-telemetry.integration.test.ts)
- [`packages/workflow/src/workflow-agent-telemetry.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-telemetry.test.ts)
- [`packages/workflow/src/workflow-agent-timeout-contract.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-timeout-contract.test.ts)
- [`packages/workflow/src/workflow-agent-timeout.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-timeout.integration.test.ts)
- [`packages/workflow/src/workflow-agent-timeout.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-timeout.test.ts)
- [`packages/workflow/src/workflow-agent-tool-approval-config.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-tool-approval-config.test.ts)
- [`packages/workflow/src/workflow-agent-tool-input-hooks.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-tool-input-hooks.test.ts)
- [`packages/workflow/src/workflow-agent-tool-metadata-approval.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-tool-metadata-approval.test.ts)
- [`packages/workflow/src/workflow-agent-tool-order.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-tool-order.test.ts)
- [`packages/workflow/src/workflow-agent-warnings.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent-warnings.test.ts)
- [`packages/workflow/src/workflow-agent.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-agent.test.ts)
- [`packages/workflow/src/workflow-chat-transport.stream-repair.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-chat-transport.stream-repair.test.ts)
- [`packages/workflow/src/workflow-chat-transport.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-chat-transport.test.ts)
- [`packages/workflow/src/workflow-execution-result.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-execution-result.test.ts)
- [`packages/workflow/src/workflow-smoke.integration.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow/src/workflow-smoke.integration.test.ts)

### `workflow-harness`

- [`packages/workflow-harness/src/run-harness-agent-output.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow-harness/src/run-harness-agent-output.test.ts)
- [`packages/workflow-harness/src/run-harness-agent-slice.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/workflow-harness/src/run-harness-agent-slice.test.ts)

### `xai (@ai-sdk/xai@5.0.62)`

- [`packages/xai/src/files/xai-files.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/files/xai-files.test.ts)
- [`packages/xai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/lazy-schemas.test.ts)
- [`packages/xai/src/realtime/xai-realtime-event-mapper.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/realtime/xai-realtime-event-mapper.test.ts)
- [`packages/xai/src/realtime/xai-realtime-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/realtime/xai-realtime-model.test.ts)
- [`packages/xai/src/responses/convert-to-xai-responses-input.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/responses/convert-to-xai-responses-input.test.ts)
- [`packages/xai/src/responses/convert-xai-responses-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/responses/convert-xai-responses-usage.test.ts)
- [`packages/xai/src/responses/xai-responses-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/responses/xai-responses-language-model.test.ts)
- [`packages/xai/src/responses/xai-responses-prepare-tools.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/responses/xai-responses-prepare-tools.test.ts)
- [`packages/xai/src/responses/xai-responses-raw-usage.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/responses/xai-responses-raw-usage.test.ts)
- [`packages/xai/src/supports-reasoning-effort.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/supports-reasoning-effort.test.ts)
- [`packages/xai/src/tool/x-search.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/tool/x-search.test.ts)
- [`packages/xai/src/xai-batch.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/xai-batch.test.ts)
- [`packages/xai/src/xai-error.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/xai-error.test.ts)
- [`packages/xai/src/xai-image-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/xai-image-model.test.ts)
- [`packages/xai/src/xai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/xai-provider.test.ts)
- [`packages/xai/src/xai-speech-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/xai-speech-model.test.ts)
- [`packages/xai/src/xai-transcription-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/xai-transcription-model.test.ts)
- [`packages/xai/src/xai-video-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/xai/src/xai-video-model.test.ts)

### `zai (@ai-sdk/zai@3.0.69)`

- [`packages/zai/src/lazy-schemas.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/zai/src/lazy-schemas.test.ts)
- [`packages/zai/src/zai-chat-language-model.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/zai/src/zai-chat-language-model.test.ts)
- [`packages/zai/src/zai-provider.test.ts`](https://github.com/vercel/ai/blob/f4c3032cce263d949347549d5e4d0404d63e91c5/packages/zai/src/zai-provider.test.ts)
