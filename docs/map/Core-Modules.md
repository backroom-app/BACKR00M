# Core-Modules

Folder `Backroom/Core/Modules`: 4 files, 12 types, 68 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-Modules (12), Backend-Lyrics (1), Backend-Search (1), Views-Settings (1).

## Files

- `Core/Modules/DefaultModules.swift`: DefaultModules, DefaultModules.Module, DefaultModules.Plan, DefaultModules.Record
- `Core/Modules/ModuleHosts.swift`: ModuleHostConsent, ModuleHosts, ModuleHosts.Listed
- `Core/Modules/ModuleMoves.swift`: ModuleMoves, ModuleOrigin, ModuleStreamLinks, ModuleStreamLinks.Source
- `Core/Modules/ModuleRank.swift`: ModuleRank

## Types

### DefaultModules (enum)

Declared: `Core/Modules/DefaultModules.swift:3`

Used by 2 files: `Backend/Modules/ModuleRegistry.swift` 3, `Core/Modules/ModuleHosts.swift` 1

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

Declared: `Core/Modules/ModuleHosts.swift:73`

Used by 2 files: `Backend/Modules/ModuleEngine.swift` 2, `Backend/Modules/ModuleRegistry.swift` 4

Uses: DefaultModules, ModuleHosts, ModuleHosts.Listed

- `static let prefix` (Core/Modules/ModuleHosts.swift:74)
- `static func key(for address: String) -> String` (Core/Modules/ModuleHosts.swift:76)
- `static func verified(_ address: String) -> Bool` (Core/Modules/ModuleHosts.swift:80)
- `static func asks(declared: [String], allowed: [String]?, verified: Bool, automatic: Bool) -> [String]` (Core/Modules/ModuleHosts.swift:84)
- `static func reachable(declared: [String], allowed: [String]?) -> [String]` (Core/Modules/ModuleHosts.swift:90)

### ModuleHosts (enum)

Declared: `Core/Modules/ModuleHosts.swift:3`

Used by 3 files: `Backend/Modules/ModuleEngine.swift` 6, `Backend/Modules/ModuleRegistry.swift` 2, `Views/Settings/ModulesView.swift` 1

Uses: DefaultModules, ModuleHostConsent

- `static let missingList` (Core/Modules/ModuleHosts.swift:10)
- `static func listed(_ raw: Any?) -> Listed` (Core/Modules/ModuleHosts.swift:12)
- `static func loadProblem(_ listed: Listed) -> String?` (Core/Modules/ModuleHosts.swift:23)
- `static func name(_ text: String) -> String?` (Core/Modules/ModuleHosts.swift:31)
- `static func allows(_ url: URL, hosts: [String]) -> Bool` (Core/Modules/ModuleHosts.swift:45)
- `static func allowsRedirect(from: URL, to: URL, hosts: [String]) -> Bool` (Core/Modules/ModuleHosts.swift:55)
- `static func talksTo(_ hosts: [String]) -> String` (Core/Modules/ModuleHosts.swift:60)
- `static func refusal(_ url: URL) -> String` (Core/Modules/ModuleHosts.swift:64)

### ModuleHosts.Listed (enum)

Declared: `Core/Modules/ModuleHosts.swift:4`

Used by: no other file.

Uses: DefaultModules, ModuleHostConsent

Cases: hosts, missing, notAServer

### ModuleMoves (enum)

Declared: `Core/Modules/ModuleMoves.swift:3`

Used by 3 files: `Backend/Modules/ModuleEngine.swift` 1, `Backend/Modules/ModuleRegistry.swift` 13, `Core/Modules/DefaultModules.swift` 4

Uses: ModuleOrigin, ModuleStreamLinks

