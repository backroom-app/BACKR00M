# Core-Artwork

Folder `Backroom/Core/Artwork`: 7 files, 15 types, 97 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1), Core-Shared (1).

Its types are used from: Backend-Artwork (23), Views-Shared (2), App (1), Backend-Playback (1), Backend-State (1), Views-History (1), Views-Library (1), Views-MCUIHost (1), Views-NowPlaying (1), Views-Social (1).

## Files

- `Core/Artwork/ArtworkLimits.swift`: ArtworkLimits, ArtworkLimits (extension), ArtworkLimits.MotionLeft, ArtworkLimits.MotionReads, ArtworkLimits.MotionShown
- `Core/Artwork/DiscCover.swift`: DiscCover, DiscCover.Track
- `Core/Artwork/FolderTrim.swift`: FolderTrim, FolderTrim.Entry
- `Core/Artwork/PictureAddress.swift`: PictureAddress
- `Core/Artwork/RegistryPrune.swift`: RegistryPrune
- `Core/Artwork/SizePick.swift`: SizePick
- `Core/Artwork/SongCover.swift`: SongCover, SongCover.Art, SongCover.Facts, SongCover.Shown

## Types

### ArtworkLimits (enum)

Declared: `Core/Artwork/ArtworkLimits.swift:3`; extended: `Core/Artwork/ArtworkLimits.swift:176`

Used by 7 files: `Backend/Artwork/AnimatedArtworkService.swift` 33, `Backend/Artwork/ArtworkDownload.swift` 2, `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Artwork/Covers.swift` 3, `Backend/Artwork/ImageStore.swift` 11, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 3

Uses: BoundedIntake

- `static let stillBytes` (Core/Artwork/ArtworkLimits.swift:4)
- `static let motionBytes` (Core/Artwork/ArtworkLimits.swift:5)
- `static let playlistBytes` (Core/Artwork/ArtworkLimits.swift:6)
- `static let mostPixels` (Core/Artwork/ArtworkLimits.swift:7)
- `static let longestSide` (Core/Artwork/ArtworkLimits.swift:8)
- `static let lockScreenPixels` (Core/Artwork/ArtworkLimits.swift:9)
- `static let coverTimeout: TimeInterval` (Core/Artwork/ArtworkLimits.swift:10)
- `static let coverTotal: TimeInterval` (Core/Artwork/ArtworkLimits.swift:11)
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
- `static func isGoodAnswer(status: Int?) -> Bool` (Core/Artwork/ArtworkLimits.swift:156)
- `static func fits(expected: Int64, limit: Int) -> Bool` (Core/Artwork/ArtworkLimits.swift:160)
- `static func isWebAddress(_ url: URL?) -> Bool` (Core/Artwork/ArtworkLimits.swift:164)
- `static func playlistAddress(_ line: some StringProtocol, relativeTo playlist: URL) -> URL?` (Core/Artwork/ArtworkLimits.swift:168)
- `static let decodeBuckets` (Core/Artwork/ArtworkLimits.swift:177)
- `static func decodeBucket(_ pixels: Int) -> Int` (Core/Artwork/ArtworkLimits.swift:179)
- `static let largestReuse` (Core/Artwork/ArtworkLimits.swift:183)
- `static func isReusable(_ size: Int, for pixels: Int) -> Bool` (Core/Artwork/ArtworkLimits.swift:185)
- `static func reusableSize(_ cached: some Sequence<Int>, for pixels: Int) -> Int?` (Core/Artwork/ArtworkLimits.swift:189)
- `static let pickedCoverSide` (Core/Artwork/ArtworkLimits.swift:193)
- `static func pickedCoverSize(width: Int?, height: Int?) -> (width: Int, height: Int)?` (Core/Artwork/ArtworkLimits.swift:195)
- `static func keepsPickedCover(width: Int?, height: Int?, bytes: Int) -> Bool` (Core/Artwork/ArtworkLimits.swift:202)

### ArtworkLimits.MotionLeft (struct)

Declared: `Core/Artwork/ArtworkLimits.swift:102`

Used by 1 files: `Backend/Artwork/AnimatedArtworkService.swift` 1

Uses: ArtworkLimits.MotionReads, ArtworkLimits.MotionShown, BoundedIntake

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

Uses: ArtworkLimits.MotionLeft, ArtworkLimits.MotionShown, BoundedIntake

