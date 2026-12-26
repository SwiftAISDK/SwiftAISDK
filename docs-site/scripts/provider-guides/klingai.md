## Quick start

```swift
import SwiftAISDK

let provider = try AIProviders.klingAI() // reads KLINGAI_API_KEY
let model = try provider.videoModel("kling-v2.6-t2v")
let result = try await model.generateVideo(
    "A paper boat drifting down a rainy street, cinematic.",
    aspectRatio: "16:9",
    durationSeconds: 5
)
print(result.urls)
```

With modular packages, `import SwiftAI` and `import SwiftAIKlingAI`, then call
`AIProviders.klingAI(configuration: KlingAIProviderSettings(...))`. The native
factory requires the `configuration` argument. The umbrella factory takes the same
`KlingAIProviderSettings` through `settings:`.

## Authentication

Kling Image 4.0 and Kling 4 video require an API key. Pass `apiKey`, supply
`apiKeyProvider` or set `KLINGAI_API_KEY`. Even when legacy keys are present,
version 4 reads the API key. The following precedence applies to legacy video
models. Blank values are skipped.

1. `KlingAIProviderSettings.apiKey`, sent as a bearer token.
2. `accessKey` and `secretKey` in settings, when both are set.
3. `KLINGAI_API_KEY`.
4. A legacy access/secret key pair from settings or `KLINGAI_ACCESS_KEY` and
   `KLINGAI_SECRET_KEY`. The provider signs a short-lived HS256 JWT for each
   request.

If only one half of a key pair is found, creating the provider throws
`AIError.missingAPIKey` that names the missing variable. Set `environment` in
settings to read from a dictionary instead of the process environment. The
default base URL is `https://api-singapore.klingai.com`.

To rotate keys, set `apiKeyProvider` to an async throwing closure. It runs before
each authenticated request. A blank result uses the environment API key. Only older video models can fall back to a legacy key pair.

## Kling Image 4.0

```swift
let image = try provider.imageModel("kling-image-4.0")
let reference = ImageInputFile(
    url: "https://example.com/ceramic.png",
    providerOptions: ["klingai": ["id": "vase"]]
)
let picture = try await image.generateImage(.init(
    prompt: "Place @vase on a sunlit oak table",
    aspectRatio: "16:9",
    files: [reference],
    providerOptions: ["klingai": ["resolution": "4k"]]
))
print(picture.base64Images.count)
```

The image endpoint accepts up to nine images per call. Choose `2k`, `4k` or
`8k`. Use `resultType: "series"` with `seriesAmount` from 2 through 10 or
`"auto"` for a storyboard. Series mode ignores the requested image count.
`fileIds` overrides per-file IDs by position. Additional `elements` take
`elementId` and `id`. Masks and empty prompts fail locally. Unsupported size,
seed and aspect ratio produce warnings.

Image generation polls immediately, then every two seconds for up to five
minutes by default. Set `pollIntervalMs` and `pollTimeoutMs` to override these
values. A third consecutive missing task fails. The SDK downloads each image
without authorization headers and limits it to 100 MiB. Inspect
`providerMetadata["klingai"]` for the task ID, billing, reference count and
image URLs, watermark URLs and series groups.

## Kling 4 video

```swift
let video = try provider.videoModel("kling-4.0")
let clip = try await video.generateVideo(.init(
    prompt: "Orbit around the vase",
    aspectRatio: "16:9",
    durationSeconds: 5,
    inputReferences: [reference],
    providerOptions: ["klingai": ["resolution": "1080p", "audio": "native"]]
))
print(clip.urls)
```

A prompt alone uses text-to-video. Keyframes use image-to-video unless an
aspect ratio is supplied. References, elements, audio, adaptive aspect ratio
or keyframes with an aspect ratio select Omni. Use `endpoint` to select a
route or `contents` to supply ordered inputs with custom IDs. Video references
require URLs. `referenceVideoType: "base"` selects the first video as the base.
Flash accepts a first frame and maps standard resolutions to 720p only.
Version 4 always generates audio. Legacy options produce warnings and unknown
keys are omitted. `callbackUrl` overrides the operation webhook URL.

To resume a video task, keep the complete operation returned by
`startVideoGeneration`, including `apiVersion`. Status includes billing and
numeric input and output durations when available.

### Kling 4.5 Preview

Use `kling-4.5-preview` for text or first-frame video at 480p or 1080p.
An optional last frame follows the first. Set `promptMode` to `director` or
use `precision` with enterprise access. For a final render, pass the 480p
draft's output ID as `draftId` and an empty prompt. The final request reuses
the draft settings and accepts 1080p as its only explicit resolution.

```swift
let model = try provider.videoModel("kling-4.5-preview")
let final = try await model.generateVideo(.init(
    prompt: "", providerOptions: ["klingai": ["draftId": draftID, "resolution": "1080p"]]
))
```

## Legacy video models

The suffix of the model ID selects the endpoint:

| Suffix | Endpoint | Example |
| --- | --- | --- |
| `-t2v` | Text to video | `kling-v2.6-t2v` |
| `-i2v` | Image to video; multi-image when `inputReferences` is set | `kling-v2.6-i2v` |
| `-motion-control` | Motion control | `kling-v2.6-motion-control` |

Other IDs throw `AIError.unsupportedModel`. Each call produces one video, returned
as `video/mp4` URLs.

- Image to video takes the start frame from a `.firstFrame` entry in `frameImages`
  or from `image`. A `.lastFrame` entry becomes `image_tail`. Video files are not
  accepted as frames.
- `inputReferences` on an `-i2v` model switches to multi-image reference video.
  That mode does not take separate start or last frames, and references are
  ignored when `frameImages` is set.
- `generateAudio` becomes `sound` (`on` or `off`) and takes precedence over
  `sound` in provider options.
- Unsupported standard options (`resolution`, `seed`, `fps`, more than one video,
  `aspectRatio` on image-to-video or motion control) return warnings.

## Legacy provider options

Use `providerOptions["klingai"]` with camelCase keys. Known keys are validated and
converted to the API's snake_case names; unknown keys pass through unchanged.

```swift
let result = try await model.generateVideo(
    "A fox running through snow.",
    providerOptions: [
        "klingai": [
            "mode": "pro",
            "negativePrompt": "blurry, low quality",
            "cfgScale": 0.5,
            "pollTimeoutMs": 900_000,
        ],
    ]
)
```

Useful keys: `mode` (`std` or `pro`), `negativePrompt`, `cfgScale`,
`cameraControl`, `sound`, `multiShot`, `shotType`, `multiPrompt`, `elementList`,
`voiceList`, `staticMask`, `dynamicMasks`, `watermarkEnabled`, and polling with
`pollIntervalMs` (default 5 seconds) and `pollTimeoutMs` (default 10 minutes).

Motion control requires `videoUrl`, `characterOrientation` (`image` or `video`)
and `mode`, and accepts `keepOriginalSound` (`yes` or `no`).

## Async operations

`KlingAIVideoModel` also supports `startVideoGeneration` and
`videoGenerationStatus`. A webhook URL is sent as `callback_url`. Status polling
follows only validated redirects and never sends credentials to another origin.
See [Generate video](../../core/generate-video/).
