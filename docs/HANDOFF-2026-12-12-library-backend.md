# Hand-off: library backend door (fourth writer, Dec 12 night)

Scope: library writes and reads in non-view files under Backroom/Backend, moved onto LibraryState's door. Reviewer (session_017c3W6teX8qQxMY4Vf6mKn3) answered OK WITH CHANGES; all four changes applied.

## Door added (LibraryState.swift, one extension at the end; disk side Backend/Library/LibraryDisk.swift)
- `rescan()`: the one rescan (waits for the first load; a call during a scan shares one extra pass). `.downloadRemoved` / `.albumDeleted` use it too (their own writer closure is gone); the library writer's `.rebuildDatabase` should call it.
- `isLoaded`, `isScanning`: read-only, observed, the loader's own flags (the ones songsOnceLoaded waits on and rescan runs under); the first full load sends `.albumIndexChanged` unreported so readers wake. For QueueFileRows, LibraryPins.settled, ScreenLaunch, LibraryView, AlbumMergerView (screens writer, told).
- `songsOnceLoaded()`, `sameRecordings()` ([] before the first scan and mid-scan, as before), `duplicatePairs()` (waits until the album index matches).
- `archive(_:) -> LibraryArchive` (Core: moved songs + EmptiedFolder offers; `ArchivePick` in Core skips streams, gone files, files in Archive, doubles); moved songs leave the shown albums at once, then one rescan.
- `replaceAudio(of:with:)`: original kept in Archive, put back if the swap fails, then one rescan.
- `apply(.catalogCover(file:where:))` replaces `.playlistArtwork`: saved entries + playlists + shown songs and albums at once.
- `LibraryWriter` takes `files: LibraryFiles` (tests pass a stand-in, `.unused` in scripts/tests/library-apply/stubs.swift).
- Copy marks and same-recording groups share `VersionDuplicates.sameRecording` (Core).

## Moved
- SilenceTrimmer (replaceAudio), DuplicateLibrary (duplicatePairs, song(id), archive), SongCopies (sameRecordings), LyricsService x2 and PlaybackCoordinator (songsOnceLoaded), AlbumFactsStore (catalogCover, override(for:)). Library loose ends 182 -> 175 (74 after merging the other writers' moves).

## Left, and why
- Views that archive or rescan (LocalAlbumView, AlbumActionMenu, ArchiveView, TrimManagerView, QueueFileRows, BackendSettingsView): library writer's files; told to move them onto archive()/rescan().
- Downloads/OwnCopies.swift (removeOwnCopies): the new downloads writer (session_017c3W6rdzq8eyWyxCVKbWZP) moves it onto archive() (told); it still spells `LibraryScanner.EmptiedFolder`, kept working by a typealias in LibraryScanner. Drop the alias once it spells `EmptiedFolder`.
- AutoLibraryDownloader (MediaLibrary.ready / refresh): Downloads folder, threads writer's.
- ArtworkStore's loadTagOverrides: Covers folder, cache writer's.
- Play history, path and id helpers, Core value helpers, MusicBackend launch wiring: not this job (kickoff).

## Next
- FIRST (main chat's ruling on reviewer point 4e, not started): same recording is one answer. `VersionDuplicates.recordings` (transitive groups) is the only grouping, computed once per `LibraryState.contentVersion` and kept in LibraryState; `VersionDuplicates.copies` is derived from those groups (others = group members on another album that is not the same release; twin = a member on the same album); delete the pairwise feeder (`MediaLibrary.duplicateCopies` / `LibraryAlbumIndex.copies`). Linux test: A~C, B~C, A!~B gives one group and the same copies from both readers; add a mutation row. Screens writer (session_017c3W6sPzywV95nXNbH79xD) reads it through SongShown.copy; send it a note when pushed. Visible difference to report: "Also in" can list one more copy when recordings link through a third.
- First file scan starts itself after the full load (`FirstScan`, Core, in MediaLibrary.loadInBackground); the screens writer (session_017c3W6sPzywV95nXNbH79xD) removes LibraryView's `.task` refresh (told).
- Drop `typealias EmptiedFolder` in LibraryScanner once Downloads/OwnCopies.swift spells `EmptiedFolder`.
- Reviewer: no public refresh(); import is one door call that ends refreshed (screens writer's importFiles); the first load stays LibraryState's job.

## Proof
- Linux: library-apply (runFiles), library-commit, library-write, one-state, ArchivePickTests + VersionDuplicatesTests, mutation rows for both files (9 of 9 killed), duplicate-library built on Linux with the Combine stand-in (all ok).
- iPhone: nothing compiled for iOS; line in docs/maintainability-map/mac-owed.md.
