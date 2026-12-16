# Fix round: 7 writers, one build

Base: origin/claude/build-dec14 (dc5c742e). Each writer branches from it and pushes ONLY to its own branch `claude/fix-<area>`.
The manager merges all 7 branches into claude/build-dec14 and makes ONE IPA. Do not push to build-dec14.

What to fix: docs/owner-requests/STATUS.md (this branch). Every line in your sections that is NOT DONE or PARTIAL,
plus your numbers from section 7 (owner bug list #1-46, all pending — the owner saw them broken on the current build),
plus PHONE lines in your area that describe a bug the owner reported.

## Owners (a writer edits ONLY files under its paths)

| Area | Branch | Owns paths (Backroom/…) | Items |
|---|---|---|---|
| playback | claude/fix-playback | Backend/Playback, Core/Playback, Core/SongState, Backend/Modules, Core/Modules, Backend/Downloads, Core/Downloads, Backend/Tracker, Core/Tracker, Backend/AudioFiles, Core/AudioFiles, Backend/Work, Core/Work | #43 (cover choice logic), #44, #45, #46; section 1 playback/source lines; section 8 modules on by default; Track Info source. ALSO: randomized invariant test harness (thousands of random play/swipe/seek/timeout/network-drop/relaunch sequences, owner rules checked after each step) in Tests/ |
| nowplaying | claude/fix-nowplaying | Views/NowPlaying, Views/Lyrics, Views/QueueTab, Views/MCUI, Views/MCUIHost, Core/NowPlaying, Core/Lyrics, Backend/Lyrics | #21-27, #33, #37, #42, #43 (view side), music bar play/pause/forward, waveform rules; section 1 now playing/lyrics/queue lines. NOT SongComments*.swift (backend writer owns those) |
| chrome | claude/fix-chrome | Views/Shared (except BackroomWatermark.swift), Core/Shared, App, Views/Create, Core/Create, Backend/Create, Views/Search, Views/Trackers, Views/Onboarding, Core/Onboarding | #13, #19, #20, #28, #30, #31, #32, #34, toasts, glass, toolbar, icons, loading spinner; section 5; Create/drops lines from section 2; Queue/Trackers big title (ask nowplaying before touching QueueTab — or give them the shared title component to call) |
| library | claude/fix-library | Views/Album, Views/Artist, Views/Library, Core/Album, Core/Albums, Core/Artist, Backend/Albums, Core/Library, Backend/Library, Core/Search, Backend/Search, Core/Import, Backend/Import, Core/Artwork, Backend/Artwork, Views/Settings import screens only if under Import paths | #38, #39, #40, #41; section 2 except Create; Amazon removed from import |
| stats | claude/fix-stats | Views/Stats, Views/History, Core/Stats, Core/History, Backend/History, Backend/LastFM, Views/Shared/BackroomWatermark.swift | #1-7, #14-18, #29; section 3 (map, recap, watermark IBM Plex Mono screenshot-only) |
| social | claude/fix-social | Views/Social, Views/Settings, Backend/Settings, Core/Models only if social | #8-12, #35, #36; section 4 |
| backend | claude/fix-backend | supabase/, Backend/Clean, Core/Clean, Backend/Duplicates, Core/Duplicates, new Backend/Comments + Core/Comments, Views/NowPlaying/SongComments*.swift | section 1 backend lines: comments backend (tables, RLS, rules, paging), clean maps client, duplicates. Write migrations; do NOT apply them (owner OK needed) |

## Rules
- Need a change in a file you don't own? send_message the owner (roster below) asking for it, with the exact change. Don't edit it yourself.
- Shared files everyone may touch: project.yml (add files only), TODO.md, docs/CODE-MAP.md and docs/DESIGN-MAP.md (regenerate; manager re-runs them at merge), Tests/ (your own new test files only).
- Tests: every fix that has logic gets a Linux test (swift test). Commits follow the repo's tdd-check trailers (Test-edit: / No-test:). Run ./gate.sh before each push.
- Pushing to your branch triggers CI on GitHub's Mac; that is your compile check. Read the result with gh api (actions runs for your branch) and fix compile errors.
- Owner rules: never play Apple audio except for music videos; system colors; no code comments; keep the owner's words in STATUS.md as the spec.
- When done, send_message the manager (session_017c3W6sNFaCHC3JTbrvgDv9) "DONE <area>": branch, last commit, and per item: fixed / not fixed + why.

## Merge notes (manager)
- After merging fix-library (b6f7062f+) and fix-nowplaying: NowPlayingView.swift `.task(id: TallCoverKey.of(...))` add `disc: track.coverDisc` to `Covers.albumMotionNow(...)` and `Covers.albumMotion(...)` (#43 disc covers).
- Fix scripts/tests/ci-last-green.test.sh (fails on base dc5c742e: picks .tdd/green-extra cd5adc03).
- Commit 86b8a1b9 (playback) "Reopens-bug: lock screen play/pause" trailer is wrong; it fixes it.
- Regenerate docs/CODE-MAP.md and docs/DESIGN-MAP.md after all merges.
- After merging fix-backend + fix-library: LibraryScanner.swift, in `if changed || oldEntries.isEmpty {` after `ArtworkStore.removeUnreferencedArtwork()` add `if !commitUpserts.isEmpty { await DuplicateLibrary.shared.sweep() }`.
- scripts/tests/create-drop-wheel.test.sh: keep both chrome (start side + Share) and library (plus icon) hunks.
- CreateService.rpc extension exists on both fix-chrome (9f3f7064) and fix-backend: keep ONE copy.
