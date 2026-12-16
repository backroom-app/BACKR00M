# Core-Clean

Folder `Backroom/Core/Clean`: 5 files, 20 types, 116 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-Clean (20), Views-NowPlaying (4), Backend-Create (1).

## Files

- `Core/Clean/CleanPlan.swift`: CleanFade, CleanMapJoin, CleanPlan, CleanPlanner, CleanPrune, CleanPrune.Plan, HeardWord, TimedLyricLine
- `Core/Clean/CleanPrint.swift`: CleanPrint, CleanPrintCompare, CleanPrintMatch
- `Core/Clean/CleanRun.swift`: CleanBook, CleanEvent, CleanRun, CleanStep, CleanStepState, CleanText
- `Core/Clean/DemucsLayout.swift`: DemucsLayout
- `Core/Clean/WorkSafeWords.swift`: WorkSafeWords, WorkSafeWords.Kind

## Types

### CleanBook (struct)

Declared: `Core/Clean/CleanRun.swift:35`

Used by 1 files: `Backend/Clean/CleanJobs.swift` 1

Uses: CleanEvent, CleanRun, CleanStep, CleanStepState, CleanText

- `private(set) var runs: [String: CleanRun]` (Core/Clean/CleanRun.swift:36)
- `var isBusy: Bool` (Core/Clean/CleanRun.swift:40)
- `func run(for id: String) -> CleanRun?` (Core/Clean/CleanRun.swift:42)
- `func ring(_ step: CleanStep, of id: String) -> Double` (Core/Clean/CleanRun.swift:44)
- `mutating func begin(_ id: String, quiet: Bool) -> Bool` (Core/Clean/CleanRun.swift:46)
- `mutating func apply(_ event: CleanEvent, to id: String)` (Core/Clean/CleanRun.swift:58)
- `mutating func succeeded(_ id: String)` (Core/Clean/CleanRun.swift:74)
- `mutating func failed(_ id: String, _ message: String)` (Core/Clean/CleanRun.swift:79)
- `mutating func clear(_ id: String)` (Core/Clean/CleanRun.swift:84)

### CleanEvent (enum)

Declared: `Core/Clean/CleanRun.swift:26`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 3

Uses: CleanBook, CleanRun, CleanStep, CleanStepState, CleanText

Cases: follow, prepend, start, progress, finish, unclear

### CleanFade (struct)

Declared: `Core/Clean/CleanPlan.swift:17`

Used by 5 files: `Backend/Clean/CleanAudio.swift` 2, `Backend/Clean/CleanLibrary.swift` 1, `Backend/Clean/CleanListener.swift` 3, `Backend/Clean/CleanPipeline.swift` 1, `Backend/Create/CreateService.swift` 2

Uses: CleanMapJoin, CleanPlan, CleanPlanner, CleanPrune, HeardWord, TimedLyricLine, WorkSafeWords

- `let start: Double` (Core/Clean/CleanPlan.swift:18)
- `let end: Double` (Core/Clean/CleanPlan.swift:19)
- `func overlaps(_ other: CleanFade, within gap: Double = 0) -> Bool` (Core/Clean/CleanPlan.swift:21)
- `func shifted(by offset: Double) -> CleanFade` (Core/Clean/CleanPlan.swift:25)

### CleanMapJoin (struct)

Declared: `Core/Clean/CleanPlan.swift:36`

Used by: no other file.

Uses: CleanFade, CleanPlan, CleanPlanner, CleanPrune, HeardWord, TimedLyricLine, WorkSafeWords

- `let plan: CleanPlan` (Core/Clean/CleanPlan.swift:37)
- `let agrees: Bool` (Core/Clean/CleanPlan.swift:38)

### CleanPlan (struct)

Declared: `Core/Clean/CleanPlan.swift:30`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 3

Uses: CleanFade, CleanMapJoin, CleanPlanner, CleanPrune, HeardWord, TimedLyricLine, WorkSafeWords

- `var fades: [CleanFade]` (Core/Clean/CleanPlan.swift:31)
- `var wordCount: Int` (Core/Clean/CleanPlan.swift:32)
- `var unclear: [Double]` (Core/Clean/CleanPlan.swift:33)

### CleanPlanner (enum)

Declared: `Core/Clean/CleanPlan.swift:41`

Used by 2 files: `Backend/Clean/CleanListener.swift` 1, `Backend/Clean/CleanPipeline.swift` 4

