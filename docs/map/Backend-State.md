# Backend-State

Folder `Backroom/Backend/State`: 8 files, 15 types, 161 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Library (23), Backend-Library (17), Core-Models (6), Backend-Playback (3), Backend-Artwork (2), Backend-Downloads (2), Backend-SavedData (2), Backend-Support (2), Core-Albums (2), Views-Album (2), Backend-Albums (1), Backend-Clean (1), Backend-History (1), Backend-Work (1), Core-Artwork (1), Core-History (1), Core-SongState (1), Debug (1), Views-Trackers (1).

Its types are used from: Backend-Library (13), Debug (10), Views-Library (10), Views-Album (9), Views-NowPlaying (7), Views-Artist (4), Views-Settings (4), App (2), Backend-Create (2), Backend-Downloads (2), Backend-Duplicates (2), Backend-History (2), Backend-Playback (2), Views-QueueTab (2), Backend-Artwork (1), Backend-AudioFiles (1), Backend-Import (1), Backend-Lyrics (1), Backend-Search (1), Views-History (1), Views-MCUIHost (1), Views-Search (1), Views-Stats (1), Views-Trackers (1).

## Files

- `Backend/State/LibraryArtistIndex.swift`: ArtistSongIndex, ArtistSongIndex.Song, LibraryArtistLookup
- `Backend/State/LibraryMirrors.swift`: LibraryMirrors
- `Backend/State/LibraryShelf.swift`: LibraryShelf, LibraryShelf (extension), SavedRead, SavedRead (extension)
- `Backend/State/LibraryState.swift`: AlbumRemoval, FavoritesStore (extension), LibraryChange, LibraryChange (extension), LibraryDuplicatePairs, LibraryFields (extension), LibraryFiles, LibraryMirror, LibraryMirrors (extension), LibraryState, LibraryState (extension), LibraryState.Signal, LibraryWrite, LibraryWriter, LibraryWriter (extension), PlaylistStore (extension)
- `Backend/State/LibraryStateAlbums.swift`: LibraryState (extension)
- `Backend/State/LibraryStateFiles.swift`: LibraryState (extension)
- `Backend/State/LibraryStateLists.swift`: LibraryState (extension)
- `Backend/State/LibraryStateShown.swift`: LibraryState (extension)

## Types

### AlbumRemoval (struct)

Declared: `Backend/State/LibraryState.swift:976`

Used by 2 files: `Backend/State/LibraryStateFiles.swift` 1, `Views/Album/LocalAlbumView.swift` 5

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `let files: [MediaItem]` (Backend/State/LibraryState.swift:977)
- `var archivesFiles: Bool` (Backend/State/LibraryState.swift:978)

### ArtistSongIndex (struct)

Declared: `Backend/State/LibraryArtistIndex.swift:3`

Used by 1 files: `Backend/State/LibraryStateLists.swift` 2

Uses: LibraryArtistLookup, LibraryState, LocalAlbum, MediaItem

- `init(_ songs: [Song])` (Backend/State/LibraryArtistIndex.swift:13)
- `static func positions(of names: [String]) -> [String: [Int]]` (Backend/State/LibraryArtistIndex.swift:28)
- `func songs(by artist: String, primary: String) -> [Int]` (Backend/State/LibraryArtistIndex.swift:40)

### ArtistSongIndex.Song (struct)

Declared: `Backend/State/LibraryArtistIndex.swift:4`

Used by: not traced (another type has the same name).

Uses: LibraryArtistLookup, LibraryState, LocalAlbum, MediaItem

- `let libraryArtist: String` (Backend/State/LibraryArtistIndex.swift:5)
- `let artistName: String` (Backend/State/LibraryArtistIndex.swift:6)
- `let albumArtistName: String?` (Backend/State/LibraryArtistIndex.swift:7)

### LibraryArtistLookup (struct)

Declared: `Backend/State/LibraryArtistIndex.swift:45`

Used by 1 files: `Backend/State/LibraryStateLists.swift` 3

Uses: ArtistSongIndex, LibraryState, LocalAlbum, MediaItem

- `let songs: [MediaItem]` (Backend/State/LibraryArtistIndex.swift:46)
- `let albums: [LocalAlbum]` (Backend/State/LibraryArtistIndex.swift:47)
- `let albumOfSong: [Int]` (Backend/State/LibraryArtistIndex.swift:48)
- `let libraryArtists: [String]` (Backend/State/LibraryArtistIndex.swift:49)
- `let named: [String: [Int]]` (Backend/State/LibraryArtistIndex.swift:50)
- `init(albums: [LocalAlbum], song: (MediaItem) -> MediaItem?)` (Backend/State/LibraryArtistIndex.swift:52)
- `static func make(_ state: LibraryState) -> LibraryArtistLookup` (Backend/State/LibraryArtistIndex.swift:71)
- `func matchIndex() -> ArtistSongIndex` (Backend/State/LibraryArtistIndex.swift:75)
- `func songs(named artist: String) -> [MediaItem]` (Backend/State/LibraryArtistIndex.swift:82)

