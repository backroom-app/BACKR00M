# Backend-State

Folder `Backroom/Backend/State`: 10 files, 16 types, 172 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Library (28), Backend-Library (27), Core-Models (8), Core-Albums (4), Backend-Playback (3), Core-History (3), Backend-Artwork (2), Backend-Downloads (2), Backend-SavedData (2), Core-Downloads (2), Views-Album (2), Backend-Albums (1), Backend-Clean (1), Backend-History (1), Backend-Support (1), Backend-Work (1), Core-Artwork (1), Core-SongState (1), Core-Support (1), Debug (1), Views-Trackers (1).

Its types are used from: Backend-Library (12), Views-Album (11), Views-Library (11), Debug (10), Views-NowPlaying (9), Views-Search (7), Views-Artist (5), Views-Settings (5), Backend-Downloads (4), Backend-Playback (3), App (2), Backend-Create (2), Backend-Duplicates (2), Backend-History (2), Views-History (2), Views-QueueTab (2), Backend-Artwork (1), Backend-AudioFiles (1), Backend-Import (1), Backend-Lyrics (1), Backend-Search (1), Views-MCUIHost (1), Views-Social (1), Views-Stats (1), Views-Trackers (1).

## Files

- `Backend/State/LibraryArtistIndex.swift`: ArtistSongIndex, ArtistSongIndex.Song, LibraryArtistLookup
- `Backend/State/LibraryChange.swift`: LibraryChange
- `Backend/State/LibraryFiles.swift`: LibraryDuplicatePairs, LibraryEditOffer, LibraryFiles
- `Backend/State/LibraryMirrors.swift`: LibraryMirrors
- `Backend/State/LibraryShelf.swift`: LibraryShelf, LibraryShelf (extension), SavedRead, SavedRead (extension)
- `Backend/State/LibraryState.swift`: AlbumRemoval, FavoritesStore (extension), LibraryChange (extension), LibraryFields (extension), LibraryMirror, LibraryMirrors (extension), LibraryState, LibraryState (extension), LibraryState.Signal, LibraryWrite, LibraryWriter, LibraryWriter (extension), PlaylistStore (extension)
- `Backend/State/LibraryStateAlbums.swift`: LibraryState (extension)
- `Backend/State/LibraryStateFiles.swift`: LibraryState (extension)
- `Backend/State/LibraryStateLists.swift`: LibraryState (extension)
- `Backend/State/LibraryStateShown.swift`: LibraryState (extension)

## Types

### AlbumRemoval (struct)

Declared: `Backend/State/LibraryState.swift:959`

Used by 2 files: `Backend/State/LibraryStateFiles.swift` 1, `Views/Album/LocalAlbumView.swift` 5

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `let files: [MediaItem]` (Backend/State/LibraryState.swift:960)
- `var archivesFiles: Bool` (Backend/State/LibraryState.swift:961)

### ArtistSongIndex (struct)

Declared: `Backend/State/LibraryArtistIndex.swift:3`

Used by 1 files: `Backend/State/LibraryStateLists.swift` 2

Uses: ArtistCredits, LibraryArtistLookup, LibraryState, LocalAlbum, MediaItem

- `init(_ songs: [Song])` (Backend/State/LibraryArtistIndex.swift:13)
- `static func positions(of names: [String]) -> [String: [Int]]` (Backend/State/LibraryArtistIndex.swift:28)
- `func songs(by artist: String, primary: String) -> [Int]` (Backend/State/LibraryArtistIndex.swift:40)

### ArtistSongIndex.Song (struct)

Declared: `Backend/State/LibraryArtistIndex.swift:4`

Used by: not traced (another type has the same name).

Uses: ArtistCredits, LibraryArtistLookup, LibraryState, LocalAlbum, MediaItem

- `let libraryArtist: String` (Backend/State/LibraryArtistIndex.swift:5)
- `let artistName: String` (Backend/State/LibraryArtistIndex.swift:6)
- `let albumArtistName: String?` (Backend/State/LibraryArtistIndex.swift:7)

### LibraryArtistLookup (struct)

Declared: `Backend/State/LibraryArtistIndex.swift:45`

Used by 1 files: `Backend/State/LibraryStateLists.swift` 3

Uses: ArtistCredits, ArtistSongIndex, LibraryState, LocalAlbum, MediaItem

- `let songs: [MediaItem]` (Backend/State/LibraryArtistIndex.swift:46)
- `let albums: [LocalAlbum]` (Backend/State/LibraryArtistIndex.swift:47)
- `let albumOfSong: [Int]` (Backend/State/LibraryArtistIndex.swift:48)
- `let libraryArtists: [String]` (Backend/State/LibraryArtistIndex.swift:49)
- `let named: [String: [Int]]` (Backend/State/LibraryArtistIndex.swift:50)
- `init(albums: [LocalAlbum], song: (MediaItem) -> MediaItem?)` (Backend/State/LibraryArtistIndex.swift:52)
- `static func make(_ state: LibraryState) -> LibraryArtistLookup` (Backend/State/LibraryArtistIndex.swift:71)
- `func matchIndex() -> ArtistSongIndex` (Backend/State/LibraryArtistIndex.swift:75)
- `func songs(creditedTo artist: String, index: ArtistSongIndex) -> [(song: MediaItem, album: LocalAlbum)]` (Backend/State/LibraryArtistIndex.swift:82)
- `func songs(named artist: String) -> [MediaItem]` (Backend/State/LibraryArtistIndex.swift:88)

### LibraryChange (enum)

