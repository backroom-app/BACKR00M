# Backend-Library

Folder `Backroom/Backend/Library`: 18 files, 37 types, 347 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Library (33), Backend-SavedData (14), Backend-State (12), Backend-Work (11), Core-Downloads (11), Backend-Artwork (8), Core-Models (8), Core-Stats (7), Backend-Albums (6), Backend-Downloads (6), Backend-Playback (5), Core-Albums (5), Core-Shared (5), Backend-Settings (4), Backend-Support (4), Core-History (4), Core-Search (4), Debug (4), Backend-Store (3), Views-Shared (3), Backend-Modules (2), App (1), Backend-Clean (1), Backend-Duplicates (1), Backend-History (1), Backend-Lyrics (1), Backend-Search (1), Core-AudioFiles (1), Core-Tracker (1), Views-Settings (1), Views-Trackers (1).

Its types are used from: Backend-State (27), Views-Album (18), Backend-Artwork (8), Backend-Downloads (8), Views-Library (7), Backend-History (6), Backend-Albums (4), Backend-Search (4), Backend-Support (4), Backend-Playback (3), Debug (3), Views-NowPlaying (3), Views-Settings (3), Backend-Clean (2), Backend-Create (2), Backend-SavedData (2), Views-Artist (2), Views-QueueTab (2), Views-Search (2), App (1), Backend-Duplicates (1), Backend-Lyrics (1), Backend-Models (1), Backend-Store (1), Views-History (1), Views-Social (1), Views-Stats (1).

## Files

- `Backend/Library/CoverColors.swift`: CoverColors, CoverColorsVersion
- `Backend/Library/DatabaseStore.swift`: DatabaseStore, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, MediaItem (extension)
- `Backend/Library/DownloadHostGate.swift`: DownloadHostGate
- `Backend/Library/DownloadKeepAlive.swift`: DownloadKeepAlive
- `Backend/Library/FavoritesStore.swift`: FavoritesFile (extension), FavoritesStore
- `Backend/Library/LibraryAlbumIndex.swift`: LibraryAlbumIndex
- `Backend/Library/LibraryDisk.swift`: LibraryFiles (extension)
- `Backend/Library/LibraryFirstScreen.swift`: LibraryFirstScreen, LibraryFirstScreen.Tile
- `Backend/Library/LibraryScanner.swift`: DatabaseStore.StoredEntry (extension), FileManager (extension), LibraryScanner, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.ImportError, LibraryScanner.ScanPlan
- `Backend/Library/LocalSearchIndex.swift`: LibrarySearch, LocalSearchIndex
- `Backend/Library/MediaLibrary.swift`: ArtistCredits (extension), LocalAlbum, MediaItem (extension), MediaLibrary, MediaLibrary (extension), MediaLibrary.DuplicateCandidates
- `Backend/Library/MusicFolderWatch.swift`: MusicFolderWatch, MusicFolderWatch (extension)
- `Backend/Library/OfflineDownloadManager.swift`: BatchStatusLines, DownloadDestination, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch
- `Backend/Library/PlayHistoryStore.swift`: PlayHistoryEntry (extension), PlayHistoryStore, PlayHistoryStore.Landing
- `Backend/Library/PlaylistStore.swift`: PlaylistStore
- `Backend/Library/ScanQueue.swift`: ScanQueue
- `Backend/Library/TagOverrideMatch.swift`: TagOverrideMatch
- `Backend/Library/TrackOrder.swift`: TrackOrder

## Types

### BatchStatusLines (struct)

Declared: `Backend/Library/OfflineDownloadManager.swift:5`

Used by: no other file.

Uses: Activity, AlbumDownloads, AlbumEditionKey, AutoLibraryDownloader, CacheMisses, Covers, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadFailure, DownloadHostGate, DownloadKeepAlive, DownloadLanes, DownloadNames, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, TrackerTakes, Work

- `mutating func set(_ line: String?, for batch: UUID)` (Backend/Library/OfflineDownloadManager.swift:9)
- `var shown: String?` (Backend/Library/OfflineDownloadManager.swift:15)

### CoverColors (class)

Declared: `Backend/Library/CoverColors.swift:11`

Used by 3 files: `Backend/Artwork/Covers.swift` 2, `Backend/State/LibraryStateLists.swift` 1, `Views/Library/LibraryListsView.swift` 1

Uses: CacheMisses, CoverColorsVersion, CoverShade, Covers, Store, StoreGone, StorePolicy, Work

- `static let shared` (Backend/Library/CoverColors.swift:12)
- `private(set) var version` (Backend/Library/CoverColors.swift:14)
- `let observed` (Backend/Library/CoverColors.swift:27)
- `func shade(for url: URL?) -> CoverShade?` (Backend/Library/CoverColors.swift:29)
- `func warm(_ urls: [URL?])` (Backend/Library/CoverColors.swift:34)
- `func shadeWarming(_ url: URL?) -> CoverShade?` (Backend/Library/CoverColors.swift:62)
- `nonisolated static func read(_ path: String) -> CoverShade?` (Backend/Library/CoverColors.swift:80)

### CoverColorsVersion (class)

Declared: `Backend/Library/CoverColors.swift:6`

Used by: no other file.

Uses: CacheMisses, CoverColors, CoverShade, Covers, Store, StoreGone, StorePolicy, Work

- `fileprivate(set) var value` (Backend/Library/CoverColors.swift:7)

### DatabaseStore (enum)

Declared: `Backend/Library/DatabaseStore.swift:5`

Used by 37 files: `Backend/Albums/AlbumQuality.swift` 4, `Backend/Artwork/ArtworkStore.swift` 9, `Backend/Artwork/BakeSelfTest.swift` 1, `Backend/Clean/CleanPipeline.swift` 1, `Backend/Downloads/OwnCopies.swift` 1, `Backend/Duplicates/DuplicateLibrary.swift` 2, `Backend/History/HistoryStore.swift` 1, `Backend/History/RoadPacks.swift` 1, `Backend/History/TrailStore.swift` 1, `Backend/Library/FavoritesStore.swift` 2, `Backend/Library/LibraryDisk.swift` 7, `Backend/Library/LibraryScanner.swift` 26, `Backend/Library/MediaLibrary.swift` 10, `Backend/Library/MusicFolderWatch.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 33, `Backend/Library/PlayHistoryStore.swift` 2, `Backend/Library/PlaylistStore.swift` 2, `Backend/Lyrics/LyricsService.swift` 3, `Backend/Models/SourceState.swift` 2, `Backend/Playback/PlaybackSessionStore.swift` 4, `Backend/SavedData/AppDataRegistry.swift` 1, `Backend/SavedData/SavedFile.swift` 1, `Backend/Search/AlbumFactsStore.swift` 1, `Backend/State/LibraryChange.swift` 2, `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 39, `Backend/Store/StoreAdopt.swift` 1, `Backend/Support/DebugSnapshot.swift` 1, `Backend/Support/KeychainStore.swift` 1, `Backend/Support/WeeklyRecapNotifier.swift` 1, `Debug/FreezeLog.swift` 4, `Views/Album/AlbumEditPanel.swift` 6, `Views/Album/AlbumMergerView.swift` 3, `Views/Album/TagEditorPopoverView.swift` 4, `Views/NowPlaying/TrackInfoPopoverView.swift` 1, `Views/QueueTab/QueueFileRows.swift` 1, `Views/Settings/DirectoryListingView.swift` 1

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, Covers, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, SavedFile, SavedFileFormat, ScanDiff, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

