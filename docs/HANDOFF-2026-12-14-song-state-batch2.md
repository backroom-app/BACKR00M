# Hand-off: song state + library screens, batch 2 redo (Dec 14)

Branch claude/redo-song-state-batch2, on top of df107c44. Redoes the seventh song-state writer's batch 2, which was never pushed (weekly limit, Dec 12). Batch 1 and the search and album-page doors were already in df107c44.

## Done
- Album removal through the Library door (LibraryState.swift, so the Linux harness builds it): `AlbumRemoval`, `nonisolated static func removal(of:) -> AlbumRemoval` (the album's song files on the phone), `func remove(_:as:) -> Bool` (archives through `archive`, offers emptied folders, forgets downloads through `AlbumDownloads.forget(ids:moved:)`, then `apply(.albumDeleted)`; files that did not move between the question and the tap return false and remove nothing). Callers: AlbumActionMenu, LocalAlbumView. Gone: `AlbumDownloads.deleteAlbum`, `OwnCopies.deleteAlbum`, `LibraryScanner.albumHasLocalFiles`, `LocalAlbumPageModel.existingFiles`.
- Reviewer ruling kept: `remove` calls no OfflineDownloadManager; `AlbumDownloads.forget(ids:moved:)` (OwnCopies) does the remote ids of the moved files, the remote and local forgets and the retired stream rows. docs/API.md's Downloads line says so. Downloads loose ends stay 24.
- Small change from the old path: remote ids are read for the moved files only (before: every file handed in), so a file that did not move keeps its download entry.
- `archivedSong(_:)` replaces `archivedInfo(_:)`: a coverless archived song takes its library album's cover (album key first, then `ArchiveTitle.isSameSong`). ArchiveView no longer works it out.
- Lists door (LibraryStateLists.swift): `recentAlbums()` (folded; the unfolded var is gone), `recentSongs()`, `songs(sortedBy:)`, `artists()`, `songs(byArtist:)`, `songs(creditedTo:)`. LibraryListsMemo is deleted. `LocalArtistSections.build(artist:found:version:)`.
- Harness: library-harness.sh builds ArchiveTitle.swift; stand-ins for `AlbumDownloads.forget`, `EmptiedFolderPrompt`, `Covers.albumKey`; library-apply checks the removal door and the archived cover.
- Library loose ends 40 -> 32.

## Not done (differences from the stranded batch)
- `albums(sortedBy:customOrder:)` was not moved into the door: AlbumOrder.arrange and CoverColors stay in LibraryListsView (waits for the covers writer's colours answer).
- ArtistSongIndex and LibraryArtistLookup stay in Views/Artist/LocalArtistSections.swift (artist-index.test.sh reads them there); only the door uses LibraryArtistLookup now.
- `recentSongs()` calls AlbumPresentation.canonicalOrder (Views/Album): move it to Core.

## Proof
- Linux: library-apply, library-write, library-commit pass; full gate result in the report of this redo.
- iPhone: nothing compiled; lines in docs/maintainability-map/mac-owed.md.
