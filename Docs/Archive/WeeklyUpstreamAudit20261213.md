# Weekly upstream audit, 2026-12-13

**Publication and public package verification passed.** The [54 modular releases](ReleaseVerification20261213.json) passed standalone CI, and [65 public clients and 58 minimum graphs](PublicConsumerVerification20261213.json) passed. The [umbrella checks](UmbrellaConsumerVerification20261213.json) passed for SwiftAISDK 3.10.0, the preserved 2.8.1 client and the 58-package minimum graph. The [machine-readable audit](WeeklyUpstreamAudit20261213.json) records matching-release refs, archive digests, file dispositions and retained gaps. Earlier missing case translations remain open.

The registry prefix, search and explicit names yielded 101 published packages including ai. Four example names returned HTTP 404 (@ai-sdk/example, @ai-sdk/maintenance-fixture, @ai-sdk/migration-fixture, @ai-sdk/name). Inworld is a new provider. Meta is a new empty seed. Inception, SpaceXAI, specification and tools remain seeds.

## Reviewed baselines

| npm | Prior | Latest | Changed tests | Decision |
| --- | --- | --- | ---: | --- |
| @ai-sdk/alibaba | 2.0.99 | 2.0.104 | 2 | Start and resume DashScope video tasks. Add HappyWan audio references, task type, output format and last-frame metadata. Unary generation remains available. Older Wan models warn when given Wan 3 task options. MOV results report video/quicktime. |
| @ai-sdk/amazon-bedrock | 5.0.155 | 5.0.161 | 9 | Converse tool and schema assertions were removed. The fallback error text and stream events are equivalent. Refresh the @ai-sdk/amazon-bedrock request identity to 5.0.161. |
| @ai-sdk/anthropic | 4.0.115 | 4.0.120 | 10 | Set allowed callers on six web search and fetch tools. Preserve cache writes and per-TTL counts in Messages, batch and streaming iteration metadata. Existing tool signatures remain available. An omitted caller list preserves the service default. Missing, malformed or all-zero TTL splits are omitted from normalized metadata. Raw usage is preserved. |
| @ai-sdk/anthropic-aws | 2.0.108 | 2.0.113 | 1 | Expose Advisor cache writes and TTL splits under shared Anthropic metadata on Claude Platform on AWS. Requires swift-ai-anthropic 1.8.0. The existing anthropic-aws key remains available alongside anthropic. |
| @ai-sdk/assemblyai | 3.0.92 | 3.0.96 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/assemblyai request identity to 3.0.96. |
| @ai-sdk/azure | 4.0.138 | 4.0.142 | 2 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/azure request identity to 4.0.142. |
| @ai-sdk/baseten | 2.1.81 | 2.1.86 | 1 | Tree-shakeable Zod imports and type inference preserve the provider schemas and wire behavior. Refresh the @ai-sdk/baseten request identity to 2.1.86. |
| @ai-sdk/black-forest-labs | 2.0.92 | 2.0.96 | 1 | Generate FLUX 3.1 video with speed modes, typed references, a start frame and pixel-based resolution selection up to UHD. The flux-3-video ID retains draft, keyframe and legacy resolution behavior. Unlisted video IDs use the FLUX 3.1 request format. |
| @ai-sdk/bytedance | 2.0.93 | 2.0.97 | 0 | Published JavaScript is identical after normalizing the package version. Neither provider adds a User-Agent suffix. |
| @ai-sdk/cartesia | 3.0.83 | 3.0.87 | 1 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/cartesia request identity to 3.0.87. |
| @ai-sdk/cerebras | 3.0.101 | 3.0.106 | 2 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/cerebras request identity to 3.0.106. |
| @ai-sdk/cohere | 4.0.91 | 4.0.97 | 6 | Add Transcribe 2 and Nano, mixed embeddings, Rerank 5 spans, chat controls, billing, log probabilities and reasoning. |
| @ai-sdk/deepgram | 3.1.61 | 3.1.66 | 5 | Expose transcription intelligence, entity and speaker metadata, response warnings, repeated keyterms, usage redaction and repeated speech tags. Audio usage stays in seconds. Feature token counts live in provider metadata. Only final Nova parts carry per-channel speaker and entity data. Flux warns on entity detection. |
| @ai-sdk/deepinfra | 3.0.102 | 3.0.107 | 1 | Tree-shakeable Zod imports and type inference preserve the provider schemas and wire behavior. Refresh the @ai-sdk/deepinfra request identity to 3.0.107. |
| @ai-sdk/deepseek | 3.0.94 | 3.0.98 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/deepseek request identity to 3.0.98. |
| @ai-sdk/elevenlabs | 3.0.93 | 3.0.97 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/elevenlabs request identity to 3.0.97. |
| @ai-sdk/fal | 3.0.91 | 3.0.95 | 1 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/fal request identity to 3.0.95. |
| @ai-sdk/fireworks | 3.0.104 | 3.0.109 | 1 | Tree-shakeable Zod imports and type inference preserve the provider schemas and wire behavior. Refresh the @ai-sdk/fireworks request identity to 3.0.109. |
| @ai-sdk/fish-audio | 3.0.66 | 3.0.70 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/fish-audio request identity to 3.0.70. |
| @ai-sdk/gateway | 4.0.163 | 4.0.167 | 10 | Refresh the Gateway request identifier and verify Live input and context validation with the 4.0.167 scenarios. Swift already validates single-part messages and omits unset properties. Existing open model strings accept the additional upstream IDs. |
| @ai-sdk/gladia | 3.0.89 | 3.0.93 | 1 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/gladia request identity to 3.0.93. |
| @ai-sdk/gmicloud | 3.0.73 | 3.0.78 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/gmicloud request identity to 3.0.78. |
| @ai-sdk/google | 4.0.133 | 4.0.139 | 10 | Support Gemini Nano Banana 3, 8K output, image tasks, base images and masks. Preserve signed built-in tool calls, errors and MCP identity in Interactions history and streams. Image references are language model file options. The image model still rejects a separate mask. Unknown provider-executed tools are dropped with warnings. Client functions retain their own step types. |
| @ai-sdk/google-vertex | 5.0.155 | 5.0.161 | 4 | Adopt the shared Google signed Interactions replay and image metadata on Vertex AI. Requires swift-ai-google 1.8.0. Vertex 5.0.161 preserves embedding slice behavior. The direct test edits remove unused bindings or casts. GoogleVertexFileInspectionTests covers a signed MCP round trip through the shared converter. |
| @ai-sdk/groq | 4.0.91 | 4.0.95 | 1 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/groq request identity to 4.0.95. |
| @ai-sdk/heygen | 3.0.32 | 3.0.36 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/heygen request identity to 3.0.36. |
| @ai-sdk/huggingface | 2.0.102 | 2.0.107 | 0 | The shared record guard for error and response.failed events matches Swift object decoding. Keep the independent Swift request identifier. |
| @ai-sdk/hume | 3.0.88 | 3.0.92 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/hume request identity to 3.0.92. |
| @ai-sdk/inworld | new | 3.0.1 | 5 | Add TTS 2 and Flash synthesis with alignment, STT 1 transcription, word timestamps and Basic authentication. |
| @ai-sdk/klingai | 4.0.92 | 4.0.96 | 5 | Kling 4 image and video generation with key-only authentication, task queries, input routing, validated downloads, billing and usage. Preserve legacy video passthrough. |
| @ai-sdk/liquid | 3.0.6 | 3.0.10 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/liquid request identity to 3.0.10. |
| @ai-sdk/lmnt | 3.0.36 | 3.0.36 | 0 | No registry version change. Prior coverage limits retained. |
| @ai-sdk/luma | 3.0.91 | 3.0.95 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/luma request identity to 3.0.95. |
| @ai-sdk/mcp | 2.0.110 | 2.0.115 | 7 | Bound automatic MCP tool pagination, route progress and cancellation, and add acknowledged change subscriptions on protocol 2026-07-28. Client identity stays at 1.0.0. The HTTP user agent follows the 2.0.115 archive. Custom transports retain default implementations and can opt into inbound notifications. Manual pagination stays unbounded. |
| @ai-sdk/minimax | 3.0.92 | 3.0.97 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/minimax request identity to 3.0.97. |
| @ai-sdk/mistral | 4.0.95 | 4.0.99 | 5 | Chat and stream usage now split reasoning from text and preserve raw usage. Null reasoning remains absent and text is clamped at zero. |
| @ai-sdk/moonshotai | 3.0.100 | 3.0.104 | 1 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/moonshotai request identity to 3.0.104. |
| @ai-sdk/open-responses | 2.0.94 | 2.0.99 | 1 | Tree-shakeable Zod imports and type inference preserve the provider schemas and wire behavior. Refresh the @ai-sdk/open-responses request identity to 2.0.99. |
| @ai-sdk/openai | 4.0.130 | 4.0.134 | 13 | Add Responses audio and hosted or client video understanding on gpt-6.3-astra. Support a custom Responses provider option key and control automatic encrypted reasoning with previousResponseId. Chat and dated snapshots do not acquire media support. Clients fulfill video metadata and read calls. Client execution defaults to stateless requests without a conversation and rejects previousResponseId. |
| @ai-sdk/openai-compatible | 3.0.100 | 3.0.105 | 1 | Tree-shakeable Zod imports and type inference preserve the provider schemas and wire behavior. Refresh the @ai-sdk/openai-compatible request identity to 3.0.105. |
| @ai-sdk/parallel | 3.0.16 | 3.0.20 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/parallel request identity to 3.0.20. |
| @ai-sdk/perplexity | 5.0.42 | 5.0.47 | 0 | Tree-shakeable Zod imports and type inference preserve the provider schemas and wire behavior. Refresh the @ai-sdk/perplexity request identity to 5.0.47. |
| @ai-sdk/prodia | 2.0.91 | 2.0.95 | 2 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/prodia request identity to 2.0.95. |
| @ai-sdk/provider | 4.0.40 | 4.0.40 | 0 | No registry version change. Prior coverage limits retained. |
| @ai-sdk/provider-utils | 5.0.88 | 5.0.92 | 8 | Represent summary markers on native AIMessage and omit them from provider prompt conversion. Reviewed in-place header merging with the Swift dictionary precedence. The eight release test edits emit the same JavaScript. Verified native history, binary data, typed references and GET response behavior. |
| @ai-sdk/quiverai | 2.0.90 | 2.0.95 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/quiverai request identity to 2.0.95. |
| @ai-sdk/react | 4.0.196 | 4.0.201 | 0 | Published JavaScript is identical after normalizing the package version. React metadata casts and MCP app renderer type defaults have no native effect. |
| @ai-sdk/replicate | 3.0.91 | 3.0.95 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/replicate request identity to 3.0.95. |
| @ai-sdk/revai | 3.0.88 | 3.0.92 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/revai request identity to 3.0.92. |
| @ai-sdk/scaledown | 3.0.8 | 3.0.12 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/scaledown request identity to 3.0.12. |
| @ai-sdk/subquadratic | 3.0.2 | 3.0.7 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/subquadratic request identity to 3.0.7. |
| @ai-sdk/tencent | 3.0.11 | 3.0.16 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/tencent request identity to 3.0.16. |
| @ai-sdk/togetherai | 3.0.103 | 3.0.108 | 1 | Tree-shakeable Zod imports and type inference preserve the provider schemas and wire behavior. Refresh the @ai-sdk/togetherai request identity to 3.0.108. |
| @ai-sdk/topaz | 3.0.35 | 3.0.39 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/topaz request identity to 3.0.39. |
| @ai-sdk/typesafe-ai | 3.0.47 | 3.0.51 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/typesafe-ai request identity to 3.0.51. |
| @ai-sdk/vercel | 3.0.30 | 3.0.30 | 0 | No registry version change. Prior coverage limits retained. |
| @ai-sdk/voyage | 2.0.90 | 2.0.94 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/voyage request identity to 2.0.94. |
| @ai-sdk/xai | 5.0.57 | 5.0.62 | 3 | Refresh the request identity and preserve raw Responses usage with normalized cache and reasoning arithmetic. |
| @ai-sdk/zai | 3.0.64 | 3.0.69 | 0 | Published JavaScript is identical after normalizing the package version. Refresh the @ai-sdk/zai request identity to 3.0.69. |
| ai | 7.1.1 | 7.1.5 | 62 | Port message summaries, exchange grouping and bounded selection, history validation, tool output rewriting and usage accumulation. Share the request retry budget across setup and retryable pre-output errors. Check OpenAI accepted SSE and custom provider lookup. Browser WebSocket chat envelope validation, Firefox Fetch reconnect and Node integrations are outside existing Swift adapters. |

