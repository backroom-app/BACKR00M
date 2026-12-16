# Backend-Support

Folder `Backroom/Backend/Support`: 14 files, 31 types, 192 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Support (12), Backend-Create (6), Backend-SavedData (6), Backend-Library (4), Backend-Work (4), Core-Stats (3), Backend-Store (2), Core-Shared (2), Debug (2), Core-Store (1).

Its types are used from: Views-Settings (5), App (4), Backend-Artwork (3), Backend-Create (3), Backend-Library (3), Backend-Search (3), Backend-Store (3), Debug (3), Views-QueueTab (3), Backend-LastFM (2), Backend-Playback (2), Backend-SavedData (2), Backend-State (2), Views-Social (2), Backend-Albums (1), Backend-Clean (1), Backend-Downloads (1), Backend-Lyrics (1), Backend-Modules (1), Views-Album (1), Views-NowPlaying (1).

## Files

- `Backend/Support/BoundedFetch.swift`: BoundedFetch, BoundedFetch.Answer
- `Backend/Support/DebugSnapshot.swift`: DebugSnapshot
- `Backend/Support/DiskSpace.swift`: DiskSpace
- `Backend/Support/KeyWindow.swift`: UIApplication (extension)
- `Backend/Support/KeychainStore.swift`: KeychainStore, KeychainStore.KeyUnavailable
- `Backend/Support/Lantern+Device.swift`: Lantern (extension), Lantern.Ask
- `Backend/Support/Lantern+Shop.swift`: Lantern (extension), Lantern.Offer, LanternShop
- `Backend/Support/Lantern+Store.swift`: Lantern (extension)
- `Backend/Support/Lantern.swift`: Lantern, Lantern.Feature, Lantern.Mark, Lantern.Pass
- `Backend/Support/PrivateSymbol.swift`: PrivateSymbol
- `Backend/Support/PushDevices.swift`: PushDevices
- `Backend/Support/StorageBreakdown.swift`: AppStorageSizes, StorageBreakdown, StorageBreakdown.Row, StorageCategory
- `Backend/Support/WeeklyRecapNotifier.swift`: WeeklyRecapNotifier
- `Backend/Support/WorkActivity.swift`: Activity, Activity.Snapshot, ActivityFeed, ActivityItem, ActivityItem.Key, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow

## Types

### Activity (enum)

Declared: `Backend/Support/WorkActivity.swift:64`

Used by 9 files: `Backend/Albums/AlbumQuality.swift` 3, `Backend/Artwork/ImageStore.swift` 2, `Backend/Library/LibraryScanner.swift` 2, `Backend/Library/MediaLibrary.swift` 2, `Backend/Lyrics/LyricsService.swift` 1, `Backend/SavedData/SavedFile.swift` 2, `Backend/SavedData/SavedFolder.swift` 2, `Backend/State/LibraryState.swift` 1, `Backend/Store/Cache.swift` 2

Uses: ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, Locked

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

Uses: ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, Locked

- `var running: [ActivityItem]` (Backend/Support/WorkActivity.swift:69)
- `var recent: [ActivityItem]` (Backend/Support/WorkActivity.swift:70)
- `var scan: ActivityScan?` (Backend/Support/WorkActivity.swift:71)
- `var scanFinished: Date?` (Backend/Support/WorkActivity.swift:72)

### ActivityFeed (class)

Declared: `Backend/Support/WorkActivity.swift:240`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 4

Uses: Activity, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, Locked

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

Uses: Activity, ActivityFeed, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, Locked

- `let key: Key` (Backend/Support/WorkActivity.swift:34)
- `var detail: String?` (Backend/Support/WorkActivity.swift:35)
- `var count` (Backend/Support/WorkActivity.swift:36)
- `var time: Date` (Backend/Support/WorkActivity.swift:37)
- `func title(running: Bool) -> String` (Backend/Support/WorkActivity.swift:39)

### ActivityItem.Key (struct)

Declared: `Backend/Support/WorkActivity.swift:28`

