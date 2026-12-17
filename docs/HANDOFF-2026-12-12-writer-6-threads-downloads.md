# Hand-off: sixth writer, threads and downloads (Dec 12 night, session_017c3W6sVSv3W1dntgrLSGWw)

Read with: docs/API.md (Threads and Downloads answers), docs/HANDOFF-2026-12-12-writer-5-threads-downloads.md, docs/maintainability-map/mac-owed.md.

## Done (pushed, fce2eb7a)
- Gate red since 18:27 fixed: scripts/hooks/push-tdd-check.py asked `gh auth token` in the same try as the green list (e7aadcc3, test-first). dead-link.test.sh builds Work.swift, Newest.swift, Locked.swift (c0f0f16e).
- Threads: API.md says which hops are `Work.onMain` (reviewer OK). 19 `Task { @MainActor }` hops moved (53 -> 35 left: bodies that await, or hold AVPlayer/AVPlayerItem; AppDataRegistry and Lantern stay because their Linux tests build them without Work). `NewestByKey` (Core/Work/Newest.swift, reviewer OK) for Store's per-key loads; the cache writer (session_017c3W6t2L3E1tf2MDWpgTKY) moves Cache.swift onto it.
- Downloads door (Downloads.swift, reviewer OK round 2): download(items,label:), downloadSong(into:streamURL:), file(for:), resumeAtLaunch, ownFile(id:), ownFiles(), deleteOwnCopy, downloadedVideoIDs, matchFromLibrary, removedFromLibrary/addedToLibrary (apply only), jobs, batchLine, waitingBatches (DownloadBatchSnapshot), hasOwnCopies, removeOwnCopies, deleteAlbum. Callers moved in 5 batches. Files naming OfflineDownloadManager outside: 28 -> 18. Loose ends Threads 23 -> 21, Downloads 16 -> 9.
- Bug: a second download of a song already downloading saved "name 2" (DownloadPlan.starting, test-first; download() is now a wrapper, the body is `transfer`).
- Album delete-download: files move in Backend/Downloads/OwnCopies.swift, rows through LibraryState.apply(.downloadRemoved / .albumDeleted) with writer closures restoreRows, deleteRows, rescan. Two one-state baseline lines gone (TODO count 4).

## Next
- When the library writer's `.addedToLibrary` and the fourth writer's `archive()` land: fold `.downloadRemoved` into `.addedToLibrary` + rescan, and make removeOwnCopies call archive() (reviewer's ask).
- Left outside the door: ArtistCatalogView:534 `downloadBatch` (tracker-artist-download.test.sh greps that text: needs a Test-edit), QueueTab job rows read LibraryState's mirror of JobProgress, DownloadAccessoryIDs (row width), CleanPipeline progress watch, redraw-only `@ObservedObject OfflineDownloadManager.shared` (needs a door change signal), DatabaseStore's uncancel/cancel hooks (not inside apply yet), the text helpers (to Core later).
- Threads: 57 Task.sleep + 8 asyncAfter + 1 Timer are fixed waits (no-sleep rule); one-work.sh stays until DispatchQueue can be stopped.
- Loose end (API.md): a single song download differs from a batch of one (no resume, lost on app close). Found, not fixed: a batch's out-of-space failure toasts the "couldn't be found… Modules" reason.

## Gotchas
- A red proof counts only when the fix's parent tree is the proof's tree: when replaying commits, put the fix right after its base. Adding trailers to unpushed commits: `git filter-branch --msg-filter` keeps trees (and proofs) intact.
- A commit changing a test folder file (stubs) plus code needs `Test-edit:` naming the test script (`library-apply.test.sh`).
- Run tdd-check outside gate.sh with `AMR_GATE_LISTS=scripts/gate/portable.txt` (the Mac list's tests need CryptoKit). Never `git commit -a` during a merge with conflicts.
- core-package.test.sh hits the 900 s step limit when five helpers share the CPU: rerun it alone.
