# Core-Support

Folder `Backroom/Core/Support`: 7 files, 17 types, 46 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Library (1).

Its types are used from: Backend-Playback (8), Backend-Search (7), Backend-Artwork (6), Debug (6), Backend-Support (5), Backend-Modules (3), Views-Artist (3), Views-Social (3), App (1), Backend-Downloads (1), Backend-State (1), Backend-Tracker (1), Core-Search (1), Core-Tracker (1), Views-Search (1), Views-Shared (1), Views-Stats (1).

## Files

- `Core/Support/ActivityItem.swift`: ActivityItem, ActivityItem.Key, ActivityKind, ActivitySubject
- `Core/Support/AddressCheck.swift`: AddressCheck
- `Core/Support/NamedScreen.swift`: NamedScreen, ScreenAction, ScreenCondition, ScreenMark, ScreenRoute, ScreenSettle, ScreenSettle.Answer, ScreenSettle.Tick
- `Core/Support/PushRules.swift`: PushRules
- `Core/Support/SafeLog.swift`: SafeLog
- `Core/Support/SwipeMeasure.swift`: SwipeMeasure
- `Core/Support/TagText.swift`: MediaItem (extension), TagText

## Types

### ActivityItem (struct)

Declared: `Core/Support/ActivityItem.swift:26`

Used by 1 files: `Backend/Support/WorkActivity.swift` 9

Uses: ActivityKind, ActivitySubject

- `let key: Key` (Core/Support/ActivityItem.swift:33)
- `var detail: String?` (Core/Support/ActivityItem.swift:34)
- `var count` (Core/Support/ActivityItem.swift:35)
- `var time: Date` (Core/Support/ActivityItem.swift:36)
- `func title(running: Bool) -> String` (Core/Support/ActivityItem.swift:38)

### ActivityItem.Key (struct)

Declared: `Core/Support/ActivityItem.swift:27`

Used by: not traced (another type has the same name).

Uses: ActivityKind, ActivitySubject

- `let kind: ActivityKind` (Core/Support/ActivityItem.swift:28)
- `let tag: String` (Core/Support/ActivityItem.swift:29)
- `let subject: ActivitySubject` (Core/Support/ActivityItem.swift:30)

### ActivityKind (enum)

Declared: `Core/Support/ActivityItem.swift:3`

Used by 1 files: `Backend/Support/WorkActivity.swift` 3

Uses: ActivityItem, ActivitySubject

Cases: scan, cache, artwork, saving, library, lyrics, download

### ActivitySubject (enum)

Declared: `Core/Support/ActivityItem.swift:7`

Used by 3 files: `Backend/Artwork/ImageStore.swift` 1, `Backend/State/LibraryState.swift` 1, `Backend/Support/WorkActivity.swift` 3

Uses: ActivityItem, ActivityKind

Cases: text, url, artwork

- `var text: String` (Core/Support/ActivityItem.swift:12)

### AddressCheck (enum)

Declared: `Core/Support/AddressCheck.swift:3`

Used by 16 files: `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Artwork/LyricClipRenderer.swift` 1, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 1, `Backend/Playback/StreamAssetLoader.swift` 1, `Backend/Search/AlbumFactsStore.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/CatalogProviders.swift` 1, `Backend/Search/SearchProvider.swift` 2, `Core/Search/SearchLead.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView+Albums.swift` 1, `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Search/SearchView+Rows.swift` 1

- `static func isWithin(_ host: String?, _ domain: String) -> Bool` (Core/Support/AddressCheck.swift:4)
- `static func isAppleArtwork(_ url: URL?) -> Bool` (Core/Support/AddressCheck.swift:9)
- `static func isAppleMusicPage(_ url: URL?) -> Bool` (Core/Support/AddressCheck.swift:14)
- `static func isFile(_ url: URL, inside folder: URL) -> Bool` (Core/Support/AddressCheck.swift:19)
- `static func isStoreID(_ id: String) -> Bool` (Core/Support/AddressCheck.swift:26)

### NamedScreen (enum)

Declared: `Core/Support/NamedScreen.swift:6`