Uses: CleanFade, CleanMapJoin, CleanPlan, CleanPrune, HeardWord, TimedLyricLine, WorkSafeWords

- `static let clearConfidence` (Core/Clean/CleanPlan.swift:42)
- `static let unclearConfidence` (Core/Clean/CleanPlan.swift:43)
- `static let shortestWord` (Core/Clean/CleanPlan.swift:44)
- `static let lineSearchPad` (Core/Clean/CleanPlan.swift:45)
- `static func plan(heard: [HeardWord], lyrics: [TimedLyricLine] = [], songLength: Double? = nil) -> CleanPlan` (Core/Clean/CleanPlan.swift:47)
- `static func fade(_ word: HeardWord) -> CleanFade` (Core/Clean/CleanPlan.swift:68)
- `static func mumbled(_ heard: [HeardWord]) -> [Double]` (Core/Clean/CleanPlan.swift:73)
- `static func merged(_ fades: [CleanFade], gap: Double = 0.05) -> [CleanFade]` (Core/Clean/CleanPlan.swift:91)
- `static func union(_ a: [CleanFade], _ b: [CleanFade]) -> [CleanFade]` (Core/Clean/CleanPlan.swift:103)
- `static func confirmed(_ fades: [CleanFade], heard: [HeardWord], pad: Double = 0.25) -> Bool` (Core/Clean/CleanPlan.swift:107)
- `static func joined(_ plan: CleanPlan, theirs: [CleanFade], theirWords: Int, heard: [HeardWord], pad: Double = 0.25) -> CleanMapJoin` (Core/Clean/CleanPlan.swift:111)
- `static let longestSharedFade` (Core/Clean/CleanPlan.swift:119)
- `static let mostSharedFades` (Core/Clean/CleanPlan.swift:120)
- `static func shareable(_ fades: [CleanFade], offset: Double, lengthMs: Int) -> [CleanFade]` (Core/Clean/CleanPlan.swift:122)

### CleanPrint (struct)

Declared: `Core/Clean/CleanPrint.swift:3`; extended: `Backend/Clean/CleanAudio.swift:331`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 4

Uses: CleanAudio, CleanAudioError, CleanFade, CleanMixer, CleanPrintCompare, CleanPrintMatch, DemucsLayout, RealFFT, SoundMatchLimits, StereoAudio, VocalSplitter, Work

- `static func make(_ audio: StereoAudio) -> CleanPrint` (Backend/Clean/CleanAudio.swift:332)
- `static let envelopeSeconds` (Core/Clean/CleanPrint.swift:4)
- `static let bandSeconds` (Core/Clean/CleanPrint.swift:5)
- `static let bandCount` (Core/Clean/CleanPrint.swift:6)
- `static let floorDB: Double` (Core/Clean/CleanPrint.swift:7)
- `var length: Double` (Core/Clean/CleanPrint.swift:9)
- `var envelope: [UInt8]` (Core/Clean/CleanPrint.swift:10)
- `var bands: [UInt8]` (Core/Clean/CleanPrint.swift:11)
- `static func level(_ db: Double) -> UInt8` (Core/Clean/CleanPrint.swift:13)
- `static func decibels(_ level: UInt8) -> Double` (Core/Clean/CleanPrint.swift:17)
- `var bandFrames: Int` (Core/Clean/CleanPrint.swift:21)
- `var encoded: String` (Core/Clean/CleanPrint.swift:23)
- `init(length: Double, envelope: [UInt8], bands: [UInt8])` (Core/Clean/CleanPrint.swift:34)
- `init?(encoded: String)` (Core/Clean/CleanPrint.swift:40)

### CleanPrintCompare (enum)

Declared: `Core/Clean/CleanPrint.swift:59`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 1

Uses: CleanPrint, CleanPrintMatch

- `static let longestShift` (Core/Clean/CleanPrint.swift:60)
- `static let lengthSlack` (Core/Clean/CleanPrint.swift:61)
- `static let offsetSlack` (Core/Clean/CleanPrint.swift:62)
- `static let envelopeLimit` (Core/Clean/CleanPrint.swift:63)
- `static let bandLimit` (Core/Clean/CleanPrint.swift:64)
- `static let loudFloorDB: Double` (Core/Clean/CleanPrint.swift:65)
- `static func offset(of mine: CleanPrint, from theirs: CleanPrint) -> Double` (Core/Clean/CleanPrint.swift:67)
- `static func compare(_ mine: CleanPrint, _ theirs: CleanPrint) -> CleanPrintMatch` (Core/Clean/CleanPrint.swift:96)