- `let wifiOnly: Bool` (Core/Artwork/ArtworkLimits.swift:81)
- `private(set) var left` (Core/Artwork/ArtworkLimits.swift:82)
- `init(wifiOnly: Bool = false)` (Core/Artwork/ArtworkLimits.swift:84)
- `func limit(playlist: Bool) -> Int` (Core/Artwork/ArtworkLimits.swift:88)
- `mutating func took(_ count: Int) -> Bool` (Core/Artwork/ArtworkLimits.swift:92)

### ArtworkLimits.MotionShown (struct)

Declared: `Core/Artwork/ArtworkLimits.swift:48`

Used by 1 files: `Backend/Artwork/AnimatedArtworkService.swift` 2

Uses: ArtworkLimits.MotionLeft, ArtworkLimits.MotionReads, BoundedIntake

- `let albumID: String` (Core/Artwork/ArtworkLimits.swift:49)
- `init(albumID: String)` (Core/Artwork/ArtworkLimits.swift:52)
- `func shows(album: String?, address: String?, storeID: String?, knownAlbumID: String? = nil) -> Bool` (Core/Artwork/ArtworkLimits.swift:56)
- `mutating func add(album: String?, address: String?, storeID: String?)` (Core/Artwork/ArtworkLimits.swift:62)

### DiscCover (enum)

Declared: `Core/Artwork/DiscCover.swift:3`

Used by 1 files: `Backend/Artwork/Covers.swift` 2

- `static func ownsCover(disc: Int, tracks: [Track]) -> Bool` (Core/Artwork/DiscCover.swift:9)

### DiscCover.Track (struct)

Declared: `Core/Artwork/DiscCover.swift:4`

Used by: not traced (another type has the same name).

- `let disc: Int` (Core/Artwork/DiscCover.swift:5)
- `let cover: String?` (Core/Artwork/DiscCover.swift:6)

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

Used by 6 files: `App/ContentView.swift` 1, `Backend/Artwork/ArtworkCache.swift` 6, `Backend/Artwork/Covers.swift` 1, `Core/Artwork/SongCover.swift` 4, `Views/NowPlaying/NowPlayingView+Art.swift` 2, `Views/Shared/ArtworkView.swift` 1

- `static func same(_ url: URL) -> URL` (Core/Artwork/PictureAddress.swift:4)
- `static func identity(_ url: URL?) -> String` (Core/Artwork/PictureAddress.swift:9)
- `static func side(_ url: URL) -> Int?` (Core/Artwork/PictureAddress.swift:13)
- `static let appleLargest` (Core/Artwork/PictureAddress.swift:17)
- `static func pixels(_ wanted: Int, for url: URL) -> Int` (Core/Artwork/PictureAddress.swift:19)
- `static func fetched(_ url: URL, pixels: Int) -> URL` (Core/Artwork/PictureAddress.swift:26)

### RegistryPrune (enum)

Declared: `Core/Artwork/RegistryPrune.swift:3`

Used by 1 files: `Backend/Artwork/ArtworkStore.swift` 2

- `static func keepingLive<Value>(_ registry: [String: Value], liveKeys: Set<String>) -> [String: Value]` (Core/Artwork/RegistryPrune.swift:4)
- `static func listed(_ keys: some Sequence<String>, withRows: Set<String>) -> [String]` (Core/Artwork/RegistryPrune.swift:9)

### SizePick (struct)

Declared: `Core/Artwork/SizePick.swift:3`

Used by 1 files: `Backend/Artwork/ImageStore.swift` 3

- `let size: Int?` (Core/Artwork/SizePick.swift:4)
- `let gone: [Int]` (Core/Artwork/SizePick.swift:5)
- `static func largest(_ sizes: some Sequence<Int>, has: (Int) -> Bool) -> SizePick` (Core/Artwork/SizePick.swift:7)
- `static func first(_ sizes: some Sequence<Int>, next: (Set<Int>) -> Int?, has: (Int) -> Bool) -> SizePick` (Core/Artwork/SizePick.swift:11)

### SongCover (enum)

Declared: `Core/Artwork/SongCover.swift:3`

