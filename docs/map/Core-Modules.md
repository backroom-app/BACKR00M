# Core-Modules

Folder `Backroom/Core/Modules`: 7 files, 17 types, 98 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-Modules (19), Views-Settings (2), Backend-Artwork (1), Backend-Lyrics (1), Backend-Search (1).

## Files

- `Core/Modules/DefaultModules.swift`: DefaultModules, DefaultModules.Module, DefaultModules.Plan, DefaultModules.Record
- `Core/Modules/ModuleHosts.swift`: ModuleHostConsent, ModuleHosts, ModuleHosts.Listed
- `Core/Modules/ModuleLoadMark.swift`: ModuleLoadMark
- `Core/Modules/ModuleMoves.swift`: ModuleMoves, ModuleOrigin, ModuleStreamLinks, ModuleStreamLinks.Source
- `Core/Modules/ModulePins.swift`: ModulePins, ModulePins.Pin
- `Core/Modules/ModuleRank.swift`: ModuleRank
- `Core/Modules/ModuleReview.swift`: ModuleReview, ModuleReview.Previous

## Types

### DefaultModules (enum)

Declared: `Core/Modules/DefaultModules.swift:3`

Used by 1 files: `Backend/Modules/ModuleRegistry.swift` 3

Uses: ModuleMoves

- `static let all` (Core/Modules/DefaultModules.swift:14)
- `static let offeredKey` (Core/Modules/DefaultModules.swift:21)
- `static func start(installed: [String], hasModuleList: Bool, busy: Bool, record: Record) -> [Module]` (Core/Modules/DefaultModules.swift:30)
- `static func install(_ modules: [Module], record: Record, adding add: (Module) async -> Bool) async` (Core/Modules/DefaultModules.swift:37)
- `static func plan(installed: [String], hasModuleList: Bool, stored read: (String) -> [String]?, busy: Bool) -> Plan` (Core/Modules/DefaultModules.swift:43)
- `static func offering(_ id: String, stored read: (String) -> [String]?) -> [String]` (Core/Modules/DefaultModules.swift:47)

### DefaultModules.Module (struct)

Declared: `Core/Modules/DefaultModules.swift:4`

Used by: no other file.

Uses: DefaultModules.Record, ModuleMoves

- `let id: String` (Core/Modules/DefaultModules.swift:5)
- `let url: String` (Core/Modules/DefaultModules.swift:6)

### DefaultModules.Plan (struct)

Declared: `Core/Modules/DefaultModules.swift:9`

Used by: not traced (another type has the same name).

Uses: DefaultModules.Module, DefaultModules.Record, ModuleMoves

- `let install: [Module]` (Core/Modules/DefaultModules.swift:10)
- `let offered: [String]` (Core/Modules/DefaultModules.swift:11)

### DefaultModules.Record (struct)

Declared: `Core/Modules/DefaultModules.swift:24`

Used by 1 files: `Backend/Modules/ModuleRegistry.swift` 1

Uses: DefaultModules.Module, ModuleMoves

- `let read: (String) -> [String]?` (Core/Modules/DefaultModules.swift:25)
- `let write: ([String], String) -> Void` (Core/Modules/DefaultModules.swift:26)

### ModuleHostConsent (enum)

Declared: `Core/Modules/ModuleHosts.swift:101`

Used by 3 files: `Backend/Modules/ModuleEngine.swift` 2, `Backend/Modules/ModuleRegistry.swift` 5, `Core/Modules/ModuleReview.swift` 1

Uses: ModuleHosts, ModuleHosts.Listed

- `static let prefix` (Core/Modules/ModuleHosts.swift:102)
- `static let ourAddress` (Core/Modules/ModuleHosts.swift:103)
- `static func key(for address: String) -> String` (Core/Modules/ModuleHosts.swift:105)
- `static func verified(_ address: String) -> Bool` (Core/Modules/ModuleHosts.swift:109)
- `static func asks(declared: [String], allowed: [String]?, verified: Bool, automatic: Bool) -> [String]` (Core/Modules/ModuleHosts.swift:123)
- `static func reviews(asks: [String], codeChanged: Bool, verified: Bool) -> Bool` (Core/Modules/ModuleHosts.swift:129)
- `static func reachable(declared: [String], allowed: [String]?) -> [String]` (Core/Modules/ModuleHosts.swift:133)

