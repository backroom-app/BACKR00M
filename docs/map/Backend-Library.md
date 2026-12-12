# Backend-Library

Folder `Backroom/Backend/Library`: 15 files, 47 types, 407 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Library (26), Backend-SavedData (14), Backend-State (12), Backend-Work (10), Core-Models (8), Backend-Artwork (7), Backend-Albums (5), Backend-Playback (5), Debug (5), Backend-Downloads (4), Backend-Settings (4), Core-Downloads (4), Core-Search (4), Backend-Support (3), Core-Albums (3), Core-Shared (3), Views-Shared (3), Backend-Modules (2), Backend-Store (2), Core-History (2), App (1), Backend-AudioFiles (1), Backend-History (1), Backend-Lyrics (1), Backend-Search (1), Core-Artwork (1), Core-AudioFiles (1), Views-Settings (1), Views-Trackers (1).

Its types are used from: Views-Album (28), Views-Library (18), Backend-State (13), Views-Settings (12), Backend-Downloads (10), Views-Stats (10), Views-QueueTab (7), Backend-Artwork (6), Views-NowPlaying (6), Backend-Playback (5), Debug (5), Views-Search (5), Views-Trackers (5), Backend-Albums (4), Backend-Duplicates (4), Backend-Search (4), Backend-History (3), Backend-Support (3), Views-History (3), App (2), Backend-Clean (2), Backend-Create (2), Backend-Lyrics (2), Backend-SavedData (2), Views-Artist (2), Backend-AudioFiles (1), Backend-Models (1), Backend-Tracker (1).

## Files

- `Backend/Library/CoverColors.swift`: CoverColors
- `Backend/Library/DatabaseStore.swift`: DatabaseStore, DatabaseStore.LinkCache, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.SilenceCacheEntry, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, MediaItem (extension)
- `Backend/Library/FavoritesStore.swift`: FavoritesFile (extension), FavoritesStore
- `Backend/Library/LibraryAlbumIndex.swift`: LibraryAlbumIndex
- `Backend/Library/LibraryFirstScreen.swift`: LibraryFirstScreen, LibraryFirstScreen.Tile
- `Backend/Library/LibraryScanner.swift`: DatabaseStore.StoredEntry (extension), FileManager (extension), LibraryScanner, LibraryScanner.AlbumArchive, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.EmptiedFolder, LibraryScanner.ImportError, LibraryScanner.ScanPlan
- `Backend/Library/LocalSearchIndex.swift`: LibrarySearch, LibrarySearch.Hit, LocalSearchIndex
- `Backend/Library/MediaLibrary.swift`: ArtistCredits (extension), LocalAlbum, MediaItem (extension), MediaLibrary, MediaLibrary (extension), MediaLibrary.DuplicateCandidates, MediaLibrary.DuplicateCopy
- `Backend/Library/MusicFolderWatch.swift`: MusicFolderWatch
- `Backend/Library/OfflineDownloadManager.swift`: BatchStatusLines, DownloadDestination, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch
- `Backend/Library/PlayHistoryStore.swift`: PlayHistoryEntry (extension), PlayHistoryStore, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.Landing, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSortMetric, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, PlayedStats, PlayedStats (extension)
- `Backend/Library/PlaylistStore.swift`: PlaylistStore
- `Backend/Library/ScanQueue.swift`: ScanQueue
- `Backend/Library/TagOverrideMatch.swift`: TagOverrideMatch
- `Backend/Library/TrackOrder.swift`: TrackOrder

## Types

### BatchStatusLines (struct)

Declared: `Backend/Library/OfflineDownloadManager.swift:5`

Used by: no other file.

Uses: AlbumEditionKey, ArtworkStore, AutoLibraryDownloader, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryMirrors, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, Work

- `mutating func set(_ line: String?, for batch: UUID)` (Backend/Library/OfflineDownloadManager.swift:9)
- `var shown: String?` (Backend/Library/OfflineDownloadManager.swift:15)

### CoverColors (class)

Declared: `Backend/Library/CoverColors.swift:4`

Used by 2 files: `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryListsView.swift` 1

Uses: CoverShade, ImageStore, Store, StorePolicy, Work

- `static let shared` (Backend/Library/CoverColors.swift:5)
- `private(set) var version` (Backend/Library/CoverColors.swift:7)
- `func shade(for url: URL?) -> CoverShade?` (Backend/Library/CoverColors.swift:18)
- `func warm(_ urls: [URL?])` (Backend/Library/CoverColors.swift:23)
- `nonisolated static func read(_ path: String) -> CoverShade?` (Backend/Library/CoverColors.swift:48)

### DatabaseStore (enum)

Declared: `Backend/Library/DatabaseStore.swift:5`

Used by 37 files: `Backend/Albums/AlbumQuality.swift` 4, `Backend/Artwork/ArtworkStore.swift` 11, `Backend/Artwork/BakeSelfTest.swift` 1, `Backend/Clean/CleanPipeline.swift` 1, `Backend/Duplicates/DuplicateLibrary.swift` 2, `Backend/History/HistoryStore.swift` 1, `Backend/Library/FavoritesStore.swift` 2, `Backend/Library/LibraryScanner.swift` 25, `Backend/Library/MediaLibrary.swift` 10, `Backend/Library/MusicFolderWatch.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 34, `Backend/Library/PlayHistoryStore.swift` 2, `Backend/Library/PlaylistStore.swift` 2, `Backend/Lyrics/LyricsService.swift` 3, `Backend/Models/SourceState.swift` 2, `Backend/Playback/PlaybackSessionStore.swift` 4, `Backend/SavedData/AppDataRegistry.swift` 1, `Backend/SavedData/SavedFile.swift` 1, `Backend/Search/AlbumFactsStore.swift` 9, `Backend/State/LibraryState.swift` 37, `Backend/Support/DebugSnapshot.swift` 1, `Backend/Support/KeychainStore.swift` 1, `Debug/FreezeLog.swift` 4, `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/AlbumEditPanel.swift` 6, `Views/Album/AlbumMergerView.swift` 3, `Views/Album/OnlineAlbumView.swift` 5, `Views/Album/TagEditorPopoverView.swift` 4, `Views/Library/OnlinePlaylistView.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 1, `Views/NowPlaying/TrackInfoPopoverView.swift` 1, `Views/QueueTab/QueueFileRows.swift` 5, `Views/Search/SearchView.swift` 2, `Views/Settings/DirectoryListingView.swift` 2, `Views/Settings/TrimManagerView.swift` 7, `Views/Trackers/ArtistCatalogView.swift` 4, `Views/Trackers/TrackerSongs.swift` 2

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, ArtworkLimits, ArtworkStore, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, OfflineDownloadManager, SavedFile, SavedFileFormat, ScanDiff, SilenceTrimmer, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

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
- `static var linkCacheURL: URL` (Backend/Library/DatabaseStore.swift:200)
- `static func loadLinkCache() -> [String: LinkCache]` (Backend/Library/DatabaseStore.swift:211)
- `static func linkCacheEntry(for artistID: String) -> LinkCache` (Backend/Library/DatabaseStore.swift:215)
- `static func saveLinkCacheEntry(artistID: String, resolved: [String: String], failed: Set<String>)` (Backend/Library/DatabaseStore.swift:219)
- `nonisolated static func mergeFields(title: String, artist: String?) -> TagOverride?` (Backend/Library/DatabaseStore.swift:223)
- `static func mergeAlbums(_ sourceAlbums: [LocalAlbum], intoTitle targetAlbumTitle: String, albumArtist targetAlbumArtist: String?)` (Backend/Library/DatabaseStore.swift:230)
- `static var mergeGroupsURL: URL` (Backend/Library/DatabaseStore.swift:274)
- `static func loadMergeRecords() -> [MergeRecord]` (Backend/Library/DatabaseStore.swift:280)
- `static func saveMergeRecords(_ records: [MergeRecord])` (Backend/Library/DatabaseStore.swift:284)
- `static func currentSilenceEntries(_ cache: [String: SilenceCacheEntry]) -> [String: SilenceCacheEntry]` (Backend/Library/DatabaseStore.swift:299)
- `static var silenceCacheURL: URL` (Backend/Library/DatabaseStore.swift:303)
- `static func loadSilenceCache() -> [String: SilenceCacheEntry]` (Backend/Library/DatabaseStore.swift:309)
- `static func saveSilenceCache(_ cache: [String: SilenceCacheEntry])` (Backend/Library/DatabaseStore.swift:313)
- `static func unmergeAlbums(recordID: String)` (Backend/Library/DatabaseStore.swift:321)
- `static func unmergeEdits(recordID: String) -> [String: TagOverride?]` (Backend/Library/DatabaseStore.swift:330)
- `static func fileTags(of item: MediaItem) -> FileTags?` (Backend/Library/DatabaseStore.swift:335)
- `static func unmergeUpdates(_ record: MergeRecord, overrides map: [String: TagOverride]) -> [String: TagOverride?]` (Backend/Library/DatabaseStore.swift:339)
- `static func applyingOverride(to item: MediaItem, overrides: [String: TagOverride]? = nil, byFilename: [String: [String]]? = nil, fileExists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }) -> MediaItem` (Backend/Library/DatabaseStore.swift:354)
- `static func applyingCustomArtwork(_ ov: TagOverride, to item: MediaItem) -> MediaItem` (Backend/Library/DatabaseStore.swift:385)
- `static func applyingFields(_ ov: TagOverride, to item: MediaItem) -> MediaItem` (Backend/Library/DatabaseStore.swift:392)
- `static let databaseFormat` (Backend/Library/DatabaseStore.swift:405)
- `nonisolated static func rebasedToDocuments(_ entries: [StoredEntry]) -> [StoredEntry]` (Backend/Library/DatabaseStore.swift:418)
- `static func holdingWrites(_ body: () -> Void)` (Backend/Library/DatabaseStore.swift:429)
- `static func migrateTrackNumberPrefixes()` (Backend/Library/DatabaseStore.swift:433)
- `static func trackNumberCleanup(_ entries: [String: StoredEntry], overrides: [String: TagOverride]) -> [String: StoredEntry]?` (Backend/Library/DatabaseStore.swift:439)
- `static func cachedTracks() -> [MediaItem]` (Backend/Library/DatabaseStore.swift:460)
- `static func loadEntries() -> [String: StoredEntry]` (Backend/Library/DatabaseStore.swift:464)
- `static func addToLibrary(_ items: [MediaItem])` (Backend/Library/DatabaseStore.swift:485)
- `static func replaceArtwork(file: URL, where match: (MediaItem) -> Bool)` (Backend/Library/DatabaseStore.swift:531)
- `static func cacheLibraryArtwork(ids: [String]) async` (Backend/Library/DatabaseStore.swift:539)
- `static func missingTracks() -> [MediaItem]` (Backend/Library/DatabaseStore.swift:616)
- `nonisolated static func applyingScan(removed: [String], upserted: [String: StoredEntry], to fresh: [String: StoredEntry], fileExists: (String) -> Bool) -> [String: StoredEntry]` (Backend/Library/DatabaseStore.swift:623)
- `static func commitScanResults(removed: [String], upserted: [String: StoredEntry]) async` (Backend/Library/DatabaseStore.swift:629)
- `static func deleteFromDatabase(itemIDs: Set<String>, cancellingDownloads: Bool = true)` (Backend/Library/DatabaseStore.swift:637)
- `static func rowsKeptByRegenerate(_ entries: [String: StoredEntry]) -> [String: StoredEntry]` (Backend/Library/DatabaseStore.swift:648)
- `static func regenerateDatabase()` (Backend/Library/DatabaseStore.swift:652)

