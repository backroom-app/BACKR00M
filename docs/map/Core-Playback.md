# Core-Playback

Folder `Backroom/Core/Playback`: 11 files, 27 types, 65 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (2), Core-Models (1).

Its types are used from: Backend-Playback (35), Views-NowPlaying (5), Backend-Search (2), Backend-LastFM (1), Backend-Modules (1), Views-Album (1), Views-Library (1).

## Files

- `Core/Playback/ListBackdrop.swift`: ListBackdrop, ListPlayOrigin
- `Core/Playback/ListenClock.swift`: ListenClock
- `Core/Playback/LockScreenSync.swift`: LockScreenSync, LockScreenSync.Command, LockScreenSync.State
- `Core/Playback/OfflineCopyHint.swift`: OfflineCopyHint
- `Core/Playback/PlainReason.swift`: ListenerFacingError, PlainReason, PlayFailureReport
- `Core/Playback/PlayNextChain.swift`: PlayNextChain, PlayNextChain.Step
- `Core/Playback/PlaybackRules.swift`: LoadingSong, PlaybackRules, PlaybackRules.BarSlide, PlaybackRules.Engine, PlaybackRules.SleepEnding
- `Core/Playback/PlayedSource.swift`: PlayedSource, PlayedSource.Kind, PreviewAudio, PreviewRefused
- `Core/Playback/QueueScrollAnchor.swift`: QueueScrollAnchor
- `Core/Playback/SourceBlock.swift`: SourceBlock, SourceBlock.Blocked
- `Core/Playback/StallWatch.swift`: StallError, StallWatch, StallWatch.Step

## Types

### ListBackdrop (enum)

Declared: `Core/Playback/ListBackdrop.swift:8`

Used by 1 files: `Views/Library/SongListPage.swift` 1

Uses: ListPlayOrigin

- `static func showsPlaying(list: String, listIDs: [String], origin: ListPlayOrigin?, playingID: String?) -> Bool` (Core/Playback/ListBackdrop.swift:9)

### ListPlayOrigin (struct)

Declared: `Core/Playback/ListBackdrop.swift:3`

Used by 1 files: `Backend/Playback/StartPlayback.swift` 2

Uses: ListBackdrop

- `let list: String` (Core/Playback/ListBackdrop.swift:4)
- `let songIDs: Set<String>` (Core/Playback/ListBackdrop.swift:5)

### ListenClock (struct)

Declared: `Core/Playback/ListenClock.swift:3`

