# Backend-Store

Folder `Backroom/Backend/Store`: 10 files, 32 types, 154 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Support (13), Backend-Library (4), Core-Shared (4), Core-Store (3), Debug (3), Backend-Artwork (1), Core-Artwork (1), Core-Library (1), Core-Search (1).

Its types are used from: Backend-Artwork (22), Backend-Library (21), Backend-Search (20), Backend-Playback (11), Backend-Support (10), Backend-Lyrics (7), Views-Artist (7), Backend-History (6), Backend-Albums (4), Debug (4), Views-NowPlaying (4), Backend-Settings (3), Backend-Create (2), Backend-Modules (2), Backend-State (2), App (1), Backend-Clean (1), Backend-LastFM (1), Views-Album (1), Views-Library (1), Views-Shared (1).

## Files

- `Backend/Store/AppDataRegistry.swift`: AppDataFile, AppDataRegistry, AppDataRegistry.Change, AppDataRegistry.Kind
- `Backend/Store/Cache.swift`: Store, StoreGone, StoreKey, StoreLoad, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, String (extension)
- `Backend/Store/CredentialsFile.swift`: CredentialsFile
- `Backend/Store/ImageStore.swift`: ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, ImageStore (extension), ImageVariant
- `Backend/Store/LRUCache.swift`: LRUCache
- `Backend/Store/LibraryFirstScreen.swift`: LibraryFirstScreen, LibraryFirstScreen.Tile
- `Backend/Store/Locked.swift`: Locked
- `Backend/Store/SavedFile.swift`: SavedFile, SavedFile (extension), SavedFileFormat, SavedFileFormat (extension), SavedFileUnreadable, SavedFiles, SavedMoveLog
- `Backend/Store/SavedFolder.swift`: SavedFolder, SavedFolder.Read
- `Backend/Store/StoreDisk.swift`: StoreDisk

## Types

### AppDataFile (protocol)

Declared: `Backend/Store/AppDataRegistry.swift:3`

Used by 2 files: `Backend/Library/DatabaseStore.swift` 1, `Backend/Store/SavedFile.swift` 1

Uses: AppDataRegistry, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `func reloadFromDisk()` (Backend/Store/AppDataRegistry.swift:4)

### AppDataRegistry (class)

Declared: `Backend/Store/AppDataRegistry.swift:7`

Used by 6 files: `App/BackroomApp.swift` 6, `Backend/History/HistoryStore.swift` 1, `Backend/Library/DatabaseStore.swift` 2, `Backend/Library/LibraryScanner.swift` 1, `Backend/Store/SavedFile.swift` 3, `Backend/Support/KeychainStore.swift` 1

Uses: AppDataFile, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `static let tracked: [String]` (Backend/Store/AppDataRegistry.swift:8)
- `static let live` (Backend/Store/AppDataRegistry.swift:17)
- `let folder: URL` (Backend/Store/AppDataRegistry.swift:73)
- `let tracked: [String]` (Backend/Store/AppDataRegistry.swift:74)
- `init(folder: URL, outsideFiles: URL, tracked: [String] = AppDataRegistry.tracked)` (Backend/Store/AppDataRegistry.swift:78)
- `func backupURL(_ name: String) -> URL` (Backend/Store/AppDataRegistry.swift:86)
- `func isTracked(_ url: URL) -> Bool` (Backend/Store/AppDataRegistry.swift:90)
- `func fileURL(_ name: String) -> URL` (Backend/Store/AppDataRegistry.swift:94)
- `var hasManifest: Bool` (Backend/Store/AppDataRegistry.swift:96)
- `func watch(_ file: any AppDataFile, as name: String)` (Backend/Store/AppDataRegistry.swift:203)
- `func changes() -> [Change]` (Backend/Store/AppDataRegistry.swift:210)
- `func snapshot()` (Backend/Store/AppDataRegistry.swift:214)
- `func write(_ data: Data, to url: URL) throws` (Backend/Store/AppDataRegistry.swift:229)
- `func whenAnswered(_ body: () -> Void)` (Backend/Store/AppDataRegistry.swift:246)
- `func revert(_ name: String) -> Bool` (Backend/Store/AppDataRegistry.swift:257)
- `static var hasManifest: Bool` (Backend/Store/AppDataRegistry.swift:284)
- `static func backupURL(_ name: String) -> URL` (Backend/Store/AppDataRegistry.swift:285)
- `static func isTracked(_ url: URL) -> Bool` (Backend/Store/AppDataRegistry.swift:286)
- `static func changes() -> [Change]` (Backend/Store/AppDataRegistry.swift:287)
- `static func snapshot()` (Backend/Store/AppDataRegistry.swift:288)
- `static func write(_ data: Data, to url: URL) throws` (Backend/Store/AppDataRegistry.swift:289)
- `static func revert(_ name: String) -> Bool` (Backend/Store/AppDataRegistry.swift:291)

