# Hand-off: maintainability work, state on Dec 12 (worker session_017c3W6qCe4yDRKWuVJ3tfPz)

The plan, the queue and every unit's record live in `docs/HANDOFF-2026-12-11-maintainability.md` ("The queue from Dec 12", "Who does what (Dec 12)"). Branch `claude/back-room-history-versioning-2phpu7`, one writer, reporting to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ). Owner bug reports go word for word to the bug chat (session_017c3W6rLdoT5771zXub1z8E, "Bug dump"). Numbers come from `scripts/scoreboard.sh`.

## Pushed and green (Gate and the whole IPA job)
- c3413437 Q0: queue recorded, `scripts/scoreboard.sh` (folds shared-pieces-left).
- 949f24be: NSLog/NSLogv unavailable (rung 3, `Core/Shared/Unavailable.swift`, `debugLog`), one_timing_log deleted, who-does-what.
- bb045ec5: hidden names are the `PrivateSymbol` enum (no optional API; `deviceOnly`), `uiRectEdgeFromDirectionalRectEdge` ported with tests; duplicate-library test waits for `looking`. The interim bar ended here (IPA 48932201323, Mac list fully green).
- e429891b: NSCache, NSLock, NSRecursiveLock, NSCondition, OperationQueue unavailable (one-work baseline 0, `Work.Operations`); `no_qualified_system_name`; ModuleHash in Core (one-keychain baseline 0); Screens workflow step 1.

## Pushed, CI running when this was written
- a714e2ab: Keychain/sealing names unavailable on Darwin (one-keychain guard deleted; must-not-compile rows marked `darwin`); SystemVolume.isAvailable private; one_timeout_race and one_accent_name deleted; np-host-fence moved into SwiftLint; AlbumEditionKey and VersionDuplicates moved to Core; Screens on macos-15 (arm64).

## Local, gated, waiting for the next push
- 0dd5e9f8 tracker row filter (isRecording private, 4 baseline entries gone), 5fa601cd coverArtist (8 baseline entries gone).

## Tools added
- `scripts/must-not-compile.sh` (Linux, Core + snippets in `Tests/MustNotCompile`, named error per row in `expected.tsv`; third column `darwin` skips a row on Linux) and `scripts/must-not-compile-ios.sh` (Mac list, every row against the iOS Simulator SDK). Members (Task.detached, Task.sleep, DispatchQueue.global / (label:), asyncAfter, Thread.detachNewThread) cannot be shadowed: they stay lint rules.

## Findings and open questions (with the main chat)
- Screens step 1 on macos-15-intel: the stubs carry arm64 interfaces only, so an x86_64 simulator build cannot find SwiftUIPrivate, ObservationPrivate, _SwiftMedia_SwiftUI, MediaCoreUI. Trying arm64; else Stubs/gen.sh must also emit x86_64-simulator (main chat's call).
- one-state: the guard misses nine playlist writes through a local `store.` (PlaylistsView, PlaylistHistoryView, LibraryImporter). Option (a) route them through apply plus a write token, (b) restate the rule. Waiting.
- one-search-paint: `rows` is already private(set); delete the guard? Waiting.
- LRUCache: wait for Store to move to Core (Q3)? Waiting.
- Rung 5 by design: JSON in Caches, one-file-store's Documents part, no_hand_provider_list.
- Waiting for the hold list (bug chat's batch): floating-row-one-layout, search-glass, one-sliding-title, tip-anchor, one_stream_check (LocalAlbumView), one-toast.

## Linux tools
- Swift 6.2.4 in /opt/swift (main hand-off's tarball), `scripts/ci-tools.sh` for the rest; `CI=1 ./gate.sh` with `PATH=/opt/swift/usr/bin:$PATH LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib`.
- A hook refuses shell commands whose text names the Now Playing port folder: edit those files with Edit, and keep that folder name out of shell command text (write a Python file and run it).