Used by 5 files: `Backend/Playback/PlaybackCoordinator+Crossfade.swift` 1, `Backend/Playback/PlaybackCoordinator+Engine.swift` 1, `Backend/Playback/PlaybackCoordinator+QueueEdits.swift` 3, `Backend/Playback/PlaybackCoordinator+Session.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1

- `private(set) var heard: TimeInterval` (Core/Playback/ListenClock.swift:4)
- `init(at position: TimeInterval = 0)` (Core/Playback/ListenClock.swift:8)
- `mutating func played(to newPosition: TimeInterval)` (Core/Playback/ListenClock.swift:12)
- `mutating func jumped(to newPosition: TimeInterval)` (Core/Playback/ListenClock.swift:18)
- `mutating func take() -> TimeInterval?` (Core/Playback/ListenClock.swift:22)

### ListenerFacingError (protocol)

Declared: `Core/Playback/PlainReason.swift:3`

Used by 7 files: `Backend/Modules/ModuleEngine.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Backend/Playback/PlayedSources.swift` 1, `Core/Playback/OfflineCopyHint.swift` 1, `Core/Playback/PlayedSource.swift` 1, `Core/Playback/SourceBlock.swift` 1, `Core/Playback/StallWatch.swift` 1

Uses: Notice, PlainReason, PlayFailureReport, SourceBlock, SourceBlock.Blocked

### LoadingSong (struct)

Declared: `Core/Playback/PlaybackRules.swift:118`

Used by 3 files: `Backend/Playback/PlaybackCoordinator+Engine.swift` 3, `Backend/Playback/PlaybackCoordinator.swift` 1, `Backend/Playback/StartPlayback.swift` 3

Uses: MediaItem, PlaybackRules, PlaybackRules.BarSlide, PlaybackRules.Engine, PlaybackRules.SleepEnding

- `let id: String?` (Core/Playback/PlaybackRules.swift:119)
- `let key: String` (Core/Playback/PlaybackRules.swift:120)
- `func shows(rowID: String?, rowKey: String?) -> Bool` (Core/Playback/PlaybackRules.swift:122)
- `static func barShows(_ song: LoadingSong?, rowsShowing: Int) -> Bool` (Core/Playback/PlaybackRules.swift:127)

### LockScreenSync (enum)

Declared: `Core/Playback/LockScreenSync.swift:3`

Used by 2 files: `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift` 4, `Backend/Playback/PlaybackCoordinator.swift` 1

- `static func state(trackID: String, showsPlaying: Bool, playbackRate: Float, elapsed: TimeInterval) -> State` (Core/Playback/LockScreenSync.swift:16)
- `static func pushesOnTick(_ new: State, over last: State?, showsPlaying: Bool, advancing: Bool) -> Bool` (Core/Playback/LockScreenSync.swift:20)
- `static func wantsPlaying(after command: Command, showsPlaying: Bool) -> Bool` (Core/Playback/LockScreenSync.swift:24)

### LockScreenSync.Command (enum)

Declared: `Core/Playback/LockScreenSync.swift:10`

Used by 1 files: `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift` 1

Cases: play, pause, toggle

### LockScreenSync.State (struct)

Declared: `Core/Playback/LockScreenSync.swift:4`

Used by: not traced (another type has the same name).

Uses: LockScreenSync.Command

- `let trackID: String` (Core/Playback/LockScreenSync.swift:5)
- `let rate: Float` (Core/Playback/LockScreenSync.swift:6)
- `let second: Int` (Core/Playback/LockScreenSync.swift:7)

### OfflineCopyHint (enum)

Declared: `Core/Playback/OfflineCopyHint.swift:3`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: ListenerFacingError

- `static func shows(_ error: any Error, hasStreams: Bool) -> Bool` (Core/Playback/OfflineCopyHint.swift:4)

### PlainReason (enum)

Declared: `Core/Playback/PlainReason.swift:11`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: ListenerFacingError, Notice, PlayFailureReport, SourceBlock, SourceBlock.Blocked

- `static func report(_ error: any Error, provider: String?, online: Bool?, fromModule: Bool = false) -> PlayFailureReport?` (Core/Playback/PlainReason.swift:12)
- `static func playFailure(_ error: any Error, provider: String?, online: Bool?) -> Notice?` (Core/Playback/PlainReason.swift:18)
- `static func isOffline(_ error: any Error) -> Bool` (Core/Playback/PlainReason.swift:27)

### PlayFailureReport (struct)

Declared: `Core/Playback/PlainReason.swift:5`

Used by: no other file.

Uses: ListenerFacingError, Notice, PlainReason, SourceBlock, SourceBlock.Blocked

- `let notice: Notice` (Core/Playback/PlainReason.swift:6)
- `let waitsForNetwork: Bool` (Core/Playback/PlainReason.swift:7)
- `var opensModules` (Core/Playback/PlainReason.swift:8)

### PlayNextChain (struct)

Declared: `Core/Playback/PlayNextChain.swift:3`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 1

- `mutating func step(currentID: String?, position: Int, queueCount: Int, adding: Int) -> Step` (Core/Playback/PlayNextChain.swift:12)

### PlayNextChain.Step (enum)

Declared: `Core/Playback/PlayNextChain.swift:4`

Used by: not traced (another type has the same name).

Cases: hold, insert

### PlaybackRules (enum)

Declared: `Core/Playback/PlaybackRules.swift:3`; extended: `Backend/Playback/PlaybackRules+RepeatMode.swift:3`

Used by 14 files: `Backend/LastFM/ScrobbleService.swift` 1, `Backend/Playback/NetworkPath.swift` 1, `Backend/Playback/PlaybackCoordinator+Interruptions.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 1, `Backend/Playback/PlaybackCoordinator+QueueEdits.swift` 2, `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift` 1, `Backend/Playback/PlaybackCoordinator+RateAndSleep.swift` 1, `Backend/Playback/PlaybackCoordinator+Ticker.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 3, `Backend/Playback/StartPlayback.swift` 1, `Core/Playback/StallWatch.swift` 1, `Views/NowPlaying/PopupBar.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/NowPlaying/UpNextList.swift` 1

Uses: LoadingSong, MediaItem, PlaybackCoordinator, PlaybackCoordinator.RepeatMode

- `static func upcomingIndex(position: Int, count: Int, repeatMode: PlaybackCoordinator.RepeatMode) -> Int?` (Backend/Playback/PlaybackRules+RepeatMode.swift:4)
- `static let randomOrder: ShuffleOrder` (Core/Playback/PlaybackRules.swift:6)
- `static func queueOrder(_ items: [MediaItem], startingWith track: MediaItem, shuffled: Bool) -> [MediaItem]` (Core/Playback/PlaybackRules.swift:8)
- `static func shuffleUpNext(_ queue: [MediaItem], after position: Int, order: ShuffleOrder = randomOrder) -> [MediaItem]` (Core/Playback/PlaybackRules.swift:17)
- `static func unshuffled(_ queue: [MediaItem], original: [MediaItem], position: Int) -> (queue: [MediaItem], position: Int)` (Core/Playback/PlaybackRules.swift:23)
- `static func listenThreshold(duration: TimeInterval?) -> TimeInterval` (Core/Playback/PlaybackRules.swift:46)
- `static let sleepOverrun: TimeInterval` (Core/Playback/PlaybackRules.swift:52)
- `static func sleepEnding(songRemaining: TimeInterval?) -> SleepEnding` (Core/Playback/PlaybackRules.swift:54)
- `static func barWindow(position: Int, count: Int) -> Range<Int>` (Core/Playback/PlaybackRules.swift:59)
- `static func cacheOrder<Item>(active: Item, ahead: [Item], behind: [Item], playing: Bool) -> [Item]` (Core/Playback/PlaybackRules.swift:65)
- `static func mayPreload(wifiOnly: Bool, metered: Bool?, lowData: Bool?) -> Bool` (Core/Playback/PlaybackRules.swift:69)
- `static func carriedRows(from old: [String], to new: [String]) -> [Int?]` (Core/Playback/PlaybackRules.swift:73)
- `static func showsPlaying(engine: Engine, starting: Bool, pausedByUser: Bool) -> Bool` (Core/Playback/PlaybackRules.swift:90)
- `static func tapPlays(engine: Engine, starting: Bool, pausedByUser: Bool) -> Bool` (Core/Playback/PlaybackRules.swift:98)
- `static func playsList(_ list: [MediaItem], tapped id: String) -> Bool` (Core/Playback/PlaybackRules.swift:102)
- `static func barSlide(playingFrom listOrder: [String], queue: [String], at position: Int, tappedIn list: [String], tapped id: String) -> BarSlide?` (Core/Playback/PlaybackRules.swift:110)

### PlaybackRules.BarSlide (enum)

Declared: `Core/Playback/PlaybackRules.swift:106`

Used by: no other file.

Uses: LoadingSong, MediaItem, PlaybackRules.Engine, PlaybackRules.SleepEnding

Cases: forward, back

### PlaybackRules.Engine (enum)

Declared: `Core/Playback/PlaybackRules.swift:88`

Used by 3 files: `Backend/Playback/PlaybackCoordinator+Interruptions.swift` 1, `Backend/Playback/PlaybackCoordinator+Ticker.swift` 1, `Core/Playback/StallWatch.swift` 1

Uses: LoadingSong, MediaItem, PlaybackRules.BarSlide, PlaybackRules.SleepEnding

Cases: none, paused, waiting, playing

### PlaybackRules.SleepEnding (enum)

Declared: `Core/Playback/PlaybackRules.swift:50`

Used by: no other file.

Uses: LoadingSong, MediaItem, PlaybackRules.BarSlide, PlaybackRules.Engine

Cases: stopAtSongEnd, fadeNow

### PlayedSource (struct)

Declared: `Core/Playback/PlayedSource.swift:3`

Used by 2 files: `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 9, `Backend/Playback/PlayedSources.swift` 3

