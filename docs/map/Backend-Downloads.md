# Backend-Downloads

Folder `Backroom/Backend/Downloads`: 4 files, 4 types, 42 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Library (11), Core-Downloads (6), Core-Models (4), Backend-State (3), Backend-Settings (2), Backend-Support (1), Backend-Work (1), Core-Library (1), Core-Search (1), Core-Support (1), Views-Album (1).

Its types are used from: Views-Album (6), Backend-Library (5), Backend-Playback (4), Backend-State (3), Backend-Clean (2), Views-Library (2), App (1), Backend-Create (1), Backend-Models (1), Views-QueueTab (1), Views-Search (1), Views-Trackers (1).

## Files

- `Backend/Downloads/AutoLibraryDownloader.swift`: AutoLibraryDownloader
- `Backend/Downloads/Downloads.swift`: AlbumDownloads, AlbumDownloads.Place
- `Backend/Downloads/DownloadsForOthers.swift`: AlbumDownloads (extension)
- `Backend/Downloads/OwnCopies.swift`: OwnCopies

## Types

### AlbumDownloads (enum)

Declared: `Backend/Downloads/Downloads.swift:6`; extended: `Backend/Downloads/DownloadsForOthers.swift:4`

Used by 28 files: `App/ContentView.swift` 1, `Backend/Clean/CleanJobs.swift` 1, `Backend/Clean/CleanPipeline.swift` 3, `Backend/Create/CreateService.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/FavoritesStore.swift` 2, `Backend/Library/LibraryDisk.swift` 1, `Backend/Library/MediaLibrary.swift` 3, `Backend/Models/SourceState.swift` 1, `Backend/Playback/MusicBackend.swift` 1, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 2, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 7, `Backend/Playback/PlaybackCoordinator.swift` 3, `Backend/State/LibraryMirrors.swift` 1, `Backend/State/LibraryState.swift` 3, `Backend/State/LibraryStateShown.swift` 1, `Views/Album/AlbumActionMenu.swift` 5, `Views/Album/AlbumActionRow.swift` 3, `Views/Album/AlbumDetailView.swift` 1, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Album/LocalAlbumView.swift` 10, `Views/Album/OnlineAlbumView.swift` 5, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/OnlinePlaylistView.swift` 2, `Views/QueueTab/QueueTabView.swift` 4, `Views/Search/SearchView.swift` 2, `Views/Trackers/ArtistCatalogView.swift` 2

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AutoLibraryDownloader, DownloadBatchSnapshot, DownloadDestination, DownloadJobSnapshot, DownloadedVideos, LibraryState, LibraryTwin, LocalAlbum, MediaItem, OfflineDownloadManager, OfflineDownloadManager.JobProgress, OwnCopies, SafeLog, TrackDownloadStatus

- `static func isStream(_ item: MediaItem) -> Bool` (Backend/Downloads/Downloads.swift:7)
- `static func status(id: String?, isLocal: Bool, skipped: Bool = false) -> TrackDownloadStatus` (Backend/Downloads/Downloads.swift:11)
- `static func statuses(_ items: [MediaItem]) -> [TrackDownloadStatus]` (Backend/Downloads/Downloads.swift:15)
- `nonisolated static func saved(_ id: String) -> Bool` (Backend/Downloads/Downloads.swift:23)
- `nonisolated static func isSaved(_ item: MediaItem) -> Bool` (Backend/Downloads/Downloads.swift:27)
- `nonisolated static func savedFile(for item: MediaItem) -> URL?` (Backend/Downloads/Downloads.swift:31)
- `static func phase(_ items: [MediaItem]) -> AlbumDownloadPhase` (Backend/Downloads/Downloads.swift:36)
- `static func failure(_ items: [MediaItem]) -> String?` (Backend/Downloads/Downloads.swift:40)
- `static func fraction(_ items: [MediaItem]) -> Double` (Backend/Downloads/Downloads.swift:44)
- `static func cancel(_ items: [MediaItem])` (Backend/Downloads/Downloads.swift:48)
- `static func download(_ items: [MediaItem], label: String) async` (Backend/Downloads/Downloads.swift:58)
- `static func downloadSong(_ item: MediaItem, into place: Place = .library, streamURL: URL? = nil) async -> URL?` (Backend/Downloads/Downloads.swift:63)
- `static func file(for item: MediaItem) async -> URL?` (Backend/Downloads/Downloads.swift:68)
- `static func resumeAtLaunch() async` (Backend/Downloads/Downloads.swift:73)
- `nonisolated static func ownFile(id: String) -> URL?` (Backend/Downloads/Downloads.swift:77)
- `nonisolated static func ownFiles() -> [String: String]` (Backend/Downloads/Downloads.swift:81)
- `static func deleteOwnCopy(id: String)` (Backend/Downloads/Downloads.swift:87)
- `static func hasOwnCopies(_ items: [MediaItem]) -> Bool` (Backend/Downloads/Downloads.swift:99)
- `static func removeOwnCopies(_ items: [MediaItem]) async` (Backend/Downloads/Downloads.swift:103)
- `static func removeOwnCopies(ids: [String]) async` (Backend/Downloads/Downloads.swift:107)
- `static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool` (Backend/Downloads/Downloads.swift:111)
- `nonisolated static func downloadedVideoIDs() -> Set<String>` (Backend/Downloads/Downloads.swift:115)
- `static func matchFromLibrary(for item: MediaItem) async -> URL?` (Backend/Downloads/Downloads.swift:119)
- `nonisolated static func removedFromLibrary(ids: Set<String>)` (Backend/Downloads/Downloads.swift:128)
- `nonisolated static func addedToLibrary(ids: Set<String>)` (Backend/Downloads/Downloads.swift:133)
- `static func mirrorJobs()` (Backend/Downloads/Downloads.swift:141)
- `static var jobs: [String: DownloadJobSnapshot]` (Backend/Downloads/Downloads.swift:152)
- `static var batchLine: String?` (Backend/Downloads/Downloads.swift:158)
- `nonisolated static func waitingBatches() -> [DownloadBatchSnapshot]` (Backend/Downloads/Downloads.swift:162)
- `nonisolated static func libraryCopy(of item: MediaItem) -> URL?` (Backend/Downloads/DownloadsForOthers.swift:5)
- `nonisolated static func twinSong(_ item: MediaItem) -> LibraryTwin.Song` (Backend/Downloads/DownloadsForOthers.swift:9)
- `nonisolated static func countsAsDuplicate(isVideo: Bool) -> Bool` (Backend/Downloads/DownloadsForOthers.swift:13)
- `static func startAutoDownloads()` (Backend/Downloads/DownloadsForOthers.swift:17)
- `static func accessoryIDs() -> AnyPublisher<Set<String>, Never>` (Backend/Downloads/DownloadsForOthers.swift:23)
- `static func progress(of id: String) -> AnyPublisher<Double, Never>` (Backend/Downloads/DownloadsForOthers.swift:31)

