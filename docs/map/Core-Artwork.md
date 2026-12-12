# Core-Artwork

Folder `Backroom/Core/Artwork`: 5 files, 15 types, 102 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1).

Its types are used from: Backend-Artwork (16), Backend-Playback (5), Views-Shared (5), Backend-Search (3), Views-Library (3), Views-Album (2), Views-MCUIHost (2), Backend-Library (1), Backend-State (1), Backend-Store (1), Views-Artist (1), Views-Settings (1).

## Files

- `Core/Artwork/ArtworkLimits.swift`: ArtworkLimits, ArtworkLimits (extension), ArtworkLimits.Intake, ArtworkLimits.MotionLeft, ArtworkLimits.MotionReads, ArtworkLimits.MotionShown, ArtworkLimits.Outcome
- `Core/Artwork/FolderTrim.swift`: FolderTrim, FolderTrim.Entry
- `Core/Artwork/PictureAddress.swift`: PictureAddress
- `Core/Artwork/RegistryPrune.swift`: RegistryPrune
- `Core/Artwork/SongCover.swift`: CoverMisses, SongCover, SongCover.Art, SongCover.Facts, SongCover.Shown

## Types

### ArtworkLimits (enum)

Declared: `Core/Artwork/ArtworkLimits.swift:3`; extended: `Core/Artwork/ArtworkLimits.swift:244`

