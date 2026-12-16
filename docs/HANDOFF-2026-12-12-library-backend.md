# Hand-off: library backend door (fourth writer, Dec 13)

## Next
- Screens writer (told, Dec 13): move LocalAlbumView onto shown().copy and delete the two-line bridge in MediaLibrary.swift (`typealias DuplicateCopy`, `duplicateCopies(of:)`); QueueFileRows calls `LibraryState.shared.reloadLibrary()` and drops its one-state.baseline line.
- one-state.baseline has 3 lines, none in this writer's files: ArtworkStore (covers writer, artwork pass), OfflineDownloadManager (downloads writer, batch repairs), QueueFileRows (screens writer, above). one-state.sh, its baseline and test go in the batch that empties it.
- Loose ends left in backend files and why: MusicBackend `LibraryMirrors.watch(player)` (launch wiring, same as the stores' own watch(self)); AppDataRegistry `FavoritesFile.name` and StorageBreakdown `LibraryScanner.supportedExtensions` (constants; a Core home for them is a rename, not a move); ArtworkStore, AutoLibraryDownloader (other writers).

## Done (Dec 13, pushed 9cb8c15d)
- Same recording is one answer: `VersionDuplicates.sameRecordings` (Core) works out the transitive groups and derives each song's copies from them. LibraryState keeps one `SameRecordings` per contentVersion + albumIndexes + `SameRecording.heard`; `sameRecordings()` and `copies(of:)` read it. During a rescan the last groups stay; empty only before the first scan. `SongShown.copy` is `.otherAlbums([VersionDuplicates.Copy])`. `LibraryAlbumIndex.copies` deleted.
- `reloadLibrary()`: drops phone-file rows (LibraryFiles.dropFileRows), then the one rescan. one-state.sh reads Backend/Library/LibraryDisk.swift as the door's disk side.
- Silence marks: SilenceTrimmer owns Silence Cache.json; DatabaseStore holds no silence data. MusicBackend.warmUp no longer makes the music folder (the launch load does). LibraryScanner's EmptiedFolder alias deleted.
- Reviewer: OK WITH CHANGES, all applied (one Reload door, "Also in" through shown(), last groups during a rescan).

## Proof
- Linux: full local gate 365 steps, 0 failed after the mutation-row fix; library-apply (one answer, rescan keeps last groups, reload order), VersionDuplicatesTests (A~C, B~C, A not~B), 4 new or re-pointed mutation rows killed.
- iPhone: nothing compiled; lines in docs/maintainability-map/mac-owed.md.