- `static let folder: URL` (Backend/Library/DatabaseStore.swift:6)
- `static let appFolderNames` (Backend/Library/DatabaseStore.swift:8)
- `static var favoritesFolder: URL` (Backend/Library/DatabaseStore.swift:10)
- `static var databaseURL: URL` (Backend/Library/DatabaseStore.swift:14)
- `static var tagOverridesURL: URL` (Backend/Library/DatabaseStore.swift:18)
- `static func reapplying(_ entry: StoredEntry, overrides: [String: TagOverride], byFilename: [String: [String]]? = nil) -> StoredEntry` (Backend/Library/DatabaseStore.swift:68)
- `static let databaseVersion` (Backend/Library/DatabaseStore.swift:74)
- `static func loadTagOverrides() -> [String: TagOverride]` (Backend/Library/DatabaseStore.swift:79)
- `static func canonicalOverrides(_ raw: [String: TagOverride]) -> [String: TagOverride]` (Backend/Library/DatabaseStore.swift:83)
- `static func overrideKey(for item: MediaItem) -> String` (Backend/Library/DatabaseStore.swift:97)
- `static func canonicalOverrideKey(_ key: String) -> String` (Backend/Library/DatabaseStore.swift:118)
- `nonisolated static func canonicalLocalPath(_ path: String) -> String` (Backend/Library/DatabaseStore.swift:122)
- `nonisolated static func pathComponents(of path: String, under root: String) -> [String]?` (Backend/Library/DatabaseStore.swift:126)
- `nonisolated static func localID(_ url: URL) -> String` (Backend/Library/DatabaseStore.swift:133)
- `nonisolated static func rebasedToDocuments(_ item: MediaItem, documents: String) -> MediaItem` (Backend/Library/DatabaseStore.swift:137)
- `static func tagOverride(for item: MediaItem) -> TagOverride?` (Backend/Library/DatabaseStore.swift:153)
- `static func setTagOverrides(_ updates: [String: TagOverride?])` (Backend/Library/DatabaseStore.swift:157)
- `static func writeTagOverridesFile(_ updates: [String: TagOverride?])` (Backend/Library/DatabaseStore.swift:162)
- `static func applyOverridesToEntriesAndPersist()` (Backend/Library/DatabaseStore.swift:175)
- `static func mutate(_ body: (inout [String: StoredEntry]) -> Void) -> Bool` (Backend/Library/DatabaseStore.swift:189)
- `nonisolated static func mergeFields(title: String, artist: String?) -> TagOverride?` (Backend/Library/DatabaseStore.swift:200)
- `static func mergeAlbums(_ sourceAlbums: [LocalAlbum], intoTitle targetAlbumTitle: String, albumArtist targetAlbumArtist: String?)` (Backend/Library/DatabaseStore.swift:207)
- `static var mergeGroupsURL: URL` (Backend/Library/DatabaseStore.swift:251)
- `static func loadMergeRecords() -> [MergeRecord]` (Backend/Library/DatabaseStore.swift:257)
- `static func saveMergeRecords(_ records: [MergeRecord])` (Backend/Library/DatabaseStore.swift:261)
- `static func unmergeAlbums(recordID: String)` (Backend/Library/DatabaseStore.swift:267)
- `static func unmergeEdits(recordID: String) -> [String: TagOverride?]` (Backend/Library/DatabaseStore.swift:276)
- `static func fileTags(of item: MediaItem) -> FileTags?` (Backend/Library/DatabaseStore.swift:281)
- `static func unmergeUpdates(_ record: MergeRecord, overrides map: [String: TagOverride]) -> [String: TagOverride?]` (Backend/Library/DatabaseStore.swift:285)
- `static func applyingOverride(to item: MediaItem, overrides: [String: TagOverride]? = nil, byFilename: [String: [String]]? = nil, fileExists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }) -> MediaItem` (Backend/Library/DatabaseStore.swift:300)
- `static func applyingCustomArtwork(_ ov: TagOverride, to item: MediaItem) -> MediaItem` (Backend/Library/DatabaseStore.swift:331)
- `static func applyingFields(_ ov: TagOverride, to item: MediaItem) -> MediaItem` (Backend/Library/DatabaseStore.swift:337)
- `static let databaseFormat` (Backend/Library/DatabaseStore.swift:350)
- `nonisolated static func rebasedToDocuments(_ entries: [StoredEntry]) -> [StoredEntry]` (Backend/Library/DatabaseStore.swift:363)
- `static func holdingWrites(_ body: () -> Void)` (Backend/Library/DatabaseStore.swift:374)
- `static func migrateTrackNumberPrefixes()` (Backend/Library/DatabaseStore.swift:378)
- `static func trackNumberCleanup(_ entries: [String: StoredEntry], overrides: [String: TagOverride]) -> [String: StoredEntry]?` (Backend/Library/DatabaseStore.swift:384)
- `static func cachedTracks() -> [MediaItem]` (Backend/Library/DatabaseStore.swift:405)
- `static func loadEntries() -> [String: StoredEntry]` (Backend/Library/DatabaseStore.swift:409)
- `static func addToLibrary(_ items: [MediaItem])` (Backend/Library/DatabaseStore.swift:430)
- `static func replaceArtwork(file: URL, where match: (MediaItem) -> Bool)` (Backend/Library/DatabaseStore.swift:476)
- `static func cacheLibraryArtwork(ids: [String]) async` (Backend/Library/DatabaseStore.swift:484)
- `static func missingTracks() -> [MediaItem]` (Backend/Library/DatabaseStore.swift:560)
- `nonisolated static func applyingScan(removed: [String], upserted: [String: StoredEntry], to fresh: [String: StoredEntry], fileExists: (String) -> Bool) -> [String: StoredEntry]` (Backend/Library/DatabaseStore.swift:567)
- `static func commitScanResults(removed: [String], upserted: [String: StoredEntry]) async` (Backend/Library/DatabaseStore.swift:573)
- `static func deleteFromDatabase(itemIDs: Set<String>)` (Backend/Library/DatabaseStore.swift:581)
- `static func rowsKeptByRegenerate(_ entries: [String: StoredEntry]) -> [String: StoredEntry]` (Backend/Library/DatabaseStore.swift:588)
- `static func regenerateDatabase()` (Backend/Library/DatabaseStore.swift:592)

### DatabaseStore.MergeMember (struct)

Declared: `Backend/Library/DatabaseStore.swift:40`

Used by: no other file.

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, Covers, DatabaseStore.MergeRecord, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, SavedFile, SavedFileFormat, ScanDiff, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

- `var key: String` (Backend/Library/DatabaseStore.swift:41)
- `var previousAlbumTitle: String?` (Backend/Library/DatabaseStore.swift:42)
- `var previousAlbumArtist: String?` (Backend/Library/DatabaseStore.swift:43)

### DatabaseStore.MergeRecord (struct)

Declared: `Backend/Library/DatabaseStore.swift:46`

Used by 2 files: `Backend/State/LibraryState.swift` 2, `Views/Album/AlbumMergerView.swift` 3

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, Covers, DatabaseStore.MergeMember, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, SavedFile, SavedFileFormat, ScanDiff, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

- `var id: String` (Backend/Library/DatabaseStore.swift:47)
- `var targetTitle: String` (Backend/Library/DatabaseStore.swift:48)
- `var targetArtist: String?` (Backend/Library/DatabaseStore.swift:49)
- `var members: [MergeMember]` (Backend/Library/DatabaseStore.swift:50)
- `var createdAt: Date` (Backend/Library/DatabaseStore.swift:51)

### DatabaseStore.StoredEntry (struct)

Declared: `Backend/Library/DatabaseStore.swift:56`; extended: `Backend/Library/LibraryScanner.swift:750`

Used by 2 files: `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 3

Uses: Activity, AlbumDownloads, AppDataFile, AppDataRegistry, ArtworkStore, CleanLibrary, Covers, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DiskSpace, DownloadNames, DuplicateLibrary, EmptiedFolder, FLACTags, FileTags, LibraryArchive, LibraryScanner, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.ImportError, LibraryScanner.ScanPlan, LocalAlbum, Locked, MediaItem, MediaLibrary, SameRecording, SavedFile, SavedFileFormat, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work, ZIPDirectory

- `let modified: TimeInterval` (Backend/Library/DatabaseStore.swift:57)
- `let item: MediaItem` (Backend/Library/DatabaseStore.swift:58)
- `let version: Int?` (Backend/Library/DatabaseStore.swift:59)
- `var originalCover: String?` (Backend/Library/DatabaseStore.swift:60)
- `var ownTags: OwnTags?` (Backend/Library/DatabaseStore.swift:61)
- `func with(item: MediaItem) -> StoredEntry` (Backend/Library/DatabaseStore.swift:63)
- `var isFileBacked: Bool` (Backend/Library/LibraryScanner.swift:751)

### DatabaseStore.TagOverride (struct)

Declared: `Backend/Library/DatabaseStore.swift:22`

Used by 9 files: `Backend/Library/MediaLibrary.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Search/AlbumFactsStore.swift` 1, `Backend/State/LibraryChange.swift` 2, `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 14, `Views/Album/AlbumEditPanel.swift` 6, `Views/Album/TagEditorPopoverView.swift` 4, `Views/NowPlaying/TrackInfoPopoverView.swift` 1

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, Covers, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.StoredEntry, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, SavedFile, SavedFileFormat, ScanDiff, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

- `var title: String?` (Backend/Library/DatabaseStore.swift:23)
- `var artistName: String?` (Backend/Library/DatabaseStore.swift:24)
- `var albumTitle: String?` (Backend/Library/DatabaseStore.swift:25)
- `var albumArtistName: String?` (Backend/Library/DatabaseStore.swift:26)
- `var discNumber: Int?` (Backend/Library/DatabaseStore.swift:27)
- `var trackNumber: Int?` (Backend/Library/DatabaseStore.swift:28)
- `var genre: String?` (Backend/Library/DatabaseStore.swift:29)
- `var year: Int?` (Backend/Library/DatabaseStore.swift:30)
- `var customArtworkPath: String?` (Backend/Library/DatabaseStore.swift:31)
- `var filledFieldCount: Int` (Backend/Library/DatabaseStore.swift:33)

### DownloadDestination (enum)

Declared: `Backend/Library/OfflineDownloadManager.swift:18`

Used by 1 files: `Backend/Downloads/Downloads.swift` 1

Uses: Activity, AlbumDownloads, AlbumEditionKey, AutoLibraryDownloader, BatchStatusLines, CacheMisses, Covers, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadFailure, DownloadHostGate, DownloadKeepAlive, DownloadLanes, DownloadNames, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, TrackerTakes, Work

Cases: library, favorites

### DownloadHostGate (class)

Declared: `Backend/Library/DownloadHostGate.swift:4`

Used by 1 files: `Backend/Library/OfflineDownloadManager.swift` 2

Uses: DownloadLanes

- `init(limit: Int)` (Backend/Library/DownloadHostGate.swift:9)
- `func enter(_ host: String?) async` (Backend/Library/DownloadHostGate.swift:13)
- `func leave(_ host: String?)` (Backend/Library/DownloadHostGate.swift:22)

### DownloadKeepAlive (class)

Declared: `Backend/Library/DownloadKeepAlive.swift:6`

Used by 1 files: `Backend/Library/OfflineDownloadManager.swift` 2

Uses: DownloadHandoff

- `init(label: String, total: Int, userStarted: Bool)` (Backend/Library/DownloadKeepAlive.swift:14)
- `func songFinished()` (Backend/Library/DownloadKeepAlive.swift:25)
- `func end(success: Bool)` (Backend/Library/DownloadKeepAlive.swift:31)

### FavoritesStore (class)

Declared: `Backend/Library/FavoritesStore.swift:14`; extended: `Backend/State/LibraryState.swift:171`, `Debug/LibraryWriteProbes.swift:25`

