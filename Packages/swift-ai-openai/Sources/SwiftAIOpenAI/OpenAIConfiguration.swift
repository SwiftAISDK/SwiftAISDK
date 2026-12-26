import Foundation
import SwiftAIProvider
import SwiftAITransport
import SwiftAIProviderUtilities
import SwiftAIOpenAICompatible

public struct OpenAIProviderSettings: Sendable {
    public var apiKey: String?
    /// Called before each authenticated request; errors propagate without sending.
    public var apiKeyProvider: (@Sendable () async throws -> String)?
    public var baseURL: String?
    public var organization: String?
    public var project: String?
    public var headers: [String: String]
    public var queryParams: [String: String]
    public var environment: [String: String]?
    public var transport: any AITransport
    public var includeUsage: Bool
    public var supportsStructuredOutputs: Bool
    public var maxEmbeddingsPerCall: Int?
    public var strictResponseInput: Bool
    public var transformRequestBody: (@Sendable ([String: JSONValue]) -> [String: JSONValue])?
    public var transformRequestBodyWithWarnings: (@Sendable ([String: JSONValue], inout [AIWarning]) -> [String: JSONValue])?
    public var batchResultDownloads: AIBatchResultDownloadSettings?
    public var name: String?
    public var webSocketTransport: any AIDuplexWebSocketTransport

    public init(apiKey: String? = nil, baseURL: String? = nil, organization: String? = nil, project: String? = nil,
                headers: [String: String] = [:], queryParams: [String: String] = [:], environment: [String: String]? = nil,
                transport: any AITransport = URLSessionTransport.shared, includeUsage: Bool = false,
                supportsStructuredOutputs: Bool = false, maxEmbeddingsPerCall: Int? = nil, strictResponseInput: Bool = false,
                transformRequestBody: (@Sendable ([String: JSONValue]) -> [String: JSONValue])? = nil,
                transformRequestBodyWithWarnings: (@Sendable ([String: JSONValue], inout [AIWarning]) -> [String: JSONValue])? = nil,
                batchResultDownloads: AIBatchResultDownloadSettings? = nil, name: String? = nil,
                apiKeyProvider: (@Sendable () async throws -> String)? = nil,
                webSocketTransport: any AIDuplexWebSocketTransport = URLSessionDuplexWebSocketTransport.shared) {
        self.apiKey = apiKey; self.baseURL = baseURL; self.organization = organization; self.project = project
        self.headers = headers; self.queryParams = queryParams; self.environment = environment; self.transport = transport
        self.includeUsage = includeUsage; self.supportsStructuredOutputs = supportsStructuredOutputs
        self.maxEmbeddingsPerCall = maxEmbeddingsPerCall; self.strictResponseInput = strictResponseInput
        self.transformRequestBody = transformRequestBody; self.transformRequestBodyWithWarnings = transformRequestBodyWithWarnings
        self.batchResultDownloads = batchResultDownloads; self.name = name
        self.apiKeyProvider = apiKeyProvider; self.webSocketTransport = webSocketTransport
    }
    func environmentValue(_ names: [String]) -> String? {
        let values = environment ?? ProcessInfo.processInfo.environment
        return names.compactMap { values[$0] }.first
    }
}

/// Configuration of the Responses/Batch/Decisions and OpenAI media wire adapters.
/// Hosting integrations supply HTTP routing and optional response policies.
public struct OpenAIModelConfiguration: Sendable {
    public var http: AIProviderHTTPClient
    public var baseURL: String
    /// Unauthenticated transport for untrusted image input URLs.
    public var downloadTransport: (any AITransport)?
    public var openAIBackedProviderRoot: String?
    public var transformRequestBody: (@Sendable ([String: JSONValue]) -> [String: JSONValue])?
    public var batchResultMaxLineBytes: Int?
    public var strictResponseInput = false
    public var responsesRequestMode: ResponsesRequestMode = .openAICompatible
    public var webSocketTransport: any AIDuplexWebSocketTransport = URLSessionDuplexWebSocketTransport.shared
    public var getResponseErrorMetadata: (@Sendable (JSONValue) -> OpenResponsesErrorMetadata)?
    public var openResponsesExtensions: OpenResponsesExtensionRegistry?
    public var openResponsesCustomToolID: String?
    public var supportsWebSearchSourcesInclude = true
    /// Key for Responses options and returned metadata. Falls back to the provider default.
    public var providerOptionsName: String?
    public var supportsEncryptedReasoningWithPreviousResponseId = true
    public var explicitMessageItemType = false
    public var supportsStructuredOutputs = false
    public var errorHandler: (@Sendable (AIHTTPResponse) -> AIError)?
    public var prepareResponses: (@Sendable (String, LanguageModelRequest, Bool) throws -> OpenAICompatibleResponsesPreparedRequest)?
    public var responseFinishReason: (@Sendable (JSONValue, Bool) -> String?)?
    public var streamErrorParser: (@Sendable (JSONValue) -> AIStreamProviderError?)?

