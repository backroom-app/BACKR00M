# Backend-SavedData

Folder `Backroom/Backend/SavedData`: 4 files, 12 types, 59 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Work (5), Core-Store (3), Backend-Library (2), Backend-Support (2), Core-Library (1), Core-Shared (1), Debug (1).

Its types are used from: Backend-Library (12), Backend-History (4), Backend-Support (4), Backend-Settings (3), Backend-Artwork (2), Backend-Lyrics (2), Backend-Playback (2), Backend-Search (2), Backend-State (2), App (1), Backend-AudioFiles (1), Backend-Clean (1), Backend-LastFM (1), Backend-Modules (1), Backend-Store (1), Debug (1), Views-Library (1).

## Files

- `Backend/SavedData/AppDataRegistry.swift`: AppDataFile, AppDataRegistry, AppDataRegistry.Change, AppDataRegistry.Kind
- `Backend/SavedData/CredentialsFile.swift`: CredentialsFile
- `Backend/SavedData/SavedFile.swift`: SavedFile, SavedFile (extension), SavedFileFormat, SavedFileFormat (extension), SavedFileUnreadable, SavedFiles, SavedFolderRead, SavedMoveLog
- `Backend/SavedData/SavedFolder.swift`: SavedFolderFiles

## Types

### AppDataFile (protocol)

Declared: `Backend/SavedData/AppDataRegistry.swift:3`

Used by 1 files: `Backend/SavedData/SavedFile.swift` 2

Uses: AppDataRegistry, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `func reloadFromDisk()` (Backend/SavedData/AppDataRegistry.swift:4)

### AppDataRegistry (class)

Declared: `Backend/SavedData/AppDataRegistry.swift:7`

Used by 5 files: `App/BackroomApp.swift` 6, `Backend/History/HistoryStore.swift` 1, `Backend/Library/LibraryScanner.swift` 1, `Backend/SavedData/SavedFile.swift` 4, `Backend/Support/KeychainStore.swift` 1

Uses: AppDataFile, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `static let tracked: [String]` (Backend/SavedData/AppDataRegistry.swift:8)
- `static let live` (Backend/SavedData/AppDataRegistry.swift:17)
- `let folder: URL` (Backend/SavedData/AppDataRegistry.swift:73)
- `let tracked: [String]` (Backend/SavedData/AppDataRegistry.swift:74)
- `init(folder: URL, outsideFiles: URL, tracked: [String] = AppDataRegistry.tracked)` (Backend/SavedData/AppDataRegistry.swift:78)
- `func backupURL(_ name: String) -> URL` (Backend/SavedData/AppDataRegistry.swift:86)
- `func isTracked(_ url: URL) -> Bool` (Backend/SavedData/AppDataRegistry.swift:90)
- `func fileURL(_ name: String) -> URL` (Backend/SavedData/AppDataRegistry.swift:94)
- `var hasManifest: Bool` (Backend/SavedData/AppDataRegistry.swift:96)
- `func watch(_ file: any AppDataFile, as name: String)` (Backend/SavedData/AppDataRegistry.swift:203)
- `func changes() -> [Change]` (Backend/SavedData/AppDataRegistry.swift:210)
- `func snapshot()` (Backend/SavedData/AppDataRegistry.swift:214)
- `func write(_ data: Data, to url: URL) throws` (Backend/SavedData/AppDataRegistry.swift:229)
- `func whenAnswered(_ body: () -> Void)` (Backend/SavedData/AppDataRegistry.swift:246)
- `func revert(_ name: String) -> Bool` (Backend/SavedData/AppDataRegistry.swift:257)
- `static var hasManifest: Bool` (Backend/SavedData/AppDataRegistry.swift:284)
- `static func backupURL(_ name: String) -> URL` (Backend/SavedData/AppDataRegistry.swift:285)
- `static func isTracked(_ url: URL) -> Bool` (Backend/SavedData/AppDataRegistry.swift:286)
- `static func changes() -> [Change]` (Backend/SavedData/AppDataRegistry.swift:287)
- `static func snapshot()` (Backend/SavedData/AppDataRegistry.swift:288)
- `static func write(_ data: Data, to url: URL) throws` (Backend/SavedData/AppDataRegistry.swift:289)
- `static func revert(_ name: String) -> Bool` (Backend/SavedData/AppDataRegistry.swift:291)

