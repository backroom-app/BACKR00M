# Jobs and loose ends

The jobs listed in `docs/API.md`: each one's front door (its non-private functions and properties and the files that call them) and its loose ends. Written from the code by `python3 scripts/code-map.py --write`.

Loose ends: Song state 0 · Library 187 · Covers 39 · Cache 79 · Threads 23 · Downloads 10 (total 338)

A loose end is a file outside a job's folders that names a type declared in those folders, other than the types of the front door file and the types its functions take or hand back. Each file and type pair counts once.

## Song state

Front door `Backroom/Backend/State/LibraryStateShown.swift`; folders `Backroom/Core/SongState`, `Backroom/Backend/State/LibraryStateShown.swift`: what a song is and its state, read by every screen through LibraryState.shown (one song or a list) and audioGone(of:); SongShown is what it hands back, SongShown.make, .list and .State are insides (library writer).

Loose ends: 0 (0 of them in screen files, 0 files).

### Front door

Types: none

Used by 0 files: none

- LibraryState: `func shown(_ item: MediaItem) -> SongShown` (line 4); called from no caller found
- LibraryState: `func shown(_ items: [MediaItem]) -> [SongShown]` (line 8); called from no caller found
- LibraryState: `func audioGone(of item: MediaItem) -> Bool` (line 27); called from no caller found

### Loose ends

None.


## Library

Front door `Backroom/Backend/State/LibraryState.swift`; folders `Backroom/Backend/State`, `Backroom/Backend/Library`, `Backroom/Core/Library`: the songs, albums, playlists, favorites and queue, changed only through apply (library writer).

Loose ends: 187 (123 of them in screen files, 85 files).

### Front door

Types: LibraryChange, LibraryMirror, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriter

Used by 53 files: `App/ContentView.swift`, `Backend/Artwork/Covers.swift`, `Backend/Create/CreateService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryShelf.swift`, `Backend/State/LibraryStateAlbums.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/CornersView.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`

