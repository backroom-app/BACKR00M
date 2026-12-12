# Backend-Playback

Folder `Backroom/Backend/Playback`: 19 files, 28 types, 175 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Playback (10), Backend-Work (9), Backend-Store (8), Core-Models (8), Backend-Artwork (7), Backend-Library (7), Core-Artwork (5), Backend-Settings (4), Core-Search (4), Backend-Downloads (3), Backend-Search (3), Backend-State (3), Core-Shared (3), Core-Support (3), Views-Shared (3), Backend-Clean (2), Backend-Create (2), Backend-LastFM (2), Backend-Lyrics (2), Backend-Modules (2), Core-Library (2), App (1), Backend-History (1), Backend-Support (1), Core-Work (1), Views-Album (1), Views-NowPlaying (1).

Its types are used from: Views-NowPlaying (24), Views-Album (12), Views-Library (12), Backend-Artwork (5), Backend-Library (5), Views-MCUIHost (5), Backend-Create (3), Backend-Modules (3), Backend-State (3), Views-History (3), App (2), Backend-History (2), Backend-Lyrics (2), Backend-Search (2), Views-Artist (2), Views-Create (2), Views-Settings (2), Views-Shared (2), Views-Social (2), Views-Trackers (2), Backend-Clean (1), Debug (1), Views-Lyrics (1), Views-Onboarding (1), Views-Search (1), Views-Stats (1), Vitrine (1).

## Files

- `Backend/Playback/AudioEnvelope.swift`: AudioEnvelope
- `Backend/Playback/DeadLinkRecovery.swift`: DeadLinkRecovery
- `Backend/Playback/HTTPRange.swift`: RangeTotal, RangeTotal.Verdict, URLRequest (extension)
- `Backend/Playback/MusicBackend.swift`: MusicBackend
- `Backend/Playback/NetworkPath.swift`: NetworkPath, Notification.Name (extension)
- `Backend/Playback/NowPlayingArtwork.swift`: NowPlayingAnimatedArtwork, NowPlayingArtwork, NowPlayingArtworkStore
- `Backend/Playback/PlaybackClock.swift`: PlaybackClock
- `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+StreamURL.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator.swift`: PlaybackCoordinator, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.Preloaded, PlaybackCoordinator.RepeatMode, PlaybackCoordinator.SleepTimerMode
- `Backend/Playback/PlaybackRules+RepeatMode.swift`: PlaybackRules (extension)
- `Backend/Playback/PlaybackSessionStore.swift`: PlaybackSessionStore, SavedPlaybackSession
- `Backend/Playback/PreloadStore.swift`: PreloadStore
- `Backend/Playback/RangedDownload.swift`: RangedDownload, RangedDownload.Failure, SongDownload
- `Backend/Playback/SongLoudness.swift`: LoudnessBars, SongLoudness
- `Backend/Playback/StartPlayback.swift`: SongLoading, SongLoading.Match, StartPlayback
- `Backend/Playback/StreamAssetLoader.swift`: Data (extension), StreamAssetLoader
- `Backend/Playback/SystemVolume.swift`: SystemVolume

## Types

### AudioEnvelope (struct)

Declared: `Backend/Playback/AudioEnvelope.swift:3`

Used by 6 files: `Backend/Playback/PlaybackCoordinator.swift` 1, `Backend/Playback/SongLoudness.swift` 3, `Views/NowPlaying/AppleBackdropView.swift` 1, `Views/NowPlaying/BackdropEngine.swift` 2, `Views/NowPlaying/NowPlayingProgressBars.swift` 3, `Views/NowPlaying/TrackInfoPopoverView.swift` 1

Uses: Work

- `static let barCount` (Backend/Playback/AudioEnvelope.swift:4)
- `let secondsPerSample: Double` (Backend/Playback/AudioEnvelope.swift:7)
- `let low: [Float]` (Backend/Playback/AudioEnvelope.swift:8)
- `let mid: [Float]` (Backend/Playback/AudioEnvelope.swift:9)
- `let high: [Float]` (Backend/Playback/AudioEnvelope.swift:10)
- `var rawRMS: Float` (Backend/Playback/AudioEnvelope.swift:11)
- `var rawPeak: Float` (Backend/Playback/AudioEnvelope.swift:12)
- `var waveformBars: [Float]` (Backend/Playback/AudioEnvelope.swift:13)
- `var loudness: [Float]` (Backend/Playback/AudioEnvelope.swift:14)
- `func powers(at t: Double) -> SIMD4<Float>` (Backend/Playback/AudioEnvelope.swift:16)
- `static func load(url: URL) async -> AudioEnvelope?` (Backend/Playback/AudioEnvelope.swift:29)
- `static func scrubberBars(from energy: [Float]) -> [Float]` (Backend/Playback/AudioEnvelope.swift:148)
- `static func syntheticBars(seed: String) -> [Float]` (Backend/Playback/AudioEnvelope.swift:167)

### DeadLinkRecovery (class)

Declared: `Backend/Playback/DeadLinkRecovery.swift:5`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: Work

- `func follow(_ item: AVPlayerItem, freshLink: () async throws -> URL?, play: (URL) throws -> AVPlayerItem?, giveUp: (Error) -> Void)` (Backend/Playback/DeadLinkRecovery.swift:9)
- `func stop()` (Backend/Playback/DeadLinkRecovery.swift:29)

### LoudnessBars (enum)

Declared: `Backend/Playback/SongLoudness.swift:3`

Used by 1 files: `Views/Album/AlbumSongRow.swift` 2

Uses: AudioEnvelope, PreloadStore, SongLoudness

- `static let count` (Backend/Playback/SongLoudness.swift:4)
- `static let step` (Backend/Playback/SongLoudness.swift:5)
- `static let reach` (Backend/Playback/SongLoudness.swift:6)
- `static func level(in loudness: [Float], secondsPerSample: Double, at time: Double) -> Double` (Backend/Playback/SongLoudness.swift:8)
- `static func heights(in loudness: [Float], secondsPerSample: Double, at time: Double) -> [Double]` (Backend/Playback/SongLoudness.swift:18)
- `static func playhead(clock: Double, stampedAt: Date, now: Date, playing: Bool, rate: Double) -> Double` (Backend/Playback/SongLoudness.swift:24)

