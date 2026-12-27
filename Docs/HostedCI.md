# GitHub-hosted verification

The [canonical CI workflow](../.github/workflows/docs.yml) runs on pushes to
`main` and on pull requests. A Linux job selects checks by changed paths.
The Swift jobs use standard GitHub-hosted `macos-26` with Xcode 26.6 and Swift
6.3.3. No self-hosted runner or fallback dispatch is required.

- Package source and test changes exercise the affected packages and their
  dependents. The SDK job also tests the compatibility facade, compiles for iOS
  and builds the examples.
- Tooling changes run catalog generation checks and the Node test suite.
  Changes to the SDK workflow or suite selection trigger the full Swift run.
- [Pages](../.github/workflows/pages.yml) builds and publishes independently.

For a complete check of the current `main`, run:

```sh
gh workflow run docs.yml --repo SwiftAISDK/SwiftAISDK --ref main
```

Verify the run's source SHA, conclusion and actual `test` job before publishing.

## Standalone distributions

Each new export includes a caller for the shared package check. Its only
trigger is a published GitHub Release. A branch push, tag push or pull request
does not trigger this extra build. The publisher verifies the remote payload
and activates the caller and reusable workflow before creating the release.
Use a release credential that can trigger Actions. Keep old push/PR callers
disabled until the next generated export replaces them.

For each published version, inspect the release run on the tag's peeled commit.
Require the `package / test` job and its `Build and test package` step to succeed.
For historical versions, retain evidence from the matching original push
or a one-time manual check of that same commit. A queued job or a runner
allocation failure provides no test result. Check annotations before deciding
whether a package needs a code fix. Never move a published tag to retry CI.