- LibraryMirrors: `static func watch(_ store: FavoritesStore)` (line 43); called from `App/ContentView.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/LocalAlbumView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryMirrors: `static func watch(_ store: PlaylistStore)` (line 49); called from `App/ContentView.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/LocalAlbumView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryWriter: `let tags: ([String: DatabaseStore.TagOverride?]) -> Void` (line 63); called from `Backend/Library/OfflineDownloadManager.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/Settings/ArchiveView.swift`
- LibraryWriter: `let downloadTags: (URL, DatabaseStore.TagOverride) -> Void` (line 64); called from no caller found
- LibraryWriter: `let merge: ([LocalAlbum], String, String?) -> Void` (line 65); called from `Backend/Library/MediaLibrary.swift`, `Views/Album/AlbumMergerView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryAlbumOrdering.swift`
- LibraryWriter: `let favorite: (MediaItem, Bool) -> Void` (line 66); called from `Backend/Create/CreateService.swift`, `Backend/Library/FavoritesStore.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`
- LibraryWriter: `let remember: ([MediaItem]) -> Void` (line 67); called from `Backend/Artwork/Covers.swift`, `Backend/Create/CreateService.swift`, `Backend/Library/FavoritesStore.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/OnlinePlaylistView.swift`
- LibraryWriter: `let moveFavorites: ([String], MediaItem) -> Void` (line 68); called from no caller found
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
- LibraryWriter: `let override: (MediaItem) -> DatabaseStore.TagOverride?` (line 79); called from `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`
- LibraryWriter: `let reload: () async -> Void` (line 80); called from `Views/Settings/ArchiveView.swift`
- LibraryWriter: `init(tags: ([String: DatabaseStore.TagOverride?]) -> Void, downloadTags: (URL, DatabaseStore.TagOverride) -> Void, merge: ([LocalAlbum], String, String?) -> Void, favorite: (MediaItem, Bool) -> Void, remember: ([MediaItem]) -> Void, unmerge: (String) -> Void, removePlaylistItem: (String, UUID) -> Void, playlistArtwork: (URL, (MediaItem) -> Bool) -> Void, renamePlaylist: (UUID, String) -> Void, deletePlaylist: (UUID) -> Void, reorderPlaylist: (UUID, [String]) -> Void, createPlaylist: (UUID, String) -> Void, addToPlaylist: ([MediaItem], UUID) -> Void, moveBetweenPlaylists: ([String], UUID, UUID) -> Void, playlistHistory: (PlaylistHistoryChange) async -> Bool, override: (MediaItem) -> DatabaseStore.TagOverride?, reload: () async -> Void, moveFavorites: ([String], MediaItem) -> Void)` (line 82); called from `Backend/Artwork/Covers.swift`, `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryWriter: `static func settled() async` (line 120); called from `Views/Library/LibraryPins.swift`, `Views/Search/SearchView.swift`
- PlaylistStore: `static let shared` (line 177); called from `App/ContentView.swift`, `Backend/Artwork/Covers.swift`, `Backend/Create/CreateService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/CornersView.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- FavoritesStore: `static let shared` (line 181); called from `App/ContentView.swift`, `Backend/Artwork/Covers.swift`, `Backend/Create/CreateService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/CornersView.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryWriter: `var customMirror: Mirror` (line 185); called from `Backend/State/LibraryShelf.swift`
- LibraryState: `nonisolated var customMirror: Mirror` (line 189); called from `Backend/State/LibraryShelf.swift`
- LibraryFields: `nonisolated var customMirror: Mirror` (line 218); called from `Backend/State/LibraryShelf.swift`
- LibraryChange: `var name: String` (line 222); called from `Backend/Create/CreateService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryShelf.swift`, `Debug/CornersView.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `static let shared` (line 236); called from `App/ContentView.swift`, `Backend/Artwork/Covers.swift`, `Backend/Create/CreateService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/CornersView.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var albumIDs: [String]` (line 238); called from `Backend/Create/SocialSongFinder.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`
- LibraryState: `var albums: [String: LocalAlbum]` (line 239); called from `Backend/Create/SocialSongFinder.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryStateAlbums.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/PinHistoryView.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var songs: [String: MediaItem]` (line 240); called from `Backend/Artwork/Covers.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Debug/CornersView.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var kept: [String: MediaItem]` (line 241); called from `Backend/Artwork/Covers.swift`, `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryPins.swift`, `Views/NowPlaying/UpNextList.swift`
- LibraryState: `var versions: [String: Int]` (line 242); called from `Backend/History/HistoryStore.swift`, `Backend/Library/MediaLibrary.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/OnlineArtistView.swift`
- LibraryState: `var listVersion: Int` (line 243); called from `Backend/Create/CreateService.swift`
- LibraryState: `var contentVersion: Int` (line 244); called from `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var renamed: [String: String]` (line 245); called from `Views/Album/LocalAlbumView.swift`, `Views/History/PlaylistHistoryView.swift`
- LibraryState: `var favorites: Set<String>` (line 246); called from `Backend/Create/CreateService.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryState: `var favoriteOrder: [String]` (line 247); called from no caller found
- LibraryState: `var playlistIDs: [String]` (line 248); called from `Backend/History/HistoryStore.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/PlaylistsView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryState: `var playlistNames: [String: String]` (line 249); called from `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`
- LibraryState: `var playlists: [String: [String]]` (line 250); called from `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/PlaylistStore.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryHome.swift`
- LibraryState: `var downloads: [String: OfflineDownloadManager.JobProgress]` (line 251); called from `Backend/State/LibraryMirrors.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryState: `var queue: [String]` (line 252); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/UpNextList.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `var queuePosition: Int` (line 253); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/UpNextList.swift`
- LibraryState: `var refreshes: Int` (line 254); called from `Views/QueueTab/QueueFileRows.swift`
- LibraryState: `var downloadBatches: Int` (line 255); called from `App/ContentView.swift`, `Views/QueueTab/QueueTabView.swift`
- LibraryState: `var albumIndexes: Int` (line 256); called from no caller found
- LibraryState: `var mergeRecords: [DatabaseStore.MergeRecord]` (line 257); called from `Views/Album/AlbumMergerView.swift`
- LibraryState: `init(writer: LibraryWriter)` (line 268); called from `Backend/Artwork/Covers.swift`, `Backend/Create/CreateService.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LibraryView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `func resolve(_ albumID: String) -> String` (line 272); called from `Views/Album/AlbumEditPanel.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`
- LibraryState: `func album(_ id: String) -> LocalAlbum?` (line 276); called from `App/ContentView.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Search/AlbumFactsStore.swift`, `Debug/CornersView.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/ArtistPhotoView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArchiveView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `func song(_ id: String) -> MediaItem?` (line 280); called from `App/ContentView.swift`, `Backend/Artwork/Covers.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/CornersView.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackDestination.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`, `Views/Settings/TrimManagerView.swift`, `Views/Stats/RadioView.swift`
- LibraryState: `func override(for item: MediaItem) -> DatabaseStore.TagOverride?` (line 284); called from `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`
- LibraryState: `func version(of albumID: String) -> Int` (line 288); called from `Backend/Create/SocialSongFinder.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/LibraryListsView.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchView.swift`
- LibraryState: `func holdingAlbum(ofSong songID: String) -> LocalAlbum?` (line 292); called from `Backend/State/LibraryStateAlbums.swift`, `Views/NowPlaying/TrackDestination.swift`
- LibraryState: `func holds(key: String) -> Bool` (line 296); called from `Backend/History/HistoryStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryStateShown.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/Search/SearchView.swift`
- LibraryState: `func isFavorite(_ songID: String) -> Bool` (line 300); called from `Backend/State/LibraryStateShown.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`
- LibraryState: `var favoriteSongs: [MediaItem]` (line 304); called from `Backend/Create/CreateService.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryHome.swift`, `Views/Library/PlaylistsView.swift`
- LibraryState: `func playlistSongs(_ id: String) -> [MediaItem]` (line 318); called from `Views/Library/LibraryHome.swift`, `Views/Library/LibraryPins.swift`, `Views/Library/PinHistoryView.swift`, `Views/Library/PlaylistsView.swift`
- LibraryState: `var nowPlaying: MediaItem?` (line 322); called from `App/ContentView.swift`, `Backend/State/LibraryStateShown.swift`, `Debug/CornersView.swift`, `Views/Library/LibraryHome.swift`, `Views/NowPlaying/NowPlayingView.swift`
- LibraryState: `func applyHistory(_ change: PlaylistHistoryChange) async -> Bool` (line 326); called from `Backend/History/HistoryStore.swift`, `Backend/Library/PlaylistStore.swift`
- LibraryState: `func apply(_ change: LibraryChange, reported: Bool = true)` (line 330); called from `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryMirrors.swift`, `Debug/LibraryWriteProbes.swift`, `Views/Album/AlbumDetailView.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumMergerView.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Album/TagEditorPopoverView.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/LibraryAlbumOrdering.swift`, `Views/Library/LocalArtistCatalogView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PlaylistsView.swift`, `Views/MCUIHost/BackroomAccessories.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/NowPlaying/PlaybackMenuContent.swift`, `Views/NowPlaying/QueueListView.swift`, `Views/NowPlaying/TrackInfoPopoverView.swift`, `Views/Search/SearchView.swift`
- LibraryState: `func watch(_ signal: Signal, _ action: () -> Bool)` (line 433); called from `App/ContentView.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Library/FavoritesStore.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlaylistStore.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryMirrors.swift`, `Backend/State/LibraryShelf.swift`, `Views/Album/LocalAlbumView.swift`, `Views/QueueTab/QueueTabView.swift`

### Loose ends

