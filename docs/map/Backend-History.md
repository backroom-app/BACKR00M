# Backend-History

Folder `Backroom/Backend/History`: 14 files, 25 types, 180 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-History (75), Backend-SavedData (10), Backend-Library (6), Backend-Work (6), Core-Shared (6), Core-Stats (6), Core-Library (4), Backend-Playback (3), Backend-Settings (3), Backend-Store (3), Core-Models (3), Backend-State (2), Backend-Artwork (1), Core-Search (1), Views-Shared (1).

Its types are used from: Views-History (21), Backend-Playback (5), Backend-Import (4), Views-Settings (3), Backend-Library (2), Backend-Modules (2), Backend-Search (2), Views-NowPlaying (2), Views-Social (2), Views-Stats (2), Backend-Create (1), Backend-LastFM (1), Backend-State (1), Backend-Support (1).

## Files

- `Backend/History/HistoryChunks.swift`: HistoryChunks
- `Backend/History/HistoryHash.swift`: HistoryHash
- `Backend/History/HistoryStore.swift`: HistoryStore, HistoryStore.Outcome, HistoryStore.UndoOffer, PlayHistoryEntry (extension)
- `Backend/History/LibraryLedger.swift`: LibraryLedger, LibraryLedger.Forgotten, LibraryLedger.Rebuilt, LibraryLedger.Recorded, LibraryLedger.Walk
- `Backend/History/PlaceLookupStore.swift`: PlaceLookupStore
- `Backend/History/PlayHistory.swift`: PlayHistory
- `Backend/History/PlaylistDiff.swift`: PlaylistDiff, VersionComparison
- `Backend/History/PlaylistMerge.swift`: PlaylistMerge, PlaylistMerge.Outcome
- `Backend/History/RoadPacks.swift`: NetworkActivity, RoadPacks, RoadPacks.Problem
- `Backend/History/SessionPlaceFinder.swift`: SessionPlaceFinder
- `Backend/History/SessionRecorder.swift`: SessionRecorder, SessionRecorder.Restored
- `Backend/History/StatsDaily.swift`: StatsDaily
- `Backend/History/TrailRecorder.swift`: TrailRecorder
- `Backend/History/TrailStore.swift`: TrailStore

## Types

### HistoryChunks (class)

Declared: `Backend/History/HistoryChunks.swift:4`

Used by 1 files: `Backend/History/HistoryStore.swift` 10

Uses: SavedFolder, SavedFolder.Read

- `nonisolated let folder: SavedFolder<[String: Entry]>` (Backend/History/HistoryChunks.swift:5)
- `init(directory: URL)` (Backend/History/HistoryChunks.swift:10)
- `func peek(_ file: String) -> [String: Entry]?` (Backend/History/HistoryChunks.swift:14)
- `func load(_ file: String) async -> [String: Entry]` (Backend/History/HistoryChunks.swift:18)
- `func load(_ files: Set<String>) async` (Backend/History/HistoryChunks.swift:34)
- `func update(_ file: String, _ changes: [String: Entry?])` (Backend/History/HistoryChunks.swift:41)
- `func replace(_ file: String, with payload: [String: Entry])` (Backend/History/HistoryChunks.swift:58)
- `func remove(_ file: String)` (Backend/History/HistoryChunks.swift:64)

### HistoryHash (enum)

Declared: `Backend/History/HistoryHash.swift:3`

Used by 2 files: `Backend/History/HistoryStore.swift` 3, `Backend/History/LibraryLedger.swift` 4

Uses: Hashing

- `static func key(_ id: String) -> String` (Backend/History/HistoryHash.swift:4)
- `static func content(_ ids: [String]) -> String` (Backend/History/HistoryHash.swift:9)
- `static func sequence(_ ids: [String]) -> String` (Backend/History/HistoryHash.swift:13)
- `static func bucket(_ id: String, of count: Int) -> Int` (Backend/History/HistoryHash.swift:17)

### HistoryStore (class)

Declared: `Backend/History/HistoryStore.swift:6`

Used by 11 files: `Backend/History/PlayHistory.swift` 2, `Backend/History/RoadPacks.swift` 1, `Backend/History/SessionRecorder.swift` 3, `Backend/History/TrailStore.swift` 1, `Backend/Library/PlaylistStore.swift` 3, `Views/History/HistoryPieces.swift` 2, `Views/History/HistorySessionPlays.swift` 1, `Views/History/LibraryChangesView.swift` 3, `Views/History/PlaylistHistoryView.swift` 4, `Views/History/SessionDetailView.swift` 2, `Views/Stats/RadioView.swift` 1

Uses: AppDataRegistry, DatabaseStore, HistoryChunks, HistoryHash, HistorySchema, LibraryFiles, LibraryHeads, LibraryIndex, LibraryLedger, LibraryLedger.Rebuilt, LibraryMonth, LibraryOperation, LibraryState, ListenedPlay, ListeningSession, MediaItem, NamedSnapshot, Notice, OperationText, PlayHistoryEntry, PlaylistChangeInput, PlaylistDiff, PlaylistMerge, PlaylistState, PlaylistStore, RevisionHeader, RevisionItems, SavedFile, SavedFolder, SavedFolder.Read, SessionCalendar, SessionHeader, SessionIndex, SessionTracker, UserPlaylist, Work