### MusicBackend (class)

Declared: `Backend/Playback/MusicBackend.swift:5`

Used by 34 files: `App/BackroomApp.swift` 1, `App/ContentView.swift` 4, `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 3, `Backend/Clean/CleanJobs.swift` 1, `Backend/Create/CreateService.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Lyrics/LyricLockScreenService.swift` 1, `Backend/Playback/NowPlayingArtwork.swift` 3, `Backend/Playback/StartPlayback.swift` 4, `Backend/State/LibraryStateShown.swift` 1, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumDetailPieces.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Create/CreateView.swift` 1, `Views/History/HistorySessionPlays.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/FlightVideo.swift` 3, `Views/NowPlaying/NativeMorphDriver.swift` 2, `Views/NowPlaying/NowPlayingView.swift` 2, `Views/NowPlaying/PlaybackMenuContent.swift` 3, `Views/NowPlaying/PopupTransition.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/NowPlaying/TransitionFrameCapture.swift` 1, `Views/NowPlaying/UpNextList.swift` 1, `Views/Onboarding/Tour.swift` 1, `Views/Settings/BackendSettingsView.swift` 6, `Views/Social/SocialProfile.swift` 1

Uses: AnimatedArtworkService, AutoLibraryDownloader, LibraryMirrors, LibraryScanner, LockScreenSlot, LyricLockScreenService, LyricVideoStore, MediaItem, ModuleRegistry, NowPlayingArtworkStore, PlaybackCoordinator, PlaybackResolver, ScrobbleService, SearchService

- `static let shared` (Backend/Playback/MusicBackend.swift:6)
- `let scrobbleService: ScrobbleService` (Backend/Playback/MusicBackend.swift:8)
- `let search` (Backend/Playback/MusicBackend.swift:9)
- `let player: PlaybackCoordinator` (Backend/Playback/MusicBackend.swift:10)
- `func warmUp() async` (Backend/Playback/MusicBackend.swift:95)

### NetworkPath (enum)

Declared: `Backend/Playback/NetworkPath.swift:4`

Used by 4 files: `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 3, `Backend/Playback/PlaybackCoordinator.swift` 5, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: Locked, PlaybackRules, Work

- `static func mayPreload(wifiOnly: Bool) -> Bool` (Backend/Playback/NetworkPath.swift:36)
- `static var isOnline: Bool?` (Backend/Playback/NetworkPath.swift:41)
- `static var isConstrained: Bool?` (Backend/Playback/NetworkPath.swift:46)
- `static func start()` (Backend/Playback/NetworkPath.swift:51)

### NowPlayingAnimatedArtwork (enum)

Declared: `Backend/Playback/NowPlayingArtwork.swift:63`

Used by 1 files: `Backend/Artwork/AnimatedArtworkService.swift` 1

Uses: ArtworkStore, CoverMisses, Design, Design.Shared, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, MediaItem, MusicBackend, NowPlayingArtwork, NowPlayingArtworkStore, SongCover, SongCover.Shown

- `static func make(id: String, preview: UIImage?, video: URL) -> MPMediaItemAnimatedArtwork` (Backend/Playback/NowPlayingArtwork.swift:64)

### NowPlayingArtwork (enum)

Declared: `Backend/Playback/NowPlayingArtwork.swift:17`

Used by: no other file.

Uses: ArtworkStore, CoverMisses, Design, Design.Shared, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, MediaItem, MusicBackend, NowPlayingAnimatedArtwork, NowPlayingArtworkStore, SongCover, SongCover.Shown

- `static let maxPixel` (Backend/Playback/NowPlayingArtwork.swift:18)
- `static func artwork(for image: UIImage, dimmed: Bool = false) -> MPMediaItemArtwork` (Backend/Playback/NowPlayingArtwork.swift:20)
- `static func render(_ image: UIImage, at requested: CGSize, dimmed: Bool = false) -> UIImage` (Backend/Playback/NowPlayingArtwork.swift:26)

### NowPlayingArtworkStore (class)

Declared: `Backend/Playback/NowPlayingArtwork.swift:79`

Used by 2 files: `Backend/Playback/MusicBackend.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 2

Uses: ArtworkStore, CoverMisses, Design, Design.Shared, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, MediaItem, MusicBackend, NowPlayingAnimatedArtwork, NowPlayingArtwork, SongCover, SongCover.Shown

- `static let shared` (Backend/Playback/NowPlayingArtwork.swift:80)
- `func artwork(for track: MediaItem) -> MPMediaItemArtwork?` (Backend/Playback/NowPlayingArtwork.swift:92)
- `func prepare(for track: MediaItem) async -> Bool` (Backend/Playback/NowPlayingArtwork.swift:105)

### PlaybackClock (class)

Declared: `Backend/Playback/PlaybackClock.swift:4`

Used by 8 files: `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/Lyrics/LyricsPane.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/PopupBar.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/NowPlaying/SongCommentsViews.swift` 2, `Vitrine/VitrineNowPlayingAdapter.swift` 1

- `var time: TimeInterval` (Backend/Playback/PlaybackClock.swift:5)
- `private(set) var stampedAt` (Backend/Playback/PlaybackClock.swift:8)

### PlaybackCoordinator (class)

Declared: `Backend/Playback/PlaybackCoordinator.swift:11`; extended: `Backend/Playback/PlaybackCoordinator+MissingTracks.swift:10`, `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:10`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift:10`

Used by 19 files: `Backend/Artwork/AnimatedArtworkService.swift` 3, `Backend/History/SessionRecorder.swift` 4, `Backend/Lyrics/LyricLockScreenService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/MusicBackend.swift` 4, `Backend/Playback/PlaybackRules+RepeatMode.swift` 1, `Backend/State/LibraryMirrors.swift` 1, `Debug/LaunchHooks.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/MCUIHost/BackroomAccessories.swift` 5, `Views/MCUIHost/BackroomController.swift` 3, `Views/MCUIHost/MCUIFeed.swift` 2, `Views/MCUIHost/MCUIFrame.swift` 3, `Views/MCUIHost/MCUIMount.swift` 3, `Views/NowPlaying/NativeNowPlaying.swift` 7, `Views/NowPlaying/NowPlayingHost.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 3, `Views/NowPlaying/PopupBar.swift` 2