### LibraryChange (enum)

Declared: `Backend/State/LibraryState.swift:4`; extended: `Backend/State/LibraryState.swift:246`

Used by 2 files: `Backend/State/LibraryMirrors.swift` 1, `Debug/LibraryWriteProbes.swift` 2

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryDuplicatePairs, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

Cases: albums, tags, downloadTagged, merge, unmerge, playlistItemRemoved, playlistRenamed, playlistReordered, playlistDeleted, playlistCreated, playlistItemsAdded, playlistItemsMoved, catalogCover, cover, favorite, favoriteToggled, streamDownloaded, mirrored, remember, addedToLibrary, downloads, albumDeleted, forgetSongs, queue, refreshed, downloadBatchFinished, albumIndexChanged, archiveRestored, archiveDeleted, archiveEmptied

- `var name: String` (Backend/State/LibraryState.swift:247)

### LibraryDuplicatePairs (struct)

Declared: `Backend/State/LibraryState.swift:798`

Used by 1 files: `Backend/Library/LibraryDisk.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `let versions: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/State/LibraryState.swift:799)
- `let unchecked: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/State/LibraryState.swift:800)

### LibraryFiles (struct)

Declared: `Backend/State/LibraryState.swift:772`; extended: `Backend/Library/LibraryDisk.swift:3`, `Backend/Library/LibraryDisk.swift:63`

Used by 1 files: `Backend/History/HistoryStore.swift` 4

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchivePick, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryScanner, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, LocalSearchIndex, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SameRecording, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `static let disk` (Backend/Library/LibraryDisk.swift:4)
- `let isLoaded: () -> Bool` (Backend/State/LibraryState.swift:773)
- `let isScanning: () -> Bool` (Backend/State/LibraryState.swift:774)
- `let loaded: () async -> Void` (Backend/State/LibraryState.swift:775)
- `let rescan: () async -> Void` (Backend/State/LibraryState.swift:776)
- `let sameRecordings: () -> SameRecordings?` (Backend/State/LibraryState.swift:777)
- `let soundVerdicts: () -> Int` (Backend/State/LibraryState.swift:778)
- `let dropFileRows: () -> Void` (Backend/State/LibraryState.swift:779)
- `let duplicatePairs: () async -> LibraryDuplicatePairs` (Backend/State/LibraryState.swift:780)
- `let archive: ([MediaItem]) -> LibraryArchive` (Backend/State/LibraryState.swift:781)
- `let replaceAudio: (URL, URL) throws -> Void` (Backend/State/LibraryState.swift:782)
- `let catalogCover: (URL, (MediaItem) -> Bool) -> Void` (Backend/State/LibraryState.swift:783)
- `let archived: () async -> [ArchivedSong]` (Backend/State/LibraryState.swift:784)
- `let archivedInfo: (URL) async -> MediaItem?` (Backend/State/LibraryState.swift:785)
- `let restoreArchived: ([URL]) -> Void` (Backend/State/LibraryState.swift:786)
- `let deleteArchived: ([URL]) -> Void` (Backend/State/LibraryState.swift:787)
- `let emptyArchive: () -> Void` (Backend/State/LibraryState.swift:788)
- `let removeEmptiedFolder: (EmptiedFolder) -> Void` (Backend/State/LibraryState.swift:789)
- `let importItem: (URL) async throws -> Int` (Backend/State/LibraryState.swift:790)
- `let search: (String) -> [LibraryHit<LocalAlbum>]` (Backend/State/LibraryState.swift:791)
- `let versions: (LocalAlbum) -> [LocalAlbum]` (Backend/State/LibraryState.swift:792)
- `let related: (LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum])` (Backend/State/LibraryState.swift:793)
- `let checkSounds: ([MediaItem]) async -> Bool` (Backend/State/LibraryState.swift:794)
- `let savedID: (MediaItem) -> String?` (Backend/State/LibraryState.swift:795)

### LibraryMirror (struct)

Declared: `Backend/State/LibraryState.swift:37`

Used by 1 files: `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

### LibraryMirrors (enum)

Declared: `Backend/State/LibraryMirrors.swift:5`; extended: `Backend/State/LibraryState.swift:48`