Used by 11 files: `Backend/Artwork/AnimatedArtworkService.swift` 32, `Backend/Artwork/ArtworkDownload.swift` 6, `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 3, `Backend/Library/DatabaseStore.swift` 2, `Backend/Search/ArtistPhotos.swift` 2, `Backend/Search/SearchProvider.swift` 1, `Backend/Store/ImageStore.swift` 10, `Views/Album/AlbumEditPanel.swift` 1, `Views/Shared/ArtworkView.swift` 2

- `static let stillBytes` (Core/Artwork/ArtworkLimits.swift:4)
- `static let motionBytes` (Core/Artwork/ArtworkLimits.swift:5)
- `static let playlistBytes` (Core/Artwork/ArtworkLimits.swift:6)
- `static let mostPixels` (Core/Artwork/ArtworkLimits.swift:7)
- `static let longestSide` (Core/Artwork/ArtworkLimits.swift:8)
- `static let lockScreenPixels` (Core/Artwork/ArtworkLimits.swift:9)
- `static let coverFetchesAtOnce` (Core/Artwork/ArtworkLimits.swift:10)
- `static let coverTimeout: TimeInterval` (Core/Artwork/ArtworkLimits.swift:11)
- `static let motionVariantSide` (Core/Artwork/ArtworkLimits.swift:12)
- `static func canDecode(width: Int?, height: Int?) -> Bool` (Core/Artwork/ArtworkLimits.swift:14)
- `static func isMotionVideo(width: Double, height: Double) -> Bool` (Core/Artwork/ArtworkLimits.swift:20)
- `static func isMotionAddress(_ url: URL?) -> Bool` (Core/Artwork/ArtworkLimits.swift:26)
- `static let motionPieces` (Core/Artwork/ArtworkLimits.swift:30)
- `static let motionSeconds: Double` (Core/Artwork/ArtworkLimits.swift:31)
- `static let motionCacheBytes` (Core/Artwork/ArtworkLimits.swift:32)
- `static let motionMissSeconds: TimeInterval` (Core/Artwork/ArtworkLimits.swift:33)
- `static let motionRefusalSeconds: TimeInterval` (Core/Artwork/ArtworkLimits.swift:34)
- `static let motionCallSeconds: TimeInterval` (Core/Artwork/ArtworkLimits.swift:35)
- `static let motionSaveSeconds: TimeInterval` (Core/Artwork/ArtworkLimits.swift:36)
- `static func motionMissKeys(albumID: String?, album: String?, artist: String, type: String) -> [String]` (Core/Artwork/ArtworkLimits.swift:38)
- `static func motionAlbumKey(album: String?, artist: String, type: String) -> String?` (Core/Artwork/ArtworkLimits.swift:43)
- `static func isMotionLength(seconds: Double) -> Bool` (Core/Artwork/ArtworkLimits.swift:72)
- `static func isKnownLength(seconds: Double) -> Bool` (Core/Artwork/ArtworkLimits.swift:76)
- `static func motionLeft(forgetting moduleID: String, servedMotion: Bool?, owners: [String: String], albums: [String: String], othersServeMotion: Bool) -> MotionLeft` (Core/Artwork/ArtworkLimits.swift:118)
- `static func lockScreenSide(width: Int?, height: Int?) -> Int` (Core/Artwork/ArtworkLimits.swift:142)
- `static func isLockScreenCover(width: Int?, height: Int?) -> Bool` (Core/Artwork/ArtworkLimits.swift:148)
- `static func isGoodAnswer(status: Int?) -> Bool` (Core/Artwork/ArtworkLimits.swift:153)
- `static func fits(expected: Int64, limit: Int) -> Bool` (Core/Artwork/ArtworkLimits.swift:158)
- `static func isWebAddress(_ url: URL?) -> Bool` (Core/Artwork/ArtworkLimits.swift:162)
- `static func playlistAddress(_ line: some StringProtocol, relativeTo playlist: URL) -> URL?` (Core/Artwork/ArtworkLimits.swift:168)
- `static func isServerError(status: Int?) -> Bool` (Core/Artwork/ArtworkLimits.swift:238)
- `static let decodeBuckets` (Core/Artwork/ArtworkLimits.swift:245)
- `static func decodeBucket(_ pixels: Int) -> Int` (Core/Artwork/ArtworkLimits.swift:247)
- `static let largestReuse` (Core/Artwork/ArtworkLimits.swift:251)
- `static func isReusable(_ size: Int, for pixels: Int) -> Bool` (Core/Artwork/ArtworkLimits.swift:253)
- `static func reusableSize(_ cached: some Sequence<Int>, for pixels: Int) -> Int?` (Core/Artwork/ArtworkLimits.swift:257)
- `static let pickedCoverSide` (Core/Artwork/ArtworkLimits.swift:261)
- `static func pickedCoverSize(width: Int?, height: Int?) -> (width: Int, height: Int)?` (Core/Artwork/ArtworkLimits.swift:263)
- `static func keepsPickedCover(width: Int?, height: Int?, bytes: Int) -> Bool` (Core/Artwork/ArtworkLimits.swift:270)

### ArtworkLimits.Intake (struct)

Declared: `Core/Artwork/ArtworkLimits.swift:175`

Used by 1 files: `Backend/Artwork/ArtworkDownload.swift` 3

Uses: ArtworkLimits.MotionLeft, ArtworkLimits.MotionReads, ArtworkLimits.MotionShown

- `let limit: Int` (Core/Artwork/ArtworkLimits.swift:176)
- `let onlyTooBigRefused: Bool` (Core/Artwork/ArtworkLimits.swift:177)
- `init(limit: Int, onlyTooBigRefused: Bool = false)` (Core/Artwork/ArtworkLimits.swift:183)
- `mutating func start(status: Int?, expected: Int64) -> Bool` (Core/Artwork/ArtworkLimits.swift:188)
- `mutating func add(_ chunk: Data) -> Bool` (Core/Artwork/ArtworkLimits.swift:200)
- `mutating func finish(failed: Bool, cancelled: Bool = false, timedOut: Bool = false) -> Outcome` (Core/Artwork/ArtworkLimits.swift:211)

### ArtworkLimits.MotionLeft (struct)

Declared: `Core/Artwork/ArtworkLimits.swift:102`

Used by 1 files: `Backend/Artwork/AnimatedArtworkService.swift` 1

Uses: ArtworkLimits.Intake, ArtworkLimits.MotionReads, ArtworkLimits.MotionShown

- `let everything: Bool` (Core/Artwork/ArtworkLimits.swift:103)
- `let names: Set<String>` (Core/Artwork/ArtworkLimits.swift:104)
- `let keptForOthers: Set<String>?` (Core/Artwork/ArtworkLimits.swift:105)
- `let owners: [String: String]` (Core/Artwork/ArtworkLimits.swift:106)
- `let albums: [String: String]` (Core/Artwork/ArtworkLimits.swift:107)
- `func removes(_ name: String) -> Bool` (Core/Artwork/ArtworkLimits.swift:109)
- `var changes: Bool` (Core/Artwork/ArtworkLimits.swift:115)

### ArtworkLimits.MotionReads (struct)

Declared: `Core/Artwork/ArtworkLimits.swift:80`

Used by 1 files: `Backend/Artwork/AnimatedArtworkService.swift` 2

Uses: ArtworkLimits.Intake, ArtworkLimits.MotionLeft, ArtworkLimits.MotionShown

- `let wifiOnly: Bool` (Core/Artwork/ArtworkLimits.swift:81)
- `private(set) var left` (Core/Artwork/ArtworkLimits.swift:82)
- `init(wifiOnly: Bool = false)` (Core/Artwork/ArtworkLimits.swift:84)
- `func limit(playlist: Bool) -> Int` (Core/Artwork/ArtworkLimits.swift:88)
- `mutating func took(_ count: Int) -> Bool` (Core/Artwork/ArtworkLimits.swift:92)

### ArtworkLimits.MotionShown (struct)

Declared: `Core/Artwork/ArtworkLimits.swift:48`

Used by 1 files: `Backend/Artwork/AnimatedArtworkService.swift` 2

Uses: ArtworkLimits.Intake, ArtworkLimits.MotionLeft, ArtworkLimits.MotionReads

- `let albumID: String` (Core/Artwork/ArtworkLimits.swift:49)
- `init(albumID: String)` (Core/Artwork/ArtworkLimits.swift:52)
- `func shows(album: String?, address: String?, storeID: String?, knownAlbumID: String? = nil) -> Bool` (Core/Artwork/ArtworkLimits.swift:56)
- `mutating func add(album: String?, address: String?, storeID: String?)` (Core/Artwork/ArtworkLimits.swift:62)

### ArtworkLimits.Outcome (enum)

Declared: `Core/Artwork/ArtworkLimits.swift:225`

Used by: not traced (another type has the same name).

Uses: ArtworkLimits.Intake, ArtworkLimits.MotionLeft, ArtworkLimits.MotionReads, ArtworkLimits.MotionShown

Cases: data, refused, failed

- `var data: Data?` (Core/Artwork/ArtworkLimits.swift:230)
- `var isWorthRetrying: Bool` (Core/Artwork/ArtworkLimits.swift:235)

### CoverMisses (struct)

Declared: `Core/Artwork/SongCover.swift:122`

Used by 2 files: `Backend/Playback/NowPlayingArtwork.swift` 1, `Backend/Search/AlbumFactsStore.swift` 2

Uses: MediaItem, PictureAddress, SongCover, SongCover.Art, SongCover.Facts, SongCover.Shown

- `static let firstWait: TimeInterval` (Core/Artwork/SongCover.swift:123)
- `static let longestWait: TimeInterval` (Core/Artwork/SongCover.swift:124)
- `init()` (Core/Artwork/SongCover.swift:128)
- `func mayTry(_ key: String, now: Date) -> Bool` (Core/Artwork/SongCover.swift:130)
- `mutating func missed(_ key: String, now: Date)` (Core/Artwork/SongCover.swift:135)
- `mutating func found(_ key: String)` (Core/Artwork/SongCover.swift:140)
- `static func wait(after count: Int) -> TimeInterval` (Core/Artwork/SongCover.swift:144)

### FolderTrim (enum)

Declared: `Core/Artwork/FolderTrim.swift:3`

Used by 2 files: `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 1

