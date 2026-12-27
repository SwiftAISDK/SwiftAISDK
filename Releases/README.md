# Swift package release records

Release records describe Swift versions. npm baselines remain independent in
`Porting/upstream-lock.json`. The latest umbrella selection lists the published versions it uses.
`sets/modular-pilot.json` preserves the four initial releases;
`sets/modular-3.json` records 48 initial packages plus core/Anthropic 1.1.0.
`umbrella/3.0.0.json` records the complete tested selection without imposing an
exact dependency graph on every consumer.

Each later release set is listed in `sets/` and each umbrella selection in
`umbrella/`; the newest umbrella record is the current compatibility selection.
Narrative summaries of earlier release sets are archived in
[Docs/Archive/ReleaseSetHistory.md](../Docs/Archive/ReleaseSetHistory.md).

## Reviewed changes

Add one `changes/<id>.json` for a meaningful implementation, public metadata or
minimum-dependency change. `schema.json` validates the shape. Use `draft` while
investigating and `reviewed` after the compatibility rationale and evidence have
been reviewed. A reviewed entry selects extracted release units only; it does not
authorize publication or claim upstream parity. Historical entries retain their original source commits and limitations.

Each package entry records `initial`, `patch`, `minor` or `major`, consumer-facing
notes and the compatibility assessment. Initial units start at `1.0.0`. Subsequent
changes select the largest requested bump. There are no automatic npm-to-Swift
version translations. `initial` cannot be mixed with a later bump for the same
unit. This planner handles stable candidates; a public prerelease lane must add
explicit prerelease version handling before preview tags are published.

```sh
node Scripts/sdk.mjs release plan --id pilot --output .build/release/pilot-plan.json
node Scripts/sdk.mjs release export --dry-run \
  --plan .build/release/pilot-plan.json --output .build/release/pilot-export
```

The plan lists releases separately from downstream verification. A core patch can
require all providers to be retested while releasing core alone. Increasing a
provider's minimum dependency requires its own release entry. Required compatible
dependency versions must be present in the candidate or recorded release history.
A plan is rejected when its source inputs, Git state or dependency graph changes.

A dirty working-tree plan records `source.commit: null`, its base commit and exact
input hashes. It is useful for a local rehearsal, not publishable provenance.
For publication, commit the reviewed canonical source first and regenerate the
plan. Exported runtime/test bytes match the canonical files; manifests, changelogs,
provenance and standalone CI are generated. The input roots are shared with the
catalog's generated export inventory. Package and root NOTICE files, when present,
are retained with LICENSE.

## Local publication rehearsal

```sh
node Scripts/sdk.mjs release rehearse \
  --export .build/release/pilot-export --staging .build/release/pilot-attempt
node Scripts/verify-release-rehearsal.mjs --report .build/release/rehearsal.json
```

The first command accepts a validated export and creates **local bare Git
repositories only**. It creates annotated SemVer tags, atomically pushes branch
and tag together, then reads back branch/tag/peeled targets and verifies committed
file hashes. It never accepts a GitHub publication destination or writes the
canonical repository's branch or tags.

Repeat the same command and staging path to resume. The attempt journal records
verified packages, but retries re-read real Git refs rather than trusting it.
Dependents stop after a failure. Existing mismatching tags are rejected, never
moved. `--stop-after N` interrupts after a verified package;
`--interrupt-after-push N` exercises the window before the journal is written.
Tests also kill a separate rehearsal process with SIGKILL in that window, then
recover the dead process lock and the already published local tag. Incomplete
local candidate construction can be recreated before publication.

For a later provider-only rehearsal, pass `--baseline <previous-staging>` with
verified local tags. Dependencies are reused, the selected provider commit advances
from its existing history, and old tags remain unchanged. Each attempt owns its
scratch directories; export and staging trees must not overlap.

The second command is an optional, expensive publication-tooling rehearsal. It snapshots the current canonical
files, seeds a synthetic pilot change history only inside that disposable checkout
(so real changes can already be consumed), and makes a disposable Git commit. It exports twice, verifies deterministic hashes,
exercises interruption/resume, runs all standalone package tests, and builds five
ordinary-import clients using the exported Git tags. SwiftPM mirrors redirect the
public URLs to local bare repositories without editing exported manifests. It then
releases a fixture-only OpenAI metadata patch and builds a mixed client with the
other packages pinned to their previous versions. Reports include exact refs,
consumer lockfiles and commands/log hashes. With `--report`, raw command logs are
retained beside the report. The temporary repositories are deleted afterward.

