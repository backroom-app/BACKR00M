# Backend-Support

Folder `Backroom/Backend/Support`: 11 files, 30 types, 173 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Store (10), Backend-Create (4), Backend-Library (3), Debug (2), Core-Search (1), Core-Store (1), Core-Work (1).

Its types are used from: Backend-Store (13), Backend-Library (9), Backend-Search (9), Debug (8), Backend-Playback (7), App (6), Views-NowPlaying (6), Views-QueueTab (5), Backend-Artwork (4), Backend-Create (4), Views-Album (4), Views-History (4), Backend-Albums (3), Backend-Clean (3), Backend-History (3), Backend-Lyrics (3), Backend-Modules (3), Backend-State (3), Views-Search (3), Views-Trackers (3), Backend-Downloads (2), Backend-LastFM (2), Views-Artist (2), Views-Settings (2), Views-Shared (2), Backend-AudioFiles (1), Backend-Duplicates (1), Backend-Import (1), Views-MCUIHost (1), Views-Stats (1), Vitrine (1).

## Files

- `Backend/Support/DebugSnapshot.swift`: DebugSnapshot
- `Backend/Support/DiskSpace.swift`: DiskSpace
- `Backend/Support/KeyWindow.swift`: UIApplication (extension)
- `Backend/Support/KeychainStore.swift`: KeychainStore, KeychainStore.KeyUnavailable
- `Backend/Support/Lantern+Device.swift`: Lantern (extension), Lantern.Ask
- `Backend/Support/Lantern+Store.swift`: Lantern (extension)
- `Backend/Support/Lantern.swift`: Lantern, Lantern.Feature, Lantern.Mark, Lantern.Pass
- `Backend/Support/PrivateSymbol.swift`: PrivateSymbol
- `Backend/Support/StorageBreakdown.swift`: AppStorageSizes, StorageBreakdown, StorageBreakdown.Row, StorageCategory
- `Backend/Support/Work.swift`: MainQueueFilePresenter, Work, Work.DeadlinePassed, Work.Lane, Work.Latch
- `Backend/Support/WorkActivity.swift`: Activity, Activity.Snapshot, ActivityFeed, ActivityItem, ActivityItem.Key, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow

## Types

### Activity (enum)

Declared: `Backend/Support/WorkActivity.swift:64`

Used by 9 files: `Backend/Albums/AlbumQuality.swift` 3, `Backend/Library/LibraryScanner.swift` 2, `Backend/Library/MediaLibrary.swift` 2, `Backend/Lyrics/LyricsService.swift` 1, `Backend/State/LibraryState.swift` 1, `Backend/Store/ImageStore.swift` 2, `Backend/Store/SavedFile.swift` 2, `Backend/Store/SavedFolder.swift` 2, `Backend/Store/Store.swift` 2

Uses: ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, ImageStore, Locked

- `static let limit` (Backend/Support/WorkActivity.swift:65)
- `static let publishEvery: TimeInterval` (Backend/Support/WorkActivity.swift:66)
- `static func begin(_ kind: ActivityKind, _ tag: String = "", _ subject: ActivitySubject) -> UInt64` (Backend/Support/WorkActivity.swift:113)
- `static func end(_ token: UInt64, detail: String? = nil)` (Backend/Support/WorkActivity.swift:124)
- `static func note(_ kind: ActivityKind, _ tag: String = "", _ subject: ActivitySubject, detail: String? = nil)` (Backend/Support/WorkActivity.swift:136)
- `static func during<T>(_ kind: ActivityKind, _ tag: String = "", _ subject: ActivitySubject, _ body: () throws -> T) rethrows -> T` (Backend/Support/WorkActivity.swift:141)
- `static func scanStarted()` (Backend/Support/WorkActivity.swift:148)
- `static func scanPlanned(total: Int)` (Backend/Support/WorkActivity.swift:152)
- `static func scanned(_ path: String)` (Backend/Support/WorkActivity.swift:156)
- `static func scanEnded()` (Backend/Support/WorkActivity.swift:173)

### Activity.Snapshot (struct)

Declared: `Backend/Support/WorkActivity.swift:68`

Used by: not traced (another type has the same name).

Uses: ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, ImageStore, Locked

- `var running: [ActivityItem]` (Backend/Support/WorkActivity.swift:69)
- `var recent: [ActivityItem]` (Backend/Support/WorkActivity.swift:70)
- `var scan: ActivityScan?` (Backend/Support/WorkActivity.swift:71)
- `var scanFinished: Date?` (Backend/Support/WorkActivity.swift:72)

### ActivityFeed (class)

Declared: `Backend/Support/WorkActivity.swift:240`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 4

Uses: Activity, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, ImageStore, Locked

- `static let shared` (Backend/Support/WorkActivity.swift:241)
- `private(set) var running: [ActivityRow]` (Backend/Support/WorkActivity.swift:243)
- `private(set) var recent: [ActivityRow]` (Backend/Support/WorkActivity.swift:244)
- `private(set) var scan: ActivityScan?` (Backend/Support/WorkActivity.swift:245)
- `private(set) var scanFinished: Date?` (Backend/Support/WorkActivity.swift:246)
- `private(set) var caches: [CacheRow]` (Backend/Support/WorkActivity.swift:247)
- `func watch()` (Backend/Support/WorkActivity.swift:252)
- `func unwatch()` (Backend/Support/WorkActivity.swift:258)
- `func refresh()` (Backend/Support/WorkActivity.swift:263)