Used by 2 files: `Debug/LaunchHooks.swift` 2, `Debug/ScreenLaunch.swift` 4

Uses: HomePage, ScreenAction, ScreenCondition, ScreenMark, ScreenRoute, ScreenSettle, ScreenSettle.Tick

Cases: terms, libraryEmpty, social, settings, inbox

- `var homePage: HomePage?` (Core/Support/NamedScreen.swift:13)
- `var pushesSettings: Bool` (Core/Support/NamedScreen.swift:23)
- `var route: ScreenRoute` (Core/Support/NamedScreen.swift:33)
- `var condition: ScreenCondition` (Core/Support/NamedScreen.swift:43)
- `var expectsCover: Bool` (Core/Support/NamedScreen.swift:53)
- `static func requested(in arguments: [String], flag: String) -> NamedScreen?` (Core/Support/NamedScreen.swift:63)
- `static func readyLine(name: String, top: Double, scale: Double) -> String` (Core/Support/NamedScreen.swift:68)
- `static func failLine(name: String, reason: String, facts: String) -> String` (Core/Support/NamedScreen.swift:72)

### PushRules (enum)

Declared: `Core/Support/PushRules.swift:3`

Used by 2 files: `App/BackroomAppDelegate.swift` 1, `Backend/Support/PushDevices.swift` 2

- `static let recapKind` (Core/Support/PushRules.swift:4)
- `static func hex(_ bytes: [UInt8]) -> String` (Core/Support/PushRules.swift:6)
- `static func opensRecap(_ info: [AnyHashable: Any]) -> Bool` (Core/Support/PushRules.swift:13)
- `static func sandbox(debug: Bool, receiptName: String?) -> Bool` (Core/Support/PushRules.swift:19)

### SafeLog (enum)

Declared: `Core/Support/SafeLog.swift:3`