### AppDataRegistry.Change (struct)

Declared: `Backend/SavedData/AppDataRegistry.swift:23`

Used by: not traced (another type has the same name).

Uses: AppDataFile, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `let name: String` (Backend/SavedData/AppDataRegistry.swift:23)
- `let kind: Kind` (Backend/SavedData/AppDataRegistry.swift:23)

### AppDataRegistry.Kind (enum)

Declared: `Backend/SavedData/AppDataRegistry.swift:22`

Used by: not traced (another type has the same name).

Uses: AppDataFile, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

Cases: deleted, modified

### CredentialsFile (enum)

Declared: `Backend/SavedData/CredentialsFile.swift:4`

Used by 1 files: `Backend/Support/KeychainStore.swift` 6

Uses: SavedFileFormat, SavedFileUnreadable, StableJSON

- `static let name` (Backend/SavedData/CredentialsFile.swift:5)
- `static func format(key: () throws -> CryptoKit.SymmetricKey) -> SavedFileFormat<[String: String]>` (Backend/SavedData/CredentialsFile.swift:7)
- `static func format(key: () throws -> CryptoKit.SymmetricKey, nonce: CryptoKit.AES.GCM.Nonce) -> SavedFileFormat<[String: String]>` (Backend/SavedData/CredentialsFile.swift:12)

### SavedFile (class)

Declared: `Backend/SavedData/SavedFile.swift:70`; extended: `Backend/SavedData/SavedFile.swift:271`

Used by 17 files: `Backend/Artwork/ArtworkStore.swift` 2, `Backend/AudioFiles/SilenceTrimmer.swift` 1, `Backend/Clean/CleanLibrary.swift` 1, `Backend/History/HistoryStore.swift` 8, `Backend/LastFM/ScrobbleService.swift` 3, `Backend/Library/DatabaseStore.swift` 5, `Backend/Library/LibraryFirstScreen.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 5, `Backend/Library/PlayHistoryStore.swift` 4, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/PlaybackSessionStore.swift` 3, `Backend/Search/AlbumFactsStore.swift` 2, `Backend/Settings/FileDefaults.swift` 3, `Backend/State/LibraryShelf.swift` 2, `Backend/Support/KeychainStore.swift` 2, `Views/Library/LibraryPins.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFileFormat, SavedFileUnreadable, SavedFiles, SavedFolderFiles, SavedFolderRead, SavedMoveLog, StableJSON, TouchLog, Work

- `let url: URL` (Backend/SavedData/SavedFile.swift:86)
- `let backupURL: URL` (Backend/SavedData/SavedFile.swift:87)
- `convenience init(_ name: String, format: SavedFileFormat<Value>)` (Backend/SavedData/SavedFile.swift:93)
- `init(url: URL, backupURL: URL, format: SavedFileFormat<Value>, registry: AppDataRegistry = .live)` (Backend/SavedData/SavedFile.swift:98)
- `var value: Value?` (Backend/SavedData/SavedFile.swift:107)
- `func save(_ value: Value)` (Backend/SavedData/SavedFile.swift:111)
- `func update(default empty: () -> Value, _ body: (inout Value) -> Void)` (Backend/SavedData/SavedFile.swift:120)
- `func reload()` (Backend/SavedData/SavedFile.swift:131)
- `func remove()` (Backend/SavedData/SavedFile.swift:140)
- `func reloadFromDisk()` (Backend/SavedData/SavedFile.swift:272)

### SavedFileFormat (struct)

Declared: `Backend/SavedData/SavedFile.swift:13`; extended: `Backend/SavedData/SavedFile.swift:18`, `Backend/SavedData/SavedFile.swift:25`

Used by 7 files: `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/SavedData/CredentialsFile.swift` 4, `Backend/SavedData/SavedFolder.swift` 2, `Backend/Settings/FileDefaults.swift` 1, `Backend/State/LibraryShelf.swift` 1, `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileUnreadable, SavedFiles, SavedFolderFiles, SavedFolderRead, SavedMoveLog, StableJSON, TouchLog, Work

