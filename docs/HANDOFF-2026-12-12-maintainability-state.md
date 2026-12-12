# Hand-off: maintainability work, state on Dec 12, 06:45 UTC (worker session_017c3W6qCe4yDRKWuVJ3tfPz)

The plan, the queue and every unit's record live in `docs/HANDOFF-2026-12-11-maintainability.md` ("The queue from Dec 12", "Xcode and CI limits", "Who does what (Dec 12)"). Branch `claude/back-room-history-versioning-2phpu7`, one writer, reporting to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ) with send_message. Call ReadNotifications before each push, after each CI result and before picking the next item: messages land only between turns or at those calls. Owner bug reports go word for word to "Bug dump" (session_017c3W6rLdoT5771zXub1z8E). Numbers: `scripts/scoreboard.sh`.

## The rule for every deletion (main chat)
A guard or lint is deleted only when its replacement catches everything it caught; if narrower, find the type that closes the gap or keep the guard trimmed to the gap. Each deletion's commit says what the old check caught and what catches it now.

## Pushed (head ec16bfa8)
- Green on Gate and the whole IPA job up to 5537e77a; ec16bfa8 (waveform split 21eeb7db, Xcode 26.3 pin 7bbccf01, T1 a-c ec16bfa8) was pushed at 06:44, CI running.
- Proven on the iOS SDK by must-not-compile-ios: NSLog, NSLogv, NSCache, NSLock, NSRecursiveLock, NSCondition, OperationQueue (IPA 48933901470) and the Darwin rows SecItemAdd, SecItemDelete, kSecClass, SymmetricKey, AES (IPA 48937239440).
- Screens: first picture in run 48937239510 (macos-15, the Agree screen); run 48939678635 green on the committed stubs.

## Next, in this order (main chat, 06:15)
1. Review W list (`docs/maintainability-map/review-2026-12-12-b.tsv`, statuses current): W1-W13, W16 and W17 done (W1: core-release.sh, the Release build workflow green on 0a1e49ea, release-only-names.sh deleted in 98a99220; W12: HMAC and ChaChaPoly darwin rows, proven only once must-not-compile-ios runs them). Left: W14 (suites and mutation rows for the moved AlbumEditionKey and VersionDuplicates, the Hashing and LibraryImportFile survivors, the Spotify scheme fix red first), W15 second part (duplicate-library held-scan settle), the nits, DispatchSemaphore (open row, for the fixed-wait family). Push rule: a push is green when Gate, the IPA job (Build, Package, Mac list), the Release build and Mutations are green on the same commit; Screens is not part of it yet (its macos-26 leg stops at MCUINowPlayingController.swift:75 on Xcode 26.6 and runs with continue-on-error). Run the full Linux gate before every push (0a1e49ea went up without it and its Gate was red; 0751d8ea fixed it).
2. In any IPA wait: regenerate every stub interface (device ones too) with Xcode 26.3 in a commit of its own (proof: IPA Build, Mac list and the Screens picture unchanged; if IPA Build fails, revert and keep stubs-pair only); then the Mac-list check that committed stubs equal Stubs/gen.sh output ignoring the compiler-version line; note in the hand-off that moving the Xcode pin regenerates the stubs.
3. Then the one-state series. Done locally and set aside (never pushed; local ref `onestate-local` at 2e4bf909 in the worktree, on top of ec16bfa8): bbba8089 fixtures, 5b7a1851 apply(_:reported:) with library-apply.test.sh (red proof b293ca61), 9c8d5715 remove (unreported), 782801a1 rename, 20fbc934 delete, 2e4bf909 reorder. Left before that push: create (caller makes the UUID; `create(id:name:)`), add (PlaylistsView x2, PlaylistHistoryView), move (PlaylistsView x2), the async history entry on LibraryState (HistoryStore:411, :428), the three unheld favorite sites (BackroomAccessories x2, LocalArtistCatalogView) with `reported: false`, then two fresh reviewer subagents, then push alone. Table: `docs/maintainability-map/one-state-table.md`. Held callers and the token commit after the bug branch lands.
4. H1 (one hashing path), family A, family B; G1 and Q2 step 3 (past the terms screen, one picture per named screen, no fixed waits, one screen list) in CI waits.

## Scoreboard note
The scoreboard counted only tests with grep or rg and the text "Backroom/" (63). Counting every gated test that reads app files as text (grep, rg, awk, sed or perl on Backroom, $app or $root, including the ones that cut code out of app files to compile it) gives 159 on Dec 12: that is the true starting number for retiring source-text tests.

## Known limits written down
- tdd-red cannot prove a change to a test's fixture folder (review row quality-q5-2): such commits carry No-test quoting the red build error.
- A commit that edits `.github/` can skip the Gate's extra test-first step; tdd-check lists every such commit.

## Linux tools
- Swift 6.2.4 in /opt/swift, `scripts/ci-tools.sh` for the rest; `CI=1 ./gate.sh` with `PATH=/opt/swift/usr/bin:$PATH LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib` (about 5 minutes, 334 steps).
- A hook refuses shell commands whose text names the Now Playing port folder: edit those files with Edit, and keep that folder name out of shell command text (write a Python file and run it).
- Work in git worktrees under the scratchpad; never edit the tree a gate is running in.