### AlbumDownloads.Place (enum)

Declared: `Backend/Downloads/Downloads.swift:53`

Used by: not traced (another type has the same name).

Uses: AlbumDownloadPhase, AlbumDownloadSummary, DownloadBatchSnapshot, DownloadDestination, DownloadJobSnapshot, LibraryState, LocalAlbum, MediaItem, OfflineDownloadManager, OfflineDownloadManager.JobProgress, OwnCopies, SafeLog, TrackDownloadStatus

Cases: library, favorites

### AutoLibraryDownloader (class)

Declared: `Backend/Downloads/AutoLibraryDownloader.swift:6`

Used by 3 files: `Backend/Downloads/DownloadsForOthers.swift` 1, `Backend/Downloads/OwnCopies.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1

Uses: AlbumDownloads, DiskSpace, FileDefaults, LibraryState, MediaItem, MediaLibrary, ModSettings, OfflineDownloadManager, PlaylistStore, Work

- `static let shared` (Backend/Downloads/AutoLibraryDownloader.swift:7)
- `func start()` (Backend/Downloads/AutoLibraryDownloader.swift:20)
- `static func optOut(ids: [String])` (Backend/Downloads/AutoLibraryDownloader.swift:70)
- `static func allowAgain(ids: [String])` (Backend/Downloads/AutoLibraryDownloader.swift:72)

### OwnCopies (enum)

Declared: `Backend/Downloads/OwnCopies.swift:4`

Used by 1 files: `Backend/Downloads/Downloads.swift` 4

Uses: AutoLibraryDownloader, DatabaseStore, EmptiedFolder, EmptiedFolderPrompt, LibraryState, LocalAlbum, MediaItem, OfflineDownloadManager

- `static func exist(forIDs ids: [String]) -> Bool` (Backend/Downloads/OwnCopies.swift:22)
- `static func remove(ids: [String]) async` (Backend/Downloads/OwnCopies.swift:26)
- `static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool` (Backend/Downloads/OwnCopies.swift:47)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### cancel (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:48`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:467`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:617`

### countsAsDuplicate (2 types)

- AlbumDownloads: `Backend/Downloads/DownloadsForOthers.swift:13`
- DownloadedVideos: `Core/Downloads/AlbumDownloadSummary.swift:110`

### deleteAlbum (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:111`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:47`

### download (4 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:58`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:305`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- SongShown: `Core/SongState/SongState.swift:43`

### downloadSong (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:63`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:674`

### failure (4 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:84`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:40`
- CleanRun: `Core/Clean/CleanRun.swift:106`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:32`

### file (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:68`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### fraction (4 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:89`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:44`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### isStream (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:7`
- TrackSource: `Core/Models/MusicModels.swift:71`

### jobs (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:152`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:35`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:41`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:66`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:36`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:64`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:88`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:22`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### progress (12 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:115`
- AlbumDownloads: `Backend/Downloads/DownloadsForOthers.swift:31`
- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:11`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:147`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:96`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:28`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:404`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:391`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:76`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:59`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:12`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### remove (14 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:232`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- Shelf: `Backend/Store/Cache.swift:318`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:53`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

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
- ImageStore: `Backend/Artwork/ImageStore.swift:255`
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

### status (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:11`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:271`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### statuses (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:15`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:6`

### twinSong (2 types)

- AlbumDownloads: `Backend/Downloads/DownloadsForOthers.swift:9`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:273`