### AppDataRegistry.Change (struct)

Declared: `Backend/Store/AppDataRegistry.swift:23`

Used by: not traced (another type has the same name).

Uses: AppDataFile, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `let name: String` (Backend/Store/AppDataRegistry.swift:23)
- `let kind: Kind` (Backend/Store/AppDataRegistry.swift:23)

### AppDataRegistry.Kind (enum)

Declared: `Backend/Store/AppDataRegistry.swift:22`

Used by: not traced (another type has the same name).

Uses: AppDataFile, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

Cases: deleted, modified

### CredentialsFile (enum)

Declared: `Backend/Store/CredentialsFile.swift:4`

Used by 1 files: `Backend/Support/KeychainStore.swift` 6

Uses: SavedFileFormat, SavedFileUnreadable, StableJSON

- `static let name` (Backend/Store/CredentialsFile.swift:5)
- `static func format(key: () throws -> CryptoKit.SymmetricKey) -> SavedFileFormat<[String: String]>` (Backend/Store/CredentialsFile.swift:7)
- `static func format(key: () throws -> CryptoKit.SymmetricKey, nonce: CryptoKit.AES.GCM.Nonce) -> SavedFileFormat<[String: String]>` (Backend/Store/CredentialsFile.swift:12)

### ImageKey (struct)

Declared: `Backend/Store/ImageStore.swift:39`

Used by 5 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 3, `Backend/Playback/NowPlayingArtwork.swift` 2, `Views/Artist/OnlineArtistView.swift` 2, `Views/NowPlaying/AppleBackdropView.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let source: ImageSource` (Backend/Store/ImageStore.swift:40)
- `let pixels: Int` (Backend/Store/ImageStore.swift:41)
- `let variant: ImageVariant` (Backend/Store/ImageStore.swift:42)

### ImageOrigin (enum)

Declared: `Backend/Store/ImageStore.swift:67`

Used by 1 files: `Backend/Playback/NowPlayingArtwork.swift` 1

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

Cases: disk, decode

- `var shown: String` (Backend/Store/ImageStore.swift:70)

### ImagePayload (struct)

Declared: `Backend/Store/ImageStore.swift:45`

Used by 6 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 4, `Backend/Playback/NowPlayingArtwork.swift` 2, `Views/Artist/OnlineArtistView.swift` 1, `Views/NowPlaying/AppleBackdropView.swift` 1, `Views/Shared/ArtworkView.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let object: AnyObject` (Backend/Store/ImageStore.swift:46)
- `let cost: Int` (Backend/Store/ImageStore.swift:47)
- `init(_ image: UIImage)` (Backend/Store/ImageStore.swift:49)
- `init(object: AnyObject, cost: Int)` (Backend/Store/ImageStore.swift:54)
- `var image: UIImage?` (Backend/Store/ImageStore.swift:59)
- `static func cost(of image: UIImage) -> Int` (Backend/Store/ImageStore.swift:61)

### ImageResult (struct)

Declared: `Backend/Store/ImageStore.swift:78`