Used by: not traced (another type has the same name).

Uses: Activity, ActivityFeed, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, Locked

- `let kind: ActivityKind` (Backend/Support/WorkActivity.swift:29)
- `let tag: String` (Backend/Support/WorkActivity.swift:30)
- `let subject: ActivitySubject` (Backend/Support/WorkActivity.swift:31)

### ActivityKind (enum)

Declared: `Backend/Support/WorkActivity.swift:4`

Used by: no other file.

Uses: Activity, ActivityFeed, ActivityItem, ActivityRow, ActivityScan, ActivitySubject, CacheBook, CacheRow, Locked

Cases: scan, cache, artwork, saving, library, lyrics

### ActivityRow (struct)

Declared: `Backend/Support/WorkActivity.swift:203`

Used by: no other file.

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityScan, ActivitySubject, CacheBook, CacheRow, Locked

- `var id: String` (Backend/Support/WorkActivity.swift:204)
- `let title: String` (Backend/Support/WorkActivity.swift:205)
- `var detail: String?` (Backend/Support/WorkActivity.swift:206)
- `var count: Int` (Backend/Support/WorkActivity.swift:207)
- `var time: Date` (Backend/Support/WorkActivity.swift:208)

### ActivityScan (struct)

Declared: `Backend/Support/WorkActivity.swift:52`

Used by: no other file.

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivitySubject, CacheBook, CacheRow, Locked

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

Used by 2 files: `Backend/Artwork/ImageStore.swift` 1, `Backend/State/LibraryState.swift` 1

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, CacheBook, CacheRow, Locked

Cases: text, url, artwork

- `var text: String` (Backend/Support/WorkActivity.swift:13)

### AppStorageSizes (enum)

Declared: `Backend/Support/StorageBreakdown.swift:102`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 3

Uses: DiskSpace, LibraryScanner, StorageBreakdown, StorageCategory, Store, StorePolicy, Work

- `static var cached: StorageBreakdown?` (Backend/Support/StorageBreakdown.swift:113)
- `static func current(remeasure: Bool = false) async -> StorageBreakdown?` (Backend/Support/StorageBreakdown.swift:117)

### BoundedFetch (enum)

Declared: `Backend/Support/BoundedFetch.swift:3`

Used by 3 files: `Backend/Artwork/ArtworkDownload.swift` 1, `Backend/Playback/RangedDownload.swift` 1, `Backend/Search/ArtistPhotos.swift` 1

Uses: BoundedIntake, Locked

- `static func data(for request: URLRequest, limit: Int) async -> Data?` (Backend/Support/BoundedFetch.swift:10)
- `static func answer(for request: URLRequest, limit: Int, onlyTooBigRefused: Bool, within: TimeInterval? = nil) async -> Answer` (Backend/Support/BoundedFetch.swift:14)

### BoundedFetch.Answer (struct)

Declared: `Backend/Support/BoundedFetch.swift:4`

Used by: not traced (another type has the same name).

Uses: BoundedIntake, Locked

- `let outcome: BoundedIntake.Outcome` (Backend/Support/BoundedFetch.swift:5)
- `let status: Int?` (Backend/Support/BoundedFetch.swift:6)
- `let contentRange: String?` (Backend/Support/BoundedFetch.swift:7)

### CacheBook (enum)

Declared: `Backend/Support/WorkActivity.swift:220`

Used by 1 files: `Backend/Store/Cache.swift` 2

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheRow, Locked

- `static func add(_ owner: AnyObject, _ row: () -> CacheRow)` (Backend/Support/WorkActivity.swift:228)
- `static var rows: [CacheRow]` (Backend/Support/WorkActivity.swift:233)

### CacheRow (struct)

Declared: `Backend/Support/WorkActivity.swift:211`

Used by 1 files: `Backend/Store/Cache.swift` 4

Uses: Activity, ActivityFeed, ActivityItem, ActivityKind, ActivityRow, ActivityScan, ActivitySubject, CacheBook, Locked