Used by 16 files: `Backend/Downloads/Downloads.swift` 1, `Backend/Modules/ModuleRegistry.swift` 2, `Backend/Modules/ModuleSearchFanout.swift` 1, `Backend/Playback/PlaybackCoordinator+Engine.swift` 1, `Backend/Playback/PlaybackCoordinator+Interruptions.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 1, `Backend/Playback/PlaybackCoordinator+QueueEdits.swift` 1, `Backend/Playback/PlaybackCoordinator+Session.swift` 1, `Backend/Playback/PlaybackCoordinator+Transport.swift` 1, `Backend/Playback/StreamAssetLoader.swift` 2, `Backend/Search/AppleStoreLookup.swift` 1, `Backend/Search/PlaybackResolver.swift` 2, `Backend/Support/PushDevices.swift` 2, `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialSettings.swift` 2, `Views/Stats/RadioView.swift` 1

- `static func error(_ error: Error) -> String` (Core/Support/SafeLog.swift:4)

### ScreenAction (enum)

Declared: `Core/Support/NamedScreen.swift:85`

Used by 1 files: `Debug/ScreenLaunch.swift` 1

Uses: HomePage, NamedScreen, ScreenCondition, ScreenMark, ScreenRoute, ScreenSettle, ScreenSettle.Tick

Cases: openInbox

### ScreenCondition (enum)

Declared: `Core/Support/NamedScreen.swift:101`

Used by: no other file.

Uses: HomePage, NamedScreen, ScreenAction, ScreenMark, ScreenRoute, ScreenSettle, ScreenSettle.Tick

Cases: none, libraryEmpty

### ScreenMark (enum)

Declared: `Core/Support/NamedScreen.swift:77`

Used by 2 files: `Debug/ScreenLaunch.swift` 7, `Views/Shared/ScreenMark.swift` 2

Uses: HomePage, NamedScreen, ScreenAction, ScreenCondition, ScreenRoute, ScreenSettle, ScreenSettle.Tick

Cases: terms, libraryHome, social, settings, inbox

- `static func isShown(frame: CGRect, in bounds: CGRect) -> Bool` (Core/Support/NamedScreen.swift:80)

### ScreenRoute (enum)

Declared: `Core/Support/NamedScreen.swift:89`

Used by: no other file.

Uses: HomePage, NamedScreen, ScreenAction, ScreenCondition, ScreenMark, ScreenSettle, ScreenSettle.Tick

Cases: direct, via

- `var target: ScreenMark` (Core/Support/NamedScreen.swift:93)

### ScreenSettle (struct)

Declared: `Core/Support/NamedScreen.swift:105`

Used by 1 files: `Debug/ScreenLaunch.swift` 3

Uses: HomePage, NamedScreen, ScreenAction, ScreenCondition, ScreenMark, ScreenRoute

- `let route: ScreenRoute` (Core/Support/NamedScreen.swift:131)
- `let expectsCover: Bool` (Core/Support/NamedScreen.swift:132)
- `let limit: Int` (Core/Support/NamedScreen.swift:133)
- `init(route: ScreenRoute, expectsCover: Bool, limit: Int)` (Core/Support/NamedScreen.swift:145)
- `init(_ screen: NamedScreen)` (Core/Support/NamedScreen.swift:151)
- `mutating func next(_ tick: Tick) -> Answer` (Core/Support/NamedScreen.swift:155)

### ScreenSettle.Answer (enum)

Declared: `Core/Support/NamedScreen.swift:124`

Used by: not traced (another type has the same name).

Uses: HomePage, NamedScreen, ScreenAction, ScreenCondition, ScreenMark, ScreenRoute, ScreenSettle.Tick

Cases: wait, act, ready, fail

### ScreenSettle.Tick (struct)

Declared: `Core/Support/NamedScreen.swift:106`

Used by 1 files: `Debug/ScreenLaunch.swift` 1

Uses: HomePage, NamedScreen, ScreenAction, ScreenCondition, ScreenMark, ScreenRoute

- `var marks: Set<ScreenMark>` (Core/Support/NamedScreen.swift:107)
- `var conditionMet: Bool` (Core/Support/NamedScreen.swift:108)
- `var animating: String?` (Core/Support/NamedScreen.swift:109)
- `var covered: String?` (Core/Support/NamedScreen.swift:110)
- `var fingerprint: Int` (Core/Support/NamedScreen.swift:111)
- `var changed: String?` (Core/Support/NamedScreen.swift:112)
- `init(marks: Set<ScreenMark>, conditionMet: Bool = true, animating: String? = nil, covered: String? = nil, fingerprint: Int = 0, changed: String? = nil)` (Core/Support/NamedScreen.swift:114)

### SwipeMeasure (enum)

Declared: `Core/Support/SwipeMeasure.swift:3`

Used by 1 files: `Views/Social/SocialView.swift` 1

Cases: start, finish, none

- `static func step(was: Int?, now: Int?) -> SwipeMeasure` (Core/Support/SwipeMeasure.swift:6)

### TagText (enum)

Declared: `Core/Support/TagText.swift:3`

Used by 3 files: `Backend/Modules/ModuleEngine.swift` 4, `Backend/Tracker/TrackerRules.swift` 2, `Core/Tracker/TrackerRules+Text.swift` 1

Uses: MediaItem

- `static let longest` (Core/Support/TagText.swift:4)
- `static func capped(_ text: String) -> String` (Core/Support/TagText.swift:6)
- `static func cappedLine(_ text: String) -> String` (Core/Support/TagText.swift:11)

## Extensions here of types from elsewhere

### MediaItem (from Core-Models)

Extended in: `Core/Support/TagText.swift:19`

- `func withCappedTags() -> MediaItem` (Core/Support/TagText.swift:20)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### changed (2 types)

- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:113`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:112`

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

### detail (14 types)

- ActivityItem: `Core/Support/ActivityItem.swift:34`
- ActivityRow: `Backend/Support/WorkActivity.swift:158`
- ActivityScan: `Backend/Support/WorkActivity.swift:13`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- ModuleError: `Backend/Modules/ModuleEngine.swift:846`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:89`
- SongCommentMatchPicker: `Views/NowPlaying/SongCommentsViews.swift:231`
- StatsRow: `Views/Shared/StatsLook.swift:66`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:26`

### error (4 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:200`
- Notice: `Core/Shared/Notice.swift:20`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:31`
- SafeLog: `Core/Support/SafeLog.swift:4`

### expectsCover (2 types)

- NamedScreen: `Core/Support/NamedScreen.swift:53`
- ScreenSettle: `Core/Support/NamedScreen.swift:132`

### fingerprint (3 types)

- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:64`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:391`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:111`