### CleanPrintMatch (struct)

Declared: `Core/Clean/CleanPrint.swift:52`

Used by: no other file.

Uses: CleanPrint, CleanPrintCompare

- `let offset: Double` (Core/Clean/CleanPrint.swift:53)
- `let envelopeGap: Double` (Core/Clean/CleanPrint.swift:54)
- `let bandGap: Double` (Core/Clean/CleanPrint.swift:55)
- `let isSame: Bool` (Core/Clean/CleanPrint.swift:56)

### CleanPrune (enum)

Declared: `Core/Clean/CleanPlan.swift:145`

Used by 1 files: `Backend/Clean/CleanLibrary.swift` 1

Uses: CleanFade, CleanMapJoin, CleanPlan, CleanPlanner, HeardWord, TimedLyricLine, WorkSafeWords

- `static func plan(files: [String: String], libraryIDs: Set<String>, saved: (String) -> Bool) -> Plan` (Core/Clean/CleanPlan.swift:151)

### CleanPrune.Plan (struct)

Declared: `Core/Clean/CleanPlan.swift:146`

Used by: not traced (another type has the same name).

Uses: CleanFade, CleanMapJoin, CleanPlan, CleanPlanner, HeardWord, TimedLyricLine, WorkSafeWords

- `let droppedIDs: Set<String>` (Core/Clean/CleanPlan.swift:147)
- `let droppedFiles: Set<String>` (Core/Clean/CleanPlan.swift:148)

### CleanRun (struct)

Declared: `Core/Clean/CleanRun.swift:101`

