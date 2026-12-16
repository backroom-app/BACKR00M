# Backend-Playback

Folder `Backroom/Backend/Playback`: 29 files, 28 types, 281 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Playback (35), Backend-Work (14), Core-Models (12), Core-Support (8), Backend-Settings (6), Backend-Search (5), Core-Search (5), Views-Shared (5), Backend-Artwork (4), Backend-Modules (4), Backend-Downloads (3), Backend-History (3), Backend-Library (3), Backend-State (3), Backend-Clean (2), Backend-Create (2), Backend-LastFM (2), Backend-Lyrics (2), Backend-SavedData (2), Backend-Store (2), Backend-Support (2), Core-Library (2), Core-Shared (2), Debug (2), Views-NowPlaying (2), App (1), Core-Artwork (1), Core-Downloads (1), Core-Tracker (1), Views-Album (1), Views-Settings (1).

Its types are used from: Views-NowPlaying (26), Views-Album (13), Views-Library (12), Backend-Artwork (5), Backend-Library (5), Views-MCUIHost (5), Backend-Create (3), Backend-History (3), Backend-Modules (3), Backend-State (3), Views-History (3), Views-Social (3), App (2), Backend-AudioFiles (2), Backend-Lyrics (2), Views-Artist (2), Views-Create (2), Views-Settings (2), Views-Shared (2), Backend-Clean (1), Backend-Search (1), Debug (1), Views-Lyrics (1), Views-Onboarding (1), Views-Search (1), Views-Stats (1), Views-Trackers (1), Vitrine (1).

## Files

- `Backend/Playback/AudioEnvelope.swift`: AudioEnvelope
- `Backend/Playback/DeadLinkRecovery.swift`: DeadLinkRecovery
- `Backend/Playback/HTTPRange.swift`: RangeTotal, RangeTotal.Verdict, URLRequest (extension)
- `Backend/Playback/MusicBackend.swift`: MusicBackend
- `Backend/Playback/NetworkPath.swift`: NetworkPath, Notification.Name (extension)
- `Backend/Playback/PlaybackClock.swift`: PlaybackClock
- `Backend/Playback/PlaybackCoordinator+Crossfade.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+Engine.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+Interruptions.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+MissingTracks.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+Preload.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+QueueEdits.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+RateAndSleep.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+Session.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+StreamURL.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+Ticker.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator+Transport.swift`: PlaybackCoordinator (extension)
- `Backend/Playback/PlaybackCoordinator.swift`: PlaybackCoordinator, PlaybackCoordinator.OverlapState, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.Preloaded, PlaybackCoordinator.RepeatMode, PlaybackCoordinator.SleepTimerMode
- `Backend/Playback/PlaybackRules+RepeatMode.swift`: PlaybackRules (extension)
- `Backend/Playback/PlaybackSessionStore.swift`: PlaybackSessionStore, SavedPlaybackSession
- `Backend/Playback/PlayedSources.swift`: PlaybackResolver.ResolveError (extension), PlayedSources
- `Backend/Playback/PreloadStore.swift`: PreloadStore
- `Backend/Playback/RangedDownload.swift`: RangedDownload, RangedDownload.Failure, SongDownload
- `Backend/Playback/SongLoudness.swift`: LoudnessBars, SongLoudness
- `Backend/Playback/StartPlayback.swift`: PlayOrigin, SongLoading, SongLoading.Match, StartPlayback
- `Backend/Playback/StreamAssetLoader.swift`: Data (extension), StreamAssetLoader
- `Backend/Playback/SystemVolume.swift`: SystemVolume

## Types

### AudioEnvelope (struct)

Declared: `Backend/Playback/AudioEnvelope.swift:3`

Used by 6 files: `Backend/AudioFiles/AudioSpecs.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 1, `Backend/Playback/SongLoudness.swift` 3, `Views/NowPlaying/AppleBackdropView.swift` 1, `Views/NowPlaying/BackdropEngine.swift` 2, `Views/NowPlaying/NowPlayingProgressBars.swift` 4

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
- `static func scrubberBars(from energy: [Float]) -> [Float]` (Backend/Playback/AudioEnvelope.swift:142)
- `static func syntheticBars(seed: String) -> [Float]` (Backend/Playback/AudioEnvelope.swift:161)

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

Used by 37 files: `App/BackroomApp.swift` 1, `App/ContentView.swift` 4, `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 3, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Backend/Clean/CleanJobs.swift` 1, `Backend/Create/CreateService.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 3, `Backend/Lyrics/LyricLockScreenService.swift` 1, `Backend/Playback/StartPlayback.swift` 5, `Backend/State/LibraryStateShown.swift` 1, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumDetailPieces.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Create/CreateView.swift` 1, `Views/History/HistorySessionPlays.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/FlightVideo.swift` 3, `Views/NowPlaying/NativeMorphDriver.swift` 2, `Views/NowPlaying/NowPlayingView+Panes.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 3, `Views/NowPlaying/PopupTransition.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/NowPlaying/SongComments.swift` 1, `Views/NowPlaying/TransitionFrameCapture.swift` 1, `Views/NowPlaying/UpNextList.swift` 1, `Views/Onboarding/Tour.swift` 1, `Views/Settings/BackendSettingsView.swift` 7, `Views/Social/SocialProfile.swift` 2

Uses: AutoLibraryDownloader, Covers, LibraryMirrors, LyricLockScreenService, MediaItem, ModuleRegistry, PlaybackCoordinator, PlaybackResolver, ScrobbleService, SearchService

- `static let shared` (Backend/Playback/MusicBackend.swift:6)
- `let scrobbleService: ScrobbleService` (Backend/Playback/MusicBackend.swift:8)
- `let search` (Backend/Playback/MusicBackend.swift:9)
- `let player: PlaybackCoordinator` (Backend/Playback/MusicBackend.swift:10)
- `func warmUp() async` (Backend/Playback/MusicBackend.swift:69)

### NetworkPath (enum)

Declared: `Backend/Playback/NetworkPath.swift:4`

Used by 6 files: `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/History/RoadPacks.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 5, `Backend/Playback/PlaybackCoordinator+Interruptions.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 2

Uses: Locked, PlaybackRules, Work

- `static func mayPreload(wifiOnly: Bool) -> Bool` (Backend/Playback/NetworkPath.swift:36)
- `static var isOnline: Bool?` (Backend/Playback/NetworkPath.swift:41)
- `static var isMetered: Bool?` (Backend/Playback/NetworkPath.swift:46)
- `static var isConstrained: Bool?` (Backend/Playback/NetworkPath.swift:51)
- `static func start()` (Backend/Playback/NetworkPath.swift:56)

### PlayOrigin (class)

Declared: `Backend/Playback/StartPlayback.swift:70`

Used by 1 files: `Views/Library/SongListPage.swift` 1

Uses: CatalogMerge, ListPlayOrigin, LoadingSong, MediaItem, MiniBarSlide, MusicBackend, PlaybackRules, SongLoading, SongLoading.Match, SongVideoChoice, StartPlayback, Toast

- `static let shared` (Backend/Playback/StartPlayback.swift:71)
- `private(set) var current: ListPlayOrigin?` (Backend/Playback/StartPlayback.swift:72)
- `func started(_ list: String?, _ queue: [MediaItem])` (Backend/Playback/StartPlayback.swift:74)

### PlaybackClock (class)

Declared: `Backend/Playback/PlaybackClock.swift:4`

