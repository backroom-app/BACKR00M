# Core-Support

Folder `Backroom/Core/Support`: 7 files, 22 types, 52 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Library (1), Core-Shared (1).

Its types are used from: Backend-Support (12), Backend-Playback (8), Backend-Search (7), Debug (6), Backend-Artwork (5), Views-Settings (4), Backend-Modules (3), Views-Artist (3), Views-Social (3), App (1), Backend-Clean (1), Backend-Downloads (1), Backend-Tracker (1), Core-Search (1), Core-Tracker (1), Views-Search (1), Views-Shared (1), Views-Stats (1).

## Files

- `Core/Support/AddressCheck.swift`: AddressCheck
- `Core/Support/LanternOffer.swift`: LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, UnlockFeature, UnlockMoment
- `Core/Support/NamedScreen.swift`: NamedScreen, ScreenAction, ScreenCondition, ScreenMark, ScreenRoute, ScreenSettle, ScreenSettle.Answer, ScreenSettle.Tick
- `Core/Support/PushRules.swift`: PushRules
- `Core/Support/SafeLog.swift`: SafeLog
- `Core/Support/SwipeMeasure.swift`: SwipeMeasure
- `Core/Support/TagText.swift`: MediaItem (extension), TagText

## Types

### AddressCheck (enum)

Declared: `Core/Support/AddressCheck.swift:3`

Used by 16 files: `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Artwork/LyricClipRenderer.swift` 1, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 1, `Backend/Playback/StreamAssetLoader.swift` 1, `Backend/Search/AlbumFactsStore.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/CatalogProviders.swift` 1, `Backend/Search/SearchProvider.swift` 2, `Core/Search/SearchLead.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView+Albums.swift` 1, `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Search/SearchView+Rows.swift` 1

- `static func isWithin(_ host: String?, _ domain: String) -> Bool` (Core/Support/AddressCheck.swift:4)
- `static func isAppleArtwork(_ url: URL?) -> Bool` (Core/Support/AddressCheck.swift:9)
- `static func isAppleMusicPage(_ url: URL?) -> Bool` (Core/Support/AddressCheck.swift:14)
- `static func isFile(_ url: URL, inside folder: URL) -> Bool` (Core/Support/AddressCheck.swift:19)
- `static func isStoreID(_ id: String) -> Bool` (Core/Support/AddressCheck.swift:26)

### LanternAsk (enum)

Declared: `Core/Support/LanternOffer.swift:50`

Used by 3 files: `Backend/Clean/CleanLibrary.swift` 2, `Backend/Support/Lantern+Shop.swift` 1, `Views/Settings/UnlockSheet.swift` 3

Uses: LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, Notice, UnlockFeature, UnlockMoment

- `static func shows(_ moment: UnlockMoment, unlocked: Bool, askedAfterSignUp: Bool) -> Bool` (Core/Support/LanternOffer.swift:51)
- `static func allows(debug: Bool, unlocked: () -> Bool) -> Bool` (Core/Support/LanternOffer.swift:59)
- `static func notice(for outcome: LanternBuy) -> Notice?` (Core/Support/LanternOffer.swift:63)
- `static func closes(after outcome: LanternBuy) -> Bool` (Core/Support/LanternOffer.swift:73)
- `static func restoreNotice(unlocked: Bool) -> Notice` (Core/Support/LanternOffer.swift:80)

### LanternBuy (enum)

Declared: `Core/Support/LanternOffer.swift:41`

Used by 2 files: `Backend/Support/Lantern+Shop.swift` 1, `Backend/Support/Lantern+Store.swift` 1

Uses: LanternAsk, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, Notice, UnlockFeature, UnlockMoment

Cases: bought, boughtAwaitingPass, waiting, cancelled, unconfirmed, failed

### LanternHeld (struct)

Declared: `Core/Support/LanternOffer.swift:15`

Used by 1 files: `Backend/Support/Lantern+Shop.swift` 2