- `var id: String` (Backend/Support/WorkActivity.swift:212)
- `let name: String` (Backend/Support/WorkActivity.swift:213)
- `let entries: Int` (Backend/Support/WorkActivity.swift:214)
- `let hits: Int` (Backend/Support/WorkActivity.swift:215)
- `let misses: Int` (Backend/Support/WorkActivity.swift:216)

### DebugSnapshot (enum)

Declared: `Backend/Support/DebugSnapshot.swift:4`

Used by 3 files: `Debug/LaunchHooks.swift` 1, `Debug/ScreenPictures.swift` 1, `Views/Album/AlbumDetailView+Header.swift` 1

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

Declared: `Backend/Support/Lantern.swift:8`; extended: `Backend/Support/Lantern+Device.swift:3`, `Backend/Support/Lantern+Shop.swift:5`, `Backend/Support/Lantern+Store.swift:4`

Used by 6 files: `App/BackroomApp.swift` 1, `App/ContentView.swift` 1, `Backend/Clean/CleanLibrary.swift` 2, `Backend/Create/CreateService.swift` 3, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/UnlockSheet.swift` 5

Uses: CreateService, CreateService.APIError, KeychainStore, LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, LanternShop, Notice, SafeLog, TouchLog

- `static let leftoverAccounts` (Backend/Support/Lantern+Device.swift:14)
- `static let askGap: TimeInterval` (Backend/Support/Lantern+Device.swift:16)
- `static let longestAskGap: TimeInterval` (Backend/Support/Lantern+Device.swift:17)
- `static let quietAfterNone: TimeInterval` (Backend/Support/Lantern+Device.swift:18)
- `static let renewAfter: TimeInterval` (Backend/Support/Lantern+Device.swift:19)
- `static let renewBeforeEnd: TimeInterval` (Backend/Support/Lantern+Device.swift:20)
- `static let refusedAgainAfter: TimeInterval` (Backend/Support/Lantern+Device.swift:21)
- `static let refusedKept` (Backend/Support/Lantern+Device.swift:22)
- `static let freshWithin: TimeInterval` (Backend/Support/Lantern+Device.swift:23)
- `static var gap: TimeInterval` (Backend/Support/Lantern+Device.swift:44)
- `static func allows(_ feature: Feature) -> Bool` (Backend/Support/Lantern+Device.swift:49)
- `static func start()` (Backend/Support/Lantern+Device.swift:68)
- `static func refresh(force: Bool = false) async` (Backend/Support/Lantern+Device.swift:119)
- `static func keep(_ token: String?, for user: String, asked: Ask? = nil)` (Backend/Support/Lantern+Device.swift:161)
- `static func forget()` (Backend/Support/Lantern+Device.swift:189)
- `static func endQuiet()` (Backend/Support/Lantern+Device.swift:196)
- `static func refusedLately(_ id: UInt64, for user: String) -> Bool` (Backend/Support/Lantern+Device.swift:204)
- `static func remember(refused id: UInt64, for user: String)` (Backend/Support/Lantern+Device.swift:209)
- `static func device() -> String?` (Backend/Support/Lantern+Device.swift:235)
- `static func sinceBoot() -> TimeInterval` (Backend/Support/Lantern+Device.swift:248)
- `static func bootTime() -> TimeInterval` (Backend/Support/Lantern+Device.swift:256)
- `static func currentBootID() -> String?` (Backend/Support/Lantern+Device.swift:268)
- `static let plans: [String: LanternPlan]` (Backend/Support/Lantern+Store.swift:5)
- `static var productIDs: Set<String>` (Backend/Support/Lantern+Store.swift:11)
- `private(set) static var claimsSent` (Backend/Support/Lantern+Store.swift:17)
- `private(set) static var claimsOpen` (Backend/Support/Lantern+Store.swift:18)
- `static var claimsWaiting: Bool` (Backend/Support/Lantern+Store.swift:21)
- `static func products() async throws -> [Product]` (Backend/Support/Lantern+Store.swift:25)
- `static func buy(_ product: Product) async throws -> Bool` (Backend/Support/Lantern+Store.swift:31)
- `static func buying(_ product: Product) async -> LanternBuy` (Backend/Support/Lantern+Store.swift:40)
- `static func restore() async throws` (Backend/Support/Lantern+Store.swift:61)
- `static func listen()` (Backend/Support/Lantern+Store.swift:77)
- `static func claimWaiting() async` (Backend/Support/Lantern+Store.swift:87)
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
- `static func bootID(kernel text: [CChar]) -> String?` (Backend/Support/Lantern.swift:143)
- `static func deviceHash(_ installID: Data) -> String` (Backend/Support/Lantern.swift:149)
- `static func unpadded<Text: StringProtocol>(_ text: Text) -> Data?` (Backend/Support/Lantern.swift:155)

### Lantern.Ask (struct)

Declared: `Backend/Support/Lantern+Device.swift:25`

Used by 2 files: `Backend/Search/AppleStoreLookup.swift` 3, `Backend/Support/Lantern+Store.swift` 1

Uses: CreateService, CreateService.APIError, KeychainStore, Lantern.Feature, Lantern.Mark, TouchLog

- `let nonce` (Backend/Support/Lantern+Device.swift:26)
- `let sent` (Backend/Support/Lantern+Device.swift:27)
- `var answeredInTime: Bool` (Backend/Support/Lantern+Device.swift:29)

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

### Lantern.Offer (struct)

Declared: `Backend/Support/Lantern+Shop.swift:6`

Used by 1 files: `Views/Settings/UnlockSheet.swift` 2

Uses: LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, LanternShop, Notice, SafeLog

- `let plan: LanternPlan` (Backend/Support/Lantern+Shop.swift:7)
- `let name: String` (Backend/Support/Lantern+Shop.swift:8)
- `let detail: String` (Backend/Support/Lantern+Shop.swift:9)
- `let price: String` (Backend/Support/Lantern+Shop.swift:10)
- `let amount: Decimal` (Backend/Support/Lantern+Shop.swift:11)
- `let perMonth: String` (Backend/Support/Lantern+Shop.swift:12)
- `let freeDays: Int?` (Backend/Support/Lantern+Shop.swift:13)
- `var id: String` (Backend/Support/Lantern+Shop.swift:14)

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

### LanternShop (class)

Declared: `Backend/Support/Lantern+Shop.swift:19`

Used by 2 files: `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/UnlockSheet.swift` 1

Uses: Lantern, Lantern.Offer, LanternAsk, LanternBuy, LanternHeld, LanternHolds, LanternOfferText, LanternPeriod, LanternPlan, Notice, SafeLog

- `static let shared` (Backend/Support/Lantern+Shop.swift:20)
- `private(set) var offers: [Lantern.Offer]` (Backend/Support/Lantern+Shop.swift:22)
- `private(set) var group` (Backend/Support/Lantern+Shop.swift:23)
- `private(set) var failed` (Backend/Support/Lantern+Shop.swift:24)
- `private(set) var holdsLive` (Backend/Support/Lantern+Shop.swift:25)
- `private(set) var changes` (Backend/Support/Lantern+Shop.swift:26)
- `func offer(_ plan: LanternPlan) -> Lantern.Offer?` (Backend/Support/Lantern+Shop.swift:32)
- `func changed()` (Backend/Support/Lantern+Shop.swift:36)
- `func load() async` (Backend/Support/Lantern+Shop.swift:40)
- `func buy(_ plan: LanternPlan) async -> LanternBuy` (Backend/Support/Lantern+Shop.swift:60)
- `func restore() async -> Notice?` (Backend/Support/Lantern+Shop.swift:68)
- `func manage() async` (Backend/Support/Lantern+Shop.swift:81)

### PrivateSymbol (enum)

Declared: `Backend/Support/PrivateSymbol.swift:3`; extended: `Debug/HiddenNamesLog.swift:3`

Used by 2 files: `App/BackroomApp.swift` 1, `Views/NowPlaying/NativeBackdrop.swift` 10

Uses: TouchLog

Cases: backdropViewConformance, backdropViewInit, backdropViewMetadata, backdropViewDescriptor, backdropIntensity, backdropIntensityOpaqueType, linearGradientInit, gradientStopInit, gradientStopsInit, gradientColorsInit, uiEnhancedLandscapeEnabled

- `static let deviceOnly: Set<PrivateSymbol>` (Backend/Support/PrivateSymbol.swift:16)
- `var isPresent: Bool` (Backend/Support/PrivateSymbol.swift:18)
- `func resolved<Result>(_ use: (UnsafeMutableRawPointer) -> Result, absent: Result) -> Result` (Backend/Support/PrivateSymbol.swift:20)
- `static func logPresence()` (Debug/HiddenNamesLog.swift:4)

### PushDevices (enum)

Declared: `Backend/Support/PushDevices.swift:6`

Used by 2 files: `App/BackroomAppDelegate.swift` 3, `Backend/Create/CreateService.swift` 2

Uses: CreateService, PushRules, SafeLog, TouchLog

- `private(set) static var token: String?` (Backend/Support/PushDevices.swift:7)
- `static var sandbox: Bool` (Backend/Support/PushDevices.swift:9)
- `static func start()` (Backend/Support/PushDevices.swift:18)
- `static func registered(_ deviceToken: Data)` (Backend/Support/PushDevices.swift:23)
- `static func failed(_ error: Error)` (Backend/Support/PushDevices.swift:36)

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

### WeeklyRecapNotifier (enum)

Declared: `Backend/Support/WeeklyRecapNotifier.swift:4`

Used by 2 files: `Views/Social/PastRecapSync.swift` 1, `Views/Social/SocialInbox.swift` 4

Uses: AppDataRegistry, CreateService, DatabaseStore, PastRecap, PastRecaps, SavedFile, WeeklyRecapNotice

- `static let pastFile` (Backend/Support/WeeklyRecapNotifier.swift:5)
- `static var past: [PastRecap]` (Backend/Support/WeeklyRecapNotifier.swift:10)
- `static func remember(_ recap: PastRecap)` (Backend/Support/WeeklyRecapNotifier.swift:12)
- `static func sync() async` (Backend/Support/WeeklyRecapNotifier.swift:17)
- `static func schedule(started: Date) async` (Backend/Support/WeeklyRecapNotifier.swift:26)

## Extensions here of types from elsewhere

### UIApplication (a system type)

Extended in: `Backend/Support/KeyWindow.swift:3`

- `var appKeyWindow: UIWindow?` (Backend/Support/KeyWindow.swift:4)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (9 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:38`
- CacheBook: `Backend/Support/WorkActivity.swift:228`
- CommentOutbox: `Core/Comments/CommentWire.swift:253`
- PlayArt.Cover: `Core/History/PlayArt.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`
- TrailStore: `Backend/History/TrailStore.swift:27`

