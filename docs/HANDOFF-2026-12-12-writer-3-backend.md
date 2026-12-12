# Hand-off: third writer (Playback, Downloads, Clean, Create, Search, Modules), Dec 12 evening

Session session_017c3W6qMjG3xpSj1WVqdSyT. Reports to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ), two lines per batch. Its standing aim (18:49 and 18:54 UTC): untangle Backend in these folders so each job has one path; first job: one download / playback answer per song for the library writer's `SongShown` (session_017c3W6pai5idm3uDsWkoQBG). Cache, threads, Artwork and .github: session_017c3W6sutanqrexJikegUuD (ask before touching Artwork).

## Pushed
- 6a11e3fa: moving covers (`ArtworkLimits.motionLeft(servedMotion: nil)`, `MotionShown.shows(knownAlbumID:)`); `TrackDownloadStatus` (a finished job without a file is not a download; every id of a song counts); `AlbumDownloads.saved` / `isSaved` / `savedFile(for:)` read by the album check, rows, loading ring, preloads, auto-downloads, Make Clean, OnlineAlbumView; the grid tile ring reads `AlbumDownloads.phase` / `.fraction`.
- Next push (gated as the hand-off was written): `ArtistCredit` (Core/Search/ArtistCredit.swift) for ImportMatch, SocialSongFind, `CatalogMerge.leadingArtist`; `RecordingPick.sharesArtist` and its score read it. Table test: Tests/BackroomCoreTests/ArtistCreditTableTests.swift (121 pairs).

## Download answer: what is left (told to the library writer)
- `TrackDownloadStatus` has no `.waiting` (a pending batch after relaunch, `OfflineDownloadManager.pendingBatches`) and no `.failed` (job error; only `AlbumDownloadIcon`'s orange mark in LocalAlbumView reads it, straight from `OfflineDownloadManager.state`). Add both as cases, decided in Core, and move AlbumDownloadIcon onto them.
- A twin (regular/deluxe) counts as saved only once playback recorded the match (`fallbackMatchURL`); no per-row twin search.
- Still reading the download index directly: `AlbumOfflineCopies` (delete: downloader's own files only, on purpose), CreateService (needs the downloader's own copy), PlaybackCoordinator.playbackURL (picks the file; could read `AlbumDownloads.savedFile` first, then the async twin search).
- OfflineDownloadManager lives in Backend/Library (library writer's folder).

## Playback answer: not started
- Loading: `SongLoading` (set only by PlaybackCoordinator, `savedOnPhone`); playing/paused: PlaybackCoordinator. Map every path before changing: start (`StartPlayback`), loading mark, stream pick (`PlaybackResolver` + `RecordingPick`), dead link renewal.

## Tools (gone with the container)
- Swift 6.2.4 in /opt/swift (download.swift.org ubuntu24.04 tarball; resume with `curl -C -`), `scripts/ci-tools.sh` after `dpkg --configure -a --force-confold`. Run the gate in a worktree: `CI= ./gate.sh`, ~25 min, PATH with /opt/swift/usr/bin and LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib.
- A red proof records the parent tree: after any commit lands under the fix, move the code aside and run `scripts/tdd-red.sh` again.
- Six scripts compile CatalogIdentity.swift alone; they now list ArtistCredit.swift too. Any new Core file CatalogIdentity reads must be added there.