Uses: AlbumDownloads, AlbumEditionKey, AlbumFactsStore, ArtworkDiary, ArtworkLoader, AudioEnvelope, CatalogMerge, CleanJobs, CleanLibrary, CreateService, DeadLinkRecovery, FileDefaults, LaunchProbe, LibraryState, LibraryTwin, ListenClock, ListenerFacingError, LoadingSong, LocalSearchIndex, LyricLockScreenService, LyricVideoStore, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, NativeBackdrop, NetworkPath, NewestAnswer.Ticket, NowPlayingArtworkStore, OfflineDownloadManager, PlainReason, PlayCount, PlayHistoryStore, PlaybackClock, PlaybackRules, PlaybackRules.Engine, PlaybackSessionStore, PreloadStore, SafeLog, SavedPlaybackSession, ScrobbleService, SessionRecorder, SongCover, SongCover.Shown, SongDownload, SongLoading, SongLoudness, StreamAssetLoader, SystemVolume, Toast, Work

- `func isTrackMissing(_ track: MediaItem) -> Bool` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:11)
- `static func libraryTwin(for track: MediaItem, in library: [MediaItem]) -> MediaItem?` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:16)
- `func displayTitle(for track: MediaItem) -> String` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:28)
- `func displayArtist(for track: MediaItem) -> String` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:31)
- `func displayCover(for track: MediaItem) -> SongCover.Shown` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:37)
- `static func pruningMissingFiles(_ items: [MediaItem]) -> [MediaItem]` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:42)
- `func windowTracks() -> (ahead: [MediaItem], behind: [MediaItem])` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:11)
- `func upcomingIndex() -> Int?` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:40)
- `func previewNext() -> MediaItem?` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:44)
- `func previewPrevious() -> MediaItem?` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:49)
- `func canSkipNext() -> Bool` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:55)
- `func canSkipPrevious() -> Bool` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:61)
- `func resolveStreamURL(for track: MediaItem, fromWeb: Bool = false) async throws -> URL` (Backend/Playback/PlaybackCoordinator+StreamURL.swift:11)
- `func savedOnPhone(_ track: MediaItem) -> Bool` (Backend/Playback/PlaybackCoordinator+StreamURL.swift:15)
- `func playbackURL(for track: MediaItem, bypassPreload: Bool = false, localMatches: Bool = true, fromWeb: Bool = false) async throws -> URL` (Backend/Playback/PlaybackCoordinator+StreamURL.swift:21)
- `private(set) var currentTrack: MediaItem?` (Backend/Playback/PlaybackCoordinator.swift:19)
- `var videoPlayer: AVPlayer?` (Backend/Playback/PlaybackCoordinator.swift:21)
- `private(set) var isPlaying` (Backend/Playback/PlaybackCoordinator.swift:22)
- `var loadingTrackID: String?` (Backend/Playback/PlaybackCoordinator.swift:23)
- `let clock` (Backend/Playback/PlaybackCoordinator.swift:28)
- `var currentTime: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:29)
- `private(set) var duration: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:30)
- `private(set) var volume: Float` (Backend/Playback/PlaybackCoordinator.swift:31)
- `private(set) var repeatMode: RepeatMode` (Backend/Playback/PlaybackCoordinator.swift:32)
- `private(set) var isShuffled` (Backend/Playback/PlaybackCoordinator.swift:33)
- `var unshuffledOrder: [MediaItem]` (Backend/Playback/PlaybackCoordinator.swift:35)
- `var shuffleOrder: PlaybackRules.ShuffleOrder` (Backend/Playback/PlaybackCoordinator.swift:36)
- `private(set) var isCrossfadeEnabled: Bool` (Backend/Playback/PlaybackCoordinator.swift:38)
- `private(set) var playbackRate: Float` (Backend/Playback/PlaybackCoordinator.swift:40)
- `private(set) var sleepTimerMode: SleepTimerMode` (Backend/Playback/PlaybackCoordinator.swift:47)
- `var sleepTimerRemainingSeconds: TimeInterval?` (Backend/Playback/PlaybackCoordinator.swift:48)
- `private(set) var queue: [MediaItem]` (Backend/Playback/PlaybackCoordinator.swift:96)
- `private(set) var queuePosition` (Backend/Playback/PlaybackCoordinator.swift:97)
- `var streamResolver: ((MediaItem) async throws -> URL)?` (Backend/Playback/PlaybackCoordinator.swift:102)
- `var streamGaveUp: ((MediaItem) -> Void)?` (Backend/Playback/PlaybackCoordinator.swift:104)
- `var animatedArtworkProvider: ((PlaybackCoordinator, MediaItem) -> MPMediaItemAnimatedArtwork?)?` (Backend/Playback/PlaybackCoordinator.swift:106)
- `var onPlaybackStarted: ((PlaybackCoordinator, MediaItem) -> Void)?` (Backend/Playback/PlaybackCoordinator.swift:108)
- `init(scrobbles: ScrobbleService)` (Backend/Playback/PlaybackCoordinator.swift:124)
- `func reportPlayFailure(_ error: Error, for track: MediaItem)` (Backend/Playback/PlaybackCoordinator.swift:179)
- `private(set) var currentTrackMissing` (Backend/Playback/PlaybackCoordinator.swift:225)
- `func reset()` (Backend/Playback/PlaybackCoordinator.swift:231)
- `func persistSession()` (Backend/Playback/PlaybackCoordinator.swift:252)
- `func play(_ track: MediaItem, queue newQueue: [MediaItem]? = nil, startAt: TimeInterval = 0, shuffle: Bool? = nil) async throws` (Backend/Playback/PlaybackCoordinator.swift:314)
- `func freshPreload(_ id: String) -> Preloaded?` (Backend/Playback/PlaybackCoordinator.swift:538)
- `func warmPreloads()` (Backend/Playback/PlaybackCoordinator.swift:556)
- `func lookUp(title: String, artist: String) -> LoadingSong` (Backend/Playback/PlaybackCoordinator.swift:844)
- `func endLookUp(_ song: LoadingSong) -> Bool` (Backend/Playback/PlaybackCoordinator.swift:850)
- `func togglePlayPause()` (Backend/Playback/PlaybackCoordinator.swift:928)
- `func setPlaying(_ playing: Bool)` (Backend/Playback/PlaybackCoordinator.swift:932)
- `func pause()` (Backend/Playback/PlaybackCoordinator.swift:952)
- `func seek(to time: TimeInterval)` (Backend/Playback/PlaybackCoordinator.swift:964)
- `func scrubLive(to time: TimeInterval)` (Backend/Playback/PlaybackCoordinator.swift:987)
- `func setVolume(_ newValue: Float)` (Backend/Playback/PlaybackCoordinator.swift:1013)
- `func skipToNext()` (Backend/Playback/PlaybackCoordinator.swift:1043)
- `func skipToPrevious()` (Backend/Playback/PlaybackCoordinator.swift:1055)
- `func playAtQueueIndex(_ index: Int)` (Backend/Playback/PlaybackCoordinator.swift:1075)
- `static let log` (Backend/Playback/PlaybackCoordinator.swift:1084)
- `func playNext(_ items: [MediaItem])` (Backend/Playback/PlaybackCoordinator.swift:1114)
- `func playAfter(_ items: [MediaItem])` (Backend/Playback/PlaybackCoordinator.swift:1125)
- `func moveUpNext(from sourceIndex: Int, to destIndex: Int)` (Backend/Playback/PlaybackCoordinator.swift:1135)
- `func removeFromUpNext(at upNextOffset: Int)` (Backend/Playback/PlaybackCoordinator.swift:1147)
- `func setPlaybackRate(_ newRate: Float)` (Backend/Playback/PlaybackCoordinator.swift:1157)
- `func setSleepTimer(minutes: Int?)` (Backend/Playback/PlaybackCoordinator.swift:1167)
- `func resume(queue items: [MediaItem], position: Int, listOrder order: [MediaItem], shuffled: Bool, repeatMode mode: RepeatMode, startAt: TimeInterval) async throws` (Backend/Playback/PlaybackCoordinator.swift:1203)
- `func setQueue(_ tracks: [MediaItem], position: Int)` (Backend/Playback/PlaybackCoordinator.swift:1215)
- `func toggleShuffle()` (Backend/Playback/PlaybackCoordinator.swift:1222)
- `func toggleCrossfade()` (Backend/Playback/PlaybackCoordinator.swift:1234)
- `func setRepeatMode(_ mode: RepeatMode)` (Backend/Playback/PlaybackCoordinator.swift:1239)
- `func republishNowPlaying()` (Backend/Playback/PlaybackCoordinator.swift:1419)
- `static let animated3x4Key` (Backend/Playback/PlaybackCoordinator.swift:1471)
- `static let animated1x1Key` (Backend/Playback/PlaybackCoordinator.swift:1472)
- `static var preferredAnimatedArtworkKey: String?` (Backend/Playback/PlaybackCoordinator.swift:1474)

