# Backend-Downloads

Folder `Backroom/Backend/Downloads`: 3 files, 5 types, 39 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Library (10), Core-Downloads (5), Backend-State (4), Core-Models (3), Backend-Settings (2), Backend-Work (2), Backend-Support (1), Core-Library (1), Core-Shared (1), Core-Support (1), Debug (1), Views-Album (1).

Its types are used from: Views-Album (7), Backend-Library (6), Backend-Playback (3), Backend-Clean (2), Backend-State (2), Views-Library (2), App (1), Backend-Create (1), Backend-Models (1), Views-QueueTab (1), Views-Search (1), Views-Trackers (1).

## Files

- `Backend/Downloads/AutoLibraryDownloader.swift`: AutoLibraryDownloader
- `Backend/Downloads/Downloads.swift`: AlbumDownloads, AlbumDownloads.Place, DownloadAccessoryIDs
- `Backend/Downloads/OwnCopies.swift`: OwnCopies

## Types

### AlbumDownloads (enum)

Declared: `Backend/Downloads/Downloads.swift:7`

Used by 26 files: `App/ContentView.swift` 1, `Backend/Clean/CleanJobs.swift` 1, `Backend/Clean/CleanPipeline.swift` 2, `Backend/Create/CreateService.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/LibraryDisk.swift` 1, `Backend/Library/MediaLibrary.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Models/SourceState.swift` 1, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 7, `Backend/Playback/PlaybackCoordinator.swift` 3, `Backend/State/LibraryState.swift` 3, `Backend/State/LibraryStateShown.swift` 1, `Views/Album/AlbumActionMenu.swift` 5, `Views/Album/AlbumActionRow.swift` 3, `Views/Album/AlbumDetailView.swift` 1, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/LocalAlbumView.swift` 10, `Views/Album/OnlineAlbumView.swift` 5, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/OnlinePlaylistView.swift` 2, `Views/QueueTab/QueueTabView.swift` 4, `Views/Search/SearchView.swift` 2, `Views/Trackers/ArtistCatalogView.swift` 2

Uses: AlbumDownloadPhase, AlbumDownloadSummary, DownloadAccessoryIDs, DownloadBatchSnapshot, DownloadDestination, DownloadJobSnapshot, LibraryMirrors, LibraryState, LocalAlbum, MediaItem, OfflineDownloadManager, OfflineDownloadManager.JobProgress, OwnCopies, SafeLog, TouchLog, TrackDownloadStatus, Work

- `static func isStream(_ item: MediaItem) -> Bool` (Backend/Downloads/Downloads.swift:8)
- `static func status(id: String?, isLocal: Bool, skipped: Bool = false) -> TrackDownloadStatus` (Backend/Downloads/Downloads.swift:12)
- `static func statuses(_ items: [MediaItem]) -> [TrackDownloadStatus]` (Backend/Downloads/Downloads.swift:16)
- `nonisolated static func saved(_ id: String) -> Bool` (Backend/Downloads/Downloads.swift:24)
- `nonisolated static func isSaved(_ item: MediaItem) -> Bool` (Backend/Downloads/Downloads.swift:28)
- `nonisolated static func savedFile(for item: MediaItem) -> URL?` (Backend/Downloads/Downloads.swift:32)
- `static func phase(_ items: [MediaItem]) -> AlbumDownloadPhase` (Backend/Downloads/Downloads.swift:37)
- `static func failure(_ items: [MediaItem]) -> String?` (Backend/Downloads/Downloads.swift:41)
- `static func fraction(_ items: [MediaItem]) -> Double` (Backend/Downloads/Downloads.swift:45)
- `static func cancel(_ items: [MediaItem])` (Backend/Downloads/Downloads.swift:49)
- `static func download(_ items: [MediaItem], label: String) async` (Backend/Downloads/Downloads.swift:59)
- `static func downloadSong(_ item: MediaItem, into place: Place = .library, streamURL: URL? = nil) async -> URL?` (Backend/Downloads/Downloads.swift:64)
- `static func file(for item: MediaItem) async -> URL?` (Backend/Downloads/Downloads.swift:69)
- `static func resumeAtLaunch() async` (Backend/Downloads/Downloads.swift:74)
- `nonisolated static func ownFile(id: String) -> URL?` (Backend/Downloads/Downloads.swift:78)
- `nonisolated static func ownFiles() -> [String: String]` (Backend/Downloads/Downloads.swift:82)
- `static func deleteOwnCopy(id: String)` (Backend/Downloads/Downloads.swift:88)
- `static func hasOwnCopies(_ items: [MediaItem]) -> Bool` (Backend/Downloads/Downloads.swift:100)
- `static func removeOwnCopies(_ items: [MediaItem]) async` (Backend/Downloads/Downloads.swift:104)
- `static func removeOwnCopies(ids: [String]) async` (Backend/Downloads/Downloads.swift:108)
- `static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool` (Backend/Downloads/Downloads.swift:112)
- `nonisolated static func downloadedVideoIDs() -> Set<String>` (Backend/Downloads/Downloads.swift:116)
- `static func matchFromLibrary(for item: MediaItem) async -> URL?` (Backend/Downloads/Downloads.swift:120)
- `nonisolated static func removedFromLibrary(ids: Set<String>)` (Backend/Downloads/Downloads.swift:129)
- `nonisolated static func addedToLibrary(ids: Set<String>)` (Backend/Downloads/Downloads.swift:134)
- `static func mirror(_ manager: OfflineDownloadManager)` (Backend/Downloads/Downloads.swift:138)
- `static var jobs: [String: DownloadJobSnapshot]` (Backend/Downloads/Downloads.swift:156)
- `nonisolated static func forget(ids: [String], moved: [URL]) -> [MediaItem]` (Backend/Downloads/Downloads.swift:161)
- `static var batchLine: String?` (Backend/Downloads/Downloads.swift:169)
- `nonisolated static func waitingBatches() -> [DownloadBatchSnapshot]` (Backend/Downloads/Downloads.swift:173)

