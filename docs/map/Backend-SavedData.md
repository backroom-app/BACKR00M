# Backend-SavedData

Folder `Backroom/Backend/SavedData`: 4 files, 12 types, 58 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Work (5), Core-Store (3), Backend-Library (2), Backend-Support (2), Core-Library (1), Core-Shared (1), Debug (1).

Its types are used from: Backend-Library (14), Backend-History (10), Backend-Support (6), Backend-Lyrics (3), Backend-Settings (3), Backend-Artwork (2), Backend-Playback (2), Backend-Search (2), Backend-State (2), Backend-Store (2), App (1), Backend-Clean (1), Backend-Comments (1), Backend-LastFM (1), Backend-Modules (1), Debug (1), Views-Library (1), Views-Social (1).

## Files

- `Backend/SavedData/AppDataRegistry.swift`: AppDataFile, AppDataRegistry, AppDataRegistry.Change, AppDataRegistry.Kind
- `Backend/SavedData/CredentialsFile.swift`: CredentialsFile
- `Backend/SavedData/SavedFile.swift`: SavedFile, SavedFile (extension), SavedFileFormat, SavedFileFormat (extension), SavedFileUnreadable, SavedFiles, SavedMoveLog
- `Backend/SavedData/SavedFolder.swift`: SavedFolder, SavedFolder.Read

## Types

### AppDataFile (protocol)

Declared: `Backend/SavedData/AppDataRegistry.swift:3`

Used by 2 files: `Backend/Library/DatabaseStore.swift` 1, `Backend/SavedData/SavedFile.swift` 1

Uses: AppDataRegistry, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `func reloadFromDisk()` (Backend/SavedData/AppDataRegistry.swift:4)

### AppDataRegistry (class)

Declared: `Backend/SavedData/AppDataRegistry.swift:7`

Used by 8 files: `App/BackroomApp.swift` 6, `Backend/History/HistoryStore.swift` 1, `Backend/Library/DatabaseStore.swift` 2, `Backend/Library/LibraryScanner.swift` 1, `Backend/SavedData/SavedFile.swift` 3, `Backend/Store/StoreAdopt.swift` 1, `Backend/Support/KeychainStore.swift` 1, `Backend/Support/WeeklyRecapNotifier.swift` 1

Uses: AppDataFile, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `static let tracked: [String]` (Backend/SavedData/AppDataRegistry.swift:8)
- `static let live` (Backend/SavedData/AppDataRegistry.swift:18)
- `let folder: URL` (Backend/SavedData/AppDataRegistry.swift:74)
- `let tracked: [String]` (Backend/SavedData/AppDataRegistry.swift:75)
- `init(folder: URL, outsideFiles: URL, tracked: [String] = AppDataRegistry.tracked)` (Backend/SavedData/AppDataRegistry.swift:79)
- `func backupURL(_ name: String) -> URL` (Backend/SavedData/AppDataRegistry.swift:87)
- `func isTracked(_ url: URL) -> Bool` (Backend/SavedData/AppDataRegistry.swift:91)
- `func fileURL(_ name: String) -> URL` (Backend/SavedData/AppDataRegistry.swift:95)
- `var hasManifest: Bool` (Backend/SavedData/AppDataRegistry.swift:97)
- `func watch(_ file: any AppDataFile, as name: String)` (Backend/SavedData/AppDataRegistry.swift:204)
- `func changes() -> [Change]` (Backend/SavedData/AppDataRegistry.swift:211)
- `func snapshot()` (Backend/SavedData/AppDataRegistry.swift:215)
- `func write(_ data: Data, to url: URL) throws` (Backend/SavedData/AppDataRegistry.swift:230)
- `func whenAnswered(_ body: () -> Void)` (Backend/SavedData/AppDataRegistry.swift:247)
- `func revert(_ name: String) -> Bool` (Backend/SavedData/AppDataRegistry.swift:258)
- `static var hasManifest: Bool` (Backend/SavedData/AppDataRegistry.swift:285)
- `static func backupURL(_ name: String) -> URL` (Backend/SavedData/AppDataRegistry.swift:286)
- `static func isTracked(_ url: URL) -> Bool` (Backend/SavedData/AppDataRegistry.swift:287)
- `static func changes() -> [Change]` (Backend/SavedData/AppDataRegistry.swift:288)
- `static func snapshot()` (Backend/SavedData/AppDataRegistry.swift:289)
- `static func write(_ data: Data, to url: URL) throws` (Backend/SavedData/AppDataRegistry.swift:290)
- `static func revert(_ name: String) -> Bool` (Backend/SavedData/AppDataRegistry.swift:292)