- `App/BackroomApp.swift` (1): LibraryMirrors
- `App/ContentView.swift` (3): HomePage, LocalSearchIndex, OfflineDownloadManager
- `Backend/Albums/AlbumMergeSuggestions.swift` (1): ArtistCredits
- `Backend/Albums/AlbumQuality.swift` (1): DatabaseStore
- `Backend/Albums/AlbumVersions.swift` (2): AlbumEditionKey, LibraryAlbumIndex
- `Backend/Artwork/ArtworkStore.swift` (5): ArtistCredits, DatabaseStore, DatabaseStore.StoredEntry, LibraryScanner, MediaLibrary
- `Backend/Artwork/BakeSelfTest.swift` (1): DatabaseStore
- `Backend/AudioFiles/SilenceTrimmer.swift` (1): LibraryScanner
- `Backend/Clean/CleanPipeline.swift` (2): DatabaseStore, OfflineDownloadManager
- `Backend/Create/CreateService.swift` (2): OfflineDownloadManager, PlayHistoryStore
- `Backend/Downloads/AutoLibraryDownloader.swift` (2): MediaLibrary, OfflineDownloadManager
- `Backend/Downloads/Downloads.swift` (1): OfflineDownloadManager
- `Backend/Duplicates/DuplicateLibrary.swift` (3): DatabaseStore, LibraryScanner, MediaLibrary
- `Backend/Duplicates/SongCopies.swift` (1): MediaLibrary
- `Backend/History/HistoryStore.swift` (3): DatabaseStore, PlayHistoryEntry, UserPlaylist
- `Backend/History/SessionRecorder.swift` (1): UserPlaylist
- `Backend/Lyrics/LyricsService.swift` (2): DatabaseStore, MediaLibrary
- `Backend/Models/SourceState.swift` (2): DatabaseStore, OfflineDownloadManager
- `Backend/Playback/MusicBackend.swift` (2): LibraryMirrors, LibraryScanner
- `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` (2): AlbumEditionKey, OfflineDownloadManager
- `Backend/Playback/PlaybackCoordinator+StreamURL.swift` (1): OfflineDownloadManager
- `Backend/Playback/PlaybackCoordinator.swift` (3): MediaLibrary, PlayCount, PlayHistoryStore
- `Backend/Playback/PlaybackSessionStore.swift` (1): DatabaseStore
- `Backend/Search/AlbumFactsStore.swift` (1): DatabaseStore
- `Backend/Search/ArtistAlbumIndex.swift` (1): AlbumEditionKey
- `Backend/Search/SearchProvider.swift` (2): AlbumEditionKey, LibraryAlbumIndex
- `Backend/Store/AppDataRegistry.swift` (2): DatabaseStore, FavoritesFile
- `Backend/Store/LibraryFirstScreen.swift` (1): MediaLibrary
- `Backend/Store/SavedFile.swift` (1): DatabaseStore
- `Backend/Support/DebugSnapshot.swift` (1): DatabaseStore
- `Backend/Support/KeychainStore.swift` (1): DatabaseStore
- `Backend/Support/StorageBreakdown.swift` (1): LibraryScanner
- `Backend/Tracker/TrackerRules.swift` (1): OfflineDownloadManager
- `Core/SongState/SongState.swift` (1): SongKey
- `Core/Support/NamedScreen.swift` (1): HomePage
- `Debug/FreezeLog.swift` (1): DatabaseStore
- `Debug/LaunchHooks.swift` (1): MediaLibrary
- `Debug/LibraryWriteProbes.swift` (4): FavoritesFile, LibraryShelf, SavedRead, UserPlaylist
- `Debug/ScreenLaunch.swift` (1): MediaLibrary
- `Views/Album/AlbumActionMenu.swift` (6): DatabaseStore, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, MediaLibrary, OfflineDownloadManager
- `Views/Album/AlbumActionRow.swift` (1): OfflineDownloadManager
- `Views/Album/AlbumDetailView.swift` (3): ArtistCredits, LibraryPin, OfflineDownloadManager
- `Views/Album/AlbumEditPanel.swift` (1): DatabaseStore
- `Views/Album/AlbumMergerView.swift` (2): DatabaseStore, MediaLibrary
- `Views/Album/AlbumRowDownloads.swift` (1): OfflineDownloadManager
- `Views/Album/LocalAlbumView.swift` (6): AlbumLookup, LibraryPin, LibraryScanner, MediaLibrary, MediaLibrary.DuplicateCopy, OfflineDownloadManager
- `Views/Album/OnlineAlbumView.swift` (4): ArtistCredits, DatabaseStore, MediaLibrary, OfflineDownloadManager
- `Views/Album/TagEditorPopoverView.swift` (1): DatabaseStore
- `Views/Artist/LocalArtistSections.swift` (1): ArtistCredits
- `Views/History/HistorySessionPlays.swift` (2): PlayHistoryEntry, PlayHistoryStore
- `Views/History/SessionDetailView.swift` (2): PlayCount, PlayHistoryStore
- `Views/Library/LibraryAlbumOrdering.swift` (9): AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, CoverColors, PlayHistoryStore
- `Views/Library/LibraryHome.swift` (5): LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, MediaLibrary
- `Views/Library/LibraryListsView.swift` (11): AlbumOrder, AlbumSort, AlbumSortChoice, CoverColors, LibraryArtistRow, LibraryLists, LibrarySongSort, MediaLibrary, OfflineDownloadManager, PlayHistoryStore, VersionedMemo
- `Views/Library/LibraryPins.swift` (3): LibraryPin, LibraryPinList, MediaLibrary
- `Views/Library/LibraryView.swift` (4): HomePage, HomePage.TopButton, MediaLibrary, MusicFolderWatch
- `Views/Library/LocalArtistCatalogView.swift` (2): ArtistCredits, OfflineDownloadManager
- `Views/Library/OnlinePlaylistView.swift` (2): DatabaseStore, OfflineDownloadManager
- `Views/Library/PinHistoryView.swift` (3): LibraryPin, LibraryPinList, MediaLibrary
- `Views/Library/PlaylistsView.swift` (1): LibraryPin
- `Views/NowPlaying/NativeNowPlaying.swift` (1): PlayHistoryStore
- `Views/NowPlaying/NowPlayingView.swift` (1): PlayHistoryEntry
- `Views/NowPlaying/PlaybackMenuContent.swift` (1): DatabaseStore
- `Views/NowPlaying/QueueListView.swift` (1): PlayHistoryEntry
- `Views/NowPlaying/TrackDestination.swift` (1): MediaLibrary
- `Views/NowPlaying/TrackInfoPopoverView.swift` (1): DatabaseStore
- `Views/QueueTab/QueueFileRows.swift` (4): DatabaseStore, LibraryScanner, LibraryScanner.ArchivedAudioFile, MediaLibrary
- `Views/QueueTab/QueueTabView.swift` (2): OfflineDownloadManager, OfflineDownloadManager.PendingBatch
- `Views/Search/SearchGenres.swift` (1): VersionedMemo
- `Views/Search/SearchView.swift` (5): DatabaseStore, LibrarySearch.Hit, LocalSearchIndex, MediaLibrary, OfflineDownloadManager
- `Views/Settings/ArchiveView.swift` (4): ArchiveTitle, LibraryScanner, LibraryScanner.ArchivedAudioFile, MediaLibrary
- `Views/Settings/ArtworkManagerView.swift` (1): MediaLibrary
- `Views/Settings/BackendSettingsView.swift` (2): LibraryScanner, MediaLibrary
- `Views/Settings/DirectoryListingView.swift` (3): DatabaseStore, LibraryScanner, SongKey
- `Views/Settings/TrimManagerView.swift` (3): DatabaseStore, DatabaseStore.SilenceCacheEntry, MediaLibrary
- `Views/Shared/StatsLook.swift` (1): PlayCount
- `Views/Shared/UniversalButton.swift` (1): PageDotsPlacement
- `Views/Social/SocialProfile.swift` (2): HomePage, HomePage.TopButton
- `Views/Social/SocialView.swift` (1): HomePage
- `Views/Stats/RadioView.swift` (8): MediaLibrary, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow
- `Views/Stats/StatsGraph.swift` (3): PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.StatsWindow
- `Views/Stats/StatsPageDots.swift` (1): PageDotsPlacement
- `Views/Trackers/ArtistCatalogRegroup.swift` (1): OfflineDownloadManager
- `Views/Trackers/ArtistCatalogView.swift` (2): DatabaseStore, OfflineDownloadManager
- `Views/Trackers/TrackerSongs.swift` (2): DatabaseStore, OfflineDownloadManager