### ActivityItem (struct)

Declared: `Backend/Support/WorkActivity.swift:27`

Used by: no other file.

Uses: Activity, ActivityFeed, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, ImageStore, Locked

- `let key: Key` (Backend/Support/WorkActivity.swift:34)
- `var detail: String?` (Backend/Support/WorkActivity.swift:35)
- `var count` (Backend/Support/WorkActivity.swift:36)
- `var time: Date` (Backend/Support/WorkActivity.swift:37)
- `func title(running: Bool) -> String` (Backend/Support/WorkActivity.swift:39)

### ActivityItem.Key (struct)

Declared: `Backend/Support/WorkActivity.swift:28`

Used by: not traced (another type has the same name).

Uses: Activity, ActivityFeed, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, ImageStore, Locked

- `let kind: ActivityKind` (Backend/Support/WorkActivity.swift:29)
- `let tag: String` (Backend/Support/WorkActivity.swift:30)
- `let subject: ActivitySubject` (Backend/Support/WorkActivity.swift:31)

### ActivityKind (enum)

Declared: `Backend/Support/WorkActivity.swift:4`

Used by: no other file.

Uses: Activity, ActivityFeed, ActivityItem, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, ImageStore, Locked

Cases: scan, cache, artwork, saving, library, lyrics

### ActivityRow (struct)

Declared: `Backend/Support/WorkActivity.swift:203`

Used by: no other file.

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityScan, ActivitySubject, CacheBook, CacheRow, ImageStore, Locked

- `var id: String` (Backend/Support/WorkActivity.swift:204)
- `let title: String` (Backend/Support/WorkActivity.swift:205)
- `var detail: String?` (Backend/Support/WorkActivity.swift:206)
- `var count: Int` (Backend/Support/WorkActivity.swift:207)
- `var time: Date` (Backend/Support/WorkActivity.swift:208)

### ActivityScan (struct)

Declared: `Backend/Support/WorkActivity.swift:52`

Used by: no other file.

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivitySubject, CacheBook, CacheRow, ImageStore, Locked

- `var folder: String?` (Backend/Support/WorkActivity.swift:53)
- `var album: String?` (Backend/Support/WorkActivity.swift:54)
- `var albumSongs` (Backend/Support/WorkActivity.swift:55)
- `var done` (Backend/Support/WorkActivity.swift:56)
- `var total` (Backend/Support/WorkActivity.swift:57)
- `var started` (Backend/Support/WorkActivity.swift:58)
- `var title: String` (Backend/Support/WorkActivity.swift:60)
- `var detail: String?` (Backend/Support/WorkActivity.swift:61)

### ActivitySubject (enum)

Declared: `Backend/Support/WorkActivity.swift:8`

Used by 2 files: `Backend/State/LibraryState.swift` 1, `Backend/Store/ImageStore.swift` 1

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, CacheBook, CacheRow, ImageStore, Locked

Cases: text, url, artwork

- `var text: String` (Backend/Support/WorkActivity.swift:13)

### AppStorageSizes (enum)

Declared: `Backend/Support/StorageBreakdown.swift:102`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 3

Uses: DiskSpace, LibraryScanner, StorageBreakdown, StorageCategory, Store, StorePolicy, Work

- `static var cached: StorageBreakdown?` (Backend/Support/StorageBreakdown.swift:113)
- `static func current(remeasure: Bool = false) async -> StorageBreakdown?` (Backend/Support/StorageBreakdown.swift:117)

### CacheBook (enum)

Declared: `Backend/Support/WorkActivity.swift:220`

Used by 1 files: `Backend/Store/Store.swift` 1

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheRow, ImageStore, Locked

- `static func add(_ owner: AnyObject, _ row: () -> CacheRow)` (Backend/Support/WorkActivity.swift:228)
- `static var rows: [CacheRow]` (Backend/Support/WorkActivity.swift:233)

### CacheRow (struct)

Declared: `Backend/Support/WorkActivity.swift:211`

Used by 2 files: `Backend/Store/ImageStore.swift` 2, `Backend/Store/Store.swift` 1

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, ImageStore, Locked

- `var id: String` (Backend/Support/WorkActivity.swift:212)
- `let name: String` (Backend/Support/WorkActivity.swift:213)
- `let entries: Int` (Backend/Support/WorkActivity.swift:214)
- `let hits: Int` (Backend/Support/WorkActivity.swift:215)
- `let misses: Int` (Backend/Support/WorkActivity.swift:216)

### DebugSnapshot (enum)

Declared: `Backend/Support/DebugSnapshot.swift:4`

Used by 3 files: `Debug/LaunchHooks.swift` 1, `Debug/ScreenPictures.swift` 1, `Views/Album/AlbumDetailView.swift` 1

Uses: DatabaseStore

- `static func image(scale: CGFloat = 3, afterScreenUpdates: Bool) -> UIImage?` (Backend/Support/DebugSnapshot.swift:6)
- `static func save(tag: String = "album")` (Backend/Support/DebugSnapshot.swift:17)

### DiskSpace (enum)

Declared: `Backend/Support/DiskSpace.swift:3`

