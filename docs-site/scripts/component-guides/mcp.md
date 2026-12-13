## OAuth resources and refresh bindings

The default OAuth resource validator checks protected-resource metadata and uses
the canonical server URL when no metadata resource is supplied. A custom
`validateResourceURL` hook may return nil to select that canonical URL. Canonical
resources drop fragments and include a slash for an otherwise empty path.

Refresh tokens retain their original authorization-server binding. That binding
is validated before dynamic client registration; an incompatible token is
invalidated before new client credentials are acquired. If invalidation leaves
the old token in storage, refresh fails rather than rebinding it to a new server.
Stored authorization-server information may omit client information.

OAuth discovery rejects HTTPS-to-HTTP redirects before following them and checks
the final response URL reported by custom transports. Existing address and
authorization-server binding validation remains applicable.

## Transports

`MCPHTTPTransport` matches upstream `{ type: 'http' }`: it starts in the
stateless protocol, so no inbound `GET` stream opens before `server/discover`.
Pass `initialProtocolVersion` to begin with a legacy session. HTTP redirects
are rejected unless `followRedirects: true` is set, and requests carry an
`ai-sdk/<version>` user-agent suffix. After a `202 Accepted`, a legacy session
re-opens its optional inbound SSE stream.

An HTTP POST event stream must return the JSON-RPC result or error for the
request ID. If the stream ends or disconnects first, the request throws
`MCPClientError`.

When a rejected HTTP POST contains a JSON-RPC error, `MCPClientError` retains
the server's message, code and data alongside the HTTP status, URL and raw
response body. The underlying JSON-RPC error is available in `cause`.

`MCPSSETransport` is the legacy HTTP+SSE transport (upstream `{ type: 'sse' }`).
It waits for the server's same-origin `endpoint` event, posts messages to that
endpoint and receives responses on the event stream. Its `onError` callback
reports stream parse failures and rejected posts. It requires a streaming
`AITransport`; managed event adapters receive `.custom` transport metadata for it.

## Notifications and progress

Use `onNotification` to observe incoming notifications, including extension
methods. The closure it returns unregisters just that observer. Parse standard
envelopes with `MCPNotification(json:)`. A throwing callback reports its error
to the client's `onUncaughtError`. Each observer processes messages in order,
independently of the transport's response reader.

```swift
let stop = await client.onNotification { message in
    print(message["method"]?.stringValue ?? "unknown")
}
let result = try await client.callTool(
    name: "summarize",
    options: MCPRequestOptions(
        timeoutMilliseconds: 1_000,
        maxTotalTimeoutMilliseconds: 5_000,
        onProgress: { update in print(update.progress, update.message ?? "") },
        resetTimeoutOnProgress: true
    )
)
await stop()
```

A progress callback adds a request-specific token to the outgoing metadata on
both protocol generations. Matching updates can restart the inactivity timer.
The five-second total deadline in this example stays fixed across input rounds.
Unmatched and late updates still reach global observers.

When an abort signal fires or a deadline expires, stdio and legacy SSE send a
best-effort `notifications/cancelled`. Modern streamable HTTP cancels the reader
and drops late responses. A terminal response ends the HTTP read even when the
server leaves its stream open. Custom transports can implement
`setInboundHandler(_:)` for incoming notifications and unmatched replies, and
declare `sendsCancellationNotification` and `dropsAbortedResponses` as appropriate.

## Change subscriptions

A connection negotiated with MCP `2026-07-28` can listen for changes.
`subscribe` waits for the server's acknowledgment. Its timeout applies to that
handshake. Check `subscription.notifications` for the accepted filter.

```swift
let subscription = try await client.subscribe(
    notifications: MCPSubscriptionFilter(
        toolsListChanged: true, resourceSubscriptions: ["file:///example.txt"]
    ),
    options: MCPRequestOptions(timeoutMilliseconds: 5_000)
) { change in
    switch change.method {
    case .resourceUpdated: print(change.uri ?? "")
    default: print(change.method.rawValue)
    }
}
// Keep the handle while the view needs updates.
await subscription.close()
let outcome = await subscription.closed
```

Multiple subscriptions share the client. Each receives changes for its own
acknowledged ID. A normal terminal result sets `outcome.graceful` to true.
Cancellation carries an optional reason. Connection failure carries an error.
Use the separate MCP events guide for event adapters and webhooks.

## Tools

Both tool discovery helpers reject repeated cursors and stop after 100 pages.
For a longer list, call `listTools(cursor:)` yourself and pass each page to
`toolsFromDefinitions(_:)`.

`tools()` returns dynamic tools whose `title` and `metadata` mirror upstream
`McpProviderMetadata` (`clientName`, `toolName`, `title`, known annotations and
MCP App `app` metadata). The converted input schema always sets
`additionalProperties: false`. `tools(schemas:)` returns only the named tools as
typed tools; with an `outputSchema`, successful results are replaced by their
validated `structuredContent` or parsed text content.

With `maxRetries`, transient tool-call failures retry after 2s, doubling per
attempt. A failure after the first attempt is wrapped in `MCPClientError`
(`Failed after N attempts...`). `MCPApps.fingerprint(_:)` and
`MCPApps.detectResourceDrift(current:baseline:)` detect MCP App resource changes,
and `MCPJSONRPC.validateMessage(_:)` validates JSON-RPC messages.

### Tools executed by another process

Use `createMCPTools(_:)` for decoded `MCPToolDefinition` values or
`createMCPTools(fromJSON:)` for an incoming definitions array. The resulting
`MCPForwardedTool` values expose closed input schemas, titles, annotations and
raw MCP metadata. Both factories reject duplicate or malformed definitions.

Pass `tools.mapValues(\.schema)` in `LanguageModelRequest.tools` for a
model request where your application handles the calls. Use
`toModelOutput(_:)` to map the forwarded MCP result, or bind an executor with
`forwarding(execute:)` to use the tool in a native loop.

### Browser-owned tools

`WebMCPTransport` adapts an application's `WebMCPModelContext` bridge to
`MCPClient`. The bridge reads and invokes browser registrations under the
browser's origin and permission rules.

```swift
import SwiftAIMCP

func connectBrowserTools(_ context: any WebMCPModelContext) async throws -> MCPClient {
    try await MCPClient.connect(transport: WebMCPTransport(modelContext: context))
}
```

Refresh `listTools()` when the browser reports a registration change. The
bridge supplies stable, distinct frame owner tokens via `WebMCPTool.source`.
The transport keeps approved aliases bound to the original owners until the
connection closes. A nonempty `fromOrigins` requests additional origins and
adds a stable origin namespace to every tool name. Calls propagate cancellation
to the bridge and convert its serialized JSON result into an MCP tool result.