### allows (4 types)

- Lantern: `Backend/Support/Lantern+Device.swift:49`
- LanternAsk: `Core/Support/LanternOffer.swift:59`
- ModuleHosts: `Core/Modules/ModuleHosts.swift:45`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:67`

### answer (4 types)

- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:130`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:14`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:19`
- Store: `Backend/Store/Cache.swift:123`

### at (21 types)

- ChatLine: `Core/Models/ChatThreads.swift:30`
- HistoryStore.UndoOffer: `Backend/History/HistoryStore.swift:16`
- InboxEvent: `Core/Models/InboxGroups.swift:12`
- InboxNotice: `Core/Models/InboxNotices.swift:42`
- ItemDelta.Insert: `Core/History/HistoryModels.swift:14`
- Lantern.Mark: `Backend/Support/Lantern.swift:53`
- LibraryOperation: `Core/History/HistoryModels.swift:94`
- LoadingRing.Light: `Core/Shared/LoadingRing.swift:16`
- NamedSnapshot: `Core/History/HistoryModels.swift:109`
- NetworkVisit: `Core/History/NetworkLedger.swift:8`
- PagerArrows: `Core/Album/AlbumShelf.swift:26`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:80`
- RevisionHeader: `Core/History/HistoryModels.swift:65`
- SessionPlace: `Core/History/ListeningSession.swift:25`
- SessionPlay: `Core/History/ListeningSession.swift:17`
- SocialReport: `Core/Models/SocialReport.swift:21`
- SpeedTick: `Views/History/HistoryMapPieces.swift:300`
- SpeedingMark: `Core/History/Speeding.swift:4`
- TrailFix: `Core/History/TrailFilter.swift:15`
- TrailPoint: `Core/History/TrailFilter.swift:6`
- UndoLink: `Core/History/HistoryModels.swift:122`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:113`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:249`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:141`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### bootID (2 types)