### PlaybackCoordinator.PlaybackError (struct)

Declared: `Backend/Playback/PlaybackCoordinator.swift:14`

Used by 2 files: `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 2

Uses: AlbumDownloads, AlbumFactsStore, ArtworkDiary, ArtworkLoader, AudioEnvelope, CatalogMerge, CleanJobs, CreateService, DeadLinkRecovery, FileDefaults, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LocalSearchIndex, LyricLockScreenService, LyricVideoStore, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, NativeBackdrop, NetworkPath, NewestAnswer.Ticket, NowPlayingArtworkStore, PlainReason, PlayCount, PlayHistoryStore, PlaybackClock, PlaybackCoordinator.Preloaded, PlaybackCoordinator.RepeatMode, PlaybackCoordinator.SleepTimerMode, PlaybackRules, PlaybackRules.Engine, PlaybackSessionStore, PreloadStore, SafeLog, SavedPlaybackSession, ScrobbleService, SessionRecorder, SongDownload, SongLoading, SongLoudness, StreamAssetLoader, SystemVolume, Toast, Work

- `let reason: String` (Backend/Playback/PlaybackCoordinator.swift:15)
- `var errorDescription: String?` (Backend/Playback/PlaybackCoordinator.swift:16)

### PlaybackCoordinator.Preloaded (struct)

Declared: `Backend/Playback/PlaybackCoordinator.swift:79`

Used by: no other file.

Uses: AlbumDownloads, AlbumFactsStore, ArtworkDiary, ArtworkLoader, AudioEnvelope, CatalogMerge, CleanJobs, CreateService, DeadLinkRecovery, FileDefaults, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LocalSearchIndex, LyricLockScreenService, LyricVideoStore, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, NativeBackdrop, NetworkPath, NewestAnswer.Ticket, NowPlayingArtworkStore, PlainReason, PlayCount, PlayHistoryStore, PlaybackClock, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.RepeatMode, PlaybackCoordinator.SleepTimerMode, PlaybackRules, PlaybackRules.Engine, PlaybackSessionStore, PreloadStore, SafeLog, SavedPlaybackSession, ScrobbleService, SessionRecorder, SongDownload, SongLoading, SongLoudness, StreamAssetLoader, SystemVolume, Toast, Work

- `let url: URL` (Backend/Playback/PlaybackCoordinator.swift:79)
- `let asset: AVURLAsset?` (Backend/Playback/PlaybackCoordinator.swift:79)
- `let at: Date` (Backend/Playback/PlaybackCoordinator.swift:79)

### PlaybackCoordinator.RepeatMode (enum)

Declared: `Backend/Playback/PlaybackCoordinator.swift:12`

Used by 2 files: `Backend/History/SessionRecorder.swift` 2, `Backend/Playback/PlaybackRules+RepeatMode.swift` 1

Uses: AlbumDownloads, AlbumFactsStore, ArtworkDiary, ArtworkLoader, AudioEnvelope, CatalogMerge, CleanJobs, CreateService, DeadLinkRecovery, FileDefaults, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LocalSearchIndex, LyricLockScreenService, LyricVideoStore, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, NativeBackdrop, NetworkPath, NewestAnswer.Ticket, NowPlayingArtworkStore, PlainReason, PlayCount, PlayHistoryStore, PlaybackClock, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.Preloaded, PlaybackCoordinator.SleepTimerMode, PlaybackRules, PlaybackRules.Engine, PlaybackSessionStore, PreloadStore, SafeLog, SavedPlaybackSession, ScrobbleService, SessionRecorder, SongDownload, SongLoading, SongLoudness, StreamAssetLoader, SystemVolume, Toast, Work

Cases: off, all, one

### PlaybackCoordinator.SleepTimerMode (enum)

Declared: `Backend/Playback/PlaybackCoordinator.swift:42`

Used by: no other file.

Uses: AlbumDownloads, AlbumFactsStore, ArtworkDiary, ArtworkLoader, AudioEnvelope, CatalogMerge, CleanJobs, CreateService, DeadLinkRecovery, FileDefaults, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LocalSearchIndex, LyricLockScreenService, LyricVideoStore, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, NativeBackdrop, NetworkPath, NewestAnswer.Ticket, NowPlayingArtworkStore, PlainReason, PlayCount, PlayHistoryStore, PlaybackClock, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.Preloaded, PlaybackCoordinator.RepeatMode, PlaybackRules, PlaybackRules.Engine, PlaybackSessionStore, PreloadStore, SafeLog, SavedPlaybackSession, ScrobbleService, SessionRecorder, SongDownload, SongLoading, SongLoudness, StreamAssetLoader, SystemVolume, Toast, Work

Cases: off, untilDate, endOfCurrentTrack

### PlaybackSessionStore (class)

Declared: `Backend/Playback/PlaybackSessionStore.swift:46`

Used by 2 files: `Backend/Create/CreateService.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 3

