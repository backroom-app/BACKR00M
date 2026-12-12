# Backend-State

Folder `Backroom/Backend/State`: 3 files, 9 types, 73 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Library (9), Backend-Support (3), Backend-Store (2), Core-Library (2), Backend-Playback (1), Core-Artwork (1), Core-History (1), Core-Models (1), Debug (1), Views-Trackers (1).

Its types are used from: Backend-Library (12), Views-Library (10), Views-Album (9), Debug (7), Views-NowPlaying (5), Backend-Playback (3), Views-Artist (3), App (2), Views-QueueTab (2), Views-Settings (2), Backend-Create (1), Backend-Downloads (1), Backend-History (1), Backend-Import (1), Backend-Search (1), Views-History (1), Views-MCUIHost (1), Views-Search (1), Views-Stats (1).

## Files

- `Backend/State/LibraryMirrors.swift`: LibraryMirrors
- `Backend/State/LibraryShelf.swift`: LibraryShelf, LibraryShelf (extension), SavedRead, SavedRead (extension)
- `Backend/State/LibraryState.swift`: FavoritesStore (extension), LibraryChange, LibraryChange (extension), LibraryFields (extension), LibraryMirror, LibraryMirrors (extension), LibraryState, LibraryState (extension), LibraryState.Signal, LibraryWrite, LibraryWriter, LibraryWriter (extension), PlaylistStore (extension)

## Types

### LibraryChange (enum)

Declared: `Backend/State/LibraryState.swift:4`; extended: `Backend/State/LibraryState.swift:211`

Used by 2 files: `Backend/State/LibraryMirrors.swift` 1, `Debug/LibraryWriteProbes.swift` 2

Uses: Activity, ActivitySubject, AlbumOrder, DatabaseStore, DatabaseStore.TagOverride, FavoritesStore, LibraryMirror, LibraryMirrors, LibraryShelf, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SongCover.Shown, TouchLog, UserPlaylist, Work

Cases: albums, tags, downloadTagged, merge, unmerge, playlistItemRemoved, playlistRenamed, playlistReordered, playlistDeleted, playlistCreated, playlistItemsAdded, playlistItemsMoved, playlistArtwork, cover, favorite, favoriteToggled, mirrored, remember, downloads, queue, refreshed, downloadBatchFinished, albumIndexChanged

- `var name: String` (Backend/State/LibraryState.swift:212)

### LibraryMirror (struct)

Declared: `Backend/State/LibraryState.swift:30`