Used by 5 files: `App/BackroomApp.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Library/PlaylistStore.swift` 1, `Backend/Playback/MusicBackend.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, CatalogRegroup.Output, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaybackCoordinator, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `static func start()` (Backend/State/LibraryMirrors.swift:8)
- `static func hold(_ more: [AnyCancellable])` (Backend/State/LibraryMirrors.swift:23)
- `static func watch(_ manager: OfflineDownloadManager)` (Backend/State/LibraryMirrors.swift:27)
- `static func watch(_ player: PlaybackCoordinator)` (Backend/State/LibraryMirrors.swift:31)
- `static func watch(_ store: FavoritesStore)` (Backend/State/LibraryState.swift:49)
- `static func watch(_ store: PlaylistStore)` (Backend/State/LibraryState.swift:55)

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

Declared: `Backend/State/LibraryState.swift:260`; extended: `Backend/State/LibraryState.swift:212`, `Backend/State/LibraryState.swift:803`, `Backend/State/LibraryState.swift:901`, `Backend/State/LibraryState.swift:912`, `Backend/State/LibraryState.swift:940`, `Backend/State/LibraryState.swift:985`, `Backend/State/LibraryStateAlbums.swift:3`, `Backend/State/LibraryStateFiles.swift:3`, `Backend/State/LibraryStateFiles.swift:16`, `Backend/State/LibraryStateLists.swift:3`, `Backend/State/LibraryStateShown.swift:3`, `Views/NowPlaying/QueueListView.swift:530`

Used by 63 files: `App/ContentView.swift` 6, `Backend/Artwork/Covers.swift` 2, `Backend/AudioFiles/SilenceTrimmer.swift` 1, `Backend/Create/CreateService.swift` 3, `Backend/Create/SocialSongFinder.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/Downloads/OwnCopies.swift` 3, `Backend/Duplicates/DuplicateLibrary.swift` 2, `Backend/Duplicates/SongCopies.swift` 1, `Backend/History/HistoryStore.swift` 3, `Backend/Import/LibraryImporter.swift` 2, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/MediaLibrary.swift` 9, `Backend/Library/OfflineDownloadManager.swift` 3, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 2, `Backend/Search/AlbumFactsStore.swift` 2, `Backend/State/LibraryArtistIndex.swift` 1, `Backend/State/LibraryMirrors.swift` 1, `Debug/CornersView.swift` 1, `Debug/LaunchHooks.swift` 6, `Debug/LibraryWriteProbes.swift` 5, `Debug/ScreenLaunch.swift` 2, `Views/Album/AlbumActionMenu.swift` 5, `Views/Album/AlbumDetailView.swift` 6, `Views/Album/AlbumEditPanel.swift` 9, `Views/Album/AlbumMergerView.swift` 5, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Album/LocalAlbumView.swift` 15, `Views/Album/OnlineAlbumView.swift` 7, `Views/Album/TagEditorPopoverView.swift` 6, `Views/Artist/AppleSeeAllViews.swift` 2, `Views/Artist/ArtistPhotoView.swift` 1, `Views/Artist/LocalArtistSections.swift` 3, `Views/Artist/OnlineArtistView.swift` 4, `Views/History/PlaylistHistoryView.swift` 1, `Views/Library/FavoritesView.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryHome.swift` 4, `Views/Library/LibraryListsView.swift` 3, `Views/Library/LibraryPins.swift` 4, `Views/Library/LibraryView.swift` 4, `Views/Library/LocalArtistCatalogView.swift` 3, `Views/Library/OnlinePlaylistView.swift` 2, `Views/Library/PinHistoryView.swift` 1, `Views/Library/PlaylistsView.swift` 6, `Views/MCUIHost/BackroomAccessories.swift` 4, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 2, `Views/NowPlaying/NowPlayingView.swift` 6, `Views/NowPlaying/PlaybackMenuContent.swift` 5, `Views/NowPlaying/TrackDestination.swift` 2, `Views/NowPlaying/TrackInfoPopoverView.swift` 3, `Views/NowPlaying/UpNextList.swift` 3, `Views/QueueTab/QueueFileRows.swift` 2, `Views/QueueTab/QueueTabView.swift` 2, `Views/Search/SearchView.swift` 15, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/DirectoryListingView.swift` 1, `Views/Settings/TrimManagerView.swift` 3, `Views/Stats/RadioView.swift` 2, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: Activity, ActivitySubject, AddToPlaylist, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumPresentation, AlbumRemoval, AlbumSortChoice, AlbumSortKeys, AlbumVersions, ArchiveTitle, ArchivedSong, ArtistCredits, ArtistSongIndex, CleanLibrary, CoverColors, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, Design, Design.Control, Design.Space, Design.TextSize, EmptiedFolder, EmptiedFolderPrompt, FavoriteMove, FavoriteMove.Favorites, FavoriteSymbol, FavoritesStore, LibraryArchive, LibraryArtistLookup, LibraryArtistRow, LibraryChange, LibraryDuplicatePairs, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryWrite, LibraryWriter, ListFadeMask, LocalAlbum, LyricsPane, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, PlayHistory, PlayHistoryEntry, PlaybackClock, PlaybackRules, PlayerDotMenuButton, PlaylistHistoryChange, PlaylistStore, QueueHeaderOverlay, SameRecordings, SongCommentCountButton, SongCommentsPane, SongCover.Shown, SongKey, SongLoading, SongShown, TileLabel, TouchLog, TrailingSwipeMarker.View, UpNextList, UpNextRow, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `nonisolated var customMirror: Mirror` (Backend/State/LibraryState.swift:213)
- `static let shared` (Backend/State/LibraryState.swift:261)
- `var albumIDs: [String]` (Backend/State/LibraryState.swift:263)
- `var albums: [String: LocalAlbum]` (Backend/State/LibraryState.swift:264)
- `var songs: [String: MediaItem]` (Backend/State/LibraryState.swift:265)
- `var kept: [String: MediaItem]` (Backend/State/LibraryState.swift:266)
- `var versions: [String: Int]` (Backend/State/LibraryState.swift:267)
- `var listVersion: Int` (Backend/State/LibraryState.swift:268)
- `var contentVersion: Int` (Backend/State/LibraryState.swift:269)
- `var renamed: [String: String]` (Backend/State/LibraryState.swift:270)
- `var favorites: Set<String>` (Backend/State/LibraryState.swift:271)
- `var favoriteOrder: [String]` (Backend/State/LibraryState.swift:272)
- `var playlistIDs: [String]` (Backend/State/LibraryState.swift:273)
- `var playlistNames: [String: String]` (Backend/State/LibraryState.swift:274)
- `var playlists: [String: [String]]` (Backend/State/LibraryState.swift:275)
- `var downloads: [String: OfflineDownloadManager.JobProgress]` (Backend/State/LibraryState.swift:276)
- `var queue: [String]` (Backend/State/LibraryState.swift:277)
- `var queuePosition: Int` (Backend/State/LibraryState.swift:278)
- `var refreshes: Int` (Backend/State/LibraryState.swift:279)
- `var downloadBatches: Int` (Backend/State/LibraryState.swift:280)
- `var albumIndexes: Int` (Backend/State/LibraryState.swift:281)
- `var missingSongs: [MediaItem]` (Backend/State/LibraryState.swift:282)
- `var mergeRecords: [DatabaseStore.MergeRecord]` (Backend/State/LibraryState.swift:283)
- `init(writer: LibraryWriter)` (Backend/State/LibraryState.swift:297)
- `func resolve(_ albumID: String) -> String` (Backend/State/LibraryState.swift:301)
- `func album(_ id: String) -> LocalAlbum?` (Backend/State/LibraryState.swift:305)
- `func song(_ id: String) -> MediaItem?` (Backend/State/LibraryState.swift:309)
- `func override(for item: MediaItem) -> DatabaseStore.TagOverride?` (Backend/State/LibraryState.swift:313)
- `func version(of albumID: String) -> Int` (Backend/State/LibraryState.swift:317)
- `func holdingAlbum(ofSong songID: String) -> LocalAlbum?` (Backend/State/LibraryState.swift:321)
- `func holds(key: String) -> Bool` (Backend/State/LibraryState.swift:325)
- `func isFavorite(_ songID: String) -> Bool` (Backend/State/LibraryState.swift:329)
- `var favoriteSongs: [MediaItem]` (Backend/State/LibraryState.swift:333)
- `func playlistSongs(_ id: String) -> [MediaItem]` (Backend/State/LibraryState.swift:347)
- `var nowPlaying: MediaItem?` (Backend/State/LibraryState.swift:351)
- `func applyHistory(_ change: PlaylistHistoryChange) async -> Bool` (Backend/State/LibraryState.swift:355)
- `func apply(_ change: LibraryChange, reported: Bool = true)` (Backend/State/LibraryState.swift:359)
- `func watch(_ signal: Signal, _ action: () -> Bool)` (Backend/State/LibraryState.swift:486)
- `var isLoaded: Bool` (Backend/State/LibraryState.swift:804)
- `var isScanning: Bool` (Backend/State/LibraryState.swift:809)
- `func rescan() async` (Backend/State/LibraryState.swift:814)
- `func reloadLibrary() async` (Backend/State/LibraryState.swift:818)
- `func songsOnceLoaded() async -> [MediaItem]` (Backend/State/LibraryState.swift:823)
- `func sameRecordings() -> [[String]]` (Backend/State/LibraryState.swift:828)
- `func copies(of songs: [MediaItem]) -> [String: [VersionDuplicates.Copy]]` (Backend/State/LibraryState.swift:832)
- `func duplicatePairs() async -> LibraryDuplicatePairs` (Backend/State/LibraryState.swift:849)
- `func archive(_ songs: [MediaItem]) -> LibraryArchive` (Backend/State/LibraryState.swift:854)
- `func removeEmptiedFolder(_ folder: EmptiedFolder)` (Backend/State/LibraryState.swift:862)
- `func archivedFiles() async -> [ArchivedSong]` (Backend/State/LibraryState.swift:866)
- `func importFiles(_ urls: [URL]) async -> LibraryImport` (Backend/State/LibraryState.swift:871)
- `func replaceAudio(of song: MediaItem, with file: URL) throws` (Backend/State/LibraryState.swift:885)
- `func albumsOnceLoaded() async -> [LocalAlbum]` (Backend/State/LibraryState.swift:902)
- `func search(_ text: String) -> [LibraryHit<LocalAlbum>]` (Backend/State/LibraryState.swift:907)
- `func albumVersions(of album: LocalAlbum) -> [LocalAlbum]` (Backend/State/LibraryState.swift:913)
- `func relatedAlbums(of album: LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum])` (Backend/State/LibraryState.swift:917)
- `func listenForSameRecordings(of songs: [MediaItem]) async` (Backend/State/LibraryState.swift:921)
- `func libraryAlbum(holding songs: [MediaItem]) -> (inLibrary: Bool, album: LocalAlbum?)` (Backend/State/LibraryState.swift:927)
- `func songs(sortedBy sort: LibrarySongSort) -> [MediaItem]` (Backend/State/LibraryState.swift:943)
- `func archivedSong(_ file: ArchivedSong) async -> MediaItem?` (Backend/State/LibraryState.swift:951)
- `nonisolated static func removal(of album: LocalAlbum) -> AlbumRemoval` (Backend/State/LibraryState.swift:986)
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
- `var queueSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:531)
- `var upNextSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:535)
- `var hasUpNext: Bool` (Views/NowPlaying/QueueListView.swift:540)
- `var barSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:544)

### LibraryState.Signal (enum)

Declared: `Backend/State/LibraryState.swift:484`

Used by: no other file.

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

Cases: refreshed, albumIndexChanged, album

### LibraryWrite (struct)

Declared: `Backend/State/LibraryState.swift:62`

Used by 4 files: `Backend/Library/FavoritesStore.swift` 5, `Backend/Library/PlaylistStore.swift` 11, `Backend/State/LibraryShelf.swift` 2, `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

