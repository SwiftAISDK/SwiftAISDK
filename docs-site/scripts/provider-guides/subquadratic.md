Use Subquadratic for SubQ Savant chat completions and native SubQ Snap decisions. Set `SUBQUADRATIC_API_KEY` or supply a key or async credential provider in `SubquadraticProviderSettings`. Requests use `https://api.subq.ai/v1` by default.

## Quick start

```swift
import SwiftAISDK

let provider = createSubquadratic()
let result = try await AI.generateText(
    model: provider("subq-savant-1.4"),
    prompt: "What is 17 times 23?"
)
print(result.text)
```

Chat requests support streamed usage, function tools and strict JSON Schema. Savant accepts a temperature of `1`. Other temperatures are omitted with a warning. Required tool choice switches to `auto`. A named tool choice sends only that tool with `auto`. Portable reasoning maps to SubQ's `low`, `high` and `max` efforts. An explicit `reasoningEffort` in `SubquadraticLanguageModelChatOptions` is sent unchanged.

Encrypted reasoning is available as `subquadratic.encryptedContent` on a reasoning content part or reasoning-end stream event. Preserve that provider metadata when storing or replaying assistant messages.

## Decisions

Use `provider.decisionModel("subq-snap-1.2")` with `AI.experimentalDecide`. A request accepts 1 to 128 questions, each with instructions. Choice criteria accept 2 to 255 options and score criteria accept 2 to 10 levels. Use JPEG, PNG or WebP bytes for image evidence. The provider returns probabilities, optional token usage and confidence or score legends in provider metadata.

`subquadraticModelCapabilities(_:)` reads endpoint capabilities for the published Savant and Snap model IDs without credentials or a network request.