### hex (3 types)

- ModuleOrigin: `Core/Modules/ModuleMoves.swift:53`
- PushRules: `Core/Support/PushRules.swift:6`
- Sequence: `Core/Shared/Hex.swift:4`

### homePage (2 types)

- LaunchHooks: `Debug/LaunchHooks.swift:68`
- NamedScreen: `Core/Support/NamedScreen.swift:13`

### isShown (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:6`
- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:26`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:40`
- ScreenMark: `Core/Support/NamedScreen.swift:80`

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
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:85`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### limit (13 types)

- Activity: `Backend/Support/WorkActivity.swift:17`
- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:88`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:4`
- CacheMisses: `Core/Shared/StoreLookup.swift:30`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:60`
- FreezeLog: `Debug/FreezeLog.swift:8`
- LibraryPinList: `Core/Library/LibraryPinList.swift:36`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:23`, `Core/Library/PlayHistoryList.swift:30`
- RecentSearches: `Backend/Search/RecentSearches.swift:7`
- RoadLimits: `Core/History/RoadLimits.swift:117`
- RoadSegment: `Core/History/RoadLimits.swift:28`
- ScreenSettle: `Core/Support/NamedScreen.swift:133`
- SpeedingMark: `Core/History/Speeding.swift:8`

### longest (4 types)

- CleanFadeCheck: `Backend/Clean/CleanPipeline.swift:223`
- EmailCode: `Core/Create/EmailCode.swift:5`
- SongLength: `Core/Shared/SongLength.swift:4`
- TagText: `Core/Support/TagText.swift:4`

### marks (4 types)

- HistoryMapBar: `Views/History/HistoryMapPieces.swift:109`
- MapDays: `Core/History/MapDays.swift:70`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:107`
- Speeding: `Core/History/Speeding.swift:17`

### next (12 types)

- AccountFlow: `Core/Create/AccountForm.swift:35`
- DeezerProfile.Page: `Core/Import/ImportBatch.swift:33`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:13`, `Core/Import/ImportModuleTurn.swift:17`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- NewestAnswer: `Core/Work/Newest.swift:15`
- NewestAnswerByKey: `Core/Work/Newest.swift:42`
- ScreenSettle: `Core/Support/NamedScreen.swift:155`
- SoundCloudLibrary.Page: `Core/Import/WebSession/SoundCloudLibrary.swift:11`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:11`
- TourController: `Views/Onboarding/Tour.swift:135`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:11`

### route (2 types)

- NamedScreen: `Core/Support/NamedScreen.swift:33`
- ScreenSettle: `Core/Support/NamedScreen.swift:131`

### sandbox (2 types)

- PushDevices: `Backend/Support/PushDevices.swift:9`
- PushRules: `Core/Support/PushRules.swift:19`

### step (4 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:5`
- PlayNextChain: `Core/Playback/PlayNextChain.swift:12`
- StallWatch: `Core/Playback/StallWatch.swift:20`
- SwipeMeasure: `Core/Support/SwipeMeasure.swift:6`

### subject (6 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:30`
- ImageSource: `Backend/Artwork/ImageStore.swift:22`
- InboxEvent: `Core/Models/InboxGroups.swift:10`
- InboxGroup: `Core/Models/InboxGroups.swift:17`
- SocialReport: `Core/Models/SocialReport.swift:19`
- SocialReportMenu: `Views/Social/SocialReportStore.swift:56`

### tag (2 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:29`
- SongCover: `Core/Artwork/SongCover.swift:113`

### target (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:152`
- PageSwipeLanding: `Views/Shared/PageSwipeLanding.swift:31`
- ScreenRoute: `Core/Support/NamedScreen.swift:93`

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
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:1016`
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