Declared: `Backend/State/LibraryChange.swift:3`; extended: `Backend/State/LibraryState.swift:215`

Used by 2 files: `Backend/State/LibraryMirrors.swift` 1, `Debug/LibraryWriteProbes.swift` 2

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

Cases: albums, tags, downloadTagged, merge, unmerge, playlistItemRemoved, playlistRenamed, playlistReordered, playlistDeleted, playlistCreated, playlistItemsAdded, playlistItemsMoved, catalogCover, cover, favorite, favoriteToggled, streamDownloaded, mirrored, remember, addedToLibrary, downloads, downloadLine, albumDeleted, forgetSongs, queue, refreshed, downloadBatchFinished, albumIndexChanged, archiveRestored, archiveDeleted, archiveEmptied

- `var name: String` (Backend/State/LibraryState.swift:216)

### LibraryDuplicatePairs (struct)

Declared: `Backend/State/LibraryFiles.swift:38`

Used by 2 files: `Backend/Library/LibraryDisk.swift` 1, `Backend/State/LibraryState.swift` 1

Uses: ArchivedSong, DatabaseStore, DatabaseStore.TagOverride, EmptiedFolder, LibraryArchive, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LocalAlbum, MediaItem, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, SameRecordings, VersionDuplicates

- `let versions: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/State/LibraryFiles.swift:39)
- `let unchecked: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/State/LibraryFiles.swift:40)

### LibraryEditOffer (struct)

Declared: `Backend/State/LibraryFiles.swift:3`

Used by 1 files: `Backend/State/LibraryState.swift` 6

Uses: ArchivedSong, DatabaseStore, DatabaseStore.TagOverride, EmptiedFolder, LibraryArchive, LibraryDuplicatePairs, LibraryEditUndo, LibraryFiles, LibraryHit, LocalAlbum, MediaItem, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, SameRecordings, VersionDuplicates

- `let id` (Backend/State/LibraryFiles.swift:4)
- `let kind: LibraryEditUndo.Kind` (Backend/State/LibraryFiles.swift:5)
- `let revert: [String: DatabaseStore.TagOverride?]` (Backend/State/LibraryFiles.swift:6)
- `let mergesBefore: Set<String>?` (Backend/State/LibraryFiles.swift:7)

### LibraryFiles (struct)

Declared: `Backend/State/LibraryFiles.swift:10`; extended: `Backend/Library/LibraryDisk.swift:3`, `Backend/Library/LibraryDisk.swift:78`

Used by 2 files: `Backend/History/HistoryStore.swift` 4, `Backend/State/LibraryState.swift` 2

Uses: AlbumDownloads, ArchivePick, ArchivedSong, ArtworkStore, DatabaseStore, DatabaseStore.TagOverride, EmptiedFolder, LibraryArchive, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryHit, LibraryScanner, LocalAlbum, LocalSearchIndex, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, SameRecording, SameRecordings, VersionDuplicates, Work

- `static let disk` (Backend/Library/LibraryDisk.swift:4)
- `let isLoaded: () -> Bool` (Backend/State/LibraryFiles.swift:11)
- `let isScanning: () -> Bool` (Backend/State/LibraryFiles.swift:12)
- `let loaded: () async -> Void` (Backend/State/LibraryFiles.swift:13)
- `let rescan: () async -> Void` (Backend/State/LibraryFiles.swift:14)
- `let sameRecordings: () -> SameRecordings?` (Backend/State/LibraryFiles.swift:15)
- `let soundVerdicts: () -> Int` (Backend/State/LibraryFiles.swift:16)
- `let dropFileRows: () -> Void` (Backend/State/LibraryFiles.swift:17)
- `let discCover: (String, Int, String?) async -> Void` (Backend/State/LibraryFiles.swift:18)
- `let downloadRows: ([OfflineDownloadManager.DownloadBatchWrites.PendingRepair], Set<String>, Bool) -> Void` (Backend/State/LibraryFiles.swift:19)
- `let duplicatePairs: () async -> LibraryDuplicatePairs` (Backend/State/LibraryFiles.swift:20)
- `let archive: ([MediaItem]) -> LibraryArchive` (Backend/State/LibraryFiles.swift:21)
- `let replaceAudio: (URL, URL) throws -> Void` (Backend/State/LibraryFiles.swift:22)
- `let catalogCover: (URL, (MediaItem) -> Bool) -> Void` (Backend/State/LibraryFiles.swift:23)
- `let archived: () async -> [ArchivedSong]` (Backend/State/LibraryFiles.swift:24)
- `let archivedInfo: (URL) async -> MediaItem?` (Backend/State/LibraryFiles.swift:25)
- `let restoreArchived: ([URL]) -> Void` (Backend/State/LibraryFiles.swift:26)
- `let deleteArchived: ([URL]) -> Void` (Backend/State/LibraryFiles.swift:27)
- `let emptyArchive: () -> Void` (Backend/State/LibraryFiles.swift:28)
- `let removeEmptiedFolder: (EmptiedFolder) -> Void` (Backend/State/LibraryFiles.swift:29)
- `let importItem: (URL) async throws -> Int` (Backend/State/LibraryFiles.swift:30)
- `let search: (String) -> [LibraryHit<LocalAlbum>]` (Backend/State/LibraryFiles.swift:31)
- `let versions: (LocalAlbum) -> [LocalAlbum]` (Backend/State/LibraryFiles.swift:32)
- `let related: (LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum])` (Backend/State/LibraryFiles.swift:33)
- `let checkSounds: ([MediaItem]) async -> Bool` (Backend/State/LibraryFiles.swift:34)
- `let savedID: (MediaItem) -> String?` (Backend/State/LibraryFiles.swift:35)