## Covers

Front door `Backroom/Backend/Artwork/Covers.swift`; folders `Backroom/Backend/Artwork`, `Backroom/Core/Artwork`: which picture a song shows and the picture itself (cache writer).

Loose ends: 39 (15 of them in screen files, 26 files).

### Front door

Types: CoverPicture, Covers

Used by 25 files: `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Modules/ModuleRegistry.swift`, `Backend/Playback/MusicBackend.swift`, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`, `Backend/Search/SearchService.swift`, `Views/Album/AlbumBackdrop.swift`, `Views/Album/AlbumDrawClock.swift`, `Views/Album/AlbumZoomPush.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/FlightVideo.swift`, `Views/NowPlaying/NativeMorphDriver.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/Settings/BackendSettingsView.swift`, `Views/Shared/AnimatedCover.swift`, `Views/Shared/ArtworkView.swift`, `Views/Shared/AvatarImage.swift`, `Views/Social/SongShareSheet.swift`, `Vitrine/VitrineNowPlayingAdapter.swift`

- CoverPicture: `let payload: ImagePayload` (line 6); called from `Views/Artist/OnlineArtistView.swift`, `Views/Shared/ArtworkView.swift`
- CoverPicture: `init?(_ payload: ImagePayload?)` (line 8); called from `App/BackroomApp.swift`, `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Modules/ModuleRegistry.swift`, `Backend/Playback/MusicBackend.swift`, `Backend/Search/SearchService.swift`, `Views/Album/AlbumBackdrop.swift`, `Views/Album/AlbumZoomPush.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/FlightVideo.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/Shared/AnimatedCover.swift`, `Views/Shared/ArtworkView.swift`
- Covers: `static func shown(for song: MediaItem, audioGone: Bool? = nil) -> SongCover.Shown` (line 16); called from `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/PlaylistsView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/Settings/BackendSettingsView.swift`, `Views/Shared/AnimatedCover.swift`, `Views/Shared/ArtworkView.swift`
- Covers: `nonisolated static func listCover(_ songs: [MediaItem]) -> URL?` (line 21); called from `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Library/FavoritesView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/Library/PlaylistsView.swift`
- Covers: `nonisolated static func pixels(points: CGFloat) -> Int` (line 25); called from `App/ContentView.swift`, `Backend/Search/SearchService.swift`, `Views/Album/AlbumBackdrop.swift`, `Views/Album/AlbumDrawClock.swift`, `Views/Album/AlbumZoomPush.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Shared/ArtworkView.swift`, `Views/Shared/AvatarImage.swift`, `Views/Social/SongShareSheet.swift`, `Vitrine/VitrineNowPlayingAdapter.swift`
- Covers: `nonisolated static func image(_ url: URL?, pixels: Int) -> CoverPicture?` (line 29); called from `App/ContentView.swift`, `Views/Album/AlbumBackdrop.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/NowPlaying/NativeMorphDriver.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/Shared/AnimatedCover.swift`, `Views/Shared/ArtworkView.swift`, `Views/Shared/AvatarImage.swift`, `Vitrine/VitrineNowPlayingAdapter.swift`
- Covers: `nonisolated static func has(_ url: URL, pixels: Int) -> Bool` (line 37); called from `Views/Album/AlbumDrawClock.swift`, `Views/Shared/ArtworkView.swift`
- Covers: `static func load(_ url: URL?, pixels: Int, keepsOnDisk: Bool = false) async -> CoverPicture?` (line 44); called from `App/ContentView.swift`, `Backend/Search/SearchService.swift`, `Views/Album/AlbumBackdrop.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/Library/OnlinePlaylistView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/Shared/ArtworkView.swift`, `Views/Shared/AvatarImage.swift`, `Views/Social/SongShareSheet.swift`, `Vitrine/VitrineNowPlayingAdapter.swift`
- Covers: `static func prefetch(_ urls: [URL], pixels: Int, inOrder: Bool = false) async` (line 53); called from `App/BackroomApp.swift`, `Backend/Search/SearchService.swift`, `Views/Album/AlbumZoomPush.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Vitrine/VitrineNowPlayingAdapter.swift`
- Covers: `nonisolated static func madeNow(_ key: String, pixels: Int) -> CoverPicture?` (line 70); called from `Views/Album/AlbumBackdrop.swift`
- Covers: `nonisolated static func made(_ key: String, pixels: Int, make: () async -> CoverPicture?) async -> CoverPicture?` (line 74); called from `Views/Album/AlbumBackdrop.swift`, `Views/Shared/ArtworkView.swift`
- Covers: `static func motion(for song: MediaItem) async -> URL?` (line 125); called from `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Playback/MusicBackend.swift`, `Views/NowPlaying/NativeMorphDriver.swift`, `Views/Settings/BackendSettingsView.swift`
- Covers: `static func motionNow(for song: MediaItem) -> URL?` (line 130); called from `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Playback/MusicBackend.swift`
- Covers: `static func lockScreenMotion(for song: MediaItem) -> MPMediaItemAnimatedArtwork?` (line 134); called from `Backend/Playback/MusicBackend.swift`
- Covers: `static func albumMotion(albumTitle: String, artist: String, type: String = "square", storeID: String? = nil) async -> URL?` (line 138); called from `Views/NowPlaying/NowPlayingView.swift`, `Views/Shared/AnimatedCover.swift`
- Covers: `static func albumMotionNow(albumTitle: String, artist: String, type: String = "square") -> URL?` (line 142); called from `Views/NowPlaying/FlightVideo.swift`, `Views/NowPlaying/NativeMorphDriver.swift`, `Views/NowPlaying/NowPlayingView.swift`, `Views/Shared/AnimatedCover.swift`
- Covers: `static func forgetMotion(moduleID: String, servedMotion: Bool?)` (line 146); called from `Backend/Modules/ModuleRegistry.swift`
- Covers: `static func forgetMotionMisses()` (line 150); called from `Backend/Modules/ModuleRegistry.swift`
- Covers: `nonisolated static func sweepMotionFiles() async` (line 154); called from `App/BackroomApp.swift`

### Loose ends

- `App/BackroomApp.swift` (1): BakeSelfTest
- `Backend/Library/DatabaseStore.swift` (2): ArtworkLimits, ArtworkStore
- `Backend/Library/LibraryScanner.swift` (1): ArtworkStore
- `Backend/Library/MediaLibrary.swift` (1): ArtworkStore
- `Backend/Library/OfflineDownloadManager.swift` (1): ArtworkStore
- `Backend/Library/PlayHistoryStore.swift` (1): ArtworkStore
- `Backend/Lyrics/LyricLockScreenService.swift` (2): ArtworkDiary, LyricVideoStore
- `Backend/Playback/MusicBackend.swift` (2): LockScreenSlot, LyricVideoStore
- `Backend/Playback/NowPlayingArtwork.swift` (2): ArtworkStore, SongCover
- `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` (1): SongCover
- `Backend/Playback/PlaybackCoordinator.swift` (2): ArtworkDiary, LyricVideoStore
- `Backend/Playback/RangedDownload.swift` (1): ArtworkDownload
- `Backend/Search/AlbumFactsStore.swift` (1): ArtworkStore
- `Backend/Search/ArtistPhotos.swift` (2): ArtworkDownload, ArtworkLimits
- `Backend/Search/SearchProvider.swift` (2): ArtworkDownload, ArtworkLimits
- `Backend/Store/ImageStore.swift` (2): ArtworkDownload, ArtworkLimits
- `Views/Album/AlbumEditPanel.swift` (2): ArtworkLimits, ArtworkStore
- `Views/Library/LibraryAlbumOrdering.swift` (1): ArtworkStore
- `Views/MCUIHost/BackroomController.swift` (1): SongCover
- `Views/NowPlaying/AppleBackdropView.swift` (1): ArtworkStore
- `Views/QueueTab/QueueFileRows.swift` (2): ArtworkStore, ArtworkStore.AlbumArtworkOptions
- `Views/Settings/ArchiveView.swift` (1): ArtworkStore
- `Views/Settings/ArtworkManagerView.swift` (3): ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.DiscArtworkOptions
- `Views/Settings/SettingRow.swift` (1): SongCover.Art
- `Views/Shared/ArtworkView.swift` (2): SongCover, SongCover.Art
- `Views/Shared/StatsLook.swift` (1): SongCover.Art

Not seen by the map (written by hand in `docs/API.md`):

- the views' own retry loops around Covers.load move to CacheMisses in a later slice: ArtworkView (4 tries), ArtworkLoader.uiImage (3 tries), ContentView's music-bar art (20 tries).
- ArtworkLoader (Views/Shared/ArtworkView.swift) still loads the full-size cover and bakes the bar picture in a screen file; it moves behind Covers.
- a moving cover is picked two ways: by song (Covers.motion, motionNow) and by album title and artist (Covers.albumMotion, albumMotionNow). Now Playing's tall cover (NowPlayingView), the flight video (FlightVideo, NativeMorphDriver) and AnimatedCover still pick by title and artist though they have a song: the open Blue/Green self-titled bug. They move to the song path in their own commit; albumMotion stays for album pages and should be keyed by album id where one exists.

## Cache

Front door `Backroom/Backend/Store/Cache.swift`; folders `Backroom/Backend/Store`: keeps, reads, expires and throws away fetched answers, and remembers misses; a miss waits through CacheMisses (Core/Shared/StoreLookup.swift, beside StoreLookup), never a store's own tried set (cache writer).

Loose ends: 79 (11 of them in screen files, 35 files).

### Front door

Types: Store, StoreGone, StoreKey, StoreLoad, StoreOrigin, StorePersistence, StorePolicy, StoreRestore

Used by 18 files: `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Search/SavedMatches.swift`, `Backend/Search/SearchService.swift`, `Backend/Store/StoreDisk.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`

- StoreKey: `var fileName: String` (line 4); called from `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Store/StoreDisk.swift`
- String: `var fileName: String` (line 8); called from `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Store/StoreDisk.swift`
- StorePolicy: `var name: String` (line 12); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Search/SearchService.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- StorePolicy: `var version: Int` (line 13); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Search/SearchService.swift`, `Backend/Store/StoreDisk.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- StorePolicy: `var memoryLimit: Int` (line 14); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Search/SearchService.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- StorePolicy: `var isFresh: (Value, TimeInterval) -> Bool` (line 15); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Create/SocialSongFinder.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Search/SearchService.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- StorePolicy: `var shouldSave: (Value) -> Bool` (line 16); called from `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SearchService.swift`
- StorePolicy: `var discardAfter: TimeInterval` (line 17); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Library/CoverColors.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Store/StoreDisk.swift`
- StorePolicy: `var persistence: StorePersistence` (line 18); called from `Backend/Lyrics/LyricsService.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/SearchService.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- StoreRestore: `var value: Value?` (line 37); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SavedMatches.swift`, `Backend/Search/SearchService.swift`, `Backend/Store/StoreDisk.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- StoreLoad: `private(set) var current: Value?` (line 45); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SearchService.swift`, `Backend/Support/StorageBreakdown.swift`
- StoreLoad: `func publish(_ value: Value)` (line 50); called from `Backend/Search/SearchService.swift`
- Store: `init(_ policy: StorePolicy<Value>, directory: URL? = nil)` (line 76); called from `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Search/SavedMatches.swift`, `Backend/Search/SearchService.swift`, `Backend/Store/StoreDisk.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- Store: `func cached(_ key: Key) -> StoreLookup<Value>` (line 92); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SearchService.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- Store: `func peek(_ key: Key) -> StoreLookup<Value>` (line 98); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Search/SearchService.swift`, `Views/Artist/LocalArtistSections.swift`
- Store: `func isLoading(_ key: Key) -> Bool` (line 108); called from `Backend/Lyrics/LyricsService.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/PlaybackResolver.swift`
- Store: `func value(_ key: Key, subject: String? = nil, onUpdate: ((Value) -> Void)? = nil, load: (StoreLoad<Value>) async throws -> Value) async throws -> Value` (line 112); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SavedMatches.swift`, `Backend/Search/SearchService.swift`, `Backend/Store/StoreDisk.swift`, `Backend/Support/StorageBreakdown.swift`, `Views/Artist/LocalArtistSections.swift`
- Store: `func answer(_ key: Key, subject: String? = nil, onUpdate: ((Value) -> Void)? = nil, load: (StoreLoad<Value>) async throws -> Value) async throws -> (value: Value, origin: StoreOrigin)` (line 119); called from `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/ArtistPhotos.swift`
- Store: `func restore(_ key: Key) async -> Value?` (line 139); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Library/CoverColors.swift`
- Store: `func restoring(_ key: Key) async -> StoreRestore<Value>` (line 143); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Artwork/AnimatedArtworkService.swift`
- Store: `func put(_ value: Value, for key: Key)` (line 158); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Library/CoverColors.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/SavedMatches.swift`, `Backend/Search/SearchService.swift`, `Views/Artist/LocalArtistSections.swift`
- Store: `func invalidate(_ key: Key)` (line 171); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Lyrics/LyricLookup.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Support/StorageBreakdown.swift`
- Store: `func invalidateAll()` (line 180); called from `Backend/Artwork/AnimatedArtworkService.swift`

### Loose ends

- `App/BackroomApp.swift` (1): AppDataRegistry
- `Backend/Artwork/ArtworkCache.swift` (5): ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore
- `Backend/Artwork/ArtworkStore.swift` (3): ImageStore, SavedFile, SavedFiles
- `Backend/Artwork/Covers.swift` (5): ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore
- `Backend/Artwork/LyricVideoRenderer.swift` (1): ImageStore
- `Backend/Artwork/LyricVideoStore.swift` (1): ImageStore
- `Backend/Clean/CleanLibrary.swift` (1): SavedFile
- `Backend/Create/OwnAvatar.swift` (1): ImageStore
- `Backend/History/HistoryChunks.swift` (2): SavedFolder, SavedFolder.Read
- `Backend/History/HistoryStore.swift` (4): AppDataRegistry, SavedFile, SavedFolder, SavedFolder.Read
- `Backend/LastFM/ScrobbleService.swift` (1): SavedFile
- `Backend/Library/CoverColors.swift` (1): ImageStore
- `Backend/Library/DatabaseStore.swift` (4): AppDataFile, AppDataRegistry, SavedFile, SavedFileFormat
- `Backend/Library/FavoritesStore.swift` (3): SavedFileFormat, SavedFileUnreadable, SavedMoveLog
- `Backend/Library/LibraryScanner.swift` (4): AppDataRegistry, ImageStore, SavedFiles, SavedFolder
- `Backend/Library/MediaLibrary.swift` (1): LibraryFirstScreen
- `Backend/Library/OfflineDownloadManager.swift` (2): SavedFile, SavedMoveLog
- `Backend/Library/PlayHistoryStore.swift` (1): SavedFile
- `Backend/Lyrics/LyricsService.swift` (3): SavedFile, SavedFolder, SavedMoveLog
- `Backend/Modules/ModuleRegistry.swift` (1): SavedFile
- `Backend/Playback/NowPlayingArtwork.swift` (6): ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore
- `Backend/Playback/PlaybackSessionStore.swift` (2): SavedFile, SavedMoveLog
- `Backend/Search/AlbumFactsStore.swift` (2): SavedFile, SavedMoveLog
- `Backend/Search/ArtistPhotos.swift` (1): ImageStore
- `Backend/Search/SearchProvider.swift` (1): ImageStore
- `Backend/Settings/FileDefaults.swift` (3): SavedFile, SavedFileFormat, SavedFileUnreadable
- `Backend/State/LibraryShelf.swift` (2): SavedFile, SavedFileFormat
- `Backend/Support/KeychainStore.swift` (4): AppDataRegistry, CredentialsFile, SavedFile, SavedFiles
- `Backend/Support/WorkActivity.swift` (1): ImageStore
- `Debug/LibraryWriteProbes.swift` (1): SavedFileFormat
- `Views/Album/AlbumEditPanel.swift` (1): ImageStore
- `Views/Artist/OnlineArtistView.swift` (5): ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore
- `Views/Library/LibraryPins.swift` (1): SavedFile
- `Views/NowPlaying/AppleBackdropView.swift` (3): ImageKey, ImagePayload, ImageStore
- `Views/Shared/ArtworkView.swift` (1): ImagePayload

## Threads

Front door `Backroom/Backend/Work/Work.swift`; folders `Backroom/Backend/Work`, `Backroom/Core/Work`: work off the main thread, and late answers dropped (threads writer).

Loose ends: 23 (2 of them in screen files, 23 files).

### Front door

Types: MainQueueFilePresenter, Work, Work.DeadlinePassed, Work.Lane, Work.Latch

Used by 82 files: `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/Covers.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/AudioFiles/SilenceTrimmer.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/Create/OwnAvatar.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Duplicates/DuplicateLibrary.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/MusicFolderWatch.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Modules/ModuleSearchFanout.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Playback/DeadLinkRecovery.swift`, `Backend/Playback/NetworkPath.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/PreloadStore.swift`, `Backend/Playback/StreamAssetLoader.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SearchService.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/Cache.swift`, `Backend/Store/ImageStore.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/CornersView.swift`, `Debug/FreezeLog.swift`, `Debug/LaunchHooks.swift`, `Debug/ScreenPictureSections.swift`, `Debug/ScreenPictures.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumLight.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/HistorySessionPlays.swift`, `Views/History/LibraryChangesView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/AirPlayRoutePicker.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/NowPlaying/BackdropEngine.swift`, `Views/NowPlaying/NowPlayingProgressBars.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchGenres.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArtworkManagerView.swift`, `Views/Settings/ImportLibraryView.swift`, `Views/Shared/UniversalButton.swift`, `Views/Stats/RadioView.swift`, `Views/Trackers/ArtistCatalogRegroup.swift`, `Views/Trackers/ArtistCatalogView.swift`, `Views/Trackers/TrackerSongs.swift`, `Vitrine/VitrineFullscreenPlayer.swift`

- Work: `static let io` (line 7); called from `App/ContentView.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/Cache.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Debug/ScreenPictureSections.swift`, `Debug/ScreenPictures.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`
- Work.Latch: `func signal()` (line 12); called from `App/BackroomApp.swift`, `Backend/State/LibraryState.swift`
- Work.Latch: `func take() -> Bool` (line 16); called from `App/BackroomApp.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Debug/ScreenPictures.swift`
- Work.Latch: `func wait(seconds: Double) -> Bool` (line 20); called from `App/BackroomApp.swift`
- Work.Lane: `let queue: DispatchQueue` (line 26); called from `App/ContentView.swift`, `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Playback/NetworkPath.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/StreamAssetLoader.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/ImageStore.swift`, `Debug/LaunchHooks.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/BackdropEngine.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
- Work.Lane: `init(_ label: String)` (line 29); called from `App/BackroomApp.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/Covers.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Create/CreateService.swift`, `Backend/Create/OwnAvatar.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/StreamAssetLoader.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/SearchService.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/Cache.swift`, `Backend/Store/ImageStore.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/LaunchHooks.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumLight.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/AirPlayRoutePicker.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/NowPlaying/BackdropEngine.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArtworkManagerView.swift`, `Views/Shared/UniversalButton.swift`, `Views/Stats/RadioView.swift`
- Work.Lane: `var isCurrent: Bool` (line 34); called from `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/Stats/RadioView.swift`
- Work.Lane: `func write( _ body: () -> Void, file: StaticString = #fileID, line: UInt = #line )` (line 38); called from `App/BackroomApp.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/AudioFiles/SilenceTrimmer.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/History/HistoryStore.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/State/LibraryState.swift`, `Backend/Store/Cache.swift`, `Backend/Store/ImageStore.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Debug/CornersView.swift`, `Debug/FreezeLog.swift`, `Debug/LaunchHooks.swift`, `Debug/ScreenPictures.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`, `Views/Search/SearchView.swift`
- Work.Lane: `func read<T: Sendable>(_ body: () -> T) async -> T` (line 55); called from `Backend/Albums/AlbumQuality.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/Duplicates/DuplicateLibrary.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Store/Cache.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Debug/ScreenPictureSections.swift`, `Views/QueueTab/QueueFileRows.swift`
- Work.Lane: `func flush() async` (line 61); called from `Backend/History/HistoryStore.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/State/LibraryState.swift`, `Views/NowPlaying/TransitionFrameCapture.swift`
- Work.Lane: `func flushBlocking()` (line 65); called from `App/ContentView.swift`
- Work: `static func background<T: Sendable>( _ priority: TaskPriority = .userInitiated, _ body: () async -> T ) async -> T` (line 71); called from `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/Covers.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/AudioFiles/SilenceTrimmer.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/OwnAvatar.swift`, `Backend/Duplicates/DuplicateLibrary.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/PreloadStore.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/CornersView.swift`, `Debug/FreezeLog.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/HistorySessionPlays.swift`, `Views/History/LibraryChangesView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchGenres.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArtworkManagerView.swift`, `Views/Settings/ImportLibraryView.swift`, `Views/Shared/UniversalButton.swift`, `Views/Stats/RadioView.swift`, `Views/Trackers/ArtistCatalogView.swift`, `Views/Trackers/TrackerSongs.swift`, `Vitrine/VitrineFullscreenPlayer.swift`
- Work: `static func background<T: Sendable>( _ priority: TaskPriority = .userInitiated, _ body: () async throws -> T ) async throws -> T` (line 80); called from `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/Covers.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/AudioFiles/SilenceTrimmer.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/OwnAvatar.swift`, `Backend/Duplicates/DuplicateLibrary.swift`, `Backend/History/HistoryStore.swift`, `Backend/History/SessionPlaceFinder.swift`, `Backend/History/SessionRecorder.swift`, `Backend/Import/LibraryImporter.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Playback/AudioEnvelope.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/PreloadStore.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/CornersView.swift`, `Debug/FreezeLog.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/HistorySessionPlays.swift`, `Views/History/LibraryChangesView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/NowPlaying/AppleBackdropView.swift`, `Views/QueueTab/QueueFileRows.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchGenres.swift`, `Views/Search/SearchView.swift`, `Views/Settings/ArtworkManagerView.swift`, `Views/Settings/ImportLibraryView.swift`, `Views/Shared/UniversalButton.swift`, `Views/Stats/RadioView.swift`, `Views/Trackers/ArtistCatalogView.swift`, `Views/Trackers/TrackerSongs.swift`, `Vitrine/VitrineFullscreenPlayer.swift`
- Work: `static var main: DispatchQueue` (line 89); called from `App/BackroomApp.swift`, `App/ContentView.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/Covers.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Lyrics/LyricLockScreenService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Playback/DeadLinkRecovery.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Debug/LaunchHooks.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/LibraryChangesView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/Search/PullDownToOpen.swift`
- Work: `static func onMain(_ body: () -> Void)` (line 91); called from `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Playback/NetworkPath.swift`, `Views/Album/AlbumLight.swift`, `Views/NowPlaying/AirPlayRoutePicker.swift`, `Views/NowPlaying/NowPlayingProgressBars.swift`, `Views/Search/PullDownToOpen.swift`, `Views/Search/SearchView.swift`, `Views/Shared/UniversalButton.swift`, `Views/Trackers/ArtistCatalogView.swift`
- Work: `static func deadline<T: Sendable>( _ limit: Duration, _ body: () async throws -> T ) async throws -> T` (line 97); called from `App/ContentView.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Create/CreateService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Modules/ModuleSearchFanout.swift`, `Backend/Search/SearchService.swift`
- Work: `static func value<T: Sendable>(of task: Task<T, Never>, within limit: Duration) async -> T?` (line 113); called from `App/ContentView.swift`, `Backend/Albums/AlbumQuality.swift`, `Backend/Albums/AlbumVersions.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/Covers.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/Artwork/LyricVideoStore.swift`, `Backend/Clean/CleanAudio.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Create/CreateService.swift`, `Backend/History/HistoryStore.swift`, `Backend/Library/CoverColors.swift`, `Backend/Library/DatabaseStore.swift`, `Backend/Library/MediaLibrary.swift`, `Backend/Library/OfflineDownloadManager.swift`, `Backend/Library/PlayHistoryStore.swift`, `Backend/Lyrics/LyricsService.swift`, `Backend/Modules/ModuleEngine.swift`, `Backend/Playback/NetworkPath.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/Playback/StreamAssetLoader.swift`, `Backend/Search/AlbumFactsStore.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift`, `Backend/Search/ArtistPhotos.swift`, `Backend/Search/SearchService.swift`, `Backend/Store/Cache.swift`, `Backend/Store/ImageStore.swift`, `Backend/Store/LibraryFirstScreen.swift`, `Backend/Store/SavedFile.swift`, `Backend/Store/SavedFolder.swift`, `Backend/Support/StorageBreakdown.swift`, `Debug/FreezeLog.swift`, `Debug/LaunchHooks.swift`, `Debug/ScreenPictureSections.swift`, `Views/Album/AlbumEditPanel.swift`, `Views/Album/AlbumLight.swift`, `Views/Artist/LocalArtistSections.swift`, `Views/Artist/OnlineArtistView.swift`, `Views/History/PlaylistHistoryView.swift`, `Views/History/SessionDetailView.swift`, `Views/MCUIHost/MCUIFeed.swift`, `Views/NowPlaying/NowPlayingProgressBars.swift`, `Views/QueueTab/QueueTabView.swift`, `Views/Search/SearchGenres.swift`, `Views/Search/SearchView.swift`, `Views/Stats/RadioView.swift`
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