- `static let youtubeMusicDirect` (Core/Modules/ModuleMoves.swift:4)
- `static let webCatalog` (Core/Modules/ModuleMoves.swift:5)
- `static let lyrics` (Core/Modules/ModuleMoves.swift:6)
- `static let trackers` (Core/Modules/ModuleMoves.swift:7)
- `static let hiddenFromSearch: Set<String>` (Core/Modules/ModuleMoves.swift:17)
- `static func isSafeID(_ id: String) -> Bool` (Core/Modules/ModuleMoves.swift:19)
- `static func downloadProblem(status: Int) -> String?` (Core/Modules/ModuleMoves.swift:24)
- `static func reloadProblem(saved: String, declared: String, loaded: [String]) -> String?` (Core/Modules/ModuleMoves.swift:28)
- `static func admit(_ text: String) -> URL?` (Core/Modules/ModuleMoves.swift:34)
- `static func current(_ url: String) -> String` (Core/Modules/ModuleMoves.swift:40)
- `static func blocked(url: String, moduleID: String) -> Bool` (Core/Modules/ModuleMoves.swift:44)

### ModuleOrigin (enum)

Declared: `Core/Modules/ModuleMoves.swift:50`

Used by 1 files: `Backend/Modules/ModuleEngine.swift` 24

Uses: ModuleMoves, ModuleStreamLinks

- `static func hex<Digest: Sequence>(_ digest: Digest) -> String where Digest.Element == UInt8` (Core/Modules/ModuleMoves.swift:51)
- `static func anyOrigin(moduleID: String) -> String` (Core/Modules/ModuleMoves.swift:55)
- `static func storage(moduleID: String, origin: String) -> String` (Core/Modules/ModuleMoves.swift:59)
- `static let storagePrefix` (Core/Modules/ModuleMoves.swift:63)
- `static func stored(_ key: String, in storage: String) -> String` (Core/Modules/ModuleMoves.swift:65)
- `static func everyStored(moduleID: String) -> String` (Core/Modules/ModuleMoves.swift:69)
- `static func sealPlainStorage(_ plain: [String: String], drop: (String) -> Void, seal: ((inout [String: String]) -> Void) -> Bool) -> Bool` (Core/Modules/ModuleMoves.swift:73)
- `static let settingPrefix` (Core/Modules/ModuleMoves.swift:84)
- `static func settings(moduleID: String, origin: String) -> String` (Core/Modules/ModuleMoves.swift:86)
- `static func everySetting(moduleID: String) -> String` (Core/Modules/ModuleMoves.swift:90)
- `static func setting(_ key: String, in settings: String) -> String` (Core/Modules/ModuleMoves.swift:94)
- `static let sealedPrefix` (Core/Modules/ModuleMoves.swift:101)
- `static func sealed(_ setting: String) -> String` (Core/Modules/ModuleMoves.swift:103)
- `static func moveSealed(_ store: inout [String: String], from old: String, to new: String)` (Core/Modules/ModuleMoves.swift:107)
- `static func sealPlainSettings(keys: [String], plain: (String) -> String?, drop: (String) -> Void, seal: ((inout [String: String]) -> Void) -> Bool)` (Core/Modules/ModuleMoves.swift:118)
- `static func legacySettings(saved: [String], installed: [(moduleID: String, origin: String, keys: [String])]) -> (copy: [String: String], drop: [String])` (Core/Modules/ModuleMoves.swift:127)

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

### ModuleStreamLinks (struct)

Declared: `Core/Modules/ModuleMoves.swift:142`

Used by 1 files: `Backend/Modules/ModuleRegistry.swift` 1

Uses: ModuleMoves, ModuleOrigin

- `func link(moduleID: String, trackID: String, at now: Date) -> URL?` (Core/Modules/ModuleMoves.swift:151)
- `static func expiry(of url: URL) -> Date?` (Core/Modules/ModuleMoves.swift:157)
- `mutating func keep(_ url: URL, moduleID: String, trackID: String)` (Core/Modules/ModuleMoves.swift:164)
- `mutating func handOut(_ url: URL, moduleID: String, trackID: String)` (Core/Modules/ModuleMoves.swift:168)
- `mutating func retire(_ url: URL) -> Source?` (Core/Modules/ModuleMoves.swift:172)
- `mutating func forget(moduleID: String)` (Core/Modules/ModuleMoves.swift:177)
- `mutating func removeAll()` (Core/Modules/ModuleMoves.swift:182)

### ModuleStreamLinks.Source (struct)

Declared: `Core/Modules/ModuleMoves.swift:143`

Used by: not traced (another type has the same name).

Uses: ModuleMoves, ModuleOrigin