Used by 1 files: `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, ActivitySubject, AlbumOrder, DatabaseStore, DatabaseStore.TagOverride, FavoritesStore, LibraryChange, LibraryMirrors, LibraryShelf, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SongCover.Shown, TouchLog, UserPlaylist, Work

### LibraryMirrors (enum)

Declared: `Backend/State/LibraryMirrors.swift:5`; extended: `Backend/State/LibraryState.swift:41`

Used by 5 files: `App/BackroomApp.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Library/PlaylistStore.swift` 1, `Backend/Playback/MusicBackend.swift` 1

Uses: Activity, ActivitySubject, AlbumOrder, CatalogRegroup.Output, DatabaseStore, DatabaseStore.TagOverride, FavoritesStore, LibraryChange, LibraryMirror, LibraryShelf, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaybackCoordinator, PlaylistHistoryChange, PlaylistStore, SongCover.Shown, TouchLog, UserPlaylist, Work

- `static func start()` (Backend/State/LibraryMirrors.swift:8)
- `static func hold(_ more: [AnyCancellable])` (Backend/State/LibraryMirrors.swift:23)
- `static func watch(_ manager: OfflineDownloadManager)` (Backend/State/LibraryMirrors.swift:27)
- `static func watch(_ player: PlaybackCoordinator)` (Backend/State/LibraryMirrors.swift:31)
- `static func watch(_ store: FavoritesStore)` (Backend/State/LibraryState.swift:42)
- `static func watch(_ store: PlaylistStore)` (Backend/State/LibraryState.swift:48)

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

Declared: `Backend/State/LibraryState.swift:225`; extended: `Backend/State/LibraryState.swift:179`, `Views/NowPlaying/QueueListView.swift:531`

Used by 44 files: `App/ContentView.swift` 6, `Backend/Create/CreateService.swift` 2, `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/History/HistoryStore.swift` 3, `Backend/Import/LibraryImporter.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/MediaLibrary.swift` 7, `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Backend/Search/AlbumFactsStore.swift` 1, `Backend/State/LibraryMirrors.swift` 1, `Debug/LibraryWriteProbes.swift` 5, `Views/Album/AlbumDetailView.swift` 2, `Views/Album/AlbumEditPanel.swift` 8, `Views/Album/AlbumMergerView.swift` 3, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 3, `Views/Album/TagEditorPopoverView.swift` 3, `Views/Artist/ArtistPhotoView.swift` 1, `Views/Artist/LocalArtistSections.swift` 4, `Views/Artist/OnlineArtistView.swift` 2, `Views/History/PlaylistHistoryView.swift` 1, `Views/Library/FavoritesView.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryHome.swift` 4, `Views/Library/LibraryListsView.swift` 10, `Views/Library/LibraryPins.swift` 3, `Views/Library/LibraryView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PinHistoryView.swift` 1, `Views/Library/PlaylistsView.swift` 6, `Views/MCUIHost/BackroomAccessories.swift` 2, `Views/NowPlaying/NowPlayingView.swift` 5, `Views/NowPlaying/PlaybackMenuContent.swift` 3, `Views/NowPlaying/TrackInfoPopoverView.swift` 1, `Views/NowPlaying/UpNextList.swift` 3, `Views/QueueTab/QueueFileRows.swift` 1, `Views/QueueTab/QueueTabView.swift` 2, `Views/Search/SearchView.swift` 3, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/TrimManagerView.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: Activity, ActivitySubject, AddToPlaylist, AlbumOrder, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Control, Design.NowPlaying, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesStore, LibraryChange, LibraryMirror, LibraryMirrors, LibraryShelf, LibraryWrite, LibraryWriter, ListFadeMask, LocalAlbum, LyricsPane, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, PlayHistoryEntry, PlaybackClock, PlaybackRules, PlayerDotMenuButton, PlaylistHistoryChange, PlaylistStore, QueueHeaderOverlay, SocialFriends.State, SongCommentCountButton, SongCommentsPane, SongCover.Shown, TileLabel, TouchLog, TrailingSwipeMarker.View, UpNextList, UpNextRow, UserPlaylist, Work

- `nonisolated var customMirror: Mirror` (Backend/State/LibraryState.swift:180)
- `static let shared` (Backend/State/LibraryState.swift:226)
- `var albumIDs: [String]` (Backend/State/LibraryState.swift:228)
- `var albums: [String: LocalAlbum]` (Backend/State/LibraryState.swift:229)
- `var songs: [String: MediaItem]` (Backend/State/LibraryState.swift:230)
- `var kept: [String: MediaItem]` (Backend/State/LibraryState.swift:231)
- `var versions: [String: Int]` (Backend/State/LibraryState.swift:232)
- `var listVersion: Int` (Backend/State/LibraryState.swift:233)
- `var contentVersion: Int` (Backend/State/LibraryState.swift:234)
- `var renamed: [String: String]` (Backend/State/LibraryState.swift:235)
- `var favorites: Set<String>` (Backend/State/LibraryState.swift:236)
- `var favoriteOrder: [String]` (Backend/State/LibraryState.swift:237)
- `var playlistIDs: [String]` (Backend/State/LibraryState.swift:238)
- `var playlistNames: [String: String]` (Backend/State/LibraryState.swift:239)
- `var playlists: [String: [String]]` (Backend/State/LibraryState.swift:240)
- `var downloads: [String: OfflineDownloadManager.JobProgress]` (Backend/State/LibraryState.swift:241)
- `var queue: [String]` (Backend/State/LibraryState.swift:242)
- `var queuePosition: Int` (Backend/State/LibraryState.swift:243)
- `var refreshes: Int` (Backend/State/LibraryState.swift:244)
- `var downloadBatches: Int` (Backend/State/LibraryState.swift:245)
- `var albumIndexes: Int` (Backend/State/LibraryState.swift:246)
- `init(writer: LibraryWriter)` (Backend/State/LibraryState.swift:257)
- `func resolve(_ albumID: String) -> String` (Backend/State/LibraryState.swift:261)
- `func album(_ id: String) -> LocalAlbum?` (Backend/State/LibraryState.swift:270)
- `func song(_ id: String) -> MediaItem?` (Backend/State/LibraryState.swift:274)
- `func version(of albumID: String) -> Int` (Backend/State/LibraryState.swift:278)
- `func isFavorite(_ songID: String) -> Bool` (Backend/State/LibraryState.swift:282)
- `var favoriteSongs: [MediaItem]` (Backend/State/LibraryState.swift:286)
- `func playlistSongs(_ id: String) -> [MediaItem]` (Backend/State/LibraryState.swift:300)
- `var nowPlaying: MediaItem?` (Backend/State/LibraryState.swift:304)
- `func applyHistory(_ change: PlaylistHistoryChange) async -> Bool` (Backend/State/LibraryState.swift:308)
- `func apply(_ change: LibraryChange, reported: Bool = true)` (Backend/State/LibraryState.swift:312)
- `func watch(_ signal: Signal, _ action: () -> Bool)` (Backend/State/LibraryState.swift:412)
- `var queueSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:532)
- `var upNextSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:536)
- `var hasUpNext: Bool` (Views/NowPlaying/QueueListView.swift:541)
- `var barSongs: [MediaItem]` (Views/NowPlaying/QueueListView.swift:545)

### LibraryState.Signal (enum)

Declared: `Backend/State/LibraryState.swift:410`

Used by: no other file.

Uses: Activity, ActivitySubject, AlbumOrder, DatabaseStore, DatabaseStore.TagOverride, FavoritesStore, LibraryChange, LibraryMirror, LibraryMirrors, LibraryShelf, LibraryWrite, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SongCover.Shown, TouchLog, UserPlaylist, Work

Cases: refreshed, albumIndexChanged

### LibraryWrite (struct)

Declared: `Backend/State/LibraryState.swift:55`

Used by 4 files: `Backend/Library/FavoritesStore.swift` 3, `Backend/Library/PlaylistStore.swift` 11, `Backend/State/LibraryShelf.swift` 2, `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, ActivitySubject, AlbumOrder, DatabaseStore, DatabaseStore.TagOverride, FavoritesStore, LibraryChange, LibraryMirror, LibraryMirrors, LibraryShelf, LibraryState, LibraryState.Signal, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SongCover.Shown, TouchLog, UserPlaylist, Work