Used by 8 files: `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/Lyrics/LyricsPane.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 2, `Views/NowPlaying/PopupBar.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/NowPlaying/SongCommentsViews.swift` 2, `Vitrine/VitrineNowPlayingAdapter.swift` 1

- `var time: TimeInterval` (Backend/Playback/PlaybackClock.swift:5)
- `private(set) var stampedAt` (Backend/Playback/PlaybackClock.swift:8)

### PlaybackCoordinator (class)

Declared: `Backend/Playback/PlaybackCoordinator.swift:12`; extended: `Backend/Playback/PlaybackCoordinator+Crossfade.swift:11`, `Backend/Playback/PlaybackCoordinator+Engine.swift:11`, `Backend/Playback/PlaybackCoordinator+Interruptions.swift:11`, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift:10`, `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift:11`, `Backend/Playback/PlaybackCoordinator+Preload.swift:11`, `Backend/Playback/PlaybackCoordinator+QueueEdits.swift:11`, `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:10`, `Backend/Playback/PlaybackCoordinator+RateAndSleep.swift:11`, `Backend/Playback/PlaybackCoordinator+Session.swift:11`, `Backend/Playback/PlaybackCoordinator+StreamURL.swift:10`, `Backend/Playback/PlaybackCoordinator+Ticker.swift:11`, `Backend/Playback/PlaybackCoordinator+Transport.swift:11`