### LibraryMirror (struct)

Declared: `Backend/State/LibraryState.swift:4`

Used by 2 files: `Backend/State/LibraryChange.swift` 1, `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

### LibraryMirrors (enum)

Declared: `Backend/State/LibraryMirrors.swift:5`; extended: `Backend/State/LibraryState.swift:15`

Used by 5 files: `App/BackroomApp.swift` 1, `Backend/Downloads/Downloads.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/PlaylistStore.swift` 1, `Backend/Playback/MusicBackend.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, CatalogRegroup.Output, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaybackCoordinator, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `static func start()` (Backend/State/LibraryMirrors.swift:8)
- `static func hold(_ more: [AnyCancellable])` (Backend/State/LibraryMirrors.swift:23)
- `static func watch(_ player: PlaybackCoordinator)` (Backend/State/LibraryMirrors.swift:27)
- `static func watch(_ store: FavoritesStore)` (Backend/State/LibraryState.swift:16)
- `static func watch(_ store: PlaylistStore)` (Backend/State/LibraryState.swift:22)

### LibraryShelf (class)

Declared: `Backend/State/LibraryShelf.swift:19`; extended: `Backend/State/LibraryShelf.swift:51`

Used by 4 files: `Backend/Library/FavoritesStore.swift` 6, `Backend/Library/PlaylistStore.swift` 2, `Backend/State/LibraryState.swift` 1, `Debug/LibraryWriteProbes.swift` 2

Uses: LibraryWrite, SavedFile, SavedFileFormat, SavedRead

- `init(_: borrowing LibraryWrite, _ value: Value, saved: SavedRead<Value>?)` (Backend/State/LibraryShelf.swift:23)
- `var value: Value` (Backend/State/LibraryShelf.swift:28)
- `func watch(_ receive: (Value) -> Void) -> AnyCancellable` (Backend/State/LibraryShelf.swift:30)
- `func watchChanges(_ receive: (Value) -> Void) -> AnyCancellable` (Backend/State/LibraryShelf.swift:34)
- `static func watch<Other>(_ first: LibraryShelf<Value>, and second: LibraryShelf<Other>, _ receive: (Value, Other) -> Void) -> [AnyCancellable]` (Backend/State/LibraryShelf.swift:38)
- `func set(_: borrowing LibraryWrite, _ next: Value)` (Backend/State/LibraryShelf.swift:45)
- `nonisolated var customMirror: Mirror` (Backend/State/LibraryShelf.swift:52)

### LibraryState (class)

Declared: `Backend/State/LibraryState.swift:229`; extended: `Backend/State/LibraryState.swift:179`, `Backend/State/LibraryState.swift:778`, `Backend/State/LibraryState.swift:884`, `Backend/State/LibraryState.swift:895`, `Backend/State/LibraryState.swift:923`, `Backend/State/LibraryState.swift:968`, `Backend/State/LibraryStateAlbums.swift:3`, `Backend/State/LibraryStateFiles.swift:3`, `Backend/State/LibraryStateFiles.swift:16`, `Backend/State/LibraryStateLists.swift:3`, `Backend/State/LibraryStateShown.swift:3`, `Views/NowPlaying/QueueListView.swift:540`

