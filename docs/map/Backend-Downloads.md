# Backend-Downloads

Folder `Backroom/Backend/Downloads`: 5 files, 8 types, 48 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Library (8), Core-Downloads (6), Backend-State (4), Core-Models (3), Backend-Settings (2), Backend-Support (2), Backend-Work (2), Backend-Artwork (1), Core-Library (1), Core-Shared (1), Core-Support (1), Debug (1), Views-Album (1).

Its types are used from: Backend-Library (7), Views-Album (7), Backend-Clean (3), Backend-Playback (3), Backend-State (2), Views-Library (2), App (1), Backend-Create (1), Backend-Models (1), Views-QueueTab (1), Views-Search (1), Views-Trackers (1).

## Files

- `Backend/Downloads/AutoLibraryDownloader.swift`: AutoLibraryDownloader
- `Backend/Downloads/DownloadActivityAttributes.swift`: DownloadActivityAttributes, DownloadActivityAttributes.ContentState
- `Backend/Downloads/DownloadLiveActivity.swift`: DownloadLiveActivity
- `Backend/Downloads/Downloads.swift`: AlbumDownloads, AlbumDownloads.Place, DownloadAccessoryIDs
- `Backend/Downloads/OwnCopies.swift`: OwnCopies

## Types

### AlbumDownloads (enum)

Declared: `Backend/Downloads/Downloads.swift:7`