### LibraryWriter (struct)

Declared: `Backend/State/LibraryState.swift:68`; extended: `Backend/State/LibraryState.swift:208`

Used by 1 files: `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SameRecordings, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `let tags: ([String: DatabaseStore.TagOverride?]) -> Void` (Backend/State/LibraryState.swift:69)
- `let downloadTags: (URL, DatabaseStore.TagOverride) -> Void` (Backend/State/LibraryState.swift:70)
- `let merge: ([LocalAlbum], String, String?) -> Void` (Backend/State/LibraryState.swift:71)
- `let favorite: (MediaItem, Bool) -> Void` (Backend/State/LibraryState.swift:72)
- `let remember: ([MediaItem]) -> Void` (Backend/State/LibraryState.swift:73)
- `let moveFavorites: ([String], MediaItem) -> Void` (Backend/State/LibraryState.swift:74)
- `let unmerge: (String) -> Void` (Backend/State/LibraryState.swift:75)
- `let removePlaylistItem: (String, UUID) -> Void` (Backend/State/LibraryState.swift:76)
- `let playlistArtwork: (URL, (MediaItem) -> Bool) -> Void` (Backend/State/LibraryState.swift:77)
- `let renamePlaylist: (UUID, String) -> Void` (Backend/State/LibraryState.swift:78)
- `let deletePlaylist: (UUID) -> Void` (Backend/State/LibraryState.swift:79)
- `let reorderPlaylist: (UUID, [String]) -> Void` (Backend/State/LibraryState.swift:80)
- `let createPlaylist: (UUID, String) -> Void` (Backend/State/LibraryState.swift:81)
- `let addToPlaylist: ([MediaItem], UUID) -> Void` (Backend/State/LibraryState.swift:82)
- `let moveBetweenPlaylists: ([String], UUID, UUID) -> Void` (Backend/State/LibraryState.swift:83)
- `let playlistHistory: (PlaylistHistoryChange) async -> Bool` (Backend/State/LibraryState.swift:84)
- `let restoreRows: ([MediaItem]) -> Void` (Backend/State/LibraryState.swift:85)
- `let deleteRows: (Set<String>) -> Void` (Backend/State/LibraryState.swift:86)
- `let missingSongs: () -> [MediaItem]` (Backend/State/LibraryState.swift:87)
- `let override: (MediaItem) -> DatabaseStore.TagOverride?` (Backend/State/LibraryState.swift:88)
- `let reload: () async -> Void` (Backend/State/LibraryState.swift:89)
- `let files: LibraryFiles` (Backend/State/LibraryState.swift:90)
- `init(tags: ([String: DatabaseStore.TagOverride?]) -> Void, downloadTags: (URL, DatabaseStore.TagOverride) -> Void, merge: ([LocalAlbum], String, String?) -> Void, favorite: (MediaItem, Bool) -> Void, remember: ([MediaItem]) -> Void, unmerge: (String) -> Void, removePlaylistItem: (String, UUID) -> Void, playlistArtwork: (URL, (MediaItem) -> Bool) -> Void, renamePlaylist: (UUID, String) -> Void, deletePlaylist: (UUID) -> Void, reorderPlaylist: (UUID, [String]) -> Void, createPlaylist: (UUID, String) -> Void, addToPlaylist: ([MediaItem], UUID) -> Void, moveBetweenPlaylists: ([String], UUID, UUID) -> Void, playlistHistory: (PlaylistHistoryChange) async -> Bool, restoreRows: ([MediaItem]) -> Void, deleteRows: (Set<String>) -> Void, missingSongs: () -> [MediaItem], override: (MediaItem) -> DatabaseStore.TagOverride?, reload: () async -> Void, moveFavorites: ([String], MediaItem) -> Void, files: LibraryFiles)` (Backend/State/LibraryState.swift:92)
- `static func settled() async` (Backend/State/LibraryState.swift:138)
- `var customMirror: Mirror` (Backend/State/LibraryState.swift:209)

### SavedRead (class)

Declared: `Backend/State/LibraryShelf.swift:4`; extended: `Backend/State/LibraryShelf.swift:14`

Used by 3 files: `Backend/Library/FavoritesStore.swift` 2, `Backend/Library/PlaylistStore.swift` 1, `Debug/LibraryWriteProbes.swift` 1

Uses: LibraryShelf, LibraryWrite, SavedFile, SavedFileFormat

- `init(_ name: String, format: SavedFileFormat<Value>)` (Backend/State/LibraryShelf.swift:7)
- `var value: Value?` (Backend/State/LibraryShelf.swift:11)
- `var customMirror: Mirror` (Backend/State/LibraryShelf.swift:15)

## Extensions here of types from elsewhere

### FavoritesStore (from Backend-Library)

Extended in: `Backend/State/LibraryState.swift:204`

- `static let shared` (Backend/State/LibraryState.swift:205)

### LibraryFields (a system type)

Extended in: `Backend/State/LibraryState.swift:242`

- `nonisolated var customMirror: Mirror` (Backend/State/LibraryState.swift:243)

### PlaylistStore (from Backend-Library)

Extended in: `Backend/State/LibraryState.swift:200`

- `static let shared` (Backend/State/LibraryState.swift:201)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### album (25 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:712`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:248`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:280`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:410`
- LibraryState: `Backend/State/LibraryState.swift:305`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:216`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:253`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:35`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:259`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:314`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:239`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:274`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:318`
- ShareText: `Core/Shared/ShareText.swift:6`
- SongShown: `Core/SongState/SongState.swift:34`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:7`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumIDs (2 types)

