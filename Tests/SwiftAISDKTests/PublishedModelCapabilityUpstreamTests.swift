import Testing
import SwiftAISDK

// Compare Swift package re-exports with representative entries from the matching npm model catalogs.
@Suite struct PublishedModelCapabilityUpstreamTests {
    @Test func releasedProviderLookupsResolvePublishedEndpointsWithoutCredentials() {
        assertEndpoints(alibabaModelCapabilities("happywan"), model: "happywan", names: ["video"])
        assertEndpoints(alibabaModelCapabilities("qwen-coder"), model: "qwen-coder", names: ["chat"])
        assertEndpoints(anthropicModelCapabilities(for: "claude-fable-5"), model: "claude-fable-5", names: ["messages"])
        assertEndpoints(anthropicAwsModelCapabilities("claude-fable-5"), model: "claude-fable-5", names: ["messages"])
        assertEndpoints(assemblyaiModelCapabilities("assemblyai-stt-3-7"), model: "assemblyai-stt-3-7", names: ["transcription"])
        assertEndpoints(basetenModelCapabilities("Qwen/Qwen3-235B-A22B-Instruct-2507"), model: "Qwen/Qwen3-235B-A22B-Instruct-2507", names: ["chat"])
        assertEndpoints(blackForestLabsModelCapabilities("flux-3.1-video"), model: "flux-3.1-video", names: ["video"])
        assertEndpoints(blackForestLabsModelCapabilities("flux-2-flex"), model: "flux-2-flex", names: ["image"])
        assertEndpoints(byteDanceModelCapabilities("dola-seedream-5-0-pro-260628"), model: "dola-seedream-5-0-pro-260628", names: ["image"])
        assertEndpoints(cartesiaModelCapabilities("ink-2"), model: "ink-2", names: ["realtime", "transcription"])
        assertEndpoints(cerebrasModelCapabilities("gemma-4-31b"), model: "gemma-4-31b", names: ["chat"])
        #expect(cohereModelCapabilities("command") == nil)
        assertEndpoints(cohereModelCapabilities("command-a-03-2025"), model: "command-a-03-2025", names: ["chat"])
        assertEndpoints(cohereModelCapabilities("cohere-transcribe-2.0"), model: "cohere-transcribe-2.0", names: ["transcription"])
        assertEndpoints(deepgramModelCapabilities("aura"), model: "aura", names: ["speech"])
        assertEndpoints(deepInfraModelCapabilities("01-ai/Yi-34B-Chat"), model: "01-ai/Yi-34B-Chat", names: ["chat"])
        assertEndpoints(deepSeekModelCapabilities("deepseek-flash"), model: "deepseek-flash", names: ["chat", "responses"])
        assertEndpoints(elevenLabsModelCapabilities("eleven_flash_v2"), model: "eleven_flash_v2", names: ["speech"])
        assertEndpoints(falModelCapabilities("bria/text-to-image/3.2"), model: "bria/text-to-image/3.2", names: ["image"])
        assertEndpoints(fireworksModelCapabilities("accounts/fireworks/models/SSD-1B"), model: "accounts/fireworks/models/SSD-1B", names: ["image"])
        assertEndpoints(fishAudioModelCapabilities("s1"), model: "s1", names: ["speech"])
        assertEndpoints(gladiaModelCapabilities("solaria-1"), model: "solaria-1", names: ["transcription"])
        assertEndpoints(gmicloudModelCapabilities("MiniMaxAI/MiniMax-M3"), model: "MiniMaxAI/MiniMax-M3", names: ["chat"])
        assertEndpoints(googleModelCapabilities("gemini-2.5-flash-image"), model: "gemini-2.5-flash-image", names: ["generateContent", "image", "interactions"])
        assertEndpoints(groqModelCapabilities("deepseek-r1-distill-llama-70b"), model: "deepseek-r1-distill-llama-70b", names: ["chat"])
        assertEndpoints(heygenModelCapabilities("heygen-decision-1"), model: "heygen-decision-1", names: ["decision"])
        assertEndpoints(huggingFaceModelCapabilities("Qwen/Qwen2.5-7B-Instruct"), model: "Qwen/Qwen2.5-7B-Instruct", names: ["responses"])
        assertEndpoints(humeModelCapabilities(""), model: "", names: ["speech"])
        assertEndpoints(inworldModelCapabilities("inworld-tts-2"), model: "inworld-tts-2", names: ["speech"])
        assertEndpoints(inworldModelCapabilities("inworld/inworld-stt-1"), model: "inworld/inworld-stt-1", names: ["transcription"])
        assertEndpoints(klingaiModelCapabilities("kling-4.0"), model: "kling-4.0", names: ["video"])
        assertEndpoints(klingaiModelCapabilities("kling-image-4.0"), model: "kling-image-4.0", names: ["image"])
        assertEndpoints(klingaiModelCapabilities("kling-v1-i2v"), model: "kling-v1-i2v", names: ["video"])
        assertEndpoints(liquidModelCapabilities("d1.2"), model: "d1.2", names: ["decision"])
        assertEndpoints(lumaModelCapabilities("photon-1"), model: "photon-1", names: ["image"])
        assertEndpoints(minimaxModelCapabilities("MiniMax-H3"), model: "MiniMax-H3", names: ["video"])
        assertEndpoints(mistralModelCapabilities("labs-leanstral-1-5"), model: "labs-leanstral-1-5", names: ["chat", "conversation"])
        assertEndpoints(moonshotaiModelCapabilities("kimi-k2.5"), model: "kimi-k2.5", names: ["chat"])
        assertEndpoints(openaiModelCapabilities("gpt-6-luna"), model: "gpt-6-luna", names: ["chat", "decision", "responses"])
        assertEndpoints(parallelModelCapabilities("fast"), model: "fast", names: ["decision"])
        assertEndpoints(perplexityModelCapabilities("fast"), model: "fast", names: ["agent"])
        assertEndpoints(prodiaModelCapabilities("inference.flux-fast.schnell.txt2img.v2"), model: "inference.flux-fast.schnell.txt2img.v2", names: ["image"])
        assertEndpoints(quiveraiModelCapabilities("arrow-2"), model: "arrow-2", names: ["image", "responses"])
        assertEndpoints(replicateModelCapabilities("black-forest-labs/flux-1.1-pro"), model: "black-forest-labs/flux-1.1-pro", names: ["image"])
        assertEndpoints(revaiModelCapabilities("fusion"), model: "fusion", names: ["transcription"])
        assertEndpoints(scaleDownModelCapabilities("classify"), model: "classify", names: ["decision"])
        assertEndpoints(tencentModelCapabilities("deepseek-v4-pro-0813"), model: "deepseek-v4-pro-0813", names: ["chat"])
        assertEndpoints(togetheraiModelCapabilities("Qwen/Qwen2.5-Coder-32B-Instruct"), model: "Qwen/Qwen2.5-Coder-32B-Instruct", names: ["chat", "completion"])
        assertEndpoints(topazModelCapabilities("proteus"), model: "proteus", names: ["video"])
        assertEndpoints(typeSafeAiModelCapabilities("jev-1.13.0"), model: "jev-1.13.0", names: ["decision"])
        assertEndpoints(voyageModelCapabilities("rerank-1"), model: "rerank-1", names: ["reranking"])
        assertEndpoints(xaiModelCapabilities(""), model: "", names: ["speech", "transcription"])
        assertEndpoints(zaiModelCapabilities("autoglm-phone-multilingual"), model: "autoglm-phone-multilingual", names: ["chat"])
    }

    @Test func preservesMistralAvailabilityAndUnknownModelBehavior() {
        #expect(mistralModelCapabilities("mistral-large-latest")?.availability?.status != nil)
        #expect(mistralModelCapabilities("swift-ai-unknown-model") == nil)
        #expect(googleModelCapabilities("swift-ai-unknown-model") == nil)
    }

    private func assertEndpoints(_ description: AIModelCapabilityDescription?, model: String, names: [String]) {
        #expect(description?.modelID == model)
        #expect(description?.endpoints.keys.sorted() == names)
    }
}