Used by 19 files: `Backend/Artwork/AnimatedArtworkService.swift` 3, `Backend/History/SessionRecorder.swift` 4, `Backend/Lyrics/LyricLockScreenService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/MusicBackend.swift` 4, `Backend/Playback/PlaybackRules+RepeatMode.swift` 1, `Backend/State/LibraryMirrors.swift` 1, `Debug/LaunchHooks.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/MCUIHost/BackroomAccessories.swift` 5, `Views/MCUIHost/BackroomController.swift` 3, `Views/MCUIHost/MCUIFeed.swift` 2, `Views/MCUIHost/MCUIFrame.swift` 3, `Views/MCUIHost/MCUIMount.swift` 3, `Views/NowPlaying/NativeNowPlaying.swift` 7, `Views/NowPlaying/NowPlayingHost.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 3, `Views/NowPlaying/PopupBar.swift` 3

Uses: AlbumDownloads, AlbumEditionKey, AlbumFactsStore, ArtworkLoader, AudioEnvelope, CacheMisses, CatalogMerge, CleanJobs, CleanLibrary, Covers, CreateService, DeadLinkRecovery, DownloadNames, FileDefaults, HostedSheet, LaunchProbe, LibraryState, LibraryTwin, ListenClock, ListenerFacingError, LoadingSong, LockScreenSync, LockScreenSync.Command, LyricLockScreenService, MediaItem, ModSettings, ModuleRegistry, ModulesView, NativeBackdrop, NetworkPath, OfflineDownloadManager, PlainReason, PlayCount, PlayHistoryStore, PlayNextChain, PlaybackClock, PlaybackRules, PlaybackRules.Engine, PlaybackSessionStore, PlayedSource, PlayedSources, PreloadStore, PreviewAudio, PreviewRefused, SafeLog, SavedPlaybackSession, ScrobbleService, SessionRecorder, SongCover.Shown, SongDownload, SongLoading, SongLoudness, StallError, StallWatch, StreamAssetLoader, SystemVolume, Toast, Toast.Action, TouchLog, TrackerTakes, Work

- `func cancelOverlap()` (Backend/Playback/PlaybackCoordinator+Crossfade.swift:36)
- `func completeOverlap()` (Backend/Playback/PlaybackCoordinator+Crossfade.swift:47)
- `func crossfadeTick()` (Backend/Playback/PlaybackCoordinator+Crossfade.swift:85)
- `func toggleCrossfade()` (Backend/Playback/PlaybackCoordinator+Crossfade.swift:121)
- `func makePlayerItem(for url: URL) -> AVPlayerItem` (Backend/Playback/PlaybackCoordinator+Engine.swift:12)
- `func startEngine(for track: MediaItem, url: URL, startAt: TimeInterval = 0) async throws` (Backend/Playback/PlaybackCoordinator+Engine.swift:26)
- `func endLoading()` (Backend/Playback/PlaybackCoordinator+Engine.swift:124)
- `func lookUp(title: String, artist: String) -> LoadingSong` (Backend/Playback/PlaybackCoordinator+Engine.swift:129)
- `func endLookUp(_ song: LoadingSong) -> Bool` (Backend/Playback/PlaybackCoordinator+Engine.swift:135)
- `func endLoadingOfCurrentSong()` (Backend/Playback/PlaybackCoordinator+Engine.swift:141)
- `func watchLink(_ item: AVPlayerItem, track: MediaItem, url: URL)` (Backend/Playback/PlaybackCoordinator+Engine.swift:146)
- `func dropEngine()` (Backend/Playback/PlaybackCoordinator+Engine.swift:198)
- `func configureAudioSession() throws` (Backend/Playback/PlaybackCoordinator+Engine.swift:212)
- `func networkChanged()` (Backend/Playback/PlaybackCoordinator+Interruptions.swift:12)
- `func handleInterruption(_ note: Notification)` (Backend/Playback/PlaybackCoordinator+Interruptions.swift:22)
- `func handleRouteChange(_ note: Notification)` (Backend/Playback/PlaybackCoordinator+Interruptions.swift:47)
- `func followStall(_ player: AVPlayer, engine: PlaybackRules.Engine)` (Backend/Playback/PlaybackCoordinator+Interruptions.swift:53)
- `func revalidateCurrentTrack()` (Backend/Playback/PlaybackCoordinator+Interruptions.swift:76)
- `func isTrackMissing(_ track: MediaItem) -> Bool` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:11)
- `static func libraryTwin(for track: MediaItem, in library: [MediaItem]) -> MediaItem?` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:16)
- `func displayTitle(for track: MediaItem) -> String` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:28)
- `func displayArtist(for track: MediaItem) -> String` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:31)
- `func displayCover(for track: MediaItem) -> Covers.Shown` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:37)
- `static func pruningMissingFiles(_ items: [MediaItem]) -> [MediaItem]` (Backend/Playback/PlaybackCoordinator+MissingTracks.swift:42)
- `func republishNowPlaying()` (Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift:12)
- `func updateNowPlayingInfo(force: Bool = false, advancing: Bool = true)` (Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift:17)
- `static var preferredAnimatedArtworkKey: String?` (Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift:51)
- `func remote(_ command: LockScreenSync.Command)` (Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift:58)
- `func wireRemoteCommandsIfNeeded()` (Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift:63)
- `func freshPreload(_ id: String) -> Preloaded?` (Backend/Playback/PlaybackCoordinator+Preload.swift:12)
- `func warmPreloads()` (Backend/Playback/PlaybackCoordinator+Preload.swift:30)
- `func schedulePreload()` (Backend/Playback/PlaybackCoordinator+Preload.swift:35)
- `func pumpCache()` (Backend/Playback/PlaybackCoordinator+Preload.swift:111)
- `func holdPreloadsUntilBuffered(_ item: AVPlayerItem, url: URL)` (Backend/Playback/PlaybackCoordinator+Preload.swift:134)
- `func restartCurrent()` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:12)
- `func stopAtQueueEnd()` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:21)
- `func playQueueEntry(at index: Int, rollbackTo oldPosition: Int)` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:33)
- `func playNext(_ items: [MediaItem])` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:59)
- `func playAfter(_ items: [MediaItem])` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:70)
- `func addFromSwipe(_ items: [MediaItem])` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:80)
- `func moveUpNext(from sourceIndex: Int, to destIndex: Int)` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:113)
- `func removeFromUpNext(at upNextOffset: Int)` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:125)
- `func setQueue(_ tracks: [MediaItem], position: Int)` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:134)
- `func toggleShuffle()` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:141)
- `func setRepeatMode(_ mode: RepeatMode)` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:153)
- `func trackDidFinish(item: AVPlayerItem? = nil)` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:159)
- `func advance()` (Backend/Playback/PlaybackCoordinator+QueueEdits.swift:186)
- `func windowTracks() -> (ahead: [MediaItem], behind: [MediaItem])` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:11)
- `func upcomingIndex() -> Int?` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:40)
- `func previewNext() -> MediaItem?` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:44)
- `func previewPrevious() -> MediaItem?` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:49)
- `func canSkipNext() -> Bool` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:55)
- `func canSkipPrevious() -> Bool` (Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:61)
- `func setPlaybackRate(_ newRate: Float)` (Backend/Playback/PlaybackCoordinator+RateAndSleep.swift:12)
- `func setSleepTimer(minutes: Int?)` (Backend/Playback/PlaybackCoordinator+RateAndSleep.swift:22)
- `func endSleepTimer()` (Backend/Playback/PlaybackCoordinator+RateAndSleep.swift:28)
- `func sleepTimeIsUp()` (Backend/Playback/PlaybackCoordinator+RateAndSleep.swift:36)
- `func continueSleepFade(since start: Date)` (Backend/Playback/PlaybackCoordinator+RateAndSleep.swift:48)
- `func persistSession()` (Backend/Playback/PlaybackCoordinator+Session.swift:12)
- `var sessionFingerprint: String` (Backend/Playback/PlaybackCoordinator+Session.swift:31)
- `func restoreLastSession() -> Bool` (Backend/Playback/PlaybackCoordinator+Session.swift:36)
- `func resumeRestoredTrack()` (Backend/Playback/PlaybackCoordinator+Session.swift:59)
- `func resume(queue items: [MediaItem], position: Int, listOrder order: [MediaItem], shuffled: Bool, repeatMode mode: RepeatMode, startAt: TimeInterval) async throws` (Backend/Playback/PlaybackCoordinator+Session.swift:73)
- `func resolveStreamURL(for track: MediaItem, fromWeb: Bool = false) async throws -> URL` (Backend/Playback/PlaybackCoordinator+StreamURL.swift:11)
- `func savedOnPhone(_ track: MediaItem) -> Bool` (Backend/Playback/PlaybackCoordinator+StreamURL.swift:15)
- `func playbackURL(for track: MediaItem, bypassPreload: Bool = false, localMatches: Bool = true, fromWeb: Bool = false) async throws -> URL` (Backend/Playback/PlaybackCoordinator+StreamURL.swift:21)
- `func startTicker()` (Backend/Playback/PlaybackCoordinator+Ticker.swift:12)
- `func togglePlayPause()` (Backend/Playback/PlaybackCoordinator+Transport.swift:12)
- `func setPlaying(_ playing: Bool)` (Backend/Playback/PlaybackCoordinator+Transport.swift:16)
- `func pause()` (Backend/Playback/PlaybackCoordinator+Transport.swift:42)
- `func seek(to time: TimeInterval)` (Backend/Playback/PlaybackCoordinator+Transport.swift:54)
- `func scrubLive(to time: TimeInterval)` (Backend/Playback/PlaybackCoordinator+Transport.swift:77)
- `func forgetLiveScrub()` (Backend/Playback/PlaybackCoordinator+Transport.swift:98)
- `func setVolume(_ newValue: Float)` (Backend/Playback/PlaybackCoordinator+Transport.swift:103)
- `func syncVolumeFromSystem(reported: Float? = nil)` (Backend/Playback/PlaybackCoordinator+Transport.swift:111)
- `func startVolumeWatch()` (Backend/Playback/PlaybackCoordinator+Transport.swift:120)
- `func stopVolumeWatch()` (Backend/Playback/PlaybackCoordinator+Transport.swift:128)
- `func skipToNext()` (Backend/Playback/PlaybackCoordinator+Transport.swift:132)
- `func skipToPrevious()` (Backend/Playback/PlaybackCoordinator+Transport.swift:144)
- `func playAtQueueIndex(_ index: Int)` (Backend/Playback/PlaybackCoordinator+Transport.swift:164)
- `var currentTrack: MediaItem?` (Backend/Playback/PlaybackCoordinator.swift:20)
- `var videoPlayer: AVPlayer?` (Backend/Playback/PlaybackCoordinator.swift:22)
- `var isPlaying` (Backend/Playback/PlaybackCoordinator.swift:23)
- `var loadingTrackID: String?` (Backend/Playback/PlaybackCoordinator.swift:24)
- `var loadingWatch: AnyCancellable?` (Backend/Playback/PlaybackCoordinator.swift:25)
- `var scrubTarget: CMTime?` (Backend/Playback/PlaybackCoordinator.swift:26)
- `var scrubSeeking` (Backend/Playback/PlaybackCoordinator.swift:27)
- `var scrubbing` (Backend/Playback/PlaybackCoordinator.swift:28)
- `let clock` (Backend/Playback/PlaybackCoordinator.swift:29)
- `var currentTime: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:30)
- `var duration: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:31)
- `var volume: Float` (Backend/Playback/PlaybackCoordinator.swift:32)
- `var repeatMode: RepeatMode` (Backend/Playback/PlaybackCoordinator.swift:33)
- `var isShuffled` (Backend/Playback/PlaybackCoordinator.swift:34)
- `var listOrder: [MediaItem]` (Backend/Playback/PlaybackCoordinator.swift:35)
- `var unshuffledOrder: [MediaItem]` (Backend/Playback/PlaybackCoordinator.swift:36)
- `var shuffleOrder: PlaybackRules.ShuffleOrder` (Backend/Playback/PlaybackCoordinator.swift:37)
- `static let crossfadeKey` (Backend/Playback/PlaybackCoordinator.swift:38)
- `var isCrossfadeEnabled: Bool` (Backend/Playback/PlaybackCoordinator.swift:39)
- `var playbackRate: Float` (Backend/Playback/PlaybackCoordinator.swift:41)
- `var sleepTimerMode: SleepTimerMode` (Backend/Playback/PlaybackCoordinator.swift:48)
- `var sleepTimerRemainingSeconds: TimeInterval?` (Backend/Playback/PlaybackCoordinator.swift:49)
- `var sleepFadeStartedAt: Date?` (Backend/Playback/PlaybackCoordinator.swift:56)
- `static let sleepFadeLength: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:57)
- `var listen` (Backend/Playback/PlaybackCoordinator.swift:59)
- `var plays` (Backend/Playback/PlaybackCoordinator.swift:60)
- `var resolvingPlay: Newest.Ticket?` (Backend/Playback/PlaybackCoordinator.swift:61)
- `var endHeldDuringResolve: AVPlayerItem?` (Backend/Playback/PlaybackCoordinator.swift:62)
- `var overlaps` (Backend/Playback/PlaybackCoordinator.swift:63)
- `var overlapResolving` (Backend/Playback/PlaybackCoordinator.swift:64)
- `var currentPlayerItem: AVPlayerItem?` (Backend/Playback/PlaybackCoordinator.swift:65)
- `var overlap: OverlapState?` (Backend/Playback/PlaybackCoordinator.swift:77)
- `var overlapEndObserver: AnyCancellable?` (Backend/Playback/PlaybackCoordinator.swift:78)
- `var overlapExhaustedTrackID: String?` (Backend/Playback/PlaybackCoordinator.swift:79)
- `var preloaded: [String: Preloaded]` (Backend/Playback/PlaybackCoordinator.swift:81)
- `var preloadTask: Task<Void, Never>?` (Backend/Playback/PlaybackCoordinator.swift:82)
- `var preloadIDs: [String]` (Backend/Playback/PlaybackCoordinator.swift:83)
- `var diskPreloadEnabled` (Backend/Playback/PlaybackCoordinator.swift:84)
- `var cacheWanted: [MediaItem]` (Backend/Playback/PlaybackCoordinator.swift:85)
- `var cacheTasks: [String: Task<Void, Never>]` (Backend/Playback/PlaybackCoordinator.swift:86)
- `var cacheTokens: [String: UUID]` (Backend/Playback/PlaybackCoordinator.swift:87)
- `static let cacheConcurrency` (Backend/Playback/PlaybackCoordinator.swift:88)
- `var cacheTries` (Backend/Playback/PlaybackCoordinator.swift:89)
- `var cacheRefused` (Backend/Playback/PlaybackCoordinator.swift:90)
- `var envelopeWarmedID: String?` (Backend/Playback/PlaybackCoordinator.swift:91)
- `weak var bufferingItem: AVPlayerItem?` (Backend/Playback/PlaybackCoordinator.swift:92)
- `var bufferWatch: AnyCancellable?` (Backend/Playback/PlaybackCoordinator.swift:93)
- `var keptThisSession: [String]` (Backend/Playback/PlaybackCoordinator.swift:94)
- `static let sessionCap` (Backend/Playback/PlaybackCoordinator.swift:96)
- `var queue: [MediaItem]` (Backend/Playback/PlaybackCoordinator.swift:97)
- `var queuePosition` (Backend/Playback/PlaybackCoordinator.swift:98)
- `var swipeChain` (Backend/Playback/PlaybackCoordinator.swift:99)
- `let scrobbles: ScrobbleService` (Backend/Playback/PlaybackCoordinator.swift:101)
- `var streamResolver: ((MediaItem) async throws -> URL)?` (Backend/Playback/PlaybackCoordinator.swift:104)
- `var streamGaveUp: ((MediaItem) -> Void)?` (Backend/Playback/PlaybackCoordinator.swift:106)
- `var animatedArtworkProvider: ((PlaybackCoordinator, MediaItem) -> MPMediaItemAnimatedArtwork?)?` (Backend/Playback/PlaybackCoordinator.swift:108)
- `var onPlaybackStarted: ((PlaybackCoordinator, MediaItem) -> Void)?` (Backend/Playback/PlaybackCoordinator.swift:110)
- `var avPlayer: AVPlayer?` (Backend/Playback/PlaybackCoordinator.swift:112)
- `let deadLinks` (Backend/Playback/PlaybackCoordinator.swift:113)
- `var pausedByUser` (Backend/Playback/PlaybackCoordinator.swift:114)
- `var avEndObserver: AnyCancellable?` (Backend/Playback/PlaybackCoordinator.swift:117)
- `var tickTimer: Timer?` (Backend/Playback/PlaybackCoordinator.swift:118)
- `var remoteCommandsWired` (Backend/Playback/PlaybackCoordinator.swift:119)
- `var lastSessionSaveAt` (Backend/Playback/PlaybackCoordinator.swift:120)
- `var lastSessionFingerprint` (Backend/Playback/PlaybackCoordinator.swift:121)
- `var pendingSeekTarget: TimeInterval?` (Backend/Playback/PlaybackCoordinator.swift:122)
- `var seekIssuedAt: Date?` (Backend/Playback/PlaybackCoordinator.swift:123)
- `var silentElapsed: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:124)
- `init(scrobbles: ScrobbleService)` (Backend/Playback/PlaybackCoordinator.swift:126)
- `var waitingForNetwork` (Backend/Playback/PlaybackCoordinator.swift:172)
- `func reportPlayFailure(_ error: Error, for track: MediaItem)` (Backend/Playback/PlaybackCoordinator.swift:174)
- `var pausedByInterruption` (Backend/Playback/PlaybackCoordinator.swift:199)
- `var stall` (Backend/Playback/PlaybackCoordinator.swift:201)
- `var currentTrackMissing` (Backend/Playback/PlaybackCoordinator.swift:203)
- `func reset()` (Backend/Playback/PlaybackCoordinator.swift:205)
- `func play(_ track: MediaItem, queue newQueue: [MediaItem]? = nil, startAt: TimeInterval = 0, shuffle: Bool? = nil) async throws` (Backend/Playback/PlaybackCoordinator.swift:226)
- `func recordListen(of track: MediaItem)` (Backend/Playback/PlaybackCoordinator.swift:289)
- `var lengthWatch: AnyCancellable?` (Backend/Playback/PlaybackCoordinator.swift:305)
- `var lastUserVolumeAt` (Backend/Playback/PlaybackCoordinator.swift:307)
- `var volumeWatch: NSKeyValueObservation?` (Backend/Playback/PlaybackCoordinator.swift:309)
- `static let log` (Backend/Playback/PlaybackCoordinator.swift:311)
- `static let resolvedLinkLifetime: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:312)
- `static let restartThreshold: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:313)
- `var timingTapAt: CFAbsoluteTime?` (Backend/Playback/PlaybackCoordinator.swift:315)
- `var lastLockScreen: LockScreenSync.State?` (Backend/Playback/PlaybackCoordinator.swift:317)
- `static let animated3x4Key` (Backend/Playback/PlaybackCoordinator.swift:319)
- `static let animated1x1Key` (Backend/Playback/PlaybackCoordinator.swift:320)

### PlaybackCoordinator.OverlapState (struct)

Declared: `Backend/Playback/PlaybackCoordinator.swift:66`

Used by 1 files: `Backend/Playback/PlaybackCoordinator+Crossfade.swift` 1

Uses: AlbumFactsStore, CacheMisses, CatalogMerge, DeadLinkRecovery, FileDefaults, HostedSheet, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LockScreenSync, MediaItem, ModSettings, ModuleRegistry, ModulesView, NetworkPath, PlainReason, PlayCount, PlayHistoryStore, PlayNextChain, PlaybackClock, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.Preloaded, PlaybackCoordinator.RepeatMode, PlaybackCoordinator.SleepTimerMode, PlaybackRules, ScrobbleService, SessionRecorder, SongLoading, SongLoudness, StallWatch, SystemVolume, Toast, Toast.Action, Work

- `var incoming: AVPlayer` (Backend/Playback/PlaybackCoordinator.swift:67)
- `var incomingItem: AVPlayerItem` (Backend/Playback/PlaybackCoordinator.swift:68)
- `var track: MediaItem` (Backend/Playback/PlaybackCoordinator.swift:69)
- `var index: Int` (Backend/Playback/PlaybackCoordinator.swift:70)
- `var elapsed: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:71)
- `var window: TimeInterval` (Backend/Playback/PlaybackCoordinator.swift:72)
- `var oldBaseVolume: Float` (Backend/Playback/PlaybackCoordinator.swift:73)
- `var newTargetVolume: Float` (Backend/Playback/PlaybackCoordinator.swift:74)
- `var url: URL` (Backend/Playback/PlaybackCoordinator.swift:75)

