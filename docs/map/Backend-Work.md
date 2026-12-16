# Backend-Work

Folder `Backroom/Backend/Work`: 3 files, 6 types, 27 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Work (4), Debug (1).

Its types are used from: Backend-Playback (14), Backend-Artwork (12), Backend-Library (11), Backend-Search (8), Debug (8), Views-NowPlaying (7), Backend-History (6), Backend-SavedData (5), Backend-Support (4), Views-History (4), Views-Shared (4), App (3), Backend-Modules (3), Views-Search (3), Views-Settings (3), Views-Trackers (3), Backend-Albums (2), Backend-AudioFiles (2), Backend-Clean (2), Backend-Create (2), Backend-Downloads (2), Backend-Import (2), Backend-Lyrics (2), Backend-Store (2), Views-Album (2), Views-Artist (2), Views-QueueTab (2), Backend-Duplicates (1), Backend-State (1), Views-MCUIHost (1), Vitrine (1).

## Files

- `Backend/Work/Locked.swift`: Locked
- `Backend/Work/Waits.swift`: Work (extension)
- `Backend/Work/Work.swift`: MainQueueFilePresenter, Work, Work.DeadlinePassed, Work.Lane, Work.Latch

## Types

### Locked (class)

Declared: `Backend/Work/Locked.swift:3`

