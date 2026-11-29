# Weekly upstream audit, 2026-11-29

Canonical source base `39673e9117e8f19c61904d6f7e970afa2c95df8c` on `main`.

Fresh npm metadata covered 98 published packages and four repository placeholders.
The exact registry prefix returned 97 packages and npm search returned
78 scoped packages. Of 58 tracked packages, 55
advanced upstream. No new published provider package appeared.

Verified 110 tracked tarballs against npm SHA-512 and independent SHA-256.
The source and test refs match each release. Across both sides, 1775
tracked test file snapshots were verified byte for byte. The independent out-of-scope review
includes 70 verified tarballs and 756
matching-release test file snapshots. The source review is reviewed.

The [structured audit](WeeklyUpstreamAudit20261129.json) records archive hashes, exact version refs, test mappings,
remaining historical coverage, and Swift version candidates. See the immutable published release
set and verification records for actual Swift tags and consumer results.

## Tracked npm packages

| Package | Prior | Latest | Changed release tests | Disposition |
| --- | --- | --- | ---: | --- |
| `@ai-sdk/alibaba` | `2.0.93` | `2.0.95` | 0 | Alibaba’s explicit catalog keeps the same language request policies for preserved thinking and JSON Schema, plus the same embedding and video routes. Refresh the native npm request identity. |
| `@ai-sdk/amazon-bedrock` | `5.0.146` | `5.0.150` | 0 | Advance the Bedrock request identity and carry the shared Anthropic option through Invoke. The released declaration refactor preserves the existing native Converse and Mantle policies. |
| `@ai-sdk/anthropic` | `4.0.107` | `4.0.111` | 2 | Port the Messages option for retaining the first later system block, match the upstream top-level default and preserve source order, apply cache markers to the last change on textless tool-change messages, align the Fable capability flags and refresh the request identity. |
| `@ai-sdk/anthropic-aws` | `2.0.100` | `2.0.104` | 0 | Advance the workspace adapter request identity and expose the shared Anthropic Messages option, verified through the AWS wire request. |
| `@ai-sdk/assemblyai` | `3.0.85` | `3.0.88` | 1 | Align the request identity with AssemblyAI 3.0.88 and verify that the upstream MP3 fixture still reaches /v2/upload byte for byte after the caller decodes base64 to Foundation Data. |
| `@ai-sdk/azure` | `4.0.130` | `4.0.133` | 0 | Update the Azure wire identity to npm 4.0.133 and inherit the reviewed OpenAI model policy, standard realtime transcription, and Responses SSE behavior. |
| `@ai-sdk/baseten` | `2.1.73` | `2.1.76` | 2 | Port the provider's native System One Decision V4 component and synchronize the Baseten request identity with npm 2.1.76. |
| `@ai-sdk/black-forest-labs` | `2.0.87` | `2.0.89` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/bytedance` | `2.0.88` | `2.0.90` | 0 | Verify dependency and published request identity changes. The existing native adapter uses its own Swift request identity, so no Swift package change is selected. |
| `@ai-sdk/cartesia` | `3.0.78` | `3.0.80` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/cerebras` | `3.0.95` | `3.0.97` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/cohere` | `4.0.86` | `4.0.88` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/deepgram` | `3.1.55` | `3.1.57` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/deepinfra` | `3.0.95` | `3.0.97` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/deepseek` | `3.0.89` | `3.0.91` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/elevenlabs` | `3.0.88` | `3.0.90` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/fal` | `3.0.86` | `3.0.88` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/fireworks` | `3.0.98` | `3.0.100` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/fish-audio` | `3.0.61` | `3.0.63` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/gateway` | `4.0.152` | `4.0.157` | 3 | Redact Gateway BYOK values in telemetry views, preserve original request bodies and failure diagnostics for callers, and support video SSE results up to 512 MiB. Align the native request identity to 4.0.157. |
| `@ai-sdk/gladia` | `3.0.84` | `3.0.86` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/gmicloud` | `3.0.66` | `3.0.68` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/google` | `4.0.124` | `4.0.128` | 6 | Port extended multimodal file inspection for GenerateContent and Interactions, including provider-defined metadata, user and tool-result files, strict validation, Files API URLs and top-level function results. Apply the published Nano Banana 2.1 capability exception and align the SDK request identity. |
| `@ai-sdk/google-vertex` | `5.0.144` | `5.0.149` | 0 | Preserve effective Vertex route selection across the upstream matrix refactor, port shared GenerateContent and Interactions file inspection on Vertex and align the request identity. |
| `@ai-sdk/groq` | `4.0.86` | `4.0.88` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/heygen` | `3.0.27` | `3.0.29` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/huggingface` | `2.0.95` | `2.0.97` | 0 | Verify dependency and published request identity changes. The existing native adapter uses its own Swift request identity, so no Swift package change is selected. |
| `@ai-sdk/hume` | `3.0.83` | `3.0.85` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/klingai` | `4.0.87` | `4.0.89` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/liquid` | `3.0.1` | `3.0.3` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/lmnt` | `3.0.36` | `3.0.36` | 0 | Fresh npm latest equals the recorded Swift review baseline. |
| `@ai-sdk/luma` | `3.0.86` | `3.0.88` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/mcp` | `2.0.102` | `2.0.106` | 5 | Add WebMCP bridge transport and connection-free forwarded tool declarations. Recognize the published MCP Events extension and signed delivery identifiers, route named event requests, and retain HTTP context on typed JSON-RPC errors. |
| `@ai-sdk/minimax` | `3.0.84` | `3.0.88` | 0 | Align the MiniMax request identity with 3.0.88. The TypeScript model-row refactor preserves the options, model IDs and fallback behavior already used by the native language and video adapters. |
| `@ai-sdk/mistral` | `4.0.89` | `4.0.91` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/moonshotai` | `3.0.95` | `3.0.97` | 0 | Moonshot’s explicit catalog keeps its sampling, tool-choice, dynamic-tool, structured-output and reasoning request policies for known and custom IDs. Refresh the native npm request identity. |
| `@ai-sdk/open-responses` | `2.0.89` | `2.0.91` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/openai` | `4.0.122` | `4.0.125` | 6 | Port OpenAI Batch output retention and status metadata, model-specific reasoning and tier rules, standard realtime transcription, and large Responses SSE events. Align the modular request identity with npm 4.0.125. |
| `@ai-sdk/openai-compatible` | `3.0.94` | `3.0.96` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/parallel` | `3.0.11` | `3.0.13` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/perplexity` | `5.0.37` | `5.0.39` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/prodia` | `2.0.86` | `2.0.88` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/provider` | `4.0.39` | `4.0.39` | 0 | Fresh npm latest equals the recorded Swift review baseline. |
| `@ai-sdk/provider-utils` | `5.0.83` | `5.0.85` | 3 | Port the 64 MiB buffered SSE default, caller override, typed overflow and response-body cancellation. Keep the already-buffered nonthrowing helper compatible. |
| `@ai-sdk/quiverai` | `2.0.85` | `2.0.87` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/react` | `4.0.183` | `4.0.189` | 0 | React refreshed its ai dependency. The published bundle, declarations and release tests are byte-identical. Swift keeps its native chat and realtime adapters. |
| `@ai-sdk/replicate` | `3.0.86` | `3.0.88` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/revai` | `3.0.83` | `3.0.85` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/scaledown` | `3.0.3` | `3.0.5` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/tencent` | `3.0.5` | `3.0.7` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/togetherai` | `3.0.96` | `3.0.98` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/topaz` | `3.0.30` | `3.0.32` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/typesafe-ai` | `3.0.42` | `3.0.44` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/vercel` | `3.0.30` | `3.0.30` | 0 | Fresh npm latest equals the recorded Swift review baseline. |
| `@ai-sdk/voyage` | `2.0.85` | `2.0.87` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `@ai-sdk/xai` | `5.0.48` | `5.0.52` | 1 | Port the exact Grok Responses effort policy and preserve JSON arguments through hosted X search and MCP tool lifecycles. Carry the larger Responses event limit through the Swift OpenAI engine and align the xAI request identity with npm 5.0.52. |
| `@ai-sdk/zai` | `3.0.57` | `3.0.59` | 0 | Refresh the native request identity. Published runtime bundle differences are limited to the version stamp and package metadata. Declarations and exact test snapshots are unchanged. |
| `ai` | `7.0.179` | `7.0.184` | 16 | Port per-call warning reporting, four typed tool-loop exits, steering identity and terminal receipts, native ordered reasoning simulation and scoped provider redaction for telemetry. Refresh Swift request and telemetry identity. |

## Provider components and npm seeds

- Baseten 2.1.76 publishes Decision V4 for System One. The Swift component supports choice, score and boolean questions, including image evidence, with mock-transport acceptance based on the exact release tests.
- MCP 2.0.106 adds connection-free tool declarations and a portable WebMCP transport for an injected host model context. Browser discovery and permissions remain the responsibility of the host bridge.
- Inception, SpaceX AI, Specification and Tools remain implementation-free seeds at 0.0.0.

## Other npm packages

| Package | Prior | Latest | Disposition |
| --- | --- | --- | --- |
| `@ai-sdk/angular` | `3.0.179` | `3.0.184` | Angular browser chat binding. Published code and release tests have identical bytes. |
| `@ai-sdk/code-mode` | `1.0.136` | `1.0.141` | Node sandbox code-mode adapter. Only release dependency metadata changed. |
| `@ai-sdk/codemod` | `4.0.4` | `4.0.4` | Unchanged JavaScript AST migration tool. |
| `@ai-sdk/devtools` | `1.0.82` | `1.0.88` | JavaScript development middleware and inspector. Only release dependency metadata changed. |
| `@ai-sdk/durable-agent` | `0.0.1` | `0.0.1` | Unchanged upstream JavaScript durable agent integration. |
| `@ai-sdk/harness` | `1.0.190` | `1.0.196` | JavaScript agent harness adds host-tool result/failure translation and background bridge lifecycle/keepalive behavior. These tests use the external sandbox session and bridge, which SwiftAISDK has no runtime API for. |
| `@ai-sdk/harness-acp` | `1.0.130` | `1.0.136` | ACP agent bridge transport changes connection setup for host-tool HTTP and the protocol version bridge. They require the JavaScript harness ACP runtime. |
| `@ai-sdk/harness-claude-code` | `1.0.194` | `1.0.200` | Claude Code bridge transports provider tool-use and reconnects to/resumes harness-owned sandbox process state. Native Swift has no Claude Code harness product. |
| `@ai-sdk/harness-cline` | `1.0.118` | `1.0.124` | JavaScript Cline CLI harness with a release/dependency stamp refresh. No native provider endpoint. |
| `@ai-sdk/harness-codex` | `1.0.192` | `1.0.198` | JavaScript Codex CLI harness with a release/dependency stamp refresh. No native provider endpoint. |
| `@ai-sdk/harness-cursor` | `1.0.105` | `1.0.111` | JavaScript Cursor CLI harness with a release/dependency stamp refresh. No native provider endpoint. |
| `@ai-sdk/harness-deepagents` | `1.0.190` | `1.0.196` | Node/Python agent harness with a bridge lockfile and dependency refresh. No network model provider surface. |
| `@ai-sdk/harness-fx` | `1.0.106` | `1.0.113` | External agent runtime harness. The new bundle stamp/dependencies preserve the same adapter surface. |
| `@ai-sdk/harness-github-copilot` | `1.0.87` | `1.0.93` | JavaScript Copilot execution harness with dependency and release stamps. No native request adapter. |
| `@ai-sdk/harness-grok-build` | `1.0.129` | `1.0.135` | JavaScript Grok Build execution harness with dependency and release stamp changes. The separate xAI network provider is tracked and evaluated independently. |
| `@ai-sdk/harness-opencode` | `1.0.193` | `1.0.199` | OpenCode sandbox bridge isolates restricted-session project instructions and validates its state directory. This JavaScript/OpenCode bridge is outside native Swift. |
| `@ai-sdk/harness-pi` | `1.0.193` | `1.0.199` | Pi execution harness changes credential lookup and per-session sandbox configuration. This is a CLI/session product, not a model endpoint. |
| `@ai-sdk/inception` | `0.0.0` | `0.0.0` | Published seed at 0.0.0. The archived manifest/empty entry point has no implemented provider. |
| `@ai-sdk/langchain` | `3.0.179` | `3.0.184` | LangChain JS adapter. The release publishers changed only dependency and changelog metadata. |
| `@ai-sdk/llamaindex` | `3.0.179` | `3.0.184` | LlamaIndex JS adapter. The release publishers changed only dependency and changelog metadata. |
| `@ai-sdk/otel` | `1.0.179` | `1.0.184` | JavaScript/OpenTelemetry integration. The published bundle is unchanged, while source metadata and dependencies advance. Native telemetry changes are reviewed separately in ai. |
| `@ai-sdk/policy-opa` | `1.0.179` | `1.0.184` | JavaScript OPA actor/approval adapter introduces a composable approval fallback hook for wrapped MCP tools and shadow evaluations. Swift has no OPA runtime or symbol-keyed JS hook. |
| `@ai-sdk/rsc` | `3.0.179` | `3.0.184` | React Server Components integration, with a dependency-only release. This uses the React server renderer. |
| `@ai-sdk/sandbox-just-bash` | `1.0.190` | `1.0.196` | JavaScript process/sandbox adapter with a dependency-only release. No Swift sandbox component is exposed. |
| `@ai-sdk/sandbox-vercel` | `1.0.190` | `1.0.196` | Vercel JavaScript sandbox provider updates creation and template configuration. The typed JS cloud/sandbox runtime and its tests are outside native model-provider coverage. |
| `@ai-sdk/solid` | `1.2.13` | `1.2.13` | Unchanged Solid browser UI helper. |
| `@ai-sdk/spacexai` | `0.0.0` | `0.0.0` | Published seed at 0.0.0. The archived manifest/empty entry point has no implemented provider. |
| `@ai-sdk/specification` | `0.0.0` | `0.0.0` | Published seed at 0.0.0. The archived manifest/empty entry point has no implemented provider. |
| `@ai-sdk/svelte` | `5.0.179` | `5.0.184` | Svelte browser UI package with dependency-only release. Swift has no corresponding renderer. |
| `@ai-sdk/swarm` | `0.1.39` | `0.1.39` | Unchanged JavaScript multi-agent workflow product. |
| `@ai-sdk/test-server` | `2.0.4` | `2.0.4` | Unchanged Node HTTP fixture server. Native tests inject Swift transports. |
| `@ai-sdk/tool-bash` | `1.0.33` | `1.0.38` | JavaScript sandbox tool declaration with unchanged executable bundle. It requires the upstream sandbox runtime. |
| `@ai-sdk/tool-web-fetch` | `1.0.29` | `1.0.34` | JavaScript sandbox tool and runtime utilities. The release changes the distributed JS bundle/dependency identity without a new Swift model provider component. |
| `@ai-sdk/tools` | `0.0.0` | `0.0.0` | Published seed at 0.0.0. The archived manifest/empty entry point has no implemented provider. |
| `@ai-sdk/tui` | `1.0.180` | `1.0.185` | Node terminal renderer shows approval inputs and escapes invisible format characters in tool and approval content. Native Swift has no terminal renderer, so the changed terminal snapshots remain outside scope. |
| `@ai-sdk/ui-utils` | `1.2.11` | `1.2.11` | Unchanged legacy JavaScript UI utilities. |
| `@ai-sdk/valibot` | `3.0.83` | `3.0.85` | JavaScript Valibot schema bridge with a dependency-only release. Swift uses native schema/JSON representations. |
| `@ai-sdk/vue` | `4.0.179` | `4.0.184` | Vue browser UI binding with a dependency-only release. |
| `@ai-sdk/workflow` | `2.0.111` | `2.0.116` | Vercel Workflow agent now retains provider metadata on empty final text. Its tests run durable JS workflow turns. Native Core retention is reviewed in its own owner. |
| `@ai-sdk/workflow-harness` | `1.0.190` | `1.0.196` | Vercel Workflow adapter for JavaScript harnesses with a dependency-only release. |

## Swift version candidates

| Package | Prior | Candidate | Compatibility |
| --- | --- | --- | --- |
| `swift-ai-alibaba` | `1.2.1` | `1.2.2` | Source-compatible user-agent refresh. Documented model IDs and request behavior are unchanged. |
| `swift-ai-amazon-bedrock` | `1.3.0` | `1.4.0` | Converse and Mantle keep existing routing and public selectors. Invoke exposes the new shared option. The dependency minimum guarantees that the option is available in standalone installations. |
| `swift-ai-anthropic` | `1.5.1` | `1.6.0` | Existing Swift selectors and provider option dictionaries remain source-compatible. Set midConversationSystemMessages to true to preserve the prior wire placement when the first plain system instruction appears after conversation. The bounded Fable alias matcher preserves base-model semantics for dated IDs. |
| `swift-ai-anthropic-aws` | `1.3.1` | `1.4.0` | Existing factories, auth modes and workspace headers remain source-compatible. A new minimum on the Anthropic module guarantees the documented shared request behavior. |
| `swift-ai-assemblyai` | `1.3.0` | `1.3.1` | Existing Data-based transcription and speech selectors remain source compatible. The request carries the current npm user-agent suffix. |
| `swift-ai-azure` | `1.4.0` | `1.5.0` | The Azure provider and audio selectors remain compatible. The OpenAI dependency floor must include the Swift release for this pass. The package continues to use its Azure model/deployment routing and separate MAI and Speech APIs. |
| `swift-ai-baseten` | `1.2.1` | `1.3.0` | Additive AIDecisionProvider conformance, decisionModel(_:), DecisionBasetenModel and BasetenDecisionModelID. Existing Baseten chat and embedding APIs stay source-compatible. Keeps direct Core and OpenAI-Compatible ranges from 1.2.0. Actual OpenAI-Compatible 1.2.0 requires Core 1.3.0 or later, so Core 1.3.0 is the effective minimum. |
| `swift-ai-black-forest-labs` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-cartesia` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-cerebras` | `1.4.0` | `1.4.1` | Source-compatible request identity refresh. |
| `swift-ai-cohere` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-core` | `1.7.0` | `1.8.0` | Public Swift selectors remain source compatible. |
| `swift-ai-deepgram` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-deepinfra` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-deepseek` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-elevenlabs` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-fal` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-fireworks` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-fish-audio` | `1.1.3` | `1.1.4` | Source-compatible request identity refresh. |
| `swift-ai-gateway` | `1.5.0` | `1.6.0` | Additive telemetry-redactor conformances and existing stream metadata case. Existing send-only transport behavior and named model APIs remain available. Requires the Core release that exports AITelemetryRedactingModel and the event-size-aware SSE parser. |
| `swift-ai-gladia` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-gmicloud` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-google` | `1.5.0` | `1.6.0` | Add public GoogleFilePartOptions and GoogleInteractionsFileOptions, and an overload for additional GoogleVideoMetadata layers. Existing callers keep their selectors. Invalid per-file Interactions processing now fails before submission to avoid sending the whole file. Tool result replay sends native top-level function_result steps. |
| `swift-ai-google-vertex` | `1.4.0` | `1.5.0` | Add shared file inspection capabilities for Vertex GenerateContent and Interactions on supported models. SwiftAIGoogle 1.6.0 is required for the shared provider options, function-response file support helper and Interactions supported URL SPI. |
| `swift-ai-groq` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-heygen` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-hume` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-klingai` | `1.1.4` | `1.1.5` | Source-compatible request identity refresh. |
| `swift-ai-liquid` | `1.0.0` | `1.0.1` | Source-compatible request identity refresh. |
| `swift-ai-luma` | `1.1.4` | `1.1.5` | Source-compatible request identity refresh. |
| `swift-ai-mcp` | `1.4.0` | `1.5.0` | Existing Swift client selectors remain available. Forwarded tools have an executor-free typed representation with explicit executor binding for tool loops. The new browser bridge is additive. |
| `swift-ai-minimax` | `1.4.1` | `1.4.2` | Source-compatible user-agent refresh. Existing MiniMax language, image and video model IDs, aliases and request policies retain their behavior. |
| `swift-ai-mistral` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-moonshotai` | `1.3.0` | `1.3.1` | Source-compatible user-agent refresh. Documented model IDs and request behavior are unchanged. |
| `swift-ai-open-responses` | `1.1.3` | `1.1.4` | Source-compatible request identity refresh. |
| `swift-ai-openai` | `1.5.0` | `1.6.0` | Existing selectors remain available. Chat Completions rejects function tools for models that require disabling reasoning and have no none effort. Use Responses for these combinations. Output retention is optional. The new SSE overload requires the Core release for this pass. The Swift capability value adds Sendable conformance. |
| `swift-ai-openai-compatible` | `1.4.1` | `1.4.2` | Source-compatible request identity refresh. |
| `swift-ai-parallel` | `1.0.1` | `1.0.2` | Source-compatible request identity refresh. |
| `swift-ai-perplexity` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-prodia` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-quiverai` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-replicate` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-revai` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-scaledown` | `1.1.0` | `1.1.1` | Source-compatible request identity refresh. |
| `swift-ai-tencent` | `1.0.1` | `1.0.2` | Source-compatible request identity refresh. |
| `swift-ai-togetherai` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-topaz` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-typesafe-ai` | `1.3.1` | `1.3.2` | Source-compatible request identity refresh. |
| `swift-ai-voyage` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |
| `swift-ai-xai` | `1.4.0` | `1.5.0` | The deprecated native Chat Completions shim keeps its existing portable reasoning mapping. The Responses changes require the Swift OpenAI release for this pass for the new shared tool lifecycle and event budget. Existing tool selectors remain available. |
| `swift-ai-zai` | `1.2.1` | `1.2.2` | Source-compatible request identity refresh. |

Mocked/offline Swift tests are used for the port. Paid provider calls are skipped. Historical parity differences are listed in the structured audit.