### ModuleHosts (enum)

Declared: `Core/Modules/ModuleHosts.swift:3`

Used by 5 files: `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Modules/ModuleEngine.swift` 9, `Backend/Modules/ModuleRegistry.swift` 3, `Core/Modules/ModuleReview.swift` 1, `Views/Settings/ModulesView.swift` 1

Uses: ModuleHostConsent

- `static let missingList` (Core/Modules/ModuleHosts.swift:10)
- `static func listed(_ raw: Any?) -> Listed` (Core/Modules/ModuleHosts.swift:12)
- `static func loadProblem(_ listed: Listed) -> String?` (Core/Modules/ModuleHosts.swift:23)
- `static func name(_ text: String) -> String?` (Core/Modules/ModuleHosts.swift:31)
- `static func allows(_ url: URL, hosts: [String]) -> Bool` (Core/Modules/ModuleHosts.swift:45)
- `static func handsBack(_ url: URL, hosts: [String]) -> Bool` (Core/Modules/ModuleHosts.swift:55)
- `static func allowsRedirect(from: URL, to: URL, hosts: [String]) -> Bool` (Core/Modules/ModuleHosts.swift:60)
- `static func talksTo(_ hosts: [String]) -> String` (Core/Modules/ModuleHosts.swift:64)
- `static func passes(_ address: URL, hosts: [String]) -> URL?` (Core/Modules/ModuleHosts.swift:68)
- `static func scrubbed(_ value: Any?, hosts: [String]) -> Any?` (Core/Modules/ModuleHosts.swift:72)
- `static func refusal(_ url: URL) -> String` (Core/Modules/ModuleHosts.swift:92)

### ModuleHosts.Listed (enum)

Declared: `Core/Modules/ModuleHosts.swift:4`

Used by: no other file.

Uses: ModuleHostConsent

Cases: hosts, missing, notAServer

### ModuleLoadMark (enum)

Declared: `Core/Modules/ModuleLoadMark.swift:3`

Used by 2 files: `Backend/Modules/ModuleEngine.swift` 2, `Backend/Modules/ModuleRegistry.swift` 4

Uses: ModuleMoves

- `static let froze` (Core/Modules/ModuleLoadMark.swift:4)
- `static var folder: URL` (Core/Modules/ModuleLoadMark.swift:6)
- `static func file(for moduleID: String, in folder: URL) -> URL` (Core/Modules/ModuleLoadMark.swift:11)
- `static func froze(_ moduleID: String, in folder: URL = folder) -> Bool` (Core/Modules/ModuleLoadMark.swift:15)
- `static func mark(_ moduleID: String, in folder: URL = folder)` (Core/Modules/ModuleLoadMark.swift:19)
- `static func clear(_ moduleID: String, in folder: URL = folder)` (Core/Modules/ModuleLoadMark.swift:25)

### ModuleMoves (enum)

Declared: `Core/Modules/ModuleMoves.swift:3`

Used by 5 files: `Backend/Modules/ModuleEngine.swift` 1, `Backend/Modules/ModuleRegistry.swift` 14, `Core/Modules/DefaultModules.swift` 4, `Core/Modules/ModuleLoadMark.swift` 2, `Core/Modules/ModulePins.swift` 4

Uses: ModuleOrigin, ModuleStreamLinks

- `static let youtubeMusicDirect` (Core/Modules/ModuleMoves.swift:4)
- `static let webCatalog` (Core/Modules/ModuleMoves.swift:5)
- `static let lyrics` (Core/Modules/ModuleMoves.swift:6)
- `static let trackers` (Core/Modules/ModuleMoves.swift:7)
- `static let hiddenFromSearch: Set<String>` (Core/Modules/ModuleMoves.swift:17)
- `static func isSafeID(_ id: String) -> Bool` (Core/Modules/ModuleMoves.swift:19)
- `static let longestScript` (Core/Modules/ModuleMoves.swift:24)
- `static func downloadProblem(status: Int) -> String?` (Core/Modules/ModuleMoves.swift:26)
- `static func reloadProblem(saved: String, declared: String, loaded: [String]) -> String?` (Core/Modules/ModuleMoves.swift:30)
- `static func admit(_ text: String) -> URL?` (Core/Modules/ModuleMoves.swift:36)
- `static func current(_ url: String) -> String` (Core/Modules/ModuleMoves.swift:42)
- `static func blocked(url: String, moduleID: String) -> Bool` (Core/Modules/ModuleMoves.swift:46)

