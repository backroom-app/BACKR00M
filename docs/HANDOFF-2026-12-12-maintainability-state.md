Newer: docs/HANDOFF-2026-12-12-writer-3.md (what the third writer left, and two patch series in docs/maintainability-map/pending/).

## Mac day (the owner's Apple silicon Mac)
1. Install Xcode from the App Store, open it once and accept its terms; it then downloads the iPhone simulator.
2. Install Homebrew (brew.sh), then in Terminal: `brew install xcodegen swiftlint`.
3. Get the code: `git clone https://github.com/backroom-app/BACKR00M.git && cd BACKR00M && git checkout claude/back-room-history-versioning-2phpu7`.
4. Run `zsh scripts/mac-day.sh` and wait (about an hour): it checks the tools, builds for the phone, runs both gate step lists, builds for the simulator, pictures every named screen and runs the app tests, each step PASS or FAIL.
5. Send the folder it names at the end (mac-day/<date and time>: summary.txt, the logs and screens/pass1 with the pictures) to the main chat.

# Hand-off: maintainability work, state on Dec 12, afternoon (worker session_017c3W6rjjroSLGRW76vf86D)

The plan and every unit's record live in `docs/HANDOFF-2026-12-11-maintainability.md`. Branch `claude/back-room-history-versioning-2phpu7`, one writer, reporting to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ) with send_message. Call ReadNotifications before each push, after each CI result and before picking the next item. Owner bug reports go word for word to "Bug dump" (session_017c3W6rLdoT5771zXub1z8E). Numbers: `scripts/scoreboard.sh`.

## The rule for every deletion (main chat)
A guard or lint is deleted only when its replacement catches everything it caught; if narrower, find the type that closes the gap or keep the guard trimmed to the gap. Each deletion's commit says what the old check caught and what catches it now.

## Green bar
A commit is green when Gate, the IPA job (Build, Package, Mac list) and the Release build are green on it, and Mutations is green on its newest run, at or after the last commit that touched Core, its tests or `scripts/mutations.tsv`. Screens is outside the bar until the main chat says it joins. Since W0 no workflow cancels a running run (cancel-in-progress: false): a running run finishes and GitHub keeps only the newest waiting one, so not every head gets runs. The bar is read on whichever head a finished run names, and it covers the commits under it. Run the full Linux gate before every push, once with `GITHUB_ACTIONS=true AMR_TDD_GREEN=<full id of the last green head>` and once without when a commit touches tdd-check, gate.sh or a step list. CI also runs the test-first check as it was at the last green commit: every commit must pass both the current `scripts/tdd-check.sh` and that older one (the older one does not see fixture folders, so a commit with app code and only fixture edits needs a No-test line as well as its Test-edit).