- ArtistCustomGroup: `Views/Library/LocalArtistCatalogView.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:263`

### albums (12 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:106`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:47`
- LibraryState: `Backend/State/LibraryState.swift:264`, `Backend/State/LibraryStateLists.swift:26`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- SearchService: `Backend/Search/SearchService.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:400`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:85`
- StatsDay: `Core/Stats/PlayStats.swift:105`

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:359`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:575`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:309`

### applyHistory (2 types)

- LibraryState: `Backend/State/LibraryState.swift:355`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:91`

### archive (4 types)

- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:43`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:176`
- LibraryFiles: `Backend/State/LibraryState.swift:781`
- LibraryState: `Backend/State/LibraryState.swift:854`

### archived (2 types)

- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:80`
- LibraryFiles: `Backend/State/LibraryState.swift:784`

### archivedInfo (2 types)

- LibraryFiles: `Backend/State/LibraryState.swift:785`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:506`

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

### artists (14 types)

- Album: `Backend/Models/Models.swift:79`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView.swift:1724`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:71`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:79`
- SocialSample: `Views/Social/SocialSample.swift:198`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`

### audioGone (2 types)

- LibraryState: `Backend/State/LibraryStateShown.swift:25`
- SongCover.Facts: `Core/Artwork/SongCover.swift:44`

### copies (4 types)

- LibraryState: `Backend/State/LibraryState.swift:832`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:86`
- SongShown.State: `Core/SongState/SongState.swift:25`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:24`

### customMirror (5 types)

- LibraryFields: `Backend/State/LibraryState.swift:243`
- LibraryShelf: `Backend/State/LibraryShelf.swift:52`
- LibraryState: `Backend/State/LibraryState.swift:213`
- LibraryWriter: `Backend/State/LibraryState.swift:209`
- SavedRead: `Backend/State/LibraryShelf.swift:15`

### duplicatePairs (2 types)

- LibraryFiles: `Backend/State/LibraryState.swift:780`
- LibraryState: `Backend/State/LibraryState.swift:849`

### emptyArchive (2 types)

- LibraryFiles: `Backend/State/LibraryState.swift:788`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:514`