### PlaybackCoordinator.PlaybackError (struct)

Declared: `Backend/Playback/PlaybackCoordinator.swift:15`

Used by 3 files: `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/PlaybackCoordinator+Crossfade.swift` 1, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 2

Uses: AlbumFactsStore, CacheMisses, CatalogMerge, DeadLinkRecovery, FileDefaults, HostedSheet, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LockScreenSync, MediaItem, ModSettings, ModuleRegistry, ModulesView, NetworkPath, PlainReason, PlayCount, PlayHistoryStore, PlayNextChain, PlaybackClock, PlaybackCoordinator.OverlapState, PlaybackCoordinator.Preloaded, PlaybackCoordinator.RepeatMode, PlaybackCoordinator.SleepTimerMode, PlaybackRules, ScrobbleService, SessionRecorder, SongLoading, SongLoudness, StallWatch, SystemVolume, Toast, Toast.Action, Work

- `let reason: String` (Backend/Playback/PlaybackCoordinator.swift:16)
- `var errorDescription: String?` (Backend/Playback/PlaybackCoordinator.swift:17)

### PlaybackCoordinator.Preloaded (struct)

Declared: `Backend/Playback/PlaybackCoordinator.swift:80`

Used by 1 files: `Backend/Playback/PlaybackCoordinator+Preload.swift` 3