Used by 80 files: `App/ContentView.swift` 6, `Backend/Artwork/Covers.swift` 3, `Backend/AudioFiles/SilenceTrimmer.swift` 1, `Backend/Create/CreateService.swift` 3, `Backend/Create/SocialSongFinder.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/Downloads/Downloads.swift` 6, `Backend/Downloads/OwnCopies.swift` 3, `Backend/Duplicates/DuplicateLibrary.swift` 2, `Backend/Duplicates/SongCopies.swift` 1, `Backend/History/HistoryStore.swift` 3, `Backend/Import/LibraryImporter.swift` 2, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/MediaLibrary.swift` 9, `Backend/Library/OfflineDownloadManager.swift` 4, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift` 3, `Backend/Playback/PlaybackCoordinator.swift` 2, `Backend/Search/AlbumFactsStore.swift` 2, `Backend/State/LibraryArtistIndex.swift` 1, `Backend/State/LibraryMirrors.swift` 1, `Debug/CornersView.swift` 1, `Debug/LaunchHooks.swift` 6, `Debug/LibraryWriteProbes.swift` 5, `Debug/ScreenLaunch.swift` 2, `Views/Album/AlbumActionMenu.swift` 5, `Views/Album/AlbumDetailView+AlbumMenu.swift` 3, `Views/Album/AlbumDetailView+RowMenu.swift` 2, `Views/Album/AlbumDetailView+Sections.swift` 1, `Views/Album/AlbumEditPanel.swift` 9, `Views/Album/AlbumMergerView.swift` 5, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/LocalAlbumView.swift` 15, `Views/Album/OnlineAlbumView.swift` 7, `Views/Album/TagEditorPopoverView.swift` 6, `Views/Artist/AppleSeeAllViews.swift` 2, `Views/Artist/ArtistPhotoView.swift` 1, `Views/Artist/LocalArtistSections.swift` 3, `Views/Artist/OnlineArtistView+TopSongs.swift` 2, `Views/Artist/OnlineArtistView.swift` 2, `Views/History/HistoryPieces.swift` 1, `Views/History/PlaylistHistoryView.swift` 1, `Views/Library/FavoritesView.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryHome.swift` 4, `Views/Library/LibraryListsView.swift` 3, `Views/Library/LibraryPins.swift` 4, `Views/Library/LibraryView.swift` 4, `Views/Library/LocalArtistCatalogView.swift` 3, `Views/Library/OnlinePlaylistView.swift` 2, `Views/Library/PinHistoryView.swift` 1, `Views/Library/PlaylistsView.swift` 6, `Views/Library/SongListPage.swift` 1, `Views/MCUIHost/BackroomAccessories.swift` 4, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 2, `Views/NowPlaying/NowPlayingView+Panes.swift` 1, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 3, `Views/NowPlaying/NowPlayingView.swift` 2, `Views/NowPlaying/PlaybackMenuContent.swift` 4, `Views/NowPlaying/TrackDestination.swift` 2, `Views/NowPlaying/TrackInfoPopoverView.swift` 3, `Views/NowPlaying/UpNextList.swift` 3, `Views/QueueTab/QueueFileRows.swift` 2, `Views/QueueTab/QueueTabView.swift` 2, `Views/Search/SearchView+FeatureRow.swift` 1, `Views/Search/SearchView+Library.swift` 1, `Views/Search/SearchView+Playback.swift` 1, `Views/Search/SearchView+ResultsList.swift` 1, `Views/Search/SearchView+Rows.swift` 3, `Views/Search/SearchView+ScopeSwipe.swift` 1, `Views/Search/SearchView.swift` 7, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/ArtworkManagerView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/DirectoryListingView.swift` 1, `Views/Settings/TrimManagerView.swift` 3, `Views/Social/SocialView.swift` 1, `Views/Stats/RadioView.swift` 2, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: Activity, ActivitySubject, AddToPlaylist, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumPresentation, AlbumRemoval, AlbumSortChoice, AlbumSortKeys, AlbumVersions, ArchiveTitle, ArchivedSong, ArtistCredits, ArtistSongIndex, CleanLibrary, CoverColors, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, Design, Design.Control, Design.Space, Design.TextSize, DownloadJobSnapshot, EmptiedFolder, EmptiedFolderPrompt, FavoriteMove, FavoriteMove.Favorites, FavoriteSymbol, FavoritesStore, LibraryArchive, LibraryArtistLookup, LibraryArtistRow, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryWrite, LibraryWriter, ListFadeMask, LocalAlbum, LyricsPane, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, Palette, PlayHistory, PlayHistoryEntry, PlaybackClock, PlaybackRules, PlayerDotMenuButton, PlaylistHistoryChange, PlaylistStore, QueueHeaderOverlay, QueueScrollAnchor, SameRecordings, SongCommentCountButton, SongCommentsPane, SongCover.Shown, SongKey, SongLoading, SongShown, TileLabel, TouchLog, TrailingSwipeMarker.View, UpNextList, UpNextRow, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `nonisolated var customMirror: Mirror` (Backend/State/LibraryState.swift:180)
- `static let shared` (Backend/State/LibraryState.swift:230)
- `var albumIDs: [String]` (Backend/State/LibraryState.swift:232)
- `var albums: [String: LocalAlbum]` (Backend/State/LibraryState.swift:233)
- `var songs: [String: MediaItem]` (Backend/State/LibraryState.swift:234)
- `var kept: [String: MediaItem]` (Backend/State/LibraryState.swift:235)
- `var versions: [String: Int]` (Backend/State/LibraryState.swift:236)
- `var listVersion: Int` (Backend/State/LibraryState.swift:237)
- `var contentVersion: Int` (Backend/State/LibraryState.swift:238)
- `var renamed: [String: String]` (Backend/State/LibraryState.swift:239)
- `var favorites: Set<String>` (Backend/State/LibraryState.swift:240)
- `var favoriteOrder: [String]` (Backend/State/LibraryState.swift:241)
- `var playlistIDs: [String]` (Backend/State/LibraryState.swift:242)
- `var playlistNames: [String: String]` (Backend/State/LibraryState.swift:243)
- `var playlists: [String: [String]]` (Backend/State/LibraryState.swift:244)
- `var downloads: [String: DownloadJobSnapshot]` (Backend/State/LibraryState.swift:245)
- `var downloadLine: String?` (Backend/State/LibraryState.swift:246)
- `var queue: [String]` (Backend/State/LibraryState.swift:247)
- `var queuePosition: Int` (Backend/State/LibraryState.swift:248)
- `var refreshes: Int` (Backend/State/LibraryState.swift:249)
- `var downloadBatches: Int` (Backend/State/LibraryState.swift:250)
- `var albumIndexes: Int` (Backend/State/LibraryState.swift:251)
- `var missingSongs: [MediaItem]` (Backend/State/LibraryState.swift:252)
- `var mergeRecords: [DatabaseStore.MergeRecord]` (Backend/State/LibraryState.swift:253)
- `var editUndo: LibraryEditOffer?` (Backend/State/LibraryState.swift:254)
- `init(writer: LibraryWriter)` (Backend/State/LibraryState.swift:269)
- `func resolve(_ albumID: String) -> String` (Backend/State/LibraryState.swift:273)
- `func album(_ id: String) -> LocalAlbum?` (Backend/State/LibraryState.swift:277)
- `func song(_ id: String) -> MediaItem?` (Backend/State/LibraryState.swift:281)
- `func override(for item: MediaItem) -> DatabaseStore.TagOverride?` (Backend/State/LibraryState.swift:285)
- `func version(of albumID: String) -> Int` (Backend/State/LibraryState.swift:289)
- `func holdingAlbum(ofSong songID: String) -> LocalAlbum?` (Backend/State/LibraryState.swift:293)
- `func holds(key: String) -> Bool` (Backend/State/LibraryState.swift:297)
- `func isFavorite(_ songID: String) -> Bool` (Backend/State/LibraryState.swift:301)
- `var favoriteSongs: [MediaItem]` (Backend/State/LibraryState.swift:305)
- `func playlistSongs(_ id: String) -> [MediaItem]` (Backend/State/LibraryState.swift:319)
- `var nowPlaying: MediaItem?` (Backend/State/LibraryState.swift:323)
- `func applyHistory(_ change: PlaylistHistoryChange) async -> Bool` (Backend/State/LibraryState.swift:327)
- `func apply(_ change: LibraryChange, reported: Bool = true)` (Backend/State/LibraryState.swift:331)
- `func watch(_ signal: Signal, _ action: () -> Bool)` (Backend/State/LibraryState.swift:471)
- `func undoEdit(_ id: UUID) async -> Bool` (Backend/State/LibraryState.swift:564)
- `var isLoaded: Bool` (Backend/State/LibraryState.swift:779)
- `var isScanning: Bool` (Backend/State/LibraryState.swift:784)
- `func rescan() async` (Backend/State/LibraryState.swift:789)
- `func reloadLibrary() async` (Backend/State/LibraryState.swift:793)
- `func chooseDiscCover(album: String, disc: Int, contentID: String?) async` (Backend/State/LibraryState.swift:798)
- `func writeDownloadRows(_ repairs: [OfflineDownloadManager.DownloadBatchWrites.PendingRepair], retiring retiredIDs: Set<String>, reapplyingTagEdits: Bool)` (Backend/State/LibraryState.swift:802)
- `func songsOnceLoaded() async -> [MediaItem]` (Backend/State/LibraryState.swift:806)
- `func sameRecordings() -> [[String]]` (Backend/State/LibraryState.swift:811)
- `func copies(of songs: [MediaItem]) -> [String: [VersionDuplicates.Copy]]` (Backend/State/LibraryState.swift:815)
- `func duplicatePairs() async -> LibraryDuplicatePairs` (Backend/State/LibraryState.swift:832)
- `func archive(_ songs: [MediaItem]) -> LibraryArchive` (Backend/State/LibraryState.swift:837)
- `func removeEmptiedFolder(_ folder: EmptiedFolder)` (Backend/State/LibraryState.swift:845)
- `func archivedFiles() async -> [ArchivedSong]` (Backend/State/LibraryState.swift:849)
- `func importFiles(_ urls: [URL]) async -> LibraryImport` (Backend/State/LibraryState.swift:854)
- `func replaceAudio(of song: MediaItem, with file: URL) throws` (Backend/State/LibraryState.swift:868)
- `func albumsOnceLoaded() async -> [LocalAlbum]` (Backend/State/LibraryState.swift:885)
- `func search(_ text: String) -> [LibraryHit<LocalAlbum>]` (Backend/State/LibraryState.swift:890)
- `func albumVersions(of album: LocalAlbum) -> [LocalAlbum]` (Backend/State/LibraryState.swift:896)
- `func relatedAlbums(of album: LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum])` (Backend/State/LibraryState.swift:900)
- `func listenForSameRecordings(of songs: [MediaItem]) async` (Backend/State/LibraryState.swift:904)
- `func libraryAlbum(holding songs: [MediaItem]) -> (inLibrary: Bool, album: LocalAlbum?)` (Backend/State/LibraryState.swift:910)
- `func songs(sortedBy sort: LibrarySongSort) -> [MediaItem]` (Backend/State/LibraryState.swift:926)
- `func archivedSong(_ file: ArchivedSong) async -> MediaItem?` (Backend/State/LibraryState.swift:934)
- `nonisolated static func removal(of album: LocalAlbum) -> AlbumRemoval` (Backend/State/LibraryState.swift:969)
- `func holdingAlbum(of track: MediaItem) -> LocalAlbum?` (Backend/State/LibraryStateAlbums.swift:4)
- `func libraryArtist(of track: MediaItem) -> String?` (Backend/State/LibraryStateFiles.swift:4)
- `func remove(_ album: LocalAlbum, as shown: AlbumRemoval) -> Bool` (Backend/State/LibraryStateFiles.swift:17)
- `func recentAlbums() -> [LocalAlbum]` (Backend/State/LibraryStateLists.swift:13)
- `func recentSongs() -> [MediaItem]` (Backend/State/LibraryStateLists.swift:20)
- `func albums(sortedBy choice: AlbumSortChoice, customOrder: [String]) -> [LocalAlbum]` (Backend/State/LibraryStateLists.swift:26)
- `func artists() -> [LibraryArtistRow]` (Backend/State/LibraryStateLists.swift:44)
- `func songs(byArtist name: String) -> [MediaItem]` (Backend/State/LibraryStateLists.swift:50)
- `func songs(creditedTo artist: String) -> [(song: MediaItem, album: LocalAlbum)]` (Backend/State/LibraryStateLists.swift:54)
- `func shown(_ item: MediaItem) -> SongShown` (Backend/State/LibraryStateShown.swift:4)
- `func shown(_ items: [MediaItem]) -> [SongShown]` (Backend/State/LibraryStateShown.swift:8)
- `func audioGone(of item: MediaItem) -> Bool` (Backend/State/LibraryStateShown.swift:25)
- `var queueSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:541)
- `var upNextSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:545)
- `var hasUpNext: Bool` (Views/NowPlaying/QueueListView.swift:550)
- `var barSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:554)

### LibraryState.Signal (enum)

Declared: `Backend/State/LibraryState.swift:469`

Used by: no other file.

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

Cases: refreshed, albumIndexChanged, album

### LibraryWrite (struct)

Declared: `Backend/State/LibraryState.swift:29`

Used by 4 files: `Backend/Library/FavoritesStore.swift` 5, `Backend/Library/PlaylistStore.swift` 11, `Backend/State/LibraryShelf.swift` 2, `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