### DatabaseStore.LinkCache (struct)

Declared: `Backend/Library/DatabaseStore.swift:204`

Used by: no other file.

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, ArtworkLimits, ArtworkStore, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.SilenceCacheEntry, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, OfflineDownloadManager, SavedFile, SavedFileFormat, ScanDiff, SilenceTrimmer, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

- `var resolved: [String: String]` (Backend/Library/DatabaseStore.swift:205)
- `var failed: [String]` (Backend/Library/DatabaseStore.swift:206)

### DatabaseStore.MergeMember (struct)

Declared: `Backend/Library/DatabaseStore.swift:40`

Used by: no other file.

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, ArtworkLimits, ArtworkStore, DatabaseStore.LinkCache, DatabaseStore.MergeRecord, DatabaseStore.SilenceCacheEntry, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, OfflineDownloadManager, SavedFile, SavedFileFormat, ScanDiff, SilenceTrimmer, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

- `var key: String` (Backend/Library/DatabaseStore.swift:41)
- `var previousAlbumTitle: String?` (Backend/Library/DatabaseStore.swift:42)
- `var previousAlbumArtist: String?` (Backend/Library/DatabaseStore.swift:43)

### DatabaseStore.MergeRecord (struct)

Declared: `Backend/Library/DatabaseStore.swift:46`

Used by 2 files: `Backend/State/LibraryState.swift` 2, `Views/Album/AlbumMergerView.swift` 3

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, ArtworkLimits, ArtworkStore, DatabaseStore.LinkCache, DatabaseStore.MergeMember, DatabaseStore.SilenceCacheEntry, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, OfflineDownloadManager, SavedFile, SavedFileFormat, ScanDiff, SilenceTrimmer, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

- `var id: String` (Backend/Library/DatabaseStore.swift:47)
- `var targetTitle: String` (Backend/Library/DatabaseStore.swift:48)
- `var targetArtist: String?` (Backend/Library/DatabaseStore.swift:49)
- `var members: [MergeMember]` (Backend/Library/DatabaseStore.swift:50)
- `var createdAt: Date` (Backend/Library/DatabaseStore.swift:51)

### DatabaseStore.SilenceCacheEntry (struct)

Declared: `Backend/Library/DatabaseStore.swift:290`

Used by 1 files: `Views/Settings/TrimManagerView.swift` 3

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, ArtworkLimits, ArtworkStore, DatabaseStore.LinkCache, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, OfflineDownloadManager, SavedFile, SavedFileFormat, ScanDiff, SilenceTrimmer, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

- `var headCut: Double` (Backend/Library/DatabaseStore.swift:291)
- `var tailCut: Double` (Backend/Library/DatabaseStore.swift:292)
- `var duration: Double` (Backend/Library/DatabaseStore.swift:293)
- `var fileSize: Int` (Backend/Library/DatabaseStore.swift:294)
- `var modifiedAt: Double` (Backend/Library/DatabaseStore.swift:295)
- `var rules: Int?` (Backend/Library/DatabaseStore.swift:296)

### DatabaseStore.StoredEntry (struct)

Declared: `Backend/Library/DatabaseStore.swift:56`; extended: `Backend/Library/LibraryScanner.swift:778`

Used by 2 files: `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 3

Uses: Activity, AlbumDownloads, AppDataFile, AppDataRegistry, ArtworkLimits, ArtworkStore, DatabaseStore.LinkCache, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.SilenceCacheEntry, DatabaseStore.TagOverride, DiskSpace, FLACTags, FileTags, ImageStore, LibraryScanner, LibraryScanner.AlbumArchive, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.EmptiedFolder, LibraryScanner.ImportError, LibraryScanner.ScanPlan, LocalAlbum, Locked, MediaItem, MediaLibrary, OfflineDownloadManager, SameRecording, SavedFile, SavedFileFormat, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SilenceTrimmer, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work, ZIPDirectory

- `let modified: TimeInterval` (Backend/Library/DatabaseStore.swift:57)
- `let item: MediaItem` (Backend/Library/DatabaseStore.swift:58)
- `let version: Int?` (Backend/Library/DatabaseStore.swift:59)
- `var originalCover: String?` (Backend/Library/DatabaseStore.swift:60)
- `var ownTags: OwnTags?` (Backend/Library/DatabaseStore.swift:61)
- `func with(item: MediaItem) -> StoredEntry` (Backend/Library/DatabaseStore.swift:63)
- `var isFileBacked: Bool` (Backend/Library/LibraryScanner.swift:779)

### DatabaseStore.TagOverride (struct)

Declared: `Backend/Library/DatabaseStore.swift:22`

Used by 7 files: `Backend/Library/MediaLibrary.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Search/AlbumFactsStore.swift` 4, `Backend/State/LibraryState.swift` 15, `Views/Album/AlbumEditPanel.swift` 6, `Views/Album/TagEditorPopoverView.swift` 4, `Views/NowPlaying/TrackInfoPopoverView.swift` 1

Uses: AlbumDownloads, AppDataFile, AppDataRegistry, ArtworkLimits, ArtworkStore, DatabaseStore.LinkCache, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.SilenceCacheEntry, DatabaseStore.StoredEntry, FileTags, LocalAlbum, Locked, MediaItem, MediaLibrary, OfflineDownloadManager, SavedFile, SavedFileFormat, ScanDiff, SilenceTrimmer, SongKey, TagOverrideMatch, TouchLog, TrackNumberPrefix, Work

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

Uses: AlbumEditionKey, ArtworkStore, AutoLibraryDownloader, BatchStatusLines, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryMirrors, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, Work

Cases: library, favorites

### FavoritesStore (class)

Declared: `Backend/Library/FavoritesStore.swift:14`; extended: `Backend/State/LibraryState.swift:196`, `Debug/LibraryWriteProbes.swift:25`

Used by 2 files: `Backend/State/LibraryMirrors.swift` 1, `Views/Album/AlbumDetailView.swift` 2

Uses: Activity, ActivitySubject, AlbumDownloads, AlbumLookup, AlbumOrder, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, FavoriteMove, FavoriteMove.Favorites, FavoritesFile, FileDefaults, LibraryChange, LibraryMirror, LibraryMirrors, LibraryShelf, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriteProbes, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistHistoryChange, PlaylistStore, SavedFileFormat, SavedFileUnreadable, SavedMoveLog, SavedRead, SongCover.Shown, SongKey, TouchLog, UserPlaylist, Work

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
- `static let shared` (Backend/State/LibraryState.swift:197)
- `func clearWithoutToken()` (Debug/LibraryWriteProbes.swift:26)

### LibraryAlbumIndex (struct)

Declared: `Backend/Library/LibraryAlbumIndex.swift:3`

Used by 3 files: `Backend/Albums/AlbumVersions.swift` 1, `Backend/Library/MediaLibrary.swift` 3, `Backend/Search/SearchProvider.swift` 1

Uses: AlbumEditionKey, AlbumEditions, AlbumOrder, ArtistCredits, LocalAlbum, MediaItem, MediaLibrary, MediaLibrary.DuplicateCandidates, MediaLibrary.DuplicateCopy, VersionDuplicates

- `let version: Int` (Backend/Library/LibraryAlbumIndex.swift:4)
- `static let empty` (Backend/Library/LibraryAlbumIndex.swift:11)
- `init(albums: [LocalAlbum], version: Int)` (Backend/Library/LibraryAlbumIndex.swift:13)
- `static func artistKeys(_ name: String) -> Set<String>` (Backend/Library/LibraryAlbumIndex.swift:36)
- `func album(id: String) -> LocalAlbum?` (Backend/Library/LibraryAlbumIndex.swift:40)
- `func versions(of album: LocalAlbum) -> [LocalAlbum]` (Backend/Library/LibraryAlbumIndex.swift:42)
- `func sameArtist(as album: LocalAlbum) -> [LocalAlbum]` (Backend/Library/LibraryAlbumIndex.swift:51)
- `func sameTitle(as album: LocalAlbum) -> [LocalAlbum]` (Backend/Library/LibraryAlbumIndex.swift:59)
- `func copies(of tracks: [MediaItem], same: (String, String) -> Bool) -> [String: [MediaLibrary.DuplicateCopy]]` (Backend/Library/LibraryAlbumIndex.swift:68)
- `func recordings(same: (String, String) -> Bool) -> [[String]]` (Backend/Library/LibraryAlbumIndex.swift:77)
- `func allSoundPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/LibraryAlbumIndex.swift:81)
- `func versionPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/LibraryAlbumIndex.swift:85)
- `func soundPairs(of tracks: [MediaItem]) -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/LibraryAlbumIndex.swift:100)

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

