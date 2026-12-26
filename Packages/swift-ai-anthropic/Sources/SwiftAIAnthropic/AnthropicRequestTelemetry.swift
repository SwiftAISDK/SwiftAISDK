import SwiftAIProvider

/// Only telemetry copies lose MCP credentials. The request and its diagnostics
/// retain the provider's original body, including any custom transformation.
func anthropicRedactRequestTelemetry(_ value: JSONValue) -> JSONValue {
    guard var body = value.objectValue else { return value }
    redactServers(in: &body, key: "mcp_servers", token: "authorization_token")
    if var options = body["providerOptions"]?.objectValue, var anthropic = options["anthropic"]?.objectValue {
        redactServers(in: &anthropic, key: "mcpServers", token: "authorizationToken")
        options["anthropic"] = .object(anthropic)
        body["providerOptions"] = .object(options)
    }
    if let requests = body["requests"]?.arrayValue {
        body["requests"] = .array(requests.map { value in
            guard var request = value.objectValue, var params = request["params"]?.objectValue else { return value }
            redactServers(in: &params, key: "mcp_servers", token: "authorization_token")
            request["params"] = .object(params)
            return .object(request)
        })
    }
    return .object(body)
}

private func redactServers(in body: inout [String: JSONValue], key: String, token: String) {
    guard let servers = body[key]?.arrayValue else { return }
    body[key] = .array(servers.map { value in
        guard var server = value.objectValue, let credential = server[token], credential != .null else { return value }
        server[token] = "[redacted]"
        return .object(server)
    })
}

extension AIError {
    func withAnthropicMCPRequestBody(_ body: JSONValue) -> AIError {
        guard case var .apiCall(failure) = self, body != anthropicRedactRequestTelemetry(body) else { return self }
        failure.requestBody = body
        return .apiCall(failure)
    }
}
