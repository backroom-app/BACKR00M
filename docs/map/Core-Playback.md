# Core-Playback

Folder `Backroom/Core/Playback`: 3 files, 8 types, 28 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1), Core-Shared (1).

Its types are used from: Backend-Playback (10), Views-NowPlaying (2), Backend-LastFM (1).

## Files

- `Core/Playback/ListenClock.swift`: ListenClock
- `Core/Playback/PlainReason.swift`: ListenerFacingError, PlainReason, PlayFailureReport
- `Core/Playback/PlaybackRules.swift`: LoadingSong, PlaybackRules, PlaybackRules.Engine, PlaybackRules.SleepEnding

## Types

### ListenClock (struct)

Declared: `Core/Playback/ListenClock.swift:3`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 6

- `private(set) var heard: TimeInterval` (Core/Playback/ListenClock.swift:4)
- `init(at position: TimeInterval = 0)` (Core/Playback/ListenClock.swift:8)
- `mutating func played(to newPosition: TimeInterval)` (Core/Playback/ListenClock.swift:12)
- `mutating func jumped(to newPosition: TimeInterval)` (Core/Playback/ListenClock.swift:18)
- `mutating func take() -> TimeInterval?` (Core/Playback/ListenClock.swift:22)

### ListenerFacingError (protocol)

Declared: `Core/Playback/PlainReason.swift:3`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: Notice, PlainReason, PlayFailureReport

### LoadingSong (struct)

Declared: `Core/Playback/PlaybackRules.swift:107`

Used by 2 files: `Backend/Playback/PlaybackCoordinator.swift` 4, `Backend/Playback/StartPlayback.swift` 2

Uses: MediaItem, PlaybackRules, PlaybackRules.Engine, PlaybackRules.SleepEnding

- `let id: String?` (Core/Playback/PlaybackRules.swift:108)
- `let key: String` (Core/Playback/PlaybackRules.swift:109)
- `func shows(rowID: String?, rowKey: String?) -> Bool` (Core/Playback/PlaybackRules.swift:111)

### PlainReason (enum)

Declared: `Core/Playback/PlainReason.swift:10`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: ListenerFacingError, Notice, PlayFailureReport

- `static func report(_ error: any Error, provider: String?, online: Bool?) -> PlayFailureReport?` (Core/Playback/PlainReason.swift:11)
- `static func playFailure(_ error: any Error, provider: String?, online: Bool?) -> Notice?` (Core/Playback/PlainReason.swift:16)
- `static func isOffline(_ error: any Error) -> Bool` (Core/Playback/PlainReason.swift:24)

### PlayFailureReport (struct)

Declared: `Core/Playback/PlainReason.swift:5`

Used by: no other file.

Uses: ListenerFacingError, Notice, PlainReason

- `let notice: Notice` (Core/Playback/PlainReason.swift:6)
- `let waitsForNetwork: Bool` (Core/Playback/PlainReason.swift:7)

### PlaybackRules (enum)

Declared: `Core/Playback/PlaybackRules.swift:3`; extended: `Backend/Playback/PlaybackRules+RepeatMode.swift:3`

Used by 7 files: `Backend/LastFM/ScrobbleService.swift` 1, `Backend/Playback/NetworkPath.swift` 1, `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 9, `Backend/Playback/StartPlayback.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/NowPlaying/UpNextList.swift` 1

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

### PlaybackRules.Engine (enum)

Declared: `Core/Playback/PlaybackRules.swift:88`

Used by 1 files: `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: LoadingSong, MediaItem, PlaybackRules.SleepEnding

Cases: none, paused, waiting, playing

### PlaybackRules.SleepEnding (enum)

Declared: `Core/Playback/PlaybackRules.swift:50`

Used by: no other file.

Uses: LoadingSong, MediaItem, PlaybackRules.Engine

Cases: stopAtSongEnd, fadeNow

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### heard (5 types)

- ListenClock: `Core/Playback/ListenClock.swift:4`
- ListeningSession: `Core/History/ListeningSession.swift:33`
- PlaySession: `Core/History/PlaySessions.swift:10`
- SessionHeader: `Core/History/ListeningSession.swift:57`
- SessionPlay: `Core/History/ListeningSession.swift:18`

### isOffline (2 types)

- PlainReason: `Core/Playback/PlainReason.swift:24`
- Song: `Backend/Models/Models.swift:61`

### key (25 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:34`
- AlbumEditionKey: `Core/Library/AlbumEditionKey.swift:19`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:104`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:89`
- ArtistCredit: `Core/Search/ArtistCredit.swift:35`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:28`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:20`
- ArtworkStore.AlbumArtworkOptions: `Backend/Artwork/ArtworkStore.swift:398`
- ArtworkStore.ArtworkAlbumRecord: `Backend/Artwork/ArtworkStore.swift:29`
- BarWatch.Move: `Core/Shared/BarMotion.swift:41`
- DatabaseStore.MergeMember: `Backend/Library/DatabaseStore.swift:41`
- FavoritesFile: `Core/Library/FavoritesFile.swift:18`
- HistoryHash: `Backend/History/HistoryHash.swift:4`
- Lantern: `Backend/Support/Lantern.swift:81`
- LastFMClient.Session: `Backend/LastFM/LastFMClient.swift:8`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:121`
- LibraryPin: `Core/Library/LibraryPinList.swift:17`
- LoadingSong: `Core/Playback/PlaybackRules.swift:109`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:25`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:32`
- SocialSongFind: `Core/Create/SocialSongFind.swift:22`
- SongShown: `Core/SongState/SongState.swift:31`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:369`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:8`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:18`

### mayPreload (2 types)

- NetworkPath: `Backend/Playback/NetworkPath.swift:36`
- PlaybackRules: `Core/Playback/PlaybackRules.swift:69`

### notice (2 types)

- DownloadPlan: `Core/Downloads/DownloadPlan.swift:23`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`

### played (2 types)

- ListenClock: `Core/Playback/ListenClock.swift:12`
- SessionHeader: `Core/History/ListeningSession.swift:60`

### report (3 types)

- CreateService: `Backend/Create/CreateService.swift:482`
- PlainReason: `Core/Playback/PlainReason.swift:11`
- SavedFiles: `Backend/SavedData/SavedFile.swift:45`

### shows (4 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- LoadingSong: `Core/Playback/PlaybackRules.swift:111`
- SongLoading: `Backend/Playback/StartPlayback.swift:74`

### showsPlaying (2 types)

- PlaybackRules: `Core/Playback/PlaybackRules.swift:90`
- SongShown.NowPlaying: `Core/SongState/SongState.swift:18`

### take (2 types)

- ListenClock: `Core/Playback/ListenClock.swift:22`
- Work.Latch: `Backend/Work/Work.swift:17`