### ModuleOrigin (enum)

Declared: `Core/Modules/ModuleMoves.swift:52`

Used by 1 files: `Backend/Modules/ModuleEngine.swift` 24

Uses: ModuleMoves, ModuleStreamLinks

- `static func hex<Digest: Sequence>(_ digest: Digest) -> String where Digest.Element == UInt8` (Core/Modules/ModuleMoves.swift:53)
- `static func anyOrigin(moduleID: String) -> String` (Core/Modules/ModuleMoves.swift:57)
- `static func storage(moduleID: String, origin: String) -> String` (Core/Modules/ModuleMoves.swift:61)
- `static let storagePrefix` (Core/Modules/ModuleMoves.swift:65)
- `static func stored(_ key: String, in storage: String) -> String` (Core/Modules/ModuleMoves.swift:67)
- `static func everyStored(moduleID: String) -> String` (Core/Modules/ModuleMoves.swift:71)
- `static func sealPlainStorage(_ plain: [String: String], drop: (String) -> Void, seal: ((inout [String: String]) -> Void) -> Bool) -> Bool` (Core/Modules/ModuleMoves.swift:75)
- `static let settingPrefix` (Core/Modules/ModuleMoves.swift:86)
- `static func settings(moduleID: String, origin: String) -> String` (Core/Modules/ModuleMoves.swift:88)
- `static func everySetting(moduleID: String) -> String` (Core/Modules/ModuleMoves.swift:92)
- `static func setting(_ key: String, in settings: String) -> String` (Core/Modules/ModuleMoves.swift:96)
- `static let sealedPrefix` (Core/Modules/ModuleMoves.swift:103)
- `static func sealed(_ setting: String) -> String` (Core/Modules/ModuleMoves.swift:105)
- `static func moveSealed(_ store: inout [String: String], from old: String, to new: String)` (Core/Modules/ModuleMoves.swift:109)
- `static func sealPlainSettings(keys: [String], plain: (String) -> String?, drop: (String) -> Void, seal: ((inout [String: String]) -> Void) -> Bool)` (Core/Modules/ModuleMoves.swift:120)
- `static func legacySettings(saved: [String], installed: [(moduleID: String, origin: String, keys: [String])]) -> (copy: [String: String], drop: [String])` (Core/Modules/ModuleMoves.swift:129)

### ModulePins (enum)

Declared: `Core/Modules/ModulePins.swift:3`

Used by 2 files: `Backend/Modules/ModuleEngine.swift` 1, `Backend/Modules/ModuleRegistry.swift` 1

Uses: ModuleMoves

- `static let all: [Pin]` (Core/Modules/ModulePins.swift:11)
- `static func pin(for url: String) -> Pin?` (Core/Modules/ModulePins.swift:26)
- `static func problem(url: String, sha256: String) -> String?` (Core/Modules/ModulePins.swift:30)
- `static func media(for url: String) -> [String]` (Core/Modules/ModulePins.swift:35)

### ModulePins.Pin (struct)

Declared: `Core/Modules/ModulePins.swift:4`

Used by: no other file.

Uses: ModuleMoves

- `let url: String` (Core/Modules/ModulePins.swift:5)
- `let commit: String` (Core/Modules/ModulePins.swift:6)
- `let sha256: String` (Core/Modules/ModulePins.swift:7)
- `let media: [String]` (Core/Modules/ModulePins.swift:8)

### ModuleRank (enum)

Declared: `Core/Modules/ModuleRank.swift:3`