Used by 14 files: `Backend/Artwork/ArtworkStore.swift` 6, `Backend/AudioFiles/SilenceTrimmer.swift` 1, `Backend/Downloads/OwnCopies.swift` 3, `Backend/Duplicates/DuplicateLibrary.swift` 1, `Backend/Library/MediaLibrary.swift` 4, `Backend/Library/MusicFolderWatch.swift` 1, `Backend/Playback/MusicBackend.swift` 1, `Backend/Support/StorageBreakdown.swift` 1, `Views/Album/AlbumActionMenu.swift` 6, `Views/Album/LocalAlbumView.swift` 1, `Views/QueueTab/QueueFileRows.swift` 3, `Views/Settings/ArchiveView.swift` 9, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/DirectoryListingView.swift` 1

Uses: Activity, AppDataRegistry, ArtworkStore, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, FLACTags, ImageStore, MediaItem, OfflineDownloadManager, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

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
- `static func archiveAlbum(tracks: [MediaItem]) -> AlbumArchive` (Backend/Library/LibraryScanner.swift:86)
- `static func scanIncremental( onPlanned: () async -> Void = {}, onProgress: ([MediaItem]) async -> Void = { _ in } ) async -> [MediaItem]` (Backend/Library/LibraryScanner.swift:127)
- `static func mergingReparse(_ fresh: MediaItem, over old: MediaItem?, fallbackTitle: String) -> (item: MediaItem, fromOldRow: Bool)` (Backend/Library/LibraryScanner.swift:232)
- `static func identityKey(_ item: MediaItem) -> String` (Backend/Library/LibraryScanner.swift:256)
- `static func mergingProgress(_ shown: [MediaItem], with batch: [MediaItem]) -> [MediaItem]` (Backend/Library/LibraryScanner.swift:258)
- `static func planScan(urls: [URL], modifiedTimes: [String: TimeInterval], oldEntries: [String: DatabaseStore.StoredEntry]) -> ScanPlan` (Backend/Library/LibraryScanner.swift:269)
- `static func ensureVisibleFolder()` (Backend/Library/LibraryScanner.swift:284)
- `static func importFile(from sourceURL: URL) async throws -> MediaItem` (Backend/Library/LibraryScanner.swift:304)
- `static let reservedFolderNames: Set<String>` (Backend/Library/LibraryScanner.swift:329)
- `static func isReserved(_ path: String, under root: String) -> Bool` (Backend/Library/LibraryScanner.swift:331)
- `static func isGenreIdentifier(_ identifier: String) -> Bool` (Backend/Library/LibraryScanner.swift:365)
- `static func track(for url: URL, fallbackTitle: String) async throws -> MediaItem` (Backend/Library/LibraryScanner.swift:370)
- `static func fileTrack(for url: URL, fallbackTitle: String) async throws -> MediaItem` (Backend/Library/LibraryScanner.swift:375)
- `static func listArchivedFiles() -> [ArchivedAudioFile]` (Backend/Library/LibraryScanner.swift:490)
- `static func restoreArchivedFile(_ url: URL) throws -> URL` (Backend/Library/LibraryScanner.swift:512)
- `static func deleteArchivedFile(_ url: URL) throws` (Backend/Library/LibraryScanner.swift:520)
- `static func archivedInfo(for archived: URL) -> MediaItem?` (Backend/Library/LibraryScanner.swift:536)
- `static func loadArchivedInfo(for archived: URL) async -> MediaItem?` (Backend/Library/LibraryScanner.swift:540)
- `static func emptyArchive() throws` (Backend/Library/LibraryScanner.swift:544)
- `static func importAnyItem(from sourceURL: URL) async throws -> Int` (Backend/Library/LibraryScanner.swift:559)
- `static func importFolderName(_ raw: String) -> String` (Backend/Library/LibraryScanner.swift:618)
- `static func extractZIPArchive(at zipURL: URL, into destinationFolder: URL) throws -> Int` (Backend/Library/LibraryScanner.swift:625)

### LibraryScanner.AlbumArchive (struct)

Declared: `Backend/Library/LibraryScanner.swift:104`

Used by: no other file.

Uses: Activity, AppDataRegistry, ArtworkStore, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, FLACTags, ImageStore, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.EmptiedFolder, LibraryScanner.ImportError, LibraryScanner.ScanPlan, MediaItem, OfflineDownloadManager, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `let moved: [MediaItem]` (Backend/Library/LibraryScanner.swift:105)
- `let emptiedFolders: [EmptiedFolder]` (Backend/Library/LibraryScanner.swift:106)

### LibraryScanner.ArchiveResult (struct)

Declared: `Backend/Library/LibraryScanner.swift:99`

Used by: no other file.

Uses: Activity, AppDataRegistry, ArtworkStore, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, FLACTags, ImageStore, LibraryScanner.AlbumArchive, LibraryScanner.ArchivedAudioFile, LibraryScanner.EmptiedFolder, LibraryScanner.ImportError, LibraryScanner.ScanPlan, MediaItem, OfflineDownloadManager, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `let archivedURL: URL` (Backend/Library/LibraryScanner.swift:100)
- `let emptiedFolder: EmptiedFolder?` (Backend/Library/LibraryScanner.swift:101)

### LibraryScanner.ArchivedAudioFile (struct)

Declared: `Backend/Library/LibraryScanner.swift:482`

Used by 2 files: `Views/QueueTab/QueueFileRows.swift` 2, `Views/Settings/ArchiveView.swift` 3

Uses: Activity, AppDataRegistry, ArtworkStore, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, FLACTags, ImageStore, LibraryScanner.AlbumArchive, LibraryScanner.ArchiveResult, LibraryScanner.EmptiedFolder, LibraryScanner.ImportError, LibraryScanner.ScanPlan, MediaItem, OfflineDownloadManager, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `var id: String` (Backend/Library/LibraryScanner.swift:483)
- `let url: URL` (Backend/Library/LibraryScanner.swift:484)
- `let filename: String` (Backend/Library/LibraryScanner.swift:485)
- `let byteSize: Int64` (Backend/Library/LibraryScanner.swift:486)
- `let modifiedDate: Date` (Backend/Library/LibraryScanner.swift:487)

### LibraryScanner.EmptiedFolder (struct)

Declared: `Backend/Library/LibraryScanner.swift:109`

Used by 2 files: `Backend/Downloads/OwnCopies.swift` 1, `Views/Album/AlbumActionMenu.swift` 3

Uses: Activity, AppDataRegistry, ArtworkStore, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, FLACTags, ImageStore, LibraryScanner.AlbumArchive, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.ImportError, LibraryScanner.ScanPlan, MediaItem, OfflineDownloadManager, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `let url: URL` (Backend/Library/LibraryScanner.swift:110)
- `let contents: [String]` (Backend/Library/LibraryScanner.swift:111)
- `var name: String` (Backend/Library/LibraryScanner.swift:113)
- `var contentsSummary: String` (Backend/Library/LibraryScanner.swift:115)
- `var message: String` (Backend/Library/LibraryScanner.swift:121)

### LibraryScanner.ImportError (enum)

Declared: `Backend/Library/LibraryScanner.swift:6`

Used by: no other file.

Uses: Activity, AppDataRegistry, ArtworkStore, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, FLACTags, ImageStore, LibraryScanner.AlbumArchive, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.EmptiedFolder, LibraryScanner.ScanPlan, MediaItem, OfflineDownloadManager, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

Cases: unsupportedFormat, copyFailed, unreadable

### LibraryScanner.ScanPlan (struct)

Declared: `Backend/Library/LibraryScanner.swift:264`

Used by: no other file.

Uses: Activity, AppDataRegistry, ArtworkStore, DatabaseStore, DatabaseStore.StoredEntry, DiskSpace, FLACTags, ImageStore, LibraryScanner.AlbumArchive, LibraryScanner.ArchiveResult, LibraryScanner.ArchivedAudioFile, LibraryScanner.EmptiedFolder, LibraryScanner.ImportError, MediaItem, OfflineDownloadManager, SameRecording, SavedFiles, SavedFolder, ScanDiff, ScanProgressList, SongKey, SongLength, SoundMatchLimits, TagOverrideMatch, TrackNumberPrefix, ZIPDirectory

- `let toParse: [URL]` (Backend/Library/LibraryScanner.swift:265)
- `let removedPaths: [String]` (Backend/Library/LibraryScanner.swift:266)

### LibrarySearch (struct)

Declared: `Backend/Library/LocalSearchIndex.swift:48`

Used by: no other file.

Uses: CatalogRegroup.Output, LocalAlbum, LocalSearchIndex, MediaItem, MediaLibrary

- `init(songs: [MediaItem], albums: [LocalAlbum])` (Backend/Library/LocalSearchIndex.swift:85)
- `func hits(_ raw: String) -> (songs: [MediaItem], albums: [LocalAlbum])` (Backend/Library/LocalSearchIndex.swift:99)
- `func ranked(_ raw: String) -> [Hit]` (Backend/Library/LocalSearchIndex.swift:107)

### LibrarySearch.Hit (enum)

Declared: `Backend/Library/LocalSearchIndex.swift:49`

Used by 1 files: `Views/Search/SearchView.swift` 1

Uses: CatalogRegroup.Output, LocalAlbum, LocalSearchIndex, MediaItem, MediaLibrary

Cases: album, song

- `var id: String` (Backend/Library/LocalSearchIndex.swift:53)

### LocalAlbum (struct)

Declared: `Backend/Library/MediaLibrary.swift:4`; extended: `Backend/Models/SourceState.swift:28`

Used by 35 files: `App/ContentView.swift` 1, `Backend/Albums/AlbumMergeSuggestions.swift` 3, `Backend/Albums/AlbumVersions.swift` 13, `Backend/Downloads/Downloads.swift` 1, `Backend/Downloads/OwnCopies.swift` 1, `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/LibraryAlbumIndex.swift` 16, `Backend/Library/LibraryFirstScreen.swift` 7, `Backend/Library/LocalSearchIndex.swift` 10, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Search/AlbumFactsStore.swift` 3, `Backend/State/LibraryState.swift` 10, `Backend/State/LibraryStateAlbums.swift` 2, `Debug/CornersView.swift` 2, `Debug/LaunchHooks.swift` 1, `Views/Album/AlbumActionMenu.swift` 9, `Views/Album/AlbumEditPanel.swift` 4, `Views/Album/AlbumMergerView.swift` 6, `Views/Album/AlbumZoomPush.swift` 7, `Views/Album/LocalAlbumView.swift` 19, `Views/Album/OnlineAlbumView.swift` 2, `Views/Album/TagEditorPopoverView.swift` 1, `Views/Artist/LocalArtistSections.swift` 2, `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 4, `Views/Library/LibraryHome.swift` 8, `Views/Library/LibraryListsView.swift` 7, `Views/Library/LibraryView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/PinHistoryView.swift` 1, `Views/NowPlaying/TrackDestination.swift` 1, `Views/QueueTab/QueueFileRows.swift` 1, `Views/Search/SearchView.swift` 1, `Views/Settings/ArchiveView.swift` 1, `Views/Stats/RadioView.swift` 3

Uses: Activity, AlbumDownloads, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumVersions, ArtistCredits, ArtworkStore, CatalogMerge, DatabaseStore, DatabaseStore.TagOverride, DownloadedVideos, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryScanner, LibraryState, Locked, MediaItem, MediaLibrary, MediaLibrary.DuplicateCandidates, MediaLibrary.DuplicateCopy, Notice, OfflineDownloadManager, SameRecording, ScanProgressList, ScanQueue, SourceState, TagOverrideMatch, TouchLog, TrackOrder, VersionDuplicates, Work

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

Used by 2 files: `App/ContentView.swift` 1, `Views/Search/SearchView.swift` 2

Uses: CatalogRegroup.Output, LibrarySearch, LibrarySearch.Hit, LocalAlbum, MediaItem, MediaLibrary

- `static let shared` (Backend/Library/LocalSearchIndex.swift:6)
- `private(set) var songs: [MediaItem]` (Backend/Library/LocalSearchIndex.swift:10)
- `private(set) var albums: [LocalAlbum]` (Backend/Library/LocalSearchIndex.swift:11)
- `init<Albums: Publisher>(following albums: Albums) where Albums.Output == [LocalAlbum], Albums.Failure == Never` (Backend/Library/LocalSearchIndex.swift:16)
- `func search(_ raw: String) -> (songs: [MediaItem], albums: [LocalAlbum])` (Backend/Library/LocalSearchIndex.swift:35)
- `func ranked(_ raw: String) -> [Hit]` (Backend/Library/LocalSearchIndex.swift:39)
- `nonisolated static func hits(_ raw: String, songs: [MediaItem], albums: [LocalAlbum]) -> (songs: [MediaItem], albums: [LocalAlbum])` (Backend/Library/LocalSearchIndex.swift:43)

### MediaLibrary (class)

Declared: `Backend/Library/MediaLibrary.swift:90`; extended: `Backend/Library/MediaLibrary.swift:662`, `Backend/Library/MediaLibrary.swift:754`

Used by 33 files: `Backend/Artwork/ArtworkStore.swift` 2, `Backend/Downloads/AutoLibraryDownloader.swift` 3, `Backend/Duplicates/DuplicateLibrary.swift` 2, `Backend/Duplicates/SongCopies.swift` 1, `Backend/Library/DatabaseStore.swift` 3, `Backend/Library/LibraryAlbumIndex.swift` 4, `Backend/Library/LibraryFirstScreen.swift` 1, `Backend/Library/LocalSearchIndex.swift` 1, `Backend/Library/MusicFolderWatch.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 6, `Backend/Lyrics/LyricsService.swift` 4, `Backend/Playback/PlaybackCoordinator.swift` 1, `Backend/State/LibraryState.swift` 4, `Backend/State/LibraryStateAlbums.swift` 1, `Backend/State/LibraryStateShown.swift` 1, `Debug/LaunchHooks.swift` 12, `Debug/ScreenLaunch.swift` 2, `Views/Album/AlbumMergerView.swift` 1, `Views/Album/LocalAlbumView.swift` 9, `Views/Album/OnlineAlbumView.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LibraryPins.swift` 2, `Views/Library/LibraryView.swift` 3, `Views/Library/PinHistoryView.swift` 1, `Views/NowPlaying/TrackDestination.swift` 1, `Views/QueueTab/QueueFileRows.swift` 1, `Views/Search/SearchView.swift` 1, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/ArtworkManagerView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/TrimManagerView.swift` 2, `Views/Stats/RadioView.swift` 1

Uses: Activity, AlbumDownloads, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumVersions, ArtistCredits, ArtworkStore, CatalogMerge, DatabaseStore, DatabaseStore.TagOverride, DownloadedVideos, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryScanner, LibraryState, LocalAlbum, Locked, MediaItem, Notice, OfflineDownloadManager, SameRecording, ScanProgressList, ScanQueue, TagOverrideMatch, TouchLog, TrackOrder, VersionDuplicates, Work

- `static let shared` (Backend/Library/MediaLibrary.swift:91)
- `private(set) var albums: [LocalAlbum]` (Backend/Library/MediaLibrary.swift:93)
- `var recentAlbums: [LocalAlbum]` (Backend/Library/MediaLibrary.swift:107)
- `nonisolated static func recentIndices(_ albums: [LocalAlbum]) -> [Int]` (Backend/Library/MediaLibrary.swift:114)
- `private(set) var isFullyLoaded` (Backend/Library/MediaLibrary.swift:119)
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
- `func refreshAfterTagEdit() async` (Backend/Library/MediaLibrary.swift:290)
- `func refresh(forceScan: Bool = false) async` (Backend/Library/MediaLibrary.swift:296)
- `func republishCachedLibrary() async` (Backend/Library/MediaLibrary.swift:353)
- `nonisolated static func fingerprint(of tracks: [MediaItem]) -> Set<String>` (Backend/Library/MediaLibrary.swift:389)
- `private(set) var hasScannedOnce` (Backend/Library/MediaLibrary.swift:395)
- `func importFiles(at urls: [URL]) async` (Backend/Library/MediaLibrary.swift:400)
- `nonisolated static func folderAlbumName(for item: MediaItem) -> String?` (Backend/Library/MediaLibrary.swift:421)
- `nonisolated static func folderAlbumArtist(for item: MediaItem) -> String?` (Backend/Library/MediaLibrary.swift:426)
- `nonisolated static func groupingKey(for item: MediaItem) -> String` (Backend/Library/MediaLibrary.swift:432)
- `nonisolated static func groupingKey(for item: MediaItem, override: DatabaseStore.TagOverride?) -> String` (Backend/Library/MediaLibrary.swift:436)
- `nonisolated static func fillingAlbumArtist(_ tracks: [MediaItem]) -> [MediaItem]` (Backend/Library/MediaLibrary.swift:454)
- `nonisolated static func creditNames(_ credit: String) -> [String]` (Backend/Library/MediaLibrary.swift:479)
- `nonisolated static func leadCredit(_ credits: Set<String>) -> String?` (Backend/Library/MediaLibrary.swift:485)
- `nonisolated static func albumTagTitle(_ item: MediaItem) -> String?` (Backend/Library/MediaLibrary.swift:493)
- `nonisolated static func mergingSameTagFolders(_ groups: [String: [MediaItem]]) -> [String: [MediaItem]]` (Backend/Library/MediaLibrary.swift:499)
- `nonisolated static func mergingGuestCredits(_ groups: [String: [MediaItem]]) -> [String: [MediaItem]]` (Backend/Library/MediaLibrary.swift:523)
- `nonisolated static func group(intoAlbums tracks: [MediaItem], viewDiscs: [String: Int] = ArtworkStore.albumViewDiscs()) -> [LocalAlbum]` (Backend/Library/MediaLibrary.swift:552)
- `func duplicateCopies(of tracks: [MediaItem]) -> [String: [DuplicateCopy]]` (Backend/Library/MediaLibrary.swift:697)
- `func checkDuplicateSounds(of tracks: [MediaItem]) async -> Bool` (Backend/Library/MediaLibrary.swift:702)
- `func duplicateRecordings() -> [[String]]` (Backend/Library/MediaLibrary.swift:715)
- `func uncheckedDuplicatePairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/MediaLibrary.swift:720)
- `func duplicateVersionPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)]` (Backend/Library/MediaLibrary.swift:725)
- `nonisolated static func duplicateCandidates(in albums: [LocalAlbum]) -> DuplicateCandidates` (Backend/Library/MediaLibrary.swift:729)
- `func artistName(for track: MediaItem) -> String?` (Backend/Library/MediaLibrary.swift:755)