### LibraryWriter (struct)

Declared: `Backend/State/LibraryState.swift:35`; extended: `Backend/State/LibraryState.swift:175`

Used by 1 files: `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `let tags: ([String: DatabaseStore.TagOverride?]) -> Void` (Backend/State/LibraryState.swift:36)
- `let downloadTags: (URL, DatabaseStore.TagOverride) -> Void` (Backend/State/LibraryState.swift:37)
- `let merge: ([LocalAlbum], String, String?) -> Void` (Backend/State/LibraryState.swift:38)
- `let favorite: (MediaItem, Bool) -> Void` (Backend/State/LibraryState.swift:39)
- `let remember: ([MediaItem]) -> Void` (Backend/State/LibraryState.swift:40)
- `let moveFavorites: ([String], MediaItem) -> Void` (Backend/State/LibraryState.swift:41)
- `let unmerge: (String) -> Void` (Backend/State/LibraryState.swift:42)
- `let removePlaylistItem: (String, UUID) -> Void` (Backend/State/LibraryState.swift:43)
- `let playlistArtwork: (URL, (MediaItem) -> Bool) -> Void` (Backend/State/LibraryState.swift:44)
- `let renamePlaylist: (UUID, String) -> Void` (Backend/State/LibraryState.swift:45)
- `let deletePlaylist: (UUID) -> Void` (Backend/State/LibraryState.swift:46)
- `let reorderPlaylist: (UUID, [String]) -> Void` (Backend/State/LibraryState.swift:47)
- `let createPlaylist: (UUID, String) -> Void` (Backend/State/LibraryState.swift:48)
- `let addToPlaylist: ([MediaItem], UUID) -> Void` (Backend/State/LibraryState.swift:49)
- `let moveBetweenPlaylists: ([String], UUID, UUID) -> Void` (Backend/State/LibraryState.swift:50)
- `let playlistHistory: (PlaylistHistoryChange) async -> Bool` (Backend/State/LibraryState.swift:51)
- `let restoreRows: ([MediaItem]) -> Void` (Backend/State/LibraryState.swift:52)
- `let deleteRows: (Set<String>) -> Void` (Backend/State/LibraryState.swift:53)
- `let missingSongs: () -> [MediaItem]` (Backend/State/LibraryState.swift:54)
- `let override: (MediaItem) -> DatabaseStore.TagOverride?` (Backend/State/LibraryState.swift:55)
- `let reload: () async -> Void` (Backend/State/LibraryState.swift:56)
- `let files: LibraryFiles` (Backend/State/LibraryState.swift:57)
- `init(tags: ([String: DatabaseStore.TagOverride?]) -> Void, downloadTags: (URL, DatabaseStore.TagOverride) -> Void, merge: ([LocalAlbum], String, String?) -> Void, favorite: (MediaItem, Bool) -> Void, remember: ([MediaItem]) -> Void, unmerge: (String) -> Void, removePlaylistItem: (String, UUID) -> Void, playlistArtwork: (URL, (MediaItem) -> Bool) -> Void, renamePlaylist: (UUID, String) -> Void, deletePlaylist: (UUID) -> Void, reorderPlaylist: (UUID, [String]) -> Void, createPlaylist: (UUID, String) -> Void, addToPlaylist: ([MediaItem], UUID) -> Void, moveBetweenPlaylists: ([String], UUID, UUID) -> Void, playlistHistory: (PlaylistHistoryChange) async -> Bool, restoreRows: ([MediaItem]) -> Void, deleteRows: (Set<String>) -> Void, missingSongs: () -> [MediaItem], override: (MediaItem) -> DatabaseStore.TagOverride?, reload: () async -> Void, moveFavorites: ([String], MediaItem) -> Void, files: LibraryFiles)` (Backend/State/LibraryState.swift:59)
- `static func settled() async` (Backend/State/LibraryState.swift:105)
- `var customMirror: Mirror` (Backend/State/LibraryState.swift:176)

### SavedRead (class)

Declared: `Backend/State/LibraryShelf.swift:4`; extended: `Backend/State/LibraryShelf.swift:14`

Used by 3 files: `Backend/Library/FavoritesStore.swift` 2, `Backend/Library/PlaylistStore.swift` 1, `Debug/LibraryWriteProbes.swift` 1

Uses: LibraryShelf, LibraryWrite, SavedFile, SavedFileFormat

- `init(_ name: String, format: SavedFileFormat<Value>)` (Backend/State/LibraryShelf.swift:7)
- `var value: Value?` (Backend/State/LibraryShelf.swift:11)
- `var customMirror: Mirror` (Backend/State/LibraryShelf.swift:15)

## Extensions here of types from elsewhere

### FavoritesStore (from Backend-Library)

Extended in: `Backend/State/LibraryState.swift:171`

- `static let shared` (Backend/State/LibraryState.swift:172)

### LibraryFields (a system type)

Extended in: `Backend/State/LibraryState.swift:211`

- `nonisolated var customMirror: Mirror` (Backend/State/LibraryState.swift:212)

### PlaylistStore (from Backend-Library)

Extended in: `Backend/State/LibraryState.swift:167`

- `static let shared` (Backend/State/LibraryState.swift:168)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:7`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumIDs (2 types)