## Pushed by this worker (ids on origin)
Green to the end (Gate, IPA, Release, Screens; Mutations where Core moved):
- 52c850bf (S1, the LibraryWrite token), runs 48970256882 / 48970256742 / 48970256748.
- f3af9fed (S2 `.favoriteToggled`; S3 harness on real HistoryModels, two-target undo checks, disk-writer cases; S5.1 PlaylistHistoryChange to Core), runs 48973688174 / 48973688669 / 48973688158 / Mutations 48973688159.
- 29803409 (S4: No-test wording, fixture folders watched, proofs record their tree, build-error reds refused; plus the proof conversion), runs 48976676961 / 48976676876 / 48976676878.
In CI or queued at the time of writing (each gated locally with 0 failures; read the runs to the end before going on):
- b742f3df (S5: UserPlaylist, PlaylistBook, ImportPlaylist in Core with suites and 22 mutation rows).
- eb99f92e (S6 writer defaults and one-state pins; S7 records; build label steps 1-2, which UNTRACK Backroom.xcodeproj: tell the main chat when it is pushed, the bug chat must hear it before its next merge; DispatchSemaphore shadow and Work.Latch; Spotify link fix with W14's L2/L3 rows).
- the T round (f8b8ce74 LibraryShelf and the non-copyable token, T1-T4; 86322f9d scoreboard counts scripts/tests/lib; 16aa8719 the IPA job's Mac list gets AMR_STEP_SECONDS=1800 for the new probe build; 0ca6b05d records for T5, T7, T8, T10, T11; 3e229b45, this hand-off).
Check `git log origin/claude/back-room-history-versioning-2phpu7` for which of these reached origin, and the runs on the newest.

## Watch on the T round's first IPA run
- `scripts/library-write-probes.sh` (Mac list) has never run: it builds the whole app with `LIBRARY_WRITE_PROBES` and expects 12 named errors from `Backroom/Debug/LibraryWriteProbes.swift`. Each changed expectation names the cause of the new message, so a probe is never accepted while it fails for another reason.
- `LibraryWrite` is `~Copyable` and passed `borrowing`, also across `await` in `applyHistory`; the IPA Build is the first compiler to see that in the real app.
- The build label: the IPA Build step now prints the label and fails on `+dirty`.

## Queue
The queue now lives in `docs/maintainability-map/queue.md` (the order, every open list in full, and the pictures brief beside it in `docs/maintainability-map/screens-brief.md`). Where the list below differs, that file wins. 7dc14c28 (the stores forward their shelves into the default objectWillChange) fixed the T round's red IPA Build and is green to the end: Gate 48986500507, IPA 48986500484 (Mac list 18 steps, 0 failed, the first run of `scripts/library-write-probes.sh`), Release build 48986500518.

1. Finish pushing the batches above, one IPA cycle each, and report each green push to the main chat with run ids.
2. The main chat's reviews, in its order: T1-T3 are in f8b8ce74; then V1 (the Gate workflow's "test-first check as it was at the last green commit" step runs the old script from a temp folder, so it checks nothing and exits 0; it also picks the green id by hash order and lacks tdd-hash.sh: move the step into a script with its own red-first test); then T4-T11 with U2, U5, U6, U7; then U1, U3, U4, U9, U10 (review of batch 2: one source for the star's look and tap, no view-made Bool into apply, stableKey tested with local. paths, state asserted after each apply, a queuing Work stand-in, harness with warnings as errors and real Core types, the real AlbumOrder). The full U and V texts were sent at 13:16 and 13:19 UTC on Dec 12; ask the main chat to resend them in the kickoff.
3. The bug branch landing: one merge commit of the exact commit the main chat sends, every `scripts/mutations.tsv` row from both sides, full gate; then tdd-check prints `Reopens-bug:` like the other trailers. Two must-not-compile files and a Notice lint rule come with that message.
4. One handle per saved file name, by type (ledger gap T5).
5. Q2 step 2 (pictures of named screens): ask the main chat for its build brief first; do not start from the kickoff's short text.
6. W15 part 2 (duplicate-library's held-scan settle), the toast Notice form, recheck-5 and recheck-8 (`docs/maintainability-map/review-bug-branch-2026-12-12.tsv`), OfflineDownloadManager's tag write as its own step, then H1 (the hashing rows in `review-2026-12-12.tsv`; hashing-8b-9 is settled by the untracked project), families A and B, G1.

## Known limits written down
- `LibraryShelf` shares a word with AlbumShelf, ArtistShelf, LibraryHomeShelf and LibraryPinList.Shelf: rename it as one pure rename after the T round is green (main chat).
- The T round was rebuilt once to re-record two red proofs on their real parents (the tree rule caught them): commit messages written before that name cf4c53e2, 8555a94a, 289a7a3a, 2706ee41, 245d29a4; on origin they are f8b8ce74, 86322f9d, 16aa8719, 0ca6b05d and this hand-off.
- Ledger gap rows: W1c, T5, T7, T10, T11.
- `reported: false` stays on Favorite All and the playlist page's swipe until the owner picks always or never (TODO.md).

## Tools
- Swift 6.2.4 in /opt/swift/usr/bin on this container (path differs per machine); `scripts/ci-tools.sh` installs the rest. `CI= ./gate.sh` takes about 25 minutes on 4 cores.
- Run the gate in a separate git worktree; to stop a gate, kill its `xargs -P` and `perl -e` step runners too, or steps keep starting.
- A hook refuses shell commands whose text names the Now Playing port folder: edit those files with Edit or Write.
- scripts/tdd-red.sh records `tree:`; after rewording unpushed commits, proofs stay valid (trees do not change), but a proof made before an unrelated commit landed under the fix must be made again on the real parent.