- Lantern: `Backend/Support/Lantern.swift:137`, `Backend/Support/Lantern.swift:143`
- Lantern.Mark: `Backend/Support/Lantern.swift:28`

### buy (2 types)

- Lantern: `Backend/Support/Lantern+Store.swift:31`
- LanternShop: `Backend/Support/Lantern+Shop.swift:60`

### cached (10 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:152`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:861`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:20`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:40`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:142`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Cache.swift:96`

### category (2 types)

- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:61`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:28`

### changed (3 types)

- LanternShop: `Backend/Support/Lantern+Shop.swift:36`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:113`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:112`

### changes (6 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:211`, `Backend/SavedData/AppDataRegistry.swift:288`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:115`
- LanternShop: `Backend/Support/Lantern+Shop.swift:26`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`
- ModuleReview: `Core/Modules/ModuleReview.swift:13`

### check (2 types)

- Lantern: `Backend/Support/Lantern.swift:85`
- SameRecording: `Backend/Albums/AlbumVersions.swift:180`

### count (20 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- ImportWindow: `Core/Import/ImportWindow.swift:6`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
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
- ModuleMoves: `Core/Modules/ModuleMoves.swift:40`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:71`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### data (5 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:4`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:10`
- BoundedIntake.Outcome: `Core/Shared/BoundedIntake.swift:72`
- FileDefaults: `Backend/Settings/FileDefaults.swift:67`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:7`

### delete (5 types)

- CommentsService: `Backend/Comments/CommentsService.swift:116`
- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:299`