### favorite (2 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:25`
- LibraryWriter: `Backend/State/LibraryState.swift:72`

### favorites (6 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:271`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:540`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:115`
- SongShown.State: `Core/SongState/SongState.swift:23`

### files (3 types)

- AlbumRemoval: `Backend/State/LibraryState.swift:977`
- FreezeLog.Saved: `Debug/FreezeLog.swift:22`
- LibraryWriter: `Backend/State/LibraryState.swift:90`

### holds (3 types)

- LibraryState: `Backend/State/LibraryState.swift:325`
- NewestAnswer: `Core/Work/Newest.swift:20`
- NewestAnswerByKey: `Core/Work/Newest.swift:48`

### importFiles (2 types)

- LibraryState: `Backend/State/LibraryState.swift:871`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:402`

### isFavorite (2 types)

- LibraryState: `Backend/State/LibraryState.swift:329`
- SongShown: `Core/SongState/SongState.swift:44`

### isLoaded (4 types)

- HistoryStore: `Backend/History/HistoryStore.swift:33`
- LibraryFiles: `Backend/State/LibraryState.swift:773`
- LibraryState: `Backend/State/LibraryState.swift:804`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:32`

### isScanning (3 types)

- LibraryFiles: `Backend/State/LibraryState.swift:774`
- LibraryState: `Backend/State/LibraryState.swift:809`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:138`

### kept (3 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:49`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:266`

### libraryArtist (3 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:5`
- LibraryState: `Backend/State/LibraryStateFiles.swift:4`
- MediaItem: `Backend/Library/MediaLibrary.swift:64`