- `let moduleID: String` (Core/Modules/ModuleMoves.swift:144)
- `let trackID: String` (Core/Modules/ModuleMoves.swift:145)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### all (4 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:12`
- DefaultModules: `Core/Modules/DefaultModules.swift:14`
- TourStep: `Views/Onboarding/Tour.swift:57`
- TrailStore: `Backend/History/TrailStore.swift:35`

### allows (3 types)

- Lantern: `Backend/Support/Lantern+Device.swift:49`
- ModuleHosts: `Core/Modules/ModuleHosts.swift:45`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:67`

### asks (2 types)

- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:84`
- PlaceLookup: `Core/History/PlaceLookup.swift:6`

### current (18 types)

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
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### expiry (2 types)

- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:157`
- SocialFriends: `Backend/Create/SocialFriends.swift:227`

### forget (9 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- Lantern: `Backend/Support/Lantern+Device.swift:189`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:177`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### hex (3 types)

- ModuleOrigin: `Core/Modules/ModuleMoves.swift:51`
- PushRules: `Core/Support/PushRules.swift:6`
- Sequence: `Core/Shared/Hex.swift:4`

### install (6 types)

- DefaultModules: `Core/Modules/DefaultModules.swift:37`
- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:10`
- HangStack: `App/BackroomApp.swift:405`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:126`
- MiniBarLoading: `Views/NowPlaying/PopupBar.swift:68`
- MiniBarMenu: `Views/NowPlaying/PlaybackMenuContent.swift:270`

### keep (8 types)

- Covers: `Backend/Artwork/Covers.swift:184`, `Backend/Artwork/Covers.swift:192`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:167`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:161`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:164`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### link (11 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:31`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:98`
- CommentsService: `Backend/Comments/CommentsService.swift:34`
- LegalDoc: `Views/Settings/LegalView.swift:18`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:151`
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

### moduleID (4 types)

- ModuleInfo: `Backend/Modules/ModuleModels.swift:35`
- ModuleRegistry.FailedModule: `Backend/Modules/ModuleRegistry.swift:40`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:6`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:144`

### moving (5 types)

- AlbumOrder: `Core/Library/AlbumOrder.swift:189`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:48`
- LibraryPinList: `Core/Library/LibraryPinList.swift:72`
- ModuleRank: `Core/Modules/ModuleRank.swift:45`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:19`

### offered (2 types)

- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:11`
- Lyrics: `Core/Models/MusicModels.swift:177`

### ordered (2 types)

- LibraryLists: `Core/Library/LibraryLists.swift:45`
- ModuleRank: `Core/Modules/ModuleRank.swift:11`

### plan (6 types)

- CleanMapJoin: `Core/Clean/CleanPlan.swift:37`
- CleanPlanner: `Core/Clean/CleanPlan.swift:47`
- CleanPrune: `Core/Clean/CleanPlan.swift:151`
- DefaultModules: `Core/Modules/DefaultModules.swift:43`
- ScanDiff: `Core/Library/ScanDiff.swift:15`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:16`

### prefix (2 types)

- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:74`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:4`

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

### refusal (2 types)

- DownloadPlan: `Core/Downloads/DownloadPlan.swift:25`
- ModuleHosts: `Core/Modules/ModuleHosts.swift:64`

### removeAll (6 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:92`
- LRUCache: `Core/Shared/LRUCache.swift:55`, `Core/Shared/LRUCache.swift:61`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:182`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:153`
- Shelf: `Backend/Store/Cache.swift:365`, `Backend/Store/Cache.swift:373`
- StoreDisk: `Backend/Store/StoreDisk.swift:60`

### retire (2 types)

- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:46`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:172`

### settings (4 types)

- ModuleEngine: `Backend/Modules/ModuleEngine.swift:781`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:42`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:86`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:23`

### storage (2 types)

- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:49`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:59`

### trackID (6 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:145`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`

### verified (3 types)

- Lantern: `Backend/Support/Lantern.swift:90`
- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:80`
- ModuleRegistry.HostAsk: `Backend/Modules/ModuleRegistry.swift:19`

### write (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:230`, `Backend/SavedData/AppDataRegistry.swift:290`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:26`
- StoreDisk: `Backend/Store/StoreDisk.swift:33`
- Work.Lane: `Backend/Work/Work.swift:39`
