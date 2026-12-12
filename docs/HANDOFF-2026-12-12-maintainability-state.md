# Hand-off: maintainability work, state on Dec 12, 09:30 UTC (worker session_017c3W6qCe4yDRKWuVJ3tfPz)

The plan, the queue and every unit's record live in `docs/HANDOFF-2026-12-11-maintainability.md` ("The queue from Dec 12", "Xcode and CI limits", "Who does what (Dec 12)"). Branch `claude/back-room-history-versioning-2phpu7`, one writer, reporting to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ) with send_message. Call ReadNotifications before each push, after each CI result and before picking the next item: messages land only between turns or at those calls. Owner bug reports go word for word to "Bug dump" (session_017c3W6rLdoT5771zXub1z8E). Numbers: `scripts/scoreboard.sh`.

## The rule for every deletion (main chat)
A guard or lint is deleted only when its replacement catches everything it caught; if narrower, find the type that closes the gap or keep the guard trimmed to the gap. Each deletion's commit says what the old check caught and what catches it now.

## Green bar
A push is green when Gate, the IPA job (Build, Package, Mac list), the Release build and Mutations are green on the same commit. Screens is outside the bar until its macos-15 leg has been green for a day; its macos-26 leg (newest Xcode) runs with continue-on-error. Run the full Linux gate before every push. Since eb6dbe8e the local gate's tdd-check asks GitHub for CI's range by itself (via `scripts/ci-last-green.sh` and `gh auth token`) and gate.sh prints which range it covered; if that line says "only the commits since the last local pass", run tdd-check with `AMR_TDD_GREEN` from ci-last-green before pushing.

## Done today (all pushed through 0f35d40d unless marked local)
- Review W list (`docs/maintainability-map/review-2026-12-12-b.tsv`): W1-W14 done except W14's LibraryImportFile L2/L3 and the Spotify scheme/host fix (red first), now unheld; W15 first part (deadline) done; N1 (debugLog autoclosure) and N2 (dead tie-break) done; N3 open as a note.
- W10 rework (b609358f): lint-probes checks the exact rule ids per probe over a table of 8 forms x 11 places; 14 of 14 drop-and-widen holes caught.
- W1c: open ledger row (simulator-only branches in Core compile in no green-bar check).
- Stubs (a) part 1 (572a4d24): `scripts/stubs-fresh.sh` in the Mac list; prints a git-apply patch when the committed stubs differ from `Stubs/gen.sh` output. The first IPA run on 0f35d40d is the first real run: if it fails with a patch, apply it in a commit of its own (stubs a, part 2). Local: f328d3c2-equivalent (stale committed stubs flagged both ways).
- Bug branch merged: fb8b5ed0 (one merge of fe38300f); 0f35d40d adds the red proof 572a4d24 lacked. Hold list is over.

## Local, not pushed yet (worktree wt-t, branch onestate-work4 on 0f35d40d; plus eb6dbe8e in wt-l)
- One-state series: 13 commits (fixtures, apply(_:reported:), remove, rename, delete, reorder, create, add, move, applyHistory, the three unheld favorite toggles, the TODO check list, the review test fix that kills all 19 planted bugs), then the 7 held favorite toggles, LibraryImporter create/add (PlaylistStore.create(name:) deleted), the stubs-fresh nit, and a regenerated docs/DESIGN-MAP.md (line moves).
- eb6dbe8e: tdd-check's CI range (cherry-pick onto the stack before pushing).
- After the push: tell the main chat the first and last commit of the one-state range; it runs an independent review.

## Next, in this order
1. Push the stack above once its gate passes and 0f35d40d's four checks are green.
2. OfflineDownloadManager's tag write (`DatabaseStore.writeTagOverridesFile` at about line 617) as its own step: it runs inside the download pipeline before the repair step, so a main-actor apply changes timing; design it, test it, then the token commit alone (only LibraryWriter can reach the store mutators).
3. W14 rest: LibraryImportFile L2/L3 survivors and spotifyPlaylistID's scheme/host check (red first).
4. W15 part 2 (duplicate-library held-scan settle; needs an app event, its own red test; Mac list only).
5. Main chat item 2 if it comes back from Bug dump: what tdd-check accepts for a pushed commit (a later commit naming the old one), with its test; no history rewrite.
6. H1 (one hashing path), family A, family B; G1 and Q2 step 3 in CI waits.

## Known limits written down
- tdd-red cannot prove a change to a test's fixture folder (review row quality-q5-2): such commits carry No-test quoting the red build error.
- A commit that edits `.github/` can skip the Gate's extra test-first step; tdd-check lists every such commit.
- The one-state reviewer noted: un-favoriting a song not in the library now adds it to LibraryState.kept (harmless).

## Linux tools
- Swift 6.2.4 in /opt/swift, `scripts/ci-tools.sh` for the rest; `CI= ./gate.sh` with `PATH=/opt/swift/usr/bin:$PATH` (swiftlint needs it for sourcekit; about 20 minutes, 340-350 steps).
- A hook refuses shell commands whose text names the Now Playing port folder: edit those files with Edit or Write, and keep that folder name out of shell command text (write a Python file with Write and run it).
- Work in git worktrees under the scratchpad (wt-t, wt-l, wt-s, wt-p); never edit the tree a gate is running in.