Used by 4 files: `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/Library/LibraryScanner.swift` 1, `Backend/Playback/RangedDownload.swift` 1, `Backend/Support/StorageBreakdown.swift` 1

- `static func free(at url: URL = URL(fileURLWithPath: NSHomeDirectory())) -> Int64?` (Backend/Support/DiskSpace.swift:4)

### KeychainStore (enum)

Declared: `Backend/Support/KeychainStore.swift:5`

Used by 6 files: `Backend/Create/CreateService.swift` 24, `Backend/LastFM/LastFMClient.swift` 9, `Backend/LastFM/LastFMSettings.swift` 4, `Backend/Modules/ModuleEngine.swift` 10, `Backend/Search/SpotifySettings.swift` 2, `Backend/Support/Lantern+Device.swift` 21

Uses: AppDataRegistry, CredentialsFile, DatabaseStore, Locked, SavedFile, SavedFiles, SealedPlace

- `static func rawRead(account: String) -> String?` (Backend/Support/KeychainStore.swift:29)
- `static func rawSave(_ value: String, account: String) -> OSStatus` (Backend/Support/KeychainStore.swift:37)
- `static func rawDelete(account: String)` (Backend/Support/KeychainStore.swift:48)
- `static var installMarker: URL` (Backend/Support/KeychainStore.swift:52)
- `static func forgetLeftovers(_ accounts: [String], unless marker: URL)` (Backend/Support/KeychainStore.swift:57)
- `static func read(account: String) -> String?` (Backend/Support/KeychainStore.swift:114)
- `static func save(_ value: String, account: String) -> Bool` (Backend/Support/KeychainStore.swift:127)
- `static func delete(account: String)` (Backend/Support/KeychainStore.swift:142)
- `static func fileValue(account: String) -> String?` (Backend/Support/KeychainStore.swift:146)
- `static func updateFileValues(prefix: String, _ change: (inout [String: String]) -> Void) -> Bool` (Backend/Support/KeychainStore.swift:151)
- `static func moveFileValueToKeychain(account: String)` (Backend/Support/KeychainStore.swift:164)
- `static func migrateFromDefaults(key: String, account: String) -> String` (Backend/Support/KeychainStore.swift:172)

### KeychainStore.KeyUnavailable (struct)

Declared: `Backend/Support/KeychainStore.swift:6`

Used by: no other file.

Uses: AppDataRegistry, CredentialsFile, DatabaseStore, Locked, SavedFile, SavedFiles, SealedPlace

- `let status: OSStatus` (Backend/Support/KeychainStore.swift:7)

### Lantern (enum)

Declared: `Backend/Support/Lantern.swift:8`; extended: `Backend/Support/Lantern+Device.swift:3`, `Backend/Support/Lantern+Store.swift:4`

Used by 4 files: `App/BackroomApp.swift` 1, `App/ContentView.swift` 1, `Backend/Clean/CleanLibrary.swift` 1, `Backend/Create/CreateService.swift` 3

Uses: CreateService, CreateService.APIError, KeychainStore, TouchLog

- `static let leftoverAccounts` (Backend/Support/Lantern+Device.swift:14)
- `static let askGap: TimeInterval` (Backend/Support/Lantern+Device.swift:16)
- `static let quietAfterNone: TimeInterval` (Backend/Support/Lantern+Device.swift:17)
- `static let renewAfter: TimeInterval` (Backend/Support/Lantern+Device.swift:18)
- `static let renewBeforeEnd: TimeInterval` (Backend/Support/Lantern+Device.swift:19)
- `static let refusedAgainAfter: TimeInterval` (Backend/Support/Lantern+Device.swift:20)
- `static let refusedKept` (Backend/Support/Lantern+Device.swift:21)
- `static let freshWithin: TimeInterval` (Backend/Support/Lantern+Device.swift:22)
- `static func allows(_ feature: Feature) -> Bool` (Backend/Support/Lantern+Device.swift:40)
- `static func start()` (Backend/Support/Lantern+Device.swift:59)
- `static func refresh(force: Bool = false) async` (Backend/Support/Lantern+Device.swift:93)
- `static func keep(_ token: String?, for user: String, asked: Ask? = nil)` (Backend/Support/Lantern+Device.swift:129)
- `static func forget()` (Backend/Support/Lantern+Device.swift:157)
- `static func endQuiet()` (Backend/Support/Lantern+Device.swift:164)
- `static func refusedLately(_ id: UInt64, for user: String) -> Bool` (Backend/Support/Lantern+Device.swift:172)
- `static func remember(refused id: UInt64, for user: String)` (Backend/Support/Lantern+Device.swift:177)
- `static func device() -> String?` (Backend/Support/Lantern+Device.swift:203)
- `static func sinceBoot() -> TimeInterval` (Backend/Support/Lantern+Device.swift:216)
- `static func bootTime() -> TimeInterval` (Backend/Support/Lantern+Device.swift:224)
- `static func currentBootID() -> String?` (Backend/Support/Lantern+Device.swift:236)
- `static let productIDs: Set<String>` (Backend/Support/Lantern+Store.swift:5)
- `private(set) static var claimsSent` (Backend/Support/Lantern+Store.swift:11)
- `private(set) static var claimsOpen` (Backend/Support/Lantern+Store.swift:12)
- `static var claimsWaiting: Bool` (Backend/Support/Lantern+Store.swift:15)
- `static func products() async throws -> [Product]` (Backend/Support/Lantern+Store.swift:19)
- `static func buy(_ product: Product) async throws -> Bool` (Backend/Support/Lantern+Store.swift:25)
- `static func restore() async throws` (Backend/Support/Lantern+Store.swift:39)
- `static func listen()` (Backend/Support/Lantern+Store.swift:55)
- `static func claimWaiting() async` (Backend/Support/Lantern+Store.swift:65)
- `static let publicKey` (Backend/Support/Lantern.swift:9)
- `static let clockSlack: TimeInterval` (Backend/Support/Lantern.swift:74)
- `static let bootSlack: TimeInterval` (Backend/Support/Lantern.swift:75)
- `static let markStep: TimeInterval` (Backend/Support/Lantern.swift:76)
- `static let clockDrift` (Backend/Support/Lantern.swift:77)
- `static let longestLife: TimeInterval` (Backend/Support/Lantern.swift:78)
- `static let longestToken` (Backend/Support/Lantern.swift:79)
- `static var key: Data?` (Backend/Support/Lantern.swift:81)
- `static func check(token: String, key: Data, user: String, device: String, now: TimeInterval, mark: TimeInterval) -> Set<String>?` (Backend/Support/Lantern.swift:85)
- `static func verified(token: String, key: Data, user: String, device: String, now: TimeInterval, mark: TimeInterval) -> Pass?` (Backend/Support/Lantern.swift:90)
- `static func signed(_ token: String, key: Data) -> Pass?` (Backend/Support/Lantern.swift:99)
- `static func pass(from payload: Data) -> Pass?` (Backend/Support/Lantern.swift:118)
- `static func freshNonce() -> String` (Backend/Support/Lantern.swift:125)
- `static func padless(_ data: Data) -> String` (Backend/Support/Lantern.swift:130)
- `static func bootID(_ text: String) -> String?` (Backend/Support/Lantern.swift:137)
- `static func bootID(kernel text: [CChar]) -> String?` (Backend/Support/Lantern.swift:141)
- `static func deviceHash(_ installID: Data) -> String` (Backend/Support/Lantern.swift:147)
- `static func unpadded<Text: StringProtocol>(_ text: Text) -> Data?` (Backend/Support/Lantern.swift:153)