Used by 5 files: `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/Covers.swift` 5, `Backend/Artwork/LyricVideoStore.swift` 1, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Views/Library/PlaylistsView.swift` 1

Uses: MediaItem, PictureAddress

- `static func pick(_ facts: Facts, exists: (URL) -> Bool) -> Shown` (Core/Artwork/SongCover.swift:47)
- `static func known(_ url: URL?, audioGone: Bool) -> Shown` (Core/Artwork/SongCover.swift:65)
- `static func rebased(_ url: URL?, folder: URL, exists: (URL) -> Bool) -> URL?` (Core/Artwork/SongCover.swift:72)
- `static func latest(_ held: MediaItem, in library: (String) -> MediaItem?) -> MediaItem` (Core/Artwork/SongCover.swift:82)
- `static func isCurrent(_ answer: URL, for shown: Shown) -> Bool` (Core/Artwork/SongCover.swift:87)
- `static func listCover(_ songs: [MediaItem]) -> URL?` (Core/Artwork/SongCover.swift:92)
- `static func mosaic(_ songs: [MediaItem], most: Int = 4) -> [MediaItem]` (Core/Artwork/SongCover.swift:96)
- `static func tag(_ cover: URL?) -> String` (Core/Artwork/SongCover.swift:113)

### SongCover.Art (enum)

Declared: `Core/Artwork/SongCover.swift:4`

Used by: no other file.

Uses: MediaItem, PictureAddress, SongCover.Facts, SongCover.Shown

Cases: file, remote, none

### SongCover.Facts (struct)

Declared: `Core/Artwork/SongCover.swift:39`

Used by: no other file.

Uses: MediaItem, PictureAddress, SongCover.Art, SongCover.Shown

- `var own: URL?` (Core/Artwork/SongCover.swift:40)
- `var chosen: URL?` (Core/Artwork/SongCover.swift:41)
- `var savedApple: URL?` (Core/Artwork/SongCover.swift:42)
- `var artworkFolder: URL` (Core/Artwork/SongCover.swift:43)
- `var audioGone: Bool` (Core/Artwork/SongCover.swift:44)

### SongCover.Shown (struct)

Declared: `Core/Artwork/SongCover.swift:10`

Used by 8 files: `Backend/Artwork/Covers.swift` 4, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1, `Backend/State/LibraryState.swift` 4, `Views/History/HistoryMapPieces.swift` 3, `Views/MCUIHost/BackroomController.swift` 1, `Views/Shared/ArtworkView.swift` 1, `Views/Social/SocialPictureOpen.swift` 4

Uses: MediaItem, PictureAddress, SongCover.Art, SongCover.Facts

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

### add (9 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:38`
- CacheBook: `Backend/Support/WorkActivity.swift:180`
- CommentOutbox: `Core/Comments/CommentWire.swift:253`
- PlayArt.Cover: `Core/History/PlayArt.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`
- TrailStore: `Backend/History/TrailStore.swift:27`

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:52`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:49`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:57`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albums (13 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:47`
- LibraryState: `Backend/State/LibraryState.swift:233`, `Backend/State/LibraryStateLists.swift:26`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:20`
- SearchService: `Backend/Search/SearchService.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:400`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:85`
- StatsDay: `Core/Stats/PlayStats.swift:105`

### art (4 types)

- GridTile: `Views/Shared/StatsLook.swift:161`
- PictureCard: `Views/Shared/ArtworkView.swift:71`
- SettingsArtRow: `Views/Settings/SettingRow.swift:56`
- SongCover.Shown: `Core/Artwork/SongCover.swift:11`

### artworkFolder (2 types)

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:4`
- SongCover.Facts: `Core/Artwork/SongCover.swift:43`

### audioGone (2 types)

- LibraryState: `Backend/State/LibraryStateShown.swift:25`
- SongCover.Facts: `Core/Artwork/SongCover.swift:44`

### canDecode (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:332`

### changes (6 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:211`, `Backend/SavedData/AppDataRegistry.swift:288`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:115`
- LanternShop: `Backend/Support/Lantern+Shop.swift:26`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`
- ModuleReview: `Core/Modules/ModuleReview.swift:36`

### chosen (2 types)

- SocialSongFind: `Core/Create/SocialSongFind.swift:63`
- SongCover.Facts: `Core/Artwork/SongCover.swift:41`

### cover (8 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:184`
- DiscCover.Track: `Core/Artwork/DiscCover.swift:6`
- PlaySessions: `Core/History/PlaySessions.swift:108`
- SocialReactionRow: `Views/Social/SocialInbox.swift:262`
- SongCodeCard: `Views/Social/SongShareSheet.swift:219`
- SongShown: `Core/SongState/SongState.swift:39`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### date (4 types)

- CommentAge: `Core/Comments/CommentWire.swift:194`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:7`
- PlanState: `Core/Support/PlanState.swift:38`
- SocialFriends: `Backend/Create/SocialFriends.swift:98`

### dimmed (3 types)

- ArtworkView: `Views/Shared/ArtworkView.swift:184`
- SongCover.Shown: `Core/Artwork/SongCover.swift:12`
- VersionRow: `Views/History/PlaylistHistoryView.swift:143`

### disc (5 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:24`
- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:404`
- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:10`
- DiscCover.Track: `Core/Artwork/DiscCover.swift:5`
- SongShown: `Core/SongState/SongState.swift:38`