### detail (14 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:206`
- ActivityScan: `Backend/Support/WorkActivity.swift:61`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:9`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:89`
- SongCommentMatchPicker: `Views/NowPlaying/SongCommentsViews.swift:231`
- StatsRow: `Views/Shared/StatsLook.swift:66`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:26`

### device (3 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:53`
- Lantern: `Backend/Support/Lantern+Device.swift:235`
- Lantern.Pass: `Backend/Support/Lantern.swift:17`

### done (2 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:56`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:88`

### end (13 types)

- Activity: `Backend/Support/WorkActivity.swift:124`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- MapScrub: `Core/History/MapSpan.swift:35`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:316`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### entries (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:4`
- CacheRow: `Backend/Support/WorkActivity.swift:214`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:684`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:31`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:12`
- SoundCloudLibrary.PlaylistObject: `Core/Import/WebSession/SoundCloudLibrary.swift:21`
- ZIPDirectory: `Core/Library/ZIPDirectory.swift:24`

### expires (2 types)

- Lantern.Pass: `Backend/Support/Lantern.swift:20`
- LanternHeld: `Core/Support/LanternOffer.swift:17`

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

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:53`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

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

### free (2 types)

- DiskSpace: `Backend/Support/DiskSpace.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:35`

### freeDays (2 types)

- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:13`
- LanternOfferText: `Core/Support/LanternOffer.swift:90`

### gap (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:16`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:324`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:19`
- Lantern: `Backend/Support/Lantern+Device.swift:44`
- MediaGrid: `Views/Library/LibraryListsView.swift:5`
- PageCard: `Views/Shared/SwipePager.swift:286`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:4`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:87`