Used by 4 files: `Backend/State/LibraryMirrors.swift` 1, `Views/Album/AlbumDetailView+AlbumMenu.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumDetailView+RowMenu.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesFile, FileDefaults, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriteProbes, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaylistHistoryChange, PlaylistStore, SameRecordings, SavedFileFormat, SavedFileUnreadable, SavedMoveLog, SavedRead, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `let songIDShelf: LibraryShelf<Set<String>>` (Backend/Library/FavoritesStore.swift:15)
- `let storedItemShelf: LibraryShelf<[MediaItem]>` (Backend/Library/FavoritesStore.swift:16)
- `var songIDs: Set<String>` (Backend/Library/FavoritesStore.swift:26)
- `var storedItems: [MediaItem]` (Backend/Library/FavoritesStore.swift:27)
- `init(_ write: borrowing LibraryWrite, libraryCopy: (MediaItem) -> URL? = { OfflineDownloadManager.libraryURL(forRemoteID: $0.id) })` (Backend/Library/FavoritesStore.swift:29)
- `static func loadStoredItems(itemsKey: String, saved: [MediaItem]?, fileName: String, defaults: FileDefaults = .shared) -> (items: [MediaItem], moved: Bool)` (Backend/Library/FavoritesStore.swift:62)
- `nonisolated static func stableKey(_ id: String) -> String` (Backend/Library/FavoritesStore.swift:79)
- `nonisolated static func restoredItems(_ items: [MediaItem]) -> [MediaItem]` (Backend/Library/FavoritesStore.swift:83)
- `func set(_ write: borrowing LibraryWrite, _ item: MediaItem, favorite on: Bool)` (Backend/Library/FavoritesStore.swift:102)
- `func toggle(_ write: borrowing LibraryWrite, _ item: MediaItem)` (Backend/Library/FavoritesStore.swift:106)
- `func moveDownloaded(_ write: borrowing LibraryWrite, streamIDs: [String], to copy: MediaItem)` (Backend/Library/FavoritesStore.swift:119)
- `func remember(_ write: borrowing LibraryWrite, _ items: [MediaItem])` (Backend/Library/FavoritesStore.swift:128)
- `func item(forSourceID id: String) -> MediaItem?` (Backend/Library/FavoritesStore.swift:134)
- `static let shared` (Backend/State/LibraryState.swift:172)
- `func clearWithoutToken()` (Debug/LibraryWriteProbes.swift:26)

### LibraryAlbumIndex (struct)

Declared: `Backend/Library/LibraryAlbumIndex.swift:3`

Used by 3 files: `Backend/Albums/AlbumVersions.swift` 1, `Backend/Library/MediaLibrary.swift` 3, `Backend/Search/SearchProvider.swift` 1

Uses: AlbumEditionKey, AlbumEditions, AlbumOrder, ArtistCredits, LocalAlbum, MediaItem, MediaLibrary, MediaLibrary.DuplicateCandidates, SameRecordings, VersionDuplicates

- `let version: Int` (Backend/Library/LibraryAlbumIndex.swift:4)
- `static let empty` (Backend/Library/LibraryAlbumIndex.swift:11)
- `init(albums: [LocalAlbum], version: Int)` (Backend/Library/LibraryAlbumIndex.swift:13)
- `static func artistKeys(_ name: String) -> Set<String>` (Backend/Library/LibraryAlbumIndex.swift:36)
- `func album(id: String) -> LocalAlbum?` (Backend/Library/LibraryAlbumIndex.swift:40)
- `func versions(of album: LocalAlbum) -> [LocalAlbum]` (Backend/Library/LibraryAlbumIndex.swift:42)
- `func sameArtist(as album: LocalAlbum) -> [LocalAlbum]` (Backend/Library/LibraryAlbumIndex.swift:51)
- `func sameTitle(as album: LocalAlbum) -> [LocalAlbum]` (Backend/Library/LibraryAlbumIndex.swift:59)
- `func recordings(same: (String, String) -> Bool) -> SameRecordings` (Backend/Library/LibraryAlbumIndex.swift:68)
- `func allSoundPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/LibraryAlbumIndex.swift:73)
- `func versionPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/LibraryAlbumIndex.swift:77)
- `func soundPairs(of tracks: [MediaItem]) -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/LibraryAlbumIndex.swift:92)

### LibraryFirstScreen (struct)

Declared: `Backend/Library/LibraryFirstScreen.swift:3`

Used by 1 files: `Backend/Library/MediaLibrary.swift` 2

Uses: LocalAlbum, MediaLibrary, SavedFile, Work

- `static let currentVersion` (Backend/Library/LibraryFirstScreen.swift:4)
- `let version: Int` (Backend/Library/LibraryFirstScreen.swift:14)
- `let tiles: [Tile]` (Backend/Library/LibraryFirstScreen.swift:15)
- `let recent: [Int]` (Backend/Library/LibraryFirstScreen.swift:16)
- `init(albums: [LocalAlbum], home: String = NSHomeDirectory())` (Backend/Library/LibraryFirstScreen.swift:18)
- `func shelf(home: String = NSHomeDirectory()) -> (albums: [LocalAlbum], recent: [LocalAlbum])?` (Backend/Library/LibraryFirstScreen.swift:27)
- `static func artworkKey(_ url: URL?, home: String) -> String?` (Backend/Library/LibraryFirstScreen.swift:37)
- `static func artworkURL(_ key: String?, home: String) -> URL?` (Backend/Library/LibraryFirstScreen.swift:47)
- `static let file` (Backend/Library/LibraryFirstScreen.swift:64)
- `static func saved() -> (albums: [LocalAlbum], recent: [LocalAlbum])?` (Backend/Library/LibraryFirstScreen.swift:70)
- `static func save(albums: [LocalAlbum], to target: SavedFile<LibraryFirstScreen> = file)` (Backend/Library/LibraryFirstScreen.swift:74)

### LibraryFirstScreen.Tile (struct)

Declared: `Backend/Library/LibraryFirstScreen.swift:6`

Used by: no other file.

Uses: LocalAlbum, MediaLibrary, SavedFile, Work

- `let id: String` (Backend/Library/LibraryFirstScreen.swift:7)
- `let title: String` (Backend/Library/LibraryFirstScreen.swift:8)
- `let artist: String` (Backend/Library/LibraryFirstScreen.swift:9)
- `let artwork: String?` (Backend/Library/LibraryFirstScreen.swift:10)
- `let year: Int?` (Backend/Library/LibraryFirstScreen.swift:11)

### LibraryScanner (enum)

Declared: `Backend/Library/LibraryScanner.swift:5`

Used by 5 files: `Backend/Artwork/ArtworkStore.swift` 6, `Backend/Library/LibraryDisk.swift` 11, `Backend/Library/MediaLibrary.swift` 4, `Backend/Library/MusicFolderWatch.swift` 2, `Backend/Support/StorageBreakdown.swift` 1

Uses: Activity, AppDataRegistry, ArtworkStore, CleanLibrary, Covers, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, DownloadNames, DuplicateLibrary, EmptiedFolder, FLACTags, LibraryArchive, MediaItem, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `static let lyricExtensions: Set<String>` (Backend/Library/LibraryScanner.swift:12)
- `static let imageExtensions: Set<String>` (Backend/Library/LibraryScanner.swift:13)
- `static func isNumericGenreCode(_ value: String) -> Bool` (Backend/Library/LibraryScanner.swift:17)
- `static let supportedExtensions: Set<String>` (Backend/Library/LibraryScanner.swift:21)
- `static var archiveFolder: URL` (Backend/Library/LibraryScanner.swift:32)
- `static func archiveFile(at url: URL) throws -> ArchiveResult` (Backend/Library/LibraryScanner.swift:36)
- `static func removeEmptiedFolder(_ emptied: EmptiedFolder) -> Bool` (Backend/Library/LibraryScanner.swift:55)
- `static func canOfferRemoval(of folderURL: URL) -> Bool` (Backend/Library/LibraryScanner.swift:60)
- `static func contentNames(of folderURL: URL, in entries: [String: DatabaseStore.StoredEntry]) -> [String]` (Backend/Library/LibraryScanner.swift:67)
- `static func albumHasLocalFiles(_ tracks: [MediaItem]) -> Bool` (Backend/Library/LibraryScanner.swift:82)
- `static func archiveAlbum(tracks: [MediaItem]) -> LibraryArchive` (Backend/Library/LibraryScanner.swift:86)
- `static func scanIncremental( onPlanned: () async -> Void = {}, onProgress: ([MediaItem]) async -> Void = { _ in } ) async -> [MediaItem]` (Backend/Library/LibraryScanner.swift:104)
- `static func mergingReparse(_ fresh: MediaItem, over old: MediaItem?, fallbackTitle: String) -> (item: MediaItem, fromOldRow: Bool)` (Backend/Library/LibraryScanner.swift:211)
- `static func identityKey(_ item: MediaItem) -> String` (Backend/Library/LibraryScanner.swift:235)
- `static func mergingProgress(_ shown: [MediaItem], with batch: [MediaItem]) -> [MediaItem]` (Backend/Library/LibraryScanner.swift:237)
- `static func planScan(urls: [URL], modifiedTimes: [String: TimeInterval], oldEntries: [String: DatabaseStore.StoredEntry]) -> ScanPlan` (Backend/Library/LibraryScanner.swift:248)
- `static func ensureVisibleFolder()` (Backend/Library/LibraryScanner.swift:263)
- `static func importFile(from sourceURL: URL) async throws -> MediaItem` (Backend/Library/LibraryScanner.swift:283)
- `static let reservedFolderNames: Set<String>` (Backend/Library/LibraryScanner.swift:308)
- `static func isReserved(_ path: String, under root: String) -> Bool` (Backend/Library/LibraryScanner.swift:310)
- `static func isGenreIdentifier(_ identifier: String) -> Bool` (Backend/Library/LibraryScanner.swift:344)
- `static func track(for url: URL, fallbackTitle: String) async throws -> MediaItem` (Backend/Library/LibraryScanner.swift:349)
- `static func fileTrack(for url: URL, fallbackTitle: String) async throws -> MediaItem` (Backend/Library/LibraryScanner.swift:354)
- `static func listArchivedFiles() -> [ArchivedAudioFile]` (Backend/Library/LibraryScanner.swift:462)
- `static func restoreArchivedFile(_ url: URL) throws -> URL` (Backend/Library/LibraryScanner.swift:484)
- `static func deleteArchivedFile(_ url: URL) throws` (Backend/Library/LibraryScanner.swift:492)
- `static func archivedInfo(for archived: URL) -> MediaItem?` (Backend/Library/LibraryScanner.swift:508)
- `static func loadArchivedInfo(for archived: URL) async -> MediaItem?` (Backend/Library/LibraryScanner.swift:512)
- `static func emptyArchive() throws` (Backend/Library/LibraryScanner.swift:516)
- `static func importAnyItem(from sourceURL: URL) async throws -> Int` (Backend/Library/LibraryScanner.swift:531)
- `static func importFolderName(_ raw: String) -> String` (Backend/Library/LibraryScanner.swift:590)
- `static func extractZIPArchive(at zipURL: URL, into destinationFolder: URL) throws -> Int` (Backend/Library/LibraryScanner.swift:597)

### LibraryScanner.ArchiveResult (struct)

Declared: `Backend/Library/LibraryScanner.swift:99`

Used by: no other file.

Uses: Activity, AppDataRegistry, ArtworkStore, CleanLibrary, Covers, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, DownloadNames, DuplicateLibrary, EmptiedFolder, FLACTags, LibraryArchive, LibraryScanner.ArchivedAudioFile, LibraryScanner.ImportError, LibraryScanner.ScanPlan, MediaItem, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `let archivedURL: URL` (Backend/Library/LibraryScanner.swift:100)
- `let emptiedFolder: EmptiedFolder?` (Backend/Library/LibraryScanner.swift:101)

### LibraryScanner.ArchivedAudioFile (struct)

