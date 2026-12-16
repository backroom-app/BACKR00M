# Gate steps: slow, flaky, real (Dec 16)

From the last 25 Gate runs on GitHub (Dec 16, every one failed) and a local run.

## Timed out (900 s, `AMR_STEP_SECONDS`)

- `scripts/tdd-check.sh`, 19 of 25 runs. Not load: its range was wrong. The only green commit it got (cd5adc03, `.tdd/green-extra`) is not under HEAD since the Dec 15 rewrite, so it walked about 5,300 commits and ran every test they touched. Fixed: a branch is checked from its merge base with origin/claude/build-dec14 (`AMR_TDD_BASE`), and the repository variable `AMR_TDD_START` is used even when a green run is in the clone (`scripts/tests/tdd-start.test.sh`, `scripts/tests/ci-last-green.test.sh`). build-dec14 itself still walks from the oldest start it has until the owner sets `AMR_TDD_START` or a Gate run passes.
- `scripts/tests/core-package.test.sh`, 1 of 25. Load: it ran six full `swift build`s of Core, each in an empty build folder (swift-crypto compiled six times), 4 min 41 s alone on 4 cores, while about 400 steps share the machine. Fixed: one build folder for the whole test (`AMR_CORE_SCRATCH`), 2 min 10 s alone.

## Still heavy under load (not timed out yet)

- The tests that build swift-crypto through `scripts/tests/lib/swift-crypto-build.sh` (store-restore, apple-store-lookup, hashing, history-core and others): each compiles swift-crypto in its own folder, about 70 s each on GitHub, all at once. Sharing one build needs a lock between parallel steps; not done.
- `scripts/swift6-sil.sh` (new): about 90 s of one core.

## Real failures, not flakes (other chats' code, open on build-dec14 at f2f022bb)

- `scripts/mutations-rows.sh` and its test: rows for `Backroom/Core/Downloads/DownloadHandoff.swift` (file gone) and `hasStreams && !(error is ListenerFacingError)` (text gone from PlainReason.swift).
- `scripts/tests/listener-facing-error.test.sh`: OfflineCopyHint.swift and SourceBlock.swift name ListenerFacingError outside its list.
- `scripts/tests/list-box-gap.test.sh`, `scripts/tests/play-failure-toast.test.sh`, `scripts/selection-one-path.sh` (CreateView.swift:180), `scripts/tests/create-see-through-text.test.sh`, `scripts/tests-leave-app-tree-alone.sh` (account-autofill.test.sh points at Backroom/).

## Machine, not code

- Without a Swift toolchain, every test that compiles Swift now prints `SKIP (no compiler)` (`scripts/tests/lib/needs-swiftc.sh`); in CI a skip fails, as before.
- SwiftLint on Linux needs the toolchain's `libsourcekitdInProc.so`; without one it stops at once (exit 132 here), and the lint-based tests fail with it.

## Job slots (Dec 16, owner: "Have checks and IPA go at same time")

Before: Gate (1 job) and Mutations (3 shard jobs at once, then a fan-in) grouped by commit and never cancelled, so every push of about 15 writer branches ran in full: up to 4 ubuntu jobs per push, 60 to 90 queued runs, and the macos-15-intel IPA and Release jobs waited an hour for a slot.

Now: on every branch but claude/build-dec14, Gate and Mutations group by branch and a newer push cancels the older run (build-dec14 keeps one group per commit and is never cancelled), and Mutations runs at most 2 shards at once. A writer branch holds at most 3 ubuntu jobs (Gate 1, Mutations 2) whatever its number of pushes. `scripts/tests/ci-concurrency.test.sh` holds it. ipa.yml and release-build.yml are unchanged.

Not done: Mutations only on build-dec14. CLAUDE.md's rule says it runs on every push that touches Core, its tests or the list, and a push is green only when Mutations is green on its newest run, so the owner would have to change that rule first.