### group (9 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LanternShop: `Backend/Support/Lantern+Shop.swift:23`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:554`
- PlaySessions: `Core/History/PlaySessions.swift:63`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### hits (5 types)

- CacheRow: `Backend/Support/WorkActivity.swift:215`
- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:89`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:43`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:8`
- SearchService.Section: `Backend/Search/SearchService.swift:14`

### icon (20 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:155`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:153`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:194`
- ChangeCover: `Views/History/LibraryChangesView.swift:401`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:136`
- FilterPill: `Views/History/SessionsHeader.swift:56`
- FriendSymbol: `Views/Social/SocialProfile.swift:6`
- HistorySongAction: `Views/History/HistorySongSection.swift:25`
- HistorySongMark: `Views/History/HistorySongSection.swift:9`
- LibraryChangesView: `Views/History/LibraryChangesView.swift:209`
- ModuleRole: `Backend/Modules/ModuleRoles.swift:7`
- PagerArrow: `Views/Shared/PagerArrow.swift:4`
- SocialIcon: `Views/Social/SocialProfile.swift:25`
- SocialIconButton: `Views/Social/SocialProfile.swift:38`
- SongSwipeAdd: `Views/Shared/ToolbarChrome.swift:56`
- StatsRow: `Views/Shared/StatsLook.swift:64`
- StorageCategory: `Backend/Support/StorageBreakdown.swift:12`
- Toast.Item: `Views/Shared/Toast.swift:20`
- UIImage: `Views/Shared/HandIcons.swift:93`, `Views/Shared/HandIcons.swift:98`
- VersionRow: `Views/History/PlaylistHistoryView.swift:138`

### image (20 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:22`
- Covers: `Backend/Artwork/Covers.swift:43`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Artwork/ImageStore.swift:60`
- ImageStore: `Backend/Artwork/ImageStore.swift:146`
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

### keep (8 types)

- Covers: `Backend/Artwork/Covers.swift:184`, `Backend/Artwork/Covers.swift:192`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:167`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:161`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:164`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### kind (23 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:29`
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
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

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

### listen (2 types)

- Lantern: `Backend/Support/Lantern+Store.swift:77`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:59`

### load (18 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LanternShop: `Backend/Support/Lantern+Shop.swift:40`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### nonce (2 types)

- Lantern.Ask: `Backend/Support/Lantern+Device.swift:26`
- Lantern.Pass: `Backend/Support/Lantern.swift:21`

### note (8 types)

- Activity: `Backend/Support/WorkActivity.swift:136`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:111`
- DescriptionSource: `Core/Search/DescriptionSource.swift:23`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`
- WebImportSite: `Core/Import/LibraryImportFile.swift:47`

### offer (2 types)

- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:192`, `Views/Album/AlbumActionMenu.swift:196`
- LanternShop: `Backend/Support/Lantern+Shop.swift:32`

### outcome (5 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:8`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:5`
- CommentOutbox: `Core/Comments/CommentWire.swift:274`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:46`
- LyricsService: `Backend/Lyrics/LyricsService.swift:40`

### plan (8 types)

- CleanMapJoin: `Core/Clean/CleanPlan.swift:37`
- CleanPlanner: `Core/Clean/CleanPlan.swift:47`
- CleanPrune: `Core/Clean/CleanPlan.swift:151`
- DefaultModules: `Core/Modules/DefaultModules.swift:43`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:7`
- LanternHeld: `Core/Support/LanternOffer.swift:16`
- ScanDiff: `Core/Library/ScanDiff.swift:15`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:16`

### raised (2 types)

- Lantern.Mark: `Backend/Support/Lantern.swift:64`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:56`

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

### recent (4 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:70`
- ActivityFeed: `Backend/Support/WorkActivity.swift:244`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:16`
- NetworkActivityView: `Views/History/HistoryMapPieces.swift:295`

### refresh (7 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:263`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:40`
- Lantern: `Backend/Support/Lantern+Device.swift:119`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:124`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:298`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:19`