Uses: LanternAsk, LanternBuy, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, Notice, UnlockFeature, UnlockMoment

- `let plan: LanternPlan?` (Core/Support/LanternOffer.swift:16)
- `let expires: Date?` (Core/Support/LanternOffer.swift:17)
- `let revoked: Bool` (Core/Support/LanternOffer.swift:18)
- `let upgraded: Bool` (Core/Support/LanternOffer.swift:19)

### LanternHolds (enum)

Declared: `Core/Support/LanternOffer.swift:22`

Used by 1 files: `Backend/Support/Lantern+Shop.swift` 1

Uses: LanternAsk, LanternBuy, LanternHeld, LanternOfferText, LanternPeriod, LanternPlan, Notice, UnlockFeature, UnlockMoment

- `static func live(_ held: [LanternHeld], now: Date) -> Bool` (Core/Support/LanternOffer.swift:23)

### LanternOfferText (enum)

Declared: `Core/Support/LanternOffer.swift:89`

Used by 2 files: `Backend/Support/Lantern+Shop.swift` 1, `Views/Settings/UnlockSheet.swift` 3

Uses: LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternPeriod, LanternPlan, Notice, UnlockFeature, UnlockMoment

- `static func freeDays(value: Int, unit: LanternPeriod) -> Int` (Core/Support/LanternOffer.swift:90)
- `static func yearSaving(month: Decimal, year: Decimal) -> Int?` (Core/Support/LanternOffer.swift:99)
- `static func button(_ plan: LanternPlan, price: String, freeDays: Int?) -> String` (Core/Support/LanternOffer.swift:107)
- `static func fine(_ plan: LanternPlan, price: String, freeDays: Int?) -> String` (Core/Support/LanternOffer.swift:113)

### LanternPeriod (enum)

Declared: `Core/Support/LanternOffer.swift:85`

Used by 1 files: `Backend/Support/Lantern+Shop.swift` 1

Uses: LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPlan, Notice, UnlockFeature, UnlockMoment

Cases: day, week, month, year

### LanternPlan (enum)

Declared: `Core/Support/LanternOffer.swift:3`

Used by 3 files: `Backend/Support/Lantern+Shop.swift` 7, `Backend/Support/Lantern+Store.swift` 1, `Views/Settings/UnlockSheet.swift` 2

Uses: LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, Notice, UnlockFeature, UnlockMoment

Cases: month, year, keep

- `var renews: Bool` (Core/Support/LanternOffer.swift:8)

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

Used by 17 files: `Backend/Downloads/Downloads.swift` 1, `Backend/Modules/ModuleRegistry.swift` 2, `Backend/Modules/ModuleSearchFanout.swift` 1, `Backend/Playback/PlaybackCoordinator+Engine.swift` 1, `Backend/Playback/PlaybackCoordinator+Interruptions.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 1, `Backend/Playback/PlaybackCoordinator+QueueEdits.swift` 1, `Backend/Playback/PlaybackCoordinator+Session.swift` 1, `Backend/Playback/PlaybackCoordinator+Transport.swift` 1, `Backend/Playback/StreamAssetLoader.swift` 2, `Backend/Search/AppleStoreLookup.swift` 1, `Backend/Search/PlaybackResolver.swift` 2, `Backend/Support/Lantern+Shop.swift` 1, `Backend/Support/PushDevices.swift` 2, `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialSettings.swift` 2, `Views/Stats/RadioView.swift` 1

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

### UnlockFeature (enum)

Declared: `Core/Support/LanternOffer.swift:11`

Used by: no other file.

Uses: LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, Notice, UnlockMoment

Cases: cleanSongs

### UnlockMoment (enum)

Declared: `Core/Support/LanternOffer.swift:35`

Used by 1 files: `Views/Settings/UnlockSheet.swift` 1

Uses: LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, Notice, UnlockFeature

Cases: signedUp, settings, feature

## Extensions here of types from elsewhere

### MediaItem (from Core-Models)

Extended in: `Core/Support/TagText.swift:19`

- `func withCappedTags() -> MediaItem` (Core/Support/TagText.swift:20)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### allows (4 types)

- Lantern: `Backend/Support/Lantern+Device.swift:49`
- LanternAsk: `Core/Support/LanternOffer.swift:59`
- ModuleHosts: `Core/Modules/ModuleHosts.swift:45`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:67`