- `static func evictions(_ entries: [Entry], limit: Int, keeping: (URL) -> Bool = { _ in false }) -> [URL]` (Core/Artwork/FolderTrim.swift:10)
- `static func room(for size: Int, in entries: [Entry], limit: Int, keeping: (URL) -> Bool = { _ in false }) -> [URL]?` (Core/Artwork/FolderTrim.swift:21)
- `static func trim(_ folder: URL, limit: Int, keeping: (URL) -> Bool = { _ in false })` (Core/Artwork/FolderTrim.swift:28)
- `static func makeRoom(for size: Int, in folder: URL, limit: Int, keeping: (URL) -> Bool = { _ in false }) -> Bool` (Core/Artwork/FolderTrim.swift:34)

### FolderTrim.Entry (struct)

Declared: `Core/Artwork/FolderTrim.swift:4`

Used by: not traced (another type has the same name).

- `let url: URL` (Core/Artwork/FolderTrim.swift:5)
- `let size: Int` (Core/Artwork/FolderTrim.swift:6)
- `let date: Date` (Core/Artwork/FolderTrim.swift:7)

### PictureAddress (enum)

Declared: `Core/Artwork/PictureAddress.swift:3`

Used by 2 files: `Backend/Artwork/ArtworkCache.swift` 5, `Core/Artwork/SongCover.swift` 3