### MediaLibrary.DuplicateCandidates (struct)

Declared: `Backend/Library/MediaLibrary.swift:675`

Used by 1 files: `Backend/Library/LibraryAlbumIndex.swift` 1

Uses: Activity, AlbumDownloads, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumVersions, ArtistCredits, ArtworkStore, CatalogMerge, DatabaseStore, DatabaseStore.TagOverride, DownloadedVideos, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryScanner, LibraryState, LocalAlbum, Locked, MediaItem, MediaLibrary.DuplicateCopy, Notice, OfflineDownloadManager, SameRecording, ScanProgressList, ScanQueue, TagOverrideMatch, TouchLog, TrackOrder, VersionDuplicates, Work

- `let byTrack: [String: [VersionDuplicates.Entry]]` (Backend/Library/MediaLibrary.swift:676)
- `let release: [String: Int]` (Backend/Library/MediaLibrary.swift:677)
- `let versions: [String: [String]]` (Backend/Library/MediaLibrary.swift:678)
- `var allEntries: [VersionDuplicates.Entry]` (Backend/Library/MediaLibrary.swift:680)
- `func entries(for tracks: [MediaItem]) -> [VersionDuplicates.Entry]` (Backend/Library/MediaLibrary.swift:685)

### MediaLibrary.DuplicateCopy (struct)

Declared: `Backend/Library/MediaLibrary.swift:663`

Used by 2 files: `Backend/Library/LibraryAlbumIndex.swift` 2, `Views/Album/LocalAlbumView.swift` 2