- `var encode: (Value) throws -> Data` (Backend/SavedData/SavedFile.swift:14)
- `var decode: (Data) throws -> Value` (Backend/SavedData/SavedFile.swift:15)
- `static var json: SavedFileFormat<Value>` (Backend/SavedData/SavedFile.swift:19)
- `static func json<Stored: Codable & Sendable>( as stored: Stored.Type, save: (Value) -> Stored, load: (Stored) -> Value ) -> SavedFileFormat<Value>` (Backend/SavedData/SavedFile.swift:26)

### SavedFileUnreadable (struct)

Declared: `Backend/SavedData/SavedFile.swift:37`

Used by 3 files: `Backend/Library/FavoritesStore.swift` 1, `Backend/SavedData/CredentialsFile.swift` 2, `Backend/Settings/FileDefaults.swift` 2

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFiles, SavedFolderFiles, SavedFolderRead, SavedMoveLog, StableJSON, TouchLog, Work

### SavedFiles (enum)

Declared: `Backend/SavedData/SavedFile.swift:51`

Used by 7 files: `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Library/DatabaseStore.swift` 2, `Backend/Library/LibraryScanner.swift` 1, `Backend/SavedData/AppDataRegistry.swift` 4, `Backend/SavedData/SavedFolder.swift` 6, `Backend/Store/StoreDisk.swift` 1, `Backend/Support/KeychainStore.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFileUnreadable, SavedFolderFiles, SavedFolderRead, SavedMoveLog, StableJSON, TouchLog, Work

- `static let log` (Backend/SavedData/SavedFile.swift:52)
- `static func onReload(of name: String, _ body: () -> Void)` (Backend/SavedData/SavedFile.swift:56)
- `static func report(_ short: String, _ detail: String)` (Backend/SavedData/SavedFile.swift:62)

### SavedFolderFiles (class)

Declared: `Backend/SavedData/SavedFolder.swift:3`

Used by 1 files: `Backend/SavedData/SavedFile.swift` 1

Uses: Activity, Locked, SavedFileFormat, SavedFiles, SavedFolderRead, Work

- `init(directory: URL, format: SavedFileFormat<Value> = .json)` (Backend/SavedData/SavedFolder.swift:24)
- `func url(_ name: String) -> URL` (Backend/SavedData/SavedFolder.swift:29)
- `func value(_ name: String) -> Value?` (Backend/SavedData/SavedFolder.swift:35)
- `func read(_ name: String) -> Read` (Backend/SavedData/SavedFolder.swift:40)
- `func load(_ name: String) async -> Value?` (Backend/SavedData/SavedFolder.swift:65)
- `func loadRead(_ name: String) async -> Read` (Backend/SavedData/SavedFolder.swift:69)
- `func revise(_ name: String, _ change: (Value?) -> Value?)` (Backend/SavedData/SavedFolder.swift:73)
- `func setAsideIfUnreadable(_ name: String)` (Backend/SavedData/SavedFolder.swift:90)
- `func names() -> [String]` (Backend/SavedData/SavedFolder.swift:114)
- `func exists(_ name: String) -> Bool` (Backend/SavedData/SavedFolder.swift:131)
- `func save(_ value: Value, as name: String)` (Backend/SavedData/SavedFolder.swift:140)
- `func remove(_ name: String)` (Backend/SavedData/SavedFolder.swift:144)
- `func removeAll()` (Backend/SavedData/SavedFolder.swift:148)

### SavedFolderRead (enum)

Declared: `Backend/SavedData/SavedFile.swift:6`

Used by 3 files: `Backend/History/HistoryChunks.swift` 1, `Backend/History/HistoryStore.swift` 1, `Backend/SavedData/SavedFolder.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFileUnreadable, SavedFiles, SavedFolderFiles, SavedMoveLog, StableJSON, TouchLog, Work

Cases: missing, found, unreadable, unreachable

### SavedMoveLog (enum)

Declared: `Backend/SavedData/SavedFile.swift:40`