### remember (7 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:39`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:66`
- CreateService: `Backend/Create/CreateService.swift:269`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:128`
- Lantern: `Backend/Support/Lantern+Device.swift:209`
- LibraryWriter: `Backend/State/LibraryState.swift:40`
- WeeklyRecapNotifier: `Backend/Support/WeeklyRecapNotifier.swift:12`

### resolved (4 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:102`, `Backend/Search/AlbumFactsStore.swift:106`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:9`
- PrivateSymbol: `Backend/Support/PrivateSymbol.swift:20`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:6`

### restore (9 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:146`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:61`
- LanternShop: `Backend/Support/Lantern+Shop.swift:68`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:159`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Cache.swift:143`

### rows (22 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:82`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:399`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:473`
- CacheBook: `Backend/Support/WorkActivity.swift:233`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- CommentNoticeSamples: `Views/Social/CommentNoticeRows.swift:71`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:182`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:50`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:66`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### running (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:69`
- ActivityFeed: `Backend/Support/WorkActivity.swift:243`
- ImageStore: `Backend/Artwork/ImageStore.swift:187`

### sandbox (2 types)

- PushDevices: `Backend/Support/PushDevices.swift:9`
- PushRules: `Core/Support/PushRules.swift:19`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:103`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:142`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/SavedData/SavedFile.swift:94`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:145`

### saved (11 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:24`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:53`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:165`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:21`

### scan (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:71`
- ActivityFeed: `Backend/Support/WorkActivity.swift:245`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:54`

### scanFinished (2 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:72`
- ActivityFeed: `Backend/Support/WorkActivity.swift:246`

### sent (3 types)

- Lantern.Ask: `Backend/Support/Lantern+Device.swift:27`
- SocialReport: `Core/Models/SocialReport.swift:22`
- SongOutbox: `Views/Social/SongShareSheet.swift:244`

### share (5 types)

- BackroomCodeImage: `Views/Social/SocialProfileCode.swift:123`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:101`
- MapBubble: `Core/History/MapBubble.swift:29`
- StatsShareBar: `Views/Shared/StatsLook.swift:107`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:30`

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

### started (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:58`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:74`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- ImportWindow: `Core/Import/ImportWindow.swift:8`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:73`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:156`

### status (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:12`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CommentRow: `Core/Comments/CommentWire.swift:84`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:257`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### subject (6 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:31`
- ImageSource: `Backend/Artwork/ImageStore.swift:22`
- InboxEvent: `Core/Models/InboxGroups.swift:10`
- InboxGroup: `Core/Models/InboxGroups.swift:17`
- SocialReport: `Core/Models/SocialReport.swift:19`
- SocialReportMenu: `Views/Social/SocialReportStore.swift:56`

### tag (2 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:30`
- SongCover: `Core/Artwork/SongCover.swift:113`

### time (23 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:37`
- ActivityRow: `Backend/Support/WorkActivity.swift:208`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:14`
- ChatLine: `Core/Models/ChatThreads.swift:31`
- ChatSummary: `Core/Models/ChatThreads.swift:41`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:29`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:937`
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

### token (2 types)

- PushDevices: `Backend/Support/PushDevices.swift:7`
- SongCommentFocus: `Views/NowPlaying/SongComments.swift:73`

### total (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:57`
- LibraryImport: `Core/Library/LibraryArchive.swift:35`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:12`
- NetworkLedger: `Core/History/NetworkLedger.swift:68`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:11`

### user (4 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:34`
- Lantern.Pass: `Backend/Support/Lantern.swift:16`
- SongComment: `Views/NowPlaying/SongComments.swift:5`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:67`

### verified (3 types)

- Lantern: `Backend/Support/Lantern.swift:90`
- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:105`
- ModuleReview: `Core/Modules/ModuleReview.swift:11`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:252`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:204`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryState.swift:16`, `Backend/State/LibraryState.swift:22`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:471`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:99`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:235`