Uses: Activity, AlbumDownloads, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumVersions, ArtistCredits, ArtworkStore, CatalogMerge, DatabaseStore, DatabaseStore.TagOverride, DownloadedVideos, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryScanner, LibraryState, LocalAlbum, Locked, MediaItem, MediaLibrary.DuplicateCandidates, Notice, OfflineDownloadManager, SameRecording, ScanProgressList, ScanQueue, TagOverrideMatch, TouchLog, TrackOrder, VersionDuplicates, Work

- `let sourceID: String` (Backend/Library/MediaLibrary.swift:664)
- `let albumTitle: String` (Backend/Library/MediaLibrary.swift:665)

### MusicFolderWatch (class)

Declared: `Backend/Library/MusicFolderWatch.swift:4`

Used by 1 files: `Views/Library/LibraryView.swift` 3

Uses: DatabaseStore, LibraryScanner, MainQueueFilePresenter, MediaLibrary, MusicFolderChange, MusicFolderWatchSwitch, TouchLog

- `static let shared` (Backend/Library/MusicFolderWatch.swift:5)
- `nonisolated var presentedItemURL: URL?` (Backend/Library/MusicFolderWatch.swift:8)
- `func resume()` (Backend/Library/MusicFolderWatch.swift:10)
- `func stop()` (Backend/Library/MusicFolderWatch.swift:21)
- `nonisolated func presentedSubitemDidChange(at url: URL)` (Backend/Library/MusicFolderWatch.swift:26)
- `nonisolated func presentedSubitemDidAppear(at url: URL)` (Backend/Library/MusicFolderWatch.swift:30)
- `nonisolated func presentedSubitem(at oldURL: URL, didMoveTo newURL: URL)` (Backend/Library/MusicFolderWatch.swift:34)

### OfflineDownloadManager (class)

Declared: `Backend/Library/OfflineDownloadManager.swift:24`

Used by 21 files: `Backend/Clean/CleanPipeline.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 4, `Backend/Downloads/Downloads.swift` 26, `Backend/Downloads/OwnCopies.swift` 10, `Backend/Library/DatabaseStore.swift` 3, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/LibraryScanner.swift` 1, `Backend/Library/MediaLibrary.swift` 1, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 4, `Backend/State/LibraryMirrors.swift` 2, `Backend/State/LibraryState.swift` 3, `Backend/Tracker/TrackerRules.swift` 1, `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumRowDownloads.swift` 7, `Views/Album/LocalAlbumView.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/QueueTab/QueueTabView.swift` 4, `Views/Trackers/ArtistCatalogRegroup.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 4, `Views/Trackers/TrackerSongs.swift` 1

Uses: AlbumEditionKey, ArtworkStore, AutoLibraryDownloader, BatchStatusLines, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryMirrors, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, Work

- `static let shared` (Backend/Library/OfflineDownloadManager.swift:25)
- `private(set) var jobs: [String: JobProgress]` (Backend/Library/OfflineDownloadManager.swift:34)
- `private(set) var activeBatchStatus: String?` (Backend/Library/OfflineDownloadManager.swift:35)
- `nonisolated static func loadRemap() -> [String: String]` (Backend/Library/OfflineDownloadManager.swift:45)
- `nonisolated static func downloadedMusicVideoIDs() -> Set<String>` (Backend/Library/OfflineDownloadManager.swift:64)
- `nonisolated static func rebased(_ raw: [String: String], documents docs: String) -> [String: String]` (Backend/Library/OfflineDownloadManager.swift:80)
- `nonisolated static func recordRemap(remoteID: String, localURL: URL)` (Backend/Library/OfflineDownloadManager.swift:95)
- `nonisolated static func recordFallbackMatch(remoteID: String, localURL: URL)` (Backend/Library/OfflineDownloadManager.swift:106)
- `nonisolated static func fallbackMatchURL(forRemoteID remoteID: String) -> URL?` (Backend/Library/OfflineDownloadManager.swift:115)
- `nonisolated static func localURL(forRemoteID remoteID: String) -> URL?` (Backend/Library/OfflineDownloadManager.swift:123)
- `nonisolated static func libraryURL(forRemoteID remoteID: String) -> URL?` (Backend/Library/OfflineDownloadManager.swift:131)
- `nonisolated static func forgetDownload(remoteID: String)` (Backend/Library/OfflineDownloadManager.swift:137)
- `nonisolated static func forgetDownload(localPath: String)` (Backend/Library/OfflineDownloadManager.swift:147)
- `nonisolated static func forgetJobs(_ ids: Set<String>)` (Backend/Library/OfflineDownloadManager.swift:160)
- `nonisolated static func remoteIDs(forLocalPath path: String) -> [String]` (Backend/Library/OfflineDownloadManager.swift:175)
- `nonisolated static func isDownloadedCopy(localPath: String) -> Bool` (Backend/Library/OfflineDownloadManager.swift:181)
- `nonisolated static func retiredRows(file: SavedFile<[String: MediaItem]> = retiredRowsFile, defaults: FileDefaults = .shared) -> [String: MediaItem]` (Backend/Library/OfflineDownloadManager.swift:190)
- `nonisolated static func stashRetiredStreamRow(_ item: MediaItem)` (Backend/Library/OfflineDownloadManager.swift:208)
- `nonisolated static func takeRetiredStreamRows(matching ids: [String]) -> [MediaItem]` (Backend/Library/OfflineDownloadManager.swift:228)
- `static func localFallback(for item: MediaItem) async -> URL?` (Backend/Library/OfflineDownloadManager.swift:251)
- `nonisolated static func localMatch(for item: MediaItem, in albums: [LocalAlbum]) -> URL?` (Backend/Library/OfflineDownloadManager.swift:267)
- `nonisolated static func twinSong(_ item: MediaItem) -> LibraryTwin.Song` (Backend/Library/OfflineDownloadManager.swift:274)
- `nonisolated static func sanitizedDownloadTitle(_ raw: String) -> String` (Backend/Library/OfflineDownloadManager.swift:287)
- `nonisolated static func versionBaseKey(_ title: String) -> String` (Backend/Library/OfflineDownloadManager.swift:311)
- `nonisolated static func versionNumber(_ title: String) -> Int` (Backend/Library/OfflineDownloadManager.swift:316)
- `static func filterLatestVersions(_ items: [MediaItem]) -> [MediaItem]` (Backend/Library/OfflineDownloadManager.swift:330)
- `static func latestTrackerVersions(_ items: [MediaItem]) -> [MediaItem]` (Backend/Library/OfflineDownloadManager.swift:335)
- `static func winningTakes(_ items: [MediaItem]) -> [MediaItem]` (Backend/Library/OfflineDownloadManager.swift:342)
- `nonisolated static func isSnippetTake(_ item: MediaItem) -> Bool` (Backend/Library/OfflineDownloadManager.swift:407)
- `nonisolated static func hasPreferredMarker(_ title: String) -> Bool` (Backend/Library/OfflineDownloadManager.swift:412)
- `nonisolated static func isTrashTake(_ title: String) -> Bool` (Backend/Library/OfflineDownloadManager.swift:419)
- `nonisolated static func titleTokens(_ title: String) -> Set<String>` (Backend/Library/OfflineDownloadManager.swift:430)
- `nonisolated static func titleArtistPrefix(_ title: String) -> String` (Backend/Library/OfflineDownloadManager.swift:451)
- `func state(for id: String) -> JobProgress?` (Backend/Library/OfflineDownloadManager.swift:457)
- `nonisolated static func reserveDownloadFile(_ url: URL) -> URL` (Backend/Library/OfflineDownloadManager.swift:465)
- `nonisolated static func releaseDownloadFile(_ url: URL)` (Backend/Library/OfflineDownloadManager.swift:473)
- `func download(_ item: MediaItem, to destination: DownloadDestination = .library, resolvedStreamURL: URL? = nil, refreshAfter: Bool = true, writes: DownloadBatchWrites? = nil) async -> URL?` (Backend/Library/OfflineDownloadManager.swift:484)
- `nonisolated static func remainingBatch(_ saved: PendingBatch, failedIDs: Set<String>, online: Bool = true) -> PendingBatch?` (Backend/Library/OfflineDownloadManager.swift:712)
- `nonisolated static func pendingBatches(file: SavedFile<[PendingBatch]> = pendingBatchesFile, defaults: FileDefaults = .shared) -> [PendingBatch]` (Backend/Library/OfflineDownloadManager.swift:722)
- `nonisolated static func isRemovedFromLibrary(_ id: String) -> Bool` (Backend/Library/OfflineDownloadManager.swift:774)
- `static func userAskedFor(ids: [String])` (Backend/Library/OfflineDownloadManager.swift:778)
- `nonisolated static func cancelDownloads(ids: Set<String>)` (Backend/Library/OfflineDownloadManager.swift:783)
- `func cancel(ids: Set<String>)` (Backend/Library/OfflineDownloadManager.swift:795)
- `nonisolated static func uncancel(ids: [String])` (Backend/Library/OfflineDownloadManager.swift:802)
- `nonisolated static func resumable(_ batches: [PendingBatch]) -> [PendingBatch]` (Backend/Library/OfflineDownloadManager.swift:812)
- `func resumePendingBatches() async` (Backend/Library/OfflineDownloadManager.swift:818)
- `static func discardAutomaticBatches()` (Backend/Library/OfflineDownloadManager.swift:835)
- `func isDownloading(_ id: String) -> Bool` (Backend/Library/OfflineDownloadManager.swift:839)
- `func downloadBatch(_ items: [MediaItem], resolvedURLs: [String: URL] = [:], label: String, refreshAfter: Bool = true, keepLatestOnly: Bool = true, resuming resumeID: UUID? = nil, automatic: Bool = false) async` (Backend/Library/OfflineDownloadManager.swift:844)
- `nonisolated static func makeRepairedItem(savedURL: URL, cleanTitle: String, item: MediaItem, repairedAlbum: String?, repairedArt: URL?, existing: MediaItem?) -> (item: MediaItem, modified: TimeInterval)?` (Backend/Library/OfflineDownloadManager.swift:905)
- `static func flushBatchWrites(repairs: [OfflineDownloadManager.DownloadBatchWrites.PendingRepair], retiredIDs: Set<String>, reapplyingTagEdits: Bool = false)` (Backend/Library/OfflineDownloadManager.swift:936)
- `nonisolated static func applyingBatchWrites(to entries: [String: DatabaseStore.StoredEntry], repairs: [DownloadBatchWrites.PendingRepair], retiredIDs: Set<String>, overrides: [String: DatabaseStore.TagOverride]? = nil, isCancelled: (String) -> Bool) -> [String: DatabaseStore.StoredEntry]` (Backend/Library/OfflineDownloadManager.swift:957)
- `nonisolated static func artistFolderName(_ raw: String) -> String` (Backend/Library/OfflineDownloadManager.swift:1017)
- `nonisolated static func sanitizePathComponent(_ raw: String) -> String` (Backend/Library/OfflineDownloadManager.swift:1023)

### OfflineDownloadManager.DownloadBatchWrites (class)

Declared: `Backend/Library/OfflineDownloadManager.swift:688`

Used by: no other file.

Uses: AlbumEditionKey, ArtworkStore, AutoLibraryDownloader, BatchStatusLines, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryMirrors, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, Work

- `var repairs: [PendingRepair]` (Backend/Library/OfflineDownloadManager.swift:696)
- `var retiredIDs: Set<String>` (Backend/Library/OfflineDownloadManager.swift:697)

### OfflineDownloadManager.DownloadBatchWrites.PendingRepair (struct)

Declared: `Backend/Library/OfflineDownloadManager.swift:689`

Used by: no other file.

Uses: AlbumEditionKey, ArtworkStore, AutoLibraryDownloader, BatchStatusLines, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryMirrors, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager.JobProgress, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, Work

- `let savedURL: URL` (Backend/Library/OfflineDownloadManager.swift:690)
- `let cleanTitle: String` (Backend/Library/OfflineDownloadManager.swift:691)
- `let item: MediaItem` (Backend/Library/OfflineDownloadManager.swift:692)
- `let repairedAlbum: String?` (Backend/Library/OfflineDownloadManager.swift:693)
- `let repairedArt: URL?` (Backend/Library/OfflineDownloadManager.swift:694)

### OfflineDownloadManager.JobProgress (struct)

Declared: `Backend/Library/OfflineDownloadManager.swift:27`

Used by 3 files: `Backend/State/LibraryState.swift` 3, `Views/Album/AlbumRowDownloads.swift` 1, `Views/QueueTab/QueueTabView.swift` 3

Uses: AlbumEditionKey, ArtworkStore, AutoLibraryDownloader, BatchStatusLines, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryMirrors, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.PendingBatch, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, Work

- `var progress: Double` (Backend/Library/OfflineDownloadManager.swift:28)
- `var isCompleted: Bool` (Backend/Library/OfflineDownloadManager.swift:29)
- `var localURL: URL?` (Backend/Library/OfflineDownloadManager.swift:30)
- `var error: String?` (Backend/Library/OfflineDownloadManager.swift:31)

### OfflineDownloadManager.PendingBatch (struct)

Declared: `Backend/Library/OfflineDownloadManager.swift:702`

Used by: no other file.

Uses: AlbumEditionKey, ArtworkStore, AutoLibraryDownloader, BatchStatusLines, DatabaseStore, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DownloadDestination, DownloadPlan, DownloadReuse, DownloadedVideos, FavoriteMove, FileDefaults, HostedSheet, LibraryMirrors, LibraryState, LibraryTwin, LocalAlbum, Locked, LyricsService, MediaItem, MediaLibrary, ModSettings, ModuleRegistry, ModuleRoles, ModulesView, MusicBackend, NetworkPath, OfflineDownloadManager.DownloadBatchWrites, OfflineDownloadManager.DownloadBatchWrites.PendingRepair, OfflineDownloadManager.JobProgress, PreloadStore, RangedDownload, SameRecording, SavedFile, SavedMoveLog, StreamAssetLoader, Toast, Toast.Action, TouchLog, Work

- `let id: UUID` (Backend/Library/OfflineDownloadManager.swift:703)
- `let label: String` (Backend/Library/OfflineDownloadManager.swift:704)
- `let items: [MediaItem]` (Backend/Library/OfflineDownloadManager.swift:705)
- `var automatic: Bool?` (Backend/Library/OfflineDownloadManager.swift:706)
- `var attempts: Int?` (Backend/Library/OfflineDownloadManager.swift:707)

### PlayHistoryStore (class)

Declared: `Backend/Library/PlayHistoryStore.swift:18`

Used by 9 files: `Backend/Create/CreateService.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/History/HistorySessionPlays.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 3, `Views/Stats/RadioView.swift` 22, `Views/Stats/StatsGraph.swift` 2

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayedStats, SavedFile, SongLength, Work

