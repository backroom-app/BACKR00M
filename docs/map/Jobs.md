# Jobs and loose ends

The jobs listed in `docs/API.md`: each one's front door (its non-private functions and properties and the files that call them) and its loose ends. Written from the code by `python3 scripts/code-map.py --write`.

Loose ends: Song state 0 · Library 229 · Covers 72 · Cache 117 · Threads 23 · Downloads 16 (total 457)

A loose end is a file outside a job's folders that names a type declared in those folders, other than the types of the front door file. Each file and type pair counts once.

## Song state

Front door `Backroom/Core/SongState/SongState.swift`; folders `Backroom/Core/SongState`: what a song is and its state, read by every screen; its feeder lives in `Backroom/Backend/State` (library writer).

Loose ends: 0 (0 of them in screen files, 0 files).

### Front door

Types: SongShown, SongShown.Copy, SongShown.NowPlaying, SongShown.Place, SongShown.Playback, SongShown.Rating, SongShown.State

Used by 1 files: `Backend/State/LibraryStateShown.swift`

- SongShown.NowPlaying: `var id: String` (line 17); called from `Backend/State/LibraryStateShown.swift`
- SongShown.NowPlaying: `var showsPlaying: Bool` (line 18); called from `Backend/State/LibraryStateShown.swift`
- SongShown.State: `var library: Set<String>` (line 22); called from no caller found
- SongShown.State: `var favorites: Set<String>` (line 23); called from `Backend/State/LibraryStateShown.swift`
- SongShown.State: `var playsClean: Set<String>` (line 24); called from `Backend/State/LibraryStateShown.swift`
- SongShown.State: `var copies: [String: [VersionDuplicates.Copy]]` (line 25); called from `Backend/State/LibraryStateShown.swift`
- SongShown.State: `var nowPlaying: NowPlaying?` (line 26); called from `Backend/State/LibraryStateShown.swift`
- SongShown.State: `var loadingID: String?` (line 27); called from `Backend/State/LibraryStateShown.swift`
- SongShown: `let id: String` (line 30); called from `Backend/State/LibraryStateShown.swift`
- SongShown: `let key: String` (line 31); called from `Backend/State/LibraryStateShown.swift`
- SongShown: `let title: String` (line 32); called from no caller found
- SongShown: `let artist: String` (line 33); called from no caller found
- SongShown: `let album: String?` (line 34); called from no caller found
- SongShown: `let albumArtist: String?` (line 35); called from no caller found
- SongShown: `let length: TimeInterval?` (line 36); called from no caller found
- SongShown: `let number: Int?` (line 37); called from no caller found
- SongShown: `let disc: Int?` (line 38); called from no caller found
- SongShown: `let cover: URL?` (line 39); called from no caller found
- SongShown: `let rating: Rating` (line 40); called from no caller found
- SongShown: `let isVideo: Bool` (line 41); called from no caller found
- SongShown: `let place: Place` (line 42); called from no caller found
- SongShown: `let download: TrackDownloadStatus` (line 43); called from `Backend/State/LibraryStateShown.swift`
- SongShown: `let isFavorite: Bool` (line 44); called from `Backend/State/LibraryStateShown.swift`
- SongShown: `let playback: Playback` (line 45); called from no caller found
- SongShown: `let copy: Copy` (line 46); called from no caller found
- SongShown: `static func make(_ item: MediaItem, download: TrackDownloadStatus, audioGone: Bool = false, in state: State) -> SongShown` (line 48); called from no caller found
- SongShown: `static func list(_ items: [MediaItem], download: (MediaItem) -> TrackDownloadStatus, audioGone: (MediaItem) -> Bool, inLibrary: (String) -> Bool, isFavorite: (String) -> Bool, playsClean: (String) -> Bool, copies: [String: [VersionDuplicates.Copy]], nowPlaying: NowPlaying?, loadingID: String?) -> [SongShown]` (line 72); called from `Backend/State/LibraryStateShown.swift`

### Loose ends

None.


## Library

Front door `Backroom/Backend/State/LibraryState.swift`; folders `Backroom/Backend/State`, `Backroom/Backend/Library`, `Backroom/Core/Library`: the songs, albums, playlists, favorites and queue, changed only through apply (library writer).

Loose ends: 229 (144 of them in screen files, 91 files).

### Front door

Types: LibraryChange, LibraryMirror, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter

Used by 53 files: `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Downloads/OwnCopies.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryShelf.swift`, `Backend/State/LibraryStateAlbums.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`