- `static let shared` (Backend/History/HistoryStore.swift:7)
- `static let folderName` (Backend/History/HistoryStore.swift:10)
- `static let itemBuckets` (Backend/History/HistoryStore.swift:11)
- `private(set) var ledger` (Backend/History/HistoryStore.swift:31)
- `private(set) var sessions: [SessionHeader]` (Backend/History/HistoryStore.swift:32)
- `private(set) var isLoaded` (Backend/History/HistoryStore.swift:33)
- `private(set) var revision` (Backend/History/HistoryStore.swift:34)
- `private(set) var changesFrom: String?` (Backend/History/HistoryStore.swift:35)
- `var undoOffer: UndoOffer?` (Backend/History/HistoryStore.swift:36)
- `init(folder: URL, backups: URL)` (Backend/History/HistoryStore.swift:76)
- `func loaded() async` (Backend/History/HistoryStore.swift:158)
- `var activeSession: ListeningSession?` (Backend/History/HistoryStore.swift:162)
- `static func chunk(_ date: Date) -> String` (Backend/History/HistoryStore.swift:188)
- `func state(of playlist: UserPlaylist?) -> PlaylistState?` (Backend/History/HistoryStore.swift:198)
- `func baseline(_ playlists: [UserPlaylist])` (Backend/History/HistoryStore.swift:202)
- `func record(_ kind: LibraryOperation.Kind, _ changes: [(id: UUID, before: UserPlaylist?, after: UserPlaylist?)], undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) -> UUID` (Backend/History/HistoryStore.swift:211)
- `var hasOlderChanges: Bool` (Backend/History/HistoryStore.swift:292)
- `func loadChanges(atLeast count: Int) async` (Backend/History/HistoryStore.swift:297)
- `func loadVersions(of playlistID: UUID) async` (Backend/History/HistoryStore.swift:310)
- `func findOperation(_ id: UUID, near month: String? = nil) async -> LibraryOperation?` (Backend/History/HistoryStore.swift:319)
- `func findHeader(_ id: UUID, near month: String? = nil) async -> RevisionHeader?` (Backend/History/HistoryStore.swift:329)
- `func rebuild(_ revisionID: UUID, near month: String? = nil) async -> LibraryLedger.Rebuilt` (Backend/History/HistoryStore.swift:343)
- `func register(_ items: [MediaItem])` (Backend/History/HistoryStore.swift:360)
- `func items(_ ids: [String]) async -> [String: MediaItem]` (Backend/History/HistoryStore.swift:370)
- `nonisolated static func isAvailable(_ item: MediaItem?) -> Bool` (Backend/History/HistoryStore.swift:383)
- `func undo(_ operationID: UUID) async -> Outcome` (Backend/History/HistoryStore.swift:389)
- `func restore(_ revisionID: UUID, label: String?) async -> Outcome` (Backend/History/HistoryStore.swift:417)
- `func addSnapshot(named name: String, playlist: UUID, revision revisionID: UUID? = nil)` (Backend/History/HistoryStore.swift:453)
- `func renameSnapshot(_ id: UUID, to name: String)` (Backend/History/HistoryStore.swift:462)
- `func removeSnapshot(_ id: UUID)` (Backend/History/HistoryStore.swift:470)
- `func erasePlaylistHistory(_ playlistID: UUID)` (Backend/History/HistoryStore.swift:477)
- `func eraseLibraryHistory()` (Backend/History/HistoryStore.swift:497)
- `func pruneItems() async` (Backend/History/HistoryStore.swift:516)
- `func commit(_ session: ListeningSession)` (Backend/History/HistoryStore.swift:546)
- `func saveActive(_ session: ListeningSession?)` (Backend/History/HistoryStore.swift:558)
- `func session(_ id: UUID) async -> ListeningSession?` (Backend/History/HistoryStore.swift:563)
- `func deleteSession(_ id: UUID)` (Backend/History/HistoryStore.swift:570)
- `func eraseSessions()` (Backend/History/HistoryStore.swift:581)

### HistoryStore.Outcome (enum)

Declared: `Backend/History/HistoryStore.swift:19`

Used by: not traced (another type has the same name).

Uses: AppDataRegistry, DatabaseStore, HistoryChunks, HistoryHash, HistorySchema, HistoryStore.UndoOffer, LibraryFiles, LibraryHeads, LibraryIndex, LibraryLedger, LibraryLedger.Rebuilt, LibraryMonth, LibraryOperation, LibraryState, ListenedPlay, ListeningSession, MediaItem, NamedSnapshot, Notice, OperationText, PlayHistoryEntry, PlaylistChangeInput, PlaylistDiff, PlaylistMerge, PlaylistState, PlaylistStore, RevisionHeader, RevisionItems, SavedFile, SavedFolder, SavedFolder.Read, SessionCalendar, SessionHeader, SessionIndex, SessionTracker, UserPlaylist, Work

Cases: done, nothing, failed

- `var message: Notice` (Backend/History/HistoryStore.swift:24)

### HistoryStore.UndoOffer (struct)

Declared: `Backend/History/HistoryStore.swift:13`

Used by: no other file.

Uses: AppDataRegistry, DatabaseStore, HistoryChunks, HistoryHash, HistorySchema, LibraryFiles, LibraryHeads, LibraryIndex, LibraryLedger, LibraryLedger.Rebuilt, LibraryMonth, LibraryOperation, LibraryState, ListenedPlay, ListeningSession, MediaItem, NamedSnapshot, Notice, OperationText, PlayHistoryEntry, PlaylistChangeInput, PlaylistDiff, PlaylistMerge, PlaylistState, PlaylistStore, RevisionHeader, RevisionItems, SavedFile, SavedFolder, SavedFolder.Read, SessionCalendar, SessionHeader, SessionIndex, SessionTracker, UserPlaylist, Work

- `let id: UUID` (Backend/History/HistoryStore.swift:14)
- `let text: Notice` (Backend/History/HistoryStore.swift:15)
- `let at: Date` (Backend/History/HistoryStore.swift:16)

### LibraryLedger (struct)

Declared: `Backend/History/LibraryLedger.swift:3`

Used by 2 files: `Backend/History/HistoryStore.swift` 10, `Views/History/LibraryChangesView.swift` 2

Uses: HistoryHash, ItemDelta, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistDiff, PlaylistState, RevisionHeader, RevisionItems, SessionCalendar, UndoLink