- ArtistCustomGroup: `Views/Library/LocalArtistCatalogView.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:232`

### albums (13 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:47`
- LibraryState: `Backend/State/LibraryState.swift:233`, `Backend/State/LibraryStateLists.swift:26`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:20`
- SearchService: `Backend/Search/SearchService.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:400`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:85`
- StatsDay: `Core/Stats/PlayStats.swift:105`

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:331`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:575`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController+Apply.swift:6`

### applyHistory (2 types)

- LibraryState: `Backend/State/LibraryState.swift:327`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:91`

### archive (4 types)

- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:43`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:181`
- LibraryFiles: `Backend/State/LibraryFiles.swift:21`
- LibraryState: `Backend/State/LibraryState.swift:837`

### archived (2 types)

- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:80`
- LibraryFiles: `Backend/State/LibraryFiles.swift:24`

### archivedInfo (2 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:25`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:508`

### artistName (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:70`
- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:6`
- ArtistStats: `Core/Stats/PlayStats.swift:54`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- FileTags: `Core/Library/FileTags.swift:5`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:753`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:59`
- SearchLead: `Core/Search/SearchLead.swift:44`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

### artists (16 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView+Footer.swift:28`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:93`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:98`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:162`
- SocialSample: `Views/Social/SocialSample.swift:221`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:239`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:31`

### audioGone (2 types)

- LibraryState: `Backend/State/LibraryStateShown.swift:25`
- SongCover.Facts: `Core/Artwork/SongCover.swift:44`

### copies (4 types)

- LibraryState: `Backend/State/LibraryState.swift:815`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:88`
- SongShown.State: `Core/SongState/SongState.swift:25`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:24`

### customMirror (5 types)

- LibraryFields: `Backend/State/LibraryState.swift:212`
- LibraryShelf: `Backend/State/LibraryShelf.swift:52`
- LibraryState: `Backend/State/LibraryState.swift:180`
- LibraryWriter: `Backend/State/LibraryState.swift:176`
- SavedRead: `Backend/State/LibraryShelf.swift:15`

### duplicatePairs (2 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:20`
- LibraryState: `Backend/State/LibraryState.swift:832`