### AppDataRegistry.Change (struct)

Declared: `Backend/SavedData/AppDataRegistry.swift:24`

Used by: not traced (another type has the same name).

Uses: AppDataFile, DatabaseStore, FavoritesFile, Hashing, Locked, SavedFiles, StableJSON

- `let name: String` (Backend/SavedData/AppDataRegistry.swift:24)
- `let kind: Kind` (Backend/SavedData/AppDataRegistry.swift:24)

### AppDataRegistry.Kind (enum)

Declared: `Backend/SavedData/AppDataRegistry.swift:23`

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

Declared: `Backend/SavedData/SavedFile.swift:53`; extended: `Backend/SavedData/SavedFile.swift:254`

Used by 21 files: `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Clean/CleanLibrary.swift` 1, `Backend/Comments/CommentsService.swift` 2, `Backend/History/HistoryStore.swift` 8, `Backend/History/PlaceLookupStore.swift` 1, `Backend/History/RoadPacks.swift` 1, `Backend/LastFM/ScrobbleService.swift` 3, `Backend/Library/DatabaseStore.swift` 4, `Backend/Library/LibraryFirstScreen.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 5, `Backend/Library/PlayHistoryStore.swift` 4, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/PlaybackSessionStore.swift` 3, `Backend/Search/AlbumFactsStore.swift` 2, `Backend/Settings/FileDefaults.swift` 3, `Backend/State/LibraryShelf.swift` 2, `Backend/Support/KeychainStore.swift` 2, `Backend/Support/WeeklyRecapNotifier.swift` 1, `Views/Library/LibraryPins.swift` 1, `Views/Social/SocialReportStore.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFileFormat, SavedFileUnreadable, SavedFiles, SavedFolder.Read, SavedMoveLog, StableJSON, TouchLog, Work

- `let url: URL` (Backend/SavedData/SavedFile.swift:69)
- `let backupURL: URL` (Backend/SavedData/SavedFile.swift:70)
- `convenience init(_ name: String, format: SavedFileFormat<Value>)` (Backend/SavedData/SavedFile.swift:76)
- `init(url: URL, backupURL: URL, format: SavedFileFormat<Value>, registry: AppDataRegistry = .live)` (Backend/SavedData/SavedFile.swift:81)
- `var value: Value?` (Backend/SavedData/SavedFile.swift:90)
- `func save(_ value: Value)` (Backend/SavedData/SavedFile.swift:94)
- `func update(default empty: () -> Value, _ body: (inout Value) -> Void)` (Backend/SavedData/SavedFile.swift:103)
- `func reload()` (Backend/SavedData/SavedFile.swift:114)
- `func remove()` (Backend/SavedData/SavedFile.swift:123)
- `func reloadFromDisk()` (Backend/SavedData/SavedFile.swift:255)

### SavedFileFormat (struct)

Declared: `Backend/SavedData/SavedFile.swift:4`; extended: `Backend/SavedData/SavedFile.swift:9`, `Backend/SavedData/SavedFile.swift:16`

Used by 7 files: `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/FavoritesStore.swift` 1, `Backend/SavedData/CredentialsFile.swift` 4, `Backend/SavedData/SavedFolder.swift` 2, `Backend/Settings/FileDefaults.swift` 1, `Backend/State/LibraryShelf.swift` 1, `Debug/LibraryWriteProbes.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileUnreadable, SavedFiles, SavedFolder.Read, SavedMoveLog, StableJSON, TouchLog, Work

- `var encode: (Value) throws -> Data` (Backend/SavedData/SavedFile.swift:5)
- `var decode: (Data) throws -> Value` (Backend/SavedData/SavedFile.swift:6)
- `static var json: SavedFileFormat<Value>` (Backend/SavedData/SavedFile.swift:10)
- `static func json<Stored: Codable & Sendable>( as stored: Stored.Type, save: (Value) -> Stored, load: (Stored) -> Value ) -> SavedFileFormat<Value>` (Backend/SavedData/SavedFile.swift:17)