- `static let snapshotEvery` (Backend/History/LibraryLedger.swift:4)
- `private(set) var months: Set<String>` (Backend/History/LibraryLedger.swift:41)
- `init(heads saved: LibraryHeads = LibraryHeads())` (Backend/History/LibraryLedger.swift:43)
- `var saved: LibraryHeads` (Backend/History/LibraryLedger.swift:53)
- `func header(_ id: UUID) -> RevisionHeader?` (Backend/History/LibraryLedger.swift:68)
- `func operation(_ id: UUID) -> LibraryOperation?` (Backend/History/LibraryLedger.swift:72)
- `func month(of operationID: UUID) -> String?` (Backend/History/LibraryLedger.swift:76)
- `func head(of playlistID: UUID) -> RevisionHeader?` (Backend/History/LibraryLedger.swift:80)
- `func lastLive(of playlistID: UUID) -> RevisionHeader?` (Backend/History/LibraryLedger.swift:84)
- `func hasLoaded(_ month: String) -> Bool` (Backend/History/LibraryLedger.swift:88)
- `func revisions(of playlistID: UUID) -> [RevisionHeader]` (Backend/History/LibraryLedger.swift:92)
- `func snapshots(of playlistID: UUID) -> [NamedSnapshot]` (Backend/History/LibraryLedger.swift:103)
- `var changes: [LibraryOperation]` (Backend/History/LibraryLedger.swift:107)
- `func changes(since month: String?) -> [LibraryOperation]` (Backend/History/LibraryLedger.swift:111)
- `var deletedPlaylists: [RevisionHeader]` (Backend/History/LibraryLedger.swift:119)
- `func undoLink(_ operationID: UUID) -> UndoLink?` (Backend/History/LibraryLedger.swift:123)
- `func undoneBy(_ operationID: UUID) -> UUID?` (Backend/History/LibraryLedger.swift:127)
- `func contains(_ operationID: UUID) -> Bool` (Backend/History/LibraryLedger.swift:131)
- `func chain(of id: UUID) -> [RevisionHeader]?` (Backend/History/LibraryLedger.swift:135)
- `func walkToBase(_ id: UUID) -> Walk` (Backend/History/LibraryLedger.swift:140)
- `func walkToFirst(of playlistID: UUID) -> Walk` (Backend/History/LibraryLedger.swift:144)
- `func rebuild(_ id: UUID, items: (UUID) -> RevisionItems?) -> Rebuilt` (Backend/History/LibraryLedger.swift:169)
- `static func matches(_ header: RevisionHeader?, _ state: PlaylistState?, sequence: String? = nil) -> Bool` (Backend/History/LibraryLedger.swift:181)
- `mutating func record(_ kind: LibraryOperation.Kind, changes: [PlaylistChangeInput], at date: Date, chunk: String, id: UUID = UUID(), undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) -> Recorded?` (Backend/History/LibraryLedger.swift:188)
- `mutating func absorb(_ month: String, operations: [LibraryOperation], versions: [RevisionHeader]) -> Bool` (Backend/History/LibraryLedger.swift:225)
- `static func summary(_ kind: LibraryOperation.Kind, _ changes: [PlaylistChangeInput], label: String?) -> OperationSummary` (Backend/History/LibraryLedger.swift:307)
- `mutating func addSnapshot(_ snapshot: NamedSnapshot)` (Backend/History/LibraryLedger.swift:327)
- `mutating func renameSnapshot(_ id: UUID, to name: String)` (Backend/History/LibraryLedger.swift:333)
- `mutating func removeSnapshot(_ id: UUID)` (Backend/History/LibraryLedger.swift:338)
- `mutating func forget(playlist playlistID: UUID) -> Forgotten` (Backend/History/LibraryLedger.swift:342)
- `static func split(_ old: LibraryIndex, month: (Date) -> String = { SessionCalendar.chunk(for: $0) }) -> (heads: LibraryHeads, months: [String: LibraryMonth])` (Backend/History/LibraryLedger.swift:362)
- `static func recovered(_ months: [String: LibraryMonth]) -> LibraryLedger` (Backend/History/LibraryLedger.swift:383)

### LibraryLedger.Forgotten (struct)

Declared: `Backend/History/LibraryLedger.swift:24`

Used by: no other file.

Uses: HistoryHash, ItemDelta, LibraryHeads, LibraryIndex, LibraryLedger.Rebuilt, LibraryLedger.Recorded, LibraryLedger.Walk, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistDiff, PlaylistState, RevisionHeader, RevisionItems, SessionCalendar, UndoLink

- `var revisions: [RevisionHeader]` (Backend/History/LibraryLedger.swift:25)
- `var operations: [String: [UUID]]` (Backend/History/LibraryLedger.swift:26)

### LibraryLedger.Rebuilt (enum)

Declared: `Backend/History/LibraryLedger.swift:12`

Used by 2 files: `Backend/History/HistoryStore.swift` 1, `Views/History/LibraryChangesView.swift` 2

Uses: HistoryHash, ItemDelta, LibraryHeads, LibraryIndex, LibraryLedger.Forgotten, LibraryLedger.Recorded, LibraryLedger.Walk, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistDiff, PlaylistState, RevisionHeader, RevisionItems, SessionCalendar, UndoLink

Cases: state, deleted, unreadable

### LibraryLedger.Recorded (struct)

Declared: `Backend/History/LibraryLedger.swift:6`

Used by: no other file.

Uses: HistoryHash, ItemDelta, LibraryHeads, LibraryIndex, LibraryLedger.Forgotten, LibraryLedger.Rebuilt, LibraryLedger.Walk, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistDiff, PlaylistState, RevisionHeader, RevisionItems, SessionCalendar, UndoLink

- `let operation: LibraryOperation` (Backend/History/LibraryLedger.swift:7)
- `let headers: [RevisionHeader]` (Backend/History/LibraryLedger.swift:8)
- `let items: [UUID: RevisionItems]` (Backend/History/LibraryLedger.swift:9)

### LibraryLedger.Walk (enum)

Declared: `Backend/History/LibraryLedger.swift:18`

Used by: no other file.

Uses: HistoryHash, ItemDelta, LibraryHeads, LibraryIndex, LibraryLedger.Forgotten, LibraryLedger.Rebuilt, LibraryLedger.Recorded, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistDiff, PlaylistState, RevisionHeader, RevisionItems, SessionCalendar, UndoLink

Cases: complete, needs, broken

### NetworkActivity (class)

Declared: `Backend/History/RoadPacks.swift:6`

Used by 19 files: `Backend/Create/CreateService.swift` 2, `Backend/History/PlaceLookupStore.swift` 1, `Backend/Import/DeezerClient.swift` 1, `Backend/Import/WebSessionImport/SoundCloudSession.swift` 1, `Backend/Import/WebSessionImport/SpotifySession.swift` 1, `Backend/Import/WebSessionImport/TidalSession.swift` 1, `Backend/LastFM/LastFMClient.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Modules/ModuleEngine.swift` 2, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/RangedDownload.swift` 1, `Backend/Playback/StreamAssetLoader.swift` 4, `Backend/Search/SearchProvider.swift` 1, `Backend/Search/SpotifyClient.swift` 1, `Backend/Support/BoundedFetch.swift` 1, `Views/History/HistoryMapPieces.swift` 1, `Views/History/HistoryMapView.swift` 1, `Views/NowPlaying/TrackDestination.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: DatabaseStore, HistoryStore, NetworkLedger, NetworkPath, NetworkVisit, OverpassFailure, OverpassRoads, PlaceNames, RecordingPick.Result, RoadLimits, RoadManifest, RoadPack, RoadPackFailure, RoadPacks, RoadPacks.Problem, RoadSegment, RoadTile, SavedFile, SavedFolder, Work