## Other registry entries

| npm | Prior | Latest | Changed tests | Scope |
| --- | --- | --- | ---: | --- |
| @ai-sdk/angular | 3.0.191 | 3.0.195 | 0 | Angular components and hooks. No corresponding native Swift package or provider component. |
| @ai-sdk/code-mode | 2.0.1 | 2.0.5 | 2 | QuickJS tool execution. No corresponding native Swift package or provider component. |
| @ai-sdk/codemod | 4.0.4 | 4.0.6 | 1 | JavaScript source migration tooling. No corresponding native Swift package or provider component. |
| @ai-sdk/devtools | 1.0.95 | 1.0.99 | 1 | JavaScript development server and inspector. No corresponding native Swift package or provider component. |
| @ai-sdk/durable-agent | 0.0.1 | 0.0.1 | 0 | JavaScript durable agent runtime. No corresponding native Swift package or provider component. No version change. |
| @ai-sdk/harness | 1.0.203 | 1.0.209 | 20 | Node agent orchestration. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-acp | 1.0.143 | 1.0.149 | 5 | JavaScript harness adapter for acp. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-claude-code | 1.0.207 | 1.0.213 | 4 | JavaScript harness adapter for claude-code. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-cline | 1.0.131 | 1.0.137 | 2 | JavaScript harness adapter for cline. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-codex | 1.0.205 | 1.0.211 | 3 | JavaScript harness adapter for codex. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-cursor | 1.0.118 | 1.0.124 | 0 | JavaScript harness adapter for cursor. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-deepagents | 1.0.203 | 1.0.209 | 3 | JavaScript harness adapter for deepagents. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-fx | 1.0.120 | 1.0.126 | 0 | JavaScript harness adapter for fx. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-github-copilot | 1.0.100 | 1.0.106 | 1 | JavaScript harness adapter for github-copilot. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-grok-build | 1.0.142 | 1.0.148 | 1 | JavaScript harness adapter for grok-build. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-opencode | 1.0.206 | 1.0.212 | 2 | JavaScript harness adapter for opencode. No corresponding native Swift package or provider component. |
| @ai-sdk/harness-pi | 1.0.206 | 1.0.212 | 8 | JavaScript harness adapter for pi. No corresponding native Swift package or provider component. |
| @ai-sdk/inception | 0.0.0 | 0.0.0 | 0 | No provider implementation in the seed archive. No version change. |
| @ai-sdk/langchain | 3.0.191 | 3.0.196 | 2 | LangChain JS stream conversion, including historical reasoning and citation filtering. No corresponding native Swift package or provider component. |
| @ai-sdk/llamaindex | 3.0.191 | 3.0.195 | 0 | LlamaIndex JS stream adapter. No corresponding native Swift package or provider component. |
| @ai-sdk/meta | new | 0.0.0 | 0 | No provider implementation in the seed archive. The entry point exports an empty object. No release tag was found. |
| @ai-sdk/otel | 1.0.191 | 1.0.196 | 5 | JavaScript OpenTelemetry exporter, including Anthropic compaction text. No corresponding native Swift package or provider component. |
| @ai-sdk/policy-opa | 2.0.1 | 2.0.5 | 3 | JavaScript Open Policy Agent bindings. No corresponding native Swift package or provider component. |
| @ai-sdk/rsc | 3.0.191 | 3.0.196 | 2 | React Server Components state patching and streaming. No corresponding native Swift package or provider component. |
| @ai-sdk/sandbox-just-bash | 1.0.203 | 1.0.209 | 0 | JavaScript shell sandbox. No corresponding native Swift package or provider component. |
| @ai-sdk/sandbox-vercel | 1.0.203 | 1.0.209 | 0 | Vercel sandbox runtime bindings. No corresponding native Swift package or provider component. |
| @ai-sdk/solid | 1.2.13 | 1.2.13 | 0 | Solid UI hooks. No corresponding native Swift package or provider component. No version change. |
| @ai-sdk/spacexai | 0.0.0 | 0.0.0 | 0 | No provider implementation in the seed archive. No version change. |
| @ai-sdk/specification | 0.0.0 | 0.0.0 | 0 | No provider implementation in the seed archive. No version change. |
| @ai-sdk/svelte | 5.0.191 | 5.0.195 | 0 | Svelte UI bindings. No corresponding native Swift package or provider component. |
| @ai-sdk/swarm | 0.1.39 | 0.1.39 | 0 | Experimental JavaScript agent orchestration. No corresponding native Swift package or provider component. No version change. |
| @ai-sdk/test-server | 2.0.4 | 2.0.5 | 0 | JavaScript test server. No corresponding native Swift package or provider component. |
| @ai-sdk/tool-bash | 2.0.1 | 2.0.5 | 0 | Standalone Node shell tool. No corresponding native Swift package or provider component. |
| @ai-sdk/tool-web-fetch | 2.0.1 | 2.0.5 | 1 | Standalone JavaScript web fetch tool. No corresponding native Swift package or provider component. |
| @ai-sdk/tools | 0.0.0 | 0.0.0 | 0 | No provider implementation in the seed archive. No version change. |
| @ai-sdk/tui | 1.0.192 | 1.0.196 | 2 | Terminal UI components. No corresponding native Swift package or provider component. |
| @ai-sdk/ui-utils | 1.2.11 | 1.2.11 | 0 | Legacy internal UI utilities. No corresponding native Swift package or provider component. No version change. |
| @ai-sdk/valibot | 3.0.88 | 3.0.92 | 0 | TypeScript schema adapter. No corresponding native Swift package or provider component. |
| @ai-sdk/vue | 4.0.191 | 4.0.195 | 1 | Vue reactive bindings. No corresponding native Swift package or provider component. |
| @ai-sdk/workflow | 2.0.123 | 2.0.127 | 14 | Workflow persistence and resumable JavaScript operations. No corresponding native Swift package or provider component. |
| @ai-sdk/workflow-harness | 1.0.203 | 1.0.209 | 0 | Workflow adapter for the Node harness. No corresponding native Swift package or provider component. |