### SavedFileUnreadable (struct)

Declared: `Backend/SavedData/SavedFile.swift:28`

Used by 3 files: `Backend/Library/FavoritesStore.swift` 1, `Backend/SavedData/CredentialsFile.swift` 2, `Backend/Settings/FileDefaults.swift` 2

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFiles, SavedFolder.Read, SavedMoveLog, StableJSON, TouchLog, Work

### SavedFiles (enum)

Declared: `Backend/SavedData/SavedFile.swift:42`

Used by 6 files: `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Library/LibraryScanner.swift` 1, `Backend/SavedData/AppDataRegistry.swift` 4, `Backend/SavedData/SavedFolder.swift` 6, `Backend/Store/StoreDisk.swift` 1, `Backend/Support/KeychainStore.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFileUnreadable, SavedFolder.Read, SavedMoveLog, StableJSON, TouchLog, Work

- `static let log` (Backend/SavedData/SavedFile.swift:43)
- `static func report(_ short: String, _ detail: String)` (Backend/SavedData/SavedFile.swift:45)

### SavedFolder (class)

Declared: `Backend/SavedData/SavedFolder.swift:3`

Used by 6 files: `Backend/History/HistoryChunks.swift` 3, `Backend/History/HistoryStore.swift` 3, `Backend/History/RoadPacks.swift` 4, `Backend/History/TrailStore.swift` 2, `Backend/Library/LibraryScanner.swift` 1, `Backend/Lyrics/LyricsService.swift` 1

Uses: Activity, Locked, SavedFileFormat, SavedFiles, Work

- `init(directory: URL, format: SavedFileFormat<Value> = .json)` (Backend/SavedData/SavedFolder.swift:24)
- `func url(_ name: String) -> URL` (Backend/SavedData/SavedFolder.swift:29)
- `func value(_ name: String) -> Value?` (Backend/SavedData/SavedFolder.swift:40)
- `func read(_ name: String) -> Read` (Backend/SavedData/SavedFolder.swift:45)
- `func load(_ name: String) async -> Value?` (Backend/SavedData/SavedFolder.swift:70)
- `func loadRead(_ name: String) async -> Read` (Backend/SavedData/SavedFolder.swift:74)
- `func revise(_ name: String, _ change: (Value?) -> Value?)` (Backend/SavedData/SavedFolder.swift:78)
- `func setAsideIfUnreadable(_ name: String)` (Backend/SavedData/SavedFolder.swift:95)
- `func names() -> [String]` (Backend/SavedData/SavedFolder.swift:119)
- `func exists(_ name: String) -> Bool` (Backend/SavedData/SavedFolder.swift:136)
- `func save(_ value: Value, as name: String)` (Backend/SavedData/SavedFolder.swift:145)
- `func remove(_ name: String)` (Backend/SavedData/SavedFolder.swift:149)
- `func removeAll()` (Backend/SavedData/SavedFolder.swift:153)

### SavedFolder.Read (enum)

Declared: `Backend/SavedData/SavedFolder.swift:33`

Used by 3 files: `Backend/History/HistoryChunks.swift` 1, `Backend/History/HistoryStore.swift` 1, `Backend/SavedData/SavedFile.swift` 2

Uses: Activity, Locked, SavedFileFormat, SavedFiles, Work

Cases: missing, found, unreadable, unreachable

### SavedMoveLog (enum)

Declared: `Backend/SavedData/SavedFile.swift:31`

Used by 5 files: `Backend/Library/FavoritesStore.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 4, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Playback/PlaybackSessionStore.swift` 2, `Backend/Search/AlbumFactsStore.swift` 1

Uses: Activity, AppDataFile, AppDataRegistry, DatabaseStore, Locked, SavedFile, SavedFileFormat, SavedFileUnreadable, SavedFiles, SavedFolder.Read, StableJSON, TouchLog, Work

- `static func log(_ old: String, _ file: String, ok: Bool)` (Backend/SavedData/SavedFile.swift:34)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### backupURL (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:87`, `Backend/SavedData/AppDataRegistry.swift:286`
- SavedFile: `Backend/SavedData/SavedFile.swift:70`
- SealedPlace: `Core/Store/SealedPlace.swift:14`