- `static let shared` (Backend/History/RoadPacks.swift:7)
- `private(set) var visits: [NetworkVisit]` (Backend/History/RoadPacks.swift:10)
- `nonisolated static func note(_ url: URL?, _ purpose: String)` (Backend/History/RoadPacks.swift:16)
- `func record(host: String, purpose: String, requests: Int = 1, bytes: Int = 0, title: String? = nil)` (Backend/History/RoadPacks.swift:22)

### PlaceLookupStore (class)

Declared: `Backend/History/PlaceLookupStore.swift:5`

Used by 1 files: `Backend/History/SessionPlaceFinder.swift` 1

Uses: ModSettings, NetworkActivity, NetworkLedger, PlaceLookup, SavedFile

- `static let shared` (Backend/History/PlaceLookupStore.swift:6)
- `func name(latitude: Double, longitude: Double) async -> String?` (Backend/History/PlaceLookupStore.swift:10)

### PlayHistory (class)

Declared: `Backend/History/PlayHistory.swift:7`

Used by 8 files: `Backend/State/LibraryStateLists.swift` 1, `Views/History/HistoryMapView.swift` 2, `Views/History/HistorySessionPlays.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 1, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialRecapReveal.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: Covers, HistoryStore, MapColorBy, MapDay, MapDays, PlayHistoryEntry, PlayHistoryStore, PlaySessions, PlaySessions.Listing, PlayStats, RoadLimits, SessionArtists, SessionHeader, Speeding, SpeedingMark, StatsDaily, StatsWindow, TrailPoint, WeeklyRecapData, Work

- `static let shared` (Backend/History/PlayHistory.swift:8)
- `private(set) var playsVersion` (Backend/History/PlayHistory.swift:10)
- `init(store: PlayHistoryStore, sessions: HistoryStore)` (Backend/History/PlayHistory.swift:17)
- `var isEmpty: Bool` (Backend/History/PlayHistory.swift:25)
- `var recentPlays: [PlayHistoryEntry]` (Backend/History/PlayHistory.swift:30)
- `func clearRecentPlays()` (Backend/History/PlayHistory.swift:35)
- `func albumPlays() -> [String: Int]` (Backend/History/PlayHistory.swift:39)
- `func playStats(_ window: StatsWindow) async -> PlayStats` (Backend/History/PlayHistory.swift:50)
- `func weeklyRecap(_ week: DateInterval) async -> WeeklyRecapData?` (Backend/History/PlayHistory.swift:59)
- `func sessions(_ key: PlaySessions.Key) async -> PlaySessions.Listing<PlayHistoryEntry>` (Backend/History/PlayHistory.swift:65)
- `func mapDays(_ points: [TrailPoint], in window: DateInterval, by colorBy: MapColorBy) async -> [MapDay]` (Backend/History/PlayHistory.swift:71)
- `func speeding(_ points: [TrailPoint], limits: RoadLimits) async -> [SpeedingMark]` (Backend/History/PlayHistory.swift:79)
- `func artistNames() async -> [String]` (Backend/History/PlayHistory.swift:87)
- `func artists(in session: SessionHeader) async -> [(name: String, seconds: TimeInterval)]` (Backend/History/PlayHistory.swift:93)

### PlaylistDiff (struct)

Declared: `Backend/History/PlaylistDiff.swift:3`

Used by 5 files: `Backend/History/HistoryStore.swift` 1, `Backend/History/LibraryLedger.swift` 1, `Backend/History/PlaylistMerge.swift` 1, `Views/History/LibraryChangesView.swift` 1, `Views/History/PlaylistHistoryView.swift` 2

Uses: LibraryOperation, OperationText, PlaylistState, VersionComparison

- `let added: [String]` (Backend/History/PlaylistDiff.swift:4)
- `let removed: [String]` (Backend/History/PlaylistDiff.swift:5)
- `let moved: Int` (Backend/History/PlaylistDiff.swift:6)
- `let reordered: Bool` (Backend/History/PlaylistDiff.swift:7)
- `static let none` (Backend/History/PlaylistDiff.swift:9)
- `init(from old: [String], to new: [String])` (Backend/History/PlaylistDiff.swift:11)
- `init(_ kind: LibraryOperation.Kind, before: PlaylistState?, after: PlaylistState?)` (Backend/History/PlaylistDiff.swift:24)
- `var isEmpty: Bool` (Backend/History/PlaylistDiff.swift:32)
- `static func songs(_ list: [String]) -> [String]` (Backend/History/PlaylistDiff.swift:34)

### PlaylistMerge (enum)

Declared: `Backend/History/PlaylistMerge.swift:3`

Used by 1 files: `Backend/History/HistoryStore.swift` 1

Uses: Notice, PlaylistDiff, PlaylistState

- `static func reverting(before: PlaylistState?, after: PlaylistState?, current: PlaylistState?) -> Outcome` (Backend/History/PlaylistMerge.swift:10)
- `static func revert(before: PlaylistState, after: PlaylistState, current: PlaylistState) -> PlaylistState` (Backend/History/PlaylistMerge.swift:31)

### PlaylistMerge.Outcome (enum)

Declared: `Backend/History/PlaylistMerge.swift:4`

Used by: not traced (another type has the same name).

Uses: Notice, PlaylistDiff, PlaylistState

Cases: apply, nothing, conflict

### RoadPacks (class)

Declared: `Backend/History/RoadPacks.swift:31`

Used by 2 files: `Views/History/HistoryMapPieces.swift` 2, `Views/History/HistoryMapView.swift` 1

Uses: DatabaseStore, HistoryStore, NetworkActivity, NetworkLedger, NetworkPath, NetworkVisit, OverpassFailure, OverpassRoads, PlaceNames, RecordingPick.Result, RoadLimits, RoadManifest, RoadPack, RoadPackFailure, RoadSegment, RoadTile, SavedFile, SavedFolder, Work

- `static let shared` (Backend/History/RoadPacks.swift:32)
- `static let host` (Backend/History/RoadPacks.swift:36)
- `static let purpose` (Backend/History/RoadPacks.swift:37)
- `static let credit` (Backend/History/RoadPacks.swift:38)
- `private(set) var progress: (done: Int, of: Int)?` (Backend/History/RoadPacks.swift:49)
- `private(set) var problem: Problem?` (Backend/History/RoadPacks.swift:50)
- `private(set) var cause: (any Error)?` (Backend/History/RoadPacks.swift:51)
- `private(set) var version` (Backend/History/RoadPacks.swift:52)
- `init(folder: URL)` (Backend/History/RoadPacks.swift:54)
- `func missing(_ tiles: [RoadTile]) -> [RoadTile]` (Backend/History/RoadPacks.swift:68)
- `func limits(for tiles: [RoadTile]) async -> RoadLimits` (Backend/History/RoadPacks.swift:72)
- `func download(_ tiles: [RoadTile], onCellular: Bool) async` (Backend/History/RoadPacks.swift:96)

### RoadPacks.Problem (enum)

Declared: `Backend/History/RoadPacks.swift:41`

Used by: no other file.

Uses: DatabaseStore, HistoryStore, NetworkActivity, NetworkLedger, NetworkPath, NetworkVisit, OverpassFailure, OverpassRoads, PlaceNames, RecordingPick.Result, RoadLimits, RoadManifest, RoadPack, RoadPackFailure, RoadSegment, RoadTile, SavedFile, SavedFolder, Work

Cases: busy, offline, failed

### SessionPlaceFinder (class)

Declared: `Backend/History/SessionPlaceFinder.swift:5`

Used by 2 files: `Backend/History/SessionRecorder.swift` 2, `Views/Settings/BackendSettingsView.swift` 1

Uses: ModSettings, PlaceLookup, PlaceLookupStore, PlaceNames, SessionPlace, SessionPlaceSteps, SessionPlaceSteps.Access, SessionRecorder, Toast, Work

- `static let shared` (Backend/History/SessionPlaceFinder.swift:6)
- `func switched(_ on: Bool)` (Backend/History/SessionPlaceFinder.swift:24)
- `func find(end: Bool, for id: UUID)` (Backend/History/SessionPlaceFinder.swift:28)
- `nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation])` (Backend/History/SessionPlaceFinder.swift:66)
- `nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error)` (Backend/History/SessionPlaceFinder.swift:74)
- `nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager)` (Backend/History/SessionPlaceFinder.swift:83)

### SessionRecorder (class)

Declared: `Backend/History/SessionRecorder.swift:4`

Used by 6 files: `Backend/History/SessionPlaceFinder.swift` 1, `Backend/Playback/PlaybackCoordinator+Session.swift` 1, `Backend/Playback/PlaybackCoordinator+Transport.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/History/HistorySessionPlays.swift` 1, `Views/History/SessionDetailView.swift` 1

Uses: Hashing, HistoryStore, ListeningSession, MediaItem, Notice, OperationText, PlaybackCoordinator, PlaybackCoordinator.RepeatMode, PlayerSnapshot, PlaylistStore, SessionOrigin, SessionPlace, SessionPlaceFinder, SessionRepeat, SessionTracker, SongLength, Store, StoreKey, StorePolicy, TrailRecorder, UserPlaylist, Work

- `static let shared` (Backend/History/SessionRecorder.swift:5)
- `init(store: HistoryStore)` (Backend/History/SessionRecorder.swift:34)
- `func checkpoint(_ player: PlaybackCoordinator)` (Backend/History/SessionRecorder.swift:49)
- `func queueReplaced()` (Backend/History/SessionRecorder.swift:61)
- `func place(_ place: SessionPlace, end: Bool, for id: UUID)` (Backend/History/SessionRecorder.swift:106)
- `static func repeatMode(_ mode: PlaybackCoordinator.RepeatMode) -> SessionRepeat` (Backend/History/SessionRecorder.swift:117)
- `static func repeatMode(_ mode: SessionRepeat) -> PlaybackCoordinator.RepeatMode` (Backend/History/SessionRecorder.swift:125)
- `static func origin(of list: [MediaItem], playlists: [UserPlaylist]) -> SessionOrigin?` (Backend/History/SessionRecorder.swift:141)
- `func restore(_ session: ListeningSession, player: PlaybackCoordinator) async -> Restored` (Backend/History/SessionRecorder.swift:159)

### SessionRecorder.Restored (struct)

Declared: `Backend/History/SessionRecorder.swift:154`

Used by: no other file.

Uses: Hashing, HistoryStore, ListeningSession, MediaItem, Notice, OperationText, PlaybackCoordinator, PlaybackCoordinator.RepeatMode, PlayerSnapshot, PlaylistStore, SessionOrigin, SessionPlace, SessionPlaceFinder, SessionRepeat, SessionTracker, SongLength, Store, StoreKey, StorePolicy, TrailRecorder, UserPlaylist, Work

- `let message: Notice?` (Backend/History/SessionRecorder.swift:155)
- `let started: Bool` (Backend/History/SessionRecorder.swift:156)

### StatsDaily (enum)

Declared: `Backend/History/StatsDaily.swift:3`

Used by 1 files: `Backend/History/PlayHistory.swift` 1

Uses: MediaItem, PlayArt, PlayArt.Cover, PlayHistoryEntry, StatsDay, StatsRanked, StatsWindow

- `static let maxBars` (Backend/History/StatsDaily.swift:4)
- `static func days(entries: [PlayHistoryEntry], window: StatsWindow, now: Date = Date()) -> [StatsDay]` (Backend/History/StatsDaily.swift:22)

### TrailRecorder (class)

Declared: `Backend/History/TrailRecorder.swift:5`

Used by 3 files: `Backend/History/SessionRecorder.swift` 1, `Views/History/HistoryMapView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: ModSettings, TrailFilter, TrailFix, TrailStore, Work