### AlbumDownloads.Place (enum)

Declared: `Backend/Downloads/Downloads.swift:54`

Used by: not traced (another type has the same name).

Uses: AlbumDownloadPhase, AlbumDownloadSummary, DownloadAccessoryIDs, DownloadBatchSnapshot, DownloadDestination, DownloadJobSnapshot, LibraryMirrors, LibraryState, LocalAlbum, MediaItem, OfflineDownloadManager, OfflineDownloadManager.JobProgress, OwnCopies, SafeLog, TouchLog, TrackDownloadStatus, Work

Cases: library, favorites

### AutoLibraryDownloader (class)

Declared: `Backend/Downloads/AutoLibraryDownloader.swift:6`

Used by 3 files: `Backend/Downloads/OwnCopies.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Playback/MusicBackend.swift` 1

Uses: AlbumDownloads, CacheMisses, DiskSpace, FileDefaults, LibraryState, MediaItem, MediaLibrary, ModSettings, OfflineDownloadManager, PlaylistStore, Work

- `static let shared` (Backend/Downloads/AutoLibraryDownloader.swift:7)
- `func start()` (Backend/Downloads/AutoLibraryDownloader.swift:20)
- `static func optOut(ids: [String])` (Backend/Downloads/AutoLibraryDownloader.swift:70)
- `static func allowAgain(ids: [String])` (Backend/Downloads/AutoLibraryDownloader.swift:72)

### DownloadAccessoryIDs (class)

Declared: `Backend/Downloads/Downloads.swift:181`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, DownloadBatchSnapshot, DownloadDestination, DownloadJobSnapshot, LibraryMirrors, LibraryState, LocalAlbum, MediaItem, OfflineDownloadManager, OfflineDownloadManager.JobProgress, OwnCopies, SafeLog, TouchLog, TrackDownloadStatus, Work

- `private(set) var ids: Set<String>` (Backend/Downloads/Downloads.swift:182)
- `init()` (Backend/Downloads/Downloads.swift:185)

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

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:468`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:630`

### deleteAlbum (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:112`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:47`

### download (4 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:318`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- SongShown: `Core/SongState/SongState.swift:43`

### downloadSong (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:64`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:687`

### failure (5 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:78`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:41`
- CleanRun: `Core/Clean/CleanRun.swift:106`
- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:25`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:32`

### file (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### forget (9 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:161`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- Lantern: `Backend/Support/Lantern+Device.swift:157`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:57`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:176`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### fraction (4 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:83`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:45`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### ids (5 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:219`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:22`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:47`
- DownloadAccessoryIDs: `Backend/Downloads/Downloads.swift:182`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:38`

### isStream (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:8`
- TrackSource: `Core/Models/MusicModels.swift:71`

### jobs (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:156`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:35`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:23`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:60`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:37`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:46`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:70`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:22`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### remove (14 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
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

### saved (11 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:24`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:53`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:21`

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

### status (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:12`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:253`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### statuses (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:16`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:5`