Loose ends: 10 (4 of them in screen files, 7 files).

### Front door

Types: AlbumDownloads

Used by 12 files: `Backend/Clean/CleanJobs.swift`, `Backend/Clean/CleanPipeline.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Backend/State/LibraryStateShown.swift`, `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumPresentation.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`, `Views/Library/LocalArtistCatalogView.swift`

- AlbumDownloads: `static func isStream(_ item: MediaItem) -> Bool` (line 5); called from `Backend/Downloads/AutoLibraryDownloader.swift`, `Views/Library/LocalArtistCatalogView.swift`
- AlbumDownloads: `static func status(id: String?, isLocal: Bool, skipped: Bool = false) -> TrackDownloadStatus` (line 9); called from `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/OnlineAlbumView.swift`
- AlbumDownloads: `static func statuses(_ items: [MediaItem]) -> [TrackDownloadStatus]` (line 13); called from `Backend/State/LibraryStateShown.swift`, `Views/Album/AlbumRowDownloads.swift`
- AlbumDownloads: `nonisolated static func saved(_ id: String) -> Bool` (line 23); called from `Backend/Clean/CleanPipeline.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumRowDownloads.swift`
- AlbumDownloads: `nonisolated static func isSaved(_ item: MediaItem) -> Bool` (line 27); called from `Backend/Clean/CleanJobs.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumPresentation.swift`
- AlbumDownloads: `nonisolated static func savedFile(for item: MediaItem) -> URL?` (line 31); called from `Backend/Clean/CleanPipeline.swift`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift`, `Views/Album/OnlineAlbumView.swift`
- AlbumDownloads: `static func phase(_ items: [MediaItem]) -> AlbumDownloadPhase` (line 36); called from `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`
- AlbumDownloads: `static func failure(_ items: [MediaItem]) -> String?` (line 40); called from `Backend/Clean/CleanJobs.swift`, `Backend/Clean/CleanPipeline.swift`, `Views/Album/LocalAlbumView.swift`
- AlbumDownloads: `static func fraction(_ items: [MediaItem]) -> Double` (line 44); called from `Views/Album/AlbumActionRow.swift`, `Views/Album/AlbumRowDownloads.swift`, `Views/Album/LocalAlbumView.swift`
- AlbumDownloads: `static func cancel(_ items: [MediaItem])` (line 48); called from `Backend/Clean/CleanPipeline.swift`, `Backend/Downloads/AutoLibraryDownloader.swift`, `Backend/Playback/PlaybackCoordinator.swift`, `Views/Album/AlbumActionRow.swift`, `Views/Album/LocalAlbumView.swift`, `Views/Album/OnlineAlbumView.swift`

### Loose ends

- `Backend/Library/MediaLibrary.swift` (1): DownloadedVideos
- `Backend/Library/OfflineDownloadManager.swift` (4): AutoLibraryDownloader, DownloadPlan, DownloadReuse, DownloadedVideos
- `Backend/Playback/MusicBackend.swift` (1): AutoLibraryDownloader
- `Views/Album/AlbumActionMenu.swift` (1): AutoLibraryDownloader
- `Views/Album/AlbumDetailView.swift` (1): AlbumDownloadSummary
- `Views/Album/AlbumPresentation.swift` (1): DownloadPlan
- `Views/Album/AlbumRowDownloads.swift` (1): AlbumDownloadSummary

## Parked

Not counted:

- Network, Lyrics, History, Import, Search, Modules, Clean, Social, Playback: touched only where one of the five needs it.