Used by 27 files: `App/ContentView.swift` 1, `Backend/Clean/CleanJobs.swift` 1, `Backend/Clean/CleanLibrary.swift` 1, `Backend/Clean/CleanPipeline.swift` 2, `Backend/Create/CreateService.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/LibraryDisk.swift` 1, `Backend/Library/MediaLibrary.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Models/SourceState.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 3, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 7, `Backend/State/LibraryState.swift` 3, `Backend/State/LibraryStateShown.swift` 1, `Views/Album/AlbumActionMenu.swift` 4, `Views/Album/AlbumActionRow.swift` 3, `Views/Album/AlbumDetailView+Downloads.swift` 1, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Album/LocalAlbumView.swift` 8, `Views/Album/OnlineAlbumView.swift` 5, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/OnlinePlaylistView.swift` 2, `Views/QueueTab/QueueTabView.swift` 4, `Views/Search/SearchView+Rows.swift` 2, `Views/Trackers/ArtistCatalogView.swift` 2

Uses: AlbumDownloadPhase, AlbumDownloadSummary, DownloadAccessoryIDs, DownloadBatchSnapshot, DownloadDestination, DownloadJobSnapshot, LibraryMirrors, LibraryState, MediaItem, OfflineDownloadManager, OfflineDownloadManager.JobProgress, OwnCopies, SafeLog, TouchLog, TrackDownloadStatus, Work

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
- `nonisolated static func downloadedVideoIDs() -> Set<String>` (Backend/Downloads/Downloads.swift:112)
- `static func matchFromLibrary(for item: MediaItem) async -> URL?` (Backend/Downloads/Downloads.swift:116)
- `nonisolated static func removedFromLibrary(ids: Set<String>)` (Backend/Downloads/Downloads.swift:125)
- `nonisolated static func addedToLibrary(ids: Set<String>)` (Backend/Downloads/Downloads.swift:130)
- `static func mirror(_ manager: OfflineDownloadManager)` (Backend/Downloads/Downloads.swift:134)
- `static var jobs: [String: DownloadJobSnapshot]` (Backend/Downloads/Downloads.swift:152)
- `nonisolated static func forget(ids: [String], moved: [URL]) -> [MediaItem]` (Backend/Downloads/Downloads.swift:157)
- `static var batchLine: String?` (Backend/Downloads/Downloads.swift:165)
- `nonisolated static func waitingBatches() -> [DownloadBatchSnapshot]` (Backend/Downloads/Downloads.swift:169)

### AlbumDownloads.Place (enum)

Declared: `Backend/Downloads/Downloads.swift:54`

Used by: not traced (another type has the same name).

Uses: AlbumDownloadPhase, AlbumDownloadSummary, DownloadAccessoryIDs, DownloadBatchSnapshot, DownloadDestination, DownloadJobSnapshot, LibraryMirrors, LibraryState, MediaItem, OfflineDownloadManager, OfflineDownloadManager.JobProgress, OwnCopies, SafeLog, TouchLog, TrackDownloadStatus, Work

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

Declared: `Backend/Downloads/Downloads.swift:177`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, DownloadBatchSnapshot, DownloadDestination, DownloadJobSnapshot, LibraryMirrors, LibraryState, MediaItem, OfflineDownloadManager, OfflineDownloadManager.JobProgress, OwnCopies, SafeLog, TouchLog, TrackDownloadStatus, Work

- `private(set) var ids: Set<String>` (Backend/Downloads/Downloads.swift:178)
- `init()` (Backend/Downloads/Downloads.swift:181)

### DownloadActivityAttributes (struct)

Declared: `Backend/Downloads/DownloadActivityAttributes.swift:4`

Used by 1 files: `Backend/Downloads/DownloadLiveActivity.swift` 4

- `var label: String` (Backend/Downloads/DownloadActivityAttributes.swift:15)

### DownloadActivityAttributes.ContentState (struct)

Declared: `Backend/Downloads/DownloadActivityAttributes.swift:5`

Used by 1 files: `Backend/Downloads/DownloadLiveActivity.swift` 2

- `var title: String` (Backend/Downloads/DownloadActivityAttributes.swift:6)
- `var artist: String` (Backend/Downloads/DownloadActivityAttributes.swift:7)
- `var done: Int` (Backend/Downloads/DownloadActivityAttributes.swift:8)
- `var failed: Int` (Backend/Downloads/DownloadActivityAttributes.swift:9)
- `var total: Int` (Backend/Downloads/DownloadActivityAttributes.swift:10)
- `var art: Data?` (Backend/Downloads/DownloadActivityAttributes.swift:11)
- `var ending: String?` (Backend/Downloads/DownloadActivityAttributes.swift:12)

### DownloadLiveActivity (class)

Declared: `Backend/Downloads/DownloadLiveActivity.swift:5`

Used by 1 files: `Backend/Library/OfflineDownloadManager.swift` 2

Uses: Activity, Covers, DownloadActivityAttributes, DownloadActivityAttributes.ContentState, DownloadLive, MediaItem

- `init?(label: String, total: Int, automatic: Bool)` (Backend/Downloads/DownloadLiveActivity.swift:9)
- `func songFinished(_ item: MediaItem, saved: Bool)` (Backend/Downloads/DownloadLiveActivity.swift:21)
- `func end()` (Backend/Downloads/DownloadLiveActivity.swift:29)

### OwnCopies (enum)

Declared: `Backend/Downloads/OwnCopies.swift:4`

Used by 1 files: `Backend/Downloads/Downloads.swift` 3

Uses: AutoLibraryDownloader, DatabaseStore, EmptiedFolder, EmptiedFolderPrompt, LibraryState, OfflineDownloadManager

- `static func exist(forIDs ids: [String]) -> Bool` (Backend/Downloads/OwnCopies.swift:22)
- `static func remove(ids: [String]) async` (Backend/Downloads/OwnCopies.swift:26)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### art (5 types)

- DownloadActivityAttributes.ContentState: `Backend/Downloads/DownloadActivityAttributes.swift:11`
- GridTile: `Views/Shared/StatsLook.swift:161`
- PictureCard: `Views/Shared/ArtworkView.swift:71`
- SettingsArtRow: `Views/Settings/SettingRow.swift:56`
- SongCover.Shown: `Core/Artwork/SongCover.swift:11`

### cancel (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:76`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:468`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:208`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:642`

### done (3 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:8`
- DownloadActivityAttributes.ContentState: `Backend/Downloads/DownloadActivityAttributes.swift:8`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:88`

### download (6 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:270`, `Views/Settings/ExportifyImportView.swift:289`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:318`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- RoadPacks: `Backend/History/RoadPacks.swift:73`
- SongShown: `Core/SongState/SongState.swift:43`

### downloadSong (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:64`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:699`

### end (14 types)

- Activity: `Backend/Support/WorkActivity.swift:76`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DownloadLiveActivity: `Backend/Downloads/DownloadLiveActivity.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- MapScrub: `Core/History/MapSpan.swift:35`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:316`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### ending (2 types)

- DownloadActivityAttributes.ContentState: `Backend/Downloads/DownloadActivityAttributes.swift:12`
- DownloadLive: `Core/Downloads/DownloadLive.swift:24`

### failed (9 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- DownloadActivityAttributes.ContentState: `Backend/Downloads/DownloadActivityAttributes.swift:9`
- LibraryImport: `Core/Library/LibraryArchive.swift:37`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:15`
- PushDevices: `Backend/Support/PushDevices.swift:36`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:8`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:95`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:7`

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

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- Lantern: `Backend/Support/Lantern+Device.swift:189`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:177`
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
- DownloadAccessoryIDs: `Backend/Downloads/Downloads.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:38`

### isStream (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:8`
- TrackSource: `Core/Models/MusicModels.swift:71`

### jobs (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:152`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:35`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:23`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:60`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:37`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:46`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:70`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:23`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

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

### saved (11 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:24`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:53`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:165`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:21`

### status (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:12`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CommentRow: `Core/Comments/CommentWire.swift:84`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:257`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### statuses (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:16`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:5`

### total (7 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:9`
- DownloadActivityAttributes.ContentState: `Backend/Downloads/DownloadActivityAttributes.swift:10`
- LibraryImport: `Core/Library/LibraryArchive.swift:35`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:12`
- NetworkLedger: `Core/History/NetworkLedger.swift:68`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:11`