- `static let shared` (Backend/History/TrailRecorder.swift:6)
- `nonisolated static let speedSlack` (Backend/History/TrailRecorder.swift:15)
- `init(store: TrailStore)` (Backend/History/TrailRecorder.swift:17)
- `func heard(playing: Bool)` (Backend/History/TrailRecorder.swift:41)
- `func askIfNeeded()` (Backend/History/TrailRecorder.swift:49)
- `func settingChanged()` (Backend/History/TrailRecorder.swift:54)
- `nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation])` (Backend/History/TrailRecorder.swift:87)
- `nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error)` (Backend/History/TrailRecorder.swift:98)
- `nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager)` (Backend/History/TrailRecorder.swift:100)

### TrailStore (class)

Declared: `Backend/History/TrailStore.swift:4`

Used by 2 files: `Backend/History/TrailRecorder.swift` 2, `Views/History/HistoryMapView.swift` 1

Uses: DatabaseStore, HistoryStore, SavedFolder, TrailPoint

- `static let shared` (Backend/History/TrailStore.swift:5)
- `static let place: URL` (Backend/History/TrailStore.swift:7)
- `private(set) var version` (Backend/History/TrailStore.swift:33)
- `init(folder: URL)` (Backend/History/TrailStore.swift:35)
- `func add(_ points: [TrailPoint])` (Backend/History/TrailStore.swift:50)
- `func all() async -> [TrailPoint]` (Backend/History/TrailStore.swift:58)
- `func newest() async -> TrailPoint?` (Backend/History/TrailStore.swift:68)
- `func clear()` (Backend/History/TrailStore.swift:74)