### Lantern.Ask (struct)

Declared: `Backend/Support/Lantern+Device.swift:24`

Used by 2 files: `Backend/Search/AppleStoreLookup.swift` 3, `Backend/Support/Lantern+Store.swift` 1

Uses: CreateService, CreateService.APIError, KeychainStore, Lantern.Feature, Lantern.Mark, TouchLog

- `let nonce` (Backend/Support/Lantern+Device.swift:25)
- `let sent` (Backend/Support/Lantern+Device.swift:26)
- `var answeredInTime: Bool` (Backend/Support/Lantern+Device.swift:28)

### Lantern.Feature (enum)

Declared: `Backend/Support/Lantern.swift:11`

Used by 1 files: `Backend/Support/Lantern+Device.swift` 1

Uses: Lantern.Mark, Lantern.Pass

Cases: extras

### Lantern.Mark (struct)

Declared: `Backend/Support/Lantern.swift:24`

Used by 2 files: `Backend/Support/Lantern+Device.swift` 8, `Debug/FrameHitchMeter.swift` 4

Uses: Lantern.Feature, Lantern.Pass

- `let time: TimeInterval` (Backend/Support/Lantern.swift:25)
- `let boot: TimeInterval?` (Backend/Support/Lantern.swift:26)
- `let booted: TimeInterval?` (Backend/Support/Lantern.swift:27)
- `let bootID: String?` (Backend/Support/Lantern.swift:28)
- `init(time: TimeInterval, boot: TimeInterval?, booted: TimeInterval? = nil, bootID: String? = nil)` (Backend/Support/Lantern.swift:30)
- `init?(saved: String)` (Backend/Support/Lantern.swift:37)
- `var saved: String` (Backend/Support/Lantern.swift:47)
- `func at(boot now: TimeInterval) -> TimeInterval` (Backend/Support/Lantern.swift:53)
- `func sameBoot(_ now: TimeInterval, booted started: TimeInterval, id: String?) -> Bool` (Backend/Support/Lantern.swift:58)
- `func raised(to seen: TimeInterval, boot now: TimeInterval, booted started: TimeInterval, id: String?) -> Mark?` (Backend/Support/Lantern.swift:64)

### Lantern.Pass (struct)

Declared: `Backend/Support/Lantern.swift:15`

Used by: no other file.

Uses: Lantern.Feature, Lantern.Mark

- `let user: String` (Backend/Support/Lantern.swift:16)
- `let device: String` (Backend/Support/Lantern.swift:17)
- `let features: Set<String>` (Backend/Support/Lantern.swift:18)
- `let issued: TimeInterval` (Backend/Support/Lantern.swift:19)
- `let expires: TimeInterval` (Backend/Support/Lantern.swift:20)
- `let nonce: String?` (Backend/Support/Lantern.swift:21)

### MainQueueFilePresenter (class)

Declared: `Backend/Support/Work.swift:174`

Used by 1 files: `Backend/Library/MusicFolderWatch.swift` 1

Uses: Locked, NewestAnswer, TouchLog, Work, Work.DeadlinePassed, Work.Latch