Declared: `Backend/Library/LibraryScanner.swift:454`

Used by: no other file.

Uses: Activity, AppDataRegistry, ArtworkStore, CleanLibrary, Covers, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, DownloadNames, DuplicateLibrary, EmptiedFolder, FLACTags, LibraryArchive, LibraryScanner.ArchiveResult, LibraryScanner.ImportError, LibraryScanner.ScanPlan, MediaItem, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `var id: String` (Backend/Library/LibraryScanner.swift:455)
- `let url: URL` (Backend/Library/LibraryScanner.swift:456)
- `let filename: String` (Backend/Library/LibraryScanner.swift:457)
- `let byteSize: Int64` (Backend/Library/LibraryScanner.swift:458)
- `let modifiedDate: Date` (Backend/Library/LibraryScanner.swift:459)

### LibraryScanner.ImportError (enum)

Declared: `Backend/Library/LibraryScanner.swift:6`

Used by: no other file.

Uses: Activity, AppDataRegistry, ArtworkStore, CleanLibrary, Covers, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, DownloadNames, DuplicateLibrary, EmptiedFolder, FLACTags, LibraryArchive, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.ScanPlan, MediaItem, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

Cases: unsupportedFormat, copyFailed, unreadable

### LibraryScanner.ScanPlan (struct)

Declared: `Backend/Library/LibraryScanner.swift:243`

Used by: no other file.

Uses: Activity, AppDataRegistry, ArtworkStore, CleanLibrary, Covers, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, DownloadNames, DuplicateLibrary, EmptiedFolder, FLACTags, LibraryArchive, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.ImportError, MediaItem, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `let toParse: [URL]` (Backend/Library/LibraryScanner.swift:244)
- `let removedPaths: [String]` (Backend/Library/LibraryScanner.swift:245)

### LibrarySearch (struct)

Declared: `Backend/Library/LocalSearchIndex.swift:48`

Used by: no other file.

Uses: CatalogRegroup.Output, LibraryHit, LocalAlbum, LocalSearchIndex, MediaItem, MediaLibrary

- `init(songs: [MediaItem], albums: [LocalAlbum])` (Backend/Library/LocalSearchIndex.swift:75)
- `func hits(_ raw: String) -> (songs: [MediaItem], albums: [LocalAlbum])` (Backend/Library/LocalSearchIndex.swift:89)
- `func ranked(_ raw: String) -> [Hit]` (Backend/Library/LocalSearchIndex.swift:97)

### LocalAlbum (struct)

Declared: `Backend/Library/MediaLibrary.swift:4`; extended: `Backend/Models/SourceState.swift:28`

Used by 39 files: `App/ContentView.swift` 1, `Backend/Albums/AlbumMergeSuggestions.swift` 3, `Backend/Albums/AlbumVersions.swift` 30, `Backend/Artwork/Covers.swift` 1, `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/LibraryAlbumIndex.swift` 16, `Backend/Library/LibraryFirstScreen.swift` 7, `Backend/Library/LocalSearchIndex.swift` 10, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Search/AlbumFactsStore.swift` 3, `Backend/State/LibraryArtistIndex.swift` 3, `Backend/State/LibraryChange.swift` 1, `Backend/State/LibraryFiles.swift` 6, `Backend/State/LibraryState.swift` 18, `Backend/State/LibraryStateAlbums.swift` 2, `Backend/State/LibraryStateFiles.swift` 1, `Backend/State/LibraryStateLists.swift` 4, `Debug/CornersView.swift` 2, `Debug/LaunchHooks.swift` 1, `Views/Album/AlbumActionMenu.swift` 9, `Views/Album/AlbumEditOpen.swift` 1, `Views/Album/AlbumEditPanel.swift` 4, `Views/Album/AlbumMergerView.swift` 6, `Views/Album/AlbumZoomPush.swift` 7, `Views/Album/LocalAlbumView.swift` 20, `Views/Album/OnlineAlbumView.swift` 2, `Views/Album/TagEditorPopoverView.swift` 1, `Views/Artist/LocalArtistSections.swift` 1, `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/LibraryHome.swift` 8, `Views/Library/LibraryListsView.swift` 4, `Views/Library/LibraryView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/PinHistoryView.swift` 1, `Views/NowPlaying/TrackDestination.swift` 1, `Views/QueueTab/QueueFileRows.swift` 2, `Views/Search/SearchView+Library.swift` 1, `Views/Search/SearchView.swift` 1, `Views/Stats/RadioView.swift` 3

Uses: Activity, AlbumDownloads, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumVersions, ArtistCredits, CatalogMerge, Covers, DatabaseStore, DatabaseStore.TagOverride, DownloadNames, DownloadedVideos, FirstScan, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryLists, LibraryScanner, LibraryState, Locked, MediaItem, MediaLibrary, MediaLibrary.DuplicateCandidates, Notice, SameRecording, SameRecordings, ScanProgressList, ScanQueue, SourceState, TagOverrideMatch, TouchLog, TrackOrder, VersionDuplicates, Work

- `let id: String` (Backend/Library/MediaLibrary.swift:5)
- `let title: String` (Backend/Library/MediaLibrary.swift:6)
- `let artistName: String` (Backend/Library/MediaLibrary.swift:7)
- `let artworkURL: URL?` (Backend/Library/MediaLibrary.swift:8)
- `let tracks: [MediaItem]` (Backend/Library/MediaLibrary.swift:9)
- `var shelfYear: Int?` (Backend/Library/MediaLibrary.swift:10)
- `static func id(forKey key: String) -> String` (Backend/Library/MediaLibrary.swift:12)
- `func replacing(artworkURL: URL?) -> LocalAlbum` (Backend/Library/MediaLibrary.swift:14)
- `func replacing(tracks: [MediaItem]) -> LocalAlbum` (Backend/Library/MediaLibrary.swift:18)
- `var year: Int?` (Backend/Library/MediaLibrary.swift:22)
- `var duration: TimeInterval` (Backend/Library/MediaLibrary.swift:26)
- `func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState` (Backend/Models/SourceState.swift:29)

### LocalSearchIndex (class)

Declared: `Backend/Library/LocalSearchIndex.swift:5`

Used by 1 files: `Backend/Library/LibraryDisk.swift` 2

Uses: CatalogRegroup.Output, LibraryHit, LibrarySearch, LocalAlbum, MediaItem, MediaLibrary

- `static let shared` (Backend/Library/LocalSearchIndex.swift:6)
- `private(set) var songs: [MediaItem]` (Backend/Library/LocalSearchIndex.swift:10)
- `private(set) var albums: [LocalAlbum]` (Backend/Library/LocalSearchIndex.swift:11)
- `init<Albums: Publisher>(following albums: Albums) where Albums.Output == [LocalAlbum], Albums.Failure == Never` (Backend/Library/LocalSearchIndex.swift:16)
- `func search(_ raw: String) -> (songs: [MediaItem], albums: [LocalAlbum])` (Backend/Library/LocalSearchIndex.swift:35)
- `func ranked(_ raw: String) -> [Hit]` (Backend/Library/LocalSearchIndex.swift:39)
- `nonisolated static func hits(_ raw: String, songs: [MediaItem], albums: [LocalAlbum]) -> (songs: [MediaItem], albums: [LocalAlbum])` (Backend/Library/LocalSearchIndex.swift:43)

### MediaLibrary (class)

Declared: `Backend/Library/MediaLibrary.swift:90`; extended: `Backend/Library/MediaLibrary.swift:664`, `Backend/Library/MediaLibrary.swift:752`

Used by 13 files: `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Downloads/AutoLibraryDownloader.swift` 3, `Backend/Library/DatabaseStore.swift` 3, `Backend/Library/LibraryAlbumIndex.swift` 2, `Backend/Library/LibraryDisk.swift` 9, `Backend/Library/LibraryFirstScreen.swift` 1, `Backend/Library/LocalSearchIndex.swift` 1, `Backend/Library/MusicFolderWatch.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 6, `Backend/State/LibraryState.swift` 3, `Backend/State/LibraryStateAlbums.swift` 1, `Views/Album/LocalAlbumView.swift` 4, `Views/Settings/ArtworkManagerView.swift` 1

Uses: Activity, AlbumDownloads, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumVersions, ArtistCredits, CatalogMerge, Covers, DatabaseStore, DatabaseStore.TagOverride, DownloadNames, DownloadedVideos, FirstScan, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryLists, LibraryScanner, LibraryState, LocalAlbum, Locked, MediaItem, Notice, SameRecording, SameRecordings, ScanProgressList, ScanQueue, TagOverrideMatch, TouchLog, TrackOrder, VersionDuplicates, Work