- `static func same(_ url: URL) -> URL` (Core/Artwork/PictureAddress.swift:4)
- `static func side(_ url: URL) -> Int?` (Core/Artwork/PictureAddress.swift:9)
- `static func pixels(_ wanted: Int, for url: URL) -> Int` (Core/Artwork/PictureAddress.swift:13)

### RegistryPrune (enum)

Declared: `Core/Artwork/RegistryPrune.swift:3`

Used by 1 files: `Backend/Artwork/ArtworkStore.swift` 2

- `static func keepingLive<Value>(_ registry: [String: Value], liveKeys: Set<String>) -> [String: Value]` (Core/Artwork/RegistryPrune.swift:4)
- `static func listed(_ keys: some Sequence<String>, withRows: Set<String>) -> [String]` (Core/Artwork/RegistryPrune.swift:9)

### SongCover (enum)

Declared: `Core/Artwork/SongCover.swift:3`

Used by 11 files: `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 1, `Backend/Playback/NowPlayingArtwork.swift` 1, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 3, `Views/Album/OnlineAlbumView.swift` 1, `Views/Artist/LocalArtistSections.swift` 1, `Views/Library/FavoritesView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PlaylistsView.swift` 1, `Views/MCUIHost/BackroomController.swift` 1, `Views/Shared/ArtworkView.swift` 1

Uses: CoverMisses, MediaItem, PictureAddress

- `static func pick(_ facts: Facts, exists: (URL) -> Bool) -> Shown` (Core/Artwork/SongCover.swift:47)
- `static func known(_ url: URL?, audioGone: Bool) -> Shown` (Core/Artwork/SongCover.swift:65)
- `static func rebased(_ url: URL?, folder: URL, exists: (URL) -> Bool) -> URL?` (Core/Artwork/SongCover.swift:72)
- `static func latest(_ held: MediaItem, in library: (String) -> MediaItem?) -> MediaItem` (Core/Artwork/SongCover.swift:82)
- `static func isCurrent(_ answer: URL, for shown: Shown) -> Bool` (Core/Artwork/SongCover.swift:87)
- `static func listCover(_ songs: [MediaItem]) -> URL?` (Core/Artwork/SongCover.swift:92)
- `static func tag(_ cover: URL?) -> String` (Core/Artwork/SongCover.swift:96)

### SongCover.Art (enum)

Declared: `Core/Artwork/SongCover.swift:4`

Used by 4 files: `Backend/Artwork/LockScreenSlot.swift` 7, `Views/Settings/SettingRow.swift` 3, `Views/Shared/ArtworkView.swift` 2, `Views/Shared/StatsLook.swift` 3

Uses: CoverMisses, MediaItem, PictureAddress, SongCover.Facts, SongCover.Shown

Cases: file, remote, none

### SongCover.Facts (struct)

Declared: `Core/Artwork/SongCover.swift:39`

Used by: no other file.

Uses: CoverMisses, MediaItem, PictureAddress, SongCover.Art, SongCover.Shown

- `var own: URL?` (Core/Artwork/SongCover.swift:40)
- `var chosen: URL?` (Core/Artwork/SongCover.swift:41)
- `var savedApple: URL?` (Core/Artwork/SongCover.swift:42)
- `var artworkFolder: URL` (Core/Artwork/SongCover.swift:43)
- `var audioGone: Bool` (Core/Artwork/SongCover.swift:44)

### SongCover.Shown (struct)

Declared: `Core/Artwork/SongCover.swift:10`

Used by 5 files: `Backend/Playback/NowPlayingArtwork.swift` 1, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1, `Backend/State/LibraryState.swift` 4, `Views/MCUIHost/BackroomController.swift` 1, `Views/Shared/ArtworkView.swift` 1

Uses: CoverMisses, MediaItem, PictureAddress, SongCover.Art, SongCover.Facts

- `var art: Art` (Core/Artwork/SongCover.swift:11)
- `var dimmed: Bool` (Core/Artwork/SongCover.swift:12)
- `static let none` (Core/Artwork/SongCover.swift:14)
- `static func file(_ url: URL, waiting: Bool) -> Shown` (Core/Artwork/SongCover.swift:15)
- `static func remote(_ url: URL) -> Shown` (Core/Artwork/SongCover.swift:16)
- `var url: URL?` (Core/Artwork/SongCover.swift:18)
- `var picture: URL?` (Core/Artwork/SongCover.swift:25)
- `var isWaiting: Bool` (Core/Artwork/SongCover.swift:33)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (6 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:200`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- CacheBook: `Backend/Support/WorkActivity.swift:228`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:65`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:49`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:72`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albums (12 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:130`
- LibraryState: `Backend/State/LibraryState.swift:248`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- SearchService: `Backend/Search/SearchService.swift:24`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:380`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:84`
- StatsDay: `Views/Stats/StatsGraph.swift:15`