### LibraryWriter (struct)

Declared: `Backend/State/LibraryState.swift:61`; extended: `Backend/State/LibraryState.swift:175`

Used by 5 files: `Debug/LibraryWriteProbes.swift` 1, `Views/Album/AlbumEditPanel.swift` 2, `Views/Album/AlbumMergerView.swift` 3, `Views/Album/TagEditorPopoverView.swift` 2, `Views/NowPlaying/TrackInfoPopoverView.swift` 1

Uses: Activity, ActivitySubject, AlbumOrder, DatabaseStore, DatabaseStore.TagOverride, FavoritesStore, LibraryChange, LibraryMirror, LibraryMirrors, LibraryShelf, LibraryState, LibraryState.Signal, LibraryWrite, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SongCover.Shown, TouchLog, UserPlaylist, Work

- `let tags: ([(MediaItem, DatabaseStore.TagOverride?)]) -> Void` (Backend/State/LibraryState.swift:62)
- `let downloadTags: (URL, DatabaseStore.TagOverride) -> Void` (Backend/State/LibraryState.swift:63)
- `let merge: ([LocalAlbum], String, String?) -> Void` (Backend/State/LibraryState.swift:64)
- `let favorite: (MediaItem, Bool) -> Void` (Backend/State/LibraryState.swift:65)
- `let remember: ([MediaItem]) -> Void` (Backend/State/LibraryState.swift:66)
- `let unmerge: (String) -> Void` (Backend/State/LibraryState.swift:67)
- `let removePlaylistItem: (String, UUID) -> Void` (Backend/State/LibraryState.swift:68)
- `let playlistArtwork: (URL, (MediaItem) -> Bool) -> Void` (Backend/State/LibraryState.swift:69)
- `let renamePlaylist: (UUID, String) -> Void` (Backend/State/LibraryState.swift:70)
- `let deletePlaylist: (UUID) -> Void` (Backend/State/LibraryState.swift:71)
- `let reorderPlaylist: (UUID, [String]) -> Void` (Backend/State/LibraryState.swift:72)
- `let createPlaylist: (UUID, String) -> Void` (Backend/State/LibraryState.swift:73)
- `let addToPlaylist: ([MediaItem], UUID) -> Void` (Backend/State/LibraryState.swift:74)
- `let moveBetweenPlaylists: ([String], UUID, UUID) -> Void` (Backend/State/LibraryState.swift:75)
- `let playlistHistory: (PlaylistHistoryChange) async -> Bool` (Backend/State/LibraryState.swift:76)
- `let override: (MediaItem) -> DatabaseStore.TagOverride?` (Backend/State/LibraryState.swift:77)
- `init(tags: ([(MediaItem, DatabaseStore.TagOverride?)]) -> Void, downloadTags: (URL, DatabaseStore.TagOverride) -> Void, merge: ([LocalAlbum], String, String?) -> Void, favorite: (MediaItem, Bool) -> Void, remember: ([MediaItem]) -> Void, unmerge: (String) -> Void, removePlaylistItem: (String, UUID) -> Void, playlistArtwork: (URL, (MediaItem) -> Bool) -> Void, renamePlaylist: (UUID, String) -> Void, deletePlaylist: (UUID) -> Void, reorderPlaylist: (UUID, [String]) -> Void, createPlaylist: (UUID, String) -> Void, addToPlaylist: ([MediaItem], UUID) -> Void, moveBetweenPlaylists: ([String], UUID, UUID) -> Void, playlistHistory: (PlaylistHistoryChange) async -> Bool, override: (MediaItem) -> DatabaseStore.TagOverride? = { _ in nil })` (Backend/State/LibraryState.swift:79)
- `static func settled() async` (Backend/State/LibraryState.swift:113)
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

