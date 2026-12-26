## Quick start

```swift
import SwiftAISDK

let provider = try AIProviders.azure(resourceName: "my-resource")
// Azure model IDs are your deployment names.
let model = try provider.languageModel("my-gpt-deployment")
let result = try await model.generateText("Say hello from Azure OpenAI.")
print(result.text)
```

With modular packages, `import SwiftAI` and `import SwiftAIAzure`, then call
`AIProviders.azure(resourceName:apiVersion:useDeploymentBasedURLs:tokenProvider:configuration:audioSettings:)`;
the native factory requires `configuration: AzureOpenAIProviderSettings(...)`.

`languageModel(...)` and `responses(...)` use the Responses API. Use `chat(...)`
for Chat Completions, `completion(...)` for legacy completions and `deepseek(...)`
for DeepSeek deployments (reasoning text is mapped; thinking options are not
sent).

## Endpoints

- With `resourceName` (or `AZURE_RESOURCE_NAME`), requests go to
  `https://<resource>.openai.azure.com/openai/v1/...?api-version=v1`. The resource
  name must be a single DNS label.
- `apiVersion` changes the `api-version` query value.
- `useDeploymentBasedURLs: true` uses `/openai/deployments/<deployment>/...`.
- `settings.baseURL` replaces the resource URL. Azure OpenAI, Foundry and
  Cognitive Services hosts are normalized without duplicating `/v1` or
  `api-version`; Foundry project URLs (`/api/projects/...`) get no `api-version`;
  any other host is used as-is.
- Speech/MAI-only setups may omit the resource and `baseURL` when
  `AzureOpenAIAudioSettings` supplies `speechBaseURL` or `maiBaseURL`; Azure OpenAI
  requests then fail with an invalid-URL error before anything is sent.

## Authentication

- **API key**: `settings.apiKey` or `AZURE_API_KEY`, sent as `api-key` (and as
  `Ocp-Apim-Subscription-Key` for Azure Speech).
- **Microsoft Entra ID**: pass `tokenProvider`, an async closure returning an
  access token. It is called for each request and sent as a bearer token, including
  to the Speech and MAI hosts.
- **Rotating keys**: `AzureOpenAIProviderSettings.apiKeyProvider` resolves a fresh
  key before each request (native `configuration:` factory).

Use only one method; combining an API key or key supplier with `tokenProvider`
throws.

```swift
let provider = try AIProviders.azure(
    resourceName: "my-resource",
    tokenProvider: { try await entraTokenSource.accessToken() }
)
```

## Deployment names and underlying models

```swift
let model = try provider.responses(
    "production-deployment",
    settings: AzureOpenAILanguageModelSettings(modelID: "gpt-5")
)
```

The deployment name is still sent in the request and URL, while `modelID` tells
the adapter which model rules (reasoning, sampling, system messages) apply. The
same `settings:` overload exists for `languageModel`, `chat`/`chatModel` and
`completion`/`completionModel`. Without settings, the deployment name is used as
the model identity.

## Provider options and tools

Responses reads the `providerOptions["azure"]` object, falling back to
`providerOptions["openai"]` only when the Azure key is absent. Chat, completion
and the delegated OpenAI media models merge both, with `azure` keys winning. See
[OpenAI](../openai/) for the available option keys.

For message and content-part options, Azure accepts `promptCacheBreakpoint`
and `imageDetail` under either namespace. An `azure` value takes precedence
for that field. Cache breakpoints require a model that supports them.

`AzureOpenAITools` provides `webSearch`, `fileSearch`, `codeInterpreter`,
`imageGeneration`, `toolSearch`, `customTool`, `applyPatch` and `shell`.
`webSearchPreview` is deprecated; use `webSearch`. For tool search, a function
tool definition can include `"providerOptions": ["azure": ["deferLoading": true]]`
(the `openai` namespace is also accepted).

## Speech (MAI Voice)

```swift
let voice = try provider.speechModel("mai-voice-2")
let speech = try await voice.generateSpeech(
    "Welcome back!",
    voice: "en-US-Harper",
    format: "mp3",
    providerOptions: ["azure": ["style": "cheerful", "styleDegree": 1.2]]
)
```

`mai-voice-2`, `mai-voice-2-flash`, `mai-voice-2.1` and `mai-voice-2.1-flash` use
Azure Speech SSML synthesis; other IDs use the OpenAI speech API. Set
`providerOptions["azure"]["api"]` to `"speech"` or `"openai"` to choose
explicitly. The Speech path supports `style`, `styleDegree` (0.01–2), `speed`
and the formats `mp3`, `opus`, `pcm`, `wav` or a raw Azure output format name.
`instructions` is ignored with a warning; use `style`. Without a voice, a default
voice for the requested language is used (`en-US-Harper` otherwise).

## Transcription (MAI Transcribe)

`mai-transcribe-2.5`, `mai-transcribe-2` and `mai-transcribe-1.5` use Azure Speech file transcription
with options such as `timestamps` (`word`, `segment`, `none`), `transcribeStyle`,
`locales`, `diarization` and `phraseList`. Results expose timed phrases as
segments and flattened `words`; some options are unavailable on
`mai-transcribe-1.5` and produce warnings. Other IDs use the OpenAI transcription
API.

For live audio, `provider.streamingTranscriptionModel("mai-transcribe-2-streaming")`
streams over a WebSocket; file transcription with that model throws. Configure
the socket and custom hosts with `AzureOpenAIAudioSettings(speechBaseURL:maiBaseURL:...)`
passed as `audioSettings:`. See [Transcribe](../../core/transcribe/).

Azure OpenAI deployments for `whisper-1`, `gpt-4o-transcribe` and
`gpt-4o-mini-transcribe` also use `streamingTranscriptionModel(_:)`. The socket
uses the configured Azure OpenAI resource and the current API key or Entra token.

## Images

```swift
let image = try provider.imageModel("mai-image-2.5")
let result = try await image.generateImage("A watercolor mountain village", aspectRatio: "16:9")
print(result.base64Images.count)
```

`mai-image-2.5`, `mai-image-2.5-flash`, `mai-image-2.5-pro`, `mai-image-2.6` and
`mai-image-2.6-flash` and the `mai-image-2.7` family use the MAI image API with aspect-ratio sizing, reference
images (passing `files` switches to editing; masks are unsupported) and options
`autoAspectRatio` and `webGrounding`. Other deployments use the OpenAI image API;
set `providerOptions["azure"]["api"] = "mai"` for a custom MAI deployment name.
Images referenced by URL are downloaded without sending your Azure credentials.

For `mai-image-2.7` and `mai-image-2.7-flash`, set
`providerOptions["azure"]["background"]` to `"transparent"` for PNG with alpha
or `"opaque"` for an opaque result. The setting works in both generations and
reference-image edits. On the MAI route, `"auto"` produces a warning and the
request uses the API default. The OpenAI route accepts all three settings.