### button (2 types)

- BackroomSelectLog: `Views/MCUIHost/BackroomAccessories.swift:90`
- LanternOfferText: `Core/Support/LanternOffer.swift:107`

### changed (3 types)

- LanternShop: `Backend/Support/Lantern+Shop.swift:36`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:113`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:112`

### error (4 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:199`
- Notice: `Core/Shared/Notice.swift:20`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:31`
- SafeLog: `Core/Support/SafeLog.swift:4`

### expectsCover (2 types)

- NamedScreen: `Core/Support/NamedScreen.swift:53`
- ScreenSettle: `Core/Support/NamedScreen.swift:132`

### expires (2 types)

- Lantern.Pass: `Backend/Support/Lantern.swift:20`
- LanternHeld: `Core/Support/LanternOffer.swift:17`

### fingerprint (3 types)

- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:64`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:391`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:111`

### freeDays (2 types)

- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:13`
- LanternOfferText: `Core/Support/LanternOffer.swift:90`

### hex (3 types)

- ModuleOrigin: `Core/Modules/ModuleMoves.swift:51`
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

### limit (13 types)

- Activity: `Backend/Support/WorkActivity.swift:65`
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

### live (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:18`
- LanternHolds: `Core/Support/LanternOffer.swift:23`
- SealedPlace: `Core/Store/SealedPlace.swift:6`
- SocialPerson: `Views/Social/SocialSample.swift:31`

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

### next (11 types)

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

### notice (9 types)

- CommentNoticeRow: `Views/Social/CommentNoticeRows.swift:40`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:38`
- InboxFriendRow: `Views/Social/InboxNoticeRows.swift:76`
- LanternAsk: `Core/Support/LanternOffer.swift:63`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:7`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:29`
- WebSignIn: `Core/Import/WebSignIn.swift:28`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:7`

### plan (8 types)

- CleanMapJoin: `Core/Clean/CleanPlan.swift:37`
- CleanPlanner: `Core/Clean/CleanPlan.swift:47`
- CleanPrune: `Core/Clean/CleanPlan.swift:151`
- DefaultModules: `Core/Modules/DefaultModules.swift:43`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:7`
- LanternHeld: `Core/Support/LanternOffer.swift:16`
- ScanDiff: `Core/Library/ScanDiff.swift:15`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:16`

### route (2 types)

- NamedScreen: `Core/Support/NamedScreen.swift:33`
- ScreenSettle: `Core/Support/NamedScreen.swift:131`

### sandbox (2 types)

- PushDevices: `Backend/Support/PushDevices.swift:9`
- PushRules: `Core/Support/PushRules.swift:19`

### shows (8 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:88`
- LanternAsk: `Core/Support/LanternOffer.swift:51`
- LoadingSong: `Core/Playback/PlaybackRules.swift:111`
- LyricReload: `Core/Lyrics/LyricReload.swift:31`
- OfflineCopyHint: `Core/Playback/OfflineCopyHint.swift:4`
- SongLoading: `Backend/Playback/StartPlayback.swift:104`

### step (3 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:5`
- StallWatch: `Core/Playback/StallWatch.swift:20`
- SwipeMeasure: `Core/Support/SwipeMeasure.swift:6`

### target (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:152`
- PageSwipeLanding: `Views/Shared/PageSwipeLanding.swift:31`
- ScreenRoute: `Core/Support/NamedScreen.swift:93`