Uses: ListenerFacingError, PreviewAudio, PreviewRefused

- `let kind: Kind` (Core/Playback/PlayedSource.swift:13)
- `let address: URL` (Core/Playback/PlayedSource.swift:14)
- `var label: String` (Core/Playback/PlayedSource.swift:16)

### PlayedSource.Kind (enum)

Declared: `Core/Playback/PlayedSource.swift:4`

Used by: not traced (another type has the same name).

Uses: ListenerFacingError, PreviewAudio, PreviewRefused

Cases: file, module, upload, tracker, musicVideo, web

### PreviewAudio (enum)

Declared: `Core/Playback/PlayedSource.swift:28`

Used by 1 files: `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 3

Uses: ListenerFacingError, PlayedSource, PreviewRefused

- `static let longestPreview: TimeInterval` (Core/Playback/PlayedSource.swift:29)
- `static let shortestFullSong: TimeInterval` (Core/Playback/PlayedSource.swift:30)
- `static func isPreview(_ url: URL) -> Bool` (Core/Playback/PlayedSource.swift:32)
- `static func isPreviewLength(_ seconds: TimeInterval?, expected: TimeInterval?) -> Bool` (Core/Playback/PlayedSource.swift:40)
- `static func mayPlay(_ url: URL, musicVideo: Bool) -> Bool` (Core/Playback/PlayedSource.swift:45)

### PreviewRefused (struct)

Declared: `Core/Playback/PlayedSource.swift:50`

Used by 1 files: `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 1