    public init(http: AIProviderHTTPClient, baseURL: String, openAIBackedProviderRoot: String? = "openai") {
        self.http = http; self.baseURL = withoutTrailingSlash(baseURL); self.openAIBackedProviderRoot = openAIBackedProviderRoot
    }
    public var providerID: String { http.providerID }
    public var headers: [String: String] { http.headers }
    public var transport: any AITransport { http.transport }
    public var requestModelID: String? { http.requestModelID }
    public var url: @Sendable (String, String) throws -> URL { http.url }
    public func withProviderID(_ providerID: String) -> Self { var copy = self; copy.http.providerID = providerID; return copy }
    public func request(path: String, modelID: String, body: JSONValue, headers: [String: String] = [:], abortSignal: AIAbortSignal? = nil) throws -> AIHTTPRequest {
        try http.request(path: path, modelID: modelID, body: body, headers: headers, abortSignal: abortSignal)
    }
    public func rawRequest(path: String, modelID: String, body: Data, contentType: String?, headers: [String: String] = [:], abortSignal: AIAbortSignal? = nil) throws -> AIHTTPRequest {
        try http.rawRequest(path: path, modelID: modelID, body: body, contentType: contentType, headers: headers, abortSignal: abortSignal)
    }
    public func streamRequest(_ request: AIHTTPRequest) async throws -> AIHTTPStreamResponse { try await http.streamRequest(request) }
    public func sendJSONResponse(path: String, modelID: String, body: JSONValue, headers: [String: String] = [:], abortSignal: AIAbortSignal? = nil) async throws -> (json: JSONValue, response: AIHTTPResponse) {
        let response = try await transport.send(request(path: path, modelID: modelID, body: body, headers: headers, abortSignal: abortSignal))
        guard (200..<300).contains(response.statusCode) else { throw httpStatusError(response) }
        return (try response.jsonValue(), response)
    }
    public func httpStatusError(_ response: AIHTTPResponse) -> AIError { errorHandler?(response) ?? apiCallError(provider: providerID, response: response) }

    public func compatibleConfiguration() -> OpenAICompatibleModelConfiguration {
        var result = OpenAICompatibleModelConfiguration(http: http, baseURL: baseURL)
        result.downloadTransport = downloadTransport
        if let root = openAIBackedProviderRoot { result.wireProfile = .openAI(namespace: root) }
        result.usesGenericOpenAICompatibleProviderOptions = false
        result.allowsEmptyTextResponse = false
        // Upstream OpenAI/Azure chat always sends `json_schema` when a schema is present.
        result.supportsStructuredOutputs = supportsStructuredOutputs || openAIBackedProviderRoot != nil
        if openAIBackedProviderRoot != nil {
            result.prepareBody = { body, request, modelID, warnings in
                try openAIChatApplyModelRestrictions(
                    body, request: request, modelID: modelID,
                    providerID: self.providerID, providerRoot: self.openAIBackedProviderRoot,
                    warnings: &warnings
                )
            }
        }
        result.transformRequestBody = transformRequestBody
        result.errorHandler = { self.httpStatusError($0) }
        result.streamErrorParser = openAIProviderStreamError
        result.normalizeSchema = normalizeOpenAIJSONSchema
        result.languageCapabilities = { modelID in
            let source = openAILanguageModelCapabilities(modelID)
            var value = OpenAICompatibleLanguageCapabilities()
            value.isReasoningModel = source.isReasoningModel
            value.supportsNonReasoningParameters = source.supportsNonReasoningParameters
            value.supportedReasoningEfforts = source.supportedReasoningEfforts
            value.supportsChatFunctionToolsWithReasoning = source.supportsChatFunctionToolsWithReasoning
            value.supportsPromptCacheRetention = source.supportsPromptCacheRetention
            value.supportsPromptCacheBreakpoints = openaiModelCapabilities(openAIUnprefixedModelID(modelID))?.endpoints["chat"]?.capabilities["promptCache"]?["breakpoints"] != false
            return value
        }
        result.mapsReasoningEffort = openAICompatibleProviderRoot(providerID) == "openai"
        if openAIBackedProviderRoot != nil {
            result.mapReasoning = { reasoning, modelID, warnings in
                let efforts = openAILanguageModelCapabilities(modelID).supportedReasoningEfforts?.filter { $0 != "max" }
                    ?? ["none", "minimal", "low", "medium", "high", "xhigh"]
                return mapReasoningToProviderEffort(reasoning: reasoning, effortMap: Dictionary(uniqueKeysWithValues: efforts.map { ($0, $0) }), warnings: &warnings)
            }
        }
        result.maximumImages = openAIImageMaxImagesPerCall
        result.imageHasDefaultResponseFormat = openAIImageHasDefaultResponseFormat
        if openAIBackedProviderRoot == "openai" {
            result.imageSupportsFileInputs = openAIImageSupportsFileInputs
            result.imageSupportsMaskInputs = openAIImageSupportsFileInputs
        }
        result.imageMetadata = { openAIImageProviderMetadata(from: $0, providerID: self.providerID, openAIBackedProviderRoot: self.openAIBackedProviderRoot) }
        return result
    }
}

