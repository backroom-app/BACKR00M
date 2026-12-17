# Hand-off: seventh writer, threads and downloads (Dec 12 night, session_017c3W6rdzq8eyWyxCVKbWZP)

Read with: docs/HANDOFF-2026-12-12-writer-6-threads-downloads.md, docs/API.md (Threads and Downloads answers), docs/maintainability-map/mac-owed.md.

## Done (pushed)
- Album menu and tracker artist downloads start through AlbumDownloads.download (tracker-artist-download.test.sh reads that spelling).
- Bug: an out-of-space batch toasts "N songs didn't download: your iPhone is out of space." with no Modules (DownloadFailure, DownloadPlan.notice/offersModules, test-first).
- Bug: a single song is a batch of one (OfflineDownloadManager.downloadSong saves a PendingBatch, resumes at launch, status line; PendingBatch.favorites; DownloadPlan.resumeRoute, test-first). Still runs `transfer` itself, not through downloadBatch.
- Core/Downloads/DownloadNames (file naming) and Core/Tracker/TrackerTakes (take picking), old ODM functions deleted.
- Threads: 4 Views waits now real signals (Marquee, NowPlaying crossfade + skip spring, FlightVideo KVO); Work.debounce / Work.retry (Core/Work/Debounce.swift, Retry.swift, Backend/Work/Waits.swift; reviewer OK) for Search typing, AutoLibraryDownloader kick, music-bar cover retry; Debug -vitrinePlay waits on search.$rows.
- Reviewer refused a bare Work.pause: no sleep wrapper. Visual timings stay on the baseline.

- OwnCopies archives through LibraryState.archive(); .downloadRemoved gone (.addedToLibrary); .albumDeleted/.forgetSongs cancel downloads in apply; deleteFromDatabase only deletes rows (proof b5b8f783).
- deleteAlbum leaves the downloads door: the library-screens writer (session_017c3W6sPzywV95nXNbH79xD) moves it behind LibraryState.remove (reviewer ruling). Don't edit it.

## Waiting to merge
- Branch dl-screens-a581 (local, in .claude/worktrees/agent-a581231f7be8b0f2b; 4 commits 513a4e4b f1f8c7ea f23f314d ddcd58fd): screens stop observing the downloader (12 -> 5 files), DownloadJobSnapshot is the one job value, DownloadJobRows (Core) orders the Queue log. Asked the new reviewer (session_017c3W6sGdEjFEVopgTnGmhW) about its two extras: LibraryState `case downloadLine(String?)` and DownloadAccessoryIDs one main turn later. Merge with a merge commit after the OK; add mutation row: DownloadJobSnapshot.swift `return job.isCompleted ? 2 : 0` -> `return job.isCompleted ? 0 : 2` DownloadJobRowsTests. This branch is NOT pushed: if the container is gone, redo from the description.

## Next
- Covers writer is now session_017c3W6pcFcJLKH8qEQBbq2k; both downloader files are freed to it (twinMisses, skipUntilRetry onto CacheMisses). Map rule agreed: Core value types a door takes or returns are door; other Core types named outside count.
- Loose ends Downloads 25 (map counts Core types DownloadNames, AlbumDownloadSummary, DownloadPlan named outside): DownloadNames.sanitizedDownloadTitle is title matching used by library/tracker code; decide honestly (door answer or not a downloads job).
- Fixed waits left (~65): Views (a) visual timings, Debug NativeBackdrop windows, LaunchHooks (Debug, 23); phone-only list in each helper report is in mac-owed.md.
- one-work.sh cannot go: the compiler cannot stop DispatchQueue.global / Task.detached (a shadowing extension loses to the system's; tried on Linux).

## Gotchas
- A helper's commit that edits a test folder and code needs a red proof made on that commit's parent (worktree at the parent, checkout the test from the commit, scripts/tdd-red.sh), committed later is fine.
- Helpers must not all use one branch name (two used `work`).
- gate.sh prints no output for a failed step: rerun the step alone. core-package.sh can fail in a full gate while helpers build (collision); passes alone.
- Baseline JSON: rewrite with json.dumps(d, ensure_ascii=False)+'\n'.
- mutations-rows refuses rows that only change a number or `$0`/`$1` (without a `rule:` why).