Uses: ListenerFacingError, PlayedSource, PreviewAudio

- `var errorDescription: String?` (Core/Playback/PlayedSource.swift:51)

### QueueScrollAnchor (enum)

Declared: `Core/Playback/QueueScrollAnchor.swift:3`

Used by 2 files: `Views/NowPlaying/QueueListView.swift` 1, `Views/NowPlaying/UpNextList.swift` 1

- `static func keep<ID: Hashable>(old: [ID], new: [ID], topVisible: ID?) -> ID?` (Core/Playback/QueueScrollAnchor.swift:4)

### SourceBlock (enum)

Declared: `Core/Playback/SourceBlock.swift:3`

Used by 2 files: `Backend/Search/PlaybackResolver.swift` 3, `Core/Playback/PlainReason.swift` 1

Uses: ListenerFacingError, Notice

- `static func isBotCheck(_ text: String) -> Bool` (Core/Playback/SourceBlock.swift:16)
- `static func fallbacks(order: [String], blocked: String) -> [String]` (Core/Playback/SourceBlock.swift:20)

### SourceBlock.Blocked (struct)

Declared: `Core/Playback/SourceBlock.swift:4`

Used by 2 files: `Backend/Search/PlaybackResolver.swift` 1, `Core/Playback/PlainReason.swift` 1

Uses: ListenerFacingError, Notice

- `let triedOthers: Bool` (Core/Playback/SourceBlock.swift:5)
- `var notice: Notice` (Core/Playback/SourceBlock.swift:7)
- `var errorDescription: String?` (Core/Playback/SourceBlock.swift:13)

### StallError (struct)

Declared: `Core/Playback/StallWatch.swift:40`

Used by 1 files: `Backend/Playback/PlaybackCoordinator+Interruptions.swift` 1

Uses: ListenerFacingError, PlaybackRules, PlaybackRules.Engine, StallWatch

- `var errorDescription: String?` (Core/Playback/StallWatch.swift:41)

### StallWatch (struct)

Declared: `Core/Playback/StallWatch.swift:3`

Used by 3 files: `Backend/Playback/PlaybackCoordinator+Engine.swift` 1, `Backend/Playback/PlaybackCoordinator+Interruptions.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: ListenerFacingError, PlaybackRules, PlaybackRules.Engine, StallError

- `static let giveUpAfter: TimeInterval` (Core/Playback/StallWatch.swift:11)
- `static let retryGap: TimeInterval` (Core/Playback/StallWatch.swift:12)
- `private(set) var since: TimeInterval?` (Core/Playback/StallWatch.swift:14)
- `private(set) var lastRetry: TimeInterval?` (Core/Playback/StallWatch.swift:15)
- `private(set) var tries` (Core/Playback/StallWatch.swift:16)
- `var isStalled: Bool` (Core/Playback/StallWatch.swift:18)
- `mutating func step(engine: PlaybackRules.Engine, wantsToPlay: Bool, buffered: Bool, atEnd: Bool, now: TimeInterval) -> Step` (Core/Playback/StallWatch.swift:20)

### StallWatch.Step (enum)

Declared: `Core/Playback/StallWatch.swift:4`

Used by: not traced (another type has the same name).

Uses: ListenerFacingError, PlaybackRules, PlaybackRules.Engine, StallError

Cases: none, wait, retry, giveUp

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### address (4 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:124`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:189`
- PlayedSource: `Core/Playback/PlayedSource.swift:14`
- WebImportSite: `Core/Import/LibraryImportFile.swift:19`

### barSlide (2 types)

- NowPlayingView: `Views/NowPlaying/NowPlayingView+SongSwap.swift:29`
- PlaybackRules: `Core/Playback/PlaybackRules.swift:110`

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

### heard (7 types)

- ListenClock: `Core/Playback/ListenClock.swift:4`
- ListeningSession: `Core/History/ListeningSession.swift:33`
- PlaySession: `Core/History/PlaySessions.swift:10`
- SameRecording: `Backend/Albums/AlbumVersions.swift:198`
- SessionHeader: `Core/History/ListeningSession.swift:57`
- SessionPlay: `Core/History/ListeningSession.swift:18`
- TrailRecorder: `Backend/History/TrailRecorder.swift:41`

### isOffline (2 types)

- PlainReason: `Core/Playback/PlainReason.swift:27`
- Song: `Backend/Models/Models.swift:61`

### keep (9 types)

- Covers: `Backend/Artwork/Covers.swift:184`, `Backend/Artwork/Covers.swift:192`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:167`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:162`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:166`
- QueueScrollAnchor: `Core/Playback/QueueScrollAnchor.swift:4`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### kind (24 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:28`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:24`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- ChatLine: `Core/Models/ChatThreads.swift:28`
- CommentNotice: `Core/Comments/CommentNotice.swift:11`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:19`
- InboxEvent: `Core/Models/InboxGroups.swift:9`
- InboxGroup: `Core/Models/InboxGroups.swift:16`
- InboxNotice: `Core/Models/InboxNotices.swift:40`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:18`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:5`
- LibraryEditUndo: `Core/History/LibraryEditUndo.swift:20`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:68`
- PlayedSource: `Core/Playback/PlayedSource.swift:13`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:84`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### list (8 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:44`, `Views/Shared/ExplicitBadge.swift:48`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:101`
- ListPlayOrigin: `Core/Playback/ListBackdrop.swift:4`
- RecentSearches: `Backend/Search/RecentSearches.swift:9`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:74`
- SocialChats: `Views/Social/SocialChats.swift:15`
- SocialFriends.People: `Backend/Create/SocialFriends.swift:26`
- SongShown: `Core/SongState/SongState.swift:72`