Uses: AlbumFactsStore, CacheMisses, CatalogMerge, DeadLinkRecovery, FileDefaults, HostedSheet, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LockScreenSync, MediaItem, ModSettings, ModuleRegistry, ModulesView, NetworkPath, PlainReason, PlayCount, PlayHistoryStore, PlayNextChain, PlaybackClock, PlaybackCoordinator.OverlapState, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.RepeatMode, PlaybackCoordinator.SleepTimerMode, PlaybackRules, ScrobbleService, SessionRecorder, SongLoading, SongLoudness, StallWatch, SystemVolume, Toast, Toast.Action, Work

- `let url: URL` (Backend/Playback/PlaybackCoordinator.swift:80)
- `let asset: AVURLAsset?` (Backend/Playback/PlaybackCoordinator.swift:80)
- `let at: Date` (Backend/Playback/PlaybackCoordinator.swift:80)

### PlaybackCoordinator.RepeatMode (enum)

Declared: `Backend/Playback/PlaybackCoordinator.swift:13`

Used by 4 files: `Backend/History/SessionRecorder.swift` 2, `Backend/Playback/PlaybackCoordinator+QueueEdits.swift` 1, `Backend/Playback/PlaybackCoordinator+Session.swift` 1, `Backend/Playback/PlaybackRules+RepeatMode.swift` 1

Uses: AlbumFactsStore, CacheMisses, CatalogMerge, DeadLinkRecovery, FileDefaults, HostedSheet, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LockScreenSync, MediaItem, ModSettings, ModuleRegistry, ModulesView, NetworkPath, PlainReason, PlayCount, PlayHistoryStore, PlayNextChain, PlaybackClock, PlaybackCoordinator.OverlapState, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.Preloaded, PlaybackCoordinator.SleepTimerMode, PlaybackRules, ScrobbleService, SessionRecorder, SongLoading, SongLoudness, StallWatch, SystemVolume, Toast, Toast.Action, Work

Cases: off, all, one

### PlaybackCoordinator.SleepTimerMode (enum)

Declared: `Backend/Playback/PlaybackCoordinator.swift:43`

Used by: no other file.

Uses: AlbumFactsStore, CacheMisses, CatalogMerge, DeadLinkRecovery, FileDefaults, HostedSheet, LaunchProbe, LibraryState, ListenClock, ListenerFacingError, LoadingSong, LockScreenSync, MediaItem, ModSettings, ModuleRegistry, ModulesView, NetworkPath, PlainReason, PlayCount, PlayHistoryStore, PlayNextChain, PlaybackClock, PlaybackCoordinator.OverlapState, PlaybackCoordinator.PlaybackError, PlaybackCoordinator.Preloaded, PlaybackCoordinator.RepeatMode, PlaybackRules, ScrobbleService, SessionRecorder, SongLoading, SongLoudness, StallWatch, SystemVolume, Toast, Toast.Action, Work

Cases: off, untilDate, endOfCurrentTrack

### PlaybackSessionStore (class)

Declared: `Backend/Playback/PlaybackSessionStore.swift:46`

Used by 2 files: `Backend/Create/CreateService.swift` 2, `Backend/Playback/PlaybackCoordinator+Session.swift` 3

Uses: DatabaseStore, FileDefaults, MediaItem, SavedFile, SavedMoveLog, SavedPlaybackSession

- `static let shared` (Backend/Playback/PlaybackSessionStore.swift:47)
- `init(file: SavedFile<SavedPlaybackSession> = PlaybackSessionStore.file, defaults: FileDefaults = .shared)` (Backend/Playback/PlaybackSessionStore.swift:56)
- `func save(_ session: SavedPlaybackSession)` (Backend/Playback/PlaybackSessionStore.swift:61)
- `func load() -> SavedPlaybackSession?` (Backend/Playback/PlaybackSessionStore.swift:65)
- `func clear()` (Backend/Playback/PlaybackSessionStore.swift:82)

### PlayedSources (enum)

Declared: `Backend/Playback/PlayedSources.swift:4`

Used by 2 files: `Backend/AudioFiles/AudioSpecs.swift` 2, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 1

Uses: ListenerFacingError, PlaybackResolver, PlaybackResolver.ResolveError, PlayedSource, Store, StorePolicy

- `static func record(_ source: PlayedSource, for trackID: String)` (Backend/Playback/PlayedSources.swift:13)
- `static func of(_ trackID: String) -> PlayedSource?` (Backend/Playback/PlayedSources.swift:17)

### PreloadStore (enum)

Declared: `Backend/Playback/PreloadStore.swift:3`

Used by 5 files: `Backend/Create/CreateService.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Playback/PlaybackCoordinator+Preload.swift` 6, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 1, `Backend/Playback/SongLoudness.swift` 1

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

Uses: BoundedFetch, DiskSpace, Locked, RangeTotal, SongDownload, StreamAssetLoader

- `static func download(from url: URL, to dest: URL, progress: ((Double) -> Void)? = nil) async throws -> URL` (Backend/Playback/RangedDownload.swift:72)

### RangedDownload.Failure (struct)

Declared: `Backend/Playback/RangedDownload.swift:11`

Used by: not traced (another type has the same name).

Uses: BoundedFetch, DiskSpace, Locked, RangeTotal, SongDownload, StreamAssetLoader

- `let description: String` (Backend/Playback/RangedDownload.swift:12)

### SavedPlaybackSession (struct)

Declared: `Backend/Playback/PlaybackSessionStore.swift:3`

Used by 1 files: `Backend/Playback/PlaybackCoordinator+Session.swift` 1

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

Used by 1 files: `Backend/Playback/PlaybackCoordinator+Preload.swift` 2

Uses: BoundedFetch, DiskSpace, Locked, RangeTotal, RangedDownload, StreamAssetLoader