Uses: DatabaseStore, FileDefaults, MediaItem, SavedFile, SavedMoveLog, SavedPlaybackSession

- `static let shared` (Backend/Playback/PlaybackSessionStore.swift:47)
- `init(file: SavedFile<SavedPlaybackSession> = PlaybackSessionStore.file, defaults: FileDefaults = .shared)` (Backend/Playback/PlaybackSessionStore.swift:56)
- `func save(_ session: SavedPlaybackSession)` (Backend/Playback/PlaybackSessionStore.swift:61)
- `func load() -> SavedPlaybackSession?` (Backend/Playback/PlaybackSessionStore.swift:65)
- `func clear()` (Backend/Playback/PlaybackSessionStore.swift:82)

### PreloadStore (enum)

Declared: `Backend/Playback/PreloadStore.swift:3`

Used by 5 files: `Backend/Create/CreateService.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 6, `Backend/Playback/SongLoudness.swift` 1

Uses: Hashing, RecordingPick, Work

- `static var folder: URL` (Backend/Playback/PreloadStore.swift:4)
- `static func stableStem(_ id: String) -> String` (Backend/Playback/PreloadStore.swift:12)
- `static func destination(for id: String, ext: String) -> URL` (Backend/Playback/PreloadStore.swift:16)
- `static func fileURL(for id: String) -> URL?` (Backend/Playback/PreloadStore.swift:26)
- `static func idsWithFiles(among ids: [String]) async -> Set<String>` (Backend/Playback/PreloadStore.swift:31)
- `static func fileURLInBackground(for id: String) async -> URL?` (Backend/Playback/PreloadStore.swift:41)
- `static func prune(keeping ids: Set<String>, protecting paths: Set<String>) -> Int` (Backend/Playback/PreloadStore.swift:46)
- `static func remove(_ url: URL)` (Backend/Playback/PreloadStore.swift:59)

### RangeTotal (enum)

Declared: `Backend/Playback/HTTPRange.swift:12`

Used by 1 files: `Backend/Playback/RangedDownload.swift` 1

- `static func verdict(_ total: Int64, most: Int64, free: Int64?) -> Verdict` (Backend/Playback/HTTPRange.swift:17)

### RangeTotal.Verdict (enum)

Declared: `Backend/Playback/HTTPRange.swift:13`

Used by: not traced (another type has the same name).

Cases: fits, tooBig, noRoom

### RangedDownload (enum)

Declared: `Backend/Playback/RangedDownload.swift:10`

Used by 1 files: `Backend/Library/OfflineDownloadManager.swift` 1

Uses: ArtworkDownload, DiskSpace, Locked, RangeTotal, SongDownload, StreamAssetLoader

- `static func download(from url: URL, to dest: URL, progress: ((Double) -> Void)? = nil) async throws -> URL` (Backend/Playback/RangedDownload.swift:72)

### RangedDownload.Failure (struct)

Declared: `Backend/Playback/RangedDownload.swift:11`

Used by: not traced (another type has the same name).

Uses: ArtworkDownload, DiskSpace, Locked, RangeTotal, SongDownload, StreamAssetLoader

- `let description: String` (Backend/Playback/RangedDownload.swift:12)

### SavedPlaybackSession (struct)

Declared: `Backend/Playback/PlaybackSessionStore.swift:3`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: DatabaseStore, FileDefaults, MediaItem, PlaybackSessionStore, SavedFile, SavedMoveLog

- `var track: MediaItem` (Backend/Playback/PlaybackSessionStore.swift:4)
- `var queue: [MediaItem]` (Backend/Playback/PlaybackSessionStore.swift:5)
- `var queuePosition: Int` (Backend/Playback/PlaybackSessionStore.swift:6)
- `var elapsed: TimeInterval` (Backend/Playback/PlaybackSessionStore.swift:7)
- `var queueDuration: TimeInterval?` (Backend/Playback/PlaybackSessionStore.swift:8)
- `var shuffled` (Backend/Playback/PlaybackSessionStore.swift:9)
- `var listOrder: [MediaItem]` (Backend/Playback/PlaybackSessionStore.swift:10)
- `init(track: MediaItem, queue: [MediaItem], queuePosition: Int, elapsed: TimeInterval, queueDuration: TimeInterval?, shuffled: Bool = false, listOrder: [MediaItem] = [])` (Backend/Playback/PlaybackSessionStore.swift:12)
- `init(from decoder: Decoder) throws` (Backend/Playback/PlaybackSessionStore.swift:24)
- `func rebasedToCurrentContainer() -> SavedPlaybackSession` (Backend/Playback/PlaybackSessionStore.swift:35)

### SongDownload (enum)

Declared: `Backend/Playback/RangedDownload.swift:128`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 2

Uses: ArtworkDownload, DiskSpace, Locked, RangeTotal, RangedDownload, StreamAssetLoader

- `static func fileExtension(for url: URL) -> String` (Backend/Playback/RangedDownload.swift:129)
- `static func file(from url: URL, to dest: URL, progress: ((Double) -> Void)? = nil) async throws -> URL` (Backend/Playback/RangedDownload.swift:133)

### SongLoading (class)

Declared: `Backend/Playback/StartPlayback.swift:59`

Used by 4 files: `Backend/Playback/PlaybackCoordinator.swift` 6, `Backend/State/LibraryStateShown.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/Shared/LoadingRingView.swift` 3

Uses: CatalogMerge, LoadingSong, MediaItem, MusicBackend, PlaybackRules, SongVideoChoice, StartPlayback, Toast

- `static let shared` (Backend/Playback/StartPlayback.swift:60)
- `private(set) var song: LoadingSong?` (Backend/Playback/StartPlayback.swift:68)
- `func set(_ next: LoadingSong?)` (Backend/Playback/StartPlayback.swift:70)
- `func shows(_ match: Match) -> Bool` (Backend/Playback/StartPlayback.swift:74)

### SongLoading.Match (enum)

Declared: `Backend/Playback/StartPlayback.swift:62`

Used by 2 files: `Backend/Search/SavedMatches.swift` 14, `Views/Shared/LoadingRingView.swift` 2

Uses: CatalogMerge, LoadingSong, MediaItem, MusicBackend, PlaybackRules, SongVideoChoice, StartPlayback, Toast

Cases: id, song, anySong

### SongLoudness (class)

Declared: `Backend/Playback/SongLoudness.swift:34`

Used by 3 files: `Backend/Playback/PlaybackCoordinator.swift` 4, `Views/Album/AlbumSongRow.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: AudioEnvelope, LoudnessBars, PreloadStore