### emptyArchive (2 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:28`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:516`

### favorite (2 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:25`
- LibraryWriter: `Backend/State/LibraryState.swift:39`

### favorites (7 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:240`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:549`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:138`
- SongShown.State: `Core/SongState/SongState.swift:23`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:57`

### files (3 types)

- AlbumRemoval: `Backend/State/LibraryState.swift:960`
- FreezeLog.Saved: `Debug/FreezeLog.swift:22`
- LibraryWriter: `Backend/State/LibraryState.swift:57`

### hold (3 types)

- ArtToy: `Core/Album/ArtToy.swift:32`
- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:107`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:23`

### holds (4 types)

- LibraryState: `Backend/State/LibraryState.swift:297`
- NewestAnswer: `Core/Work/Newest.swift:20`
- NewestAnswerByKey: `Core/Work/Newest.swift:48`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:14`

### importFiles (2 types)

- LibraryState: `Backend/State/LibraryState.swift:854`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:402`

### isFavorite (2 types)

- LibraryState: `Backend/State/LibraryState.swift:301`
- SongShown: `Core/SongState/SongState.swift:44`

### isLoaded (4 types)

- HistoryStore: `Backend/History/HistoryStore.swift:33`
- LibraryFiles: `Backend/State/LibraryFiles.swift:11`
- LibraryState: `Backend/State/LibraryState.swift:779`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:32`

### isScanning (3 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:12`
- LibraryState: `Backend/State/LibraryState.swift:784`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:138`

### kept (4 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:49`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:235`
- NetworkLedger: `Core/History/NetworkLedger.swift:20`

### kind (24 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:28`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:24`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- ChatLine: `Core/Models/ChatThreads.swift:28`
- CommentNotice: `Core/Comments/CommentNotice.swift:11`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:19`
- InboxEvent: `Core/Models/InboxGroups.swift:9`
- InboxGroup: `Core/Models/InboxGroups.swift:16`
- InboxNotice: `Core/Models/InboxNotices.swift:40`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:18`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:5`
- LibraryEditUndo: `Core/History/LibraryEditUndo.swift:20`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:68`
- PlayedSource: `Core/Playback/PlayedSource.swift:13`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:84`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### libraryArtist (3 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:5`
- LibraryState: `Backend/State/LibraryStateFiles.swift:4`
- MediaItem: `Backend/Library/MediaLibrary.swift:64`

### listVersion (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:927`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:9`
- LibraryState: `Backend/State/LibraryState.swift:237`

### loaded (4 types)