- `static let shared` (Backend/Library/MediaLibrary.swift:91)
- `private(set) var albums: [LocalAlbum]` (Backend/Library/MediaLibrary.swift:93)
- `var recentAlbums: [LocalAlbum]` (Backend/Library/MediaLibrary.swift:107)
- `nonisolated static func recentIndices(_ albums: [LocalAlbum]) -> [Int]` (Backend/Library/MediaLibrary.swift:114)
- `private(set) var isFullyLoaded` (Backend/Library/MediaLibrary.swift:118)
- `func ready() async` (Backend/Library/MediaLibrary.swift:122)
- `private(set) var albumIndex: LibraryAlbumIndex` (Backend/Library/MediaLibrary.swift:125)
- `private(set) var albumsVersion` (Backend/Library/MediaLibrary.swift:126)
- `var albumIndexIsCurrent: Bool` (Backend/Library/MediaLibrary.swift:127)
- `func versions(of album: LocalAlbum) -> [LocalAlbum]` (Backend/Library/MediaLibrary.swift:129)
- `func indexed() async` (Backend/Library/MediaLibrary.swift:134)
- `private(set) var isScanning` (Backend/Library/MediaLibrary.swift:138)
- `var lastImportError: Notice?` (Backend/Library/MediaLibrary.swift:143)
- `nonisolated static func callers(_ symbols: [String], skip: Int, take: Int) -> [String]` (Backend/Library/MediaLibrary.swift:191)
- `nonisolated static func databaseChanged()` (Backend/Library/MediaLibrary.swift:197)
- `func refreshAfterTagEdit() async` (Backend/Library/MediaLibrary.swift:292)
- `func refresh(forceScan: Bool = false) async` (Backend/Library/MediaLibrary.swift:298)
- `func republishCachedLibrary() async` (Backend/Library/MediaLibrary.swift:355)
- `nonisolated static func fingerprint(of tracks: [MediaItem]) -> Set<String>` (Backend/Library/MediaLibrary.swift:391)
- `private(set) var hasScannedOnce` (Backend/Library/MediaLibrary.swift:397)
- `func importFiles(at urls: [URL]) async` (Backend/Library/MediaLibrary.swift:402)
- `nonisolated static func folderAlbumName(for item: MediaItem) -> String?` (Backend/Library/MediaLibrary.swift:423)
- `nonisolated static func folderAlbumArtist(for item: MediaItem) -> String?` (Backend/Library/MediaLibrary.swift:428)
- `nonisolated static func groupingKey(for item: MediaItem) -> String` (Backend/Library/MediaLibrary.swift:434)
- `nonisolated static func groupingKey(for item: MediaItem, override: DatabaseStore.TagOverride?) -> String` (Backend/Library/MediaLibrary.swift:438)
- `nonisolated static func fillingAlbumArtist(_ tracks: [MediaItem]) -> [MediaItem]` (Backend/Library/MediaLibrary.swift:456)
- `nonisolated static func creditNames(_ credit: String) -> [String]` (Backend/Library/MediaLibrary.swift:481)
- `nonisolated static func leadCredit(_ credits: Set<String>) -> String?` (Backend/Library/MediaLibrary.swift:487)
- `nonisolated static func albumTagTitle(_ item: MediaItem) -> String?` (Backend/Library/MediaLibrary.swift:495)
- `nonisolated static func mergingSameTagFolders(_ groups: [String: [MediaItem]]) -> [String: [MediaItem]]` (Backend/Library/MediaLibrary.swift:501)
- `nonisolated static func mergingGuestCredits(_ groups: [String: [MediaItem]]) -> [String: [MediaItem]]` (Backend/Library/MediaLibrary.swift:525)
- `nonisolated static func group(intoAlbums tracks: [MediaItem], viewDiscs: [String: Int] = Covers.albumViewDiscs()) -> [LocalAlbum]` (Backend/Library/MediaLibrary.swift:554)
- `func duplicateCopies(of tracks: [MediaItem]) -> [String: [DuplicateCopy]]` (Backend/Library/MediaLibrary.swift:696)
- `func checkDuplicateSounds(of tracks: [MediaItem]) async -> Bool` (Backend/Library/MediaLibrary.swift:700)
- `func duplicateRecordings() -> SameRecordings?` (Backend/Library/MediaLibrary.swift:713)
- `func uncheckedDuplicatePairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/MediaLibrary.swift:718)
- `func duplicateVersionPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/MediaLibrary.swift:723)
- `nonisolated static func duplicateCandidates(in albums: [LocalAlbum]) -> DuplicateCandidates` (Backend/Library/MediaLibrary.swift:727)
- `func artistName(for track: MediaItem) -> String?` (Backend/Library/MediaLibrary.swift:753)

### MediaLibrary.DuplicateCandidates (struct)

Declared: `Backend/Library/MediaLibrary.swift:674`

Used by 1 files: `Backend/Library/LibraryAlbumIndex.swift` 1

Uses: Activity, AlbumDownloads, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumVersions, ArtistCredits, CatalogMerge, Covers, DatabaseStore, DatabaseStore.TagOverride, DownloadNames, DownloadedVideos, FirstScan, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryLists, LibraryScanner, LibraryState, LocalAlbum, Locked, MediaItem, Notice, SameRecording, SameRecordings, ScanProgressList, ScanQueue, TagOverrideMatch, TouchLog, TrackOrder, VersionDuplicates, Work

- `let byTrack: [String: [VersionDuplicates.Entry]]` (Backend/Library/MediaLibrary.swift:675)
- `let release: [String: Int]` (Backend/Library/MediaLibrary.swift:676)
- `let versions: [String: [String]]` (Backend/Library/MediaLibrary.swift:677)
- `var allEntries: [VersionDuplicates.Entry]` (Backend/Library/MediaLibrary.swift:679)
- `func entries(for tracks: [MediaItem]) -> [VersionDuplicates.Entry]` (Backend/Library/MediaLibrary.swift:684)

### MusicFolderWatch (class)

Declared: `Backend/Library/MusicFolderWatch.swift:4`; extended: `Backend/Library/MusicFolderWatch.swift:49`

Used by 2 files: `Views/Library/LibraryView.swift` 3, `Views/Settings/DirectoryListingView.swift` 1

Uses: DatabaseStore, LibraryScanner, MainQueueFilePresenter, MediaLibrary, MusicFolderChange, MusicFolderWatchSwitch, TouchLog

- `static let shared` (Backend/Library/MusicFolderWatch.swift:5)
- `nonisolated var presentedItemURL: URL?` (Backend/Library/MusicFolderWatch.swift:8)
- `func resume()` (Backend/Library/MusicFolderWatch.swift:10)
- `func stop()` (Backend/Library/MusicFolderWatch.swift:21)
- `nonisolated func presentedSubitemDidChange(at url: URL)` (Backend/Library/MusicFolderWatch.swift:26)
- `nonisolated func presentedSubitemDidAppear(at url: URL)` (Backend/Library/MusicFolderWatch.swift:30)
- `nonisolated func presentedSubitem(at oldURL: URL, didMoveTo newURL: URL)` (Backend/Library/MusicFolderWatch.swift:34)
- `static func contents(of folder: URL, isRoot: Bool) -> (folders: [URL], songFiles: [URL])?` (Backend/Library/MusicFolderWatch.swift:50)

### OfflineDownloadManager (class)

Declared: `Backend/Library/OfflineDownloadManager.swift:24`

Used by 11 files: `Backend/Clean/CleanPipeline.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 4, `Backend/Downloads/Downloads.swift` 28, `Backend/Downloads/OwnCopies.swift` 6, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/LibraryDisk.swift` 2, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 2, `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryMirrors.swift` 1, `Backend/State/LibraryState.swift` 1, `Backend/State/LibraryStateFiles.swift` 4

Uses: Activity, AlbumDownloads, AlbumEditionKey, AutoLibraryDownloader, BatchStatusLines, CacheMisses, Covers, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadFailure, DownloadHostGate, DownloadKeepAlive, DownloadLanes, DownloadNames, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, TrackerTakes, Work

- `static let shared` (Backend/Library/OfflineDownloadManager.swift:25)
- `private(set) var jobs: [String: JobProgress]` (Backend/Library/OfflineDownloadManager.swift:35)
- `private(set) var activeBatchStatus: String?` (Backend/Library/OfflineDownloadManager.swift:36)
- `nonisolated static func loadRemap() -> [String: String]` (Backend/Library/OfflineDownloadManager.swift:46)
- `nonisolated static func downloadedMusicVideoIDs() -> Set<String>` (Backend/Library/OfflineDownloadManager.swift:65)
- `nonisolated static func rebased(_ raw: [String: String], documents docs: String) -> [String: String]` (Backend/Library/OfflineDownloadManager.swift:81)
- `nonisolated static func recordRemap(remoteID: String, localURL: URL)` (Backend/Library/OfflineDownloadManager.swift:96)
- `nonisolated static func recordFallbackMatch(remoteID: String, localURL: URL)` (Backend/Library/OfflineDownloadManager.swift:107)
- `nonisolated static func fallbackMatchURL(forRemoteID remoteID: String) -> URL?` (Backend/Library/OfflineDownloadManager.swift:116)
- `nonisolated static func localURL(forRemoteID remoteID: String) -> URL?` (Backend/Library/OfflineDownloadManager.swift:124)
- `nonisolated static func libraryURL(forRemoteID remoteID: String) -> URL?` (Backend/Library/OfflineDownloadManager.swift:132)
- `nonisolated static func forgetDownload(remoteID: String)` (Backend/Library/OfflineDownloadManager.swift:138)
- `nonisolated static func forgetDownload(localPath: String)` (Backend/Library/OfflineDownloadManager.swift:148)
- `nonisolated static func forgetJobs(_ ids: Set<String>)` (Backend/Library/OfflineDownloadManager.swift:161)
- `nonisolated static func remoteIDs(forLocalPath path: String) -> [String]` (Backend/Library/OfflineDownloadManager.swift:176)
- `nonisolated static func isDownloadedCopy(localPath: String) -> Bool` (Backend/Library/OfflineDownloadManager.swift:182)
- `nonisolated static func retiredRows(file: SavedFile<[String: MediaItem]> = retiredRowsFile, defaults: FileDefaults = .shared) -> [String: MediaItem]` (Backend/Library/OfflineDownloadManager.swift:191)
- `nonisolated static func stashRetiredStreamRow(_ item: MediaItem)` (Backend/Library/OfflineDownloadManager.swift:209)
- `nonisolated static func takeRetiredStreamRows(matching ids: [String]) -> [MediaItem]` (Backend/Library/OfflineDownloadManager.swift:229)
- `static func localFallback(for item: MediaItem) async -> URL?` (Backend/Library/OfflineDownloadManager.swift:253)
- `nonisolated static func localMatch(for item: MediaItem, in albums: [LocalAlbum]) -> URL?` (Backend/Library/OfflineDownloadManager.swift:279)
- `nonisolated static func twinSong(_ item: MediaItem) -> LibraryTwin.Song` (Backend/Library/OfflineDownloadManager.swift:286)
- `func state(for id: String) -> JobProgress?` (Backend/Library/OfflineDownloadManager.swift:291)
- `nonisolated static func reserveDownloadFile(_ url: URL) -> URL` (Backend/Library/OfflineDownloadManager.swift:299)
- `nonisolated static func releaseDownloadFile(_ url: URL)` (Backend/Library/OfflineDownloadManager.swift:307)
- `func download(_ item: MediaItem, to destination: DownloadDestination = .library, resolvedStreamURL: URL? = nil, refreshAfter: Bool = true, writes: DownloadBatchWrites? = nil) async -> URL?` (Backend/Library/OfflineDownloadManager.swift:318)
- `nonisolated static func remainingBatch(_ saved: PendingBatch, failedIDs: Set<String>, online: Bool = true) -> PendingBatch?` (Backend/Library/OfflineDownloadManager.swift:556)
- `nonisolated static func pendingBatches(file: SavedFile<[PendingBatch]> = pendingBatchesFile, defaults: FileDefaults = .shared) -> [PendingBatch]` (Backend/Library/OfflineDownloadManager.swift:567)
- `nonisolated static func isRemovedFromLibrary(_ id: String) -> Bool` (Backend/Library/OfflineDownloadManager.swift:619)
- `static func userAskedFor(ids: [String])` (Backend/Library/OfflineDownloadManager.swift:623)
- `nonisolated static func cancelDownloads(ids: Set<String>)` (Backend/Library/OfflineDownloadManager.swift:628)
- `func cancel(ids: Set<String>)` (Backend/Library/OfflineDownloadManager.swift:641)
- `nonisolated static func uncancel(ids: [String])` (Backend/Library/OfflineDownloadManager.swift:648)
- `nonisolated static func resumable(_ batches: [PendingBatch]) -> [PendingBatch]` (Backend/Library/OfflineDownloadManager.swift:658)
- `func resumePendingBatches() async` (Backend/Library/OfflineDownloadManager.swift:664)
- `static func discardAutomaticBatches()` (Backend/Library/OfflineDownloadManager.swift:688)
- `func isDownloading(_ id: String) -> Bool` (Backend/Library/OfflineDownloadManager.swift:692)
- `func downloadSong(_ item: MediaItem, to destination: DownloadDestination = .library, resolvedStreamURL: URL? = nil, resuming resumeID: UUID? = nil) async -> URL?` (Backend/Library/OfflineDownloadManager.swift:698)
- `func downloadBatch(_ items: [MediaItem], resolvedURLs: [String: URL] = [:], label: String, refreshAfter: Bool = true, keepLatestOnly: Bool = true, resuming resumeID: UUID? = nil, automatic: Bool = false) async` (Backend/Library/OfflineDownloadManager.swift:717)
- `nonisolated static func makeRepairedItem(savedURL: URL, cleanTitle: String, item: MediaItem, repairedAlbum: String?, repairedArt: URL?, existing: MediaItem?) -> (item: MediaItem, modified: TimeInterval)?` (Backend/Library/OfflineDownloadManager.swift:812)
- `static func flushBatchWrites(repairs: [OfflineDownloadManager.DownloadBatchWrites.PendingRepair], retiredIDs: Set<String>, reapplyingTagEdits: Bool = false)` (Backend/Library/OfflineDownloadManager.swift:843)
- `nonisolated static func applyingBatchWrites(to entries: [String: DatabaseStore.StoredEntry], repairs: [DownloadBatchWrites.PendingRepair], retiredIDs: Set<String>, overrides: [String: DatabaseStore.TagOverride]? = nil, isCancelled: (String) -> Bool) -> [String: DatabaseStore.StoredEntry]` (Backend/Library/OfflineDownloadManager.swift:860)

