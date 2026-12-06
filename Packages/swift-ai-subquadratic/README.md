# SwiftAISubquadratic

Subquadratic Savant language models and Snap Decision V4 for SwiftAISDK. Set `SUBQUADRATIC_API_KEY` and use `createSubquadratic()`, `AIProviders.subquadratic()` or the default `subquadratic` provider.

```swift
import SwiftAISubquadratic

let provider = createSubquadratic()
let chat = provider("subq-savant-1.4")
let decision = try provider.decisionModel("subq-snap-1.2")
```

The [Subquadratic guide](https://swiftaisdk.github.io/SwiftAISDK/providers/subquadratic/) covers streaming, encrypted reasoning replay and decision request limits.