- LibraryMirrors: `static func watch(_ store: FavoritesStore)` (line 44); called from `App/ContentView.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/LocalAlbumView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryMirrors: `static func watch(_ store: PlaylistStore)` (line 50); called from `App/ContentView.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/LocalAlbumView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryWriter: `let tags: ([String: DatabaseStore.TagOverride?]) -> Void` (line 64); called from `Backend/Library/OfflineDownloadManager.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/Settings/ArchiveView.swift`
- LibraryWriter: `let downloadTags: (URL, DatabaseStore.TagOverride) -> Void` (line 65); called from no caller found
- LibraryWriter: `let merge: ([LocalAlbum], String, String?) -> Void` (line 66); called from `Backend/Library/MediaLibrary.swift`, `Views/Album/AlbumMergerView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryAlbumOrdering.swift`
- LibraryWriter: `let favorite: (MediaItem, Bool) -> Void` (line 67); called from `Backend/Create/CreateService.swift`, `Backend/Library/FavoritesStore.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`
- LibraryWriter: `let remember: ([MediaItem]) -> Void` (line 68); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/Library/FavoritesStore.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/OnlinePlaylistView.swift`
- LibraryWriter: `let unmerge: (String) -> Void` (line 69); called from `Views/Album/AlbumMergerView.swift`
- LibraryWriter: `let removePlaylistItem: (String, UUID) -> Void` (line 70); called from no caller found
- LibraryWriter: `let playlistArtwork: (URL, (MediaItem) -> Bool) -> Void` (line 71); called from `Backend/Search/AlbumFactsStore.swift`
- LibraryWriter: `let renamePlaylist: (UUID, String) -> Void` (line 72); called from no caller found
- LibraryWriter: `let deletePlaylist: (UUID) -> Void` (line 73); called from `Debug/LibraryWriteProbes.swift`
- LibraryWriter: `let reorderPlaylist: (UUID, [String]) -> Void` (line 74); called from no caller found
- LibraryWriter: `let createPlaylist: (UUID, String) -> Void` (line 75); called from no caller found
- LibraryWriter: `let addToPlaylist: ([MediaItem], UUID) -> Void` (line 76); called from no caller found
- LibraryWriter: `let moveBetweenPlaylists: ([String], UUID, UUID) -> Void` (line 77); called from no caller found
- LibraryWriter: `let playlistHistory: (PlaylistHistoryChange) async -> Bool` (line 78); called from no caller found
- LibraryWriter: `let restoreRows: ([MediaItem]) -> Void` (line 79); called from no caller found
- LibraryWriter: `let deleteRows: (Set<String>) -> Void` (line 80); called from no caller found
- LibraryWriter: `let rescan: () async -> Void` (line 81); called from no caller found
- LibraryWriter: `let override: (MediaItem) -> DatabaseStore.TagOverride?` (line 82); called from `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`
- LibraryWriter: `let reload: () async -> Void` (line 83); called from `Views/Settings/ArchiveView.swift`
- LibraryWriter: `init(tags: ([String: DatabaseStore.TagOverride?]) -> Void, downloadTags: (URL, DatabaseStore.TagOverride) -> Void, merge: ([LocalAlbum], String, String?) -> Void, favorite: (MediaItem, Bool) -> Void, remember: ([MediaItem]) -> Void, unmerge: (String) -> Void, removePlaylistItem: (String, UUID) -> Void, playlistArtwork: (URL, (MediaItem) -> Bool) -> Void, renamePlaylist: (UUID, String) -> Void, deletePlaylist: (UUID) -> Void, reorderPlaylist: (UUID, [String]) -> Void, createPlaylist: (UUID, String) -> Void, addToPlaylist: ([MediaItem], UUID) -> Void, moveBetweenPlaylists: ([String], UUID, UUID) -> Void, playlistHistory: (PlaylistHistoryChange) async -> Bool, restoreRows: ([MediaItem]) -> Void, deleteRows: (Set<String>) -> Void, rescan: () async -> Void, override: (MediaItem) -> DatabaseStore.TagOverride? = { _ in nil }, reload: () async -> Void = {})` (line 85); called from `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryWriter: `static func settled() async` (line 127); called from `Views/Library/LibraryPins.swift`, `Views/Search/SearchView.swift`
- PlaylistStore: `static let shared` (line 186); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Downloads/OwnCopies.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- FavoritesStore: `static let shared` (line 190); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Downloads/OwnCopies.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryWriter: `var customMirror: Mirror` (line 194); called from `Backend/State/LibraryShelf.swift`
- LibraryState: `nonisolated var customMirror: Mirror` (line 198); called from `Backend/State/LibraryShelf.swift`
- LibraryFields: `nonisolated var customMirror: Mirror` (line 227); called from `Backend/State/LibraryShelf.swift`
- LibraryChange: `var name: String` (line 231); called from `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `static let shared` (line 245); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Downloads/OwnCopies.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var albumIDs: [String]` (line 247); called from `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`
- LibraryState: `var albums: [String: LocalAlbum]` (line 248); called from `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/State/LibraryStateAlbums.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/PinHistoryView.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var songs: [String: MediaItem]` (line 249); called from `Backend/Import/LibraryImporter.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var kept: [String: MediaItem]` (line 250); called from `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryPins.swift`, `Views/NowPlaying/UpNextList.swift`
- LibraryState: `var versions: [String: Int]` (line 251); called from `Backend/History/HistoryStore.swift`, `Backend/Library/MediaLibrary.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/OnlineArtistView.swift`
- LibraryState: `var listVersion: Int` (line 252); called from `Backend/Create/CreateService.swift`
- LibraryState: `var contentVersion: Int` (line 253); called from `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var renamed: [String: String]` (line 254); called from `Views/Album/LocalAlbumView.swift`, `Views/History/PlaylistHistoryView.swift`
- LibraryState: `var favorites: Set<String>` (line 255); called from `Backend/Create/CreateService.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryState: `var favoriteOrder: [String]` (line 256); called from no caller found
- LibraryState: `var playlistIDs: [String]` (line 257); called from `Backend/History/HistoryStore.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/PlaylistsView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryState: `var playlistNames: [String: String]` (line 258); called from `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`
- LibraryState: `var playlists: [String: [String]]` (line 259); called from `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/PlaylistStore.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryHome.swift`
- LibraryState: `var downloads: [String: OfflineDownloadManager.JobProgress]` (line 260); called from `Backend/State/LibraryMirrors.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryState: `var queue: [String]` (line 261); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var queuePosition: Int` (line 262); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/UpNextList.swift`
- LibraryState: `var refreshes: Int` (line 263); called from `Views/QueueTab/QueueFileRows.swift`
- LibraryState: `var downloadBatches: Int` (line 264); called from `App/ContentView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryState: `var albumIndexes: Int` (line 265); called from no caller found
- LibraryState: `var mergeRecords: [DatabaseStore.MergeRecord]` (line 266); called from `Views/Album/AlbumMergerView.swift`
- LibraryState: `init(writer: LibraryWriter)` (line 277); called from `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `func resolve(_ albumID: String) -> String` (line 281); called from `Views/Album/AlbumEditPanel.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`
- LibraryState: `func album(_ id: String) -> LocalAlbum?` (line 285); called from `App/ContentView.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Downloads/OwnCopies.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `func song(_ id: String) -> MediaItem?` (line 289); called from `App/ContentView.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryStateShown.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `func override(for item: MediaItem) -> DatabaseStore.TagOverride?` (line 293); called from `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`
- LibraryState: `func version(of albumID: String) -> Int` (line 297); called from `Backend/History/HistoryStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`
- LibraryState: `func holdingAlbum(ofSong songID: String) -> LocalAlbum?` (line 301); called from `Backend/State/LibraryStateAlbums.swift`, `Views/NowPlaying/TrackDestination.swift`
- LibraryState: `func holds(key: String) -> Bool` (line 305); called from `Backend/History/HistoryStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryStateShown.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/Search/SearchView.swift`
- LibraryState: `func isFavorite(_ songID: String) -> Bool` (line 309); called from `Backend/State/LibraryStateShown.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`
- LibraryState: `var favoriteSongs: [MediaItem]` (line 313); called from `Backend/Create/CreateService.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/PlaylistsView.swift`
- LibraryState: `func playlistSongs(_ id: String) -> [MediaItem]` (line 327); called from `Views/Library/LibraryHome.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`
- LibraryState: `var nowPlaying: MediaItem?` (line 331); called from `App/ContentView.swift`, `Backend/State/LibraryStateShown.swift`, `Views/Library/LibraryHome.swift`, `Views/NowPlaying/NowPlayingView.swift`
- LibraryState: `func applyHistory(_ change: PlaylistHistoryChange) async -> Bool` (line 335); called from `Backend/History/HistoryStore.swift`, `Backend/Library/PlaylistStore.swift`
- LibraryState: `func apply(_ change: LibraryChange, reported: Bool = true)` (line 339); called from `Backend/Create/CreateService.swift`, `Backend/Downloads/OwnCopies.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/Search/SearchView.swift`
- LibraryState: `func watch(_ signal: Signal, _ action: () -> Bool)` (line 446); called from `App/ContentView.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/LocalAlbumView.swift`, `Views/QueueTab/QueueTabView.swift`

### Loose ends

- `App/BackroomApp.swift` (1): LibraryMirrors
- `App/ContentView.swift` (3): HomePage, LocalAlbum, LocalSearchIndex
- `Backend/Albums/AlbumMergeSuggestions.swift` (2): ArtistCredits, LocalAlbum
- `Backend/Albums/AlbumQuality.swift` (1): DatabaseStore
- `Backend/Albums/AlbumVersions.swift` (3): AlbumEditionKey, LibraryAlbumIndex, LocalAlbum
- `Backend/Artwork/ArtworkStore.swift` (6): ArtistCredits, DatabaseStore, DatabaseStore.StoredEntry, LibraryScanner, MediaLibrary, PlaylistStore
- `Backend/Artwork/BakeSelfTest.swift` (1): DatabaseStore
- `Backend/AudioFiles/SilenceTrimmer.swift` (1): LibraryScanner
- `Backend/Clean/CleanPipeline.swift` (2): DatabaseStore, OfflineDownloadManager
- `Backend/Create/CreateService.swift` (2): PlayHistoryStore, PlaylistStore
- `Backend/Create/SocialSongFinder.swift` (1): LocalSearchIndex
- `Backend/Downloads/AutoLibraryDownloader.swift` (3): MediaLibrary, OfflineDownloadManager, PlaylistStore
- `Backend/Downloads/Downloads.swift` (3): DownloadDestination, LocalAlbum, OfflineDownloadManager
- `Backend/Downloads/OwnCopies.swift` (4): LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, OfflineDownloadManager
- `Backend/Duplicates/DuplicateLibrary.swift` (3): DatabaseStore, LibraryScanner, MediaLibrary
- `Backend/Duplicates/SongCopies.swift` (1): MediaLibrary
- `Backend/History/HistoryStore.swift` (4): DatabaseStore, PlayHistoryEntry, PlaylistStore, UserPlaylist
- `Backend/History/SessionRecorder.swift` (2): PlaylistStore, UserPlaylist
- `Backend/Import/LibraryImporter.swift` (1): LocalSearchIndex
- `Backend/Lyrics/LyricsService.swift` (2): DatabaseStore, MediaLibrary
- `Backend/Models/SourceState.swift` (2): DatabaseStore, LocalAlbum
- `Backend/Playback/MusicBackend.swift` (2): LibraryMirrors, LibraryScanner
- `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` (2): AlbumEditionKey, OfflineDownloadManager
- `Backend/Playback/PlaybackCoordinator.swift` (4): LocalSearchIndex, MediaLibrary, PlayCount, PlayHistoryStore
- `Backend/Playback/PlaybackSessionStore.swift` (1): DatabaseStore
- `Backend/Search/AlbumFactsStore.swift` (3): DatabaseStore, DatabaseStore.TagOverride, LocalAlbum
- `Backend/Search/ArtistAlbumIndex.swift` (1): AlbumEditionKey
- `Backend/Search/SearchProvider.swift` (2): AlbumEditionKey, LibraryAlbumIndex
- `Backend/Store/AppDataRegistry.swift` (2): DatabaseStore, FavoritesFile
- `Backend/Store/LibraryFirstScreen.swift` (2): LocalAlbum, MediaLibrary
- `Backend/Store/SavedFile.swift` (1): DatabaseStore
- `Backend/Support/DebugSnapshot.swift` (1): DatabaseStore
- `Backend/Support/KeychainStore.swift` (1): DatabaseStore
- `Backend/Support/StorageBreakdown.swift` (1): LibraryScanner
- `Backend/Tracker/TrackerRules.swift` (1): OfflineDownloadManager
- `Core/SongState/SongState.swift` (1): SongKey
- `Core/Support/NamedScreen.swift` (1): HomePage
- `Debug/CornersView.swift` (1): LocalAlbum
- `Debug/FreezeLog.swift` (1): DatabaseStore
- `Debug/LaunchHooks.swift` (2): LocalAlbum, MediaLibrary
- `Debug/LibraryWriteProbes.swift` (6): FavoritesFile, FavoritesStore, LibraryShelf, PlaylistStore, SavedRead, UserPlaylist
- `Debug/ScreenLaunch.swift` (1): MediaLibrary
- `Views/Album/AlbumActionMenu.swift` (6): DatabaseStore, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, OfflineDownloadManager
- `Views/Album/AlbumActionRow.swift` (1): OfflineDownloadManager
- `Views/Album/AlbumDetailView.swift` (3): ArtistCredits, FavoritesStore, LibraryPin
- `Views/Album/AlbumEditPanel.swift` (3): DatabaseStore, DatabaseStore.TagOverride, LocalAlbum
- `Views/Album/AlbumMergerView.swift` (4): DatabaseStore, DatabaseStore.MergeRecord, LocalAlbum, MediaLibrary
- `Views/Album/AlbumRowDownloads.swift` (2): OfflineDownloadManager, OfflineDownloadManager.JobProgress
- `Views/Album/AlbumZoomPush.swift` (1): LocalAlbum
- `Views/Album/LocalAlbumView.swift` (7): AlbumLookup, LibraryPin, LibraryScanner, LocalAlbum, MediaLibrary, MediaLibrary.DuplicateCopy, OfflineDownloadManager
- `Views/Album/OnlineAlbumView.swift` (4): ArtistCredits, DatabaseStore, LocalAlbum, MediaLibrary
- `Views/Album/TagEditorPopoverView.swift` (3): DatabaseStore, DatabaseStore.TagOverride, LocalAlbum
- `Views/Artist/LocalArtistSections.swift` (2): ArtistCredits, LocalAlbum
- `Views/Artist/OnlineArtistView.swift` (1): LocalAlbum
- `Views/History/HistorySessionPlays.swift` (2): PlayHistoryEntry, PlayHistoryStore
- `Views/History/LibraryChangesView.swift` (1): PlaylistStore
- `Views/History/SessionDetailView.swift` (2): PlayCount, PlayHistoryStore
- `Views/Library/LibraryAlbumOrdering.swift` (10): AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, CoverColors, LocalAlbum, PlayHistoryStore
- `Views/Library/LibraryHome.swift` (6): LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LocalAlbum, MediaLibrary
- `Views/Library/LibraryListsView.swift` (12): AlbumOrder, AlbumSort, AlbumSortChoice, CoverColors, LibraryArtistRow, LibraryLists, LibrarySongSort, LocalAlbum, MediaLibrary, OfflineDownloadManager, PlayHistoryStore, VersionedMemo
- `Views/Library/LibraryPins.swift` (3): LibraryPin, LibraryPinList, MediaLibrary
- `Views/Library/LibraryView.swift` (5): HomePage, HomePage.TopButton, LocalAlbum, MediaLibrary, MusicFolderWatch
- `Views/Library/LocalArtistCatalogView.swift` (2): ArtistCredits, LocalAlbum
- `Views/Library/OnlinePlaylistView.swift` (1): DatabaseStore
- `Views/Library/PinHistoryView.swift` (4): LibraryPin, LibraryPinList, LocalAlbum, MediaLibrary
- `Views/Library/PlaylistsView.swift` (1): LibraryPin
- `Views/NowPlaying/NativeNowPlaying.swift` (1): PlayHistoryStore
- `Views/NowPlaying/NowPlayingView.swift` (1): PlayHistoryEntry
- `Views/NowPlaying/PlaybackMenuContent.swift` (1): DatabaseStore
- `Views/NowPlaying/QueueListView.swift` (1): PlayHistoryEntry
- `Views/NowPlaying/TrackDestination.swift` (2): LocalAlbum, MediaLibrary
- `Views/NowPlaying/TrackInfoPopoverView.swift` (2): DatabaseStore, DatabaseStore.TagOverride
- `Views/QueueTab/QueueFileRows.swift` (5): DatabaseStore, LibraryScanner, LibraryScanner.ArchivedAudioFile, LocalAlbum, MediaLibrary
- `Views/QueueTab/QueueTabView.swift` (2): OfflineDownloadManager, OfflineDownloadManager.JobProgress
- `Views/Search/SearchGenres.swift` (1): VersionedMemo
- `Views/Search/SearchView.swift` (5): DatabaseStore, LibrarySearch.Hit, LocalAlbum, LocalSearchIndex, MediaLibrary
- `Views/Settings/ArchiveView.swift` (5): ArchiveTitle, LibraryScanner, LibraryScanner.ArchivedAudioFile, LocalAlbum, MediaLibrary
- `Views/Settings/ArtworkManagerView.swift` (1): MediaLibrary
- `Views/Settings/BackendSettingsView.swift` (2): LibraryScanner, MediaLibrary
- `Views/Settings/DirectoryListingView.swift` (3): DatabaseStore, LibraryScanner, SongKey
- `Views/Settings/TrimManagerView.swift` (3): DatabaseStore, DatabaseStore.SilenceCacheEntry, MediaLibrary
- `Views/Shared/StatsLook.swift` (1): PlayCount
- `Views/Shared/UniversalButton.swift` (1): PageDotsPlacement
- `Views/Social/SocialProfile.swift` (2): HomePage, HomePage.TopButton
- `Views/Social/SocialView.swift` (1): HomePage
- `Views/Stats/RadioView.swift` (9): LocalAlbum, MediaLibrary, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow
- `Views/Stats/StatsGraph.swift` (3): PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.StatsWindow
- `Views/Stats/StatsPageDots.swift` (1): PageDotsPlacement
- `Views/Trackers/ArtistCatalogRegroup.swift` (1): OfflineDownloadManager
- `Views/Trackers/ArtistCatalogView.swift` (2): DatabaseStore, OfflineDownloadManager
- `Views/Trackers/TrackerSongs.swift` (2): DatabaseStore, OfflineDownloadManager

## Covers

Front door `Backroom/Backend/Artwork/Covers.swift`; folders `Backroom/Backend/Artwork`, `Backroom/Core/Artwork`: which picture a song shows and the picture itself (cache writer).

Loose ends: 72 (36 of them in screen files, 46 files).

### Front door

Not built: the file is not there yet.

### Loose ends

- `App/BackroomApp.swift` (2): AnimatedArtworkService, BakeSelfTest
- `App/ContentView.swift` (1): ArtworkCache
- `Backend/Library/DatabaseStore.swift` (2): ArtworkLimits, ArtworkStore
- `Backend/Library/LibraryScanner.swift` (1): ArtworkStore
- `Backend/Library/MediaLibrary.swift` (1): ArtworkStore
- `Backend/Library/OfflineDownloadManager.swift` (1): ArtworkStore
- `Backend/Library/PlayHistoryStore.swift` (1): ArtworkStore
- `Backend/Lyrics/LyricLockScreenService.swift` (3): AnimatedArtworkService, ArtworkDiary, LyricVideoStore
- `Backend/Modules/ModuleRegistry.swift` (1): AnimatedArtworkService
- `Backend/Playback/MusicBackend.swift` (3): AnimatedArtworkService, LockScreenSlot, LyricVideoStore
- `Backend/Playback/NowPlayingArtwork.swift` (4): ArtworkStore, CoverMisses, SongCover, SongCover.Shown
- `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` (2): SongCover, SongCover.Shown
- `Backend/Playback/PlaybackCoordinator.swift` (2): ArtworkDiary, LyricVideoStore
- `Backend/Playback/RangedDownload.swift` (1): ArtworkDownload
- `Backend/Search/AlbumFactsStore.swift` (2): ArtworkStore, CoverMisses
- `Backend/Search/ArtistPhotos.swift` (2): ArtworkDownload, ArtworkLimits
- `Backend/Search/SearchProvider.swift` (2): ArtworkDownload, ArtworkLimits
- `Backend/Search/SearchService.swift` (1): ArtworkCache
- `Backend/State/LibraryState.swift` (1): SongCover.Shown
- `Backend/Store/ImageStore.swift` (2): ArtworkDownload, ArtworkLimits
- `Views/Album/AlbumBackdrop.swift` (1): ArtworkCache
- `Views/Album/AlbumDrawClock.swift` (1): ArtworkCache
- `Views/Album/AlbumEditPanel.swift` (2): ArtworkLimits, ArtworkStore
- `Views/Album/OnlineAlbumView.swift` (1): SongCover
- `Views/Artist/LocalArtistSections.swift` (1): SongCover
- `Views/Artist/OnlineArtistView.swift` (1): ArtworkCache
- `Views/Library/FavoritesView.swift` (1): SongCover
- `Views/Library/LibraryAlbumOrdering.swift` (1): ArtworkStore
- `Views/Library/OnlinePlaylistView.swift` (1): SongCover
- `Views/Library/PlaylistsView.swift` (1): SongCover
- `Views/MCUIHost/BackroomController.swift` (2): SongCover, SongCover.Shown
- `Views/NowPlaying/AppleBackdropView.swift` (1): ArtworkStore
- `Views/NowPlaying/FlightVideo.swift` (1): AnimatedArtworkService
- `Views/NowPlaying/NativeMorphDriver.swift` (1): AnimatedArtworkService
- `Views/NowPlaying/NowPlayingView.swift` (1): AnimatedArtworkService
- `Views/QueueTab/QueueFileRows.swift` (2): ArtworkStore, ArtworkStore.AlbumArtworkOptions
- `Views/Settings/ArchiveView.swift` (1): ArtworkStore
- `Views/Settings/ArtworkManagerView.swift` (3): ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.DiscArtworkOptions
- `Views/Settings/BackendSettingsView.swift` (1): AnimatedArtworkService
- `Views/Settings/SettingRow.swift` (1): SongCover.Art
- `Views/Shared/AnimatedCover.swift` (1): AnimatedArtworkService
- `Views/Shared/ArtworkView.swift` (7): ArtworkCache, ArtworkDiary, ArtworkLimits, ArtworkStore, SongCover, SongCover.Art, SongCover.Shown
- `Views/Shared/AvatarImage.swift` (1): ArtworkCache
- `Views/Shared/StatsLook.swift` (1): SongCover.Art
- `Views/Social/SongShareSheet.swift` (1): ArtworkCache
- `Vitrine/VitrineNowPlayingAdapter.swift` (1): ArtworkCache

## Cache

Front door `Backroom/Backend/Store/Cache.swift`; folders `Backroom/Backend/Store`: keeps, reads, expires and throws away fetched answers, and remembers misses (cache writer).

Loose ends: 117 (21 of them in screen files, 49 files).

### Front door

Not built: the file is not there yet.

### Loose ends

- `App/BackroomApp.swift` (1): AppDataRegistry
- `Backend/Albums/AlbumQuality.swift` (2): Store, StorePolicy
- `Backend/Albums/AlbumVersions.swift` (2): Store, StorePolicy
- `Backend/Artwork/AnimatedArtworkService.swift` (3): Store, StoreKey, StorePolicy
- `Backend/Artwork/ArtworkCache.swift` (5): ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore
- `Backend/Artwork/ArtworkStore.swift` (3): ImageStore, SavedFile, SavedFiles
- `Backend/Artwork/LyricVideoRenderer.swift` (1): ImageStore
- `Backend/Artwork/LyricVideoStore.swift` (1): ImageStore
- `Backend/Clean/CleanLibrary.swift` (1): SavedFile
- `Backend/Create/OwnAvatar.swift` (1): ImageStore
- `Backend/Create/SocialSongFinder.swift` (2): Store, StorePolicy
- `Backend/History/HistoryChunks.swift` (2): SavedFolder, SavedFolder.Read
- `Backend/History/HistoryStore.swift` (4): AppDataRegistry, SavedFile, SavedFolder, SavedFolder.Read
- `Backend/LastFM/ScrobbleService.swift` (1): SavedFile
- `Backend/Library/CoverColors.swift` (3): ImageStore, Store, StorePolicy
- `Backend/Library/DatabaseStore.swift` (4): AppDataFile, AppDataRegistry, SavedFile, SavedFileFormat
- `Backend/Library/FavoritesStore.swift` (3): SavedFileFormat, SavedFileUnreadable, SavedMoveLog
- `Backend/Library/LibraryScanner.swift` (4): AppDataRegistry, ImageStore, SavedFiles, SavedFolder
- `Backend/Library/MediaLibrary.swift` (1): LibraryFirstScreen
- `Backend/Library/OfflineDownloadManager.swift` (2): SavedFile, SavedMoveLog
- `Backend/Library/PlayHistoryStore.swift` (1): SavedFile
- `Backend/Lyrics/LyricLookup.swift` (2): Store, StorePolicy
- `Backend/Lyrics/LyricsService.swift` (5): SavedFile, SavedFolder, SavedMoveLog, Store, StorePolicy
- `Backend/Modules/ModuleRegistry.swift` (1): SavedFile
- `Backend/Playback/NowPlayingArtwork.swift` (6): ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore
- `Backend/Playback/PlaybackSessionStore.swift` (2): SavedFile, SavedMoveLog
- `Backend/Search/AlbumFactsStore.swift` (2): SavedFile, SavedMoveLog
- `Backend/Search/ApplePlaylist.swift` (2): Store, StorePolicy
- `Backend/Search/AppleSearchRanking.swift` (2): Store, StorePolicy
- `Backend/Search/AppleSearchSuggestions.swift` (2): Store, StorePolicy
- `Backend/Search/AppleStoreLookup.swift` (2): Store, StorePolicy
- `Backend/Search/ArtistPhotos.swift` (3): ImageStore, Store, StorePolicy
- `Backend/Search/PlaybackResolver.swift` (2): Store, StorePolicy
- `Backend/Search/SavedMatches.swift` (1): Store
- `Backend/Search/SearchProvider.swift` (1): ImageStore
- `Backend/Search/SearchService.swift` (3): Store, StoreLoad, StorePolicy
- `Backend/Settings/FileDefaults.swift` (3): SavedFile, SavedFileFormat, SavedFileUnreadable
- `Backend/State/LibraryShelf.swift` (2): SavedFile, SavedFileFormat
- `Backend/Support/KeychainStore.swift` (4): AppDataRegistry, CredentialsFile, SavedFile, SavedFiles
- `Backend/Support/StorageBreakdown.swift` (2): Store, StorePolicy
- `Backend/Support/WorkActivity.swift` (1): ImageStore
- `Debug/LibraryWriteProbes.swift` (1): SavedFileFormat
- `Views/Album/AlbumBackdrop.swift` (5): ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore
- `Views/Album/AlbumEditPanel.swift` (1): ImageStore
- `Views/Artist/LocalArtistSections.swift` (2): Store, StorePolicy
- `Views/Artist/OnlineArtistView.swift` (5): ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore
- `Views/Library/LibraryPins.swift` (1): SavedFile
- `Views/NowPlaying/AppleBackdropView.swift` (3): ImageKey, ImagePayload, ImageStore
- `Views/Shared/ArtworkView.swift` (4): ImageKey, ImagePayload, ImageResult, ImageStore

## Threads

Front door `Backroom/Backend/Work/Work.swift`; folders `Backroom/Backend/Work`, `Backroom/Core/Work`: work off the main thread, and late answers dropped (threads writer).

Loose ends: 23 (2 of them in screen files, 23 files).

### Front door

Types: MainQueueFilePresenter, Work, Work.DeadlinePassed, Work.Lane, Work.Latch

Used by 84 files: `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/AudioFiles/SilenceTrimmer.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/Create/OwnAvatar.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Duplicates/DuplicateLibrary.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/MusicFolderWatch.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Modules/ModuleSearchFanout.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Playback/DeadLinkRecovery.swift`, `Backend/Playback/NetworkPath.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/PreloadStore.swift`, `Backend/Playback/StreamAssetLoader.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SearchService.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/ImageStore.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Store/Store.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/CornersView.swift`, `Debug/FreezeLog.swift`, `Debug/LaunchHooks.swift`, `Debug/ScreenPictureSections.swift`, `Debug/ScreenPictures.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumLight.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/HistorySessionPlays.swift`, `Views/History/LibraryChangesView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/AirPlayRoutePicker.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/NowPlaying/BackdropEngine.swift`, `Views/NowPlaying/NowPlayingProgressBars.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchGenres.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArtworkManagerView.swift`, `Views/Settings/ImportLibraryView.swift`, `Views/Shared/AnimatedCover.swift`, `Views/Shared/ArtworkView.swift`, `Views/Shared/Toast.swift`, `Views/Shared/UniversalButton.swift`, `Views/Stats/RadioView.swift`, `Views/Trackers/ArtistCatalogRegroup.swift`, `Views/Trackers/ArtistCatalogView.swift`, `Views/Trackers/TrackerSongs.swift`, `Vitrine/VitrineFullscreenPlayer.swift`

- Work: `static let io` (line 7); called from `App/ContentView.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Store/Store.swift`, `Debug/ScreenPictureSections.swift`, `Debug/ScreenPictures.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`
- Work.Latch: `func signal()` (line 12); called from `App/BackroomApp.swift`, `Backend/State/LibraryState.swift`
- Work.Latch: `func take() -> Bool` (line 16); called from `App/BackroomApp.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Debug/ScreenPictures.swift`
- Work.Latch: `func wait(seconds: Double) -> Bool` (line 20); called from `App/BackroomApp.swift`
- Work.Lane: `let queue: DispatchQueue` (line 26); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Playback/NetworkPath.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/StreamAssetLoader.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/ImageStore.swift`, `Debug/LaunchHooks.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/BackdropEngine.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchView.swift`, `Views/Shared/AnimatedCover.swift`, `Views/Stats/RadioView.swift`
- Work.Lane: `init(_ label: String)` (line 29); called from `App/BackroomApp.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Create/CreateService.swift`, `Backend/Create/OwnAvatar.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/StreamAssetLoader.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/SearchService.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/ImageStore.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Store/Store.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/LaunchHooks.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumLight.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/AirPlayRoutePicker.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/NowPlaying/BackdropEngine.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArtworkManagerView.swift`, `Views/Shared/AnimatedCover.swift`, `Views/Shared/ArtworkView.swift`, `Views/Shared/UniversalButton.swift`, `Views/Stats/RadioView.swift`
- Work.Lane: `var isCurrent: Bool` (line 34); called from `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Stats/RadioView.swift`
- Work.Lane: `func write( _ body: () -> Void, file: StaticString = #fileID, line: UInt = #line )` (line 38); called from `App/BackroomApp.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/AudioFiles/SilenceTrimmer.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/History/HistoryStore.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/ImageStore.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Store/Store.swift`, `Debug/CornersView.swift`, `Debug/FreezeLog.swift`, `Debug/LaunchHooks.swift`, `Debug/ScreenPictures.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`, `Views/Search/SearchView.swift`, `Views/Shared/AnimatedCover.swift`
- Work.Lane: `func read<T: Sendable>(_ body: () -> T) async -> T` (line 55); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/Duplicates/DuplicateLibrary.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Store/Store.swift`, `Debug/ScreenPictureSections.swift`, `Views/QueueTab/QueueFileRows.swift`
- Work.Lane: `func flush() async` (line 61); called from `Backend/History/HistoryStore.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/State/LibraryState.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`
- Work.Lane: `func flushBlocking()` (line 65); called from `App/ContentView.swift`
- Work: `static func background<T: Sendable>( _ priority: TaskPriority = .userInitiated, _ body: () async -> T ) async -> T` (line 71); called from `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/AudioFiles/SilenceTrimmer.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/OwnAvatar.swift`, `Backend/Duplicates/DuplicateLibrary.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/PreloadStore.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/CornersView.swift`, `Debug/FreezeLog.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/HistorySessionPlays.swift`, `Views/History/LibraryChangesView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchGenres.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArtworkManagerView.swift`, `Views/Settings/ImportLibraryView.swift`, `Views/Shared/ArtworkView.swift`, `Views/Shared/Toast.swift`, `Views/Shared/UniversalButton.swift`, `Views/Stats/RadioView.swift`, `Views/Trackers/ArtistCatalogView.swift`, `Views/Trackers/TrackerSongs.swift`, `Vitrine/VitrineFullscreenPlayer.swift`
- Work: `static func background<T: Sendable>( _ priority: TaskPriority = .userInitiated, _ body: () async throws -> T ) async throws -> T` (line 80); called from `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/AudioFiles/SilenceTrimmer.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/OwnAvatar.swift`, `Backend/Duplicates/DuplicateLibrary.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/PreloadStore.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/CornersView.swift`, `Debug/FreezeLog.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/HistorySessionPlays.swift`, `Views/History/LibraryChangesView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchGenres.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArtworkManagerView.swift`, `Views/Settings/ImportLibraryView.swift`, `Views/Shared/ArtworkView.swift`, `Views/Shared/Toast.swift`, `Views/Shared/UniversalButton.swift`, `Views/Stats/RadioView.swift`, `Views/Trackers/ArtistCatalogView.swift`, `Views/Trackers/TrackerSongs.swift`, `Vitrine/VitrineFullscreenPlayer.swift`
- Work: `static var main: DispatchQueue` (line 89); called from `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Playback/DeadLinkRecovery.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Debug/LaunchHooks.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/LibraryChangesView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Shared/AnimatedCover.swift`
- Work: `static func onMain(_ body: () -> Void)` (line 91); called from `Backend/Clean/CleanPipeline.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Playback/NetworkPath.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/State/LibraryState.swift`, `Debug/FreezeLog.swift`, `Debug/ScreenPictures.swift`, `Views/Album/AlbumLight.swift`, `Views/NowPlaying/AirPlayRoutePicker.swift`, `Views/NowPlaying/NowPlayingProgressBars.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchView.swift`, `Views/Shared/AnimatedCover.swift`, `Views/Shared/Toast.swift`, `Views/Shared/UniversalButton.swift`, `Views/Trackers/ArtistCatalogRegroup.swift`, `Views/Trackers/ArtistCatalogView.swift`, `Vitrine/VitrineFullscreenPlayer.swift`
- Work: `static func deadline<T: Sendable>( _ limit: Duration, _ body: () async throws -> T ) async throws -> T` (line 97); called from `App/ContentView.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Create/CreateService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Modules/ModuleSearchFanout.swift`, `Backend/Search/SearchService.swift`
- Work: `static func value<T: Sendable>(of task: Task<T, Never>, within limit: Duration) async -> T?` (line 113); called from `App/ContentView.swift`, `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Playback/NetworkPath.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/StreamAssetLoader.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SearchService.swift`, `Backend/Store/ImageStore.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Store/Store.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/FreezeLog.swift`, `Debug/LaunchHooks.swift`, `Debug/ScreenPictureSections.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumLight.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/NowPlayingProgressBars.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchGenres.swift`, `Views/Search/SearchView.swift`, `Views/Shared/ArtworkView.swift`, `Views/Stats/RadioView.swift`
- Work: `static func watchMainThread( limit: TimeInterval, interval: TimeInterval, hangAfter: TimeInterval = 2, onHang: (() -> Void)? = nil, onStall: (_ lagMilliseconds: Int) -> Void )` (line 134); called from `App/BackroomApp.swift`, `Debug/LaunchHooks.swift`
- Work: `static func later( _ priority: TaskPriority = .utility, _ body: () async -> Void ) -> Task<Void, Never>` (line 162); called from `App/BackroomApp.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Store/ImageStore.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/NowPlaying/BackdropEngine.swift`, `Views/Trackers/ArtistCatalogRegroup.swift`, `Vitrine/VitrineFullscreenPlayer.swift`
- MainQueueFilePresenter: `nonisolated var presentedItemOperationQueue: Foundation.OperationQueue` (line 175); called from no caller found

### Loose ends

- `Backend/Artwork/AnimatedArtworkService.swift` (1): Locked
- `Backend/Artwork/ArtworkDownload.swift` (1): Locked
- `Backend/Artwork/LyricVideoRenderer.swift` (1): Locked
- `Backend/Artwork/LyricVideoStore.swift` (1): Locked
- `Backend/Library/DatabaseStore.swift` (1): Locked
- `Backend/Library/MediaLibrary.swift` (1): Locked
- `Backend/Library/OfflineDownloadManager.swift` (1): Locked
- `Backend/Modules/ModuleEngine.swift` (1): Locked
- `Backend/Playback/NetworkPath.swift` (1): Locked
- `Backend/Playback/PlaybackCoordinator.swift` (1): NewestAnswer.Ticket
- `Backend/Playback/RangedDownload.swift` (1): Locked
- `Backend/Playback/StreamAssetLoader.swift` (1): Locked
- `Backend/Store/AppDataRegistry.swift` (1): Locked
- `Backend/Store/ImageStore.swift` (1): Locked
- `Backend/Store/SavedFile.swift` (1): Locked
- `Backend/Store/SavedFolder.swift` (1): Locked
- `Backend/Support/KeychainStore.swift` (1): Locked
- `Backend/Support/WorkActivity.swift` (1): Locked
- `Debug/FreezeLog.swift` (1): Locked
- `Debug/ScreenPictures.swift` (1): Locked
- `Debug/TouchLog.swift` (1): Locked
- `Views/NowPlaying/BackdropEngine.swift` (1): Locked
- `Views/Trackers/ArtistCatalogRegroup.swift` (1): NewestAnswer.Ticket

## Downloads

Front door `Backroom/Backend/Downloads/Downloads.swift`; folders `Backroom/Backend/Downloads`, `Backroom/Core/Downloads`: saving songs to the phone and whether they are saved (threads writer).

Loose ends: 16 (9 of them in screen files, 9 files).

### Front door

Types: AlbumDownloads, AlbumDownloads.Place

Used by 24 files: `App/ContentView.swift`, `Backend/Clean/CleanJobs.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Models/SourceState.swift`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryStateShown.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumPresentation.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Trackers/ArtistCatalogView.swift`