- `static let shared` (Backend/Library/PlayHistoryStore.swift:19)
- `private(set) var entries: [PlayHistoryEntry]` (Backend/Library/PlayHistoryStore.swift:21)
- `private(set) var statsEntries: [PlayHistoryEntry]` (Backend/Library/PlayHistoryStore.swift:22)
- `private(set) var plays: [PlayHistoryEntry]` (Backend/Library/PlayHistoryStore.swift:23)
- `let landing` (Backend/Library/PlayHistoryStore.swift:29)
- `private(set) var statsRevision` (Backend/Library/PlayHistoryStore.swift:31)
- `init(file: SavedFile<[PlayHistoryEntry]>, settings: FileDefaults)` (Backend/Library/PlayHistoryStore.swift:47)
- `func loaded() async` (Backend/Library/PlayHistoryStore.swift:56)
- `nonisolated static func restoredEntries(_ entries: [PlayHistoryEntry]) -> [PlayHistoryEntry]` (Backend/Library/PlayHistoryStore.swift:94)
- `func record(_ item: MediaItem, at date: Date = Date(), secondsListened: TimeInterval? = nil, completed: Bool? = nil, counted: Bool? = nil)` (Backend/Library/PlayHistoryStore.swift:103)
- `func clear()` (Backend/Library/PlayHistoryStore.swift:112)
- `func removeEntries(where isRemoved: (PlayHistoryEntry) -> Bool)` (Backend/Library/PlayHistoryStore.swift:120)
- `func albumPlayCounts() -> [String: Int]` (Backend/Library/PlayHistoryStore.swift:126)
- `nonisolated static func tally(entries: [PlayHistoryEntry], window: StatsWindow, sortBy metric: StatsSortMetric, now: Date = Date()) -> StatsSummary` (Backend/Library/PlayHistoryStore.swift:239)

### PlayHistoryStore.AlbumStats (struct)

Declared: `Backend/Library/PlayHistoryStore.swift:197`

Used by 1 files: `Views/Stats/RadioView.swift` 4

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayHistoryStore.ArtistStats, PlayHistoryStore.Landing, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSortMetric, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, PlayedStats, SavedFile, SongLength, Work

- `let id: String` (Backend/Library/PlayHistoryStore.swift:198)
- `let albumTitle: String` (Backend/Library/PlayHistoryStore.swift:199)
- `let artistName: String` (Backend/Library/PlayHistoryStore.swift:200)
- `let artworkURL: URL?` (Backend/Library/PlayHistoryStore.swift:201)
- `let playCount: Int` (Backend/Library/PlayHistoryStore.swift:202)
- `let seconds: TimeInterval` (Backend/Library/PlayHistoryStore.swift:203)

### PlayHistoryStore.ArtistStats (struct)

Declared: `Backend/Library/PlayHistoryStore.swift:182`

Used by 1 files: `Views/Stats/RadioView.swift` 2

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayHistoryStore.AlbumStats, PlayHistoryStore.Landing, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSortMetric, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, PlayedStats, SavedFile, SongLength, Work

- `var id: String` (Backend/Library/PlayHistoryStore.swift:183)
- `let artistName: String` (Backend/Library/PlayHistoryStore.swift:184)
- `let artworkURL: URL?` (Backend/Library/PlayHistoryStore.swift:185)
- `let playCount: Int` (Backend/Library/PlayHistoryStore.swift:186)
- `let seconds: TimeInterval` (Backend/Library/PlayHistoryStore.swift:187)

### PlayHistoryStore.Landing (class)

Declared: `Backend/Library/PlayHistoryStore.swift:34`

Used by: no other file.

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSortMetric, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, PlayedStats, SavedFile, SongLength, Work

- `fileprivate(set) var isDone` (Backend/Library/PlayHistoryStore.swift:35)

### PlayHistoryStore.SongStats (struct)

Declared: `Backend/Library/PlayHistoryStore.swift:190`

Used by 1 files: `Views/Stats/RadioView.swift` 2

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.Landing, PlayHistoryStore.StatsSortMetric, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, PlayedStats, SavedFile, SongLength, Work

- `var id: String` (Backend/Library/PlayHistoryStore.swift:191)
- `let track: MediaItem` (Backend/Library/PlayHistoryStore.swift:192)
- `let playCount: Int` (Backend/Library/PlayHistoryStore.swift:193)
- `let seconds: TimeInterval` (Backend/Library/PlayHistoryStore.swift:194)

### PlayHistoryStore.StatsSortMetric (enum)

Declared: `Backend/Library/PlayHistoryStore.swift:175`

Used by: no other file.

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.Landing, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, PlayedStats, SavedFile, SongLength, Work

Cases: minutes, streams

- `var id: String` (Backend/Library/PlayHistoryStore.swift:179)

### PlayHistoryStore.StatsSummary (struct)

Declared: `Backend/Library/PlayHistoryStore.swift:222`

Used by 1 files: `Views/Stats/RadioView.swift` 8

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.Landing, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSortMetric, PlayHistoryStore.StatsWindow, PlayedStats, SavedFile, SongLength, Work

- `let totalMinutes: Int` (Backend/Library/PlayHistoryStore.swift:223)
- `let totalSeconds: TimeInterval` (Backend/Library/PlayHistoryStore.swift:224)
- `let totalStreams: Int` (Backend/Library/PlayHistoryStore.swift:225)
- `let uniqueSongs: Int` (Backend/Library/PlayHistoryStore.swift:226)
- `let uniqueArtists: Int` (Backend/Library/PlayHistoryStore.swift:227)
- `let uniqueAlbums: Int` (Backend/Library/PlayHistoryStore.swift:228)
- `let streakDays: Int` (Backend/Library/PlayHistoryStore.swift:229)
- `let topArtists: [ArtistStats]` (Backend/Library/PlayHistoryStore.swift:230)
- `let topSongs: [SongStats]` (Backend/Library/PlayHistoryStore.swift:231)
- `let topAlbums: [AlbumStats]` (Backend/Library/PlayHistoryStore.swift:232)
- `static let empty` (Backend/Library/PlayHistoryStore.swift:234)

