# Hand-off: fifth writer, threads and downloads (Dec 12 evening, session_017c3W6sM5cifYW76rVHEwPv)

Read with: docs/API.md (Threads and Downloads answers at the end), docs/HANDOFF-2026-12-12-writer-3-backend.md, docs/maintainability-map/mac-owed.md.

## Done (local branch threads-work, pushed as claude/back-room-history-versioning-2phpu7 once its gate is green)
- Threads front door: `Backroom/Backend/Work/Work.swift` (moved out of Support, with `Locked.swift`); Core/Work/Newest.swift holds `NewestAnswer`, exported as `Newest` by Work.swift. Reviewer (session_017c3W6teX8qQxMY4Vf6mKn3) OK'd it; its notes are written in API.md.
- Every hand-made "newest answer" counter moved to `Newest` (PlaybackCoordinator, MediaLibrary, HistoryStore, LyricsPane (LyricTurn deleted), SearchView, PullDownToOpen, HomeExploreView, ArtistCatalogRegroup, NowPlayingView). Left: AlbumDrawClock (Debug timing), PlaybackCoordinator's per-song `cacheTokens` (keyed; needs a keyed Newest if wanted).
- Back to main: `Work.onMain` (16 sites) and `.receive(on: Work.main)` (all). Probe: Work.onMain checks captures like `DispatchQueue.main.async` (Swift 6, `-emit-sil` on Linux; `-typecheck` misses sending errors).
- Thread spellings outside Work: 108 measured (kickoff said 110) -> 68: 57 Task.sleep, 8 asyncAfter, 1 Timer (fixed waits, the no_task_sleep / no_delayed_call rule), ImageStore's Task.detached (Store), AlbumDrawClock.
- Loose ends (docs/map/INDEX.md): Threads 37 -> 23 (the 37 were Support's Lantern/Keychain/DiskSpace; now 21 are Locked users and 2 `Newest.Ticket` spellings), Downloads 26 -> 16.
- Downloads: front door file `Backend/Downloads/Downloads.swift` (type still `AlbumDownloads`). `TrackDownloadStatus.failed(reason)`, `AlbumDownloads.failure`; album orange mark reads it. Upload (`.createTrack`) rows are `.skipped` (asked by the library writer). Playback's file pick (catalog) and isCacheable go through the door.
- Owner bug (Search: Kanye West first, Eternal Atake album) fixed by a helper: Core/Search/SearchLead.swift + SearchLeadTests; owner check line in TODO.md.

## Next
- Not done: `Task { @MainActor in }` (about 52) and `MainActor.run` (29): fire-and-forget sync bodies go to Work.onMain; awaited ones stay.
- Step 5 (compile errors for old spellings): `DispatchQueue` cannot be made unavailable app-wide (the Now Playing port uses it). one-work.sh stays until then.
- Downloads readers left (full table: ask the main chat, or rerun the map): QueueTab job log, DownloadAccessoryIDs (counts finished jobs, ignores matches), AlbumOfflineCopies (downloader-only on purpose), SourceState, MediaLibrary:557, CreateService:425, CleanPipeline:174 progress, AlbumActionMenu:376. A `.waiting` case (batch saved, app closed mid-download) is not built.
- Locked move: tell the covers writer (session_017c3W6qSn8EUvJ42JECfHNK) it is pushed; it asked for it.

## Gotchas
- A red proof counts only when the test, the proof and the fix are in ONE commit whose parent has the proof's tree. Helpers split them; squash before pushing.
- Never push before the full gate on the exact tree; the old local branch claude/back-room-history-versioning-2phpu7 holds the pre-rewrite commits (bad trailers): never push it.
- Tools: Swift 6.2.4 /opt/swift, `sh scripts/ci-tools.sh`, gate in a worktree with `CI= ./gate.sh` (~25 min); hooks block sed on any command naming MCUI.