public func isOpenAIBackedProvider(_ providerID: String, config: OpenAIModelConfiguration) -> Bool { openAIBackedProviderRoot(providerID, config: config) != nil }
public func openAIBackedProviderRoot(_ providerID: String, config: OpenAIModelConfiguration) -> String? { config.openAIBackedProviderRoot ?? openAIBackedProviderRoot(providerID) }

func isOpenAIBackedProvider(_ providerID: String) -> Bool { SwiftAIOpenAICompatible.isOpenAIBackedProvider(providerID) }
func openAIBackedProviderRoot(_ providerID: String) -> String? { SwiftAIOpenAICompatible.openAIBackedProviderRoot(providerID) }

/// Chat Completions restrictions from upstream `OpenAIChatLanguageModel.getArgs` that the
/// shared OpenAI-compatible chat adapter does not apply: search preview models reject
/// `temperature`, and unsupported service tiers are removed with a warning.
func openAIChatApplyModelRestrictions(
    _ body: [String: JSONValue],
    request: LanguageModelRequest,
    modelID: String,
    providerID: String,
    providerRoot: String?,
    warnings: inout [AIWarning]
) throws -> [String: JSONValue] {
    var body = body
    let capabilities = openAILanguageModelCapabilities(modelID)
    let options = openAIProviderOptions(
        providerOptions: request.providerOptions, extraBody: request.extraBody,
        providerID: providerID, providerRoot: providerRoot
    )
    if !capabilities.supportsChatFunctionToolsWithReasoning,
       capabilities.supportedReasoningEfforts?.contains("none") == false,
       (options["reasoningEffort"] ?? options["reasoning_effort"])?.stringValue == nil,
       body["tools"]?.arrayValue?.contains(where: { $0["type"]?.stringValue == "function" }) == true {
        throw AIError.invalidArgument(
            argument: "tools",
            message: "The Chat Completions API does not support function tools with \(modelID). Use the Responses API instead."
        )
    }
    // `reasoningSummary` is a Responses-only option that the Chat options schema strips.
    // The shared adapter warns for the `openai` key only; upstream checks `openai` and `azure`.
    body.removeValue(forKey: "reasoningSummary")
    let warnedReasoningSummary = request.providerOptions["openai"]?["reasoningSummary"].map { $0 != .null } ?? false
    if !warnedReasoningSummary,
       let azureSummary = request.providerOptions["azure"]?["reasoningSummary"], azureSummary != .null {
        warnings.append(AIWarning(
            type: "unsupported",
            feature: "reasoningSummary",
            message: "reasoningSummary is only supported by the Responses API, not the Chat Completions API"
        ))
    }
    let forceReasoning = ["openai", "azure"].compactMap { request.providerOptions[$0]?["forceReasoning"]?.boolValue }.last
        ?? request.extraBody["forceReasoning"]?.boolValue
    let isReasoningModel = forceReasoning ?? capabilities.isReasoningModel
    if !isReasoningModel, !capabilities.supportsChatTemperatureWithoutReasoning,
       body.removeValue(forKey: "temperature") != nil {
        warnings.append(AIWarning(
            type: "unsupported",
            feature: "temperature",
            message: "temperature is not supported for the search preview models and has been removed."
        ))
    }
    // Upstream sends the normalized response schema unchanged; the shared adapter's strict
    // mode would otherwise add `additionalProperties: false` to every object schema.
    if request.extraBody["responseFormat"] == nil,
       case let .json(schema?, _, _) = request.responseFormat,
       var responseFormat = body["response_format"]?.objectValue,
       responseFormat["type"]?.stringValue == "json_schema",
       var jsonSchema = responseFormat["json_schema"]?.objectValue,
       let normalized = try? normalizeOpenAIJSONSchema(schema) {
        jsonSchema["schema"] = normalized.schema
        responseFormat["json_schema"] = .object(jsonSchema)
        body["response_format"] = .object(responseFormat)
    }
    if let warning = openAIServiceTierUnsupportedWarning(serviceTier: body["service_tier"], modelID: modelID) {
        warnings.append(warning)
        body.removeValue(forKey: "service_tier")
    }
    return body
}
