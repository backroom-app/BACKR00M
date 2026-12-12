# Hand-off: library backend callers (fourth writer, Dec 12)

Scope: Library loose ends in non-view files under Backroom/Backend and Backroom/Core, moved onto LibraryState's existing door. No door functions added (main chat: never a one-to-one forwarder).

## Moved
- SocialSongFinder, LibraryImporter, PlaybackCoordinator (missing-file twin): the phone's songs come from `LibraryState.albumIDs` / `albums` in list order, not `LocalSearchIndex.songs`. Library 190 -> 187.

## Left, by what the door lacks (sent once to the library writer)
- Wait until the library has loaded: LyricsService (MediaLibrary.ready, then albums), PlaybackCoordinator (MediaLibrary.ready).
- Archive and rescan (a library write outside apply): SilenceTrimmer (LibraryScanner.archiveFile), DuplicateLibrary (archiveAlbum, refresh(forceScan:), refresh/indexed/duplicate pairs).
- Same-recording copies: SongCopies (MediaLibrary.duplicateRecordings).
- Play history: CreateService, PlaybackCoordinator (PlayHistoryStore), HistoryStore (PlayHistoryEntry).
- Path and key helpers that CLAUDE.md names as the one way (DatabaseStore.folder, localID, overrideKey, canonicalOverrideKey, canonicalLocalPath, rebasedToDocuments, loadTagOverrides, replaceArtwork): AlbumQuality, CleanPipeline, LyricsService, PlaybackSessionStore, AlbumFactsStore, SourceState, DebugSnapshot, KeychainStore. The count cannot fall here unless API.md exempts them or the door hands them out.
- Pure Core/Library value helpers (AlbumEditionKey, LibraryAlbumIndex.artistKeys, ArtistCredits, PlayCount, UserPlaylist, HomePage, SongKey) in AlbumMergeSuggestions, AlbumVersions, ArtistAlbumIndex, SearchProvider, PlaybackCoordinator(+MissingTracks), HistoryStore, SessionRecorder, NamedScreen, SongState: a placement decision, not a door call.
- Downloads-owned (threads writer): OfflineDownloadManager in CreateService, CleanPipeline, SourceState, TrackerRules, PlaybackCoordinator+StreamURL, +MissingTracks.
- MusicBackend: LibraryMirrors.watch(player) and LibraryScanner.ensureVisibleFolder (launch wiring).
- Not touched by order: DatabaseStore, LibraryScanner, OfflineDownloadManager (library writer's unpushed work); App, Debug, Views.

## Resume
- When the library writer adds a door read for "loaded" or an archive change, move LyricsService, PlaybackCoordinator, SilenceTrimmer and DuplicateLibrary onto it, one file per commit, then `python3 scripts/code-map.py --write` and note the Library number.
- Text tests pin call text: scripts/tests/social-play-instant.test.sh, history-only-song.test.sh.