## Historical test evidence

For files with the same release SHA-256, the audit preserves earlier platform exclusions, exact file references and known gaps. The previous full run confirmed all 718 named functions across 179 Swift files and 38 test roots. It distinguished the two ElevenLabs functions with identical names by their suites. The structured functionReferences entries identify 742 named Swift tests. A file reference does not establish that every case has a Swift translation. 6 unchanged files still need individual mappings or a scope decision. The number of previously recorded test gaps without a mapping is 0.

## Test runs

The focused suites cover Inworld (15), Cohere (61), Mistral (60), Gladia (54), KlingAI (33), Black Forest Labs (49) and Alibaba (92). Local-source compatibility passed in groups of 12, 12 and 42. The first package sweep exposed a Mistral test socket shared by two connections. Separate sockets passed 15 consecutive focused runs and the full Mistral suite. The first docs check ran out of disk space while linking. The second sweep passed all 58 package roots. Compatibility exposed a stale Cohere alias assertion and a stream cancellation race. Corrected the catalog expectation, checked cancellation at stream EOF and passed the new regression plus 1,768 compatibility tests. Disabling automatic maintenance in the temporary Git fixture resolved the tooling cleanup failure. All 55 tooling tests passed. The docs rerun built 110 pages with a clean check.

Anthropic (218), Anthropic AWS (17), Gateway (191) and OpenAI (412) passed their package suites. Local-source groups passed 128, 41 and 187 tests respectively. OpenAI includes 78 matching-release media calls covering 90 assertions plus the previously missing OpenRouter error. The first OpenAI compatibility invocation stopped on two unregistered fixtures. The rerun used the corrected map. The next complete run passed all 4,064 tests in 58 package roots and 1,768 compatibility tests. The 55 tooling tests, generation, dependency isolation and provider versions passed on this intermediate tree. The documentation check had zero diagnostics and the build produced 110 pages.