- `static func fileExtension(for url: URL) -> String` (Backend/Playback/RangedDownload.swift:129)
- `static func file(from url: URL, to dest: URL, progress: ((Double) -> Void)? = nil) async throws -> URL` (Backend/Playback/RangedDownload.swift:133)

### SongLoading (class)

Declared: `Backend/Playback/StartPlayback.swift:81`

Used by 6 files: `Backend/Playback/PlaybackCoordinator+Engine.swift` 4, `Backend/Playback/PlaybackCoordinator.swift` 2, `Backend/State/LibraryStateShown.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 2, `Views/Shared/LoadingRingView.swift` 6

Uses: CatalogMerge, ListPlayOrigin, LoadingSong, MediaItem, MiniBarSlide, MusicBackend, PlayOrigin, PlaybackRules, SongVideoChoice, StartPlayback, Toast

- `static let shared` (Backend/Playback/StartPlayback.swift:82)
- `private(set) var song: LoadingSong?` (Backend/Playback/StartPlayback.swift:90)
- `private(set) var rowsShowing` (Backend/Playback/StartPlayback.swift:91)
- `func set(_ next: LoadingSong?)` (Backend/Playback/StartPlayback.swift:93)
- `func rowRingShown()` (Backend/Playback/StartPlayback.swift:97)
- `func rowRingGone()` (Backend/Playback/StartPlayback.swift:101)
- `func shows(_ match: Match) -> Bool` (Backend/Playback/StartPlayback.swift:105)

### SongLoading.Match (enum)

Declared: `Backend/Playback/StartPlayback.swift:84`

Used by 1 files: `Views/Shared/LoadingRingView.swift` 2

Uses: CatalogMerge, ListPlayOrigin, LoadingSong, MediaItem, MiniBarSlide, MusicBackend, PlayOrigin, PlaybackRules, SongVideoChoice, StartPlayback, Toast

Cases: id, song, anySong

### SongLoudness (class)

Declared: `Backend/Playback/SongLoudness.swift:34`

Used by 6 files: `Backend/Playback/PlaybackCoordinator+Crossfade.swift` 1, `Backend/Playback/PlaybackCoordinator+Engine.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 1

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

Declared: `Backend/Playback/StartPlayback.swift:6`

Used by 22 files: `Backend/Search/CatalogProviders.swift` 1, `Views/Album/AlbumActionMenu.swift` 3, `Views/Album/AlbumActionRow.swift` 2, `Views/Album/LocalAlbumView.swift` 2, `Views/Album/OnlineAlbumView.swift` 2, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView.swift` 3, `Views/Create/CreateView.swift` 2, `Views/History/PlaylistHistoryView.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LibraryPins.swift` 3, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 2, `Views/Library/SongListPage.swift` 3, `Views/NowPlaying/NativeNowPlaying.swift` 1, `Views/Search/SearchView+Playback.swift` 2, `Views/Settings/DirectoryListingView.swift` 2, `Views/Social/SocialRecapReveal.swift` 1, `Views/Social/SocialSample.swift` 3, `Views/Stats/RadioView.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: CatalogMerge, ListPlayOrigin, LoadingSong, MediaItem, MiniBarSlide, MusicBackend, PlayOrigin, PlaybackRules, SongLoading, SongLoading.Match, SongVideoChoice, Toast

- `static func album(_ given: [MediaItem], shuffled: Bool, from list: String? = nil, onError: ((Error) -> Void)? = nil)` (Backend/Playback/StartPlayback.swift:7)
- `static func song(_ item: MediaItem, in list: [MediaItem], from origin: String? = nil, onError: ((Error) -> Void)? = nil)` (Backend/Playback/StartPlayback.swift:17)
- `static func song(_ item: MediaItem)` (Backend/Playback/StartPlayback.swift:29)
- `static func found(title: String, artist: String, _ find: () async -> MediaItem?)` (Backend/Playback/StartPlayback.swift:37)
- `static func shuffleMode(shuffled: Bool) -> Bool?` (Backend/Playback/StartPlayback.swift:58)
- `static func firstIndex(in items: [MediaItem], shuffled: Bool, isMissing: (MediaItem) -> Bool) -> Int` (Backend/Playback/StartPlayback.swift:62)

### StreamAssetLoader (class)

Declared: `Backend/Playback/StreamAssetLoader.swift:21`

Used by 4 files: `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Modules/ModuleRegistry.swift` 3, `Backend/Playback/PlaybackCoordinator+Engine.swift` 3, `Backend/Playback/RangedDownload.swift` 1

Uses: AddressCheck, Locked, SafeLog, Work

- `static let shared` (Backend/Playback/StreamAssetLoader.swift:22)
- `static var queue: DispatchQueue` (Backend/Playback/StreamAssetLoader.swift:25)
- `static func localURL(for remote: URL) -> URL?` (Backend/Playback/StreamAssetLoader.swift:44)
- `static func remoteURL(for local: URL) -> URL?` (Backend/Playback/StreamAssetLoader.swift:50)
- `static func servesWholeFile(_ url: URL) async -> Bool` (Backend/Playback/StreamAssetLoader.swift:69)
- `func resourceLoader(_ resourceLoader: AVAssetResourceLoader, shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest) -> Bool` (Backend/Playback/StreamAssetLoader.swift:169)
- `func resourceLoader(_ resourceLoader: AVAssetResourceLoader, didCancel loadingRequest: AVAssetResourceLoadingRequest)` (Backend/Playback/StreamAssetLoader.swift:194)

### SystemVolume (enum)

Declared: `Backend/Playback/SystemVolume.swift:6`

Used by 5 files: `Backend/Playback/PlaybackCoordinator+Crossfade.swift` 3, `Backend/Playback/PlaybackCoordinator+Engine.swift` 1, `Backend/Playback/PlaybackCoordinator+RateAndSleep.swift` 2, `Backend/Playback/PlaybackCoordinator+Transport.swift` 3, `Backend/Playback/PlaybackCoordinator.swift` 1

- `static func prepare()` (Backend/Playback/SystemVolume.swift:42)
- `static var current: Float?` (Backend/Playback/SystemVolume.swift:46)
- `static func playerVolume(for volume: Float) -> Float` (Backend/Playback/SystemVolume.swift:50)
- `static func playerVolume(for volume: Float, systemSlider: Bool) -> Float` (Backend/Playback/SystemVolume.swift:54)
- `static func set(_ value: Float)` (Backend/Playback/SystemVolume.swift:58)

## Extensions here of types from elsewhere

### Data (a system type)

Extended in: `Backend/Playback/StreamAssetLoader.swift:341`


### Notification.Name (a system type)

Extended in: `Backend/Playback/NetworkPath.swift:61`

- `static let AMRNetworkPathChanged` (Backend/Playback/NetworkPath.swift:62)

### PlaybackResolver.ResolveError (from Backend-Search)

Extended in: `Backend/Playback/PlayedSources.swift:22`


### PlaybackRules (from Core-Playback)

Extended in: `Backend/Playback/PlaybackRules+RepeatMode.swift:3`

- `static func upcomingIndex(position: Int, count: Int, repeatMode: PlaybackCoordinator.RepeatMode) -> Int?` (Backend/Playback/PlaybackRules+RepeatMode.swift:4)

### URLRequest (a system type)

Extended in: `Backend/Playback/HTTPRange.swift:3`