Used by 2 files: `Backend/Clean/CleanJobs.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 3

Uses: CleanBook, CleanEvent, CleanStep, CleanStepState, CleanText

- `private(set) var steps: [CleanStep]` (Core/Clean/CleanRun.swift:102)
- `private(set) var states: [CleanStep: CleanStepState]` (Core/Clean/CleanRun.swift:103)
- `private(set) var wordsFound: Int?` (Core/Clean/CleanRun.swift:104)
- `private(set) var unclear: [Double]` (Core/Clean/CleanRun.swift:105)
- `private(set) var failure: String?` (Core/Clean/CleanRun.swift:106)
- `init(steps: [CleanStep] = CleanStep.full)` (Core/Clean/CleanRun.swift:108)
- `var started: Bool` (Core/Clean/CleanRun.swift:112)
- `var current: CleanStep?` (Core/Clean/CleanRun.swift:113)
- `var finished: Bool` (Core/Clean/CleanRun.swift:114)
- `func state(of step: CleanStep) -> CleanStepState` (Core/Clean/CleanRun.swift:116)
- `mutating func follow(_ path: [CleanStep])` (Core/Clean/CleanRun.swift:118)
- `mutating func prepend(_ step: CleanStep)` (Core/Clean/CleanRun.swift:125)
- `mutating func start(_ step: CleanStep)` (Core/Clean/CleanRun.swift:130)
- `mutating func finish(_ step: CleanStep, wordsFound found: Int? = nil)` (Core/Clean/CleanRun.swift:135)
- `mutating func markUnclear(_ times: [Double])` (Core/Clean/CleanRun.swift:141)
- `mutating func fail(_ message: String)` (Core/Clean/CleanRun.swift:145)
- `func text(for step: CleanStep) -> String` (Core/Clean/CleanRun.swift:149)

### CleanStep (enum)

Declared: `Core/Clean/CleanRun.swift:3`

Used by 3 files: `Backend/Clean/CleanJobs.swift` 1, `Backend/Clean/CleanPipeline.swift` 3, `Views/NowPlaying/CleanSongSheet.swift` 2

Uses: CleanBook, CleanEvent, CleanRun, CleanStepState, CleanText

Cases: download, mapFound, match, split, listen, check, find, fade, save

- `var id: Int` (Core/Clean/CleanRun.swift:6)
- `static let full: [CleanStep]` (Core/Clean/CleanRun.swift:8)
- `static let fromMap: [CleanStep]` (Core/Clean/CleanRun.swift:9)
- `var working: String` (Core/Clean/CleanRun.swift:11)

### CleanStepState (enum)

Declared: `Core/Clean/CleanRun.swift:95`

Used by 1 files: `Views/NowPlaying/CleanSongSheet.swift` 1

Uses: CleanBook, CleanEvent, CleanRun, CleanStep, CleanText

Cases: waiting, working, done

### CleanText (enum)

Declared: `Core/Clean/CleanRun.swift:165`

Used by 1 files: `Views/NowPlaying/CleanSongSheet.swift` 2

Uses: CleanBook, CleanEvent, CleanRun, CleanStep, CleanStepState

- `static func found(_ count: Int) -> String` (Core/Clean/CleanRun.swift:166)
- `static func checked(_ count: Int) -> String` (Core/Clean/CleanRun.swift:174)
- `static func unclear(_ count: Int) -> String?` (Core/Clean/CleanRun.swift:178)

### DemucsLayout (enum)

Declared: `Core/Clean/DemucsLayout.swift:3`

Used by 1 files: `Backend/Clean/CleanAudio.swift` 1

- `static let fftSize` (Core/Clean/DemucsLayout.swift:4)
- `static let hop` (Core/Clean/DemucsLayout.swift:5)
- `static let bins` (Core/Clean/DemucsLayout.swift:6)
- `static let frames` (Core/Clean/DemucsLayout.swift:7)
- `static let segment` (Core/Clean/DemucsLayout.swift:8)
- `static let pad` (Core/Clean/DemucsLayout.swift:9)
- `static let stride` (Core/Clean/DemucsLayout.swift:10)
- `static let overlapGain` (Core/Clean/DemucsLayout.swift:11)
- `static let spectrumScale: Float` (Core/Clean/DemucsLayout.swift:12)
- `static var paddedLength: Int` (Core/Clean/DemucsLayout.swift:14)
- `static func starts(count: Int) -> [Int]` (Core/Clean/DemucsLayout.swift:16)
- `static func weight(_ index: Int) -> Float` (Core/Clean/DemucsLayout.swift:28)
- `static func reflected(_ index: Int, length: Int) -> Int` (Core/Clean/DemucsLayout.swift:34)
- `static func window() -> [Float]` (Core/Clean/DemucsLayout.swift:41)

### HeardWord (struct)

Declared: `Core/Clean/CleanPlan.swift:3`

Used by 2 files: `Backend/Clean/CleanListener.swift` 7, `Backend/Clean/CleanPipeline.swift` 2

Uses: CleanFade, CleanMapJoin, CleanPlan, CleanPlanner, CleanPrune, TimedLyricLine, WorkSafeWords

- `let text: String` (Core/Clean/CleanPlan.swift:4)
- `let start: Double` (Core/Clean/CleanPlan.swift:5)
- `let end: Double` (Core/Clean/CleanPlan.swift:6)
- `var confidence: Double?` (Core/Clean/CleanPlan.swift:7)

### TimedLyricLine (struct)

Declared: `Core/Clean/CleanPlan.swift:10`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 2

Uses: CleanFade, CleanMapJoin, CleanPlan, CleanPlanner, CleanPrune, HeardWord, WorkSafeWords

- `let text: String` (Core/Clean/CleanPlan.swift:11)
- `let start: Double` (Core/Clean/CleanPlan.swift:12)
- `var end: Double?` (Core/Clean/CleanPlan.swift:13)
- `var words: [HeardWord]` (Core/Clean/CleanPlan.swift:14)

### WorkSafeWords (enum)

Declared: `Core/Clean/WorkSafeWords.swift:3`

Used by 2 files: `Backend/Clean/CleanPipeline.swift` 3, `Core/Clean/CleanPlan.swift` 4

- `static let version` (Core/Clean/WorkSafeWords.swift:4)
- `static let roots: [String: Kind]` (Core/Clean/WorkSafeWords.swift:10)
- `static let words: [String: Kind]` (Core/Clean/WorkSafeWords.swift:16)
- `static let suffixes` (Core/Clean/WorkSafeWords.swift:47)
- `static func normalized(_ raw: String) -> String` (Core/Clean/WorkSafeWords.swift:49)
- `static func collapsed(_ word: String) -> String` (Core/Clean/WorkSafeWords.swift:68)
- `static func kind(of raw: String) -> Kind?` (Core/Clean/WorkSafeWords.swift:74)
- `static func isExplicit(_ raw: String) -> Bool` (Core/Clean/WorkSafeWords.swift:88)
- `static func count(in line: String) -> Int` (Core/Clean/WorkSafeWords.swift:90)

### WorkSafeWords.Kind (enum)

Declared: `Core/Clean/WorkSafeWords.swift:6`

Used by: not traced (another type has the same name).

Cases: profanity, slur, sexual, drugs, violence

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:331`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:575`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController+Apply.swift:6`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:65`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:249`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:141`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### checked (4 types)

- CleanText: `Core/Clean/CleanRun.swift:174`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:17`
- ImportPace: `Core/Import/ImportPace.swift:10`
- PlanState: `Core/Support/PlanState.swift:16`