- `static let shared` (Backend/Playback/SongLoudness.swift:35)
- `private(set) var envelope: AudioEnvelope?` (Backend/Playback/SongLoudness.swift:37)
- `private(set) var trackID: String?` (Backend/Playback/SongLoudness.swift:38)
- `func want()` (Backend/Playback/SongLoudness.swift:43)
- `func follow(_ id: String, playing url: URL)` (Backend/Playback/SongLoudness.swift:48)
- `func saved(_ id: String, at file: URL)` (Backend/Playback/SongLoudness.swift:59)
- `func clear()` (Backend/Playback/SongLoudness.swift:67)
- `func waveform(for id: String) -> [Float]?` (Backend/Playback/SongLoudness.swift:75)
- `func bars(at time: Double) -> [Double]?` (Backend/Playback/SongLoudness.swift:80)

### StartPlayback (enum)

Declared: `Backend/Playback/StartPlayback.swift:5`

Used by 22 files: `Backend/Search/CatalogProviders.swift` 1, `Views/Album/AlbumActionMenu.swift` 3, `Views/Album/AlbumActionRow.swift` 2, `Views/Album/LocalAlbumView.swift` 2, `Views/Album/OnlineAlbumView.swift` 2, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView.swift` 3, `Views/Create/CreateView.swift` 2, `Views/History/PlaylistHistoryView.swift` 1, `Views/Library/FavoritesView.swift` 2, `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LibraryPins.swift` 3, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 2, `Views/Library/PlaylistsView.swift` 2, `Views/NowPlaying/NativeNowPlaying.swift` 1, `Views/Search/SearchView.swift` 2, `Views/Settings/DirectoryListingView.swift` 2, `Views/Social/SocialSample.swift` 3, `Views/Stats/RadioView.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: CatalogMerge, LoadingSong, MediaItem, MusicBackend, PlaybackRules, SongLoading, SongLoading.Match, SongVideoChoice, Toast

- `static func album(_ given: [MediaItem], shuffled: Bool, onError: ((Error) -> Void)? = nil)` (Backend/Playback/StartPlayback.swift:6)
- `static func song(_ item: MediaItem, in list: [MediaItem], onError: ((Error) -> Void)? = nil)` (Backend/Playback/StartPlayback.swift:14)
- `static func song(_ item: MediaItem)` (Backend/Playback/StartPlayback.swift:19)
- `static func found(title: String, artist: String, _ find: () async -> MediaItem?)` (Backend/Playback/StartPlayback.swift:26)
- `static func shuffleMode(shuffled: Bool) -> Bool?` (Backend/Playback/StartPlayback.swift:47)
- `static func firstIndex(in items: [MediaItem], shuffled: Bool, isMissing: (MediaItem) -> Bool) -> Int` (Backend/Playback/StartPlayback.swift:51)

### StreamAssetLoader (class)

Declared: `Backend/Playback/StreamAssetLoader.swift:21`

Used by 4 files: `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Modules/ModuleRegistry.swift` 3, `Backend/Playback/PlaybackCoordinator.swift` 3, `Backend/Playback/RangedDownload.swift` 1

Uses: AddressCheck, Locked, SafeLog, Work