Used by 24 files: `Backend/Artwork/AnimatedArtworkService.swift` 4, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/ImageStore.swift` 3, `Backend/Artwork/LyricVideoRenderer.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 2, `Backend/Library/DatabaseStore.swift` 2, `Backend/Library/MediaLibrary.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 6, `Backend/Modules/ModuleEngine.swift` 2, `Backend/Playback/NetworkPath.swift` 3, `Backend/Playback/RangedDownload.swift` 2, `Backend/Playback/StreamAssetLoader.swift` 1, `Backend/SavedData/AppDataRegistry.swift` 1, `Backend/SavedData/SavedFile.swift` 3, `Backend/SavedData/SavedFolder.swift` 1, `Backend/Store/Cache.swift` 2, `Backend/Support/BoundedFetch.swift` 2, `Backend/Support/KeychainStore.swift` 2, `Backend/Support/WorkActivity.swift` 1, `Backend/Work/Work.swift` 1, `Debug/FreezeLog.swift` 2, `Debug/ScreenPictures.swift` 1, `Debug/TouchLog.swift` 1, `Views/NowPlaying/BackdropEngine.swift` 1

- `init(_ value: Value)` (Backend/Work/Locked.swift:6)
- `func withLock<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result` (Backend/Work/Locked.swift:10)
- `var current: Value` (Backend/Work/Locked.swift:14)
- `func set(_ newValue: Value)` (Backend/Work/Locked.swift:18)

### MainQueueFilePresenter (class)

Declared: `Backend/Work/Work.swift:180`

Used by 1 files: `Backend/Library/MusicFolderWatch.swift` 1

Uses: Locked, NewestAnswer, NewestAnswerByKey, TouchLog, Work, Work.DeadlinePassed, Work.Latch

- `nonisolated var presentedItemOperationQueue: Foundation.OperationQueue` (Backend/Work/Work.swift:181)

### Work (enum)

Declared: `Backend/Work/Work.swift:7`; extended: `Backend/Work/Waits.swift:3`

Used by 98 files: `App/BackroomApp.swift` 8, `App/ContentView.swift` 2, `Backend/Albums/AlbumQuality.swift` 2, `Backend/Albums/AlbumVersions.swift` 3, `Backend/Artwork/AnimatedArtworkService.swift` 5, `Backend/Artwork/ArtworkCache.swift` 1, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/Covers.swift` 3, `Backend/Artwork/ImageStore.swift` 1, `Backend/Artwork/LyricClipRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 8, `Backend/AudioFiles/SilenceScans.swift` 2, `Backend/AudioFiles/SilenceTrimmer.swift` 2, `Backend/Clean/CleanAudio.swift` 1, `Backend/Clean/CleanPipeline.swift` 7, `Backend/Create/CreateService.swift` 1, `Backend/Create/OwnAvatar.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 3, `Backend/Downloads/Downloads.swift` 1, `Backend/Duplicates/DuplicateLibrary.swift` 1, `Backend/History/HistoryStore.swift` 5, `Backend/History/PlayHistory.swift` 7, `Backend/History/RoadPacks.swift` 4, `Backend/History/SessionPlaceFinder.swift` 4, `Backend/History/SessionRecorder.swift` 1, `Backend/History/TrailRecorder.swift` 2, `Backend/Import/LibraryImporter.swift` 2, `Backend/Import/WebSessionImport/SpotifySession.swift` 1, `Backend/Library/CoverColors.swift` 1, `Backend/Library/DatabaseStore.swift` 2, `Backend/Library/LibraryDisk.swift` 2, `Backend/Library/LibraryFirstScreen.swift` 1, `Backend/Library/MediaLibrary.swift` 8, `Backend/Library/OfflineDownloadManager.swift` 4, `Backend/Library/PlayHistoryStore.swift` 1, `Backend/Lyrics/LyricLockScreenService.swift` 1, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Modules/ModuleEngine.swift` 6, `Backend/Modules/ModuleSearchFanout.swift` 1, `Backend/Playback/AudioEnvelope.swift` 1, `Backend/Playback/DeadLinkRecovery.swift` 2, `Backend/Playback/NetworkPath.swift` 2, `Backend/Playback/PlaybackCoordinator+Engine.swift` 2, `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 2, `Backend/Playback/PlaybackCoordinator+Ticker.swift` 1, `Backend/Playback/PlaybackCoordinator+Transport.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 5, `Backend/Playback/PreloadStore.swift` 2, `Backend/Playback/StreamAssetLoader.swift` 1, `Backend/SavedData/SavedFile.swift` 2, `Backend/SavedData/SavedFolder.swift` 7, `Backend/Search/AlbumFactsStore.swift` 1, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/ArtistPhotos.swift` 3, `Backend/Search/SearchProvider.swift` 1, `Backend/Search/SearchService.swift` 6, `Backend/State/LibraryState.swift` 6, `Backend/Store/Cache.swift` 8, `Backend/Support/StorageBreakdown.swift` 1, `Debug/CornersView.swift` 1, `Debug/FreezeLog.swift` 2, `Debug/LaunchHooks.swift` 1, `Debug/ScreenPictureSections.swift` 2, `Debug/ScreenPictures.swift` 2, `Views/Album/AlbumLight.swift` 1, `Views/Album/LocalAlbumView.swift` 1, `Views/Artist/LocalArtistSections.swift` 1, `Views/Artist/OnlineArtistView.swift` 2, `Views/History/HistoryMapView.swift` 1, `Views/History/LibraryChangesView.swift` 2, `Views/History/PlaylistHistoryView.swift` 3, `Views/History/SessionDetailView.swift` 1, `Views/MCUIHost/MCUIFeed.swift` 2, `Views/NowPlaying/AirPlayRoutePicker.swift` 1, `Views/NowPlaying/AppleBackdropView.swift` 2, `Views/NowPlaying/BackdropEngine+ArtworkBlur.swift` 1, `Views/NowPlaying/FlightVideo.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 1, `Views/NowPlaying/TransitionFrameCapture.swift` 1, `Views/QueueTab/QueueFileRows.swift` 1, `Views/QueueTab/QueueTabView.swift` 1, `Views/Search/PullDownToOpen.swift` 2, `Views/Search/SearchGenres.swift` 1, `Views/Search/SearchView.swift` 3, `Views/Settings/ArtworkManagerView.swift` 3, `Views/Settings/ExportifyImportView.swift` 1, `Views/Settings/ImportLibraryView.swift` 1, `Views/Shared/AnimatedCover.swift` 1, `Views/Shared/ArtworkView.swift` 2, `Views/Shared/Toast.swift` 1, `Views/Shared/UniversalButton.swift` 1, `Views/Trackers/ArtistCatalogRegroup.swift` 2, `Views/Trackers/ArtistCatalogView.swift` 1, `Views/Trackers/TrackerSongs.swift` 1, `Vitrine/VitrineFullscreenPlayer.swift` 2

Uses: Debounce, Locked, MainQueueFilePresenter, NewestAnswer, NewestAnswerByKey, Retry, TouchLog

- `static func debounce(after quiet: Duration) -> Debounce` (Backend/Work/Waits.swift:5)
- `static func retry( waits: [Duration], isolation: isolated (any Actor)? = #isolation, _ body: () async -> Bool ) async -> Bool` (Backend/Work/Waits.swift:9)
- `static let io` (Backend/Work/Work.swift:8)
- `static func background<T: Sendable>( _ priority: TaskPriority = .userInitiated, _ body: () async -> T ) async -> T` (Backend/Work/Work.swift:72)
- `static func background<T: Sendable>( _ priority: TaskPriority = .userInitiated, _ body: () async throws -> T ) async throws -> T` (Backend/Work/Work.swift:81)
- `static var main: DispatchQueue` (Backend/Work/Work.swift:90)
- `static func onMain(_ body: () -> Void)` (Backend/Work/Work.swift:92)
- `static func deadline<T: Sendable>( _ limit: Duration, _ body: () async throws -> T ) async throws -> T` (Backend/Work/Work.swift:98)
- `static func value<T: Sendable>(of task: Task<T, Never>, within limit: Duration) async -> T?` (Backend/Work/Work.swift:114)
- `static func watchMainThread( limit: TimeInterval, interval: TimeInterval, hangAfter: TimeInterval = 2, onHang: (() -> Void)? = nil, onStall: (_ lagMilliseconds: Int) -> Void )` (Backend/Work/Work.swift:135)
- `static func pause(_ seconds: TimeInterval) async` (Backend/Work/Work.swift:162)
- `static func later( _ priority: TaskPriority = .utility, _ body: () async -> Void ) -> Task<Void, Never>` (Backend/Work/Work.swift:168)

### Work.DeadlinePassed (struct)

Declared: `Backend/Work/Work.swift:96`

Used by 1 files: `Backend/Search/SearchService.swift` 1

Uses: Locked, MainQueueFilePresenter, NewestAnswer, NewestAnswerByKey, TouchLog, Work.Latch

### Work.Lane (class)

Declared: `Backend/Work/Work.swift:26`

Used by: not traced (another type has the same name).

Uses: Locked, MainQueueFilePresenter, NewestAnswer, NewestAnswerByKey, TouchLog, Work.DeadlinePassed, Work.Latch

- `let queue: DispatchQueue` (Backend/Work/Work.swift:27)
- `init(_ label: String)` (Backend/Work/Work.swift:30)
- `var isCurrent: Bool` (Backend/Work/Work.swift:35)
- `func write( _ body: () -> Void, file: StaticString = #fileID, line: UInt = #line )` (Backend/Work/Work.swift:39)
- `func read<T: Sendable>(_ body: () -> T) async -> T` (Backend/Work/Work.swift:56)
- `func flush() async` (Backend/Work/Work.swift:62)
- `func flushBlocking()` (Backend/Work/Work.swift:66)

### Work.Latch (class)

Declared: `Backend/Work/Work.swift:10`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: Locked, MainQueueFilePresenter, NewestAnswer, NewestAnswerByKey, TouchLog, Work.DeadlinePassed

- `func signal()` (Backend/Work/Work.swift:13)
- `func take() -> Bool` (Backend/Work/Work.swift:17)
- `func wait(seconds: Double) -> Bool` (Backend/Work/Work.swift:21)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### background (3 types)

- PanacheField: `Views/NowPlaying/PanacheDirect.swift:28`
- SwipePager: `Views/Shared/SwipePager.swift:25`
- Work: `Backend/Work/Work.swift:72`, `Backend/Work/Work.swift:81`

### current (19 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:566`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:40`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StartPlayback.PlayOrigin: `Backend/Playback/StartPlayback.swift:77`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### isCurrent (3 types)

- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:58`
- SongCover: `Core/Artwork/SongCover.swift:87`
- Work.Lane: `Backend/Work/Work.swift:35`

### pause (3 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:9`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+Transport.swift:42`
- Work: `Backend/Work/Work.swift:162`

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

### read (17 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:80`
- DeezerSession: `Backend/Import/WebSessionImport/DeezerSession.swift:33`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:25`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:45`
- SoundCloudSession: `Backend/Import/WebSessionImport/SoundCloudSession.swift:57`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:69`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- TidalSession: `Backend/Import/WebSessionImport/TidalSession.swift:38`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:122`
- Work.Lane: `Backend/Work/Work.swift:56`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:180`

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
- StartPlayback.SongLoading: `Backend/Playback/StartPlayback.swift:98`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### take (5 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:12`
- ImportPace: `Core/Import/ImportPace.swift:24`
- ListenClock: `Core/Playback/ListenClock.swift:22`
- TrailFilter: `Core/History/TrailFilter.swift:53`
- Work.Latch: `Backend/Work/Work.swift:17`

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

### wait (3 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:83`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:22`
- Work.Latch: `Backend/Work/Work.swift:21`

### write (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:230`, `Backend/SavedData/AppDataRegistry.swift:290`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:26`
- StoreDisk: `Backend/Store/StoreDisk.swift:33`
- Work.Lane: `Backend/Work/Work.swift:39`