### PlayHistoryStore.StatsWindow (enum)

Declared: `Backend/Library/PlayHistoryStore.swift:142`

Used by 2 files: `Views/Stats/RadioView.swift` 4, `Views/Stats/StatsGraph.swift` 2

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.Landing, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSortMetric, PlayHistoryStore.StatsSummary, PlayedStats, SavedFile, SongLength, Work

Cases: days7, months1, months3, months6, months12, lifetime

- `var id: String` (Backend/Library/PlayHistoryStore.swift:150)
- `var shortLabel: String` (Backend/Library/PlayHistoryStore.swift:152)
- `func cutoff(from now: Date) -> Date?` (Backend/Library/PlayHistoryStore.swift:163)

### PlayedStats (protocol)

Declared: `Backend/Library/PlayHistoryStore.swift:8`; extended: `Backend/Library/PlayHistoryStore.swift:13`

Used by: no other file.

Uses: ArtworkStore, DatabaseStore, FileDefaults, FreezeLog.Saved, MediaItem, PlayHistoryEntry, PlayHistoryList, PlayHistoryStore, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.Landing, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSortMetric, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, SavedFile, SongLength, Work

- `var playCount: Int` (Backend/Library/PlayHistoryStore.swift:9)
- `var seconds: TimeInterval` (Backend/Library/PlayHistoryStore.swift:10)
- `var minutes: Int` (Backend/Library/PlayHistoryStore.swift:14)

### PlaylistStore (class)

Declared: `Backend/Library/PlaylistStore.swift:5`; extended: `Backend/State/LibraryState.swift:192`, `Debug/LibraryWriteProbes.swift:21`

Used by 7 files: `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Create/CreateService.swift` 2, `Backend/Downloads/AutoLibraryDownloader.swift` 2, `Backend/History/HistoryStore.swift` 5, `Backend/History/SessionRecorder.swift` 1, `Backend/State/LibraryMirrors.swift` 1, `Views/History/LibraryChangesView.swift` 1

Uses: Activity, ActivitySubject, AlbumFactsStore, AlbumLookup, AlbumOrder, DatabaseStore, DatabaseStore.MergeRecord, DatabaseStore.TagOverride, FavoriteMove, FavoriteMove.Favorites, FavoritesFile, FavoritesStore, HistoryStore, LibraryChange, LibraryMirror, LibraryMirrors, LibraryOperation, LibraryShelf, LibraryState, LibraryState.Signal, LibraryWrite, LibraryWriteProbes, LibraryWriter, LocalAlbum, MediaItem, MediaLibrary, OfflineDownloadManager, OfflineDownloadManager.JobProgress, PlaylistBook, PlaylistEdit, PlaylistHistoryChange, PlaylistState, SavedFileFormat, SavedRead, SongCover.Shown, SongKey, TouchLog, UserPlaylist, Work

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
- `static let shared` (Backend/State/LibraryState.swift:193)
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

Extended in: `Backend/Library/LibraryScanner.swift:740`

- `func unusedURL(for url: URL, alsoTaken: (URL) -> Bool = { _ in false }) -> URL` (Backend/Library/LibraryScanner.swift:741)
- `func importDestination(for source: URL, named name: String? = nil, in folder: URL) -> URL?` (Backend/Library/LibraryScanner.swift:754)
- `func copyReplacing(from source: URL, to destination: URL) throws` (Backend/Library/LibraryScanner.swift:761)

### MediaItem (from Core-Models)

Extended in: `Backend/Library/DatabaseStore.swift:660`, `Backend/Library/MediaLibrary.swift:63`

- `var listsAsMusicVideo: Bool` (Backend/Library/DatabaseStore.swift:661)
- `var libraryArtist: String` (Backend/Library/MediaLibrary.swift:64)

### PlayHistoryEntry (from Core-Library)

Extended in: `Backend/Library/PlayHistoryStore.swift:4`