### OfflineDownloadManager.DownloadBatchWrites (class)

Declared: `Backend/Library/OfflineDownloadManager.swift:533`

Used by 2 files: `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 1

Uses: Activity, AlbumDownloads, AlbumEditionKey, AutoLibraryDownloader, BatchStatusLines, CacheMisses, Covers, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadFailure, DownloadHostGate, DownloadKeepAlive, DownloadLanes, DownloadNames, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, TrackerTakes, Work

- `var repairs: [PendingRepair]` (Backend/Library/OfflineDownloadManager.swift:541)
- `var retiredIDs: Set<String>` (Backend/Library/OfflineDownloadManager.swift:542)

### OfflineDownloadManager.DownloadBatchWrites.PendingRepair (struct)

Declared: `Backend/Library/OfflineDownloadManager.swift:534`

Used by 2 files: `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 1

Uses: Activity, AlbumDownloads, AlbumEditionKey, AutoLibraryDownloader, BatchStatusLines, CacheMisses, Covers, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadFailure, DownloadHostGate, DownloadKeepAlive, DownloadLanes, DownloadNames, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, TrackerTakes, Work

- `let savedURL: URL` (Backend/Library/OfflineDownloadManager.swift:535)
- `let cleanTitle: String` (Backend/Library/OfflineDownloadManager.swift:536)
- `let item: MediaItem` (Backend/Library/OfflineDownloadManager.swift:537)
- `let repairedAlbum: String?` (Backend/Library/OfflineDownloadManager.swift:538)
- `let repairedArt: URL?` (Backend/Library/OfflineDownloadManager.swift:539)

### OfflineDownloadManager.JobProgress (struct)

Declared: `Backend/Library/OfflineDownloadManager.swift:27`

Used by 1 files: `Backend/Downloads/Downloads.swift` 1

Uses: Activity, AlbumDownloads, AlbumEditionKey, AutoLibraryDownloader, BatchStatusLines, CacheMisses, Covers, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadFailure, DownloadHostGate, DownloadKeepAlive, DownloadLanes, DownloadNames, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, TrackerTakes, Work

- `var progress: Double` (Backend/Library/OfflineDownloadManager.swift:28)
- `var isCompleted: Bool` (Backend/Library/OfflineDownloadManager.swift:29)
- `var localURL: URL?` (Backend/Library/OfflineDownloadManager.swift:30)
- `var error: String?` (Backend/Library/OfflineDownloadManager.swift:31)
- `var failure: DownloadFailure?` (Backend/Library/OfflineDownloadManager.swift:32)

### OfflineDownloadManager.PendingBatch (struct)

Declared: `Backend/Library/OfflineDownloadManager.swift:545`

Used by: no other file.

Uses: Activity, AlbumDownloads, AlbumEditionKey, AutoLibraryDownloader, BatchStatusLines, CacheMisses, Covers, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadFailure, DownloadHostGate, DownloadKeepAlive, DownloadLanes, DownloadNames, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.JobProgress, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, TrackerTakes, Work

- `let id: UUID` (Backend/Library/OfflineDownloadManager.swift:546)
- `let label: String` (Backend/Library/OfflineDownloadManager.swift:547)
- `let items: [MediaItem]` (Backend/Library/OfflineDownloadManager.swift:548)
- `var automatic: Bool?` (Backend/Library/OfflineDownloadManager.swift:549)
- `var attempts: Int?` (Backend/Library/OfflineDownloadManager.swift:550)
- `var favorites: Bool?` (Backend/Library/OfflineDownloadManager.swift:551)

### PlayHistoryStore (class)

Declared: `Backend/Library/PlayHistoryStore.swift:9`

Used by 4 files: `Backend/Create/CreateService.swift` 2, `Backend/History/PlayHistory.swift` 3, `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/Social/SocialProfile.swift` 1

Uses: AlbumStats, ArtistStats, Covers, DatabaseStore, FileDefaults, MediaItem, PlayArt, PlayArt.Cover, PlayHistoryEntry, PlayHistoryList, PlayedStats, SavedFile, SongLength, SongStats, StatsSortMetric, StatsSummary, StatsWindow, Work

- `static let shared` (Backend/Library/PlayHistoryStore.swift:10)
- `private(set) var entries: [PlayHistoryEntry]` (Backend/Library/PlayHistoryStore.swift:12)
- `private(set) var statsEntries: [PlayHistoryEntry]` (Backend/Library/PlayHistoryStore.swift:13)
- `private(set) var plays: [PlayHistoryEntry]` (Backend/Library/PlayHistoryStore.swift:14)
- `let landing` (Backend/Library/PlayHistoryStore.swift:20)
- `let recorded` (Backend/Library/PlayHistoryStore.swift:21)
- `private(set) var statsRevision` (Backend/Library/PlayHistoryStore.swift:23)
- `init(file: SavedFile<[PlayHistoryEntry]>, settings: FileDefaults)` (Backend/Library/PlayHistoryStore.swift:39)
- `func loaded() async` (Backend/Library/PlayHistoryStore.swift:48)
- `nonisolated static func restoredEntries(_ entries: [PlayHistoryEntry]) -> [PlayHistoryEntry]` (Backend/Library/PlayHistoryStore.swift:86)
- `func record(_ item: MediaItem, at date: Date = Date(), secondsListened: TimeInterval? = nil, completed: Bool? = nil, counted: Bool? = nil)` (Backend/Library/PlayHistoryStore.swift:95)
- `func clear()` (Backend/Library/PlayHistoryStore.swift:106)
- `func removeEntries(where isRemoved: (PlayHistoryEntry) -> Bool)` (Backend/Library/PlayHistoryStore.swift:114)
- `nonisolated static func tally(entries: [PlayHistoryEntry], window: StatsWindow, sortBy metric: StatsSortMetric, now: Date = Date()) -> StatsSummary` (Backend/Library/PlayHistoryStore.swift:141)

### PlayHistoryStore.Landing (class)

Declared: `Backend/Library/PlayHistoryStore.swift:26`

Used by: no other file.

Uses: AlbumStats, ArtistStats, Covers, DatabaseStore, FileDefaults, MediaItem, PlayArt, PlayArt.Cover, PlayHistoryEntry, PlayHistoryList, PlayedStats, SavedFile, SongLength, SongStats, StatsSortMetric, StatsSummary, StatsWindow, Work

- `fileprivate(set) var isDone` (Backend/Library/PlayHistoryStore.swift:27)

### PlaylistStore (class)

Declared: `Backend/Library/PlaylistStore.swift:5`; extended: `Backend/State/LibraryState.swift:167`, `Debug/LibraryWriteProbes.swift:21`

Used by 7 files: `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Create/CreateService.swift` 2, `Backend/Downloads/AutoLibraryDownloader.swift` 2, `Backend/History/HistoryStore.swift` 5, `Backend/History/SessionRecorder.swift` 1, `Backend/State/LibraryMirrors.swift` 1, `Views/History/LibraryChangesView.swift` 1

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumFactsStore, AlbumLookup, AlbumOrder, AlbumRemoval, ArchiveTitle, ArchivedSong, Covers, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, DownloadJobSnapshot, EmptiedFolder, FavoriteMove, FavoriteMove.Favorites, FavoritesFile, FavoritesStore, HistoryStore, LibraryArchive, LibraryChange, LibraryDuplicatePairs, LibraryEditOffer, LibraryEditUndo, LibraryFiles, LibraryHit, LibraryImport, LibraryLists, LibraryMirror, LibraryMirrors, LibraryOperation, LibraryShelf, LibrarySongSort, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriteProbes, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, PlaylistBook, PlaylistEdit, PlaylistHistoryChange, PlaylistState, SameRecordings, SavedFileFormat, SavedRead, SongCover.Shown, SongKey, TouchLog, UserPlaylist, VersionDuplicates, VersionedMemo, Work