### changes (6 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:211`, `Backend/SavedData/AppDataRegistry.swift:288`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:115`
- LanternShop: `Backend/Support/Lantern+Shop.swift:26`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`
- ModuleReview: `Core/Modules/ModuleReview.swift:36`

### exists (2 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:237`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:136`

### fileURL (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:95`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:397`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:40`
- PreloadStore: `Backend/Playback/PreloadStore.swift:26`

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:5`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### json (2 types)

- CommentSource: `Core/Comments/CommentWire.swift:7`
- SavedFileFormat: `Backend/SavedData/SavedFile.swift:10`, `Backend/SavedData/SavedFile.swift:17`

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
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:84`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### live (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:18`
- LanternHolds: `Core/Support/LanternOffer.swift:23`
- SealedPlace: `Core/Store/SealedPlace.swift:6`
- SocialPerson: `Views/Social/SocialSample.swift:31`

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

### log (5 types)

- FreezeLog.Saved: `Debug/FreezeLog.swift:19`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:311`
- SavedFiles: `Backend/SavedData/SavedFile.swift:43`
- SavedMoveLog: `Backend/SavedData/SavedFile.swift:34`
- TouchLog: `Debug/TouchLog.swift:49`

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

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
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:129`
- Work.Lane: `Backend/Work/Work.swift:56`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:187`

### reload (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:57`
- LibraryWriter: `Backend/State/LibraryState.swift:56`
- SavedFile: `Backend/SavedData/SavedFile.swift:114`

### reloadFromDisk (2 types)

- AppDataFile: `Backend/SavedData/AppDataRegistry.swift:4`
- SavedFile: `Backend/SavedData/SavedFile.swift:255`

### remove (15 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
- LibraryState: `Backend/State/LibraryStateFiles.swift:17`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:486`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- Shelf: `Backend/Store/Cache.swift:360`
- StoreDisk: `Backend/Store/StoreDisk.swift:56`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### removeAll (6 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:92`
- LRUCache: `Core/Shared/LRUCache.swift:55`, `Core/Shared/LRUCache.swift:61`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:184`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:153`
- Shelf: `Backend/Store/Cache.swift:365`, `Backend/Store/Cache.swift:373`
- StoreDisk: `Backend/Store/StoreDisk.swift:60`

### report (6 types)

- CommentsService: `Backend/Comments/CommentsService.swift:106`
- CreateService: `Backend/Create/CreateService.swift:527`, `Backend/Create/CreateService.swift:531`
- PlainReason: `Core/Playback/PlainReason.swift:12`
- SavedFiles: `Backend/SavedData/SavedFile.swift:45`
- SocialReportStore: `Views/Social/SocialReportStore.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:316`

### revert (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:258`, `Backend/SavedData/AppDataRegistry.swift:292`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:6`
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
- SavedFile: `Backend/SavedData/SavedFile.swift:94`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:145`

### snapshot (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:215`, `Backend/SavedData/AppDataRegistry.swift:289`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:72`, `Backend/Search/AppleSearchRanking.swift:184`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:33`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:23`

### tracked (2 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:8`, `Backend/SavedData/AppDataRegistry.swift:75`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:216`

### update (3 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:41`
- SavedFile: `Backend/SavedData/SavedFile.swift:103`
- Shelf: `Backend/Store/Cache.swift:349`

### value (17 types)

- CoverColorsVersion: `Backend/Library/CoverColors.swift:7`
- LRUCache: `Core/Shared/LRUCache.swift:27`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/SavedData/SavedFile.swift:90`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- Shelf: `Backend/Store/Cache.swift:333`, `Backend/Store/Cache.swift:353`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Cache.swift:116`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Cache.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Work/Work.swift:114`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:204`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:204`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryState.swift:16`, `Backend/State/LibraryState.swift:22`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:471`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:115`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:237`

### write (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:230`, `Backend/SavedData/AppDataRegistry.swift:290`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:26`
- StoreDisk: `Backend/Store/StoreDisk.swift:33`
- Work.Lane: `Backend/Work/Work.swift:39`