- `static let shared` (Backend/Playback/StreamAssetLoader.swift:22)
- `static var queue: DispatchQueue` (Backend/Playback/StreamAssetLoader.swift:25)
- `static func localURL(for remote: URL) -> URL?` (Backend/Playback/StreamAssetLoader.swift:44)
- `static func remoteURL(for local: URL) -> URL?` (Backend/Playback/StreamAssetLoader.swift:50)
- `static func servesWholeFile(_ url: URL) async -> Bool` (Backend/Playback/StreamAssetLoader.swift:69)
- `func resourceLoader(_ resourceLoader: AVAssetResourceLoader, shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest) -> Bool` (Backend/Playback/StreamAssetLoader.swift:176)
- `func resourceLoader(_ resourceLoader: AVAssetResourceLoader, didCancel loadingRequest: AVAssetResourceLoadingRequest)` (Backend/Playback/StreamAssetLoader.swift:201)

### SystemVolume (enum)

Declared: `Backend/Playback/SystemVolume.swift:6`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 10

- `static func prepare()` (Backend/Playback/SystemVolume.swift:42)
- `static var current: Float?` (Backend/Playback/SystemVolume.swift:46)
- `static func playerVolume(for volume: Float) -> Float` (Backend/Playback/SystemVolume.swift:50)
- `static func playerVolume(for volume: Float, systemSlider: Bool) -> Float` (Backend/Playback/SystemVolume.swift:54)
- `static func set(_ value: Float)` (Backend/Playback/SystemVolume.swift:58)

## Extensions here of types from elsewhere

### Data (a system type)

Extended in: `Backend/Playback/StreamAssetLoader.swift:348`


### Notification.Name (a system type)

Extended in: `Backend/Playback/NetworkPath.swift:56`

- `static let AMRNetworkPathChanged` (Backend/Playback/NetworkPath.swift:57)

### PlaybackRules (from Core-Playback)

Extended in: `Backend/Playback/PlaybackRules+RepeatMode.swift:3`

- `static func upcomingIndex(position: Int, count: Int, repeatMode: PlaybackCoordinator.RepeatMode) -> Int?` (Backend/Playback/PlaybackRules+RepeatMode.swift:4)

### URLRequest (a system type)

Extended in: `Backend/Playback/HTTPRange.swift:3`

- `static let rangePiece: Int64` (Backend/Playback/HTTPRange.swift:4)
- `init(url: URL, bytes: ClosedRange<Int64>)` (Backend/Playback/HTTPRange.swift:6)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### album (25 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:728`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:321`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:353`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:407`
- LibraryState: `Backend/State/LibraryState.swift:269`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:216`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:348`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:35`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:267`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:409`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:274`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:317`
- ShareText: `Core/Shared/ShareText.swift:6`
- SongShown: `Core/SongState/SongState.swift:34`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:509`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:165`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Playback/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Playback/NowPlayingArtwork.swift:92`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:10`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### asset (2 types)

- HandIcons: `Views/Shared/HandIcons.swift:5`, `Views/Shared/HandIcons.swift:10`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:79`

### at (12 types)

- HistoryStore.UndoOffer: `Backend/History/HistoryStore.swift:16`
- ItemDelta.Insert: `Core/History/HistoryModels.swift:14`
- Lantern.Mark: `Backend/Support/Lantern.swift:53`
- LibraryOperation: `Core/History/HistoryModels.swift:94`
- LoadingRing.Light: `Core/Shared/LoadingRing.swift:16`
- NamedSnapshot: `Core/History/HistoryModels.swift:109`
- PagerArrows: `Core/Album/AlbumShelf.swift:26`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:79`
- RevisionHeader: `Core/History/HistoryModels.swift:65`
- SessionPlace: `Core/History/ListeningSession.swift:25`
- SessionPlay: `Core/History/ListeningSession.swift:17`
- UndoLink: `Core/History/HistoryModels.swift:122`

### bars (2 types)

- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:19`
- SongLoudness: `Backend/Playback/SongLoudness.swift:80`

### canSkipNext (3 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:55`
- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:96`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:196`

### canSkipPrevious (3 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:61`
- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:97`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:197`

### clear (5 types)

- CleanBook: `Core/Clean/CleanRun.swift:84`
- CleanJobs: `Backend/Clean/CleanJobs.swift:59`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:82`
- SongLoudness: `Backend/Playback/SongLoudness.swift:67`

### clock (10 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:34`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:51`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:180`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:28`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:128`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:68`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:368`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:149`
- SongLength: `Core/Shared/SongLength.swift:20`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:75`

### count (17 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:195`
- LRUCache: `Backend/Store/LRUCache.swift:15`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- ShowAllButton: `Views/History/HistoryPieces.swift:68`
- SongComments: `Views/NowPlaying/SongComments.swift:94`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:550`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialGhost: `Views/Social/SocialProfile.swift:295`
- StoreLoad: `Backend/Store/Store.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### currentTrack (3 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:43`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:19`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:65`

### destination (2 types)

- AlbumPageLink: `Views/Album/AlbumPageLink.swift:41`
- PreloadStore: `Backend/Playback/PreloadStore.swift:16`

### displayArtist (2 types)

- MediaItem: `Core/Models/MusicModels.swift:134`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+MissingTracks.swift:31`

### displayTitle (2 types)

- MediaItem: `Core/Models/MusicModels.swift:133`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+MissingTracks.swift:28`

### download (4 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:478`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- SongShown: `Core/SongState/SongState.swift:43`

### duration (13 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:293`
- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:30`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:129`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### elapsed (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:38`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:13`
- PlayerSnapshot: `Core/History/ListeningSession.swift:91`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:7`

### envelope (2 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:10`
- SongLoudness: `Backend/Playback/SongLoudness.swift:37`

### errorDescription (8 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:42`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:18`
- ModuleError: `Backend/Modules/ModuleEngine.swift:772`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:16`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- SearchError: `Backend/Search/SearchProvider.swift:188`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:246`

### file (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### fileExtension (2 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:10`
- SongDownload: `Backend/Playback/RangedDownload.swift:129`

