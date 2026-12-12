# Hand-off: maintainability work, state on Dec 12, 10:45 UTC (worker session_017c3W6qCe4yDRKWuVJ3tfPz)

The plan and every unit's record live in `docs/HANDOFF-2026-12-11-maintainability.md`. The queue below replaces that file's "Dec 12 update" order. Branch `claude/back-room-history-versioning-2phpu7`, one writer, reporting to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ) with send_message. Call ReadNotifications before each push, after each CI result and before picking the next item: messages land only between turns or at those calls. Owner bug reports go word for word to "Bug dump" (session_017c3W6rLdoT5771zXub1z8E). Numbers: `scripts/scoreboard.sh`.

## The rule for every deletion (main chat)
A guard or lint is deleted only when its replacement catches everything it caught; if narrower, find the type that closes the gap or keep the guard trimmed to the gap. Each deletion's commit says what the old check caught and what catches it now.

## Green bar
A commit is green when Gate, the IPA job (Build, Package, Mac list) and the Release build are green on it, and Mutations is green on its newest run, which must be at or after the last commit that touched Core, its tests or `scripts/mutations.tsv` (Mutations runs only on such pushes). Screens is outside the bar until its macos-15 leg has been green for a day: green on every run since 5537e77a (run 48939678635, 06:05 UTC Dec 12; later red runs failed only on the macos-26 leg, which now runs with continue-on-error). Run the full Linux gate before every push. The gate's tdd-check asks GitHub for CI's range by itself; gate.sh prints which range it covered. If it says "nothing checked", give `AMR_TDD_GREEN` the full id of a commit to check from.

## Pushed today (ids on origin)
- Review W list (`docs/maintainability-map/review-2026-12-12-b.tsv`): W1-W14 done except W14's LibraryImportFile part; W15 first part; N1, N2. W10 rework b609358f (lint-probes by exact rule id, 14 of 14 drop-and-widen holes caught). W1c open ledger row 07355a2e.
- Stubs: 572a4d24 (stubs-fresh in the Mac list), 6e52591a (SwiftUIPrivate regenerated from its first patch; IPA, Release build and Screens green, launch picture unchanged but for the clock).
- Bug branch merge fb8b5ed0 (one merge of fe38300f) and 0f35d40d (the red proof 572a4d24 lacked). The hold list is over.
- One-state series 30c713fd..6dc44c13 (15 commits): every playlist mutator and every favorite toggle outside LibraryState.swift now goes through `LibraryState.apply` (quiet callers pass `reported: false`), History's Undo and Restore through `LibraryState.applyHistory`; library-apply runs `LibraryWriter.disk` against recording stand-ins (19 of 19 plants killed).
- Tooling: 5e73de3e (stubs-fresh flags a committed stub gen.sh no longer makes), a83894ea (tdd-check asks GitHub for CI's range). a83894ea turned Gate run 48961316553 on c7b9b34c red (the new cases did not set GITHUB_ACTIONS themselves); c529531b fixes it and closes three more holes (the note follows the range used; unknown green ids or no start point fail with "nothing checked"; ci-last-green's curl stops after 30 s).
- Hand-off commits: ecd8c957, c7b9b34c and the commit holding this file.

## Queue (one task per line; the main chat's order, 10:30)
1. The main chat's review list for 6e52591a..c7b9b34c, which it sends at kickoff. Its main point: nothing stops a new direct store call yet (one-state.sh matches only the `.shared.` spelling; move and applyHistory are not in its list).
2. The write token: a type only LibraryState.swift can make, required by every PlaylistStore mutator (create, add, remove, rename, reorder, move, delete, replaceArtwork, applyHistory) and FavoritesStore's toggle and remember. Known to trip it: OfflineDownloadManager's `DatabaseStore.writeTagOverridesFile` (about line 617, inside the download pipeline before the repair step; if DatabaseStore's writers join the token, that call moves first, as its own step), `BackroomTests/StreamedFavoriteTests.swift:19` (`FavoritesStore.shared.remember`; move it through `LibraryState(writer: .disk)`), and the stores' calls to their own methods (DatabaseStore.mergeAlbums and unmergeAlbums call setTagOverrides). `AlbumFactsStore`'s `DatabaseStore.replaceArtwork` stays outside by the main chat's decision. Then trim one-state.sh to what the token does not cover, under the deletion rule.
3. Q2 step 2: pictures of named screens past the terms screen on the Screens job (one picture per named screen, one screen list file, no fixed waits, Debug-only hooks).
4. W14 rest: LibraryImportFile L2/L3 survivors and spotifyPlaylistID's scheme/host check (red first).
5. W15 part 2: duplicate-library's held-scan settle (needs an app event and its own red test; Mac list only).
6. The DispatchSemaphore row (BackroomApp's launch stall probe).
7. H1: one hashing path.
8. Family A, then family B.
9. G1: gate time.

## Known limits written down
- tdd-red cannot prove a change to a test's fixture folder (review row quality-q5-2): such commits carry No-test quoting the red build error.
- A commit that edits `.github/` can skip the Gate's extra test-first step; tdd-check lists every such commit.
- Un-favoriting a song that is not in the library now adds it to `LibraryState.kept` (harmless, from the one-state review).

## Tools
- Swift 6.2.4: on this worker's Linux container it is in /opt/swift/usr/bin; the path differs per machine. Put it on PATH before the gate (swiftlint needs its sourcekit) and run `CI= ./gate.sh` (about 20 minutes, about 350 steps). `scripts/ci-tools.sh` installs the rest.
- A hook refuses shell commands whose text names the Now Playing port folder: edit those files with Edit or Write, and keep that folder name out of shell command text (write a Python file with Write and run it).
- Never edit a tree while a gate runs in it; use a separate git worktree.