### listVersion (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:819`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:9`
- LibraryState: `Backend/State/LibraryState.swift:268`

### loaded (4 types)

- FirstScan: `Core/Library/FirstScan.swift:6`
- HistoryStore: `Backend/History/HistoryStore.swift:158`
- LibraryFiles: `Backend/State/LibraryState.swift:775`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:47`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:71`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:26`

### merge (3 types)

- CatalogMerge: `Backend/Search/CatalogMerge.swift:9`
- LibraryWriter: `Backend/State/LibraryState.swift:71`
- ScanProgressList: `Core/Library/ScanProgressList.swift:21`

### missingSongs (2 types)

- LibraryState: `Backend/State/LibraryState.swift:282`
- LibraryWriter: `Backend/State/LibraryState.swift:87`

### nowPlaying (10 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:242`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:58`, `Views/Shared/ExplicitBadge.swift:62`
- FrameVideoSource: `Views/Shared/AnimatedCover.swift:206`
- FrameVideoView: `Views/Shared/AnimatedCover.swift:304`
- GridTile: `Views/Shared/StatsLook.swift:158`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:414`
- LibraryArtistTile: `Views/Library/LibraryHome.swift:474`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:441`
- LibraryState: `Backend/State/LibraryState.swift:351`
- SongShown.State: `Core/SongState/SongState.swift:26`

### override (2 types)

- LibraryState: `Backend/State/LibraryState.swift:313`
- LibraryWriter: `Backend/State/LibraryState.swift:88`

### playlists (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:134`
- LibraryOperation: `Core/History/HistoryModels.swift:96`
- LibraryState: `Backend/State/LibraryState.swift:275`
- PlaylistBook: `Core/Library/PlaylistBook.swift:10`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:15`

### positions (2 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:37`
- ArtistSongIndex: `Backend/State/LibraryArtistIndex.swift:28`

### queue (11 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:277`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:96`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Work/Work.swift:27`

### queuePosition (3 types)

- LibraryState: `Backend/State/LibraryState.swift:278`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:97`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:6`

### recentAlbums (2 types)

- LibraryState: `Backend/State/LibraryStateLists.swift:13`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:107`

### reload (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:57`
- LibraryWriter: `Backend/State/LibraryState.swift:89`
- SavedFile: `Backend/SavedData/SavedFile.swift:114`