### VersionComparison (struct)

Declared: `Backend/History/PlaylistDiff.swift:56`

Used by 1 files: `Views/History/PlaylistHistoryView.swift` 2

Uses: LibraryOperation, OperationText, PlaylistDiff, PlaylistState

- `let restoring: PlaylistDiff` (Backend/History/PlaylistDiff.swift:57)
- `let nameNow: String?` (Backend/History/PlaylistDiff.swift:58)
- `let nameThen: String` (Backend/History/PlaylistDiff.swift:59)
- `init(version: PlaylistState, now: PlaylistState?)` (Backend/History/PlaylistDiff.swift:61)
- `var comesBack: [String]` (Backend/History/PlaylistDiff.swift:67)
- `var leaves: [String]` (Backend/History/PlaylistDiff.swift:68)
- `var reordered: Bool` (Backend/History/PlaylistDiff.swift:69)
- `var renamed: Bool` (Backend/History/PlaylistDiff.swift:70)
- `var isSame: Bool` (Backend/History/PlaylistDiff.swift:71)
- `var effect: String` (Backend/History/PlaylistDiff.swift:73)

## Extensions here of types from elsewhere

### PlayHistoryEntry (from Core-Library)

Extended in: `Backend/History/HistoryStore.swift:591`

- `var listenedArtist: String` (Backend/History/HistoryStore.swift:592)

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
- TrailStore: `Backend/History/TrailStore.swift:50`

### addSnapshot (2 types)

- HistoryStore: `Backend/History/HistoryStore.swift:453`
- LibraryLedger: `Backend/History/LibraryLedger.swift:327`

### added (4 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:13`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:234`
- OperationSummary: `Core/History/HistoryModels.swift:81`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:4`

### all (5 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:12`
- DefaultModules: `Core/Modules/DefaultModules.swift:14`
- ModulePins: `Core/Modules/ModulePins.swift:11`
- TourStep: `Views/Onboarding/Tour.swift:57`
- TrailStore: `Backend/History/TrailStore.swift:58`

### artistNames (2 types)

- PlayHistory: `Backend/History/PlayHistory.swift:87`
- SessionFilters: `Views/History/SessionsHeader.swift:6`

### artists (16 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView+Footer.swift:28`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:93`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:98`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:162`
- SocialSample: `Views/Social/SocialSample.swift:221`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:239`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:31`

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
- SpeedTick: `Views/History/HistoryMapPieces.swift:288`
- SpeedingMark: `Core/History/Speeding.swift:4`
- TrailFix: `Core/History/TrailFilter.swift:15`
- TrailPoint: `Core/History/TrailFilter.swift:6`
- UndoLink: `Core/History/HistoryModels.swift:122`

### chain (2 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:19`
- LibraryLedger: `Backend/History/LibraryLedger.swift:135`

### changes (5 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:211`, `Backend/SavedData/AppDataRegistry.swift:288`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:115`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`
- ModuleReview: `Core/Modules/ModuleReview.swift:36`

### chunk (4 types)

- HistoryStore: `Backend/History/HistoryStore.swift:188`
- RevisionHeader: `Core/History/HistoryModels.swift:66`
- SessionCalendar: `Core/History/ListeningSession.swift:290`
- SessionHeader: `Core/History/ListeningSession.swift:64`

### clear (7 types)

- CleanBook: `Core/Clean/CleanRun.swift:84`
- CleanJobs: `Backend/Clean/CleanJobs.swift:59`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:25`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:106`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:82`
- SongLoudness: `Backend/Playback/SongLoudness.swift:67`
- TrailStore: `Backend/History/TrailStore.swift:74`

### commit (4 types)

- BuildStamp: `App/BuildStamp.swift:4`
- HistoryStore: `Backend/History/HistoryStore.swift:546`
- ModulePins.Pin: `Core/Modules/ModulePins.swift:6`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:20`

### content (10 types)

- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:176`
- HistoryHash: `Backend/History/HistoryHash.swift:9`
- ListActionSection: `Views/Album/AlbumActionRow.swift:83`
- PictureCard: `Views/Shared/ArtworkView.swift:72`
- PictureColumnCard: `Views/Shared/ArtworkView.swift:89`
- SettingRow: `Views/Settings/SettingRow.swift:6`
- SheetBottomStack: `Views/Shared/SheetHeights.swift:72`
- SwipePager: `Views/Shared/SwipePager.swift:28`
- TileGridView: `Views/Shared/StatsLook.swift:147`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:141`

### credit (4 types)

- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:11`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:104`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:24`
- RoadPacks: `Backend/History/RoadPacks.swift:38`

### days (7 types)

- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:5`
- InboxNotices: `Core/Models/InboxNotices.swift:84`
- MapDays: `Core/History/MapDays.swift:34`
- PlayStats: `Core/Stats/PlayStats.swift:115`
- SocialRecap: `Views/Social/SocialSample.swift:93`
- StatsDaily: `Backend/History/StatsDaily.swift:22`
- StatsGraphView: `Views/Stats/StatsGraph.swift:8`

### download (6 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:271`, `Views/Settings/ExportifyImportView.swift:290`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:318`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- RoadPacks: `Backend/History/RoadPacks.swift:96`
- SongShown: `Core/SongState/SongState.swift:43`

### find (3 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:877`
- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:28`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:65`

### folder (9 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:5`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:6`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### folderName (2 types)

