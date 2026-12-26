# SwiftAIMeta

Meta Responses, image generation and editing, video jobs and realtime voice.
See the [provider guide](https://swiftaisdk.github.io/SwiftAISDK/providers/meta/)
for request options, history replay and session setup.

```swift
import SwiftAI
import SwiftAIMeta

let model = AIProviders.meta().responses("muse-spark-1.3")
let result = try await model.generate(LanguageModelRequest(messages: [.user("Hello")]))
print(result.text)
```

Set `META_API_KEY` or supply a key through `MetaProviderSettings`. Keep the
realtime handshake on a trusted server because it carries the API key.