- `let shelf: LibraryShelf<[UserPlaylist]>` (Backend/Library/PlaylistStore.swift:6)
- `nonisolated static var savedItems: [MediaItem]` (Backend/Library/PlaylistStore.swift:11)
- `var playlists: [UserPlaylist]` (Backend/Library/PlaylistStore.swift:15)
- `init(_ write: borrowing LibraryWrite)` (Backend/Library/PlaylistStore.swift:17)
- `func playlist(_ id: UUID) -> UserPlaylist?` (Backend/Library/PlaylistStore.swift:27)
- `nonisolated static func restoredPlaylists(_ playlists: [UserPlaylist]) -> [UserPlaylist]` (Backend/Library/PlaylistStore.swift:31)
- `func create(_ write: borrowing LibraryWrite, id: UUID, name: String)` (Backend/Library/PlaylistStore.swift:40)
- `func replaceArtwork(_ write: borrowing LibraryWrite, file: URL, where match: (MediaItem) -> Bool)` (Backend/Library/PlaylistStore.swift:46)
- `func rename(_ write: borrowing LibraryWrite, id: UUID, name: String)` (Backend/Library/PlaylistStore.swift:52)
- `func delete(_ write: borrowing LibraryWrite, id: UUID)` (Backend/Library/PlaylistStore.swift:58)
- `func add(_ write: borrowing LibraryWrite, _ items: [MediaItem], to id: UUID)` (Backend/Library/PlaylistStore.swift:64)
- `func remove(_ write: borrowing LibraryWrite, itemID: String, from id: UUID)` (Backend/Library/PlaylistStore.swift:72)
- `func reorder(_ write: borrowing LibraryWrite, id: UUID, orderedItemIDs: [String])` (Backend/Library/PlaylistStore.swift:78)
- `func move(_ write: borrowing LibraryWrite, itemIDs: [String], from source: UUID, to target: UUID)` (Backend/Library/PlaylistStore.swift:84)
- `func applyHistory(_ write: borrowing LibraryWrite, _ targets: [(UUID, PlaylistState?)], kind: LibraryOperation.Kind, undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) async -> Bool` (Backend/Library/PlaylistStore.swift:91)
- `static let shared` (Backend/State/LibraryState.swift:168)
- `func wipeWithoutToken()` (Debug/LibraryWriteProbes.swift:22)

### ScanQueue (struct)

Declared: `Backend/Library/ScanQueue.swift:1`

Used by 1 files: `Backend/Library/MediaLibrary.swift` 1

- `private(set) var isRunning` (Backend/Library/ScanQueue.swift:2)
- `mutating func request(forced: Bool) -> Bool` (Backend/Library/ScanQueue.swift:5)
- `mutating func finish() -> Bool` (Backend/Library/ScanQueue.swift:14)

### TagOverrideMatch (enum)

Declared: `Backend/Library/TagOverrideMatch.swift:3`

Used by 3 files: `Backend/Library/DatabaseStore.swift` 3, `Backend/Library/LibraryScanner.swift` 1, `Backend/Library/MediaLibrary.swift` 1

- `static func filename(ofKey key: String) -> String` (Backend/Library/TagOverrideMatch.swift:4)
- `static func keysByFilename(_ keys: some Sequence<String>) -> [String: [String]]` (Backend/Library/TagOverrideMatch.swift:9)
- `static func lone<Value>(named name: String, in map: [String: Value], byFilename: [String: [String]]?, isMissing: (String) -> Bool) -> Value?` (Backend/Library/TagOverrideMatch.swift:13)

### TrackOrder (enum)

Declared: `Backend/Library/TrackOrder.swift:3`

Used by 1 files: `Backend/Library/MediaLibrary.swift` 2

Uses: MediaItem

- `nonisolated static func sorted(_ tracks: [MediaItem]) -> [MediaItem]` (Backend/Library/TrackOrder.swift:4)
- `nonisolated static func inOrder(_ lhs: MediaItem, _ rhs: MediaItem) -> Bool` (Backend/Library/TrackOrder.swift:8)

## Extensions here of types from elsewhere

### ArtistCredits (from Core-Library)

Extended in: `Backend/Library/MediaLibrary.swift:31`

- `static func learn(from tracks: [MediaItem])` (Backend/Library/MediaLibrary.swift:45)
- `static func relearn(from tracks: [MediaItem])` (Backend/Library/MediaLibrary.swift:50)
- `static func primary(_ credit: String) -> String` (Backend/Library/MediaLibrary.swift:54)
- `static func names(_ credit: String) -> [String]` (Backend/Library/MediaLibrary.swift:58)

### FavoritesFile (from Core-Library)

Extended in: `Backend/Library/FavoritesStore.swift:4`


### FileManager (a system type)

Extended in: `Backend/Library/LibraryScanner.swift:712`

- `func unusedURL(for url: URL, alsoTaken: (URL) -> Bool = { _ in false }) -> URL` (Backend/Library/LibraryScanner.swift:713)
- `func importDestination(for source: URL, named name: String? = nil, in folder: URL) -> URL?` (Backend/Library/LibraryScanner.swift:726)
- `func copyReplacing(from source: URL, to destination: URL) throws` (Backend/Library/LibraryScanner.swift:733)

### LibraryFiles (from Backend-State)

Extended in: `Backend/Library/LibraryDisk.swift:3`, `Backend/Library/LibraryDisk.swift:78`

- `static let disk` (Backend/Library/LibraryDisk.swift:4)

### MediaItem (from Core-Models)

Extended in: `Backend/Library/DatabaseStore.swift:600`, `Backend/Library/MediaLibrary.swift:63`

- `var listsAsMusicVideo: Bool` (Backend/Library/DatabaseStore.swift:601)
- `var libraryArtist: String` (Backend/Library/MediaLibrary.swift:64)

### PlayHistoryEntry (from Core-Library)

Extended in: `Backend/Library/PlayHistoryStore.swift:4`

- `var heardSeconds: TimeInterval` (Backend/Library/PlayHistoryStore.swift:5)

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

### addToLibrary (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:430`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:15`

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:7`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumIndex (3 types)

- MediaLibrary: `Backend/Library/MediaLibrary.swift:125`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:21`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:20`

### albumTitle (8 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- AlbumStats: `Core/Stats/PlayStats.swift:69`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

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

### applyHistory (2 types)

- LibraryState: `Backend/State/LibraryState.swift:327`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:91`

### archivedInfo (2 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:25`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:508`

### artistName (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:70`
- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:6`
- ArtistStats: `Core/Stats/PlayStats.swift:54`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- FileTags: `Core/Library/FileTags.swift:5`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:753`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:59`
- SearchLead: `Core/Search/SearchLead.swift:44`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:508`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:165`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:92`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:10`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### automatic (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:7`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:549`

### byteSize (2 types)

- ArchivedSong: `Core/Library/LibraryArchive.swift:30`
- LibraryScanner.ArchivedAudioFile: `Backend/Library/LibraryScanner.swift:458`

### cancel (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:77`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:468`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:208`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:641`

### clear (6 types)

- CleanBook: `Core/Clean/CleanRun.swift:84`
- CleanJobs: `Backend/Clean/CleanJobs.swift:59`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:106`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:82`
- SongLoudness: `Backend/Playback/SongLoudness.swift:67`
- TrailStore: `Backend/History/TrailStore.swift:51`

### contents (2 types)

- EmptiedFolder: `Core/Library/LibraryArchive.swift:10`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:50`

### create (2 types)

- PlaylistBook: `Core/Library/PlaylistBook.swift:20`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:40`

### createdAt (7 types)

- ChatRow: `Core/Models/ChatThreads.swift:12`
- CommentNotice: `Core/Comments/CommentNotice.swift:20`
- CommentReplyRow: `Core/Comments/CommentWire.swift:124`
- CommentRow: `Core/Comments/CommentWire.swift:91`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:51`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:19`
- UserPlaylist: `Core/Library/UserPlaylist.swift:7`

### currentVersion (2 types)

- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:4`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:370`

### delete (5 types)

- CommentsService: `Backend/Comments/CommentsService.swift:116`
- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:299`

### discNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:27`
- FileTags: `Core/Library/FileTags.swift:8`
- MediaItem: `Core/Models/MusicModels.swift:31`, `Core/Models/MusicModels.swift:143`
- Song: `Backend/Models/Models.swift:20`

### download (6 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:270`, `Views/Settings/ExportifyImportView.swift:289`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:318`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- RoadPacks: `Backend/History/RoadPacks.swift:73`
- SongShown: `Core/SongState/SongState.swift:43`

### downloadSong (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:64`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:698`

### duplicateCopies (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:81`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:696`

### duration (13 types)

- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:31`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:129`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:8`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### empty (3 types)

- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:11`
- PlayStats: `Core/Stats/PlayStats.swift:117`
- StatsSummary: `Core/Stats/PlayStats.swift:88`

### emptyArchive (2 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:28`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:516`

### end (14 types)

- Activity: `Backend/Support/WorkActivity.swift:76`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DownloadKeepAlive: `Backend/Library/DownloadKeepAlive.swift:31`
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
- CacheRow: `Backend/Support/WorkActivity.swift:166`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:684`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:31`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:12`
- SoundCloudLibrary.PlaylistObject: `Core/Import/WebSession/SoundCloudLibrary.swift:21`
- ZIPDirectory: `Core/Library/ZIPDirectory.swift:24`

### error (4 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:199`
- Notice: `Core/Shared/Notice.swift:20`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:31`
- SafeLog: `Core/Support/SafeLog.swift:4`

### failure (5 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:78`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:41`
- CleanRun: `Core/Clean/CleanRun.swift:106`
- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:25`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:32`

### favorites (7 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:240`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:551`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:138`
- SongShown.State: `Core/SongState/SongState.swift:23`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:57`

### file (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### filename (3 types)

- ArchivedSong: `Core/Library/LibraryArchive.swift:29`
- LibraryScanner.ArchivedAudioFile: `Backend/Library/LibraryScanner.swift:457`
- TagOverrideMatch: `Backend/Library/TagOverrideMatch.swift:4`

### fingerprint (3 types)

- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:64`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:391`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:111`

### finish (10 types)

- BoundedIntake: `Core/Shared/BoundedIntake.swift:54`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- CommentOutbox: `Core/Comments/CommentWire.swift:258`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:145`

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:5`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### genre (4 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:46`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:29`
- FileTags: `Core/Library/FileTags.swift:10`
- MediaItem: `Core/Models/MusicModels.swift:33`

### group (8 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:554`
- PlaySessions: `Core/History/PlaySessions.swift:63`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### heardSeconds (2 types)