### remember (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:39`
- CreateService: `Backend/Create/CreateService.swift:266`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:128`
- Lantern: `Backend/Support/Lantern+Device.swift:177`
- LibraryWriter: `Backend/State/LibraryState.swift:73`

### remove (15 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
- LibraryState: `Backend/State/LibraryStateFiles.swift:17`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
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

- LibraryFiles: `Backend/State/LibraryState.swift:789`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:55`
- LibraryState: `Backend/State/LibraryState.swift:862`

### renamed (2 types)

- LibraryState: `Backend/State/LibraryState.swift:270`
- VersionComparison: `Backend/History/PlaylistDiff.swift:70`

### replaceAudio (2 types)

- LibraryFiles: `Backend/State/LibraryState.swift:782`
- LibraryState: `Backend/State/LibraryState.swift:885`

### rescan (2 types)

- LibraryFiles: `Backend/State/LibraryState.swift:776`
- LibraryState: `Backend/State/LibraryState.swift:814`

### resolve (4 types)

- AlbumArtistTarget: `Core/Search/CatalogIdentity.swift:111`
- AlbumLookup: `Core/Library/AlbumLookup.swift:4`
- LibraryState: `Backend/State/LibraryState.swift:301`
- LockScreenSlot: `Backend/Artwork/LockScreenSlot.swift:7`

### sameRecordings (3 types)

- LibraryFiles: `Backend/State/LibraryState.swift:777`
- LibraryState: `Backend/State/LibraryState.swift:828`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:17`

### search (8 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LibraryFiles: `Backend/State/LibraryState.swift:791`
- LibraryState: `Backend/State/LibraryState.swift:907`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:310`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SearchProvider: `Backend/Search/SearchProvider.swift:156`
- SearchService: `Backend/Search/SearchService.swift:126`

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
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### settled (2 types)

- LibraryWriter: `Backend/State/LibraryState.swift:138`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:171`

### shown (25 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:73`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:361`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- Covers: `Backend/Artwork/Covers.swift:22`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HistoryPreview: `Core/History/HistoryPreview.swift:4`
- HomeChrome: `Core/Library/HomePage.swift:88`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- HomeScroll: `Core/Library/HomePage.swift:79`
- ImageOrigin: `Backend/Artwork/ImageStore.swift:71`
- LibrarySongRow: `Views/Library/LibraryHome.swift:484`
- LibraryState: `Backend/State/LibraryStateShown.swift:4`, `Backend/State/LibraryStateShown.swift:8`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:244`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- SongRow: `Views/Album/AlbumSongRow.swift:10`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:19`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### song (21 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:309`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:243`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:142`
- SocialCover: `Views/Social/SocialSample.swift:283`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:27`
- SocialReaction: `Views/Social/SocialSample.swift:45`
- SocialRecap: `Views/Social/SocialSample.swift:75`
- SocialRecapTrack: `Views/Social/SocialSample.swift:58`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:186`
- SongLoading: `Backend/Playback/StartPlayback.swift:68`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- StartPlayback: `Backend/Playback/StartPlayback.swift:14`, `Backend/Playback/StartPlayback.swift:19`

### songs (23 types)

- Album: `Backend/Models/Models.swift:81`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:50`
- AlbumSection: `Backend/Models/Models.swift:134`
- ArchivePick: `Core/Library/ArchivePick.swift:4`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Backend/State/LibraryArtistIndex.swift:40`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:74`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:99`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:30`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:46`, `Backend/State/LibraryArtistIndex.swift:82`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:265`, `Backend/State/LibraryState.swift:943`, `Backend/State/LibraryStateLists.swift:50`, `Backend/State/LibraryStateLists.swift:54`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:399`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:153`
- StatsDay: `Core/Stats/PlayStats.swift:106`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:16`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:221`
- Lantern: `Backend/Support/Lantern+Device.swift:59`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:40`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:8`
- LyricWord: `Core/Models/MusicModels.swift:156`
- NetworkPath: `Backend/Playback/NetworkPath.swift:51`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:6`
- PlaySession: `Core/History/PlaySessions.swift:7`
- ScreenLaunch: `Debug/ScreenLaunch.swift:54`
- ScreenPictures: `Debug/ScreenPictures.swift:23`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:9`
- SocialListening: `Views/Social/SocialProfile.swift:308`
- StatsDay: `Core/Stats/PlayStats.swift:101`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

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

### version (15 types)

- CoverColors: `Backend/Library/CoverColors.swift:14`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:317`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:369`
- StorePolicy: `Backend/Store/Cache.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### versions (11 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryState.swift:799`
- LibraryFiles: `Backend/State/LibraryState.swift:792`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:267`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:66`
- SongComments: `Views/NowPlaying/SongComments.swift:77`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:252`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:203`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryMirrors.swift:31`, `Backend/State/LibraryState.swift:49`, `Backend/State/LibraryState.swift:55`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:486`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:99`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:235`