### art (4 types)

- GridTile: `Views/Shared/StatsLook.swift:159`
- PictureCard: `Views/Shared/ArtworkView.swift:71`
- SettingsArtRow: `Views/Settings/SettingRow.swift:56`
- SongCover.Shown: `Core/Artwork/SongCover.swift:11`

### artworkFolder (2 types)

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:4`
- SongCover.Facts: `Core/Artwork/SongCover.swift:43`

### audioGone (2 types)

- LibraryState: `Backend/State/LibraryStateShown.swift:27`
- SongCover.Facts: `Core/Artwork/SongCover.swift:44`

### canDecode (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:14`
- ImageStore: `Backend/Store/ImageStore.swift:329`

### changes (4 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:210`, `Backend/Store/AppDataRegistry.swift:287`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:115`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`

### chosen (2 types)

- SocialSongFind: `Core/Create/SocialSongFind.swift:63`
- SongCover.Facts: `Core/Artwork/SongCover.swift:41`

### data (4 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:10`
- ArtworkLimits.Outcome: `Core/Artwork/ArtworkLimits.swift:230`
- FileDefaults: `Backend/Settings/FileDefaults.swift:67`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:7`

### date (2 types)

- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:7`
- SocialFriends: `Backend/Create/SocialFriends.swift:98`

### dimmed (3 types)

- ArtworkView: `Views/Shared/ArtworkView.swift:157`
- SongCover.Shown: `Core/Artwork/SongCover.swift:12`
- VersionRow: `Views/History/PlaylistHistoryView.swift:143`

### file (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### finish (9 types)

- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:211`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:126`

### found (7 types)

- CleanText: `Core/Clean/CleanRun.swift:166`
- CoverMisses: `Core/Artwork/SongCover.swift:140`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:10`
- StartPlayback: `Backend/Playback/StartPlayback.swift:26`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### isCurrent (2 types)

- SongCover: `Core/Artwork/SongCover.swift:87`
- Work.Lane: `Backend/Work/Work.swift:35`

### known (3 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:6`
- SameRecording: `Backend/Albums/AlbumVersions.swift:115`
- SongCover: `Core/Artwork/SongCover.swift:65`