Used by 5 files: `Backend/Library/FavoritesStore.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 4, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Playback/PlaybackSessionStore.swift` 2, `Backend/Search/AlbumFactsStore.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFileUnreadable, SavedFiles, SavedFolderFiles, SavedFolderRead, StableJSON, TouchLog, Work

- `static func log(_ old: String, _ file: String, ok: Bool)` (Backend/SavedData/SavedFile.swift:43)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### backupURL (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:86`, `Backend/SavedData/AppDataRegistry.swift:285`
- SavedFile: `Backend/SavedData/SavedFile.swift:87`
- SealedPlace: `Core/Store/SealedPlace.swift:14`

### changes (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:210`, `Backend/SavedData/AppDataRegistry.swift:287`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:114`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`

### exists (2 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:237`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:131`

### fileURL (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:94`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:387`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:40`
- PreloadStore: `Backend/Playback/PreloadStore.swift:26`

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:53`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:73`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### kind (14 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:29`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:23`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- DownloadFailure: `Core/Downloads/DownloadPlan.swift:10`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:41`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### live (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:17`
- SealedPlace: `Core/Store/SealedPlace.swift:6`
- SocialPerson: `Views/Social/SocialSample.swift:12`

### load (17 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:154`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:42`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- Covers: `Backend/Artwork/Covers.swift:75`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:247`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:65`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### log (5 types)

- FreezeLog.Saved: `Debug/FreezeLog.swift:19`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:1086`
- SavedFiles: `Backend/SavedData/SavedFile.swift:52`
- SavedMoveLog: `Backend/SavedData/SavedFile.swift:43`
- TouchLog: `Debug/TouchLog.swift:49`

### names (6 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:103`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:114`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### read (10 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Artwork/CoverColors.swift:45`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:40`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- Work.Lane: `Backend/Work/Work.swift:56`

### reload (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:57`
- LibraryWriter: `Backend/State/LibraryState.swift:90`
- SavedFile: `Backend/SavedData/SavedFile.swift:131`

### reloadFromDisk (2 types)

- AppDataFile: `Backend/SavedData/AppDataRegistry.swift:4`
- SavedFile: `Backend/SavedData/SavedFile.swift:272`

### remove (14 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:232`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:140`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:144`
- Shelf: `Backend/Store/Cache.swift:318`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### removeAll (6 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:82`
- LRUCache: `Core/Shared/LRUCache.swift:52`, `Core/Shared/LRUCache.swift:57`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:181`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:148`
- Shelf: `Backend/Store/Cache.swift:322`, `Backend/Store/Cache.swift:326`
- StoreDisk: `Backend/Store/StoreDisk.swift:57`

### report (3 types)

- CreateService: `Backend/Create/CreateService.swift:482`
- PlainReason: `Core/Playback/PlainReason.swift:11`
- SavedFiles: `Backend/SavedData/SavedFile.swift:62`

### revert (2 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:257`, `Backend/SavedData/AppDataRegistry.swift:291`
- PlaylistMerge: `Backend/History/PlaylistMerge.swift:31`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:103`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:142`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/SavedData/SavedFile.swift:111`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:140`

### snapshot (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:214`, `Backend/SavedData/AppDataRegistry.swift:288`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:72`, `Backend/Search/AppleSearchRanking.swift:184`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:32`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:23`

### tracked (2 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:8`, `Backend/SavedData/AppDataRegistry.swift:74`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:233`

### update (3 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:41`
- SavedFile: `Backend/SavedData/SavedFile.swift:120`
- Shelf: `Backend/Store/Cache.swift:307`

### value (16 types)

- LRUCache: `Core/Shared/LRUCache.swift:27`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/SavedData/SavedFile.swift:107`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:35`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- Shelf: `Backend/Store/Cache.swift:291`, `Backend/Store/Cache.swift:311`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Cache.swift:115`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Cache.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Work/Work.swift:114`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:252`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:203`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:33`, `Backend/State/LibraryState.swift:50`, `Backend/State/LibraryState.swift:56`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:496`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:99`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:235`

### write (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:229`, `Backend/SavedData/AppDataRegistry.swift:289`
- StoreDisk: `Backend/Store/StoreDisk.swift:32`
- Work.Lane: `Backend/Work/Work.swift:39`