Used by 4 files: `Backend/Lyrics/LyricsService.swift` 1, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Modules/ModuleRoles.swift` 4, `Backend/Search/SearchProvider.swift` 1

- `static let preferredPlayback` (Core/Modules/ModuleRank.swift:4)
- `static func isYouTubeShaped(_ moduleID: String) -> Bool` (Core/Modules/ModuleRank.swift:6)
- `static func ordered(_ installed: [String], saved: [String], streaming: Bool) -> [String]` (Core/Modules/ModuleRank.swift:11)
- `static func listOrder(_ installed: [String], saved: [String], streaming: Set<String>) -> [String]` (Core/Modules/ModuleRank.swift:25)
- `static func roleOrder(_ list: [String], members: Set<String>) -> [String]` (Core/Modules/ModuleRank.swift:32)
- `static func legacyList(roleOrders: [[String]]) -> [String]` (Core/Modules/ModuleRank.swift:36)
- `static func moving(_ list: [String], from offsets: [Int], to destination: Int) -> [String]` (Core/Modules/ModuleRank.swift:45)

### ModuleReview (struct)

Declared: `Core/Modules/ModuleReview.swift:3`

Used by 3 files: `Backend/Modules/ModuleEngine.swift` 1, `Backend/Modules/ModuleRegistry.swift` 3, `Views/Settings/ModuleReviewSheet.swift` 2

Uses: ModuleHostConsent, ModuleHosts

- `static let gets` (Core/Modules/ModuleReview.swift:9)
- `static let longestLabel` (Core/Modules/ModuleReview.swift:11)
- `static func shownName(_ name: String) -> String` (Core/Modules/ModuleReview.swift:13)
- `static func shownAuthor(_ author: String?) -> String?` (Core/Modules/ModuleReview.swift:18)
- `let verified: Bool` (Core/Modules/ModuleReview.swift:34)
- `let lines: [String]` (Core/Modules/ModuleReview.swift:35)
- `let changes: [String]` (Core/Modules/ModuleReview.swift:36)
- `static func of(sourceURL: String, hosts: [String], previous: Previous?) -> ModuleReview` (Core/Modules/ModuleReview.swift:38)

### ModuleReview.Previous (struct)

Declared: `Core/Modules/ModuleReview.swift:4`

Used by 1 files: `Backend/Modules/ModuleRegistry.swift` 1

Uses: ModuleHostConsent, ModuleHosts

- `let url: String` (Core/Modules/ModuleReview.swift:5)
- `let hosts: [String]?` (Core/Modules/ModuleReview.swift:6)

### ModuleStreamLinks (struct)

Declared: `Core/Modules/ModuleMoves.swift:144`

Used by 1 files: `Backend/Modules/ModuleRegistry.swift` 1

Uses: ModuleMoves, ModuleOrigin

- `func link(moduleID: String, trackID: String, at now: Date) -> URL?` (Core/Modules/ModuleMoves.swift:153)
- `static func expiry(of url: URL) -> Date?` (Core/Modules/ModuleMoves.swift:159)
- `mutating func keep(_ url: URL, moduleID: String, trackID: String)` (Core/Modules/ModuleMoves.swift:166)
- `mutating func handOut(_ url: URL, moduleID: String, trackID: String)` (Core/Modules/ModuleMoves.swift:170)
- `mutating func retire(_ url: URL) -> Source?` (Core/Modules/ModuleMoves.swift:174)
- `mutating func forget(moduleID: String)` (Core/Modules/ModuleMoves.swift:179)
- `mutating func removeAll()` (Core/Modules/ModuleMoves.swift:184)

### ModuleStreamLinks.Source (struct)

Declared: `Core/Modules/ModuleMoves.swift:145`

Used by: not traced (another type has the same name).

Uses: ModuleMoves, ModuleOrigin

- `let moduleID: String` (Core/Modules/ModuleMoves.swift:146)
- `let trackID: String` (Core/Modules/ModuleMoves.swift:147)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### all (5 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:12`
- DefaultModules: `Core/Modules/DefaultModules.swift:14`
- ModulePins: `Core/Modules/ModulePins.swift:11`
- TourStep: `Views/Onboarding/Tour.swift:57`
- TrailStore: `Backend/History/TrailStore.swift:58`

### allows (3 types)

- Lantern: `Backend/Support/Lantern+Device.swift:49`
- ModuleHosts: `Core/Modules/ModuleHosts.swift:45`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:67`

### asks (2 types)

- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:123`
- PlaceLookup: `Core/History/PlaceLookup.swift:6`