- `nonisolated var presentedItemOperationQueue: Foundation.OperationQueue` (Backend/Support/Work.swift:175)

### PrivateSymbol (enum)

Declared: `Backend/Support/PrivateSymbol.swift:3`; extended: `Debug/HiddenNamesLog.swift:3`

Used by 2 files: `App/BackroomApp.swift` 1, `Views/NowPlaying/NativeBackdrop.swift` 10

Uses: RecordingPick.Result, TouchLog

Cases: backdropViewConformance, backdropViewInit, backdropViewMetadata, backdropViewDescriptor, backdropIntensity, backdropIntensityOpaqueType, linearGradientInit, gradientStopInit, gradientStopsInit, gradientColorsInit, uiEnhancedLandscapeEnabled

- `static let deviceOnly: Set<PrivateSymbol>` (Backend/Support/PrivateSymbol.swift:16)
- `var isPresent: Bool` (Backend/Support/PrivateSymbol.swift:18)
- `func resolved<Result>(_ use: (UnsafeMutableRawPointer) -> Result, absent: Result) -> Result` (Backend/Support/PrivateSymbol.swift:20)
- `static func logPresence()` (Debug/HiddenNamesLog.swift:4)

### StorageBreakdown (struct)

Declared: `Backend/Support/StorageBreakdown.swift:25`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 1

Uses: AppStorageSizes, DiskSpace, LibraryScanner, StorageCategory, Store, StorePolicy, Work

- `private(set) var sizes: [StorageCategory: Int64]` (Backend/Support/StorageBreakdown.swift:33)
- `private(set) var total: Int64` (Backend/Support/StorageBreakdown.swift:34)
- `private(set) var free: Int64?` (Backend/Support/StorageBreakdown.swift:35)
- `func size(of category: StorageCategory) -> Int64` (Backend/Support/StorageBreakdown.swift:37)
- `var rows: [Row]` (Backend/Support/StorageBreakdown.swift:41)
- `static func group(_ files: [(path: String, size: Int64)]) -> StorageBreakdown` (Backend/Support/StorageBreakdown.swift:50)
- `static func category(of path: String) -> StorageCategory` (Backend/Support/StorageBreakdown.swift:61)
- `static func measure(home: URL = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)) -> StorageBreakdown` (Backend/Support/StorageBreakdown.swift:85)

### StorageBreakdown.Row (struct)

Declared: `Backend/Support/StorageBreakdown.swift:26`

Used by: not traced (another type has the same name).

Uses: AppStorageSizes, DiskSpace, LibraryScanner, StorageCategory, Store, StorePolicy, Work

- `var id: StorageCategory` (Backend/Support/StorageBreakdown.swift:27)
- `let category: StorageCategory` (Backend/Support/StorageBreakdown.swift:28)
- `let size: Int64` (Backend/Support/StorageBreakdown.swift:29)
- `let share: Double` (Backend/Support/StorageBreakdown.swift:30)

### StorageCategory (enum)

Declared: `Backend/Support/StorageBreakdown.swift:3`

Used by: no other file.

Uses: AppStorageSizes, DiskSpace, LibraryScanner, StorageBreakdown, Store, StorePolicy, Work

Cases: music, artwork, lyrics, caches, saved, clean, other

- `var icon: String` (Backend/Support/StorageBreakdown.swift:12)

### Work (enum)

Declared: `Backend/Support/Work.swift:6`

Used by 81 files: `App/BackroomApp.swift` 7, `App/ContentView.swift` 1, `Backend/Albums/AlbumQuality.swift` 2, `Backend/Albums/AlbumVersions.swift` 2, `Backend/Artwork/AnimatedArtworkService.swift` 5, `Backend/Artwork/ArtworkCache.swift` 1, `Backend/Artwork/LyricClipRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 8, `Backend/AudioFiles/SilenceTrimmer.swift` 2, `Backend/Clean/CleanAudio.swift` 1, `Backend/Clean/CleanPipeline.swift` 6, `Backend/Create/CreateService.swift` 1, `Backend/Create/OwnAvatar.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 2, `Backend/Duplicates/DuplicateLibrary.swift` 1, `Backend/History/HistoryStore.swift` 5, `Backend/History/SessionPlaceFinder.swift` 1, `Backend/History/SessionRecorder.swift` 1, `Backend/Import/LibraryImporter.swift` 1, `Backend/Library/CoverColors.swift` 1, `Backend/Library/DatabaseStore.swift` 2, `Backend/Library/MediaLibrary.swift` 7, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Library/PlayHistoryStore.swift` 1, `Backend/Lyrics/LyricLockScreenService.swift` 1, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Modules/ModuleEngine.swift` 5, `Backend/Modules/ModuleSearchFanout.swift` 1, `Backend/Playback/AudioEnvelope.swift` 1, `Backend/Playback/DeadLinkRecovery.swift` 2, `Backend/Playback/NetworkPath.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 6, `Backend/Playback/PreloadStore.swift` 2, `Backend/Playback/StreamAssetLoader.swift` 1, `Backend/Search/AlbumFactsStore.swift` 2, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/ArtistPhotos.swift` 2, `Backend/Search/SearchService.swift` 4, `Backend/State/LibraryState.swift` 4, `Backend/Store/ImageStore.swift` 1, `Backend/Store/LibraryFirstScreen.swift` 1, `Backend/Store/SavedFile.swift` 2, `Backend/Store/SavedFolder.swift` 7, `Backend/Store/Store.swift` 6, `Backend/Support/StorageBreakdown.swift` 1, `Debug/CornersView.swift` 1, `Debug/FreezeLog.swift` 1, `Debug/LaunchHooks.swift` 1, `Debug/ScreenPictureSections.swift` 2, `Debug/ScreenPictures.swift` 1, `Views/Album/AlbumEditPanel.swift` 1, `Views/Album/AlbumLight.swift` 1, `Views/Album/LocalAlbumView.swift` 1, `Views/Artist/LocalArtistSections.swift` 1, `Views/Artist/OnlineArtistView.swift` 2, `Views/History/HistorySessionPlays.swift` 2, `Views/History/LibraryChangesView.swift` 2, `Views/History/PlaylistHistoryView.swift` 3, `Views/History/SessionDetailView.swift` 2, `Views/MCUIHost/MCUIFeed.swift` 2, `Views/NowPlaying/AirPlayRoutePicker.swift` 1, `Views/NowPlaying/AppleBackdropView.swift` 2, `Views/NowPlaying/BackdropEngine.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 1, `Views/NowPlaying/TransitionFrameCapture.swift` 1, `Views/QueueTab/QueueFileRows.swift` 1, `Views/QueueTab/QueueTabView.swift` 1, `Views/Search/PullDownToOpen.swift` 2, `Views/Search/SearchGenres.swift` 1, `Views/Search/SearchView.swift` 3, `Views/Settings/ArtworkManagerView.swift` 4, `Views/Settings/ImportLibraryView.swift` 1, `Views/Shared/ArtworkView.swift` 1, `Views/Shared/UniversalButton.swift` 1, `Views/Stats/RadioView.swift` 1, `Views/Trackers/ArtistCatalogRegroup.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 1, `Views/Trackers/TrackerSongs.swift` 1, `Vitrine/VitrineFullscreenPlayer.swift` 1

