# Backend-Downloads

Folder `Backroom/Backend/Downloads`: 2 files, 2 types, 14 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Library (4), Core-Downloads (4), Backend-Settings (2), Core-Models (2), Backend-State (1), Backend-Support (1), Backend-Work (1).

Its types are used from: Views-Album (6), Backend-Playback (3), Backend-Clean (2), Backend-Library (1), Backend-State (1), Views-Library (1).

## Files

- `Backend/Downloads/AutoLibraryDownloader.swift`: AutoLibraryDownloader
- `Backend/Downloads/Downloads.swift`: AlbumDownloads

## Types

### AlbumDownloads (enum)

Declared: `Backend/Downloads/Downloads.swift:4`

Used by 12 files: `Backend/Clean/CleanJobs.swift` 1, `Backend/Clean/CleanPipeline.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 3, `Backend/State/LibraryStateShown.swift` 1, `Views/Album/AlbumActionRow.swift` 2, `Views/Album/AlbumPresentation.swift` 1, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/LocalAlbumView.swift` 5, `Views/Album/OnlineAlbumView.swift` 3, `Views/Library/LocalArtistCatalogView.swift` 1

Uses: AlbumDownloadPhase, AlbumDownloadSummary, DownloadJobSnapshot, MediaItem, OfflineDownloadManager, TrackDownloadStatus

- `static func isStream(_ item: MediaItem) -> Bool` (Backend/Downloads/Downloads.swift:5)
- `static func status(id: String?, isLocal: Bool, skipped: Bool = false) -> TrackDownloadStatus` (Backend/Downloads/Downloads.swift:9)
- `static func statuses(_ items: [MediaItem]) -> [TrackDownloadStatus]` (Backend/Downloads/Downloads.swift:13)
- `nonisolated static func saved(_ id: String) -> Bool` (Backend/Downloads/Downloads.swift:23)
- `nonisolated static func isSaved(_ item: MediaItem) -> Bool` (Backend/Downloads/Downloads.swift:27)
- `nonisolated static func savedFile(for item: MediaItem) -> URL?` (Backend/Downloads/Downloads.swift:31)
- `static func phase(_ items: [MediaItem]) -> AlbumDownloadPhase` (Backend/Downloads/Downloads.swift:36)
- `static func failure(_ items: [MediaItem]) -> String?` (Backend/Downloads/Downloads.swift:40)
- `static func fraction(_ items: [MediaItem]) -> Double` (Backend/Downloads/Downloads.swift:44)
- `static func cancel(_ items: [MediaItem])` (Backend/Downloads/Downloads.swift:48)

### AutoLibraryDownloader (class)

Declared: `Backend/Downloads/AutoLibraryDownloader.swift:6`

Used by 3 files: `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Playback/MusicBackend.swift` 1, `Views/Album/AlbumActionMenu.swift` 1

Uses: AlbumDownloads, DiskSpace, FileDefaults, LibraryState, MediaItem, MediaLibrary, ModSettings, OfflineDownloadManager, PlaylistStore, Work

- `static let shared` (Backend/Downloads/AutoLibraryDownloader.swift:7)
- `func start()` (Backend/Downloads/AutoLibraryDownloader.swift:20)
- `static func optOut(ids: [String])` (Backend/Downloads/AutoLibraryDownloader.swift:70)
- `static func allowAgain(ids: [String])` (Backend/Downloads/AutoLibraryDownloader.swift:72)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### cancel (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:48`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:471`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:773`

### failure (3 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:84`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:40`
- CleanRun: `Core/Clean/CleanRun.swift:106`

### fraction (4 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:89`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:44`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### isStream (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:5`
- TrackSource: `Core/Models/MusicModels.swift:71`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:55`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:66`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:36`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:79`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:104`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:22`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:61`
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
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:188`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:250`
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

### status (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:9`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:6`
- ArtworkDownload.Answer: `Backend/Artwork/ArtworkDownload.swift:6`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### statuses (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:13`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:10`