- `static let rangePiece: Int64` (Backend/Playback/HTTPRange.swift:4)
- `init(url: URL, bytes: ClosedRange<Int64>)` (Backend/Playback/HTTPRange.swift:6)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### advance (2 types)

- ArtToy: `Core/Album/ArtToy.swift:78`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueEdits.swift:186`

### asset (2 types)

- HandIcons: `Views/Shared/HandIcons.swift:5`, `Views/Shared/HandIcons.swift:11`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:80`

### at (21 types)

- ChatLine: `Core/Models/ChatThreads.swift:30`
- HistoryStore.UndoOffer: `Backend/History/HistoryStore.swift:16`
- InboxEvent: `Core/Models/InboxGroups.swift:12`
- InboxNotice: `Core/Models/InboxNotices.swift:42`
- ItemDelta.Insert: `Core/History/HistoryModels.swift:14`
- Lantern.Mark: `Backend/Support/Lantern.swift:53`
- LibraryOperation: `Core/History/HistoryModels.swift:94`
- LoadingRing.Light: `Core/Shared/LoadingRing.swift:16`
- NamedSnapshot: `Core/History/HistoryModels.swift:109`
- NetworkVisit: `Core/History/NetworkLedger.swift:8`
- PagerArrows: `Core/Album/AlbumShelf.swift:26`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:80`
- RevisionHeader: `Core/History/HistoryModels.swift:65`
- SessionPlace: `Core/History/ListeningSession.swift:25`
- SessionPlay: `Core/History/ListeningSession.swift:17`
- SocialReport: `Core/Models/SocialReport.swift:21`
- SpeedTick: `Views/History/HistoryMapPieces.swift:288`
- SpeedingMark: `Core/History/Speeding.swift:4`
- TrailFix: `Core/History/TrailFilter.swift:15`
- TrailPoint: `Core/History/TrailFilter.swift:6`
- UndoLink: `Core/History/HistoryModels.swift:122`

### bars (3 types)

- CommentWave: `Core/Comments/CommentVersions.swift:103`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:19`
- SongLoudness: `Backend/Playback/SongLoudness.swift:80`

### canSkipNext (3 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:55`
- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:97`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:197`

### canSkipPrevious (3 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:61`
- SkipDragRecognizer: `Views/NowPlaying/LNPopupSkipInstaller.swift:98`
- SkipSwipeAnchor: `Views/NowPlaying/LNPopupSkipInstaller.swift:198`

### clear (6 types)

- CleanBook: `Core/Clean/CleanRun.swift:84`
- CleanJobs: `Backend/Clean/CleanJobs.swift:59`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:106`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:82`
- SongLoudness: `Backend/Playback/SongLoudness.swift:67`
- TrailStore: `Backend/History/TrailStore.swift:51`

### clock (11 types)

- ChatThreads: `Core/Models/ChatThreads.swift:135`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:33`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:51`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:180`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:29`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:144`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:68`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:477`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:241`
- SongLength: `Core/Shared/SongLength.swift:20`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:75`

### count (21 types)

- ActivityItem: `Core/Support/ActivityItem.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:159`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- ImportWindow: `Core/Import/ImportWindow.swift:6`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- NoteMorph: `Core/Shared/NoteMorph.swift:11`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- Shelf: `Backend/Store/Cache.swift:377`
- ShowAllButton: `Views/History/HistoryPieces.swift:80`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### current (19 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:566`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:42`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:72`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### currentTrack (3 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:43`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:20`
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

### download (6 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:271`, `Views/Settings/ExportifyImportView.swift:290`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:318`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- RoadPacks: `Backend/History/RoadPacks.swift:90`
- SongShown: `Core/SongState/SongState.swift:43`

### duration (13 types)

- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:31`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:145`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:8`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### elapsed (5 types)

- ListeningSession: `Core/History/ListeningSession.swift:38`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:13`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:71`
- PlayerSnapshot: `Core/History/ListeningSession.swift:91`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:7`

### envelope (3 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:86`
- CleanPrint: `Core/Clean/CleanPrint.swift:10`
- SongLoudness: `Backend/Playback/SongLoudness.swift:37`

### errorDescription (13 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:43`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:18`
- ModuleError: `Backend/Modules/ModuleEngine.swift:819`
- OverpassFailure: `Core/History/RoadLimits.swift:34`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:17`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- PreviewRefused: `Core/Playback/PlayedSource.swift:51`
- RoadPackFailure: `Core/History/RoadPack.swift:6`
- SearchError: `Backend/Search/SearchProvider.swift:176`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:240`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:13`
- StallError: `Core/Playback/StallWatch.swift:41`

### file (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:6`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### fileExtension (2 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:10`
- SongDownload: `Backend/Playback/RangedDownload.swift:129`

### fileURL (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:95`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:397`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:40`
- PreloadStore: `Backend/Playback/PreloadStore.swift:26`

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:5`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### follow (14 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:87`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:22`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### found (7 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:75`
- CleanText: `Core/Clean/CleanRun.swift:166`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:11`
- StartPlayback: `Backend/Playback/StartPlayback.swift:37`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### heights (3 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:18`
- SheetFit: `Core/Shared/SheetFit.swift:56`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:65`

### high (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:10`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:44`

### index (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:68`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:70`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:103`

### isPlaying (9 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:20`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:30`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:16`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:52`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:23`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:182`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:23`
- PlayerSnapshot: `Core/History/ListeningSession.swift:94`
- SongRow: `Views/Album/AlbumSongRow.swift:17`

### level (4 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:13`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:8`
- PlanState: `Core/Support/PlanState.swift:12`
- PlanState.Held: `Core/Support/PlanState.swift:48`

### listOrder (5 types)

- ListeningSession: `Core/History/ListeningSession.swift:36`
- ModuleRank: `Core/Modules/ModuleRank.swift:25`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:35`
- PlayerSnapshot: `Core/History/ListeningSession.swift:89`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:10`

### listen (2 types)

- Lantern: `Backend/Support/Lantern+Store.swift:77`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:59`

### load (18 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LanternShop: `Backend/Support/Lantern+Shop.swift:39`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### localURL (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:124`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:30`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:44`

### log (5 types)

- FreezeLog.Saved: `Debug/FreezeLog.swift:19`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:311`
- SavedFiles: `Backend/SavedData/SavedFile.swift:43`
- SavedMoveLog: `Backend/SavedData/SavedFile.swift:34`
- TouchLog: `Debug/TouchLog.swift:49`

### low (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:8`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:43`

### mayPreload (2 types)

- NetworkPath: `Backend/Playback/NetworkPath.swift:36`
- PlaybackRules: `Core/Playback/PlaybackRules.swift:69`

### mid (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:9`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:9`

### of (20 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- AuthReason: `Core/Create/AuthReason.swift:39`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentMatch: `Core/Comments/CommentMatch.swift:28`
- CommentSource: `Core/Comments/CommentWire.swift:14`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- ModuleReview: `Core/Modules/ModuleReview.swift:38`
- PlayedSources: `Backend/Playback/PlayedSources.swift:17`
- ProfileColor: `Core/Models/ProfileColor.swift:8`
- SessionPlaceSteps.Failure: `Core/History/SessionPlaceSteps.swift:18`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:37`
- SongCopies: `Backend/Duplicates/SongCopies.swift:9`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:13`
- TallCoverKey: `Core/NowPlaying/TallCoverKey.swift:4`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:29`, `Core/Downloads/AlbumDownloadSummary.swift:34`
- TrailColor: `Core/History/TrailColor.swift:14`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:13`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:34`