Uses: Locked, MainQueueFilePresenter, NewestAnswer, TouchLog

- `static let io` (Backend/Support/Work.swift:7)
- `static func background<T: Sendable>( _ priority: TaskPriority = .userInitiated, _ body: () async -> T ) async -> T` (Backend/Support/Work.swift:71)
- `static func background<T: Sendable>( _ priority: TaskPriority = .userInitiated, _ body: () async throws -> T ) async throws -> T` (Backend/Support/Work.swift:80)
- `static var main: DispatchQueue` (Backend/Support/Work.swift:89)
- `static func onMain(_ body: () -> Void)` (Backend/Support/Work.swift:91)
- `static func deadline<T: Sendable>( _ limit: Duration, _ body: () async throws -> T ) async throws -> T` (Backend/Support/Work.swift:97)
- `static func value<T: Sendable>(of task: Task<T, Never>, within limit: Duration) async -> T?` (Backend/Support/Work.swift:113)
- `static func watchMainThread( limit: TimeInterval, interval: TimeInterval, hangAfter: TimeInterval = 2, onHang: (() -> Void)? = nil, onStall: (_ lagMilliseconds: Int) -> Void )` (Backend/Support/Work.swift:134)
- `static func later( _ priority: TaskPriority = .utility, _ body: () async -> Void ) -> Task<Void, Never>` (Backend/Support/Work.swift:162)

### Work.DeadlinePassed (struct)

Declared: `Backend/Support/Work.swift:95`

Used by 1 files: `Backend/Search/SearchService.swift` 1

Uses: Locked, MainQueueFilePresenter, NewestAnswer, TouchLog, Work.Latch

### Work.Lane (class)

Declared: `Backend/Support/Work.swift:25`

Used by: not traced (another type has the same name).

Uses: Locked, MainQueueFilePresenter, NewestAnswer, TouchLog, Work.DeadlinePassed, Work.Latch

- `let queue: DispatchQueue` (Backend/Support/Work.swift:26)
- `init(_ label: String)` (Backend/Support/Work.swift:29)
- `var isCurrent: Bool` (Backend/Support/Work.swift:34)
- `func write( _ body: () -> Void, file: StaticString = #fileID, line: UInt = #line )` (Backend/Support/Work.swift:38)
- `func read<T: Sendable>(_ body: () -> T) async -> T` (Backend/Support/Work.swift:55)
- `func flush() async` (Backend/Support/Work.swift:61)
- `func flushBlocking()` (Backend/Support/Work.swift:65)

### Work.Latch (class)

Declared: `Backend/Support/Work.swift:9`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: Locked, MainQueueFilePresenter, NewestAnswer, TouchLog, Work.DeadlinePassed

- `func signal()` (Backend/Support/Work.swift:12)
- `func take() -> Bool` (Backend/Support/Work.swift:16)
- `func wait(seconds: Double) -> Bool` (Backend/Support/Work.swift:20)

## Extensions here of types from elsewhere

### UIApplication (a system type)

Extended in: `Backend/Support/KeyWindow.swift:3`

