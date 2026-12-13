import SwiftAIProvider
import SwiftAITransport
import Testing
@testable import SwiftAIAnthropicAWS

// anthropic-aws-provider.test.ts, shared Advisor mapper
@Test func anthropicAWSExposesAdvisorCacheWrites() async throws {
    let transport = RecordingTransport(response: jsonResponse("""
    {
      "type":"message","id":"msg_1","model":"claude-sonnet-4-6","role":"assistant",
      "content":[],"stop_reason":"end_turn","usage":{
        "input_tokens":10,"output_tokens":5,"iterations":[{
          "type":"advisor_message","model":"claude-opus-4-8","input_tokens":100,"output_tokens":10,
          "cache_creation_input_tokens":20,
          "cache_creation":{"ephemeral_5m_input_tokens":0,"ephemeral_1h_input_tokens":20}
        }]
      }
    }
    """))
    let provider = try AIProviders.anthropicAWS(configuration: .init(
        region: "us-west-2", workspaceID: "wrkspc_test", apiKey: "test-api-key", transport: transport
    ))
    let result = try await provider.languageModel("claude-sonnet-4-6").generate(.init(messages: [.user("Hello")]))
    #expect(result.providerMetadata["anthropic"]?["iterations"] == [[
        "type": "advisor_message", "model": "claude-opus-4-8", "inputTokens": 100, "outputTokens": 10,
        "cacheCreationInputTokens": 20, "cacheCreation": ["ephemeral5mInputTokens": 0, "ephemeral1hInputTokens": 20]
    ]])
    #expect(result.providerMetadata["anthropic-aws"] == result.providerMetadata["anthropic"])
}