Extended in: `Backend/State/LibraryState.swift:207`

- `nonisolated var customMirror: Mirror` (Backend/State/LibraryState.swift:208)

### PlaylistStore (from Backend-Library)

Extended in: `Backend/State/LibraryState.swift:167`

- `static let shared` (Backend/State/LibraryState.swift:168)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### album (24 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:704`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:380`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:412`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:407`
- LibraryState: `Backend/State/LibraryState.swift:270`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:218`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:348`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:243`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:761`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:409`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:276`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:282`
- ShareText: `Core/Shared/ShareText.swift:6`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### albumIDs (2 types)

- ArtistCustomGroup: `Views/Library/LocalArtistCatalogView.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:228`

### albums (12 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:130`
- LibraryState: `Backend/State/LibraryState.swift:229`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- SearchService: `Backend/Search/SearchService.swift:24`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:345`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:84`
- StatsDay: `Views/Stats/StatsGraph.swift:15`

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:312`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:577`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:309`

### applyHistory (2 types)

- LibraryState: `Backend/State/LibraryState.swift:308`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:91`

### customMirror (5 types)

- LibraryFields: `Backend/State/LibraryState.swift:208`
- LibraryShelf: `Backend/State/LibraryShelf.swift:52`
- LibraryState: `Backend/State/LibraryState.swift:180`
- LibraryWriter: `Backend/State/LibraryState.swift:176`
- SavedRead: `Backend/State/LibraryShelf.swift:15`

