# Paused helper work (downloads writer, Dec 14; helpers stopped at the usage limit)

Both patch sets are based on c6b9a6a7 (the downloads-screens landing); apply on a branch from it with `git am`, finish, check, then merge.

## door-answers/ (screens ask the downloads door)
Plan in its first patch (door-answers.md); second patch is unchecked WIP. Reviewer ruling (session_017c3W6sGdEjFEVopgTnGmhW, Dec 14, origin cd934f47):
- control(_:started:) -> AlbumDownloadAnswer replaces AlbumDownloads.phase/fraction/failure (delete them); failure goes into the answer. Also move AlbumActionRow (57/63) and LocalAlbumView (672-715) onto control(_, started: nil); remove the screens' direct AlbumDownloadSummary calls (AlbumRowDownloads, AlbumDetailView 353/638/1214) in the same batch. Taps stay in the view, switching on control.tap.
- jobRows() -> [DownloadJobRows.Row] with no closure: the door reads titles from LibraryState. `jobs` goes internal (Debug may keep a debug-only read).
- startAtLaunch(): the only start of AutoLibraryDownloader (MusicBackend.swift:73 goes); a second call is a no-op (say so in the door).
- Song.previewOnly: delete (written only: AlbumPresentation 31/168, Models 55).

## single-song/ (a single song download through downloadBatch)
Unchecked WIP: a Core rule in DownloadPlan.swift and SingleSongBatchTests.swift; the OfflineDownloadManager change was not started. Test-first: the red proof is made on the parent of the fix.
