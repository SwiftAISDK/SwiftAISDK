# Provider Version Ledger

This ledger records the npm package versions used as Swift comparison
baselines. Before a provider-complete pass, compare the package listed here with
the current npm package or upstream repository state, then update the row if the
pass uses a newer version.

Provider/product status is tracked separately in `Docs/PortingStatus.md`. This
table is an inventory and version ledger, not the remaining work list.

Registry versions were checked with `npm view <package> version` on 2026-11-01.
The rows record the published package versions audited in this snapshot;
behavior is either ported or covered, or explicitly deferred in the status and
audit documents. Rows are not silently advanced before a package-by-package
source and behavior review.

Historical post-release repairs retained their then-current baselines. Additional shared evidence is
`HTTPDNSPinningTests`, `HTTPStreamingBackpressureTests` and
`MCPOAuthMigrationTests`; see `Docs/Archive/PostReleaseRepairAudit.md`.

The 2026-10-25 pass adds streaming speech and the current language/core
contracts. See `Archive/UpstreamPackageDiffAudit.md` for each previous/latest version,
implementation decision and focused/full evidence; archive identities are in
`Archive/UpstreamPackageIntegrity.json`.

The 2026-11-01 package-by-package source and release-test review is recorded in
[WeeklyUpstreamAudit20261101.md](Archive/WeeklyUpstreamAudit20261101.md). It advances 52 npm
baselines after scoped review and preserves broader known gaps.

The table below is generated from `Porting/upstream-lock.json`. Update reviewed
metadata and run `node Scripts/sdk.mjs generate`; keep this narrative hand-authored.