### changes (5 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:211`, `Backend/SavedData/AppDataRegistry.swift:288`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:115`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`
- ModuleReview: `Core/Modules/ModuleReview.swift:36`

### clear (7 types)

- CleanBook: `Core/Clean/CleanRun.swift:84`
- CleanJobs: `Backend/Clean/CleanJobs.swift:59`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:25`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:106`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:82`
- SongLoudness: `Backend/Playback/SongLoudness.swift:67`
- TrailStore: `Backend/History/TrailStore.swift:74`

### commit (4 types)

- BuildStamp: `App/BuildStamp.swift:4`
- HistoryStore: `Backend/History/HistoryStore.swift:546`
- ModulePins.Pin: `Core/Modules/ModulePins.swift:6`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:20`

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

### expiry (2 types)

- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:159`
- SocialFriends: `Backend/Create/SocialFriends.swift:227`

### file (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:11`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### folder (9 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:5`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:6`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### forget (9 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:293`
- Lantern: `Backend/Support/Lantern+Device.swift:189`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:179`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### hex (3 types)

- ModuleOrigin: `Core/Modules/ModuleMoves.swift:53`
- PushRules: `Core/Support/PushRules.swift:6`
- Sequence: `Core/Shared/Hex.swift:4`

### hosts (3 types)

- ModuleInfo: `Backend/Modules/ModuleModels.swift:43`
- ModuleRedirects: `Backend/Modules/ModuleEngine.swift:815`
- ModuleReview.Previous: `Core/Modules/ModuleReview.swift:6`

### install (8 types)

- DefaultModules: `Core/Modules/DefaultModules.swift:37`
- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:10`
- HangStack: `App/BackroomApp.swift:405`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:126`
- MiniBarLoading: `Views/NowPlaying/PopupBar.swift:68`
- MiniBarMenu: `Views/NowPlaying/PlaybackMenuContent.swift:270`
- MiniBarSlide: `Views/NowPlaying/PopupBar.swift:86`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:238`

### keep (9 types)

- Covers: `Backend/Artwork/Covers.swift:184`, `Backend/Artwork/Covers.swift:192`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:167`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:161`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:166`
- QueueScrollAnchor: `Core/Playback/QueueScrollAnchor.swift:4`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### lines (9 types)

- ChatThreads: `Core/Models/ChatThreads.swift:62`
- HistorySongSection: `Views/History/HistorySongSection.swift:32`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:4`, `Backend/Lyrics/LyricFileRead.swift:18`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:6`
- Lyrics: `Core/Models/MusicModels.swift:172`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:183`
- ModuleReview: `Core/Modules/ModuleReview.swift:35`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:129`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:16`

### link (13 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:31`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:98`
- CommentsService: `Backend/Comments/CommentsService.swift:34`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:6`
- LegalDoc: `Views/Settings/LegalView.swift:18`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:153`
- Palette: `Views/Shared/Theme.swift:5`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:182`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:71`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongComments: `Views/NowPlaying/SongComments.swift:378`
- WikipediaText: `Core/Search/DescriptionSource.swift:7`

### listOrder (5 types)

- ListeningSession: `Core/History/ListeningSession.swift:36`
- ModuleRank: `Core/Modules/ModuleRank.swift:25`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:35`
- PlayerSnapshot: `Core/History/ListeningSession.swift:89`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:10`

### listed (3 types)

- ModuleHosts: `Core/Modules/ModuleHosts.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:54`
- RegistryPrune: `Core/Artwork/RegistryPrune.swift:9`