- ListenedPlay: `Core/History/SessionArtists.swift:6`
- PlayHistoryEntry: `Backend/Library/PlayHistoryStore.swift:5`

### hits (5 types)

- CacheRow: `Backend/Support/WorkActivity.swift:167`
- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:89`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:43`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:8`
- SearchService.Section: `Backend/Search/SearchService.swift:14`

### identityKey (2 types)

- LibraryScanner: `Backend/Library/LibraryScanner.swift:235`
- ScanProgressList: `Core/Library/ScanProgressList.swift:17`

### importFiles (2 types)

- LibraryState: `Backend/State/LibraryState.swift:854`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:402`

### isCompleted (2 types)

- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:24`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:29`

### isDone (2 types)

- ImportWindow: `Core/Import/ImportWindow.swift:21`
- PlayHistoryStore.Landing: `Backend/Library/PlayHistoryStore.swift:27`

### isDownloading (2 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:692`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:17`

### isRunning (3 types)

- ScanQueue: `Backend/Library/ScanQueue.swift:2`
- TourController: `Views/Onboarding/Tour.swift:104`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:33`

### isScanning (3 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:12`
- LibraryState: `Backend/State/LibraryState.swift:784`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:138`

### item (23 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- MapTop: `Core/History/MapDays.swift:9`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:537`
- PlayArt.Cover: `Core/History/PlayArt.swift:19`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:120`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:263`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:65`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:14`

### items (21 types)

- AddToPlaylistSheet: `Views/Library/PlaylistsView.swift:281`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:54`
- ChangeCover: `Views/History/LibraryChangesView.swift:400`
- DeezerProfile.Page: `Core/Import/ImportBatch.swift:32`
- EraActionRow: `Views/Album/AlbumActionRow.swift:50`
- HistoryStore: `Backend/History/HistoryStore.swift:370`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:9`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:219`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:548`
- PickListPopover: `Views/Shared/ArrowPopover.swift:43`
- PlaylistState: `Core/History/HistoryModels.swift:9`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:79`
- ShareKit: `Views/Shared/ShareKit.swift:59`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:316`
- SongListPage: `Views/Library/SongListPage.swift:7`
- SongPages: `Views/Shared/SongPages.swift:4`
- SoundCloudLibrary.Page: `Core/Import/WebSession/SoundCloudLibrary.swift:10`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:10`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:10`
- UserPlaylist: `Core/Library/UserPlaylist.swift:6`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:10`

### jobs (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:152`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:35`

### landing (2 types)

- GlassMorph: `Views/NowPlaying/GlassMorph.swift:144`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:20`

### libraryArtist (3 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:5`
- LibraryState: `Backend/State/LibraryStateFiles.swift:4`
- MediaItem: `Backend/Library/MediaLibrary.swift:64`

### loaded (4 types)

- FirstScan: `Core/Library/FirstScan.swift:6`
- HistoryStore: `Backend/History/HistoryStore.swift:158`
- LibraryFiles: `Backend/State/LibraryFiles.swift:13`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:48`

### localID (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:133`
- SongKey: `Core/Library/SongKey.swift:28`

### localURL (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:124`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:30`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:44`

### members (2 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:178`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:50`

### modified (2 types)

- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:57`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:7`

### modifiedDate (2 types)

- ArchivedSong: `Core/Library/LibraryArchive.swift:31`
- LibraryScanner.ArchivedAudioFile: `Backend/Library/LibraryScanner.swift:459`

### move (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:166`

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### overrideKey (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:97`
- SongKey: `Core/Library/SongKey.swift:19`

### playlist (7 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:93`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:110`

### playlists (10 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:49`
- DeezerProfile: `Core/Import/ImportBatch.swift:54`
- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:134`
- LibraryOperation: `Core/History/HistoryModels.swift:96`
- LibraryState: `Backend/State/LibraryState.swift:244`
- PlaylistBook: `Core/Library/PlaylistBook.swift:10`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:15`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:31`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:71`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:18`

### plays (16 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:28`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:943`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:14`
- PlaySession: `Core/History/PlaySessions.swift:6`
- PlaySessions.Key: `Core/History/PlaySessions.swift:23`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:60`
- SocialChartSong: `Views/Social/SocialSample.swift:168`
- SocialListener: `Views/Social/SocialSample.swift:174`
- SocialRecap: `Views/Social/SocialSample.swift:95`
- SocialRecapTrack: `Views/Social/SocialSample.swift:78`
- StatsRanked: `Core/Stats/PlayStats.swift:95`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:8`
- WeeklyRecapData.Artist: `Core/Stats/WeeklyRecapData.swift:20`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:15`

### progress (12 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:98`
- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:23`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:147`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:96`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:28`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:404`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:391`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:76`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:59`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:12`
- RoadPacks: `Backend/History/RoadPacks.swift:41`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### ranked (3 types)

- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:97`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:39`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:86`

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

### ready (5 types)

- CatalogRegroup.Output: `Views/Trackers/ArtistCatalogRegroup.swift:29`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:122`
- SocialSongFind: `Core/Create/SocialSongFind.swift:36`, `Core/Create/SocialSongFind.swift:67`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:19`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:17`

### rebased (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:81`
- SongCover: `Core/Artwork/SongCover.swift:72`
- SongKey: `Core/Library/SongKey.swift:41`

### recent (4 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:22`
- ActivityFeed: `Backend/Support/WorkActivity.swift:196`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:16`
- NetworkActivityView: `Views/History/HistoryMapPieces.swift:295`

### recentAlbums (2 types)

- LibraryState: `Backend/State/LibraryStateLists.swift:13`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:107`

### record (8 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:44`
- FlightRecorder: `Debug/LaunchHooks.swift:528`
- HistoryStore: `Backend/History/HistoryStore.swift:211`
- LibraryLedger: `Backend/History/LibraryLedger.swift:188`
- NetworkActivity: `Backend/History/RoadPacks.swift:16`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:95`
- PlayedSources: `Backend/Playback/PlayedSources.swift:13`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:89`

### recordings (4 types)

- CommentsService: `Backend/Comments/CommentsService.swift:58`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:68`
- SongCopies: `Backend/Duplicates/SongCopies.swift:5`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:43`

### refresh (7 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:215`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:40`
- Lantern: `Backend/Support/Lantern+Device.swift:119`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:127`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:298`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:19`

### release (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:6`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:37`
- ClipRelease: `Core/Shared/ClipRelease.swift:12`, `Core/Shared/ClipRelease.swift:29`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:219`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:676`
- PageSwipeState: `Views/Shared/SwipePager.swift:216`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:50`

### remember (7 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:39`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:66`
- CreateService: `Backend/Create/CreateService.swift:276`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:128`
- Lantern: `Backend/Support/Lantern+Device.swift:209`
- LibraryWriter: `Backend/State/LibraryState.swift:40`
- WeeklyRecapNotifier: `Backend/Support/WeeklyRecapNotifier.swift:12`

### remoteIDs (2 types)

- MediaItem: `Core/Models/MusicModels.swift:147`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:176`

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

### removeEmptiedFolder (3 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:29`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:55`
- LibraryState: `Backend/State/LibraryState.swift:845`

### rename (2 types)

- PlaylistBook: `Core/Library/PlaylistBook.swift:28`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:52`

### reorder (4 types)

- LibraryPins: `Views/Library/LibraryPins.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:58`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:78`
- SearchService: `Backend/Search/SearchService.swift:523`

### replaceArtwork (3 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:476`
- PlaylistBook: `Core/Library/PlaylistBook.swift:78`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:46`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:72`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+Session.swift:73`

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

### search (10 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LibraryFiles: `Backend/State/LibraryFiles.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:890`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:404`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:20`
- SearchProvider: `Backend/Search/SearchProvider.swift:156`
- SearchService: `Backend/Search/SearchService.swift:126`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:14`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:102`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Core/Shared/LRUCache.swift:39`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Work/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:92`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### shade (5 types)

- AlbumBackdrop: `Views/Album/AlbumBackdrop.swift:76`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:119`
- BackroomWatermark: `Views/Shared/BackroomWatermark.swift:6`
- CoverColors: `Backend/Library/CoverColors.swift:29`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:9`

### shelf (5 types)

- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:55`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:27`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:6`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:304`
- SongComments: `Views/NowPlaying/SongComments.swift:87`

### songIDs (3 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:26`
- LibraryLists: `Core/Library/LibraryLists.swift:27`
- ListPlayOrigin: `Core/Playback/ListBackdrop.swift:5`

### state (11 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- LockScreenSync: `Core/Playback/LockScreenSync.swift:16`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:291`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:65`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`
- SongCommentVersionSwipe: `Views/NowPlaying/SongCommentsViews.swift:151`

### stop (9 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:337`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:269`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:162`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`
- WebSignIn: `Core/Import/WebSignIn.swift:13`

### toParse (2 types)

- LibraryScanner.ScanPlan: `Backend/Library/LibraryScanner.swift:244`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:11`

### toggle (4 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:106`
- SessionFolds: `Core/History/PlaySessions.swift:172`
- SocialInboxState: `Views/Social/SocialView.swift:10`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:25`

### track (18 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:73`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:349`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:69`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:201`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:7`
- SongStats: `Core/Stats/PlayStats.swift:62`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:83`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### trackNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:28`
- FileTags: `Core/Library/FileTags.swift:9`
- MediaItem: `Core/Models/MusicModels.swift:32`
- Palette: `Views/Shared/Theme.swift:19`

### tracks (21 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:667`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:526`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:400`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:274`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:13`
- SocialRecap: `Views/Social/SocialSample.swift:97`
- SocialRecapArtist: `Views/Social/SocialSample.swift:83`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:136`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:30`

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

### version (17 types)

- CoverColors: `Backend/Library/CoverColors.swift:14`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:289`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- RoadPacks: `Backend/History/RoadPacks.swift:44`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:10`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### versions (12 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:32`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryFiles.swift:39`
- LibraryFiles: `Backend/State/LibraryFiles.swift:32`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:236`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:66`
- SongComments: `Views/NowPlaying/SongComments.swift:112`

### warm (4 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:882`
- CoverColors: `Backend/Library/CoverColors.swift:34`
- SocialPlay: `Views/Social/SocialSample.swift:116`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:27`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:47`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- FileTags: `Core/Library/FileTags.swift:11`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:62`
- OnlineVideo: `Backend/Search/SearchProvider.swift:111`