- AlbumDownloads: `static func isStream(_ item: MediaItem) -> Bool` (line 6); called from `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/MediaLibrary.swift`, `Views/Library/LocalArtistCatalogView.swift`
- AlbumDownloads: `static func status(id: String?, isLocal: Bool, skipped: Bool = false) -> TrackDownloadStatus` (line 10); called from `Backend/Create/CreateService.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/QueueTab/QueueTabView.swift`
- AlbumDownloads: `static func statuses(_ items: [MediaItem]) -> [TrackDownloadStatus]` (line 14); called from `Backend/State/LibraryStateShown.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumRowDownloads.swift`
- AlbumDownloads: `nonisolated static func saved(_ id: String) -> Bool` (line 24); called from `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumRowDownloads.swift`
- AlbumDownloads: `nonisolated static func isSaved(_ item: MediaItem) -> Bool` (line 28); called from `Backend/Clean/CleanJobs.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumPresentation.swift`
- AlbumDownloads: `nonisolated static func savedFile(for item: MediaItem) -> URL?` (line 32); called from `Backend/Clean/CleanPipeline.swift`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift`, `Views/Album/OnlineAlbumView.swift`
- AlbumDownloads: `static func phase(_ items: [MediaItem]) -> AlbumDownloadPhase` (line 37); called from `App/ContentView.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Search/SearchView.swift`
- AlbumDownloads: `static func failure(_ items: [MediaItem]) -> String?` (line 41); called from `Backend/Clean/CleanJobs.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Trackers/ArtistCatalogView.swift`
- AlbumDownloads: `static func fraction(_ items: [MediaItem]) -> Double` (line 45); called from `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`
- AlbumDownloads: `static func cancel(_ items: [MediaItem])` (line 49); called from `Backend/Clean/CleanPipeline.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Search/SearchView.swift`, `Views/Trackers/ArtistCatalogView.swift`
- AlbumDownloads: `static func download(_ items: [MediaItem], label: String) async` (line 59); called from `Backend/Clean/CleanPipeline.swift`, `Backend/State/LibraryStateShown.swift`, `Views/Album/AlbumActionMenu.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Search/SearchView.swift`
- AlbumDownloads: `static func downloadSong(_ item: MediaItem, into place: Place = .library, streamURL: URL? = nil) async -> URL?` (line 64); called from `Backend/Library/FavoritesStore.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Search/SearchView.swift`, `Views/Trackers/ArtistCatalogView.swift`
- AlbumDownloads: `static func file(for item: MediaItem) async -> URL?` (line 69); called from `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/LocalAlbumView.swift`, `Views/QueueTab/QueueTabView.swift`
- AlbumDownloads: `static func resumeAtLaunch() async` (line 74); called from `App/ContentView.swift`
- AlbumDownloads: `nonisolated static func ownFile(id: String) -> URL?` (line 78); called from `Backend/Playback/PlaybackCoordinator+StreamURL.swift`
- AlbumDownloads: `nonisolated static func ownFiles() -> [String: String]` (line 82); called from `Backend/Library/MediaLibrary.swift`, `Backend/Models/SourceState.swift`
- AlbumDownloads: `static func deleteOwnCopy(id: String)` (line 88); called from `Backend/Create/CreateService.swift`
- AlbumDownloads: `static func hasOwnCopies(_ items: [MediaItem]) -> Bool` (line 100); called from `Views/Album/AlbumActionMenu.swift`
- AlbumDownloads: `static func removeOwnCopies(_ items: [MediaItem]) async` (line 104); called from `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumDetailView.swift`
- AlbumDownloads: `static func removeOwnCopies(ids: [String]) async` (line 108); called from `Views/Album/AlbumActionMenu.swift`, `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumDetailView.swift`
- AlbumDownloads: `static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool` (line 112); called from `Views/Album/AlbumActionMenu.swift`, `Views/Album/LocalAlbumView.swift`
- AlbumDownloads: `nonisolated static func downloadedVideoIDs() -> Set<String>` (line 116); called from `Backend/Library/DatabaseStore.swift`, `Backend/Library/MediaLibrary.swift`
- AlbumDownloads: `static func matchFromLibrary(for item: MediaItem) async -> URL?` (line 120); called from `Backend/Playback/PlaybackCoordinator+StreamURL.swift`
- AlbumDownloads: `nonisolated static func removedFromLibrary(ids: Set<String>)` (line 129); called from no caller found
- AlbumDownloads: `nonisolated static func addedToLibrary(ids: Set<String>)` (line 134); called from no caller found
- AlbumDownloads: `static var jobs: [String: DownloadJobSnapshot]` (line 138); called from `Backend/Clean/CleanPipeline.swift`, `Views/Album/AlbumRowDownloads.swift`
- AlbumDownloads: `static var batchLine: String?` (line 144); called from `Views/QueueTab/QueueTabView.swift`
- AlbumDownloads: `nonisolated static func waitingBatches() -> [DownloadBatchSnapshot]` (line 148); called from `Views/QueueTab/QueueTabView.swift`

### Loose ends

- `Backend/Library/MediaLibrary.swift` (1): DownloadedVideos
- `Backend/Library/OfflineDownloadManager.swift` (4): AutoLibraryDownloader, DownloadPlan, DownloadReuse, DownloadedVideos
- `Backend/Playback/MusicBackend.swift` (1): AutoLibraryDownloader
- `Core/SongState/SongState.swift` (1): TrackDownloadStatus
- `Views/Album/AlbumActionMenu.swift` (1): AlbumDownloadPhase
- `Views/Album/AlbumDetailView.swift` (3): AlbumDownloadPhase, AlbumDownloadSummary, TrackDownloadStatus
- `Views/Album/AlbumPresentation.swift` (1): DownloadPlan
- `Views/Album/AlbumRowDownloads.swift` (3): AlbumDownloadPhase, AlbumDownloadSummary, TrackDownloadStatus
- `Views/QueueTab/QueueTabView.swift` (1): DownloadBatchSnapshot

## Parked

Not counted:

- Network, Lyrics, History, Import, Search, Modules, Clean, Social, Playback: touched only where one of the five needs it.