### lyrics (4 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:29`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:36`
- LyricsService: `Backend/Lyrics/LyricsService.swift:36`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:6`

### mark (7 types)

- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:41`, `Views/Album/AlbumDrawClock.swift:77`
- HistoryMapSpeedingCallout: `Views/History/HistoryMapPieces.swift:204`
- HistorySongSection: `Views/History/HistorySongSection.swift:35`
- LaunchProbe: `App/BackroomApp.swift:377`, `App/BackroomApp.swift:384`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:19`
- SpeedTick: `Views/History/HistoryMapPieces.swift:287`
- ToastPlacement: `Views/Shared/Toast.swift:164`, `Views/Shared/Toast.swift:168`

### media (2 types)

- ModulePins: `Core/Modules/ModulePins.swift:35`
- ModulePins.Pin: `Core/Modules/ModulePins.swift:8`

### moduleID (4 types)

- ModuleInfo: `Backend/Modules/ModuleModels.swift:35`
- ModuleRegistry.FailedModule: `Backend/Modules/ModuleRegistry.swift:35`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:6`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:146`

### moving (5 types)

- AlbumOrder: `Core/Library/AlbumOrder.swift:189`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:48`
- LibraryPinList: `Core/Library/LibraryPinList.swift:72`
- ModuleRank: `Core/Modules/ModuleRank.swift:45`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:19`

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

### offered (2 types)

- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:11`
- Lyrics: `Core/Models/MusicModels.swift:177`

### ordered (2 types)

- LibraryLists: `Core/Library/LibraryLists.swift:45`
- ModuleRank: `Core/Modules/ModuleRank.swift:11`

### pin (5 types)

- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:82`
- LibraryPins: `Views/Library/LibraryPins.swift:49`
- ModulePins: `Core/Modules/ModulePins.swift:26`
- PinManageMenuItems: `Views/Library/LibraryPins.swift:91`
- PinMenuItem: `Views/Library/LibraryPins.swift:111`

### plan (7 types)

- CleanMapJoin: `Core/Clean/CleanPlan.swift:37`
- CleanPlanner: `Core/Clean/CleanPlan.swift:47`
- CleanPrune: `Core/Clean/CleanPlan.swift:151`
- DefaultModules: `Core/Modules/DefaultModules.swift:43`
- DeluxeFold: `Core/Albums/DeluxeFold.swift:10`
- ScanDiff: `Core/Library/ScanDiff.swift:15`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:16`

### prefix (2 types)

- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:102`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:4`

### problem (4 types)

- CommentTimeRule: `Core/Comments/CommentWire.swift:56`
- ModulePins: `Core/Modules/ModulePins.swift:30`
- OverpassRoads: `Core/History/RoadLimits.swift:47`
- RoadPacks: `Backend/History/RoadPacks.swift:50`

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
- SoundCloudSession: `Backend/Import/WebSessionImport/SoundCloudSession.swift:58`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:70`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- TidalSession: `Backend/Import/WebSessionImport/TidalSession.swift:39`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:129`
- Work.Lane: `Backend/Work/Work.swift:56`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:187`

### refusal (2 types)

- DownloadPlan: `Core/Downloads/DownloadPlan.swift:25`
- ModuleHosts: `Core/Modules/ModuleHosts.swift:92`

### removeAll (6 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:92`
- LRUCache: `Core/Shared/LRUCache.swift:55`, `Core/Shared/LRUCache.swift:61`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:184`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:153`
- Shelf: `Backend/Store/Cache.swift:365`, `Backend/Store/Cache.swift:373`
- StoreDisk: `Backend/Store/StoreDisk.swift:60`

### retire (2 types)

- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:46`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:174`

### settings (4 types)

- ModuleEngine: `Backend/Modules/ModuleEngine.swift:794`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:42`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:88`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:23`

### sha256 (2 types)

- Hashing: `Core/Shared/Hashing.swift:9`
- ModulePins.Pin: `Core/Modules/ModulePins.swift:7`

### shownName (3 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:136`
- CommentRow: `Core/Comments/CommentWire.swift:110`
- ModuleReview: `Core/Modules/ModuleReview.swift:13`

### storage (2 types)

- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:49`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:61`

### trackID (7 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LockScreenSync.State: `Core/Playback/LockScreenSync.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:147`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`

### verified (3 types)

- Lantern: `Backend/Support/Lantern.swift:90`
- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:109`
- ModuleReview: `Core/Modules/ModuleReview.swift:34`

### write (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:230`, `Backend/SavedData/AppDataRegistry.swift:290`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:26`
- StoreDisk: `Backend/Store/StoreDisk.swift:33`
- Work.Lane: `Backend/Work/Work.swift:39`