The snapshot commit and local tag versions are rehearsal evidence, not canonical
commits or public releases. Consumer lockfiles contain local mirror locations and
fixture revisions; do not copy them into applications. Run public consumers after publication; keep command logs in ignored local storage.

## Immutable released sets

After real publication and consumer verification, record
`sets/<release-id>.json` with `status: published`, one canonical source commit,
consumed change IDs, package versions, dependency requirements, export hashes,
export commits, annotated tag objects and the consumer-verification digest.
`schema.json` defines that record. Previously committed set files are append-only;
planning rejects modification, deletion, duplicate versions, reused IDs and mixed
source commits. Pending change records remain as history and are consumed by the
set rather than deleted.

Do not create a published record from a dry run. Attempt journals remain in
staging; published sets are finalized only after actual remote readback and clean
consumer checks. Historical report paths in immutable records refer to the recorded source commit,
not the current checkout. The reports remain available in Git history.


## GitHub publication

Create reviewed public destination repositories in the catalog organization once.
The publisher does not create repositories or transfer ownership. Use the canonical
`main` workflow with the pinned Swift 6.3.3 check and wait for success at the exact
source commit. Then, from that clean commit:

```sh
node Scripts/sdk.mjs release plan --id release-id --output /tmp/plan.json
node Scripts/sdk.mjs release export --publication --plan /tmp/plan.json --output /tmp/export
node Scripts/sdk.mjs release publish --export /tmp/export --staging /tmp/attempt --ci-run RUN_ID
```

Keep the attempt directory to resume. The publisher regenerates exports before
writing, requires the exact successful canonical workflow with an executed Swift test job, verifies destination
ownership/access and dependency tags, commits using the canonical source author
and timestamp, and pushes annotated tags with `main` atomically. Existing tags and
Releases must match exactly; conflicts stop publication. Fresh remote clones verify
payload hashes. Release notes identify the canonical commit and export digest.
No per-provider publication workflow or hand-edited distribution source is needed.

`tags-and-releases-ready` is an intermediate state. Verify the
[release-triggered package check](../Docs/HostedCI.md) and public consumer
checks, retain their evidence, then finalize the published set. The publisher
needs permission to enable the two distribution workflows on the first
release after migration. Existing tags and their exports stay unchanged.
No new canonical root tag is made while its manifest depends on local packages.

## Recover a failed standalone release

An immutable tag with a failed standalone run belongs in
`failed-publications/<publication-id>.json`. Record the original reviewed change,
the annotated tag and export receipt, the GitHub Release ID, and the failed
run, attempt and job. Link one reviewed patch for the affected package. Commit
this record before generating the recovery plan.

```sh
node Scripts/sdk.mjs release plan --id recovery-id --recover publication-id \
  --output .build/release/recovery-plan.json
```

The candidate contains one package at the next patch version. Production
publication verifies the failed attempt, the predecessor's remote refs and
export bytes, and the new commit's parent. Compatible dependencies still come
from accepted releases. Use a new staging directory for the corrective export
and keep the original publication journal. Resume an interrupted correction
with its own staging directory.

After the patch passes standalone CI and public consumer checks, append the
accepted peer packages and the corrective patch in the same canonical commit.
Use a separate release set for each source SHA. If the original change had only
one package, record both change IDs in the patch's set. The failed tag stays in
publication history with its failure record.

## Optional tooling verification

These expensive rehearsals run locally when changing publication or synchronization
tooling. They are not part of ordinary push/PR CI.

`verify-maintenance-rehearsal.mjs --report <new-path>` replays the already-ported
OpenAI 4.0.101 → 4.0.102 update using integrity-checked archives and release-matched
tests. In disposable source it demonstrates a failing translated test, separate
provider/shared-parser repairs, downstream selection and changed-unit-only local
releases. It also registers an unimplemented fixture provider and verifies that
changing its state alone cannot bypass release review. No production baselines,
capabilities, remote releases or provider calls change during this rehearsal.

### Coordinated Core major transitions

Pin every candidate provider and its dependencies in one SwiftPM consumer,
build all imports, then run the umbrella consumer from the same release inputs.
Verify a compatible old/new provider pair where their Core ranges overlap.
When the entire previous generation requires a different Core major, build a
pair from that generation separately and require the incompatible mixed graph
to fail with the expected Core range conflict. A fetch or build error cannot
satisfy that check. Preserve each package's minimum and latest consumer runs.
