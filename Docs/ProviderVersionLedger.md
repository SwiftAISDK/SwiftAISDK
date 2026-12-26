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
| `@ai-sdk/alibaba` | `2.0.111` | Packages/swift-ai-alibaba/Porting/map.json and the package test suite. Matching-release comparison for 2.0.104 to 2.0.111. |
| `@ai-sdk/amazon-bedrock` | `5.0.172` | Packages/swift-ai-amazon-bedrock/Porting/map.json and the package test suite. Matching-release comparison for 5.0.161 to 5.0.172. |
| `@ai-sdk/anthropic` | `4.0.128` | Packages/swift-ai-anthropic/Porting/map.json and the package test suite. Matching-release comparison for 4.0.120 to 4.0.128. |
| `@ai-sdk/anthropic-aws` | `2.0.121` | Packages/swift-ai-anthropic-aws/Porting/map.json and the package test suite. Matching-release comparison for 2.0.113 to 2.0.121. |
| `@ai-sdk/assemblyai` | `3.0.103` | Packages/swift-ai-assemblyai/Porting/map.json and the package test suite. Matching-release comparison for 3.0.96 to 3.0.103. |
| `@ai-sdk/azure` | `4.0.152` | Packages/swift-ai-azure/Porting/map.json and the package test suite. Matching-release comparison for 4.0.142 to 4.0.152. |
| `@ai-sdk/baseten` | `2.1.93` | Packages/swift-ai-baseten/Porting/map.json and the package test suite. Matching-release comparison for 2.1.86 to 2.1.93. |
| `@ai-sdk/black-forest-labs` | `2.0.103` | Packages/swift-ai-black-forest-labs/Porting/map.json and the package test suite. Matching-release comparison for 2.0.96 to 2.0.103. |
| `@ai-sdk/bytedance` | `2.0.105` | Packages/swift-ai-bytedance/Porting/map.json and the package test suite. Matching-release comparison for 2.0.97 to 2.0.105. |
| `@ai-sdk/cartesia` | `3.0.94` | Packages/swift-ai-cartesia/Porting/map.json and the package test suite. Matching-release comparison for 3.0.87 to 3.0.94. |
| `@ai-sdk/cerebras` | `3.0.113` | Packages/swift-ai-cerebras/Porting/map.json and the package test suite. Matching-release comparison for 3.0.106 to 3.0.113. |
| `@ai-sdk/cohere` | `4.0.104` | Packages/swift-ai-cohere/Porting/map.json and the package test suite. Matching-release comparison for 4.0.97 to 4.0.104. |
| `@ai-sdk/deepgram` | `3.1.73` | Packages/swift-ai-deepgram/Porting/map.json and the package test suite. Matching-release comparison for 3.1.66 to 3.1.73. |
| `@ai-sdk/deepinfra` | `3.0.114` | Packages/swift-ai-deepinfra/Porting/map.json and the package test suite. Matching-release comparison for 3.0.107 to 3.0.114. |
| `@ai-sdk/deepseek` | `3.0.105` | Packages/swift-ai-deepseek/Porting/map.json and the package test suite. Matching-release comparison for 3.0.98 to 3.0.105. |
| `@ai-sdk/elevenlabs` | `3.0.104` | Packages/swift-ai-elevenlabs/Porting/map.json and the package test suite. Matching-release comparison for 3.0.97 to 3.0.104. |
| `@ai-sdk/fal` | `3.0.102` | Packages/swift-ai-fal/Porting/map.json and the package test suite. Matching-release comparison for 3.0.95 to 3.0.102. |
| `@ai-sdk/fish-audio` | `3.0.78` | Packages/swift-ai-fish-audio/Porting/map.json and the package test suite. Matching-release comparison for 3.0.70 to 3.0.78. |
| `@ai-sdk/fireworks` | `3.0.116` | Packages/swift-ai-fireworks/Porting/map.json and the package test suite. Matching-release comparison for 3.0.109 to 3.0.116. |
| `@ai-sdk/gateway` | `4.0.180` | Packages/swift-ai-gateway/Porting/map.json and the package test suite. Matching-release comparison for 4.0.167 to 4.0.180. |
| `@ai-sdk/gmicloud` | `3.0.85` | Packages/swift-ai-gmicloud/Porting/map.json and the package test suite. Matching-release comparison for 3.0.78 to 3.0.85. |
| `@ai-sdk/gladia` | `3.0.100` | Packages/swift-ai-gladia/Porting/map.json and the package test suite. Matching-release comparison for 3.0.93 to 3.0.100. |
| `@ai-sdk/google` | `4.0.149` | Packages/swift-ai-google/Porting/map.json and the package test suite. Matching-release comparison for 4.0.139 to 4.0.149. |
| `@ai-sdk/google-vertex` | `5.0.172` | Packages/swift-ai-google-vertex/Porting/map.json and the package test suite. Matching-release comparison for 5.0.161 to 5.0.172. |
| `@ai-sdk/groq` | `4.0.102` | Packages/swift-ai-groq/Porting/map.json and the package test suite. Matching-release comparison for 4.0.95 to 4.0.102. |
| `@ai-sdk/heygen` | `3.0.43` | Packages/swift-ai-heygen/Porting/map.json and the package test suite. Matching-release comparison for 3.0.36 to 3.0.43. |
| `@ai-sdk/huggingface` | `2.0.114` | Packages/swift-ai-huggingface/Porting/map.json and the package test suite. Matching-release comparison for 2.0.107 to 2.0.114. |
| `@ai-sdk/hume` | `3.0.99` | Packages/swift-ai-hume/Porting/map.json and the package test suite. Matching-release comparison for 3.0.92 to 3.0.99. |
| `@ai-sdk/klingai` | `4.0.103` | Packages/swift-ai-klingai/Porting/map.json and the package test suite. Matching-release comparison for 4.0.96 to 4.0.103. |
| `@ai-sdk/lmnt` | `3.0.36` | `AIProviders.lmnt`, `LMNTSpeechModel`, `LMNTProviderTests.swift` |
| `@ai-sdk/luma` | `3.0.102` | Packages/swift-ai-luma/Porting/map.json and the package test suite. Matching-release comparison for 3.0.95 to 3.0.102. |
| `@ai-sdk/mcp` | `2.0.122` | Packages/swift-ai-mcp/Porting/map.json and the package test suite. Matching-release comparison for 2.0.115 to 2.0.122. |
| `@ai-sdk/minimax` | `3.0.105` | Packages/swift-ai-minimax/Porting/map.json and the package test suite. Matching-release comparison for 3.0.97 to 3.0.105. |
| `@ai-sdk/mistral` | `4.0.107` | Packages/swift-ai-mistral/Porting/map.json and the package test suite. Matching-release comparison for 4.0.99 to 4.0.107. |
| `@ai-sdk/moonshotai` | `3.0.111` | Packages/swift-ai-moonshotai/Porting/map.json and the package test suite. Matching-release comparison for 3.0.104 to 3.0.111. |
| `@ai-sdk/open-responses` | `2.0.106` | Packages/swift-ai-open-responses/Porting/map.json and the package test suite. Matching-release comparison for 2.0.99 to 2.0.106. |
| `@ai-sdk/openai` | `4.0.144` | Packages/swift-ai-openai/Porting/map.json and the package test suite. Matching-release comparison for 4.0.134 to 4.0.144. |
| `@ai-sdk/openai-compatible` | `3.0.112` | Packages/swift-ai-openai-compatible/Porting/map.json and the package test suite. Matching-release comparison for 3.0.105 to 3.0.112. |
| `@ai-sdk/perplexity` | `5.0.55` | Packages/swift-ai-perplexity/Porting/map.json and the package test suite. Matching-release comparison for 5.0.47 to 5.0.55. |
| `@ai-sdk/prodia` | `2.0.102` | Packages/swift-ai-prodia/Porting/map.json and the package test suite. Matching-release comparison for 2.0.95 to 2.0.102. |
| `@ai-sdk/quiverai` | `2.0.103` | Packages/swift-ai-quiverai/Porting/map.json and the package test suite. Matching-release comparison for 2.0.95 to 2.0.103. |
| `@ai-sdk/replicate` | `3.0.102` | Packages/swift-ai-replicate/Porting/map.json and the package test suite. Matching-release comparison for 3.0.95 to 3.0.102. |
| `@ai-sdk/revai` | `3.0.99` | Packages/swift-ai-revai/Porting/map.json and the package test suite. Matching-release comparison for 3.0.92 to 3.0.99. |
| `@ai-sdk/togetherai` | `3.0.115` | Packages/swift-ai-togetherai/Porting/map.json and the package test suite. Matching-release comparison for 3.0.108 to 3.0.115. |
| `@ai-sdk/topaz` | `3.0.46` | Packages/swift-ai-topaz/Porting/map.json and the package test suite. Matching-release comparison for 3.0.39 to 3.0.46. |
| `@ai-sdk/typesafe-ai` | `3.0.59` | Packages/swift-ai-typesafe-ai/Porting/map.json and the package test suite. Matching-release comparison for 3.0.51 to 3.0.59. |
| `@ai-sdk/vercel` | `3.0.30` | `AIProviders.vercel`, `VercelProvider`, `ProviderRegistryVercelTests.swift` |
| `@ai-sdk/voyage` | `2.0.101` | Packages/swift-ai-voyage/Porting/map.json and the package test suite. Matching-release comparison for 2.0.94 to 2.0.101. |
| `@ai-sdk/xai` | `5.0.70` | Packages/swift-ai-xai/Porting/map.json and the package test suite. Matching-release comparison for 5.0.62 to 5.0.70. |
| `@ai-sdk/zai` | `3.0.76` | Packages/swift-ai-zai/Porting/map.json and the package test suite. Matching-release comparison for 3.0.69 to 3.0.76. |
| `@ai-sdk/tencent` | `3.0.23` | Packages/swift-ai-tencent/Porting/map.json and the package test suite. Matching-release comparison for 3.0.16 to 3.0.23. |
| `@ai-sdk/parallel` | `3.0.27` | Packages/swift-ai-parallel/Porting/map.json and the package test suite. Matching-release comparison for 3.0.20 to 3.0.27. |
| `@ai-sdk/scaledown` | `3.0.19` | Packages/swift-ai-scaledown/Porting/map.json and the package test suite. Matching-release comparison for 3.0.12 to 3.0.19. |
| `@ai-sdk/liquid` | `3.0.17` | Packages/swift-ai-liquid/Porting/map.json and the package test suite. Matching-release comparison for 3.0.10 to 3.0.17. |
| `@ai-sdk/subquadratic` | `3.0.15` | Packages/swift-ai-subquadratic/Porting/map.json and the package test suite. Matching-release comparison for 3.0.7 to 3.0.15. |
| `@ai-sdk/inworld` | `3.0.8` | Packages/swift-ai-inworld/Porting/map.json and the package test suite. Matching-release comparison for 3.0.1 to 3.0.8. |
| `@ai-sdk/meta` | `3.0.10` | Packages/swift-ai-meta/Porting/upstream-tests.json |