### mayPreload (2 types)

- NetworkPath: `Backend/Playback/NetworkPath.swift:36`
- PlaybackRules: `Core/Playback/PlaybackRules.swift:69`

### notice (9 types)

- CommentNoticeRow: `Views/Social/CommentNoticeRows.swift:40`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:38`
- InboxFriendRow: `Views/Social/InboxNoticeRows.swift:76`
- LanternAsk: `Core/Support/LanternOffer.swift:63`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:7`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:29`
- WebSignIn: `Core/Import/WebSignIn.swift:45`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:7`

### played (2 types)

- ListenClock: `Core/Playback/ListenClock.swift:12`
- SessionHeader: `Core/History/ListeningSession.swift:60`

### rate (2 types)

- LockScreenSync.State: `Core/Playback/LockScreenSync.swift:6`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:15`

### report (6 types)

- CommentsService: `Backend/Comments/CommentsService.swift:106`
- CreateService: `Backend/Create/CreateService.swift:527`, `Backend/Create/CreateService.swift:531`
- PlainReason: `Core/Playback/PlainReason.swift:12`
- SavedFiles: `Backend/SavedData/SavedFile.swift:45`
- SocialReportStore: `Views/Social/SocialReportStore.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:316`

### shows (8 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:88`
- LanternAsk: `Core/Support/LanternOffer.swift:51`
- LoadingSong: `Core/Playback/PlaybackRules.swift:122`
- LyricReload: `Core/Lyrics/LyricReload.swift:31`
- OfflineCopyHint: `Core/Playback/OfflineCopyHint.swift:4`
- SongLoading: `Backend/Playback/StartPlayback.swift:105`

### showsPlaying (3 types)

- ListBackdrop: `Core/Playback/ListBackdrop.swift:9`
- PlaybackRules: `Core/Playback/PlaybackRules.swift:90`
- SongShown.NowPlaying: `Core/SongState/SongState.swift:18`

### since (2 types)

- PlanState.Held: `Core/Support/PlanState.swift:49`
- StallWatch: `Core/Playback/StallWatch.swift:14`

### songIDs (3 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:26`
- LibraryLists: `Core/Library/LibraryLists.swift:27`
- ListPlayOrigin: `Core/Playback/ListBackdrop.swift:5`

### state (12 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:10`
- LockScreenSync: `Core/Playback/LockScreenSync.swift:16`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:291`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:65`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`
- SongCommentVersionSwipe: `Views/NowPlaying/SongCommentsViews.swift:151`

### step (4 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:5`
- PlayNextChain: `Core/Playback/PlayNextChain.swift:12`
- StallWatch: `Core/Playback/StallWatch.swift:20`
- SwipeMeasure: `Core/Support/SwipeMeasure.swift:6`

### take (5 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:12`
- ImportPace: `Core/Import/ImportPace.swift:24`
- ListenClock: `Core/Playback/ListenClock.swift:22`
- TrailFilter: `Core/History/TrailFilter.swift:53`
- Work.Latch: `Backend/Work/Work.swift:17`

### trackID (7 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LockScreenSync.State: `Core/Playback/LockScreenSync.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:147`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`

### tries (2 types)

- PendingComment: `Core/Comments/CommentWire.swift:213`
- StallWatch: `Core/Playback/StallWatch.swift:16`