### file (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:6`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### first (2 types)

- SentKeys: `Core/Models/SocialReport.swift:91`
- SizePick: `Core/Artwork/SizePick.swift:11`

### fits (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:160`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:90`

### isCurrent (3 types)

- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:58`
- SongCover: `Core/Artwork/SongCover.swift:87`
- Work.Lane: `Backend/Work/Work.swift:35`

### isGoodAnswer (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:156`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:85`

### isWebAddress (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:164`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:94`

### known (3 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:6`
- SameRecording: `Backend/Albums/AlbumVersions.swift:225`
- SongCover: `Core/Artwork/SongCover.swift:65`

### largest (3 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:150`
- MapBubble: `Core/History/MapBubble.swift:28`
- SizePick: `Core/Artwork/SizePick.swift:7`

### latest (5 types)

- ArtistCatalogView.VersionGroup: `Views/Trackers/ArtistCatalogView.swift:376`
- InboxGroup: `Core/Models/InboxGroups.swift:20`
- NewestAnswer: `Core/Work/Newest.swift:12`
- NewestAnswerByKey: `Core/Work/Newest.swift:37`
- SongCover: `Core/Artwork/SongCover.swift:82`

### left (4 types)

- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:82`
- PasswordRule: `Core/Create/AuthReason.swift:76`
- StereoAudio: `Backend/Clean/CleanAudio.swift:7`
- WheelCart: `Views/Album/AlbumActionRow.swift:204`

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

### listCover (2 types)

- Covers: `Backend/Artwork/Covers.swift:35`
- SongCover: `Core/Artwork/SongCover.swift:92`

### listed (3 types)

- ModuleHosts: `Core/Modules/ModuleHosts.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:54`
- RegistryPrune: `Core/Artwork/RegistryPrune.swift:9`

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### none (4 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:24`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:9`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:90`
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
- PictureNest: `Core/Shared/Picture.swift:14`
- SongCover.Shown: `Core/Artwork/SongCover.swift:25`
- View: `Views/Shared/ArtworkView.swift:120`, `Views/Shared/ArtworkView.swift:124`

### pixels (5 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:119`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:10`
- Covers: `Backend/Artwork/Covers.swift:39`
- ImageKey: `Backend/Artwork/ImageStore.swift:42`
- PictureAddress: `Core/Artwork/PictureAddress.swift:19`

### playlistAddress (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:168`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:66`

### rebased (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:81`
- SongCover: `Core/Artwork/SongCover.swift:72`
- SongKey: `Core/Library/SongKey.swift:41`

### remote (2 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift:58`
- SongCover.Shown: `Core/Artwork/SongCover.swift:16`

### room (5 types)

- BottomStack: `Core/Shared/BottomStack.swift:123`
- BottomStack.ScrollRoom: `Core/Shared/BottomStack.swift:107`
- FolderTrim: `Core/Artwork/FolderTrim.swift:21`
- MapBubble: `Core/History/MapBubble.swift:31`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:73`

### same (2 types)

- PictureAddress: `Core/Artwork/PictureAddress.swift:4`
- SearchLead: `Core/Search/SearchLead.swift:13`

### shows (8 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:88`
- LanternAsk: `Core/Support/LanternOffer.swift:51`
- LoadingSong: `Core/Playback/PlaybackRules.swift:122`
- LyricReload: `Core/Lyrics/LyricReload.swift:31`
- OfflineCopyHint: `Core/Playback/OfflineCopyHint.swift:4`
- SongLoading: `Backend/Playback/StartPlayback.swift:105`

### size (24 types)

- ArtistMotionHeader: `Views/Artist/ArtistMotionHeader.swift:9`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:181`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:37`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:297`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:6`
- IconBox: `Views/Shared/IconBox.swift:14`
- InitialLetter: `Core/Shared/InitialLetter.swift:11`
- ItemDelta: `Core/History/HistoryModels.swift:21`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:14`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:8`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:14`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:220`
- NetworkLedger: `Core/History/NetworkLedger.swift:72`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### tag (2 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:29`
- SongCover: `Core/Artwork/SongCover.swift:113`

### trim (2 types)

- FolderTrim: `Core/Artwork/FolderTrim.swift:28`
- SilenceTrimmer: `Backend/AudioFiles/SilenceTrimmer.swift:188`