Deepgram passed 97 tests and 3 local compatibility tests. Its examples include 33 release responses, the complete Galileo recording transcript fixture, and a 250,000-word case. The initial builds exposed a macOS 13-only string operation and a private test helper. The first full Deepgram run also caught a stale ordering expectation. Google passed 216 tests and Vertex passed 67, including a signed MCP collision round trip. The first Google suite exposed a Nano Banana 2.1 regression when checking the capabilities for version 3. Kept the older routing constraint and used the published effort levels. The corrected local Google and Vertex compatibility group passed 143 tests. The next full run passed 4,079 standalone tests in 58 roots and 1,768 compatibility tests. The 15 new tests were in Deepgram, Google and Vertex. All 55 tooling tests, generator, isolation and version checks passed. The published-base check had zero diagnostics. The build generated 110 pages.

MCP passed 18 focused tests, 236 package tests and 33 compatibility tests against local sources. The first progress fixture encoded an absent legacy resultType as null. Correcting the fixture preserved strict validation. The Swift tests use the released inline notifications, cancellation reasons and HTTP SSE messages. They cover 100 automatic tool pages, duplicate and cyclic cursors, the 1,024 identifier limit and 60-second retention, independent observers, both protocol eras, acknowledgment and termination of concurrent subscriptions. The complete run passed 4,097 package tests and 1,768 compatibility tests. Only the MCP test count changed. Eight other checks passed, including all 55 tooling tests, the published-base site check and the 110-page build.