| Package | Version baseline | Main Swift evidence |
| --- | --- | --- |
| `@ai-sdk/alibaba` | `2.0.99` | `AIProviders.alibaba`, `AlibabaLanguageModel`, `AlibabaEmbeddingModel`, `AlibabaProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/amazon-bedrock` | `5.0.155` | `AIProviders.amazonBedrock`, `AIProviders.amazonBedrockAnthropic`, `AIProviders.bedrockMantle`, `AmazonBedrockModels.swift`, `AmazonBedrockTests.swift`, `AnthropicBedrockUpstream202609Tests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/anthropic` | `4.0.115` | `AIProviders.anthropic`, `AnthropicLanguageModel`, `AnthropicBatchLanguageModel`, `AnthropicTools`, `AnthropicTests.swift`, `AnthropicBatchV4UpstreamTests.swift`, `AnthropicBedrockUpstream202609Tests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/anthropic-aws` | `2.0.108` | `AIProviders.anthropicAWS`, `AnthropicAWSProvider`, `AnthropicTests.swift`, `AnthropicBedrockUpstream202609Tests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/assemblyai` | `3.0.92` | `AIProviders.assemblyAI`, `AssemblyAITranscriptionModel`, `AssemblyAIProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/azure` | `4.0.138` | `AIProviders.azure`, `AzureOpenAIProvider`, `AzureOpenAITools`, `AlibabaProdiaAzureQuiverTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/baseten` | `2.1.81` | `AIProviders.baseten`, `OpenAICompatibleProvider`, `BasetenProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/black-forest-labs` | `2.0.92` | `AIProviders.blackForestLabs`, `BlackForestLabsImageModel`, `BlackForestLabsVideoModel`, `AsyncVideoModel`, `BlackForestLabsVideoModelTests.swift`, `BlackForestLabsVideoOperationTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/bytedance` | `2.0.93` | `AIProviders.byteDance`, `ByteDanceVideoModel`, `AsyncVideoModel`, `ByteDanceProviderTests.swift`, `ByteDanceAsyncVideoUpstreamParityTests.swift`, `MediaStatusRedirectUpstreamTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/cartesia` | `3.0.83` | `AIProviders.cartesia`, `CartesiaProvider`, `CartesiaSpeechModel`, `CartesiaTranscriptionModel`, `CartesiaStreamingTranscriptionModel`, `Cartesia*Tests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/cerebras` | `3.0.101` | `AIProviders.cerebras`, `CerebrasLanguageModel`, `CerebrasProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/cohere` | `4.0.91` | `AIProviders.cohere`, `CohereLanguageModel`, `CohereEmbeddingModel`, `CohereRerankingModel`, `CohereMistralVoyageTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/deepgram` | `3.1.61` | `AIProviders.deepgram`, `DeepgramTranscriptionModel`, `DeepgramSpeechModel`, `DeepgramProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/deepinfra` | `3.0.102` | `AIProviders.deepInfra`, `OpenAICompatibleProvider`, `DeepInfraProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/deepseek` | `3.0.94` | `AIProviders.deepSeek`, `DeepSeekLanguageModel`, `DeepSeekFileClient`, `DeepSeekProviderTests.swift`, `DeepSeekVisionAndFilesUpstreamParityTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/elevenlabs` | `3.0.93` | `AIProviders.elevenLabs`, `ElevenLabsSpeechModel`, `ElevenLabsTranscriptionModel`, `ElevenLabsProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/fal` | `3.0.91` | `AIProviders.fal`, `FalMediaProviderTests.swift`, `FalProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/fish-audio` | `3.0.66` | `AIProviders.fishAudio`, `FishAudioProvider`, `FishAudioSpeechModel`, `FishAudioTranscriptionModel`, `FishAudio*Tests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/fireworks` | `3.0.104` | `AIProviders.fireworks`, `FireworksProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/gateway` | `4.0.163` | `AIProviders.gateway`, `GatewayProvider`, `GatewayModels.swift`, `GatewayStreamingTranscriptionModel.swift`, `GatewayTests.swift`, `Gateway*UpstreamParityTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/gmicloud` | `3.0.73` | `AIProviders.gmiCloud`, `GMICloudProvider`, `OpenAICompatibleChatModel`, `GMICloudProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/gladia` | `3.0.89` | `AIProviders.gladia`, `GladiaTranscriptionModel`, `GladiaProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/google` | `4.0.133` | `AIProviders.google`, `GoogleGenerativeAIProvider`, `GoogleGenerativeAI.swift`, `GoogleGenerativeMediaModels.swift`, `GoogleGenerativeAITests.swift`, `GoogleGenerativeAIMediaAndToolsTests.swift`, `GoogleBatchLanguageModel`, `GoogleBatchUpstreamTests.swift`, `GoogleGenerativeAIVideoAndInteractionsTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/google-vertex` | `5.0.155` | `AIProviders.googleVertex`, `GoogleVertexProvider`, `GoogleVertexProvider.swift`, `GoogleVertexModels.swift`, `GoogleVertexTests.swift`, `GoogleVertexMediaAndMaaSTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/groq` | `4.0.91` | `AIProviders.groq`, `GroqLanguageModel`, `GroqTranscriptionModel`, `GroqProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/heygen` | `3.0.32` | `AIProviders.heyGen`, `HeyGenVideoModel`, `HeyGenVideoModelOptions`, `HeyGenVideoAsset`, `HeyGen*Tests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/huggingface` | `2.0.102` | `AIProviders.huggingFace`, `HuggingFaceProvider`, `HuggingFaceResponsesLanguageModel`, `HuggingFaceProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/hume` | `3.0.88` | `AIProviders.hume`, `HumeSpeechModel`, `HumeProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/klingai` | `4.0.92` | `AIProviders.klingAI`, `KlingAIVideoModel`, `KlingAIProviderTests.swift`, `MediaStatusRedirectUpstreamTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/lmnt` | `3.0.36` | `AIProviders.lmnt`, `LMNTSpeechModel`, `LMNTProviderTests.swift` |
| `@ai-sdk/luma` | `3.0.91` | `AIProviders.luma`, `LumaImageModel`, `LumaProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/mcp` | `2.0.110` | `MCPClient`, `MCPHTTPTransport`, `MCPStdioTransport`, `MCPApps`, `MCPClientTests.swift`, `MCPOAuthTests.swift`, `MCPStdioTransportTests.swift`, `MCPModernProtocolTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/minimax` | `3.0.92` | `AIProviders.miniMax`, `MiniMaxProvider`, `AnthropicLanguageModel`, `MiniMaxVideoModel`, `MiniMaxProviderTests.swift`, `MediaStatusRedirectUpstreamTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/mistral` | `4.0.95` | `AIProviders.mistral`, `MistralLanguageModel`, `MistralEmbeddingModel`, `MistralTranscriptionModel`, `MistralSpeechModel`, `PerplexityMistralUpstreamTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/moonshotai` | `3.0.100` | `AIProviders.moonshotAI`, `MoonshotLanguageModel`, `MoonshotAIProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/open-responses` | `2.0.94` | `AIProviders.openResponses`, `ResponsesRequestMode.openResponses`, `OpenResponsesTools`, `ResponsesEndpointTests.swift`, `OpenAIResponsesMessageConversionTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/openai` | `4.0.130` | `AIProviders.openAI`, `OpenAICompatible*Model`, `OpenAITools`, `OpenAI*Tests.swift`, `FileAndSkillClientTests.swift`, `CoreOpenAIUpstream202609Tests.swift`, `OpenAIResponsesBatchV4UpstreamTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/openai-compatible` | `3.0.100` | `AIProviders.openAICompatible`, `OpenAICompatibleProvider`, `OpenAICompatibleTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/perplexity` | `5.0.42` | `AIProviders.perplexity`, `PerplexityLanguageModel`, `PerplexitySonarLanguageModel`, `PerplexityEmbeddingModel`, `PerplexityDecisionModel`, `WeeklyPerplexity20261023Tests.swift`, `PerplexityMistralUpstreamTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/prodia` | `2.0.91` | `AIProviders.prodia`, `ProdiaLanguageModel`, `ProdiaMediaModel`, `ProdiaProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/quiverai` | `2.0.90` | `AIProviders.quiverAI`, `OpenAICompatibleResponsesModel`, `QuiverAITools`, `QuiverAIImageModel`, `QuiverAIProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/replicate` | `3.0.91` | `AIProviders.replicate`, `ReplicateImageModel`, `ReplicateVideoModel`, `ReplicateProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/revai` | `3.0.88` | `AIProviders.revAI`, `RevAITranscriptionModel`, `RevAIProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/togetherai` | `3.0.103` | `AIProviders.togetherAI`, `TogetherAIImageModel`, `TogetherAIRerankingModel`, `TogetherAIProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/topaz` | `3.0.35` | `AIProviders.topaz`, `TopazImageModel`, `TopazVideoModel`, `TopazProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/typesafe-ai` | `3.0.47` | `AIProviders.typeSafeAI`, `TypeSafeAIProvider`, `TypeSafeAIEvaluationModel`, `TypeSafeAIDecisionModel`, `TypeSafeAIDecisionModelOptions`, `WeeklyCore20261018Tests.swift`, `TypesafeAIProviderTests.swift`, `DecisionProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/vercel` | `3.0.30` | `AIProviders.vercel`, `VercelProvider`, `ProviderRegistryVercelTests.swift` |
| `@ai-sdk/voyage` | `2.0.90` | `AIProviders.voyage`, `VoyageEmbeddingModel`, `VoyageRerankingModel`, `VoyageProviderOptionSchemaTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/xai` | `5.0.57` | `AIProviders.xAI`, `XAIResponses.swift`, `XAIResponsesBatchLanguageModel.swift`, `XAITools`, `XAIImageModel`, `XAIVideoModel`, `XAIProviderTests.swift`, `ProviderGroupBUpstreamParity20260831Tests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/zai` | `3.0.64` | `AIProviders.zai`, `ZAIProvider`, `ZAILanguageModel`, `ZAIProviderTests.swift`; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/tencent` | `3.0.11` | Packages/swift-ai-tencent/Porting/upstream-tests.json; Packages/swift-ai-tencent/Porting/integration.json; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/parallel` | `3.0.16` | Packages/swift-ai-parallel/Porting/map.json; Packages/swift-ai-parallel/Porting/integration.json; ParallelRequestUpstreamTests.swift; ParallelResponseUpstreamTests.swift; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/scaledown` | `3.0.8` | Packages/swift-ai-scaledown/Porting/upstream-tests.json; ScaleDownDecisionUpstreamTests.swift; ScaleDownExtractionUpstreamTests.swift; ScaleDownNativeTests.swift; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/liquid` | `3.0.6` | Packages/swift-ai-liquid/Porting/map.json; Packages/swift-ai-liquid/Porting/upstream-tests.json; Liquid*UpstreamTests.swift; 2026-12-06 delta: Docs/Archive/WeeklyUpstreamAudit20261206.json |
| `@ai-sdk/subquadratic` | `3.0.2` | Packages/swift-ai-subquadratic/Porting/upstream-tests.json |