- HistoryStore: `Backend/History/HistoryStore.swift:10`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:5`

### forget (9 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:293`
- Lantern: `Backend/Support/Lantern+Device.swift:189`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:179`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### header (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Header.swift:81`
- AlbumSection: `Backend/Models/Models.swift:133`
- ChatThreads: `Core/Models/ChatThreads.swift:139`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:82`
- OnlineArtistView: `Views/Artist/OnlineArtistView+Header.swift:18`
- PlaySession: `Core/History/PlaySessions.swift:5`

### heard (7 types)

- ListenClock: `Core/Playback/ListenClock.swift:4`
- ListeningSession: `Core/History/ListeningSession.swift:33`
- PlaySession: `Core/History/PlaySessions.swift:10`
- SameRecording: `Backend/Albums/AlbumVersions.swift:198`
- SessionHeader: `Core/History/ListeningSession.swift:57`
- SessionPlay: `Core/History/ListeningSession.swift:18`
- TrailRecorder: `Backend/History/TrailRecorder.swift:41`

### host (8 types)

- NetworkHost: `Core/History/NetworkLedger.swift:13`
- NetworkVisit: `Core/History/NetworkLedger.swift:4`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:41`
- RoadPack: `Core/History/RoadPack.swift:10`
- RoadPacks: `Backend/History/RoadPacks.swift:36`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:28`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:15`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:15`

### isAvailable (3 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:38`
- HistoryStore: `Backend/History/HistoryStore.swift:383`
- VocalSplitter: `Backend/Clean/CleanAudio.swift:166`

### isEmpty (5 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:14`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:57`
- ArtistCredit: `Core/Search/ArtistCredit.swift:26`
- PlayHistory: `Backend/History/PlayHistory.swift:25`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:32`

### isLoaded (4 types)

- HistoryStore: `Backend/History/HistoryStore.swift:33`
- LibraryFiles: `Backend/State/LibraryFiles.swift:11`
- LibraryState: `Backend/State/LibraryState.swift:779`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:32`

### isSame (3 types)

- CleanPrintMatch: `Core/Clean/CleanPrint.swift:56`
- SoundMatch.Verdict: `Backend/Albums/SoundMatch.swift:34`
- VersionComparison: `Backend/History/PlaylistDiff.swift:71`

### items (21 types)

- AddToPlaylistSheet: `Views/Library/PlaylistsView.swift:281`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:54`
- ChangeCover: `Views/History/LibraryChangesView.swift:400`
- DeezerProfile.Page: `Core/Import/ImportBatch.swift:32`
- EraActionRow: `Views/Album/AlbumActionRow.swift:50`
- HistoryStore: `Backend/History/HistoryStore.swift:370`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:9`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:219`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:547`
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

### lastLive (2 types)

- LibraryHeads: `Core/History/HistoryModels.swift:128`
- LibraryLedger: `Backend/History/LibraryLedger.swift:84`

### limits (2 types)

- RoadPacks: `Backend/History/RoadPacks.swift:72`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:8`

### listenedArtist (2 types)

- ListenedPlay: `Core/History/SessionArtists.swift:4`
- PlayHistoryEntry: `Backend/History/HistoryStore.swift:592`

### load (17 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### loaded (4 types)

- FirstScan: `Core/Library/FirstScan.swift:6`
- HistoryStore: `Backend/History/HistoryStore.swift:158`
- LibraryFiles: `Backend/State/LibraryFiles.swift:13`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:48`

### locationManager (2 types)

- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:66`, `Backend/History/SessionPlaceFinder.swift:74`
- TrailRecorder: `Backend/History/TrailRecorder.swift:87`, `Backend/History/TrailRecorder.swift:98`

### locationManagerDidChangeAuthorization (2 types)

- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:83`
- TrailRecorder: `Backend/History/TrailRecorder.swift:100`

### matches (5 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:181`
- LibraryTwin: `Core/Search/CatalogIdentity.swift:220`
- LyricSearchIndex: `Core/Lyrics/LyricMatch.swift:31`
- SettingsSearch: `Views/Settings/BackendSettingsView.swift:542`

### message (24 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- ChatSend: `Core/Models/ChatThreads.swift:155`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:13`
- CreateService.APIError: `Backend/Create/CreateService.swift:38`
- EmptiedFolder: `Core/Library/LibraryArchive.swift:20`
- HistoryStore.Outcome: `Backend/History/HistoryStore.swift:24`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:22`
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
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:155`
- SocialChats: `Views/Social/SocialChats.swift:47`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:151`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:100`
- TipCard: `Views/Onboarding/Tips.swift:183`
- TourStep: `Views/Onboarding/Tour.swift:47`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:86`

### missing (2 types)

- PlaylistBook: `Core/Library/PlaylistBook.swift:44`
- RoadPacks: `Backend/History/RoadPacks.swift:68`

### month (2 types)

- LibraryLedger: `Backend/History/LibraryLedger.swift:76`
- NetworkLedger: `Core/History/NetworkLedger.swift:64`

### moved (7 types)

- ClipHold: `Core/Shared/ClipHold.swift:30`
- LibraryArchive: `Core/Library/LibraryArchive.swift:4`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:236`
- OperationSummary: `Core/History/HistoryModels.swift:83`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:6`
- ScreenLaunch: `Debug/ScreenLaunch.swift:71`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:65`

### none (4 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:24`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:9`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:90`
- SongCover.Shown: `Core/Artwork/SongCover.swift:14`

### note (9 types)

- Activity: `Backend/Support/WorkActivity.swift:88`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:111`
- DescriptionSource: `Core/Search/DescriptionSource.swift:23`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- NetworkActivity: `Backend/History/RoadPacks.swift:16`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`
- WebImportSite: `Core/Import/LibraryImportFile.swift:47`

### operation (4 types)

- LibraryLedger: `Backend/History/LibraryLedger.swift:72`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:7`
- RevisionHeader: `Core/History/HistoryModels.swift:64`
- UndoLink: `Core/History/HistoryModels.swift:120`

### operations (3 types)

- LibraryIndex: `Core/History/HistoryModels.swift:114`
- LibraryLedger.Forgotten: `Backend/History/LibraryLedger.swift:26`
- LibraryMonth: `Core/History/HistoryModels.swift:134`

### origin (6 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:24`
- ImageResult: `Backend/Artwork/ImageStore.swift:81`
- ListeningSession: `Core/History/ListeningSession.swift:34`
- PlayerSnapshot: `Core/History/ListeningSession.swift:95`
- SessionHeader: `Core/History/ListeningSession.swift:58`
- SessionRecorder: `Backend/History/SessionRecorder.swift:141`

### peek (8 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Core/Shared/LRUCache.swift:34`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:108`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Shelf: `Backend/Store/Cache.swift:341`
- Store: `Backend/Store/Cache.swift:102`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

### place (14 types)