### fileURL (4 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:94`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:383`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:40`
- PreloadStore: `Backend/Playback/PreloadStore.swift:26`

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:53`
- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:73`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### follow (15 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- BottomStack: `Core/Shared/BottomStack.swift:94`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:84`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1615`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### found (7 types)

- CleanText: `Core/Clean/CleanRun.swift:166`
- CoverMisses: `Core/Artwork/SongCover.swift:140`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:10`
- StartPlayback: `Backend/Playback/StartPlayback.swift:26`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### heights (3 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:18`
- SheetFit: `Core/Shared/SheetFit.swift:56`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:65`

### high (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:10`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:43`

### isPlaying (9 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:20`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:30`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:16`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:52`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:23`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:182`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:22`
- PlayerSnapshot: `Core/History/ListeningSession.swift:94`
- SongRow: `Views/Album/AlbumSongRow.swift:16`

### level (2 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:13`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:8`

### listOrder (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:36`
- PlayerSnapshot: `Core/History/ListeningSession.swift:89`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:10`

### load (15 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:155`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- CoverPicture: `Views/Social/SongShareSheet.swift:242`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Store/ImageStore.swift:241`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:10`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/Store/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### localURL (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:123`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:30`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:44`

### log (5 types)

- FreezeLog.Saved: `Debug/FreezeLog.swift:19`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:1084`
- SavedFiles: `Backend/Store/SavedFile.swift:43`
- SavedMoveLog: `Backend/Store/SavedFile.swift:34`
- TouchLog: `Debug/TouchLog.swift:49`

### low (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:8`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:154`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Playback/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:26`

### mayPreload (2 types)

- NetworkPath: `Backend/Playback/NetworkPath.swift:36`
- PlaybackRules: `Core/Playback/PlaybackRules.swift:69`

### mid (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:9`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:9`

### pause (2 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:9`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:952`

### play (5 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:77`
- MusicVideoPlayer: `Backend/Search/CatalogProviders.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:314`
- SavedMatches: `Backend/Search/SavedMatches.swift:18`
- SocialPlay: `Views/Social/SocialSample.swift:85`, `Views/Social/SocialSample.swift:101`

### player (16 types)

- BackroomContextMenuButton: `Views/MCUIHost/BackroomAccessories.swift:127`
- BackroomController: `Views/MCUIHost/BackroomController.swift:9`
- BackroomFavoriteButton: `Views/MCUIHost/BackroomAccessories.swift:105`
- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:174`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:45`
- BackroomLookupView: `Views/MCUIHost/BackroomAccessories.swift:57`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:32`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:120`
- MCUIMount: `Views/MCUIHost/MCUIMount.swift:403`
- MiniPlayerSlot: `Views/NowPlaying/NativeNowPlaying.swift:506`
- MusicBackend: `Backend/Playback/MusicBackend.swift:10`
- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:37`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:107`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:42`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:124`
- PopupBarTransport: `Views/NowPlaying/PopupBar.swift:17`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:149`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:14`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:346`
- NowPlayingArtworkStore: `Backend/Playback/NowPlayingArtwork.swift:105`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

### prune (2 types)

- PreloadStore: `Backend/Playback/PreloadStore.swift:46`
- StoreDisk: `Backend/Store/StoreDisk.swift:42`

### queue (11 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:245`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:96`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Work/Work.swift:26`

### queuePosition (3 types)

- LibraryState: `Backend/State/LibraryState.swift:246`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:97`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:6`

### reach (2 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:6`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:10`

### reason (2 types)

- ModuleRegistry.FailedModule: `Backend/Modules/ModuleRegistry.swift:19`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:15`

### remove (13 types)

- AlbumOfflineCopies: `Views/Album/AlbumActionMenu.swift:229`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Store/ImageStore.swift:226`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:57`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/Store/SavedFile.swift:123`
- SavedFolder: `Backend/Store/SavedFolder.swift:149`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### render (3 types)

- CleanMixer: `Backend/Clean/CleanAudio.swift:315`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:22`
- NowPlayingArtwork: `Backend/Playback/NowPlayingArtwork.swift:26`

### repeatMode (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:40`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:32`
- PlayerSnapshot: `Core/History/ListeningSession.swift:93`
- SessionRecorder: `Backend/History/SessionRecorder.swift:104`, `Backend/History/SessionRecorder.swift:112`

### reset (2 types)

- ImportPlaylist: `Core/Import/ImportPlaylist.swift:29`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:231`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:56`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:1203`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:116`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:143`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/Store/SavedFile.swift:94`
- SavedFolder: `Backend/Store/SavedFolder.swift:145`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:24`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:66`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### search (6 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:310`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SearchProvider: `Backend/Search/SearchProvider.swift:169`
- SearchService: `Backend/Search/SearchService.swift:124`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:97`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Backend/Store/LRUCache.swift:28`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Work/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### shows (4 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- LoadingSong: `Core/Playback/PlaybackRules.swift:111`
- SongLoading: `Backend/Playback/StartPlayback.swift:74`

### shuffled (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:39`
- PlayerSnapshot: `Core/History/ListeningSession.swift:92`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:9`

### song (21 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:480`
- LibraryState: `Backend/State/LibraryState.swift:273`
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

### stampedAt (2 types)

- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:16`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:8`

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

### stop (8 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:350`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:290`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:157`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`

### time (18 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:37`
- ActivityRow: `Backend/Support/WorkActivity.swift:208`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:35`
- SocialListener: `Views/Social/SocialSample.swift:152`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:28`
- SocialReaction: `Views/Social/SocialSample.swift:47`
- SocialRecap: `Views/Social/SocialSample.swift:77`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:87`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:51`

### track (15 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:74`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:370`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:192`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### trackID (6 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:144`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`

### upcomingIndex (2 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:40`
- PlaybackRules: `Backend/Playback/PlaybackRules+RepeatMode.swift:4`

### videoPlayer (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:47`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:21`

### volume (2 types)

- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:55`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:31`

### warmUp (2 types)

- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:64`
- MusicBackend: `Backend/Playback/MusicBackend.swift:95`