Used by 4 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 2, `Backend/Playback/NowPlayingArtwork.swift` 2, `Views/Artist/OnlineArtistView.swift` 1

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let payload: ImagePayload` (Backend/Store/ImageStore.swift:79)
- `let origin: ImageOrigin` (Backend/Store/ImageStore.swift:80)
- `init(_ payload: ImagePayload, from origin: ImageOrigin)` (Backend/Store/ImageStore.swift:82)

### ImageSource (enum)

Declared: `Backend/Store/ImageStore.swift:4`

Used by 4 files: `Backend/Artwork/ArtworkCache.swift` 1, `Backend/Artwork/Covers.swift` 2, `Backend/Playback/NowPlayingArtwork.swift` 2, `Views/Artist/OnlineArtistView.swift` 1

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageStore, ImageVariant, Locked, TouchLog, Work

Cases: file, remote, id

- `init(_ url: URL)` (Backend/Store/ImageStore.swift:9)
- `var label: String` (Backend/Store/ImageStore.swift:13)
- `var subject: ActivitySubject` (Backend/Store/ImageStore.swift:21)

### ImageStore (class)

Declared: `Backend/Store/ImageStore.swift:88`; extended: `Backend/Store/ImageStore.swift:291`

Used by 15 files: `Backend/Artwork/ArtworkCache.swift` 8, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/Covers.swift` 12, `Backend/Artwork/LyricVideoRenderer.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 4, `Backend/Create/OwnAvatar.swift` 1, `Backend/Library/CoverColors.swift` 1, `Backend/Library/LibraryScanner.swift` 1, `Backend/Playback/NowPlayingArtwork.swift` 6, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/SearchProvider.swift` 1, `Backend/Support/WorkActivity.swift` 1, `Views/Album/AlbumEditPanel.swift` 3, `Views/Artist/OnlineArtistView.swift` 4, `Views/NowPlaying/AppleBackdropView.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageVariant, Locked, TouchLog, Work

- `static let shared` (Backend/Store/ImageStore.swift:89)
- `init(costLimit: Int)` (Backend/Store/ImageStore.swift:161)
- `func cached(_ key: ImageKey) -> ImagePayload?` (Backend/Store/ImageStore.swift:169)
- `var row: CacheRow` (Backend/Store/ImageStore.swift:176)
- `func image(_ key: ImageKey) -> UIImage?` (Backend/Store/ImageStore.swift:180)
- `func largest(_ source: ImageSource, _ variant: ImageVariant) -> (pixels: Int, payload: ImagePayload)?` (Backend/Store/ImageStore.swift:184)
- `func reusable(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> ImagePayload?` (Backend/Store/ImageStore.swift:193)
- `func largestPixels(_ source: ImageSource, _ variant: ImageVariant) -> Int?` (Backend/Store/ImageStore.swift:201)
- `func isLoading(_ key: ImageKey) -> Bool` (Backend/Store/ImageStore.swift:205)
- `func running(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>?` (Backend/Store/ImageStore.swift:209)
- `func runningAny(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>?` (Backend/Store/ImageStore.swift:216)
- `func put(_ payload: ImagePayload, for key: ImageKey)` (Backend/Store/ImageStore.swift:222)
- `func remove(_ source: ImageSource)` (Backend/Store/ImageStore.swift:227)
- `func load(_ key: ImageKey, priority: TaskPriority = .userInitiated, _ work: () async -> ImageResult?) async -> ImagePayload?` (Backend/Store/ImageStore.swift:242)
- `func start(_ key: ImageKey, priority: TaskPriority = .userInitiated, _ work: () async -> ImageResult?) -> Task<ImagePayload?, Never>` (Backend/Store/ImageStore.swift:250)
- `static func decode(_ data: Data, maxPixel: Int) -> UIImage?` (Backend/Store/ImageStore.swift:292)
- `static func colors(of data: Data, side: Int) -> [UInt8]?` (Backend/Store/ImageStore.swift:297)
- `static func decodeFile(atPath path: String, maxPixel: Int) -> UIImage?` (Backend/Store/ImageStore.swift:310)
- `static func decodeLockScreen(_ data: Data) -> UIImage?` (Backend/Store/ImageStore.swift:316)
- `static func decodeLockScreenFile(atPath path: String) -> UIImage?` (Backend/Store/ImageStore.swift:320)
- `static func canDecode(_ data: Data) -> Bool` (Backend/Store/ImageStore.swift:330)
- `static func savableCover(_ data: Data?) -> Data?` (Backend/Store/ImageStore.swift:335)
- `static func pickedCover(_ data: Data?) -> Data?` (Backend/Store/ImageStore.swift:340)
- `static func pastedPicture(_ image: UIImage) -> Data?` (Backend/Store/ImageStore.swift:347)
- `static func pixelSize(atPath path: String) -> (width: Int, height: Int)?` (Backend/Store/ImageStore.swift:359)
- `static func fetchRemote(_ url: URL, request: URLRequest? = nil, maxPixel: Int, keepOnDisk: Bool) async -> (image: UIImage, origin: ImageOrigin)?` (Backend/Store/ImageStore.swift:387)

### ImageVariant (enum)

Declared: `Backend/Store/ImageStore.swift:30`

Used by: no other file.

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, Locked, TouchLog, Work

Cases: plain, blurredBackdrop, backdropTextures, lockScreen, bar, made

### LRUCache (struct)

Declared: `Backend/Store/LRUCache.swift:1`

Used by 1 files: `Backend/Store/Cache.swift` 3

- `init(limit: Int)` (Backend/Store/LRUCache.swift:11)
- `var count: Int` (Backend/Store/LRUCache.swift:15)
- `mutating func value(for key: Key) -> Value?` (Backend/Store/LRUCache.swift:17)
- `func peek(_ key: Key) -> Value?` (Backend/Store/LRUCache.swift:24)
- `mutating func set(_ value: Value, for key: Key)` (Backend/Store/LRUCache.swift:28)
- `mutating func removeValue(forKey key: Key)` (Backend/Store/LRUCache.swift:36)

### LibraryFirstScreen (struct)

Declared: `Backend/Store/LibraryFirstScreen.swift:3`

Used by 1 files: `Backend/Library/MediaLibrary.swift` 2

Uses: LocalAlbum, MediaLibrary, SavedFile, Work

- `static let currentVersion` (Backend/Store/LibraryFirstScreen.swift:4)
- `let version: Int` (Backend/Store/LibraryFirstScreen.swift:14)
- `let tiles: [Tile]` (Backend/Store/LibraryFirstScreen.swift:15)
- `let recent: [Int]` (Backend/Store/LibraryFirstScreen.swift:16)
- `init(albums: [LocalAlbum], home: String = NSHomeDirectory())` (Backend/Store/LibraryFirstScreen.swift:18)
- `func shelf(home: String = NSHomeDirectory()) -> (albums: [LocalAlbum], recent: [LocalAlbum])?` (Backend/Store/LibraryFirstScreen.swift:27)
- `static func artworkKey(_ url: URL?, home: String) -> String?` (Backend/Store/LibraryFirstScreen.swift:37)
- `static func artworkURL(_ key: String?, home: String) -> URL?` (Backend/Store/LibraryFirstScreen.swift:47)
- `static let file` (Backend/Store/LibraryFirstScreen.swift:64)
- `static func saved() -> (albums: [LocalAlbum], recent: [LocalAlbum])?` (Backend/Store/LibraryFirstScreen.swift:70)
- `static func save(albums: [LocalAlbum], to target: SavedFile<LibraryFirstScreen> = file)` (Backend/Store/LibraryFirstScreen.swift:74)

### LibraryFirstScreen.Tile (struct)

Declared: `Backend/Store/LibraryFirstScreen.swift:6`

Used by: no other file.

Uses: LocalAlbum, MediaLibrary, SavedFile, Work

- `let id: String` (Backend/Store/LibraryFirstScreen.swift:7)
- `let title: String` (Backend/Store/LibraryFirstScreen.swift:8)
- `let artist: String` (Backend/Store/LibraryFirstScreen.swift:9)
- `let artwork: String?` (Backend/Store/LibraryFirstScreen.swift:10)
- `let year: Int?` (Backend/Store/LibraryFirstScreen.swift:11)

### Locked (class)

Declared: `Backend/Store/Locked.swift:3`

Used by 22 files: `Backend/Artwork/AnimatedArtworkService.swift` 4, `Backend/Artwork/ArtworkDownload.swift` 2, `Backend/Artwork/LyricVideoRenderer.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 2, `Backend/Library/DatabaseStore.swift` 2, `Backend/Library/MediaLibrary.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 6, `Backend/Modules/ModuleEngine.swift` 1, `Backend/Playback/NetworkPath.swift` 3, `Backend/Playback/RangedDownload.swift` 2, `Backend/Playback/StreamAssetLoader.swift` 1, `Backend/Store/AppDataRegistry.swift` 1, `Backend/Store/ImageStore.swift` 1, `Backend/Store/SavedFile.swift` 3, `Backend/Store/SavedFolder.swift` 1, `Backend/Support/KeychainStore.swift` 2, `Backend/Support/Work.swift` 1, `Backend/Support/WorkActivity.swift` 1, `Debug/FreezeLog.swift` 2, `Debug/ScreenPictures.swift` 1, `Debug/TouchLog.swift` 1, `Views/NowPlaying/BackdropEngine.swift` 1

Uses: RecordingPick.Result

- `init(_ value: Value)` (Backend/Store/Locked.swift:6)
- `func withLock<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result` (Backend/Store/Locked.swift:10)
- `var current: Value` (Backend/Store/Locked.swift:14)
- `func set(_ newValue: Value)` (Backend/Store/Locked.swift:18)

### SavedFile (class)

Declared: `Backend/Store/SavedFile.swift:53`; extended: `Backend/Store/SavedFile.swift:254`

Used by 16 files: `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Clean/CleanLibrary.swift` 1, `Backend/History/HistoryStore.swift` 8, `Backend/LastFM/ScrobbleService.swift` 3, `Backend/Library/DatabaseStore.swift` 6, `Backend/Library/OfflineDownloadManager.swift` 5, `Backend/Library/PlayHistoryStore.swift` 4, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/PlaybackSessionStore.swift` 3, `Backend/Search/AlbumFactsStore.swift` 2, `Backend/Settings/FileDefaults.swift` 3, `Backend/State/LibraryShelf.swift` 2, `Backend/Store/LibraryFirstScreen.swift` 2, `Backend/Support/KeychainStore.swift` 2, `Views/Library/LibraryPins.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFileFormat, SavedFileUnreadable, SavedFiles, SavedFolder.Read, SavedMoveLog, StableJSON, TouchLog, Work

- `let url: URL` (Backend/Store/SavedFile.swift:69)
- `let backupURL: URL` (Backend/Store/SavedFile.swift:70)
- `convenience init(_ name: String, format: SavedFileFormat<Value>)` (Backend/Store/SavedFile.swift:76)
- `init(url: URL, backupURL: URL, format: SavedFileFormat<Value>, registry: AppDataRegistry = .live)` (Backend/Store/SavedFile.swift:81)
- `var value: Value?` (Backend/Store/SavedFile.swift:90)
- `func save(_ value: Value)` (Backend/Store/SavedFile.swift:94)
- `func update(default empty: () -> Value, _ body: (inout Value) -> Void)` (Backend/Store/SavedFile.swift:103)
- `func reload()` (Backend/Store/SavedFile.swift:114)
- `func remove()` (Backend/Store/SavedFile.swift:123)
- `func reloadFromDisk()` (Backend/Store/SavedFile.swift:255)

### SavedFileFormat (struct)

Declared: `Backend/Store/SavedFile.swift:4`; extended: `Backend/Store/SavedFile.swift:9`, `Backend/Store/SavedFile.swift:16`

Used by 7 files: `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/Settings/FileDefaults.swift` 1, `Backend/State/LibraryShelf.swift` 1, `Backend/Store/CredentialsFile.swift` 4, `Backend/Store/SavedFolder.swift` 2, `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileUnreadable, SavedFiles, SavedFolder.Read, SavedMoveLog, StableJSON, TouchLog, Work

- `var encode: (Value) throws -> Data` (Backend/Store/SavedFile.swift:5)
- `var decode: (Data) throws -> Value` (Backend/Store/SavedFile.swift:6)
- `static var json: SavedFileFormat<Value>` (Backend/Store/SavedFile.swift:10)
- `static func json<Stored: Codable & Sendable>( as stored: Stored.Type, save: (Value) -> Stored, load: (Stored) -> Value ) -> SavedFileFormat<Value>` (Backend/Store/SavedFile.swift:17)

### SavedFileUnreadable (struct)

Declared: `Backend/Store/SavedFile.swift:28`

Used by 3 files: `Backend/Library/FavoritesStore.swift` 1, `Backend/Settings/FileDefaults.swift` 2, `Backend/Store/CredentialsFile.swift` 2

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFiles, SavedFolder.Read, SavedMoveLog, StableJSON, TouchLog, Work

### SavedFiles (enum)

Declared: `Backend/Store/SavedFile.swift:42`

Used by 6 files: `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Library/LibraryScanner.swift` 1, `Backend/Store/AppDataRegistry.swift` 4, `Backend/Store/SavedFolder.swift` 6, `Backend/Store/StoreDisk.swift` 1, `Backend/Support/KeychainStore.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFileUnreadable, SavedFolder.Read, SavedMoveLog, StableJSON, TouchLog, Work

- `static let log` (Backend/Store/SavedFile.swift:43)
- `static func report(_ short: String, _ detail: String)` (Backend/Store/SavedFile.swift:45)

### SavedFolder (class)

Declared: `Backend/Store/SavedFolder.swift:3`

Used by 4 files: `Backend/History/HistoryChunks.swift` 3, `Backend/History/HistoryStore.swift` 3, `Backend/Library/LibraryScanner.swift` 1, `Backend/Lyrics/LyricsService.swift` 1

Uses: Activity, Locked, SavedFileFormat, SavedFiles, Work

- `init(directory: URL, format: SavedFileFormat<Value> = .json)` (Backend/Store/SavedFolder.swift:24)
- `func url(_ name: String) -> URL` (Backend/Store/SavedFolder.swift:29)
- `func value(_ name: String) -> Value?` (Backend/Store/SavedFolder.swift:40)
- `func read(_ name: String) -> Read` (Backend/Store/SavedFolder.swift:45)
- `func load(_ name: String) async -> Value?` (Backend/Store/SavedFolder.swift:70)
- `func loadRead(_ name: String) async -> Read` (Backend/Store/SavedFolder.swift:74)
- `func revise(_ name: String, _ change: (Value?) -> Value?)` (Backend/Store/SavedFolder.swift:78)
- `func setAsideIfUnreadable(_ name: String)` (Backend/Store/SavedFolder.swift:95)
- `func names() -> [String]` (Backend/Store/SavedFolder.swift:119)
- `func exists(_ name: String) -> Bool` (Backend/Store/SavedFolder.swift:136)
- `func save(_ value: Value, as name: String)` (Backend/Store/SavedFolder.swift:145)
- `func remove(_ name: String)` (Backend/Store/SavedFolder.swift:149)
- `func removeAll()` (Backend/Store/SavedFolder.swift:153)

### SavedFolder.Read (enum)

Declared: `Backend/Store/SavedFolder.swift:33`

Used by 3 files: `Backend/History/HistoryChunks.swift` 1, `Backend/History/HistoryStore.swift` 1, `Backend/Store/SavedFile.swift` 2

Uses: Activity, Locked, SavedFileFormat, SavedFiles, Work

Cases: missing, found, unreadable, unreachable

### SavedMoveLog (enum)

Declared: `Backend/Store/SavedFile.swift:31`

Used by 5 files: `Backend/Library/FavoritesStore.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 4, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Playback/PlaybackSessionStore.swift` 2, `Backend/Search/AlbumFactsStore.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFileUnreadable, SavedFiles, SavedFolder.Read, StableJSON, TouchLog, Work

- `static func log(_ old: String, _ file: String, ok: Bool)` (Backend/Store/SavedFile.swift:34)

### Store (class)

Declared: `Backend/Store/Cache.swift:57`; extended: `Backend/Create/SocialSongFinder.swift:3`

Used by 16 files: `Backend/Albums/AlbumQuality.swift` 1, `Backend/Albums/AlbumVersions.swift` 2, `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Library/CoverColors.swift` 1, `Backend/Lyrics/LyricLookup.swift` 1, `Backend/Lyrics/LyricsService.swift` 3, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/AppleStoreLookup.swift` 3, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/PlaybackResolver.swift` 2, `Backend/Search/SavedMatches.swift` 2, `Backend/Search/SearchService.swift` 4, `Backend/Support/StorageBreakdown.swift` 1, `Views/Artist/LocalArtistSections.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, ITunesProvider, ImportedSong, LRUCache, LocalSearchIndex, MediaItem, SocialSongFind, SocialSongFinder, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `init(_ policy: StorePolicy<Value>, directory: URL? = nil)` (Backend/Store/Cache.swift:76)
- `func cached(_ key: Key) -> StoreLookup<Value>` (Backend/Store/Cache.swift:92)
- `func peek(_ key: Key) -> StoreLookup<Value>` (Backend/Store/Cache.swift:98)
- `func isLoading(_ key: Key) -> Bool` (Backend/Store/Cache.swift:108)
- `func value(_ key: Key, subject: String? = nil, onUpdate: ((Value) -> Void)? = nil, load: (StoreLoad<Value>) async throws -> Value) async throws -> Value` (Backend/Store/Cache.swift:112)
- `func answer(_ key: Key, subject: String? = nil, onUpdate: ((Value) -> Void)? = nil, load: (StoreLoad<Value>) async throws -> Value) async throws -> (value: Value, origin: StoreOrigin)` (Backend/Store/Cache.swift:119)
- `func restore(_ key: Key) async -> Value?` (Backend/Store/Cache.swift:139)
- `func restoring(_ key: Key) async -> StoreRestore<Value>` (Backend/Store/Cache.swift:143)
- `func put(_ value: Value, for key: Key)` (Backend/Store/Cache.swift:158)
- `func invalidate(_ key: Key)` (Backend/Store/Cache.swift:171)
- `func invalidateAll()` (Backend/Store/Cache.swift:180)

### StoreDisk (class)

Declared: `Backend/Store/StoreDisk.swift:3`

Used by 1 files: `Backend/Store/Cache.swift` 2

Uses: FreezeLog.Saved, SavedFiles, StoreKey

- `init(directory: URL, version: Int, discardAfter: TimeInterval)` (Backend/Store/StoreDisk.swift:14)
- `func read(_ key: Key) -> (value: Value, savedAt: Date)?` (Backend/Store/StoreDisk.swift:20)
- `func write(_ value: Value, key: Key, savedAt: Date)` (Backend/Store/StoreDisk.swift:32)
- `func prune()` (Backend/Store/StoreDisk.swift:42)
- `func remove(_ key: Key)` (Backend/Store/StoreDisk.swift:53)
- `func removeAll()` (Backend/Store/StoreDisk.swift:57)

### StoreGone (struct)

Declared: `Backend/Store/Cache.swift:248`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

### StoreKey (protocol)

Declared: `Backend/Store/Cache.swift:3`

Used by 2 files: `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Store/StoreDisk.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `var fileName: String` (Backend/Store/Cache.swift:4)

### StoreLoad (class)

Declared: `Backend/Store/Cache.swift:44`

Used by 1 files: `Backend/Search/SearchService.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `private(set) var current: Value?` (Backend/Store/Cache.swift:45)
- `func publish(_ value: Value)` (Backend/Store/Cache.swift:50)

### StoreOrigin (enum)

Declared: `Backend/Store/Cache.swift:21`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StorePersistence, StorePolicy, StoreRestore, Work

Cases: memory, disk, loaded

### StorePersistence (enum)

Declared: `Backend/Store/Cache.swift:27`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePolicy, StoreRestore, Work

Cases: disk, memory

### StorePolicy (struct)

Declared: `Backend/Store/Cache.swift:11`

Used by 16 files: `Backend/Albums/AlbumQuality.swift` 1, `Backend/Albums/AlbumVersions.swift` 2, `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Create/SocialSongFinder.swift` 1, `Backend/Library/CoverColors.swift` 1, `Backend/Lyrics/LyricLookup.swift` 2, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/AppleStoreLookup.swift` 1, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/PlaybackResolver.swift` 1, `Backend/Search/SearchService.swift` 4, `Backend/Support/StorageBreakdown.swift` 1, `Views/Artist/LocalArtistSections.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StoreRestore, Work

- `var name: String` (Backend/Store/Cache.swift:12)
- `var version: Int` (Backend/Store/Cache.swift:13)
- `var memoryLimit: Int` (Backend/Store/Cache.swift:14)
- `var isFresh: (Value, TimeInterval) -> Bool` (Backend/Store/Cache.swift:15)
- `var shouldSave: (Value) -> Bool` (Backend/Store/Cache.swift:16)
- `var discardAfter: TimeInterval` (Backend/Store/Cache.swift:17)
- `var persistence: StorePersistence` (Backend/Store/Cache.swift:18)

### StoreRestore (enum)

Declared: `Backend/Store/Cache.swift:32`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, Work

Cases: found, notSaved, dropped

- `var value: Value?` (Backend/Store/Cache.swift:37)

## Extensions here of types from elsewhere

### String (a system type)

Extended in: `Backend/Store/Cache.swift:7`

- `var fileName: String` (Backend/Store/Cache.swift:8)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### answer (2 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:18`
- Store: `Backend/Store/Cache.swift:119`

### artist (21 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:58`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:236`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:273`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- SongShown: `Core/SongState/SongState.swift:33`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### artwork (7 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:509`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:164`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Playback/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Playback/NowPlayingArtwork.swift:92`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### backupURL (3 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:86`, `Backend/Store/AppDataRegistry.swift:285`
- SavedFile: `Backend/Store/SavedFile.swift:70`
- SealedPlace: `Core/Store/SealedPlace.swift:14`

### cached (9 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:143`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:804`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:19`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Store/ImageStore.swift:169`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Cache.swift:92`

### canDecode (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:14`
- ImageStore: `Backend/Store/ImageStore.swift:330`

### changes (4 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:210`, `Backend/Store/AppDataRegistry.swift:287`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:115`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`

### colors (4 types)

- ImageStore: `Backend/Store/ImageStore.swift:297`
- SocialConfetti: `Views/Social/SocialRecapReveal.swift:113`
- SocialMedal: `Views/Social/SocialRecapReveal.swift:5`
- SocialSong: `Views/Social/SocialSample.swift:21`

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
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### currentVersion (2 types)

- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:4`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:370`

### exists (2 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:237`
- SavedFolder: `Backend/Store/SavedFolder.swift:136`

### file (6 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### fileName (5 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:31`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:55`
- StoreKey: `Backend/Store/Cache.swift:4`
- String: `Backend/Store/Cache.swift:8`

### fileURL (4 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:94`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:383`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:40`
- PreloadStore: `Backend/Playback/PreloadStore.swift:26`

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:53`
- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:73`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### image (20 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:24`
- Covers: `Backend/Artwork/Covers.swift:29`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Store/ImageStore.swift:59`
- ImageStore: `Backend/Store/ImageStore.swift:180`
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

### invalidate (2 types)

- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:16`
- Store: `Backend/Store/Cache.swift:171`

### isFresh (3 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:127`
- SongComment: `Views/NowPlaying/SongComments.swift:16`
- StorePolicy: `Backend/Store/Cache.swift:15`

### isLoading (3 types)

- ImageStore: `Backend/Store/ImageStore.swift:205`
- Store: `Backend/Store/Cache.swift:108`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:48`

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

### label (24 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:670`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Store/ImageStore.swift:13`
- LibrarySongSort: `Core/Library/LibraryLists.swift:6`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:682`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:175`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:78`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:119`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:109`

### live (3 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:17`
- SealedPlace: `Core/Store/SealedPlace.swift:6`
- SocialPerson: `Views/Social/SocialSample.swift:12`

### load (15 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:154`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- Covers: `Backend/Artwork/Covers.swift:44`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Store/ImageStore.swift:242`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:10`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/Store/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### log (5 types)

- FreezeLog.Saved: `Debug/FreezeLog.swift:19`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:1088`
- SavedFiles: `Backend/Store/SavedFile.swift:43`
- SavedMoveLog: `Backend/Store/SavedFile.swift:34`
- TouchLog: `Debug/TouchLog.swift:49`

### names (6 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- SavedFolder: `Backend/Store/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### object (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:63`
- ImagePayload: `Backend/Store/ImageStore.swift:46`
- LaunchHooks: `Debug/LaunchHooks.swift:45`

### origin (6 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:24`
- ImageResult: `Backend/Store/ImageStore.swift:80`
- ListeningSession: `Core/History/ListeningSession.swift:34`
- PlayerSnapshot: `Core/History/ListeningSession.swift:95`
- SessionHeader: `Core/History/ListeningSession.swift:58`
- SessionRecorder: `Backend/History/SessionRecorder.swift:128`

### payload (2 types)

- CoverPicture: `Backend/Artwork/Covers.swift:6`
- ImageResult: `Backend/Store/ImageStore.swift:79`

### peek (7 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Backend/Store/LRUCache.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:196`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Store: `Backend/Store/Cache.swift:98`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

### pixels (4 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:12`
- Covers: `Backend/Artwork/Covers.swift:25`
- ImageKey: `Backend/Store/ImageStore.swift:41`
- PictureAddress: `Core/Artwork/PictureAddress.swift:13`

### prune (2 types)

- PreloadStore: `Backend/Playback/PreloadStore.swift:46`
- StoreDisk: `Backend/Store/StoreDisk.swift:42`

### put (4 types)

- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:18`
- ImageStore: `Backend/Store/ImageStore.swift:222`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:15`
- Store: `Backend/Store/Cache.swift:158`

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
- Work.Lane: `Backend/Support/Work.swift:53`

### recent (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:70`
- ActivityFeed: `Backend/Support/WorkActivity.swift:244`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:16`

### reload (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:57`
- LibraryWriter: `Backend/State/LibraryState.swift:78`
- SavedFile: `Backend/Store/SavedFile.swift:114`

### reloadFromDisk (2 types)

- AppDataFile: `Backend/Store/AppDataRegistry.swift:4`
- SavedFile: `Backend/Store/SavedFile.swift:255`

### remove (13 types)

- AlbumOfflineCopies: `Views/Album/AlbumActionMenu.swift:229`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Store/ImageStore.swift:227`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:57`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/Store/SavedFile.swift:123`
- SavedFolder: `Backend/Store/SavedFolder.swift:149`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### removeAll (4 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:82`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:181`
- SavedFolder: `Backend/Store/SavedFolder.swift:153`
- StoreDisk: `Backend/Store/StoreDisk.swift:57`

### report (3 types)

- CreateService: `Backend/Create/CreateService.swift:496`
- PlainReason: `Core/Playback/PlainReason.swift:11`
- SavedFiles: `Backend/Store/SavedFile.swift:45`

### restore (8 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:146`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:39`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:146`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Cache.swift:139`

### restoring (2 types)

- Store: `Backend/Store/Cache.swift:143`
- VersionComparison: `Backend/History/PlaylistDiff.swift:57`

### revert (2 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:257`, `Backend/Store/AppDataRegistry.swift:291`
- PlaylistMerge: `Backend/History/PlaylistMerge.swift:31`

### row (6 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- ImageStore: `Backend/Store/ImageStore.swift:176`
- SocialChartRow: `Views/Social/SocialProfile.swift:690`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### running (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:69`
- ActivityFeed: `Backend/Support/WorkActivity.swift:243`
- ImageStore: `Backend/Store/ImageStore.swift:209`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:116`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:142`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/Store/SavedFile.swift:94`
- SavedFolder: `Backend/Store/SavedFolder.swift:145`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:66`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:97`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Backend/Store/LRUCache.swift:28`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Store/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### shelf (3 types)

- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:27`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:6`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:293`

### shouldSave (2 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:132`
- StorePolicy: `Backend/Store/Cache.swift:16`

### shown (19 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:69`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:374`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- Covers: `Backend/Artwork/Covers.swift:16`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HistoryPreview: `Core/History/HistoryPreview.swift:4`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Store/ImageStore.swift:70`
- LibraryState: `Backend/State/LibraryStateShown.swift:4`, `Backend/State/LibraryStateShown.swift:8`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### snapshot (4 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:214`, `Backend/Store/AppDataRegistry.swift:288`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:71`, `Backend/Search/AppleSearchRanking.swift:183`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:32`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:23`

### source (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:16`
- ImageKey: `Backend/Store/ImageStore.swift:40`
- Lyrics: `Core/Models/MusicModels.swift:175`
- MediaItem: `Core/Models/MusicModels.swift:30`
- SocialSongFind: `Core/Create/SocialSongFind.swift:53`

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
- ImageStore: `Backend/Store/ImageStore.swift:250`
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

### subject (2 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:31`
- ImageSource: `Backend/Store/ImageStore.swift:21`

### tracked (2 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:8`, `Backend/Store/AppDataRegistry.swift:74`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:248`

### update (2 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:41`
- SavedFile: `Backend/Store/SavedFile.swift:103`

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
- Store: `Backend/Store/Cache.swift:112`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Cache.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Support/Work.swift:105`

### version (15 types)

- CoverColors: `Backend/Library/CoverColors.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:281`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:369`
- StorePolicy: `Backend/Store/Cache.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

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
- Work.Lane: `Backend/Support/Work.swift:36`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:60`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- FileTags: `Core/Library/FileTags.swift:11`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:77`
- OnlineVideo: `Backend/Search/SearchProvider.swift:126`
