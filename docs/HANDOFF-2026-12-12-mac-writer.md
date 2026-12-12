# Hand-off: Mac writer (cache and threads), Dec 12 evening

Branch `claude/back-room-history-versioning-2phpu7`. Report to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ) in two lines per batch: line 1 what can no longer show wrong or freeze, on which screen, and what the owner should try; line 2 commit, gate result, checks loosened or removed (or "none"). Other writers: session_017c3W6pai5idm3uDsWkoQBG (state handling, album page), session_017c3W6qMjG3xpSj1WVqdSyT (owner bug list). First to claim a file keeps it; message them before a batch.

## Owner rules now
More app, less checking: no new checks unless one replaces an old one; each writer checks its own work (full local gate on the merged tree before every push); the owner judges by pictures.

## This writer owns
- Every file under `.github/` (workflows, `actions/tools`, `actions/mac-wait`, `actions/sim-stubs`), `scripts/screens/`, `scripts/mac-day.sh` + test.
- Area: cache and threads across the app. Goal: nothing ever shows old data or another item's data (also on a tap before data is there, or fast skips); the app never freezes. Deciding logic goes to `Backroom/Core` with Linux tests; screens only show state; every cache through `Store` (docs/STORE.md).

## Done this session
- CI: Intel Screens leg; cached xcodegen (CI-W1), macos-26 Screens leg by hand only (W2), IPA split build / mac-list (W3), ten slowest steps (W4), private-symbols table cache (W5), Mutations in 3 shards + fan-in (W6), pictures + app tests as the IPA run's `simulator` job after build (W8), wait-for-a-Mac in each summary (W9), x86_64 stub copies for Intel simulators (W10, try 1 of 2). Ledger rows CI-W1..W10.
- Mac day: `zsh scripts/mac-day.sh` (owner steps at the top of docs/HANDOFF-2026-12-12-maintainability-state.md).
- BackroomTests sorted: docs/maintainability-map/backroomtests-sort.tsv. Moves parked (queue.md last lines); LRCParser moved to Core (7 cases on Linux).

## In flight when this was written
- Merged: LRCParser and PlaybackRules moved to Core (24 cases on Linux). Stopped and not merged, since the new folder split gives Search and Modules to another writer: the ApplePlaylist / LockScreenSlot move, the Resolver / ModuleRegistry tests and the artist shelves helper (their worktrees under .claude/worktrees/ can be deleted). PageSwipeDrag's move is parked in queue.md.
- No Screens picture yet. CI-W10 try 1 is in the IPA run of the push after 6a7b72ab; if the simulator build or launch still fails on Intel, stop (cap: two tries) and leave pictures to the owner's Mac.

## First job (main chat, 18:54, ahead of the folder maps)
The library writer builds one song value in Backroom/Core (what a song is and its state, one function, read by every screen) and sends its shape. This writer's part is the cover: one answer per song for "which picture, and is it there yet" (own cover, album's, a cleaned or twin copy's, none; late arrival, a song no longer shown, a cover saved by one screen and not seen by another), decided once in Core with Linux tests behind PictureAddress / ArtworkCache.source, and the places that answer it their own way deleted. The map of today's answers (five writers of MediaItem.artworkURL, where screens disagree, edge cases, covers kept outside Store, main-thread cover work, and the proposed Core SongCover.pick with its ~15 callers) is docs/maintainability-map/cover-map.md; check its file:line references against the code before acting. Open owner pick: how a song whose audio file is gone shows its cover.

## The aim now (main chat, 18:49; replaces the artist and cache-by-screen aims)
The owner: "Fixes don't stick", "Changes don't carry over", "Backend is a tornado". Untangle Backroom/Backend by folder. This writer's folders: Backend/Store, Support, Artwork, Lyrics, LastFM, Tracker and their Core counterparts (caches, threads, pictures and what is fetched for them). session_017c3W6pai5idm3uDsWkoQBG: Library, State, Albums, Models, History, Duplicates, Import, AudioFiles, Settings. session_017c3W6qMjG3xpSj1WVqdSyT: Playback, Downloads, Clean, Create, Search, Modules. Ask the owner of any other file first.
1. Map (an hour at most, in your notes): for each job the folders do (get a cover for an album, keep a fetched answer, run something off the main thread, drop a late answer), every path that does it today.
2. A job with more than one path, its own cache or thread handling beside Store / SavedFile / Work, or a private copy of the same data: one type owns it, every caller moves to it, the other paths are deleted in the same batch.
3. Foundation-only logic to Backroom/Core with Linux tests. Most duplicate paths first; Artwork is the biggest folder. Views change only at call sites; nothing looks or behaves differently except that things stop disagreeing.
4. A guard or baseline made pointless by the removal is deleted in the same batch (say so in line 2). Screens comes second now.
Report line 1 (owner words): what is now one thing instead of several, and which kind of bug can no longer come back; line 2: commit, gate, checks removed or loosened.

## Older leads (keep only what fits the aim)
- Many hand-rolled generation counters (HomeExploreView, ArtistCatalogRegroup, PullDownToOpen, SearchView scopeSwitch, HistoryStore, PlaybackCoordinator playGeneration); LyricTurn (Backend/Lyrics/LyricLookup.swift) is the one shared shape. A Core "newest answer wins" type with Linux tests, then one screen per batch.
- `Store.cached` reads memory only: after a relaunch ArtistPageView shows black until `ArtistPageLink.find` reads disk.
- Module scripts on the main thread (`@MainActor ModuleEngine`); Settings › Debug hang (cause not proven; its two sections load off the main thread, so look at ScreenPictures capture on page appear).
- Owner (Dec 12): TODO.md is out of date; prove from code and history that a report still holds before working on it, and fix or delete its TODO line if not. Prefer places where the same thing is cached or threaded twice in different ways (the app feels "disconnected"; the main chat is asking the owner what that looks like).