### overlaps (2 types)

- CleanFade: `Core/Clean/CleanPlan.swift:21`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:63`

### pause (3 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:9`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+Transport.swift:42`
- Work: `Backend/Work/Work.swift:162`

### play (6 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:77`
- MusicVideoPlayer: `Backend/Search/CatalogProviders.swift:181`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:288`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:226`
- SavedMatches: `Backend/Search/SavedMatches.swift:18`
- SocialPlay: `Views/Social/SocialSample.swift:108`, `Views/Social/SocialSample.swift:124`

### playNext (2 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueEdits.swift:59`
- SongSwipeAdd: `Views/Shared/ToolbarChrome.swift:60`

### player (17 types)

- BackroomContextMenuButton: `Views/MCUIHost/BackroomAccessories.swift:127`
- BackroomController: `Views/MCUIHost/BackroomController.swift:9`
- BackroomFavoriteButton: `Views/MCUIHost/BackroomAccessories.swift:105`
- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:174`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:45`
- BackroomLookupView: `Views/MCUIHost/BackroomAccessories.swift:57`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:37`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:120`
- MCUIMount: `Views/MCUIHost/MCUIMount.swift:403`
- MiniPlayerSlot: `Views/NowPlaying/NativeNowPlaying.swift:506`
- MusicBackend: `Backend/Playback/MusicBackend.swift:10`
- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:37`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:107`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:42`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:124`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:82`
- PopupBarTransport: `Views/NowPlaying/PopupBar.swift:17`

### plays (16 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:28`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:993`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:14`
- PlaySession: `Core/History/PlaySessions.swift:6`
- PlaySessions.Key: `Core/History/PlaySessions.swift:23`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:60`
- SocialChartSong: `Views/Social/SocialSample.swift:168`
- SocialListener: `Views/Social/SocialSample.swift:174`
- SocialRecap: `Views/Social/SocialSample.swift:95`
- SocialRecapTrack: `Views/Social/SocialSample.swift:78`
- StatsRanked: `Core/Stats/PlayStats.swift:95`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:8`
- WeeklyRecapData.Artist: `Core/Stats/WeeklyRecapData.swift:20`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:15`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:15`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:371`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:104`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

### prune (3 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:82`
- PreloadStore: `Backend/Playback/PreloadStore.swift:46`
- StoreDisk: `Backend/Store/StoreDisk.swift:45`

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

### queuePosition (3 types)

- LibraryState: `Backend/State/LibraryState.swift:248`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:98`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:6`

### reach (2 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:6`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:10`

### reason (5 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:42`
- ModuleRegistry.FailedModule: `Backend/Modules/ModuleRegistry.swift:37`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:16`
- SocialReport: `Core/Models/SocialReport.swift:20`
- SocialReportCall: `Core/Models/SocialReport.swift:40`

### record (8 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:44`
- FlightRecorder: `Debug/LaunchHooks.swift:528`
- HistoryStore: `Backend/History/HistoryStore.swift:211`
- LibraryLedger: `Backend/History/LibraryLedger.swift:188`
- NetworkActivity: `Backend/History/RoadPacks.swift:16`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:95`
- PlayedSources: `Backend/Playback/PlayedSources.swift:13`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:89`

### remote (2 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift:58`
- SongCover.Shown: `Core/Artwork/SongCover.swift:16`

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

### repeatMode (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:40`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:33`
- PlayerSnapshot: `Core/History/ListeningSession.swift:93`
- SessionRecorder: `Backend/History/SessionRecorder.swift:117`, `Backend/History/SessionRecorder.swift:125`

### reset (2 types)

- ImportPlaylist: `Core/Import/ImportPlaylist.swift:29`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:205`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:72`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+Session.swift:73`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:103`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:142`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/SavedData/SavedFile.swift:94`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:145`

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

### search (10 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LibraryFiles: `Backend/State/LibraryFiles.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:890`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:437`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:20`
- SearchProvider: `Backend/Search/SearchProvider.swift:156`
- SearchService: `Backend/Search/SearchService.swift:126`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:14`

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
- SongLoading: `Backend/Playback/StartPlayback.swift:93`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### shows (8 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:88`
- LanternAsk: `Core/Support/LanternOffer.swift:31`
- LoadingSong: `Core/Playback/PlaybackRules.swift:122`
- LyricReload: `Core/Lyrics/LyricReload.swift:31`
- OfflineCopyHint: `Core/Playback/OfflineCopyHint.swift:4`
- SongLoading: `Backend/Playback/StartPlayback.swift:105`

### shuffled (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:39`
- PlayerSnapshot: `Core/History/ListeningSession.swift:92`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:9`

### song (25 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- CommentMatchOption: `Core/Comments/CommentMatch.swift:15`
- CommentsService: `Backend/Comments/CommentsService.swift:50`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:281`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:214`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:165`
- SocialChats: `Views/Social/SocialChats.swift:43`
- SocialCover: `Views/Social/SocialSample.swift:307`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:46`
- SocialReaction: `Views/Social/SocialSample.swift:64`
- SocialRecap: `Views/Social/SocialSample.swift:94`
- SocialRecapTrack: `Views/Social/SocialSample.swift:77`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:210`
- SongLoading: `Backend/Playback/StartPlayback.swift:90`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- SpeedingMark: `Core/History/Speeding.swift:9`
- StartPlayback: `Backend/Playback/StartPlayback.swift:17`, `Backend/Playback/StartPlayback.swift:29`

### stampedAt (2 types)

- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:16`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:8`

### started (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:10`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:74`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- ImportWindow: `Core/Import/ImportWindow.swift:8`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:74`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:156`

### step (4 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:5`
- PlayNextChain: `Core/Playback/PlayNextChain.swift:12`
- StallWatch: `Core/Playback/StallWatch.swift:20`
- SwipeMeasure: `Core/Support/SwipeMeasure.swift:6`

### stop (9 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:337`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:269`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:162`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`
- WebSignIn: `Core/Import/WebSignIn.swift:13`

### time (23 types)

- ActivityItem: `Core/Support/ActivityItem.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:160`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:14`
- ChatLine: `Core/Models/ChatThreads.swift:31`
- ChatSummary: `Core/Models/ChatThreads.swift:41`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:29`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:994`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:54`
- SocialListener: `Views/Social/SocialSample.swift:175`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:47`
- SocialReaction: `Views/Social/SocialSample.swift:66`
- SocialRecap: `Views/Social/SocialSample.swift:96`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:88`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:60`

### track (18 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:73`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:349`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:69`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:201`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:7`
- SongStats: `Core/Stats/PlayStats.swift:62`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:83`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### trackID (7 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LockScreenSync.State: `Core/Playback/LockScreenSync.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:147`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`

### upcomingIndex (2 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift:40`
- PlaybackRules: `Backend/Playback/PlaybackRules+RepeatMode.swift:4`

### videoPlayer (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:47`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:22`

### volume (2 types)

- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:55`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:32`

### warmUp (2 types)

- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:91`
- MusicBackend: `Backend/Playback/MusicBackend.swift:69`

### window (5 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:41`
- ImportPace: `Core/Import/ImportPace.swift:4`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:72`
- SessionArtists: `Core/History/SessionArtists.swift:12`
- StatsGraphView: `Views/Stats/StatsGraph.swift:10`
