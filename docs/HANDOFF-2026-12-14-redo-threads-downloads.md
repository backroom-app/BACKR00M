# Hand-off: redo of the threads and downloads writer (Dec 14)

Branch `claude/redo-threads-downloads-4`, from df107c44 (Fable's last push). The writer before (session B) hit the weekly limit with nothing pushed; this branch redoes its work from a transcript reconstruction (removed from the repo in the last commit, as it was only a working note).
Read with: docs/API.md (Downloads), docs/maintainability-map/mac-owed.md (the three Dec 14 lines), docs/HANDOFF-2026-12-12-writer-7-threads-downloads.md.

## Done (pushed)
- Screens stop observing the downloader. The held patches in docs/maintainability-map/pending/downloads-screens applied without the stale revert of the archive-through-the-library work their first patch carried (OwnCopies, DatabaseStore, LibraryState's `.downloadRemoved`, library-apply and its stand-ins kept as in df107c44), with the reviewer's five conditions:
  - `DownloadJobSnapshot` (Core/Downloads/DownloadJobSnapshot.swift) is progress, done and one `failure` (`kind`, `words`); no file URL. `DownloadJobRows` orders the Queue log (DownloadJobRowsTests, one mutation row).
  - Only `AlbumDownloads.mirror(_:)` (Backend/Downloads/Downloads.swift) applies `.downloads` and `.downloadLine`; `LibraryMirrors.watch(OfflineDownloadManager)` is gone. `scripts/one-state.sh` refuses `.downloads(` / `.downloadLine(` anywhere but Downloads.swift and LibraryState.swift (probes in one-state.test.sh).
  - The batch line clears after the batch's rescan, in the same main turn as `.downloadBatchFinished`.
  - `DownloadAccessoryIDs` lives in Downloads.swift.
- Volume on return: PlaybackCoordinator restarts the outputVolume observation with `.initial` instead of waiting 0.3 s (one baseline entry gone).
- `docs/maintainability-map/pending/fixed-waits.tsv`: the 61 pinned fixed waits (debug 27, timing-bug 12, unsorted 22). The unsorted ones were not read in this redo.
- Door answers: `AlbumDownloads.control(_:started:)` returns `AlbumDownloadAnswer` (Core; AlbumDownloadAnswerTests) for the album page's download control, the docked button and glyph and the album menu, whose actions now take `AlbumDownloadTap`; `AlbumRowDownload` and `downloadStatuses` are gone. `AlbumDownloads.jobRows(title:)` for the Queue tab. `AlbumDownloads.startAtLaunch()` replaces `resumeAtLaunch()` and also starts Auto Download (MusicBackend.warmUp no longer does). `Song.previewOnly` (written, never read) removed.
- A lone music video asked for as a batch toasts that it is only a preview (`DownloadPlan.loneRefusal`, SingleSongBatchTests).
- Downloads loose ends in docs/map: 24 at df107c44, 7 now.

## Not redone (and why)
- `AlbumDownloads.forget(ids:moved:)` (session B's commit 15d0b5d6): the song-state batch 2 redo (claude/redo-song-state-batch2) owns album removal through the Library door and adds it there.
- The three cover-download retry loops onto `Work.retry` (session B's 4fd7dfda): ArtworkStore and ArtworkView belong to the covers redo (claude/redo-covers-cache-5). The entries are marked timing-bug in fixed-waits.tsv.
- Routing `downloadSong` through `downloadBatch` (session B's helper-single-song): its result was never recovered. The single song still runs `download` itself; `DownloadPlan.tellsMissed` was not added, since nothing would call it.

## Overlap with Duet (duet/library-restructure-unverified, untrusted)
Duet made the same moves in its own line: 84fd6b8 (jobs as DownloadJobSnapshot), d3d0cdd (screens stop observing), 1715dfd (one failure field), 7077b56 (DownloadJobRows), 271c0b8 and 00f7325 (Queue job rows through the door), 6e4e8ed (album mark through the door). It keeps the download feed in LibraryMirrors (`watchDownloads`), against the reviewer's condition that only the downloads door applies it, so nothing was taken from it; this branch follows Fable's notes.

## Checks
- Local gate: see the last commit's notes (Linux list; the Mac list cannot run here).
- Core suites run here: DownloadJobRowsTests, SingleSongBatchTests, AlbumDownloadAnswerTests; library-apply.test.sh, one-state.test.sh, mutations-rows.
- Not run: the new mutation rows planted by scripts/mutations.sh (the Mutations workflow runs them on push); anything that needs the iOS SDK (views, OfflineDownloadManager, PlaybackCoordinator). All app changes are owed to the iPhone build (mac-owed.md).

## Next
- The single-song path through `downloadBatch` (destination, stream URL, returned file, refresh and toast) with a Core rule tested first.
- The unsorted 22 fixed waits: read each and mark it visual, debug or timing-bug.