### latest (4 types)

- ArtistCatalogView.VersionGroup: `Views/Trackers/ArtistCatalogView.swift:382`
- NewestAnswer: `Core/Work/Newest.swift:12`
- NewestAnswerByKey: `Core/Work/Newest.swift:37`
- SongCover: `Core/Artwork/SongCover.swift:82`

### left (3 types)

- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:82`
- StereoAudio: `Backend/Clean/CleanAudio.swift:7`
- WheelCart: `Views/Album/AlbumActionRow.swift:205`

### limit (8 types)

- Activity: `Backend/Support/WorkActivity.swift:65`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:176`
- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:88`
- FreezeLog: `Debug/FreezeLog.swift:8`
- LibraryPinList: `Core/Library/LibraryPinList.swift:36`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:23`, `Core/Library/PlayHistoryList.swift:30`
- RecentSearches: `Backend/Search/RecentSearches.swift:7`
- ScreenSettle: `Core/Support/NamedScreen.swift:130`

### missed (2 types)

- CoverMisses: `Core/Artwork/SongCover.swift:135`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:12`

### names (6 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- SavedFolder: `Backend/Store/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### none (3 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:24`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:9`
- SongCover.Shown: `Core/Artwork/SongCover.swift:14`

### own (2 types)

- SheetFit.Fitter: `Core/Shared/SheetFit.swift:72`
- SongCover.Facts: `Core/Artwork/SongCover.swift:40`

### pick (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:140`
- RecordingPick: `Core/Search/CatalogIdentity.swift:334`
- SocialSongFind: `Core/Create/SocialSongFind.swift:59`
- SongCover: `Core/Artwork/SongCover.swift:47`
- TrackerArtistMatch: `Backend/Tracker/TrackerArtistMatch.swift:7`

### picture (5 types)

- FLACTags: `Core/AudioFiles/FLACTags.swift:47`
- PickListPopover: `Views/Shared/ArrowPopover.swift:46`
- PictureNest: `Core/Shared/Picture.swift:13`
- SongCover.Shown: `Core/Artwork/SongCover.swift:25`
- View: `Views/Shared/ArtworkView.swift:134`, `Views/Shared/ArtworkView.swift:138`

### pixels (3 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:12`
- ImageKey: `Backend/Store/ImageStore.swift:40`
- PictureAddress: `Core/Artwork/PictureAddress.swift:13`

### rebased (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:80`
- SongCover: `Core/Artwork/SongCover.swift:72`
- SongKey: `Core/Library/SongKey.swift:41`

### room (3 types)

- BottomStack.ScrollRoom: `Core/Shared/BottomStack.swift:107`
- FolderTrim: `Core/Artwork/FolderTrim.swift:21`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:73`

### same (2 types)

- PictureAddress: `Core/Artwork/PictureAddress.swift:4`
- SearchLead: `Core/Search/SearchLead.swift:13`

### shows (4 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- LoadingSong: `Core/Playback/PlaybackRules.swift:111`
- SongLoading: `Backend/Playback/StartPlayback.swift:74`

### size (22 types)

- ArtistMotionHeader: `Views/Artist/OnlineArtistView.swift:1147`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:154`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:36`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:371`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:6`
- IconBox: `Views/Shared/IconBox.swift:14`
- InitialLetter: `Core/Shared/InitialLetter.swift:9`
- ItemDelta: `Core/History/HistoryModels.swift:21`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:14`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:8`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:14`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:262`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:80`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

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

### tag (2 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:30`
- SongCover: `Core/Artwork/SongCover.swift:96`

### trim (2 types)

- FolderTrim: `Core/Artwork/FolderTrim.swift:28`
- SilenceTrimmer: `Backend/AudioFiles/SilenceTrimmer.swift:188`

### wait (2 types)

- CoverMisses: `Core/Artwork/SongCover.swift:144`
- Work.Latch: `Backend/Work/Work.swift:21`