- `var heardSeconds: TimeInterval` (Backend/Library/PlayHistoryStore.swift:5)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (6 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:200`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- CacheBook: `Backend/Support/WorkActivity.swift:228`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`

### addToLibrary (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:485`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:15`

### album (25 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:726`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:321`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:353`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:408`
- LibraryState: `Backend/State/LibraryState.swift:292`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:216`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:253`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:35`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:267`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:314`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:274`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:317`
- ShareText: `Core/Shared/ShareText.swift:6`
- SongShown: `Core/SongState/SongState.swift:34`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Views/Artist/LocalArtistSections.swift:90`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumIndex (2 types)

- MediaLibrary: `Backend/Library/MediaLibrary.swift:125`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:20`

### albumTitle (9 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- MediaLibrary.DuplicateCopy: `Backend/Library/MediaLibrary.swift:665`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:199`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### albums (12 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:130`
- LibraryState: `Backend/State/LibraryState.swift:255`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- SearchService: `Backend/Search/SearchService.swift:24`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:380`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:84`
- StatsDay: `Views/Stats/StatsGraph.swift:15`

### applyHistory (2 types)

- LibraryState: `Backend/State/LibraryState.swift:342`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:91`

### artist (22 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:58`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:251`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:273`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:7`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- SongShown: `Core/SongState/SongState.swift:33`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### artistName (13 types)

- ArtistSongIndex.Song: `Views/Artist/LocalArtistSections.swift:89`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- FileTags: `Core/Library/FileTags.swift:5`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:755`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:74`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:200`
- PlayHistoryStore.ArtistStats: `Backend/Library/PlayHistoryStore.swift:184`
- SearchLead: `Core/Search/SearchLead.swift:44`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:509`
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
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:706`

### cancel (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:471`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:795`

### clear (5 types)

- CleanBook: `Core/Clean/CleanRun.swift:84`
- CleanJobs: `Backend/Clean/CleanJobs.swift:59`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:82`
- SongLoudness: `Backend/Playback/SongLoudness.swift:67`

### copies (3 types)

- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:68`
- SongShown.State: `Core/SongState/SongState.swift:25`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:17`

### create (2 types)

- PlaylistBook: `Core/Library/PlaylistBook.swift:20`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:40`

### createdAt (2 types)

- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:51`
- UserPlaylist: `Core/Library/UserPlaylist.swift:7`

### currentVersion (2 types)

- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:4`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:370`

### delete (4 types)

- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:187`

### discNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:27`
- FileTags: `Core/Library/FileTags.swift:8`
- MediaItem: `Core/Models/MusicModels.swift:31`, `Core/Models/MusicModels.swift:143`
- Song: `Backend/Models/Models.swift:20`

### download (4 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:484`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- SongShown: `Core/SongState/SongState.swift:43`

### duplicateCopies (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:81`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:697`

### duration (13 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:293`
- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:30`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:129`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### empty (2 types)

- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:11`
- PlayHistoryStore.StatsSummary: `Backend/Library/PlayHistoryStore.swift:234`

### entries (6 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:4`
- CacheRow: `Backend/Support/WorkActivity.swift:214`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:685`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:31`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:21`
- ZIPDirectory: `Core/Library/ZIPDirectory.swift:24`

### error (5 types)

- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:13`
- FMResponse: `Backend/LastFM/LastFMClient.swift:199`
- Notice: `Core/Shared/Notice.swift:20`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:31`
- SafeLog: `Core/Support/SafeLog.swift:4`

### failed (5 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- DatabaseStore.LinkCache: `Backend/Library/DatabaseStore.swift:206`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:23`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:93`

### file (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### filename (2 types)

- LibraryScanner.ArchivedAudioFile: `Backend/Library/LibraryScanner.swift:485`
- TagOverrideMatch: `Backend/Library/TagOverrideMatch.swift:4`

### fingerprint (3 types)

- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:64`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:389`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:108`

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

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:53`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:73`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### genre (4 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:59`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:29`
- FileTags: `Core/Library/FileTags.swift:10`
- MediaItem: `Core/Models/MusicModels.swift:33`

### group (8 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:552`
- PlaySessions: `Core/History/PlaySessions.swift:60`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### headCut (2 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:291`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:12`

### heardSeconds (2 types)

- ListenedPlay: `Core/History/SessionArtists.swift:6`
- PlayHistoryEntry: `Backend/Library/PlayHistoryStore.swift:5`

### hits (5 types)

- CacheRow: `Backend/Support/WorkActivity.swift:215`
- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:99`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:43`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:8`
- SearchService.Section: `Backend/Search/SearchService.swift:14`

### identityKey (2 types)

- LibraryScanner: `Backend/Library/LibraryScanner.swift:256`
- ScanProgressList: `Core/Library/ScanProgressList.swift:17`

### isCompleted (2 types)

- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:12`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:29`

### isDownloading (2 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:839`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:23`

### isRunning (3 types)

- ScanQueue: `Backend/Library/ScanQueue.swift:2`
- TourController: `Views/Onboarding/Tour.swift:85`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:33`

### item (20 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:692`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:97`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:257`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:64`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`

### items (15 types)

- AddToPlaylistSheet: `Views/Library/PlaylistsView.swift:322`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:54`
- ChangeCover: `Views/History/LibraryChangesView.swift:400`
- EraActionRow: `Views/Album/AlbumActionRow.swift:50`
- HistoryStore: `Backend/History/HistoryStore.swift:370`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:9`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:261`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:705`
- PickListPopover: `Views/Shared/ArrowPopover.swift:43`
- PlaylistState: `Core/History/HistoryModels.swift:9`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:100`
- ShareKit: `Views/Shared/ShareKit.swift:55`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:305`
- SongPages: `Views/Shared/SongPages.swift:4`
- UserPlaylist: `Core/Library/UserPlaylist.swift:6`

### jobs (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:138`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:34`

### key (25 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:34`
- AlbumEditionKey: `Core/Library/AlbumEditionKey.swift:19`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:104`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:89`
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

### label (25 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:668`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:5`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Artwork/ImageStore.swift:13`
- LibrarySongSort: `Core/Library/LibraryLists.swift:6`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:704`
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

### landing (2 types)

- GlassMorph: `Views/NowPlaying/GlassMorph.swift:144`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:29`

### libraryArtist (2 types)

- ArtistSongIndex.Song: `Views/Artist/LocalArtistSections.swift:88`
- MediaItem: `Backend/Library/MediaLibrary.swift:64`

### loaded (2 types)

- HistoryStore: `Backend/History/HistoryStore.swift:158`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:56`

### localID (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:133`
- SongKey: `Core/Library/SongKey.swift:28`

### localURL (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:123`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:30`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:44`

### members (2 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:178`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:50`

### message (21 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:13`
- CreateService.APIError: `Backend/Create/CreateService.swift:38`
- HistoryStore.Outcome: `Backend/History/HistoryStore.swift:24`
- LibraryScanner.EmptiedFolder: `Backend/Library/LibraryScanner.swift:121`
- LongPressTip: `Views/Onboarding/Tips.swift:79`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:42`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:72`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:65`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:51`
- LyricsStarTip: `Views/Onboarding/Tips.swift:58`
- MiniBarTip: `Views/Onboarding/Tips.swift:14`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:21`
- QualityTip: `Views/Onboarding/Tips.swift:93`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:35`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:142`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:135`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:100`
- TipCard: `Views/Onboarding/Tips.swift:183`
- TourStep: `Views/Onboarding/Tour.swift:34`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:86`

### minutes (2 types)

- HistoryText: `Core/History/HistoryText.swift:30`
- PlayedStats: `Backend/Library/PlayHistoryStore.swift:14`

### modified (2 types)

- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:57`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:7`

### move (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- BarWatch: `Core/Shared/BarMotion.swift:47`, `Core/Shared/BarMotion.swift:72`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:143`

### moved (7 types)

- ClipHold: `Core/Shared/ClipHold.swift:30`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:236`
- LibraryScanner.AlbumArchive: `Backend/Library/LibraryScanner.swift:105`
- OperationSummary: `Core/History/HistoryModels.swift:83`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:6`
- ScreenLaunch: `Debug/ScreenLaunch.swift:71`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:65`

### names (6 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### overrideKey (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:97`
- SongKey: `Core/Library/SongKey.swift:19`

### playCount (4 types)

- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:202`
- PlayHistoryStore.ArtistStats: `Backend/Library/PlayHistoryStore.swift:186`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:193`
- PlayedStats: `Backend/Library/PlayHistoryStore.swift:9`

### playlist (6 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:109`

### playlists (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:134`
- LibraryOperation: `Core/History/HistoryModels.swift:96`
- LibraryState: `Backend/State/LibraryState.swift:266`
- PlaylistBook: `Core/Library/PlaylistBook.swift:10`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:15`

### plays (10 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:23`
- PlaySession: `Core/History/PlaySessions.swift:6`
- PlaySessions.Key: `Core/History/PlaySessions.swift:23`
- SocialChartSong: `Views/Social/SocialSample.swift:145`
- SocialListener: `Views/Social/SocialSample.swift:151`
- SocialRecap: `Views/Social/SocialSample.swift:76`
- SocialRecapTrack: `Views/Social/SocialSample.swift:59`
- StatsRanked: `Views/Stats/StatsGraph.swift:5`

### progress (11 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:131`
- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:11`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:147`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:96`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:28`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:404`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:391`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:76`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:59`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:12`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### ranked (3 types)

- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:107`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:39`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:85`

### read (10 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:48`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:45`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- Work.Lane: `Backend/Work/Work.swift:56`

### ready (5 types)

- CatalogRegroup.Output: `Views/Trackers/ArtistCatalogRegroup.swift:29`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:122`
- SocialSongFind: `Core/Create/SocialSongFind.swift:36`, `Core/Create/SocialSongFind.swift:67`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:19`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:17`

### rebased (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:80`
- SongCover: `Core/Artwork/SongCover.swift:72`
- SongKey: `Core/Library/SongKey.swift:41`

### recent (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:70`
- ActivityFeed: `Backend/Support/WorkActivity.swift:244`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:16`

### recentAlbums (2 types)

- LibraryListsMemo: `Views/Library/LibraryListsView.swift:22`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:107`

### record (6 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:44`
- FlightRecorder: `Debug/LaunchHooks.swift:531`
- HistoryStore: `Backend/History/HistoryStore.swift:211`
- LibraryLedger: `Backend/History/LibraryLedger.swift:188`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:103`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:89`

### recordings (3 types)

- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:77`
- SongCopies: `Backend/Duplicates/SongCopies.swift:5`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:37`

### refresh (7 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:263`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:35`
- Lantern: `Backend/Support/Lantern+Device.swift:93`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:124`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:296`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:27`

### release (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:6`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:37`
- ClipRelease: `Core/Shared/ClipRelease.swift:12`, `Core/Shared/ClipRelease.swift:29`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:219`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- PageSwipeState: `Views/Shared/SwipePager.swift:216`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:50`

### remember (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:41`
- CreateService: `Backend/Create/CreateService.swift:266`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:128`
- Lantern: `Backend/Support/Lantern+Device.swift:177`
- LibraryWriter: `Backend/State/LibraryState.swift:69`

### remoteIDs (2 types)

- MediaItem: `Core/Models/MusicModels.swift:147`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:175`

### remove (13 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:227`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:57`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### rename (2 types)

- PlaylistBook: `Core/Library/PlaylistBook.swift:28`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:52`

### reorder (4 types)

- LibraryPins: `Views/Library/LibraryPins.swift:59`
- PlaylistBook: `Core/Library/PlaylistBook.swift:58`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:78`
- SearchService: `Backend/Search/SearchService.swift:503`

### replaceArtwork (3 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:531`
- PlaylistBook: `Core/Library/PlaylistBook.swift:78`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:46`

### resolved (4 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:99`, `Backend/Search/AlbumFactsStore.swift:103`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:9`
- DatabaseStore.LinkCache: `Backend/Library/DatabaseStore.swift:205`
- PrivateSymbol: `Backend/Support/PrivateSymbol.swift:20`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:56`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:1204`

### rules (14 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:26`
- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:296`
- LongPressTip: `Views/Onboarding/Tips.swift:77`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:40`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:70`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:63`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:49`
- LyricsStarTip: `Views/Onboarding/Tips.swift:56`
- MiniBarTip: `Views/Onboarding/Tips.swift:12`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:19`
- QualityTip: `Views/Onboarding/Tips.swift:91`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:33`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:98`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:84`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:116`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:142`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/SavedData/SavedFile.swift:94`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:145`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:24`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:66`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### search (6 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:310`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SearchProvider: `Backend/Search/SearchProvider.swift:169`
- SearchService: `Backend/Search/SearchService.swift:124`

### seconds (10 types)

- BarWatch.Move: `Core/Shared/BarMotion.swift:44`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:203`
- PlayHistoryStore.ArtistStats: `Backend/Library/PlayHistoryStore.swift:187`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:194`
- PlayedStats: `Backend/Library/PlayHistoryStore.swift:10`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Views/Stats/StatsGraph.swift:13`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:102`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Backend/Store/LRUCache.swift:28`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Work/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### shade (3 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:119`
- CoverColors: `Backend/Library/CoverColors.swift:18`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:14`

### shelf (4 types)

- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:55`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:27`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:6`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:293`

### shown (22 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:73`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:374`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- Covers: `Backend/Artwork/Covers.swift:16`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HistoryPreview: `Core/History/HistoryPreview.swift:4`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Artwork/ImageStore.swift:70`
- LibrarySongRow: `Views/Library/LibraryHome.swift:482`
- LibraryState: `Backend/State/LibraryStateShown.swift:4`, `Backend/State/LibraryStateShown.swift:8`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:248`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- SongRow: `Views/Album/AlbumSongRow.swift:10`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### songIDs (3 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:26`
- LibraryLists: `Core/Library/LibraryLists.swift:27`
- LibraryListsMemo: `Views/Library/LibraryListsView.swift:41`

### songs (22 types)

- Album: `Backend/Models/Models.swift:81`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:54`
- AlbumSection: `Backend/Models/Models.swift:134`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:78`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:103`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:10`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:129`, `Views/Artist/LocalArtistSections.swift:165`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:256`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:379`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:153`
- StatsDay: `Views/Stats/StatsGraph.swift:16`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### sourceID (4 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:66`
- MediaLibrary.DuplicateCopy: `Backend/Library/MediaLibrary.swift:664`
- Song: `Backend/Models/Models.swift:16`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:13`

### state (8 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:457`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`

### stop (8 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:350`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:290`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:157`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`

### tailCut (2 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:292`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:13`

### toParse (2 types)

- LibraryScanner.ScanPlan: `Backend/Library/LibraryScanner.swift:265`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:11`

### toggle (4 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:106`
- SessionFolds: `Core/History/PlaySessions.swift:162`
- SocialInboxState: `Views/Social/SocialView.swift:10`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:25`

### track (15 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:74`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:370`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:192`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### trackNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:28`
- FileTags: `Core/Library/FileTags.swift:9`
- MediaItem: `Core/Models/MusicModels.swift:32`
- Palette: `Views/Shared/Theme.swift:13`

### tracks (16 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:667`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:107`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:508`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:306`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:263`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:365`
- SocialRecap: `Views/Social/SocialSample.swift:78`
- SocialRecapArtist: `Views/Social/SocialSample.swift:64`

### version (15 types)

- CoverColors: `Backend/Library/CoverColors.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:304`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:369`
- StorePolicy: `Backend/Store/Cache.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### versions (9 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:258`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:678`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:81`
- SongComments: `Views/NowPlaying/SongComments.swift:77`

### warm (4 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:860`
- CoverColors: `Backend/Library/CoverColors.swift:23`
- SocialPlay: `Views/Social/SocialSample.swift:93`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:27`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:60`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- FileTags: `Core/Library/FileTags.swift:11`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:77`
- OnlineVideo: `Backend/Search/SearchProvider.swift:126`