### clear (6 types)

- CleanBook: `Core/Clean/CleanRun.swift:84`
- CleanJobs: `Backend/Clean/CleanJobs.swift:59`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:106`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:82`
- SongLoudness: `Backend/Playback/SongLoudness.swift:67`
- TrailStore: `Backend/History/TrailStore.swift:51`

### collapsed (2 types)

- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:50`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:68`

### compare (2 types)

- CleanPrintCompare: `Core/Clean/CleanPrint.swift:96`
- SoundMatch: `Backend/Albums/SoundMatch.swift:43`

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

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:76`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:316`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### envelope (3 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:86`
- CleanPrint: `Core/Clean/CleanPrint.swift:10`
- SongLoudness: `Backend/Playback/SongLoudness.swift:37`

### fade (3 types)

- CleanPlanner: `Core/Clean/CleanPlan.swift:68`
- MapBubble: `Core/History/MapBubble.swift:30`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:408`

### fades (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:957`
- CleanPlan: `Core/Clean/CleanPlan.swift:31`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:6`

### failed (9 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- LanternShop: `Backend/Support/Lantern+Shop.swift:24`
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

### finish (10 types)

- BoundedIntake: `Core/Shared/BoundedIntake.swift:54`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- CommentOutbox: `Core/Comments/CommentWire.swift:258`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:145`

### finished (4 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:42`
- CleanRun: `Core/Clean/CleanRun.swift:114`
- SearchRepeat: `Core/Search/SearchRepeat.swift:12`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:87`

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

### frames (5 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:220`
- DemucsLayout: `Core/Clean/DemucsLayout.swift:7`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:242`
- MCUIArtworkSwipeArea: `Views/MCUIHost/MCUIMount.swift:385`
- WaveformBars: `Core/NowPlaying/WaveformBars.swift:6`

### full (3 types)

- CleanStep: `Core/Clean/CleanRun.swift:8`
- RevisionItems: `Core/History/HistoryModels.swift:56`
- SheetFit.Screen: `Core/Shared/SheetFit.swift:13`

### isBusy (3 types)

- CleanBook: `Core/Clean/CleanRun.swift:40`
- CleanJobs: `Backend/Clean/CleanJobs.swift:19`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:12`

### isExplicit (8 types)

- ApplePageCard: `Core/Search/ArtistPage.swift:8`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:95`
- MediaItem: `Core/Models/MusicModels.swift:36`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:63`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:12`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:9`
- Song: `Backend/Models/Models.swift:46`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:88`

### isSame (3 types)

- CleanPrintMatch: `Core/Clean/CleanPrint.swift:56`
- SoundMatch.Verdict: `Backend/Albums/SoundMatch.swift:34`
- VersionComparison: `Backend/History/PlaylistDiff.swift:71`

### joined (2 types)

- CleanPlanner: `Core/Clean/CleanPlan.swift:111`
- Speeding: `Core/History/Speeding.swift:15`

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

### length (5 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:9`
- PageSwipeShift: `Views/Shared/SwipePager.swift:257`
- SocialGhost: `Views/Social/SocialProfile.swift:289`
- SongComments: `Views/NowPlaying/SongComments.swift:428`
- SongShown: `Core/SongState/SongState.swift:36`

### lengthSlack (2 types)

- CleanPrintCompare: `Core/Clean/CleanPrint.swift:61`
- RecordingPick: `Core/Search/CatalogIdentity.swift:269`

### level (4 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:13`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:8`
- PlanState: `Core/Support/PlanState.swift:12`
- PlanState.Held: `Core/Support/PlanState.swift:48`