Both [standalone CI attempts for MCP 1.6.0](https://github.com/SwiftAISDK/swift-ai-mcp/actions/runs/49054703569) compiled the package and then failed `resetInactivityTimeoutAndEnforceTotal` with an unexpected 100 ms timeout. The test previously depended on real sleeps to deliver updates before that deadline. The repair uses a manually advanced clock to reproduce the matching-release fake-timer scenario. It checks both the inactivity reset and the 250 ms maximum while the client retains its production clock and timeout values.

## Fixture review

The review compared 440 test assets across five Git trees for 57 releases. All 25 new, changed or initially adopted non-snapshot assets match the source Git blobs. The Deepgram combined feature snapshot matches row 17 of the intelligence fixture. The Cohere snapshot changed in eight cases. The original translations asserted both text cases. A dedicated follow-up covers all four unary and four streaming snapshots, including usage, reasoning, citations, tool calls and empty arguments. An isolated copy passed. The first canonical run found an out-of-date embedded XCTest bundle with 13 of 20 resources. Rebuilding that test product restored all resources, and both the focused and full 63-test package runs passed. This adds six unmodified release fixtures and one translated snapshot file after the full MCP run. Final local verification must include these files. Earlier checks record the state at the time of each run. Paid live tests were disabled. The full suite, dependency closure, deterministic exports, minimum graphs, canonical CI, publication and consumer checks must pass on the final source.

| Check | Result |
| --- | --- |
| batch-inworld | passed |
| batch-cohere | passed |
| batch-mistral | passed |
| batch-gladia | passed |
| batch-compat | passed |
| batch-packages | failed |
| batch-generated | passed |
| batch-core-isolation | passed |
| batch-isolation | passed |
| batch-versions | passed |
| batch-tools | passed |
| batch-docs-ci | passed |
| batch-docs-check | failed |
| batch-docs-build | passed |
| fix-mistral | passed |
| kling-test2 | passed |
| kling-compat | passed |
| bfl-test2 | passed |
| ali-test3 | passed |
| media-compat2 | passed |
| gen-media | passed |
| inventory-media | passed |
| media-closure | passed |
| media-evidence | passed |
| media-generated | passed |
| media-core-isolation | passed |
| media-isolation | passed |
| media-versions | passed |
| media-tools | failed |
| media-packages | failed |
| media-docs-ci | passed |
| media-docs-check | passed |
| media-docs-build | passed |
| release-focus | passed |
| release-tooling | passed |
| catalog-focus | passed |
| catalog-full | failed |
| cancelled-eof-before | failed |
| cancelled-eof-after | passed |
| cancelled-eof-core | passed |
| cancelled-eof-compat | passed |
| cancelled-eof-all | passed |
| advisor-native | passed |
| advisor-all | passed |
| advisor-aws | passed |
| advisor-compat | passed |
| gateway-live | passed |
| gateway-suite | passed |
| gateway-compat | passed |
| oa-focus | passed |
| oa-suite | passed |
| oa-compat | failed |
| oa-compat2 | passed |
| gen-oa | passed |
| inventory-providers | passed |
| providers-closure | passed |
| providers-evidence | passed |
| providers-evidence2 | passed |
| providers-packages | passed |
| providers-generated | passed |
| providers-core-isolation | passed |
| providers-isolation | passed |
| providers-versions | passed |
| providers-tools | passed |
| providers-docs-ci | passed |
| providers-docs-check | passed |
| providers-docs-build | passed |
| deep-intelligence | failed |
| deep-intelligence2 | passed |
| deep-query | failed |
| deep-query2 | passed |
| deep-suite | failed |
| deep-suite2 | passed |
| deep-compat | passed |
| google-smoke | passed |
| google-signed | passed |
| google-images | passed |
| google-suite | failed |
| vertex-signed | passed |
| google-vertex-suite | passed |
| google-compat | passed |
| google-catalog2 | passed |
| google-suite2 | passed |
| google-vertex-suite2 | passed |
| google-compat2 | passed |
| recognition-generated | passed |
| recognition-inventory | passed |
| recognition-closure | passed |
| recognition-evidence | passed |
| recognition-tools | passed |
| recognition-packages | passed |
| recognition-core-isolation | passed |
| recognition-isolation | passed |
| recognition-versions | passed |
| recognition-docs-ci | passed |
| recognition-docs-check | passed |
| recognition-docs-build | passed |
| protocol-compile | passed |
| mcp-focus1 | failed |
| mcp-focus2 | passed |
| mcp-focus3 | passed |
| mcp-focus4 | passed |
| mcp-suite | passed |
| mcp-compat | passed |
| protocol-generate | passed |
| protocol-inventory | passed |
| protocol-closure | passed |
| protocol-packages | passed |
| protocol-generated | passed |
| protocol-core-isolation | passed |
| protocol-isolation | passed |
| protocol-versions | passed |
| protocol-tools | passed |
| protocol-docs-ci | passed |
| protocol-docs-check | passed |
| protocol-docs-build | passed |
| protocol-asset-preflight | passed |
| protocol-assets | passed |
| protocol-receipts | passed |
| protocol-evidence | passed |
| snapshot-preview1 | passed |
| cohere-snapshot-generate | passed |
| cohere-snapshot-focused | failed |
| cohere-snapshot-focused2 | passed |
| cohere-snapshot-suite | passed |
| cohere-snapshot-compat | passed |
| fixtures-packages | passed |
| fixtures-tools | passed |
| core-retry-tests2 | passed |
| core-more-focused | passed |
| core-speech-history | passed |
| xai-history3 | passed |
| bedrock-history1 | passed |
| mistral-history1 | passed |
| anthropic-history1 | passed |
| core-accepted-compat2 | passed |
| core-typed-compat1 | failed |
| core-typed-compat2 | passed |
| ui-suite1 | passed |
| core-mapping | passed |
| core-closure | passed |
| final-packages | passed |
| final-generated | passed |
| final-core-isolation | passed |
| final-isolation | passed |
| final-versions | passed |
| final-tools | passed |
| final-docs-ci | passed |
| final-docs-check | passed |
| final-docs-build | passed |
| final-distributions | passed |

## Core and UI verification

Reviewed 62 ai and eight provider-utils changed test files at the exact release ref. Native translations cover history, summaries, token usage, validation, setup retries and OpenAI accepted streams. The TypeScript and runtime-only exclusions are recorded per file. The wider typed-output route exposed seven regressions. Kept the existing structured parsers and put early retry detection in the opening attempt. All 85 targeted compatibility tests passed. The earlier complete fixture tree passed 4,099 tests across 58 roots and 1,768 compatibility tests. The final tree includes the latest core changes and additional historical tests.

## Unchanged upstream scenarios still open

- packages/open-responses/src/open-responses-extension.test.ts — The unchanged release test targets a registry that Swift still lacks. Its bare and namespaced extension codecs, reserved wire names and duplicate capability rules are an open Open Responses provider gap.
- packages/provider-utils/src/json-binary-field-scanner.test.ts — The unchanged JavaScript scanner extracts base64 values at declarative paths with streaming placeholders. Swift decodes typed wire envelopes and has bounded HTTP/SSE parsers but does not expose binary path extraction with these semantics. Keep missing native path, duplicate-key, placeholder and memory-bound cases open.
- packages/ai/src/generate-text/stream-text-with-minimal-retention.test.ts — The unchanged test compares standard and low-memory stream facades. Swift retains step results and exposes the ordinary facade. The separate demand and retention contract, ownership, cancellation and callback timing remain open.
- packages/ai/src/realtime/realtime-command-tracker.test.ts — Swift completes sends after serialization and write and caps pending writes. The TypeScript tracker also handles acknowledgments, timeouts, and command ID reuse across a live connection. Those native acceptance scenarios remain open.
- packages/ai/src/realtime/realtime-event-reducer.test.ts — The released realtime reducer assembles UI history, preserving delayed input transcripts and tool names. Swift exposes normalized wire events and separate language UI stream reduction. This integrated realtime projection remains open.
- packages/ai/src/realtime/realtime-provider-transport.test.ts — The test exercises provider-managed session setup, bounded cleanup, media ownership and provider continuation after tool output. Swift currently owns the WebSocket lifecycle, so the separate provider-delegated contract remains open.

The audit JSON also records 14 historical files with partial references.

## Final local acceptance

The complete current-source package sweep passed 4,133 tests in 58 standalone roots and 1,771 compatibility tests.
All 55 tooling tests passed.
Two dry-run exports from the same 54-unit source plan were byte-identical.
The published-base documentation check passed and the build produced 110 pages.
Deterministic full-catalog exports, 58 standalone package suites, 58 minimum and 58 latest consumers, a mixed consumer and an umbrella consumer passed.
The staged check found one trailing blank line in CanonicalJSON.swift. After removing it, the core package suite passed and two exports from the refreshed plan matched.