- FirstScan: `Core/Library/FirstScan.swift:6`
- HistoryStore: `Backend/History/HistoryStore.swift:158`
- LibraryFiles: `Backend/State/LibraryFiles.swift:13`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:48`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:71`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:20`

### merge (4 types)

- CatalogMerge: `Backend/Search/CatalogMerge.swift:9`
- ImportBatch: `Core/Import/ImportBatch.swift:4`
- LibraryWriter: `Backend/State/LibraryState.swift:38`
- ScanProgressList: `Core/Library/ScanProgressList.swift:21`

### missingSongs (2 types)

- LibraryState: `Backend/State/LibraryState.swift:252`
- LibraryWriter: `Backend/State/LibraryState.swift:54`

### nowPlaying (10 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:244`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:58`, `Views/Shared/ExplicitBadge.swift:62`
- FrameVideoSource: `Views/Shared/AnimatedCover.swift:206`
- FrameVideoView: `Views/Shared/AnimatedCover.swift:304`
- GridTile: `Views/Shared/StatsLook.swift:160`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:414`
- LibraryArtistTile: `Views/Library/LibraryHome.swift:474`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:441`
- LibraryState: `Backend/State/LibraryState.swift:323`
- SongShown.State: `Core/SongState/SongState.swift:26`

### override (2 types)

- LibraryState: `Backend/State/LibraryState.swift:285`
- LibraryWriter: `Backend/State/LibraryState.swift:55`

### playlists (10 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:49`
- DeezerProfile: `Core/Import/ImportBatch.swift:54`
- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:134`
- LibraryOperation: `Core/History/HistoryModels.swift:96`
- LibraryState: `Backend/State/LibraryState.swift:244`
- PlaylistBook: `Core/Library/PlaylistBook.swift:10`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:15`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:31`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:71`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:18`

### positions (2 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:37`
- ArtistSongIndex: `Backend/State/LibraryArtistIndex.swift:28`

### queue (12 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:54`
- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:247`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:97`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Work/Work.swift:27`

### queuePosition (3 types)

- LibraryState: `Backend/State/LibraryState.swift:248`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:98`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:6`

### recentAlbums (2 types)

- LibraryState: `Backend/State/LibraryStateLists.swift:13`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:107`

### reload (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:57`
- LibraryWriter: `Backend/State/LibraryState.swift:56`
- SavedFile: `Backend/SavedData/SavedFile.swift:114`

### remember (7 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:39`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:66`
- CreateService: `Backend/Create/CreateService.swift:277`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:128`
- Lantern: `Backend/Support/Lantern+Device.swift:210`
- LibraryWriter: `Backend/State/LibraryState.swift:40`
- WeeklyRecapNotifier: `Backend/Support/WeeklyRecapNotifier.swift:12`

### remove (15 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
- LibraryState: `Backend/State/LibraryStateFiles.swift:17`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:486`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- Shelf: `Backend/Store/Cache.swift:360`
- StoreDisk: `Backend/Store/StoreDisk.swift:56`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### removeEmptiedFolder (3 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:29`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:55`
- LibraryState: `Backend/State/LibraryState.swift:845`

### renamed (3 types)

- LibraryState: `Backend/State/LibraryState.swift:239`
- SongComment: `Views/NowPlaying/SongComments.swift:23`
- VersionComparison: `Backend/History/PlaylistDiff.swift:70`

### replaceAudio (2 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:22`
- LibraryState: `Backend/State/LibraryState.swift:868`

### rescan (2 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:789`

### resolve (5 types)

- AlbumArtistTarget: `Core/Search/CatalogIdentity.swift:111`
- AlbumLookup: `Core/Library/AlbumLookup.swift:4`
- LibraryState: `Backend/State/LibraryState.swift:273`
- LockScreenSlot: `Backend/Artwork/LockScreenSlot.swift:7`
- PlanState: `Core/Support/PlanState.swift:64`

### revert (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:258`, `Backend/SavedData/AppDataRegistry.swift:292`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:6`
- PlaylistMerge: `Backend/History/PlaylistMerge.swift:31`

### sameRecordings (3 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:15`
- LibraryState: `Backend/State/LibraryState.swift:811`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:17`

### search (10 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LibraryFiles: `Backend/State/LibraryFiles.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:890`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:404`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:20`
- SearchProvider: `Backend/Search/SearchProvider.swift:156`
- SearchService: `Backend/Search/SearchService.swift:126`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:14`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:102`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Core/Shared/LRUCache.swift:39`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Work/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:93`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### settled (2 types)

- LibraryWriter: `Backend/State/LibraryState.swift:105`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:171`

### song (25 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- CommentMatchOption: `Core/Comments/CommentMatch.swift:15`
- CommentsService: `Backend/Comments/CommentsService.swift:50`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:281`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:214`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:165`
- SocialChats: `Views/Social/SocialChats.swift:43`
- SocialCover: `Views/Social/SocialSample.swift:307`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:46`
- SocialReaction: `Views/Social/SocialSample.swift:64`
- SocialRecap: `Views/Social/SocialSample.swift:94`
- SocialRecapTrack: `Views/Social/SocialSample.swift:77`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:210`
- SongLoading: `Backend/Playback/StartPlayback.swift:90`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- SpeedingMark: `Core/History/Speeding.swift:9`
- StartPlayback: `Backend/Playback/StartPlayback.swift:17`, `Backend/Playback/StartPlayback.swift:29`

### value (17 types)

- CoverColorsVersion: `Backend/Library/CoverColors.swift:7`
- LRUCache: `Core/Shared/LRUCache.swift:27`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/SavedData/SavedFile.swift:90`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- Shelf: `Backend/Store/Cache.swift:333`, `Backend/Store/Cache.swift:353`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Cache.swift:116`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Cache.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Work/Work.swift:114`

### version (19 types)

- AppAttestRequest: `Core/Support/AppAttestRequest.swift:4`
- CoverColors: `Backend/Library/CoverColors.swift:14`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:289`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- RoadPack: `Core/History/RoadPack.swift:11`
- RoadPacks: `Backend/History/RoadPacks.swift:46`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:10`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### versions (12 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:32`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryFiles.swift:39`
- LibraryFiles: `Backend/State/LibraryFiles.swift:32`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:236`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:66`
- SongComments: `Views/NowPlaying/SongComments.swift:112`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:204`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:204`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryState.swift:16`, `Backend/State/LibraryState.swift:22`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:471`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:115`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:237`