### merged (3 types)

- ArtistReleaseList: `Core/Artist/ArtistReleaseList.swift:10`
- CleanPlanner: `Core/Clean/CleanPlan.swift:91`
- PastRecaps: `Core/Stats/WeeklyRecapNotice.swift:38`

### offset (7 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:37`
- CleanPrintCompare: `Core/Clean/CleanPrint.swift:67`
- CleanPrintMatch: `Core/Clean/CleanPrint.swift:53`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:104`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:12`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:44`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:12`

### overlaps (2 types)

- CleanFade: `Core/Clean/CleanPlan.swift:21`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:63`

### plan (9 types)

- CleanMapJoin: `Core/Clean/CleanPlan.swift:37`
- CleanPlanner: `Core/Clean/CleanPlan.swift:47`
- CleanPrune: `Core/Clean/CleanPlan.swift:151`
- DefaultModules: `Core/Modules/DefaultModules.swift:43`
- DeluxeFold: `Core/Albums/DeluxeFold.swift:10`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:7`
- LanternHeld: `Core/Support/LanternOffer.swift:16`
- ScanDiff: `Core/Library/ScanDiff.swift:15`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:16`

### ring (5 types)

- CleanBook: `Core/Clean/CleanRun.swift:44`
- CleanJobs: `Backend/Clean/CleanJobs.swift:17`
- Design.Unlock: `Core/Shared/Design.swift:464`
- NoteMorph: `Core/Shared/NoteMorph.swift:21`
- Picture: `Core/Shared/Picture.swift:45`

### run (13 types)

- AMRFileListDump: `App/BackroomApp.swift:306`
- BackdropDump: `Views/NowPlaying/NativeBackdrop.swift:127`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:195`
- CleanBook: `Core/Clean/CleanRun.swift:42`
- CleanJobs: `Backend/Clean/CleanJobs.swift:15`
- CleanPipeline: `Backend/Clean/CleanPipeline.swift:48`
- FrameDriver: `Views/Shared/SwipePager.swift:352`
- PageSlideDriver: `Views/Shared/SwipePager.swift:155`
- PausingClock: `Core/Create/PausingClock.swift:11`
- Retry: `Core/Work/Retry.swift:6`
- SongMenu: `Views/Shared/SongMenu.swift:10`
- Toast.Action: `Views/Shared/Toast.swift:14`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:116`

### runs (3 types)

- CleanBook: `Core/Clean/CleanRun.swift:36`
- MapDay: `Core/History/MapDays.swift:15`
- MapDays: `Core/History/MapDays.swift:22`

### segment (2 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:8`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:31`

### started (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:10`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:74`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- ImportWindow: `Core/Import/ImportWindow.swift:8`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:74`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:156`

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

### steps (4 types)

- CleanRun: `Core/Clean/CleanRun.swift:102`
- ImportService: `Core/Import/LibraryImportFile.swift:86`
- TourController: `Views/Onboarding/Tour.swift:102`
- TrailFilter: `Core/History/TrailFilter.swift:37`

### unclear (4 types)

- CleanPlan: `Core/Clean/CleanPlan.swift:33`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:8`
- CleanRun: `Core/Clean/CleanRun.swift:105`
- CleanText: `Core/Clean/CleanRun.swift:178`

### version (19 types)

- AppAttestRequest: `Core/Support/AppAttestRequest.swift:4`
- CoverColors: `Backend/Library/CoverColors.swift:14`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:289`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- RoadPack: `Core/History/RoadPack.swift:11`
- RoadPacks: `Backend/History/RoadPacks.swift:46`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:10`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### weight (3 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:28`
- FittedMarquee: `Views/Library/LibraryListsView.swift:298`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:15`

### window (5 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:41`
- ImportPace: `Core/Import/ImportPace.swift:4`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:72`
- SessionArtists: `Core/History/SessionArtists.swift:12`
- StatsGraphView: `Views/Stats/StatsGraph.swift:10`

### wordCount (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:958`
- CleanPlan: `Core/Clean/CleanPlan.swift:32`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:7`

### words (5 types)

- CleanListener: `Backend/Clean/CleanListener.swift:15`, `Backend/Clean/CleanListener.swift:22`, `Backend/Clean/CleanListener.swift:45`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:20`
- LyricLine: `Core/Models/MusicModels.swift:166`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:14`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:16`