- ArtistMenu.From: `Views/Library/LibraryPins.swift:163`
- HomeScrollFade: `Views/Library/LibraryView.swift:113`
- MapBubble: `Core/History/MapBubble.swift:33`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:20`
- SchoolPlace: `Core/Models/SchoolSearch.swift:5`
- SchoolSearch: `Core/Models/SchoolSearch.swift:19`
- SessionCalendar: `Core/History/ListeningSession.swift:231`
- SessionRecorder: `Backend/History/SessionRecorder.swift:106`
- SessionTracker: `Core/History/ListeningSession.swift:170`
- SettingsArtRow: `Views/Settings/SettingRow.swift:55`
- SettingsSongRow: `Views/Settings/SettingRow.swift:24`
- SongShown: `Core/SongState/SongState.swift:42`
- Toast: `Views/Shared/Toast.swift:63`
- TrailStore: `Backend/History/TrailStore.swift:7`

### problem (4 types)

- CommentTimeRule: `Core/Comments/CommentWire.swift:56`
- ModulePins: `Core/Modules/ModulePins.swift:30`
- OverpassRoads: `Core/History/RoadLimits.swift:47`
- RoadPacks: `Backend/History/RoadPacks.swift:50`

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
- RoadPacks: `Backend/History/RoadPacks.swift:49`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### purpose (3 types)

- NetworkHost: `Core/History/NetworkLedger.swift:14`
- NetworkVisit: `Core/History/NetworkLedger.swift:5`
- RoadPacks: `Backend/History/RoadPacks.swift:37`

### rebuild (2 types)

- HistoryStore: `Backend/History/HistoryStore.swift:343`
- LibraryLedger: `Backend/History/LibraryLedger.swift:169`

### record (8 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:44`
- FlightRecorder: `Debug/LaunchHooks.swift:528`
- HistoryStore: `Backend/History/HistoryStore.swift:211`
- LibraryLedger: `Backend/History/LibraryLedger.swift:188`
- NetworkActivity: `Backend/History/RoadPacks.swift:22`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:95`
- PlayedSources: `Backend/Playback/PlayedSources.swift:13`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:89`

### remove (15 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
- LibraryState: `Backend/State/LibraryStateFiles.swift:17`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:489`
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

### removeSnapshot (2 types)

- HistoryStore: `Backend/History/HistoryStore.swift:470`
- LibraryLedger: `Backend/History/LibraryLedger.swift:338`

### removed (7 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:17`
- ItemDelta: `Core/History/HistoryModels.swift:18`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:235`
- OperationSummary: `Core/History/HistoryModels.swift:82`
- Palette: `Views/Shared/Theme.swift:7`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:5`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:12`

### renameSnapshot (2 types)

- HistoryStore: `Backend/History/HistoryStore.swift:462`
- LibraryLedger: `Backend/History/LibraryLedger.swift:333`

### renamed (3 types)

- LibraryState: `Backend/State/LibraryState.swift:239`
- SongComment: `Views/NowPlaying/SongComments.swift:23`
- VersionComparison: `Backend/History/PlaylistDiff.swift:70`

### reordered (2 types)

- PlaylistDiff: `Backend/History/PlaylistDiff.swift:7`
- VersionComparison: `Backend/History/PlaylistDiff.swift:69`

### repeatMode (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:40`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:33`
- PlayerSnapshot: `Core/History/ListeningSession.swift:93`
- SessionRecorder: `Backend/History/SessionRecorder.swift:117`, `Backend/History/SessionRecorder.swift:125`

### restore (8 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:146`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:39`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:159`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Cache.swift:143`

### restoring (2 types)

- Store: `Backend/Store/Cache.swift:147`
- VersionComparison: `Backend/History/PlaylistDiff.swift:57`

### revert (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:258`, `Backend/SavedData/AppDataRegistry.swift:292`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:6`
- PlaylistMerge: `Backend/History/PlaylistMerge.swift:31`

### reverting (2 types)

- LibraryEditUndo: `Core/History/LibraryEditUndo.swift:11`
- PlaylistMerge: `Backend/History/PlaylistMerge.swift:10`

### revision (3 types)

- HistoryStore: `Backend/History/HistoryStore.swift:34`
- LyricsService.Availability: `Backend/Lyrics/LyricsService.swift:26`
- NamedSnapshot: `Core/History/HistoryModels.swift:107`

### revisions (4 types)

- LibraryIndex: `Core/History/HistoryModels.swift:115`
- LibraryLedger: `Backend/History/LibraryLedger.swift:92`
- LibraryLedger.Forgotten: `Backend/History/LibraryLedger.swift:25`
- LibraryOperation: `Core/History/HistoryModels.swift:95`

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

### session (5 types)

- CreateService: `Backend/Create/CreateService.swift:104`
- CreateService.Keys: `Backend/Create/CreateService.swift:127`
- HistoryStore: `Backend/History/HistoryStore.swift:563`
- SearchHTTP: `Backend/Search/SearchProvider.swift:207`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:20`

### sessions (5 types)

- HistoryStore: `Backend/History/HistoryStore.swift:32`
- PlayHistory: `Backend/History/PlayHistory.swift:65`
- PlaySessions.Key: `Core/History/PlaySessions.swift:24`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:33`
- SessionIndex: `Core/History/ListeningSession.swift:84`

### snapshots (3 types)

- LibraryHeads: `Core/History/HistoryModels.swift:129`
- LibraryIndex: `Core/History/HistoryModels.swift:116`
- LibraryLedger: `Backend/History/LibraryLedger.swift:103`

### speeding (2 types)

- HistoryMapBar: `Views/History/HistoryMapPieces.swift:108`
- PlayHistory: `Backend/History/PlayHistory.swift:79`

### started (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:10`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:74`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- ImportWindow: `Core/Import/ImportWindow.swift:8`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:74`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:156`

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

### summary (4 types)

- LibraryLedger: `Backend/History/LibraryLedger.swift:307`
- LibraryOperation: `Core/History/HistoryModels.swift:97`
- PlayStats: `Core/Stats/PlayStats.swift:114`
- ScreenFacts: `Debug/ScreenFacts.swift:13`

### switched (2 types)

- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:24`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:51`

### undo (3 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:81`
- HistoryStore: `Backend/History/HistoryStore.swift:389`
- UndoLink: `Core/History/HistoryModels.swift:121`

### update (3 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:41`
- SavedFile: `Backend/SavedData/SavedFile.swift:103`
- Shelf: `Backend/Store/Cache.swift:349`

### version (18 types)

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
- RoadPack: `Core/History/RoadPack.swift:11`
- RoadPacks: `Backend/History/RoadPacks.swift:52`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:33`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`
