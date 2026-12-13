# SwiftAIInworld

Inworld speech synthesis and batch transcription for Swift.
See the [provider guide](https://swiftaisdk.github.io/SwiftAISDK/providers/inworld/)
for supported formats, model options and result metadata.

```swift
import SwiftAI
import SwiftAIInworld

let provider = AIProviders.inworld(configuration: InworldProviderSettings())
let model = provider.speech("inworld-tts-2")
let result = try await model.speak(SpeechRequest(text: "Hello!", voice: "Ashley"))
print(result.audio.count)
```

Set `INWORLD_API_KEY` to the Base64 key supplied by the Inworld Portal.
Contribute changes to [SwiftAISDK](https://github.com/SwiftAISDK/SwiftAISDK).
