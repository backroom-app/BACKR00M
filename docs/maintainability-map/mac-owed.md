# Proven on Linux only: what still owes a Mac proof

The owner's rule (Dec 12, 18:14 UTC): nothing waits for a Mac. Pushes and landings are held only by the local full gate, Gate and Mutations. IPA (build and Mac list), the Release build, pictures and app tests are read when they arrive; a red one is fixed forward first. This list is what they still have to prove. The day the owner's Mac arrives it is the first job. A Mac run that covers an item strikes it here (write `struck: <run id>` in front of the line), and every new landing that touches app code or a Mac list step adds a line.

Last head with a green IPA job (Build, Package, Mac list) and Release build: 6d38717a (IPA 48993420514, Release 48993420493).

## Owed by the iPhone build (IPA Build and Release build compile them)
- R13 47ac23cb: shelves hand out watch callbacks, no publisher; LibraryMirrors and AutoLibraryDownloader use them.
- Z2 step one 7238564d: `.downloadTagged` through apply.
- U2 26dccf8d: SongKey in Core, used by the app.
- R2b fdecebd5: LibraryState's fields in the fileprivate `LibraryFields` (Observation per field).
- C1, C4, C6 (6a3f11c2, 828169cd, 0b763bc1): the named screens, `-AMR-screen`, `.screenMark`, FirstLaunchView's `needsShowing`.
- R6 1189fdc7: `.mirrored(LibraryMirror)`, the feeds moved into LibraryState.swift, `LibraryMirrors.hold`.
- R16 7bc4c46b: LibraryWriter's closures are `let` with an explicit init.
- Z5/Z6 b313736b: Core only; the app compiles the same file.
- Bug fix (third writer) 9bbe9570 and the next commit: `ModuleRegistry.uninstall` and `AnimatedArtworkService.forget` take `servedMotion: Bool?`.
- Bug fix (third writer): `AnimatedArtworkService.knownAppleAlbumID` and `AlbumLinkKey(storeID:)` / `(album:artist:)` (a Store peek).
- Bug fix (third writer): `AlbumDownloads.saved` / `isSaved` / `savedFile(for:)` are `nonisolated static` in a `@MainActor` enum and are read from PlaybackCoordinator, AutoLibraryDownloader, CleanJobs, CleanPipeline, AlbumPresentation, OnlineAlbumView; `AlbumDownloadIcon` reads `AlbumDownloads.phase` / `.fraction`.
- The bug branch landing (merge of 1fa4d497): its own commits from 267189fb to f9240251 (Notice, ErrorNotice, session places, ClipHold, TouchlessControllerRepresentable, SocialSongFind, BarWatch and the rest) were green on Gate and Mutations; their IPA verdict is read with the first IPA run that finishes on or after the merge.
- PlaylistHistoryModel / HistoryPreview move (Core): PlaylistHistoryView.swift call sites (name, isDeleted, deleted row line, loading row, snapshot line, version row, unavailable count, comparison switch, restore effect, version line, Renamed From, addBack guard, play queue) and HistorySongSection.swift (hasMore, shown).
- LibraryLists move (Core): LibraryListsView.swift uses LibrarySongSort, LibraryArtistRow and LibraryLists.songIDs / artistRows / ordered in place of its private Sort, ArtistRow, albumPlace and albumOrder.
- X1: LibraryImporter.swift applies .playlistCreated and .playlistItemsAdded after ImportPlaylist.open / save return (7 lines, parse and lint only).
- Album page follows its album (AlbumLookup, Core): LocalAlbumView.swift's page model builds from LibraryState (albums, renamed, version) and watches LibraryState.Signal.album(id); TrackDestination.swift:33 calls LibraryState.shared.holdingAlbum(of:); new Backend/State/LibraryStateAlbums.swift; MediaLibrary.loadedAlbum and album(containing:) deleted.
- Edits own their reload (FileTags, Core): LibraryState.apply(.tags/.merge/.unmerge) with LibraryWriter.reload and mergeRecords; DatabaseStore typealias OwnTags = FileTags, unmergeEdits, fileTags(of:); call sites in TagEditorPopoverView, AlbumEditPanel, LibraryAlbumOrdering, AlbumMergerView, TrackInfoPopoverView lose their settled/refresh lines.
- Favorites read from LibraryState: QueueListView, NowPlayingView, AlbumRowDownloads, BackroomAccessories, LocalArtistCatalogView, PlaybackMenuContent, AlbumDetailView call LibraryState.shared.isFavorite; FavoritesStore.isFavorite deleted, set(_:_:favorite:) added; CreateService.swift:393 reads LibraryState.shared.favoriteSongs.
- One file, one row (SongKey.rowKey / rebased, ScanDiff, Core): DatabaseStore.swift (canonicalLocalPath, localID, rebasedToDocuments, decodedKey, applyingScan), LibraryScanner.swift (planScan, the scan's row keys, archiveFile lookup), DirectoryListingView.swift (entries[SongKey.rowKey(path:)]).
- Song state front door: Backend/State/LibraryStateShown.swift (new; LibraryState.shown for one song or a list, audioGone(of:)) and LibraryState.holds(key:). No screen calls them yet.

## Owed by the Mac list
- `scripts/library-write-probes.sh` with the table rows added since 6d38717a: R6's `playlistsShownWithoutStore`, `favoritesShownWithoutStore`, `mirrorMadeOutside` (whole app, real Combine), and R20's empty-table refusal (its Linux test fakes the Mac tools).
- R13 (e), not built: the stand-alone program that runs copy-and-assign against Apple's Combine.
- R23: `scripts/must-not-compile-ios.sh` skips the new `core` rows of Tests/MustNotCompile (Notice cases need Core, which that script does not compile); the Mac list's next run proves the skip and the changed count line.

## Owed by the Screens and App tests jobs (the Mac writer's lane)
- The first pictures of the five named screens (C0 to C6); which leg made them and where they are.
- The BackroomTests bundle on the simulator (unit 9).
- SongCover batch 1 (cover writer): ArtworkStore.rebasedArtworkURL now calls Core SongCover.rebased; LyricVideoStore.coverFile names its still after the cover (SongCover.tag) and deletes the track's older stills; Favorites, Playlists, online album and playlist pages and artist sections pick their cover with SongCover.listCover. Not compiled for iOS.
- SongCover batch 2 (cover writer): PlaybackCoordinator.displayCover (library's newest cover, dimmed when the file is gone) feeds Now Playing (NativeNowPlaying/NowPlayingView, MCUI tile and frame), the music bar (ContentView bar art keyed by track + cover, baked dimmed) and the lock screen (NowPlayingArtworkStore, dimmed render, CoverMisses); AlbumFactsStore retries a missed Apple cover through CoverMisses. Not compiled for iOS.
- Covers door slice 1 (cache writer, Dec 12 night): Backend/Artwork/Covers.swift (CoverPicture; image, has, load, prefetch, made async, madeNow) and its first callers: ArtworkView (file decode, remote retry), ArtworkLoader (uiImage, bakedBar now async through Covers.made, barPlaceholder a static let), AlbumBackdrop (blur through Covers.made under ImageVariant.made), AlbumZoomPush (prefetch in a Task), AlbumDrawClock (Covers.has), SongShareSheet (its own CoverPicture enum deleted), ContentView (bar fallback and the Now Playing pre-warm through Covers.load). Watch for: UIImage captured in a @Sendable closure (wrapped in ImagePayload), CoverPicture(drawn:) init in the Views extension. Not compiled for iOS.
- Cache rename (cache writer): Backend/Store/Store.swift is Cache.swift (no code change); CoverMisses is CacheMisses in Core/Shared/StoreLookup.swift (AlbumFactsStore, NowPlayingArtwork). Not compiled for iOS.
- Covers slice 1 batch 2 (cache writer): SearchService (Task + Covers.prefetch inOrder), OnlineArtistView (async let Void prefetches), AvatarPicture.load, Vitrine loadCover through Covers; Covers.prefetch decodes file covers one after another. Not compiled for iOS.
- Covers slice 2 (cache writer): Covers.shown(for:audioGone:) (PlaybackCoordinator.displayCover calls it; LibraryState.audioGone default) and Covers.listCover (OnlineAlbumView, FavoritesView, OnlinePlaylistView, PlaylistsView, LocalArtistSections). Not compiled for iOS.
- Covers motion slice (cache writer): Covers.motion(for:) async / motionNow / lockScreenMotion / albumMotion / albumMotionNow / forgetMotion / forgetMotionMisses / sweepMotionFiles forward to AnimatedArtworkService; callers moved in MusicBackend, ModuleRegistry, LyricLockScreenService, BackendSettingsView, NowPlayingView, NativeMorphDriver, FlightVideo, AnimatedCover, BackroomApp. Not compiled for iOS.