- `var appKeyWindow: UIWindow?` (Backend/Support/KeyWindow.swift:4)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (6 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:200`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- CacheBook: `Backend/Support/WorkActivity.swift:228`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`

### album (25 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:728`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:321`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:353`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:407`
- LibraryState: `Backend/State/LibraryState.swift:269`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:216`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:348`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:35`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:267`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:409`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:274`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:282`
- ShareText: `Core/Shared/ShareText.swift:6`
- SongShown: `Core/SongState/SongState.swift:34`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### allows (2 types)

- Lantern: `Backend/Support/Lantern+Device.swift:40`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:67`

### at (12 types)

- HistoryStore.UndoOffer: `Backend/History/HistoryStore.swift:16`
- ItemDelta.Insert: `Core/History/HistoryModels.swift:14`
- Lantern.Mark: `Backend/Support/Lantern.swift:53`
- LibraryOperation: `Core/History/HistoryModels.swift:94`
- LoadingRing.Light: `Core/Shared/LoadingRing.swift:16`
- NamedSnapshot: `Core/History/HistoryModels.swift:109`
- PagerArrows: `Core/Album/AlbumShelf.swift:26`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:79`
- RevisionHeader: `Core/History/HistoryModels.swift:65`
- SessionPlace: `Core/History/ListeningSession.swift:25`
- SessionPlay: `Core/History/ListeningSession.swift:17`
- UndoLink: `Core/History/HistoryModels.swift:122`

### background (3 types)

- PanacheField: `Views/NowPlaying/PanacheDirect.swift:28`
- SwipePager: `Views/Shared/SwipePager.swift:25`
- Work: `Backend/Support/Work.swift:71`, `Backend/Support/Work.swift:80`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:113`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:270`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:147`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### bootID (2 types)

- Lantern: `Backend/Support/Lantern.swift:137`, `Backend/Support/Lantern.swift:141`
- Lantern.Mark: `Backend/Support/Lantern.swift:28`

### cached (9 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:144`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:804`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:19`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Store/ImageStore.swift:168`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Store.swift:92`

### category (2 types)

- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:61`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:28`

### check (2 types)

- Lantern: `Backend/Support/Lantern.swift:85`
- SameRecording: `Backend/Albums/AlbumVersions.swift:128`

### count (17 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:195`
- LRUCache: `Backend/Store/LRUCache.swift:15`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- ShowAllButton: `Views/History/HistoryPieces.swift:68`
- SongComments: `Views/NowPlaying/SongComments.swift:94`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:550`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Store/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialGhost: `Views/Social/SocialProfile.swift:295`
- StoreLoad: `Backend/Store/Store.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### delete (4 types)

- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:187`

### detail (11 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:206`
- ActivityScan: `Backend/Support/WorkActivity.swift:61`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:70`
- StatsRow: `Views/Shared/StatsLook.swift:64`

### device (2 types)

- Lantern: `Backend/Support/Lantern+Device.swift:203`
- Lantern.Pass: `Backend/Support/Lantern.swift:17`

### done (2 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:56`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:88`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:124`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:275`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:1040`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Views/Stats/StatsGraph.swift:12`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### entries (6 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:4`
- CacheRow: `Backend/Support/WorkActivity.swift:214`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:685`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:31`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:21`
- ZIPDirectory: `Core/Library/ZIPDirectory.swift:24`

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:53`
- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:73`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### forget (5 types)

- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:294`
- Lantern: `Backend/Support/Lantern+Device.swift:157`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:57`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:176`

### free (2 types)

- DiskSpace: `Backend/Support/DiskSpace.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:35`

### group (8 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:552`
- PlaySessions: `Core/History/PlaySessions.swift:60`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### hits (5 types)

- CacheRow: `Backend/Support/WorkActivity.swift:215`
- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:99`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:43`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:8`
- SearchService.Section: `Backend/Search/SearchService.swift:14`

### icon (18 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:156`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:153`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:193`
- ChangeCover: `Views/History/LibraryChangesView.swift:401`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:137`
- FilterPill: `Views/History/SessionsHeader.swift:56`
- FriendSymbol: `Views/Social/SocialProfile.swift:6`
- HistorySongAction: `Views/History/HistorySongSection.swift:25`
- HistorySongMark: `Views/History/HistorySongSection.swift:9`
- LibraryChangesView: `Views/History/LibraryChangesView.swift:209`
- ModuleRole: `Backend/Modules/ModuleRoles.swift:7`
- SocialIcon: `Views/Social/SocialProfile.swift:25`
- SocialIconButton: `Views/Social/SocialProfile.swift:38`
- StatsRow: `Views/Shared/StatsLook.swift:62`
- StorageCategory: `Backend/Support/StorageBreakdown.swift:12`
- Toast.Item: `Views/Shared/Toast.swift:20`
- UIImage: `Views/Shared/HandIcons.swift:92`, `Views/Shared/HandIcons.swift:97`
- VersionRow: `Views/History/PlaylistHistoryView.swift:138`

### image (19 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:24`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Store/ImageStore.swift:58`
- ImageStore: `Backend/Store/ImageStore.swift:179`
- LongPressTip: `Views/Onboarding/Tips.swift:80`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:43`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:73`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:66`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:52`
- LyricsStarTip: `Views/Onboarding/Tips.swift:59`
- MiniBarTip: `Views/Onboarding/Tips.swift:15`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:22`
- ProfileQR: `Views/Social/SocialProfileCode.swift:7`
- QualityTip: `Views/Onboarding/Tips.swift:94`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:36`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:101`
- TipCard: `Views/Onboarding/Tips.swift:181`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:87`

### isCurrent (2 types)

- SongCover: `Core/Artwork/SongCover.swift:87`
- Work.Lane: `Backend/Support/Work.swift:34`

### keep (5 types)

- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:164`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:129`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:163`

### key (25 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:34`
- AlbumEditionKey: `Core/Library/AlbumEditionKey.swift:19`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:104`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:88`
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

### kind (13 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:29`
- AppDataRegistry.Change: `Backend/Store/AppDataRegistry.swift:23`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:82`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:41`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:90`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### limit (8 types)

- Activity: `Backend/Support/WorkActivity.swift:65`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:176`
- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:88`
- FreezeLog: `Debug/FreezeLog.swift:8`
- LibraryPinList: `Core/Library/LibraryPinList.swift:36`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:23`, `Core/Library/PlayHistoryList.swift:30`
- RecentSearches: `Backend/Search/RecentSearches.swift:7`
- ScreenSettle: `Core/Support/NamedScreen.swift:130`

### nonce (2 types)

- Lantern.Ask: `Backend/Support/Lantern+Device.swift:25`
- Lantern.Pass: `Backend/Support/Lantern.swift:21`

### note (6 types)

- Activity: `Backend/Support/WorkActivity.swift:136`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:142`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`

### queue (11 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:245`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:96`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Support/Work.swift:26`

### raised (2 types)

- Lantern.Mark: `Backend/Support/Lantern.swift:64`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:77`

### read (10 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:48`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/Store/SavedFolder.swift:45`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- Work.Lane: `Backend/Support/Work.swift:55`

### recent (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:70`
- ActivityFeed: `Backend/Support/WorkActivity.swift:244`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:16`

### refresh (7 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:263`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:35`
- Lantern: `Backend/Support/Lantern+Device.swift:93`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:124`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:296`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:27`

### remember (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:41`
- CreateService: `Backend/Create/CreateService.swift:266`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:114`
- Lantern: `Backend/Support/Lantern+Device.swift:177`
- LibraryWriter: `Backend/State/LibraryState.swift:66`

### resolved (4 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:99`, `Backend/Search/AlbumFactsStore.swift:103`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:9`
- DatabaseStore.LinkCache: `Backend/Library/DatabaseStore.swift:205`
- PrivateSymbol: `Backend/Support/PrivateSymbol.swift:20`

### restore (8 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:147`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:39`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:146`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Store.swift:139`

### rows (19 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:83`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:385`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:459`
- CacheBook: `Backend/Support/WorkActivity.swift:233`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:116`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:41`
- SearchService: `Backend/Search/SearchService.swift:27`
- Song: `Backend/Models/Models.swift:65`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### running (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:69`
- ActivityFeed: `Backend/Support/WorkActivity.swift:243`
- ImageStore: `Backend/Store/ImageStore.swift:208`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:116`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:143`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/Store/SavedFile.swift:94`
- SavedFolder: `Backend/Store/SavedFolder.swift:145`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:66`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### scan (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:71`
- ActivityFeed: `Backend/Support/WorkActivity.swift:245`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:56`

### scanFinished (2 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:72`
- ActivityFeed: `Backend/Support/WorkActivity.swift:246`

### sent (2 types)

- Lantern.Ask: `Backend/Support/Lantern+Device.swift:26`
- SongOutbox: `Views/Social/SongShareSheet.swift:256`

### share (4 types)

- BackroomCodeImage: `Views/Social/SocialProfileCode.swift:123`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:101`
- StatsShareBar: `Views/Shared/StatsLook.swift:105`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:30`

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

### started (4 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:58`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:79`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:143`

### status (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:9`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:6`
- ArtworkDownload.Answer: `Backend/Artwork/ArtworkDownload.swift:6`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### subject (2 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:31`
- ImageSource: `Backend/Store/ImageStore.swift:21`

### tag (2 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:30`
- SongCover: `Core/Artwork/SongCover.swift:96`

### take (2 types)

- ListenClock: `Core/Playback/ListenClock.swift:22`
- Work.Latch: `Backend/Support/Work.swift:16`

### time (18 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:37`
- ActivityRow: `Backend/Support/WorkActivity.swift:208`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:35`
- SocialListener: `Views/Social/SocialSample.swift:152`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:28`
- SocialReaction: `Views/Social/SocialSample.swift:47`
- SocialRecap: `Views/Social/SocialSample.swift:77`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:87`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:51`

### total (3 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:57`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:11`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`

### user (3 types)

- Lantern.Pass: `Backend/Support/Lantern.swift:16`
- SongComment: `Views/NowPlaying/SongComments.swift:5`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:57`

### value (15 types)

- LRUCache: `Backend/Store/LRUCache.swift:17`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/Store/SavedFile.swift:90`
- SavedFolder: `Backend/Store/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Store.swift:112`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Store.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Support/Work.swift:113`

### wait (2 types)

- CoverMisses: `Core/Artwork/SongCover.swift:144`
- Work.Latch: `Backend/Support/Work.swift:20`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:252`
- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:203`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryMirrors.swift:31`, `Backend/State/LibraryState.swift:42`, `Backend/State/LibraryState.swift:48`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:424`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:99`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:236`

### write (3 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:229`, `Backend/Store/AppDataRegistry.swift:289`
- StoreDisk: `Backend/Store/StoreDisk.swift:32`
- Work.Lane: `Backend/Support/Work.swift:38`