### favorite (2 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:25`
- LibraryWriter: `Backend/State/LibraryState.swift:65`

### favorites (4 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:236`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:115`

### isFavorite (2 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:97`
- LibraryState: `Backend/State/LibraryState.swift:282`

### kept (3 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:49`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:231`

### listVersion (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:833`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:9`
- LibraryState: `Backend/State/LibraryState.swift:233`

### merge (3 types)

- CatalogMerge: `Backend/Search/CatalogMerge.swift:9`
- LibraryWriter: `Backend/State/LibraryState.swift:64`
- ScanProgressList: `Core/Library/ScanProgressList.swift:21`

### nowPlaying (9 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:242`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:46`, `Views/Shared/ExplicitBadge.swift:50`
- FrameVideoSource: `Views/Shared/AnimatedCover.swift:208`
- FrameVideoView: `Views/Shared/AnimatedCover.swift:306`
- GridTile: `Views/Shared/StatsLook.swift:158`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:411`
- LibraryArtistTile: `Views/Library/LibraryHome.swift:471`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:438`
- LibraryState: `Backend/State/LibraryState.swift:304`

### playlists (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:134`
- LibraryOperation: `Core/History/HistoryModels.swift:96`
- LibraryState: `Backend/State/LibraryState.swift:240`
- PlaylistBook: `Core/Library/PlaylistBook.swift:10`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:15`

### queue (11 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:242`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:96`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:136`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Support/Work.swift:24`

### queuePosition (3 types)

- LibraryState: `Backend/State/LibraryState.swift:243`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:97`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:6`

### remember (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:41`
- CreateService: `Backend/Create/CreateService.swift:266`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:112`
- Lantern: `Backend/Support/Lantern+Device.swift:177`
- LibraryWriter: `Backend/State/LibraryState.swift:66`

### renamed (2 types)

- LibraryState: `Backend/State/LibraryState.swift:235`
- VersionComparison: `Backend/History/PlaylistDiff.swift:70`

### resolve (3 types)

- AlbumArtistTarget: `Core/Search/CatalogIdentity.swift:113`
- LibraryState: `Backend/State/LibraryState.swift:261`
- LockScreenSlot: `Backend/Artwork/LockScreenSlot.swift:7`

### set (10 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Backend/Store/LRUCache.swift:28`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Store/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### settled (2 types)

- LibraryWriter: `Backend/State/LibraryState.swift:113`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:171`

### song (21 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:480`
- LibraryState: `Backend/State/LibraryState.swift:274`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:247`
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

### songs (22 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:54`
- AlbumSection: `Backend/Models/Models.swift:133`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:78`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:103`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:10`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:129`, `Views/Artist/LocalArtistSections.swift:165`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:230`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:344`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:153`
- StatsDay: `Views/Stats/StatsGraph.swift:16`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:188`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Store/ImageStore.swift:249`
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
- StatsDay: `Views/Stats/StatsGraph.swift:11`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

### value (15 types)

- LRUCache: `Backend/Store/LRUCache.swift:17`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/Store/SavedFile.swift:90`
- SavedFolder: `Backend/Store/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Store.swift:112`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Store.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Support/Work.swift:105`

### version (13 types)

- CoverColors: `Backend/Library/CoverColors.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:92`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:278`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:369`
- StorePolicy: `Backend/Store/Store.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### versions (9 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:232`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:679`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:81`
- SongComments: `Views/NowPlaying/SongComments.swift:77`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:252`
- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:203`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryMirrors.swift:31`, `Backend/State/LibraryState.swift:42`, `Backend/State/LibraryState.swift:48`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:412`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:99`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:236`
