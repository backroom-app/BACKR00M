# Hand-off: third writer, Dec 12 evening (session_017c3W6qMjG3xpSj1WVqdSyT)

Successor's two areas: threads (late answers) and downloads. Plan rules (main chat, 19:50): a folder per job with one front-door file; the reviewer session_017c3W6teX8qQxMY4Vf6mKn3 reads a front door before callers move; a big move is done only when an iPhone build of it passed. Others: song state session_017c3W6pai5idm3uDsWkoQBG (`SongShown`, reads my answers), covers and cache session_017c3W6sutanqrexJikegUuD (Store API, `CacheMisses`; ask before touching Artwork). I claimed Backend/Support/Work.swift for threads.

## Threads: 110 places outside Work.swift (rough grep, MCUI and Chroma left out)
- Spellings counted: `Task.detached`, `DispatchQueue.`, `Task.sleep`, `Timer.`, `asyncAfter`, hand-made `generation += 1`. Most: Debug 23, Views/NowPlaying 18, Backend/Playback 11, Views/Search 8, Backend/Modules 6, App 5.
- Work.swift has: `background` (2 forms), `later`, `deadline` (+ `DeadlinePassed`), `value(of:within:)`, `watchMainThread`, `Latch` (signal / take / wait), `Lane` (serial write / read / flush / flushBlocking).
- Lacks: "only the newest answer counts" (one type for the hand-made generation counters in PlaybackCoordinator, Search, History and views) and a named "back to the main thread". Old spellings to make unavailable afterwards (Core/Shared/Unavailable.swift pattern), then delete `scripts/one-work.sh` + baseline and the sleep / timer lint rules the compiler then covers.

## Downloads: every edge case and what the code does today (after 6a11e3fa)
- One answer: `TrackDownloadStatus.of(item:job:saved:)` (Core/Downloads/AlbumDownloadSummary.swift), fed by `AlbumDownloads.saved(id)` = download index or recorded match file; `isSaved(item)` / `savedFile(for:)` read every id (`MediaItem.remoteIDs`).
- Half downloaded album: phase idle, fraction counts saved songs; tile ring and page ring read the same `AlbumDownloads.fraction`.
- Cancelled midway: `cancel` drops unfinished jobs and saves the ids as removed; row shows the arrow.
- Failed: job error -> row `.notDownloaded`; only `AlbumDownloadIcon` (LocalAlbumView) shows the orange mark, reading `OfflineDownloadManager.state` directly. TODO: a `.failed` case.
- File deleted outside the app: index entry kept, `localURL` checks the file, so not saved; a finished job no longer counts (fixed).
- App closed mid-download: jobs are memory only; the batch is saved (`pendingBatches`) and resumes online; meanwhile rows show the arrow. TODO: a `.waiting` case.
- Downloaded twice / under two ids: both ids recorded; any id counts.
- Same recording on two albums, regular / deluxe: counts only once playback recorded the match (`fallbackMatchURL`); no per-row twin search (async in `localFallback`).
- Stream copy (preload) next to a file: preload is "plays without network" (savedOnPhone, loading ring), never "downloaded".
- Dead stream link / a tap while another song loads: playback side, not mapped yet (`SongLoading`, `PlaybackResolver`, `StartPlayback`).
- Still reading the index directly on purpose: `AlbumOfflineCopies` (delete only the downloader's files), CreateService (own copy). Could move: `PlaybackCoordinator.playbackURL`. `OfflineDownloadManager` lives in Backend/Library.

## Pushed with this hand-off
- `ArtistCredit` (Core/Search): ImportMatch, SocialSongFind, `leadingArtist`, `RecordingPick` read it; 121-pair table in ArtistCreditTableTests. Six scripts compile CatalogIdentity.swift alone and now list ArtistCredit.swift too.

## Tools (gone with the container)
- Swift 6.2.4 in /opt/swift (download.swift.org ubuntu24.04 tarball, `curl -C -` to resume); `scripts/ci-tools.sh` after `dpkg --configure -a --force-confold`. Gate in a worktree: `CI= ./gate.sh`, ~25 min. A red proof records the parent tree: after anything lands under the fix, re-record it. A tests-only commit that edits a script line still needs a `Test-edit:` naming it.
