# Core-History

Folder `Backroom/Core/History`: 24 files, 85 types, 397 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (3), Core-Shared (3), Core-Library (2).

Its types are used from: Backend-History (75), Views-History (51), Backend-Library (4), Backend-State (3), Backend-Settings (2), Core-Stats (2), Views-Settings (2), Views-Social (2), Backend-Modules (1), Backend-Search (1), Core-Library (1), Views-Shared (1), Views-Stats (1).

## Files

- `Core/History/HistoryModels.swift`: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, LibraryOperation.Kind, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink
- `Core/History/HistoryPreview.swift`: HistoryPreview
- `Core/History/HistoryText.swift`: HistoryText
- `Core/History/LibraryEditUndo.swift`: LibraryEditUndo, LibraryEditUndo.Kind
- `Core/History/LibraryEditUndoText.swift`: LibraryEditUndo (extension)
- `Core/History/ListeningSession.swift`: ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionOrigin, SessionOrigin.Kind, SessionPlace, SessionPlay, SessionRepeat, SessionTracker
- `Core/History/MapBubble.swift`: MapBubble, MapBubblePlace, MapBubblePlace.Arrow, MapXY
- `Core/History/MapDays.swift`: MapColorBy, MapDay, MapDays, MapTop
- `Core/History/MapSpan.swift`: MapScrub, MapScrub.Handle, MapSpan
- `Core/History/NetworkLedger.swift`: NetworkHost, NetworkLedger, NetworkVisit
- `Core/History/OperationText.swift`: OperationText
- `Core/History/PlaceLookup.swift`: PlaceLookup
- `Core/History/PlaceNames.swift`: PlaceNames
- `Core/History/PlayArt.swift`: PlayArt, PlayArt.Cover
- `Core/History/PlaySessions.swift`: PlaySession, PlaySessions, PlaySessions.Key, PlaySessions.Listing, PlaySessions.Order, SessionFolds
- `Core/History/PlaylistHistoryChange.swift`: PlaylistHistoryChange
- `Core/History/PlaylistHistoryModel.swift`: PlaylistHistoryModel, PlaylistHistoryModel.Comparison, PlaylistHistoryModel.VersionLine
- `Core/History/RoadLimits.swift`: OverpassFailure, OverpassRoads, RoadLimits, RoadSegment, RoadTile, SpeedLimit
- `Core/History/RoadPack.swift`: RoadManifest, RoadManifest.Source, RoadPack, RoadPackFailure
- `Core/History/SessionArtists.swift`: ListenedPlay, SessionArtists
- `Core/History/SessionPlaceSteps.swift`: SessionPlaceSteps, SessionPlaceSteps.Access, SessionPlaceSteps.Failure, SessionPlaceSteps.Step, SessionPlaceSteps.Wait
- `Core/History/Speeding.swift`: Speeding, SpeedingMark
- `Core/History/TrailColor.swift`: TrailColor, TrailRGB
- `Core/History/TrailFilter.swift`: TrailFilter, TrailFix, TrailGeo, TrailPoint

## Types

### HistoryPreview (enum)

Declared: `Core/History/HistoryPreview.swift:3`

Used by 1 files: `Views/History/HistorySongSection.swift` 2

- `static func shown<Line>(_ lines: [Line], preview: Int, expanded: Bool) -> [Line]` (Core/History/HistoryPreview.swift:4)
- `static func hasMore(_ count: Int, preview: Int) -> Bool` (Core/History/HistoryPreview.swift:8)

### HistorySchema (enum)

Declared: `Core/History/HistoryModels.swift:3`

Used by 2 files: `Backend/History/HistoryStore.swift` 3, `Core/History/ListeningSession.swift` 2

Uses: ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `static let version` (Core/History/HistoryModels.swift:4)

### HistoryText (enum)

Declared: `Core/History/HistoryText.swift:3`

Used by 7 files: `Core/History/PlaySessions.swift` 2, `Core/History/PlaylistHistoryModel.swift` 4, `Views/History/HistorySessionPlays.swift` 2, `Views/History/LibraryChangesView.swift` 5, `Views/History/SessionDetailView.swift` 9, `Views/Social/SocialInbox.swift` 2, `Views/Social/SocialRecapReveal.swift` 1

Uses: ListeningSession, OperationText, SessionHeader

- `static func day(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String` (Core/History/HistoryText.swift:4)
- `static func shortDay(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String` (Core/History/HistoryText.swift:12)
- `static func stamp(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String` (Core/History/HistoryText.swift:20)
- `static func time(_ date: Date) -> String` (Core/History/HistoryText.swift:26)
- `static func minutes(_ seconds: TimeInterval) -> Int` (Core/History/HistoryText.swift:30)
- `static func duration(_ seconds: TimeInterval) -> String` (Core/History/HistoryText.swift:34)
- `static func numbers(_ session: ListeningSession, artists: Int) -> [(value: String, label: String)]` (Core/History/HistoryText.swift:39)
- `static func span(_ start: Date, _ end: Date, now: Date = Date(), calendar: Calendar = .current) -> String` (Core/History/HistoryText.swift:43)
- `static func sessionLine(start: Date, songs: Int, heard: TimeInterval, now: Date = Date(), calendar: Calendar = .current) -> String` (Core/History/HistoryText.swift:48)
- `static func queueLeft(hasCurrent: Bool, upNext: Int) -> (title: String, note: String?)` (Core/History/HistoryText.swift:54)
- `static func continued(_ header: SessionHeader, parent: SessionHeader?) -> String?` (Core/History/HistoryText.swift:58)
- `static func continuations(_ count: Int) -> String` (Core/History/HistoryText.swift:64)
- `static let originalSession` (Core/History/HistoryText.swift:72)

### ItemDelta (struct)

Declared: `Core/History/HistoryModels.swift:12`

Used by 1 files: `Backend/History/LibraryLedger.swift` 1

Uses: HistorySchema, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `var removed: [Int]` (Core/History/HistoryModels.swift:18)
- `var inserted: [Insert]` (Core/History/HistoryModels.swift:19)
- `var size: Int` (Core/History/HistoryModels.swift:21)
- `init(removed: [Int], inserted: [Insert])` (Core/History/HistoryModels.swift:23)
- `init(from old: [String], to new: [String])` (Core/History/HistoryModels.swift:28)
- `func applied(to old: [String]) -> [String]?` (Core/History/HistoryModels.swift:41)

### ItemDelta.Insert (struct)

Declared: `Core/History/HistoryModels.swift:13`

Used by: no other file.

Uses: HistorySchema, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `let at: Int` (Core/History/HistoryModels.swift:14)
- `let id: String` (Core/History/HistoryModels.swift:15)

### LibraryEditUndo (enum)

Declared: `Core/History/LibraryEditUndo.swift:3`; extended: `Core/History/LibraryEditUndoText.swift:3`

Used by 3 files: `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 3, `Views/History/HistoryPieces.swift` 1

Uses: Notice

- `static func reverting<Value: Equatable>(_ edits: [String: Value?], before: (String) -> Value??) -> [String: Value?]` (Core/History/LibraryEditUndo.swift:11)
- `static func kind<Value>(of edits: [String: Value?], reverting revert: [String: Value?]) -> Kind?` (Core/History/LibraryEditUndo.swift:20)
- `static func isCover(_ kind: Kind, songs: Set<String>, album: Set<String>) -> Bool` (Core/History/LibraryEditUndo.swift:26)
- `static func text(_ kind: Kind) -> Notice` (Core/History/LibraryEditUndoText.swift:4)

### LibraryEditUndo.Kind (enum)

Declared: `Core/History/LibraryEditUndo.swift:4`

Used by: not traced (another type has the same name).

Cases: tags, reset, cover, merge

### LibraryHeads (struct)

Declared: `Core/History/HistoryModels.swift:125`

Used by 2 files: `Backend/History/HistoryStore.swift` 2, `Backend/History/LibraryLedger.swift` 5

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `var schema` (Core/History/HistoryModels.swift:126)
- `var heads: [RevisionHeader]` (Core/History/HistoryModels.swift:127)
- `var lastLive: [RevisionHeader]` (Core/History/HistoryModels.swift:128)
- `var snapshots: [NamedSnapshot]` (Core/History/HistoryModels.swift:129)
- `var undone: [UndoLink]` (Core/History/HistoryModels.swift:130)

### LibraryIndex (struct)

Declared: `Core/History/HistoryModels.swift:112`

Used by 2 files: `Backend/History/HistoryStore.swift` 2, `Backend/History/LibraryLedger.swift` 1

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `var schema` (Core/History/HistoryModels.swift:113)
- `var operations: [LibraryOperation]` (Core/History/HistoryModels.swift:114)
- `var revisions: [RevisionHeader]` (Core/History/HistoryModels.swift:115)
- `var snapshots: [NamedSnapshot]` (Core/History/HistoryModels.swift:116)

### LibraryMonth (struct)

Declared: `Core/History/HistoryModels.swift:133`

Used by 2 files: `Backend/History/HistoryStore.swift` 3, `Backend/History/LibraryLedger.swift` 5

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `var operations: [String: LibraryOperation]` (Core/History/HistoryModels.swift:134)
- `var versions: [String: RevisionHeader]` (Core/History/HistoryModels.swift:135)

### LibraryOperation (struct)

Declared: `Core/History/HistoryModels.swift:87`

Used by 8 files: `Backend/History/HistoryStore.swift` 7, `Backend/History/LibraryLedger.swift` 10, `Backend/History/PlaylistDiff.swift` 1, `Backend/Library/PlaylistStore.swift` 2, `Core/History/OperationText.swift` 6, `Core/History/PlaylistHistoryChange.swift` 1, `Core/History/PlaylistHistoryModel.swift` 2, `Views/History/LibraryChangesView.swift` 7

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `let id: UUID` (Core/History/HistoryModels.swift:92)
- `let kind: Kind` (Core/History/HistoryModels.swift:93)
- `let at: Date` (Core/History/HistoryModels.swift:94)
- `let revisions: [UUID]` (Core/History/HistoryModels.swift:95)
- `let playlists: [UUID]` (Core/History/HistoryModels.swift:96)
- `var summary: OperationSummary` (Core/History/HistoryModels.swift:97)
- `var undoes: UUID?` (Core/History/HistoryModels.swift:98)
- `var undoneKind: Kind?` (Core/History/HistoryModels.swift:99)
- `var restoredFrom: UUID?` (Core/History/HistoryModels.swift:100)
- `var schema` (Core/History/HistoryModels.swift:101)

### LibraryOperation.Kind (enum)

Declared: `Core/History/HistoryModels.swift:88`

Used by: not traced (another type has the same name).

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

Cases: baseline, create, delete, rename, add, remove, reorder, edit, move, restore, undo

### ListenedPlay (protocol)

Declared: `Core/History/SessionArtists.swift:3`

Used by 2 files: `Backend/History/HistoryStore.swift` 1, `Core/History/PlaySessions.swift` 2

Uses: SessionArtists, SessionHeader

- `var listenedArtist: String` (Core/History/SessionArtists.swift:4)
- `var playedAt: Date` (Core/History/SessionArtists.swift:5)
- `var heardSeconds: TimeInterval` (Core/History/SessionArtists.swift:6)

### ListeningSession (struct)

Declared: `Core/History/ListeningSession.swift:28`

Used by 4 files: `Backend/History/HistoryStore.swift` 9, `Backend/History/SessionRecorder.swift` 3, `Core/History/HistoryText.swift` 1, `Views/History/SessionDetailView.swift` 5

Uses: HistorySchema, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionOrigin, SessionPlace, SessionPlay, SessionRepeat, SessionTracker

- `let id: UUID` (Core/History/ListeningSession.swift:29)
- `var parent: UUID?` (Core/History/ListeningSession.swift:30)
- `var startedAt: Date` (Core/History/ListeningSession.swift:31)
- `var endedAt: Date` (Core/History/ListeningSession.swift:32)
- `var heard: TimeInterval` (Core/History/ListeningSession.swift:33)
- `var origin: SessionOrigin?` (Core/History/ListeningSession.swift:34)
- `var queue: [String]` (Core/History/ListeningSession.swift:35)
- `var listOrder: [String]` (Core/History/ListeningSession.swift:36)
- `var position` (Core/History/ListeningSession.swift:37)
- `var elapsed: TimeInterval` (Core/History/ListeningSession.swift:38)
- `var shuffled` (Core/History/ListeningSession.swift:39)
- `var repeatMode` (Core/History/ListeningSession.swift:40)
- `var plays: [SessionPlay]` (Core/History/ListeningSession.swift:41)
- `var edits` (Core/History/ListeningSession.swift:42)
- `var startPlace: SessionPlace?` (Core/History/ListeningSession.swift:43)
- `var endPlace: SessionPlace?` (Core/History/ListeningSession.swift:44)
- `var schema` (Core/History/ListeningSession.swift:45)
- `var playedIDs: [String]` (Core/History/ListeningSession.swift:47)
- `var upNext: [String]` (Core/History/ListeningSession.swift:48)
- `var current: String?` (Core/History/ListeningSession.swift:49)

### MapBubble (enum)

Declared: `Core/History/MapBubble.swift:24`

Used by 1 files: `Views/History/HistoryMapPieces.swift` 4

Uses: MapBubblePlace, MapBubblePlace.Arrow, MapXY

- `static let padding` (Core/History/MapBubble.swift:25)
- `static let arrowLength` (Core/History/MapBubble.swift:26)
- `static let smallest` (Core/History/MapBubble.swift:27)
- `static let largest` (Core/History/MapBubble.swift:28)
- `static let share` (Core/History/MapBubble.swift:29)
- `static let fade` (Core/History/MapBubble.swift:30)
- `static let room` (Core/History/MapBubble.swift:31)
- `static func place(_ path: [MapXY]) -> MapBubblePlace?` (Core/History/MapBubble.swift:33)
- `static func declutter(_ places: [MapBubblePlace?]) -> [MapBubblePlace?]` (Core/History/MapBubble.swift:57)

### MapBubblePlace (struct)

Declared: `Core/History/MapBubble.swift:8`

Used by 1 files: `Views/History/HistoryMapPieces.swift` 3

Uses: MapBubble, MapXY

- `let anchor: MapXY` (Core/History/MapBubble.swift:13)
- `let center: MapXY` (Core/History/MapBubble.swift:14)
- `let side: Double` (Core/History/MapBubble.swift:15)
- `let arrow: Arrow` (Core/History/MapBubble.swift:16)
- `let opacity: Double` (Core/History/MapBubble.swift:17)
- `var frame: (minX: Double, minY: Double, maxX: Double, maxY: Double)` (Core/History/MapBubble.swift:19)

### MapBubblePlace.Arrow (enum)

Declared: `Core/History/MapBubble.swift:9`

Used by: no other file.

Uses: MapBubble, MapXY

Cases: down, left

### MapColorBy (enum)

Declared: `Core/History/MapDays.swift:3`

Used by 4 files: `Backend/History/PlayHistory.swift` 1, `Backend/Settings/ModSettings.swift` 2, `Views/History/HistoryMapView.swift` 1, `Views/Settings/BackendSettingsView.swift` 2

Uses: MapDay, MapDays, MapTop, MediaItem, PlayArt, PlayHistoryEntry, TrailPoint

Cases: artist, album

### MapDay (struct)

Declared: `Core/History/MapDays.swift:13`

Used by 3 files: `Backend/History/PlayHistory.swift` 1, `Views/History/HistoryMapPieces.swift` 1, `Views/History/HistoryMapView.swift` 3

Uses: MapColorBy, MapDays, MapTop, MediaItem, PlayArt, PlayHistoryEntry, TrailPoint

- `let id: Date` (Core/History/MapDays.swift:14)
- `let runs: [[TrailPoint]]` (Core/History/MapDays.swift:15)
- `let top: MapTop?` (Core/History/MapDays.swift:16)

### MapDays (enum)

Declared: `Core/History/MapDays.swift:19`

Used by 2 files: `Backend/History/PlayHistory.swift` 1, `Views/History/HistoryMapView.swift` 1

Uses: MapColorBy, MapDay, MapTop, MediaItem, PlayArt, PlayHistoryEntry, TrailPoint

- `static let breakGap: TimeInterval` (Core/History/MapDays.swift:20)
- `static func runs(_ points: [TrailPoint]) -> [[TrailPoint]]` (Core/History/MapDays.swift:22)
- `static func days(_ points: [TrailPoint], plays: [PlayHistoryEntry], in window: DateInterval, by colorBy: MapColorBy, calendar: Calendar) -> [MapDay]` (Core/History/MapDays.swift:34)
- `static func top(_ plays: [PlayHistoryEntry], by colorBy: MapColorBy) -> MapTop?` (Core/History/MapDays.swift:47)
- `static func marks(_ points: [TrailPoint], in window: DateInterval) -> [ClosedRange<Double>]` (Core/History/MapDays.swift:70)

### MapScrub (struct)

Declared: `Core/History/MapSpan.swift:27`

Used by 2 files: `Views/History/HistoryMapPieces.swift` 2, `Views/History/HistoryMapView.swift` 2

Uses: MapSpan

- `static let shortest: TimeInterval` (Core/History/MapSpan.swift:32)
- `private(set) var start` (Core/History/MapSpan.swift:34)
- `var isFull: Bool` (Core/History/MapSpan.swift:36)
- `mutating func drag(_ handle: Handle, to fraction: Double)` (Core/History/MapSpan.swift:38)
- `func cut(_ range: DateInterval) -> DateInterval` (Core/History/MapSpan.swift:42)

### MapScrub.Handle (enum)

Declared: `Core/History/MapSpan.swift:28`

Used by: no other file.

Uses: MapSpan

Cases: start

### MapSpan (enum)

Declared: `Core/History/MapSpan.swift:3`

Used by 2 files: `Views/History/HistoryMapPieces.swift` 3, `Views/History/HistoryMapView.swift` 3

Uses: MapScrub, MapScrub.Handle

Cases: month, year, all

- `static let standard` (Core/History/MapSpan.swift:6)
- `var title: String` (Core/History/MapSpan.swift:8)
- `func interval(now: Date, earliest: Date?, calendar: Calendar) -> DateInterval` (Core/History/MapSpan.swift:16)

### MapTop (struct)

Declared: `Core/History/MapDays.swift:7`

Used by 2 files: `Views/History/HistoryMapPieces.swift` 2, `Views/History/HistoryMapView.swift` 1

Uses: MapColorBy, MapDay, MapDays, MediaItem, PlayArt, PlayHistoryEntry, TrailPoint

- `let name: String` (Core/History/MapDays.swift:8)
- `let item: MediaItem` (Core/History/MapDays.swift:9)
- `let seconds: TimeInterval` (Core/History/MapDays.swift:10)

### MapXY (struct)

Declared: `Core/History/MapBubble.swift:3`

Used by 1 files: `Views/History/HistoryMapPieces.swift` 2

Uses: MapBubble, MapBubblePlace, MapBubblePlace.Arrow

- `var x: Double` (Core/History/MapBubble.swift:4)
- `var y: Double` (Core/History/MapBubble.swift:5)

### NamedSnapshot (struct)

Declared: `Core/History/HistoryModels.swift:104`

Used by 3 files: `Backend/History/HistoryStore.swift` 1, `Backend/History/LibraryLedger.swift` 3, `Views/History/PlaylistHistoryView.swift` 3

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `let id: UUID` (Core/History/HistoryModels.swift:105)
- `let playlistID: UUID` (Core/History/HistoryModels.swift:106)
- `let revision: UUID` (Core/History/HistoryModels.swift:107)
- `var name: String` (Core/History/HistoryModels.swift:108)
- `let at: Date` (Core/History/HistoryModels.swift:109)

### NetworkHost (struct)

Declared: `Core/History/NetworkLedger.swift:12`

Used by: no other file.

Uses: NetworkLedger, NetworkVisit

- `let host: String` (Core/History/NetworkLedger.swift:13)
- `let purpose: String` (Core/History/NetworkLedger.swift:14)
- `let requests: Int` (Core/History/NetworkLedger.swift:15)
- `let bytes: Int` (Core/History/NetworkLedger.swift:16)

### NetworkLedger (enum)

Declared: `Core/History/NetworkLedger.swift:19`

Used by 6 files: `Backend/History/PlaceLookupStore.swift` 1, `Backend/History/RoadPacks.swift` 2, `Backend/Modules/ModuleEngine.swift` 2, `Views/History/HistoryMapPieces.swift` 4, `Views/History/HistoryMapView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: NetworkHost, NetworkVisit

- `static let kept` (Core/History/NetworkLedger.swift:20)
- `static let placeNames` (Core/History/NetworkLedger.swift:21)
- `static func site(_ host: String) -> String` (Core/History/NetworkLedger.swift:23)
- `static func module(_ name: String) -> String` (Core/History/NetworkLedger.swift:30)
- `static func refused(_ name: String) -> String` (Core/History/NetworkLedger.swift:34)
- `static func adding(_ visit: NetworkVisit, to visits: [NetworkVisit], calendar: Calendar = .current) -> [NetworkVisit]` (Core/History/NetworkLedger.swift:38)
- `static func title(_ visit: NetworkVisit) -> String` (Core/History/NetworkLedger.swift:52)
- `static func line(_ visit: NetworkVisit) -> String` (Core/History/NetworkLedger.swift:58)
- `static func month(_ visits: [NetworkVisit], now: Date, calendar: Calendar) -> [NetworkHost]` (Core/History/NetworkLedger.swift:64)
- `static func total(_ visits: [NetworkVisit], now: Date, calendar: Calendar) -> Int` (Core/History/NetworkLedger.swift:75)
- `static func size(_ bytes: Int) -> String` (Core/History/NetworkLedger.swift:79)

### NetworkVisit (struct)

Declared: `Core/History/NetworkLedger.swift:3`

Used by 1 files: `Backend/History/RoadPacks.swift` 3

Uses: NetworkHost, NetworkLedger

- `let host: String` (Core/History/NetworkLedger.swift:4)
- `let purpose: String` (Core/History/NetworkLedger.swift:5)
- `let requests: Int` (Core/History/NetworkLedger.swift:6)
- `let bytes: Int` (Core/History/NetworkLedger.swift:7)
- `let at: Date` (Core/History/NetworkLedger.swift:8)
- `var title: String?` (Core/History/NetworkLedger.swift:9)

### OperationSummary (struct)

Declared: `Core/History/HistoryModels.swift:77`

Used by 3 files: `Backend/History/LibraryLedger.swift` 2, `Core/History/OperationText.swift` 3, `Views/History/LibraryChangesView.swift` 1

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `var playlist: String` (Core/History/HistoryModels.swift:78)
- `var otherPlaylist: String?` (Core/History/HistoryModels.swift:79)
- `var oldName: String?` (Core/History/HistoryModels.swift:80)
- `var added` (Core/History/HistoryModels.swift:81)
- `var removed` (Core/History/HistoryModels.swift:82)
- `var moved` (Core/History/HistoryModels.swift:83)
- `var label: String?` (Core/History/HistoryModels.swift:84)

### OperationText (enum)

Declared: `Core/History/OperationText.swift:3`

Used by 8 files: `Backend/History/HistoryStore.swift` 1, `Backend/History/PlaylistDiff.swift` 2, `Backend/History/SessionRecorder.swift` 1, `Core/History/HistoryText.swift` 1, `Core/History/PlaylistHistoryModel.swift` 3, `Views/History/HistorySongSection.swift` 1, `Views/History/LibraryChangesView.swift` 6, `Views/History/PlaylistHistoryView.swift` 3

Uses: LibraryOperation, Notice, OperationSummary

- `static func songs(_ count: Int) -> String` (Core/History/OperationText.swift:4)
- `static func songCount(_ count: Int) -> Notice` (Core/History/OperationText.swift:8)
- `static func describe(_ operation: LibraryOperation) -> String` (Core/History/OperationText.swift:12)
- `static func describe(_ kind: LibraryOperation.Kind, _ summary: OperationSummary, undoneKind: LibraryOperation.Kind? = nil) -> String` (Core/History/OperationText.swift:16)
- `static func action(_ operation: LibraryOperation) -> String` (Core/History/OperationText.swift:46)
- `static func undoneNote(_ kind: LibraryOperation.Kind) -> String` (Core/History/OperationText.swift:71)
- `static func counts(_ summary: OperationSummary) -> String?` (Core/History/OperationText.swift:84)
- `static func detail(_ summary: OperationSummary) -> [String]` (Core/History/OperationText.swift:91)

### OverpassFailure (struct)

Declared: `Core/History/RoadLimits.swift:31`

Used by 1 files: `Backend/History/RoadPacks.swift` 2

Uses: LoadingRing.Point, OverpassRoads, RoadLimits, RoadSegment, RoadTile, SpeedLimit, TrailGeo, TrailPoint

- `let said: String` (Core/History/RoadLimits.swift:32)
- `var errorDescription: String?` (Core/History/RoadLimits.swift:34)

### OverpassRoads (enum)

Declared: `Core/History/RoadLimits.swift:37`

Used by 1 files: `Backend/History/RoadPacks.swift` 3

Uses: LoadingRing.Point, OverpassFailure, RoadLimits, RoadSegment, RoadTile, SpeedLimit, TrailGeo, TrailPoint

- `static let notMapData` (Core/History/RoadLimits.swift:38)
- `static func problem(_ data: Data) -> String?` (Core/History/RoadLimits.swift:47)
- `static func parse(_ data: Data) throws -> [RoadSegment]` (Core/History/RoadLimits.swift:75)

### PlaceLookup (enum)

Declared: `Core/History/PlaceLookup.swift:3`

Used by 3 files: `Backend/History/PlaceLookupStore.swift` 1, `Backend/History/SessionPlaceFinder.swift` 1, `Backend/Settings/ModSettings.swift` 1

- `static let askOnStatsOpen` (Core/History/PlaceLookup.swift:4)
- `static func asks(statsOpens: Int, answered: Bool) -> Bool` (Core/History/PlaceLookup.swift:6)
- `static func name(geocoded: String?, bundled: String?, allowed: Bool) -> String?` (Core/History/PlaceLookup.swift:10)
- `static func key(latitude: Double, longitude: Double) -> String` (Core/History/PlaceLookup.swift:15)

### PlaceNames (enum)

Declared: `Core/History/PlaceNames.swift:3`

Used by 2 files: `Backend/History/RoadPacks.swift` 1, `Backend/History/SessionPlaceFinder.swift` 1

- `static let farthest: Double` (Core/History/PlaceNames.swift:4)
- `static let metersPerDegree: Double` (Core/History/PlaceNames.swift:5)
- `static func nearest(latitude: Double, longitude: Double) -> String?` (Core/History/PlaceNames.swift:7)
- `static func nearest(latitude: Double, longitude: Double, in table: String) -> String?` (Core/History/PlaceNames.swift:13)

### PlayArt (enum)

Declared: `Core/History/PlayArt.swift:3`

Used by 8 files: `Backend/History/StatsDaily.swift` 3, `Backend/Library/PlayHistoryStore.swift` 2, `Backend/Search/AlbumFactsStore.swift` 1, `Core/History/MapDays.swift` 1, `Core/Stats/WeeklyRecapData.swift` 3, `Views/History/HistoryPieces.swift` 1, `Views/History/HistorySessionPlays.swift` 2, `Views/Stats/RadioView.swift` 1

Uses: MediaItem

- `static func ownsArt(_ item: MediaItem) -> Bool` (Core/History/PlayArt.swift:4)
- `static func motionAlbum(_ item: MediaItem?) -> String?` (Core/History/PlayArt.swift:8)
- `static func apart(_ item: MediaItem) -> String` (Core/History/PlayArt.swift:13)

### PlayArt.Cover (struct)

Declared: `Core/History/PlayArt.swift:18`

Used by 3 files: `Backend/History/StatsDaily.swift` 2, `Backend/Library/PlayHistoryStore.swift` 1, `Core/Stats/WeeklyRecapData.swift` 1

Uses: MediaItem

- `private(set) var item: MediaItem?` (Core/History/PlayArt.swift:19)
- `init()` (Core/History/PlayArt.swift:22)
- `var url: URL?` (Core/History/PlayArt.swift:24)
- `mutating func add(_ candidate: MediaItem)` (Core/History/PlayArt.swift:26)

### PlaySession (struct)

Declared: `Core/History/PlaySessions.swift:3`

Used by 1 files: `Views/History/HistorySessionPlays.swift` 2

Uses: HistoryText, ListenedPlay, PlaySessions, PlaySessions.Listing, SessionArtists, SessionCalendar, SessionFolds, SessionHeader, SessionTracker

- `let id: String` (Core/History/PlaySessions.swift:4)
- `let header: SessionHeader?` (Core/History/PlaySessions.swift:5)
- `var plays: [Play]` (Core/History/PlaySessions.swift:6)
- `var start: Date` (Core/History/PlaySessions.swift:7)
- `var end: Date` (Core/History/PlaySessions.swift:8)
- `var heard: TimeInterval` (Core/History/PlaySessions.swift:10)

### PlaySessions (enum)

Declared: `Core/History/PlaySessions.swift:13`

Used by 3 files: `Backend/History/PlayHistory.swift` 3, `Views/History/HistorySessionPlays.swift` 6, `Views/History/SessionsHeader.swift` 3

Uses: HistoryText, ListenedPlay, PlaySession, SessionArtists, SessionCalendar, SessionFolds, SessionHeader, SessionTracker

- `static func listing<Play>(_ plays: [Play], headers: [SessionHeader], key: Key, calendar: Calendar = .current) -> Listing<Play>` (Core/History/PlaySessions.swift:41)
- `static func group<Play>(_ plays: [Play], headers: [SessionHeader], gap: TimeInterval = SessionTracker.idleGap) -> [PlaySession<Play>]` (Core/History/PlaySessions.swift:63)
- `static func filter<Play>(_ sessions: [PlaySession<Play>], artist: String?) -> [PlaySession<Play>]` (Core/History/PlaySessions.swift:91)
- `static func order<Play>(_ sessions: [PlaySession<Play>], by order: Order) -> [PlaySession<Play>]` (Core/History/PlaySessions.swift:100)
- `static func cover<Play>(_ plays: [Play], album: (Play) -> String?) -> Play?` (Core/History/PlaySessions.swift:108)
- `static func jump<Play>(_ sessions: [PlaySession<Play>], to range: DateInterval) -> String?` (Core/History/PlaySessions.swift:120)
- `static func dayHeads<Play>(_ sessions: [PlaySession<Play>], order: Order, calendar: Calendar = .current) -> [String: Date]` (Core/History/PlaySessions.swift:128)

### PlaySessions.Key (struct)

Declared: `Core/History/PlaySessions.swift:22`

Used by: not traced (another type has the same name).

Uses: HistoryText, ListenedPlay, PlaySession, PlaySessions.Listing, SessionArtists, SessionCalendar, SessionFolds, SessionHeader, SessionTracker

- `let plays: Int` (Core/History/PlaySessions.swift:23)
- `let sessions: Int` (Core/History/PlaySessions.swift:24)
- `let current: SessionHeader?` (Core/History/PlaySessions.swift:25)
- `let order: Order` (Core/History/PlaySessions.swift:26)
- `let artist: String?` (Core/History/PlaySessions.swift:27)
- `var places` (Core/History/PlaySessions.swift:28)

### PlaySessions.Listing (struct)

Declared: `Core/History/PlaySessions.swift:31`

Used by 2 files: `Backend/History/PlayHistory.swift` 1, `Views/History/HistorySessionPlays.swift` 1

Uses: HistoryText, ListenedPlay, PlaySession, SessionArtists, SessionCalendar, SessionFolds, SessionHeader, SessionTracker

- `let key: Key` (Core/History/PlaySessions.swift:32)
- `let sessions: [PlaySession<Play>]` (Core/History/PlaySessions.swift:33)
- `let titles: [String: String]` (Core/History/PlaySessions.swift:34)
- `let places: [String: String]` (Core/History/PlaySessions.swift:35)
- `let continued: [String: String]` (Core/History/PlaySessions.swift:36)
- `let heads: [String: Date]` (Core/History/PlaySessions.swift:37)
- `let currentID: String?` (Core/History/PlaySessions.swift:38)

### PlaySessions.Order (enum)

Declared: `Core/History/PlaySessions.swift:14`

Used by: not traced (another type has the same name).

Uses: HistoryText, ListenedPlay, PlaySession, PlaySessions.Listing, SessionArtists, SessionCalendar, SessionFolds, SessionHeader, SessionTracker

Cases: newest, oldest, listening

- `var id: String` (Core/History/PlaySessions.swift:19)

### PlayerSnapshot (struct)

Declared: `Core/History/ListeningSession.swift:87`

Used by 1 files: `Backend/History/SessionRecorder.swift` 3

Uses: HistorySchema, ListeningSession, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionOrigin, SessionPlace, SessionPlay, SessionRepeat, SessionTracker

- `var queue: [String]` (Core/History/ListeningSession.swift:88)
- `var listOrder: [String]` (Core/History/ListeningSession.swift:89)
- `var position: Int` (Core/History/ListeningSession.swift:90)
- `var elapsed: TimeInterval` (Core/History/ListeningSession.swift:91)
- `var shuffled: Bool` (Core/History/ListeningSession.swift:92)
- `var repeatMode: SessionRepeat` (Core/History/ListeningSession.swift:93)
- `var isPlaying: Bool` (Core/History/ListeningSession.swift:94)
- `var origin: SessionOrigin?` (Core/History/ListeningSession.swift:95)
- `var current: String?` (Core/History/ListeningSession.swift:97)

### PlaylistChangeInput (struct)

Declared: `Core/History/HistoryModels.swift:138`

Used by 2 files: `Backend/History/HistoryStore.swift` 1, `Backend/History/LibraryLedger.swift` 5

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `let playlistID: UUID` (Core/History/HistoryModels.swift:139)
- `let before: PlaylistState?` (Core/History/HistoryModels.swift:140)
- `let after: PlaylistState?` (Core/History/HistoryModels.swift:141)

### PlaylistHistoryChange (struct)

Declared: `Core/History/PlaylistHistoryChange.swift:3`

Used by 1 files: `Backend/State/LibraryState.swift` 3

Uses: LibraryOperation, PlaylistState

- `var targets: [(UUID, PlaylistState?)]` (Core/History/PlaylistHistoryChange.swift:4)
- `var kind: LibraryOperation.Kind` (Core/History/PlaylistHistoryChange.swift:5)
- `var undoes: UUID?` (Core/History/PlaylistHistoryChange.swift:6)
- `var restoredFrom: UUID?` (Core/History/PlaylistHistoryChange.swift:7)
- `var label: String?` (Core/History/PlaylistHistoryChange.swift:8)

### PlaylistHistoryModel (enum)

Declared: `Core/History/PlaylistHistoryModel.swift:3`

Used by 1 files: `Views/History/PlaylistHistoryView.swift` 14

Uses: HistoryText, LibraryOperation, MediaItem, OperationText, RevisionHeader

- `static let undoNote` (Core/History/PlaylistHistoryModel.swift:19)
- `static let notInPlaylist` (Core/History/PlaylistHistoryModel.swift:20)
- `static func name(revisions: [RevisionHeader], lastLive: RevisionHeader?) -> String` (Core/History/PlaylistHistoryModel.swift:22)
- `static func isDeleted(_ revisions: [RevisionHeader]) -> Bool` (Core/History/PlaylistHistoryModel.swift:26)
- `static func showsLoadingRow(versionsLoaded: Bool, revisions: [RevisionHeader]) -> Bool` (Core/History/PlaylistHistoryModel.swift:30)
- `static func snapshotLine(at: Date, songs: Int?) -> String` (Core/History/PlaylistHistoryModel.swift:34)
- `static func deletedLine(at: Date) -> String` (Core/History/PlaylistHistoryModel.swift:39)
- `static func version(_ revision: RevisionHeader, operation: LibraryOperation?, parentCount: Int?, isCurrent: Bool) -> VersionLine` (Core/History/PlaylistHistoryModel.swift:43)
- `static func comparison(isCurrent: Bool, playlistExists: Bool, isSame: Bool?) -> Comparison` (Core/History/PlaylistHistoryModel.swift:53)
- `static func restoreEffect(_ effect: String?) -> String` (Core/History/PlaylistHistoryModel.swift:60)
- `static func versionDetail(_ id: String, comingBack: Set<String>, isCurrent: Bool) -> String?` (Core/History/PlaylistHistoryModel.swift:64)
- `static func addsBack(_ id: String, comingBack: Set<String>, isCurrent: Bool, playlistExists: Bool) -> Bool` (Core/History/PlaylistHistoryModel.swift:68)
- `static func unavailable(_ ids: [String], available: Set<String>) -> Int` (Core/History/PlaylistHistoryModel.swift:72)
- `static func renamedFrom(previous: String, now: String) -> String?` (Core/History/PlaylistHistoryModel.swift:76)
- `static func playQueue(_ ids: [String], items: [String: MediaItem], available: Set<String>) -> [MediaItem]` (Core/History/PlaylistHistoryModel.swift:80)

### PlaylistHistoryModel.Comparison (enum)

Declared: `Core/History/PlaylistHistoryModel.swift:11`

Used by: no other file.

Uses: HistoryText, LibraryOperation, MediaItem, OperationText, PlaylistHistoryModel.VersionLine, RevisionHeader

Cases: current, deleted, pending, same, differs

### PlaylistHistoryModel.VersionLine (struct)

Declared: `Core/History/PlaylistHistoryModel.swift:4`

Used by: no other file.

Uses: HistoryText, LibraryOperation, MediaItem, OperationText, PlaylistHistoryModel.Comparison, RevisionHeader

- `let title: String` (Core/History/PlaylistHistoryModel.swift:5)
- `let line: String` (Core/History/PlaylistHistoryModel.swift:6)
- `let delta: Int` (Core/History/PlaylistHistoryModel.swift:7)
- `let kind: LibraryOperation.Kind?` (Core/History/PlaylistHistoryModel.swift:8)

### PlaylistState (struct)

Declared: `Core/History/HistoryModels.swift:7`

Used by 9 files: `Backend/History/HistoryStore.swift` 5, `Backend/History/LibraryLedger.swift` 3, `Backend/History/PlaylistDiff.swift` 4, `Backend/History/PlaylistMerge.swift` 9, `Backend/Library/PlaylistStore.swift` 1, `Core/History/PlaylistHistoryChange.swift` 1, `Core/Library/PlaylistBook.swift` 2, `Views/History/LibraryChangesView.swift` 1, `Views/History/PlaylistHistoryView.swift` 8

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, RevisionHeader, RevisionItems, UndoLink

- `var name: String` (Core/History/HistoryModels.swift:8)
- `var items: [String]` (Core/History/HistoryModels.swift:9)

### RevisionHeader (struct)

Declared: `Core/History/HistoryModels.swift:60`

Used by 5 files: `Backend/History/HistoryStore.swift` 4, `Backend/History/LibraryLedger.swift` 32, `Core/History/PlaylistHistoryModel.swift` 5, `Views/History/LibraryChangesView.swift` 1, `Views/History/PlaylistHistoryView.swift` 3

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionItems, UndoLink

- `let id: UUID` (Core/History/HistoryModels.swift:61)
- `let playlistID: UUID` (Core/History/HistoryModels.swift:62)
- `let parent: UUID?` (Core/History/HistoryModels.swift:63)
- `let operation: UUID` (Core/History/HistoryModels.swift:64)
- `let at: Date` (Core/History/HistoryModels.swift:65)
- `let chunk: String` (Core/History/HistoryModels.swift:66)
- `let count: Int` (Core/History/HistoryModels.swift:67)
- `let name: String?` (Core/History/HistoryModels.swift:68)
- `let depth: Int` (Core/History/HistoryModels.swift:69)
- `let contentHash: String` (Core/History/HistoryModels.swift:70)
- `let sequenceHash: String` (Core/History/HistoryModels.swift:71)
- `var parentChunk: String?` (Core/History/HistoryModels.swift:72)
- `var isDeleted: Bool` (Core/History/HistoryModels.swift:74)

### RevisionItems (struct)

Declared: `Core/History/HistoryModels.swift:55`

Used by 2 files: `Backend/History/HistoryStore.swift` 3, `Backend/History/LibraryLedger.swift` 6

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, UndoLink

- `var full: [String]?` (Core/History/HistoryModels.swift:56)
- `var delta: ItemDelta?` (Core/History/HistoryModels.swift:57)

### RoadLimits (struct)

Declared: `Core/History/RoadLimits.swift:87`

Used by 2 files: `Backend/History/PlayHistory.swift` 1, `Backend/History/RoadPacks.swift` 2

Uses: LoadingRing.Point, OverpassFailure, OverpassRoads, RoadSegment, RoadTile, SpeedLimit, TrailGeo, TrailPoint

- `static let near` (Core/History/RoadLimits.swift:88)
- `init(_ segments: [RoadSegment])` (Core/History/RoadLimits.swift:98)
- `func limit(latitude: Double, longitude: Double) -> Double?` (Core/History/RoadLimits.swift:117)

### RoadManifest (struct)

Declared: `Core/History/RoadPack.swift:48`

Used by 1 files: `Backend/History/RoadPacks.swift` 4

Uses: RoadPack, RoadPackFailure, RoadSegment, RoadTile

- `let built: String` (Core/History/RoadPack.swift:55)
- `let tiles: [String: String]` (Core/History/RoadPack.swift:56)
- `static func parse(_ data: Data) throws -> RoadManifest` (Core/History/RoadPack.swift:64)
- `func source(for tile: RoadTile) -> Source` (Core/History/RoadPack.swift:70)
- `func stale(_ tiles: [RoadTile], have: [String: String]) -> [RoadTile]` (Core/History/RoadPack.swift:75)

### RoadManifest.Source (enum)

Declared: `Core/History/RoadPack.swift:49`

Used by: not traced (another type has the same name).

Uses: RoadPack, RoadPackFailure, RoadSegment, RoadTile

Cases: pack, empty, overpass

### RoadPack (enum)

Declared: `Core/History/RoadPack.swift:9`

Used by 1 files: `Backend/History/RoadPacks.swift` 7

Uses: RoadManifest, RoadPackFailure, RoadSegment, RoadTile

- `static let host` (Core/History/RoadPack.swift:10)
- `static let version` (Core/History/RoadPack.swift:11)
- `static let scale` (Core/History/RoadPack.swift:12)
- `static var manifestPath: String` (Core/History/RoadPack.swift:14)
- `static func path(_ tile: RoadTile) -> String` (Core/History/RoadPack.swift:16)
- `static func parse(_ data: Data) throws -> [RoadSegment]` (Core/History/RoadPack.swift:28)

### RoadPackFailure (struct)

Declared: `Core/History/RoadPack.swift:3`

Used by 1 files: `Backend/History/RoadPacks.swift` 4

Uses: RoadManifest, RoadPack, RoadSegment, RoadTile

- `let said: String` (Core/History/RoadPack.swift:4)
- `var errorDescription: String?` (Core/History/RoadPack.swift:6)

### RoadSegment (struct)

Declared: `Core/History/RoadLimits.swift:23`

Used by 2 files: `Backend/History/RoadPacks.swift` 7, `Core/History/RoadPack.swift` 3

Uses: LoadingRing.Point, OverpassFailure, OverpassRoads, RoadLimits, RoadTile, SpeedLimit, TrailGeo, TrailPoint

- `let fromLatitude: Double` (Core/History/RoadLimits.swift:24)
- `let fromLongitude: Double` (Core/History/RoadLimits.swift:25)
- `let toLatitude: Double` (Core/History/RoadLimits.swift:26)
- `let toLongitude: Double` (Core/History/RoadLimits.swift:27)
- `let limit: Double` (Core/History/RoadLimits.swift:28)

### RoadTile (struct)

Declared: `Core/History/RoadLimits.swift:151`

Used by 3 files: `Backend/History/RoadPacks.swift` 10, `Core/History/RoadPack.swift` 4, `Views/History/HistoryMapView.swift` 3

Uses: LoadingRing.Point, OverpassFailure, OverpassRoads, RoadLimits, RoadSegment, SpeedLimit, TrailGeo, TrailPoint

- `static let side` (Core/History/RoadLimits.swift:152)
- `static let mostAtOnce` (Core/History/RoadLimits.swift:153)
- `static let mostAsked` (Core/History/RoadLimits.swift:154)
- `let south: Double` (Core/History/RoadLimits.swift:156)
- `let west: Double` (Core/History/RoadLimits.swift:157)
- `init(south: Double, west: Double)` (Core/History/RoadLimits.swift:159)
- `init(latitude: Double, longitude: Double)` (Core/History/RoadLimits.swift:164)
- `var name: String` (Core/History/RoadLimits.swift:169)
- `var query: String` (Core/History/RoadLimits.swift:171)
- `static func covering(_ points: [TrailPoint]) -> [RoadTile]` (Core/History/RoadLimits.swift:176)
- `static func covering(south: Double, west: Double, north: Double, east: Double) -> [RoadTile]` (Core/History/RoadLimits.swift:186)

### SessionArtists (enum)

Declared: `Core/History/SessionArtists.swift:9`

Used by 2 files: `Backend/History/PlayHistory.swift` 2, `Core/History/PlaySessions.swift` 1

Uses: ListenedPlay, SessionHeader

- `static let lateRecord: TimeInterval` (Core/History/SessionArtists.swift:10)
- `static func window(_ header: SessionHeader) -> ClosedRange<Date>` (Core/History/SessionArtists.swift:12)
- `static func artists<Play: ListenedPlay>(in header: SessionHeader, entries: [Play]) -> [(name: String, seconds: TimeInterval)]` (Core/History/SessionArtists.swift:16)
- `static func names<Play: ListenedPlay>(_ entries: [Play]) -> [String]` (Core/History/SessionArtists.swift:32)

### SessionCalendar (enum)

Declared: `Core/History/ListeningSession.swift:214`

Used by 4 files: `Backend/History/HistoryStore.swift` 1, `Backend/History/LibraryLedger.swift` 1, `Core/History/PlaySessions.swift` 1, `Views/History/SessionDetailView.swift` 3

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionHeader, SessionIndex, SessionOrigin, SessionPlace, SessionPlay, SessionRepeat, SessionTracker

- `static func period(of date: Date, calendar: Calendar = .current) -> Period` (Core/History/ListeningSession.swift:222)
- `static func place(_ header: SessionHeader) -> String?` (Core/History/ListeningSession.swift:231)
- `static func title(_ header: SessionHeader, places: Bool = false, calendar: Calendar = .current) -> String` (Core/History/ListeningSession.swift:242)
- `static func day(of header: SessionHeader, calendar: Calendar = .current) -> Date` (Core/History/ListeningSession.swift:248)
- `static func byDay(_ headers: [SessionHeader], calendar: Calendar = .current) -> [(day: Date, sessions: [SessionHeader])]` (Core/History/ListeningSession.swift:252)
- `static func activeDays(_ headers: [SessionHeader], calendar: Calendar = .current) -> Set<Date>` (Core/History/ListeningSession.swift:266)
- `static func within(_ headers: [SessionHeader], from start: Date, to end: Date) -> [SessionHeader]` (Core/History/ListeningSession.swift:270)
- `static func continuations(of id: UUID, in headers: [SessionHeader]) -> [SessionHeader]` (Core/History/ListeningSession.swift:274)
- `static func ancestry(of header: SessionHeader, in headers: [SessionHeader]) -> [SessionHeader]` (Core/History/ListeningSession.swift:278)
- `static func chunk(for date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> String` (Core/History/ListeningSession.swift:290)

### SessionCalendar.Period (enum)

Declared: `Core/History/ListeningSession.swift:215`

Used by: no other file.

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionHeader, SessionIndex, SessionOrigin, SessionPlace, SessionPlay, SessionRepeat, SessionTracker

Cases: morning, afternoon, evening, lateNight

### SessionFolds (struct)

Declared: `Core/History/PlaySessions.swift:161`

Used by 1 files: `Views/History/HistorySessionPlays.swift` 1

Uses: HistoryText, ListenedPlay, PlaySession, PlaySessions, PlaySessions.Listing, SessionArtists, SessionCalendar, SessionHeader, SessionTracker

- `static func startsOpen(_ end: Date, now: Date, calendar: Calendar = .current) -> Bool` (Core/History/PlaySessions.swift:164)
- `func isOpen(_ id: String, end: Date, now: Date, calendar: Calendar = .current) -> Bool` (Core/History/PlaySessions.swift:168)
- `mutating func toggle(_ id: String)` (Core/History/PlaySessions.swift:172)

### SessionHeader (struct)

Declared: `Core/History/ListeningSession.swift:52`

Used by 7 files: `Backend/History/HistoryStore.swift` 2, `Backend/History/PlayHistory.swift` 1, `Core/History/HistoryText.swift` 2, `Core/History/PlaySessions.swift` 9, `Core/History/SessionArtists.swift` 2, `Views/History/HistorySessionPlays.swift` 2, `Views/History/SessionDetailView.swift` 6

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionIndex, SessionOrigin, SessionPlace, SessionPlay, SessionRepeat, SessionTracker

- `let id: UUID` (Core/History/ListeningSession.swift:53)
- `var parent: UUID?` (Core/History/ListeningSession.swift:54)
- `var startedAt: Date` (Core/History/ListeningSession.swift:55)
- `var endedAt: Date` (Core/History/ListeningSession.swift:56)
- `var heard: TimeInterval` (Core/History/ListeningSession.swift:57)
- `var origin: SessionOrigin?` (Core/History/ListeningSession.swift:58)
- `var songs: Int` (Core/History/ListeningSession.swift:59)
- `var played: Int` (Core/History/ListeningSession.swift:60)
- `var artworkID: String?` (Core/History/ListeningSession.swift:61)
- `var startPlace: SessionPlace?` (Core/History/ListeningSession.swift:62)
- `var endPlace: SessionPlace?` (Core/History/ListeningSession.swift:63)
- `var chunk: String` (Core/History/ListeningSession.swift:64)
- `init(_ session: ListeningSession, chunk: String)` (Core/History/ListeningSession.swift:66)

### SessionIndex (struct)

Declared: `Core/History/ListeningSession.swift:82`

Used by 1 files: `Backend/History/HistoryStore.swift` 5

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionOrigin, SessionPlace, SessionPlay, SessionRepeat, SessionTracker

- `var schema` (Core/History/ListeningSession.swift:83)
- `var sessions: [SessionHeader]` (Core/History/ListeningSession.swift:84)

### SessionOrigin (struct)

Declared: `Core/History/ListeningSession.swift:3`

Used by 2 files: `Backend/History/SessionRecorder.swift` 5, `Views/History/SessionDetailView.swift` 1

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionPlace, SessionPlay, SessionRepeat, SessionTracker

- `let kind: Kind` (Core/History/ListeningSession.swift:6)
- `let id: String?` (Core/History/ListeningSession.swift:7)
- `let name: String` (Core/History/ListeningSession.swift:8)

### SessionOrigin.Kind (enum)

Declared: `Core/History/ListeningSession.swift:4`

Used by: not traced (another type has the same name).

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionPlace, SessionPlay, SessionRepeat, SessionTracker

Cases: playlist, album, songs

### SessionPlace (struct)

Declared: `Core/History/ListeningSession.swift:21`

Used by 2 files: `Backend/History/SessionPlaceFinder.swift` 1, `Backend/History/SessionRecorder.swift` 1

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionOrigin, SessionPlay, SessionRepeat, SessionTracker

- `static let fresh: TimeInterval` (Core/History/ListeningSession.swift:22)
- `let name: String` (Core/History/ListeningSession.swift:24)
- `let at: Date` (Core/History/ListeningSession.swift:25)

### SessionPlaceSteps (struct)

Declared: `Core/History/SessionPlaceSteps.swift:3`

Used by 1 files: `Backend/History/SessionPlaceFinder.swift` 3

- `static let endRefresh: TimeInterval` (Core/History/SessionPlaceSteps.swift:38)
- `static let fixWindow: TimeInterval` (Core/History/SessionPlaceSteps.swift:39)
- `static let retries` (Core/History/SessionPlaceSteps.swift:40)
- `var waiting: [Wait]` (Core/History/SessionPlaceSteps.swift:49)
- `mutating func switched(on: Bool, access: Access) -> [Step]` (Core/History/SessionPlaceSteps.swift:51)
- `mutating func find(end: Bool, for id: UUID, at now: Date, access: Access, on: Bool, open: Bool) -> [Step]` (Core/History/SessionPlaceSteps.swift:65)
- `mutating func answered(_ access: Access, on: Bool, open: Bool) -> [Step]` (Core/History/SessionPlaceSteps.swift:75)
- `mutating func located(at fix: Date, on: Bool) -> [Wait]` (Core/History/SessionPlaceSteps.swift:89)
- `mutating func failed(domain: String, code: Int, on: Bool, open: Bool) -> [Step]` (Core/History/SessionPlaceSteps.swift:95)

### SessionPlaceSteps.Access (enum)

Declared: `Core/History/SessionPlaceSteps.swift:4`

Used by 1 files: `Backend/History/SessionPlaceFinder.swift` 1

Uses: SessionPlaceSteps.Wait

Cases: unknown, allowed, refused

### SessionPlaceSteps.Failure (enum)

Declared: `Core/History/SessionPlaceSteps.swift:12`

Used by: not traced (another type has the same name).

Uses: SessionPlaceSteps.Access, SessionPlaceSteps.Wait

Cases: passing, lasting

- `static let locationDomain` (Core/History/SessionPlaceSteps.swift:15)
- `static let locationUnknown` (Core/History/SessionPlaceSteps.swift:16)
- `static func of(domain: String, code: Int) -> Failure` (Core/History/SessionPlaceSteps.swift:18)

### SessionPlaceSteps.Step (enum)

Declared: `Core/History/SessionPlaceSteps.swift:8`

Used by: not traced (another type has the same name).

Uses: SessionPlaceSteps.Access, SessionPlaceSteps.Wait

Cases: ask, locate, stop, refuseLoudly, turnOffQuietly

### SessionPlaceSteps.Wait (struct)

Declared: `Core/History/SessionPlaceSteps.swift:23`

Used by: no other file.

Uses: SessionPlaceSteps.Access

- `let id: UUID` (Core/History/SessionPlaceSteps.swift:24)
- `let end: Bool` (Core/History/SessionPlaceSteps.swift:25)

### SessionPlay (struct)

Declared: `Core/History/ListeningSession.swift:15`

Used by: no other file.

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionOrigin, SessionPlace, SessionRepeat, SessionTracker

- `let id: String` (Core/History/ListeningSession.swift:16)
- `let at: Date` (Core/History/ListeningSession.swift:17)
- `var heard: TimeInterval` (Core/History/ListeningSession.swift:18)

### SessionRepeat (enum)

Declared: `Core/History/ListeningSession.swift:11`

Used by 1 files: `Backend/History/SessionRecorder.swift` 2

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionOrigin, SessionPlace, SessionPlay, SessionTracker

Cases: off, all, one

### SessionTracker (struct)

Declared: `Core/History/ListeningSession.swift:100`

Used by 4 files: `Backend/History/HistoryStore.swift` 1, `Backend/History/SessionRecorder.swift` 2, `Core/History/PlaySessions.swift` 1, `Views/History/HistorySessionPlays.swift` 1

Uses: HistorySchema, ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionOrigin, SessionPlace, SessionPlay, SessionRepeat

- `static let idleGap: TimeInterval` (Core/History/ListeningSession.swift:101)
- `static let minimumHeard: TimeInterval` (Core/History/ListeningSession.swift:102)
- `static let longestStep: TimeInterval` (Core/History/ListeningSession.swift:103)
- `private(set) var active: ListeningSession?` (Core/History/ListeningSession.swift:105)
- `init(active: ListeningSession? = nil)` (Core/History/ListeningSession.swift:111)
- `static func keeps(_ session: ListeningSession) -> Bool` (Core/History/ListeningSession.swift:117)
- `mutating func observe(_ snapshot: PlayerSnapshot, at now: Date) -> ListeningSession?` (Core/History/ListeningSession.swift:121)
- `mutating func replaceQueue(at now: Date) -> ListeningSession?` (Core/History/ListeningSession.swift:154)
- `mutating func continueFrom(_ parent: UUID, at now: Date) -> ListeningSession?` (Core/History/ListeningSession.swift:164)
- `mutating func place(_ place: SessionPlace, end: Bool, for id: UUID) -> Bool` (Core/History/ListeningSession.swift:170)
- `mutating func close() -> ListeningSession?` (Core/History/ListeningSession.swift:177)

### SpeedLimit (enum)

Declared: `Core/History/RoadLimits.swift:3`

Used by 1 files: `Core/History/Speeding.swift` 2

Uses: LoadingRing.Point, OverpassFailure, OverpassRoads, RoadLimits, RoadSegment, RoadTile, TrailGeo, TrailPoint

- `static let mile` (Core/History/RoadLimits.swift:4)
- `static let knot` (Core/History/RoadLimits.swift:5)
- `static func parse(_ tag: String) -> Double?` (Core/History/RoadLimits.swift:7)

### Speeding (enum)

Declared: `Core/History/Speeding.swift:12`

Used by 3 files: `Backend/History/PlayHistory.swift` 1, `Views/History/HistoryMapPieces.swift` 1, `Views/History/HistoryMapView.swift` 3

Uses: PlayHistoryEntry, SpeedLimit, SpeedingMark, TrailPoint

- `static let margin` (Core/History/Speeding.swift:13)
- `static let songWindow: TimeInterval` (Core/History/Speeding.swift:14)
- `static let joined: TimeInterval` (Core/History/Speeding.swift:15)
- `static func marks(_ points: [TrailPoint], limit: (TrailPoint) -> Double?, plays: [PlayHistoryEntry]) -> [SpeedingMark]` (Core/History/Speeding.swift:17)
- `static func worst(_ marks: [SpeedingMark]) -> SpeedingMark?` (Core/History/Speeding.swift:28)
- `static func text(_ mark: SpeedingMark, miles: Bool) -> String` (Core/History/Speeding.swift:32)

### SpeedingMark (struct)

Declared: `Core/History/Speeding.swift:3`

Used by 3 files: `Backend/History/PlayHistory.swift` 1, `Views/History/HistoryMapPieces.swift` 2, `Views/History/HistoryMapView.swift` 3

Uses: PlayHistoryEntry, SpeedLimit, Speeding, TrailPoint

- `let at: Date` (Core/History/Speeding.swift:4)
- `let latitude: Double` (Core/History/Speeding.swift:5)
- `let longitude: Double` (Core/History/Speeding.swift:6)
- `let speed: Double` (Core/History/Speeding.swift:7)
- `let limit: Double` (Core/History/Speeding.swift:8)
- `let song: String?` (Core/History/Speeding.swift:9)

### TrailColor (enum)

Declared: `Core/History/TrailColor.swift:9`

Used by 1 files: `Views/History/HistoryMapView.swift` 3

Uses: TrailRGB

- `static let lightness` (Core/History/TrailColor.swift:10)
- `static let leastSaturation` (Core/History/TrailColor.swift:11)
- `static let grayBelow` (Core/History/TrailColor.swift:12)
- `static func of(average: TrailRGB?, key: String) -> TrailRGB` (Core/History/TrailColor.swift:14)
- `static func steadyHue(_ key: String) -> Double` (Core/History/TrailColor.swift:24)

### TrailFilter (struct)

Declared: `Core/History/TrailFilter.swift:32`

Used by 1 files: `Backend/History/TrailRecorder.swift` 4

Uses: TrailFix, TrailGeo, TrailPoint

- `static let worstAccuracy` (Core/History/TrailFilter.swift:33)
- `static let spacing` (Core/History/TrailFilter.swift:34)
- `static let fastest` (Core/History/TrailFilter.swift:35)
- `static let confirmWithin` (Core/History/TrailFilter.swift:36)
- `static let steps` (Core/History/TrailFilter.swift:37)
- `static let heartbeat: TimeInterval` (Core/History/TrailFilter.swift:38)
- `private(set) var last: TrailPoint?` (Core/History/TrailFilter.swift:40)
- `init(last: TrailPoint? = nil)` (Core/History/TrailFilter.swift:43)
- `static func rounded(_ fix: TrailFix) -> TrailPoint` (Core/History/TrailFilter.swift:47)
- `mutating func take(_ fix: TrailFix) -> [TrailPoint]` (Core/History/TrailFilter.swift:53)
- `mutating func stay(at now: Date) -> TrailPoint?` (Core/History/TrailFilter.swift:81)

### TrailFix (struct)

Declared: `Core/History/TrailFilter.swift:10`

Used by 1 files: `Backend/History/TrailRecorder.swift` 2

Uses: TrailFilter, TrailGeo, TrailPoint

- `let latitude: Double` (Core/History/TrailFilter.swift:11)
- `let longitude: Double` (Core/History/TrailFilter.swift:12)
- `let accuracy: Double` (Core/History/TrailFilter.swift:13)
- `let simulated: Bool` (Core/History/TrailFilter.swift:14)
- `let at: Date` (Core/History/TrailFilter.swift:15)
- `var speed: Double` (Core/History/TrailFilter.swift:16)

### TrailGeo (enum)

Declared: `Core/History/TrailFilter.swift:19`

Used by 1 files: `Core/History/RoadLimits.swift` 1

Uses: TrailFilter, TrailFix, TrailPoint

- `static let earthRadius` (Core/History/TrailFilter.swift:20)
- `static func meters(_ a: TrailPoint, _ b: TrailPoint) -> Double` (Core/History/TrailFilter.swift:22)

### TrailPoint (struct)

Declared: `Core/History/TrailFilter.swift:3`; extended: `Views/History/HistoryMapView.swift:246`

Used by 5 files: `Backend/History/PlayHistory.swift` 2, `Backend/History/TrailStore.swift` 5, `Core/History/MapDays.swift` 6, `Core/History/RoadLimits.swift` 1, `Core/History/Speeding.swift` 2

Uses: AlbumBackdropBlur, Design, Design.Map, DownloadMenuSymbol, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, HistoryMapView, HistoryMapView.Stroke, MapCameraClock, MapColorBy, MapDay, MapDays, MapScrub, MapSpan, MapTop, ModSettings, NetworkActivity, NetworkActivityView, NetworkLedger, Notice, Palette, PlayHistory, RoadPacks, RoadTile, SpeedTick, Speeding, SpeedingMark, Toast, TopBarMenu, TrailColor, TrailFilter, TrailFix, TrailGeo, TrailPaint, TrailRGB, TrailRecorder, TrailStore, TrailingSwipeMarker.View, Work

- `let latitude: Double` (Core/History/TrailFilter.swift:4)
- `let longitude: Double` (Core/History/TrailFilter.swift:5)
- `let at: Date` (Core/History/TrailFilter.swift:6)
- `var speed: Double?` (Core/History/TrailFilter.swift:7)
- `var coordinate: CLLocationCoordinate2D` (Views/History/HistoryMapView.swift:247)

### TrailRGB (struct)

Declared: `Core/History/TrailColor.swift:3`

Used by 2 files: `Views/History/HistoryMapView.swift` 3, `Views/Shared/Theme.swift` 1

Uses: TrailColor

- `let red: Double` (Core/History/TrailColor.swift:4)
- `let green: Double` (Core/History/TrailColor.swift:5)
- `let blue: Double` (Core/History/TrailColor.swift:6)

### UndoLink (struct)

Declared: `Core/History/HistoryModels.swift:119`

Used by 1 files: `Backend/History/LibraryLedger.swift` 3

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems

- `let operation: UUID` (Core/History/HistoryModels.swift:120)
- `let undo: UUID` (Core/History/HistoryModels.swift:121)
- `let at: Date` (Core/History/HistoryModels.swift:122)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### action (22 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:158`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:25`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:295`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:137`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:48`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SettingsTopBarButton: `Views/Shared/ToolbarChrome.swift:100`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:90`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:112`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:151`
- TourStep: `Views/Onboarding/Tour.swift:52`

### active (3 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:11`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:69`
- SessionTracker: `Core/History/ListeningSession.swift:105`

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

### added (4 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:13`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:234`
- OperationSummary: `Core/History/HistoryModels.swift:81`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:4`

### adding (3 types)

- NetworkLedger: `Core/History/NetworkLedger.swift:38`
- PastRecaps: `Core/Stats/WeeklyRecapNotice.swift:33`
- SocialReports: `Core/Models/SocialReport.swift:50`

### after (3 types)

- LyricReload: `Core/Lyrics/LyricReload.swift:9`
- PlaylistChangeInput: `Core/History/HistoryModels.swift:141`
- PlaylistEdit: `Core/Library/PlaylistBook.swift:6`

### anchor (3 types)

- BackroomAnchorView: `Views/MCUIHost/BackroomAccessories.swift:160`
- MapBubblePlace: `Core/History/MapBubble.swift:13`
- SocialZoom: `Views/Social/SocialZoom.swift:9`

### answered (2 types)

- ImportPace: `Core/Import/ImportPace.swift:40`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:75`

### applied (2 types)

- FileTags: `Core/Library/FileTags.swift:24`
- ItemDelta: `Core/History/HistoryModels.swift:41`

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

### artworkID (2 types)

- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:97`
- SessionHeader: `Core/History/ListeningSession.swift:61`

### asks (2 types)

- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:123`
- PlaceLookup: `Core/History/PlaceLookup.swift:6`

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

### before (3 types)

- PlaylistChangeInput: `Core/History/HistoryModels.swift:140`
- PlaylistEdit: `Core/Library/PlaylistBook.swift:5`
- WebImportSite: `Core/Import/WebSignIn.swift:61`

### built (2 types)

- PagerPages: `Core/Shared/PagerPages.swift:8`
- RoadManifest: `Core/History/RoadPack.swift:55`

### bytes (9 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:40`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:8`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:10`
- ModuleFetchReply: `Backend/Modules/ModuleHostScripts.swift:6`
- NetworkHost: `Core/History/NetworkLedger.swift:16`
- NetworkVisit: `Core/History/NetworkLedger.swift:7`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:110`
- ScreenPictureBook.Limits: `Debug/ScreenPictureBook.swift:15`
- ScreenPictureBook.Picture: `Debug/ScreenPictureBook.swift:20`

### center (3 types)

- MapBubblePlace: `Core/History/MapBubble.swift:14`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:12`
- WheelCart: `Views/Album/AlbumActionRow.swift:205`

### chunk (4 types)

- HistoryStore: `Backend/History/HistoryStore.swift:188`
- RevisionHeader: `Core/History/HistoryModels.swift:66`
- SessionCalendar: `Core/History/ListeningSession.swift:290`
- SessionHeader: `Core/History/ListeningSession.swift:64`

### close (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:25`
- PresentedSheets: `Views/Shared/PresentedSheets.swift:5`
- SearchView: `Views/Search/SearchView.swift:46`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

### continuations (2 types)

- HistoryText: `Core/History/HistoryText.swift:64`
- SessionCalendar: `Core/History/ListeningSession.swift:274`

### continued (2 types)

- HistoryText: `Core/History/HistoryText.swift:58`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:36`

### count (21 types)

- ActivityItem: `Core/Support/ActivityItem.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:159`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- ImportWindow: `Core/Import/ImportWindow.swift:6`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- NoteMorph: `Core/Shared/NoteMorph.swift:11`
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

### counts (3 types)

- OperationText: `Core/History/OperationText.swift:84`
- PlayCount: `Core/Library/PlayHistoryList.swift:17`
- SearchGenres: `Views/Search/SearchGenres.swift:22`

### cover (8 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:184`
- DiscCover.Track: `Core/Artwork/DiscCover.swift:6`
- PlaySessions: `Core/History/PlaySessions.swift:108`
- SocialReactionRow: `Views/Social/SocialInbox.swift:262`
- SongCodeCard: `Views/Social/SongShareSheet.swift:219`
- SongShown: `Core/SongState/SongState.swift:39`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### current (19 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:566`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:42`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:72`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### cut (2 types)

- FramedAudioCut: `Core/AudioFiles/FramedAudioCut.swift:14`
- MapScrub: `Core/History/MapSpan.swift:42`

### day (5 types)

- ChatLine: `Core/Models/ChatThreads.swift:32`
- HistoryText: `Core/History/HistoryText.swift:4`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:27`
- SessionCalendar: `Core/History/ListeningSession.swift:248`
- SocialMessage: `Views/Social/SocialChatPage.swift:9`

### days (7 types)

- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:5`
- InboxNotices: `Core/Models/InboxNotices.swift:84`
- MapDays: `Core/History/MapDays.swift:34`
- PlayStats: `Core/Stats/PlayStats.swift:115`
- SocialRecap: `Views/Social/SocialSample.swift:93`
- StatsDaily: `Backend/History/StatsDaily.swift:22`
- StatsGraphView: `Views/Stats/StatsGraph.swift:8`

### delta (3 types)

- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:7`
- RevisionItems: `Core/History/HistoryModels.swift:57`
- VersionRow: `Views/History/PlaylistHistoryView.swift:141`

### detail (14 types)

- ActivityItem: `Core/Support/ActivityItem.swift:34`
- ActivityRow: `Backend/Support/WorkActivity.swift:158`
- ActivityScan: `Backend/Support/WorkActivity.swift:13`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- ModuleError: `Backend/Modules/ModuleEngine.swift:846`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:89`
- SongCommentMatchPicker: `Views/NowPlaying/SongCommentsViews.swift:231`
- StatsRow: `Views/Shared/StatsLook.swift:66`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:26`

### drag (3 types)

- MapScrub: `Core/History/MapSpan.swift:38`
- PageCard: `Views/Shared/SwipePager.swift:280`
- PageSwipeState: `Views/Shared/SwipePager.swift:189`

### duration (13 types)

- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:31`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:145`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:8`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### elapsed (5 types)

- ListeningSession: `Core/History/ListeningSession.swift:38`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:13`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:71`
- PlayerSnapshot: `Core/History/ListeningSession.swift:91`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:7`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:76`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:316`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### endPlace (2 types)

- ListeningSession: `Core/History/ListeningSession.swift:44`
- SessionHeader: `Core/History/ListeningSession.swift:63`

### endedAt (2 types)

- ListeningSession: `Core/History/ListeningSession.swift:32`
- SessionHeader: `Core/History/ListeningSession.swift:56`

### errorDescription (13 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:43`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:18`
- ModuleError: `Backend/Modules/ModuleEngine.swift:834`
- OverpassFailure: `Core/History/RoadLimits.swift:34`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:17`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- PreviewRefused: `Core/Playback/PlayedSource.swift:51`
- RoadPackFailure: `Core/History/RoadPack.swift:6`
- SearchError: `Backend/Search/SearchProvider.swift:176`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:240`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:13`
- StallError: `Core/Playback/StallWatch.swift:41`

### fade (3 types)

- CleanPlanner: `Core/Clean/CleanPlan.swift:68`
- MapBubble: `Core/History/MapBubble.swift:30`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:408`

### failed (8 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- LibraryImport: `Core/Library/LibraryArchive.swift:37`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:15`
- PushDevices: `Backend/Support/PushDevices.swift:36`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:8`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:95`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:7`

### filter (3 types)

- CommentVersionShelf: `Core/Comments/CommentVersions.swift:35`
- PlaySessions: `Core/History/PlaySessions.swift:91`
- SongComments: `Views/NowPlaying/SongComments.swift:114`

### find (3 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:877`
- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:28`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:65`

### frame (3 types)

- FrameVideoSource: `Views/Shared/AnimatedCover.swift:280`
- MapBubblePlace: `Core/History/MapBubble.swift:19`
- MiniBarFrame: `Views/Onboarding/Tips.swift:241`

### full (3 types)

- CleanStep: `Core/Clean/CleanRun.swift:8`
- RevisionItems: `Core/History/HistoryModels.swift:56`
- SheetFit.Screen: `Core/Shared/SheetFit.swift:13`

### group (8 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:554`
- PlaySessions: `Core/History/PlaySessions.swift:63`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### header (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Header.swift:81`
- AlbumSection: `Backend/Models/Models.swift:133`
- ChatThreads: `Core/Models/ChatThreads.swift:139`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:82`
- OnlineArtistView: `Views/Artist/OnlineArtistView+Header.swift:18`
- PlaySession: `Core/History/PlaySessions.swift:5`

### heads (2 types)

- LibraryHeads: `Core/History/HistoryModels.swift:127`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:37`

### heard (7 types)

- ListenClock: `Core/Playback/ListenClock.swift:4`
- ListeningSession: `Core/History/ListeningSession.swift:33`
- PlaySession: `Core/History/PlaySessions.swift:10`
- SameRecording: `Backend/Albums/AlbumVersions.swift:198`
- SessionHeader: `Core/History/ListeningSession.swift:57`
- SessionPlay: `Core/History/ListeningSession.swift:18`
- TrailRecorder: `Backend/History/TrailRecorder.swift:41`

### heardSeconds (2 types)

- ListenedPlay: `Core/History/SessionArtists.swift:6`
- PlayHistoryEntry: `Backend/Library/PlayHistoryStore.swift:5`

### host (8 types)

- NetworkHost: `Core/History/NetworkLedger.swift:13`
- NetworkVisit: `Core/History/NetworkLedger.swift:4`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:41`
- RoadPack: `Core/History/RoadPack.swift:10`
- RoadPacks: `Backend/History/RoadPacks.swift:36`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:28`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:15`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:15`

### isDeleted (4 types)

- CommentRow: `Core/Comments/CommentWire.swift:109`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:26`
- RevisionHeader: `Core/History/HistoryModels.swift:74`
- SongComment: `Views/NowPlaying/SongComments.swift:15`

### isOpen (4 types)

- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:17`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:125`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:64`
- SessionFolds: `Core/History/PlaySessions.swift:168`

### isPlaying (9 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:20`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:30`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:16`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:52`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:23`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:182`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:23`
- PlayerSnapshot: `Core/History/ListeningSession.swift:94`
- SongRow: `Views/Album/AlbumSongRow.swift:17`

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
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:536`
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
- UpNextRow: `Views/NowPlaying/UpNextList.swift:238`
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

### joined (2 types)

- CleanPlanner: `Core/Clean/CleanPlan.swift:111`
- Speeding: `Core/History/Speeding.swift:15`

### keeps (2 types)

- SessionTracker: `Core/History/ListeningSession.swift:117`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:11`

### kept (4 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:49`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:235`
- NetworkLedger: `Core/History/NetworkLedger.swift:20`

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
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:85`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### largest (3 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:150`
- MapBubble: `Core/History/MapBubble.swift:28`
- SizePick: `Core/Artwork/SizePick.swift:7`

### lastLive (2 types)

- LibraryHeads: `Core/History/HistoryModels.swift:128`
- LibraryLedger: `Backend/History/LibraryLedger.swift:84`

### latitude (3 types)

- SpeedingMark: `Core/History/Speeding.swift:5`
- TrailFix: `Core/History/TrailFilter.swift:11`
- TrailPoint: `Core/History/TrailFilter.swift:4`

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

### line (7 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:36`
- CommentNoticeText: `Core/Comments/CommentNotice.swift:48`
- ImportPace: `Core/Import/ImportPace.swift:88`
- NetworkLedger: `Core/History/NetworkLedger.swift:58`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:6`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:8`
- VersionRow: `Views/History/PlaylistHistoryView.swift:140`

### listOrder (5 types)

- ListeningSession: `Core/History/ListeningSession.swift:36`
- ModuleRank: `Core/Modules/ModuleRank.swift:25`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:35`
- PlayerSnapshot: `Core/History/ListeningSession.swift:89`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:10`

### listenedArtist (2 types)

- ListenedPlay: `Core/History/SessionArtists.swift:4`
- PlayHistoryEntry: `Backend/History/HistoryStore.swift:592`

### longitude (3 types)

- SpeedingMark: `Core/History/Speeding.swift:6`
- TrailFix: `Core/History/TrailFilter.swift:12`
- TrailPoint: `Core/History/TrailFilter.swift:5`

### marks (4 types)

- HistoryMapBar: `Views/History/HistoryMapPieces.swift:109`
- MapDays: `Core/History/MapDays.swift:70`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:107`
- Speeding: `Core/History/Speeding.swift:17`

### minutes (2 types)

- HistoryText: `Core/History/HistoryText.swift:30`
- PlayedStats: `Core/Stats/PlayStats.swift:9`

### module (3 types)

- ModuleReviewSheet: `Views/Settings/ModuleReviewSheet.swift:4`
- NetworkLedger: `Core/History/NetworkLedger.swift:30`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:88`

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

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### numbers (2 types)

- HistoryText: `Core/History/HistoryText.swift:39`
- StatNumberRow: `Views/Shared/StatsLook.swift:25`

### of (20 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- AuthReason: `Core/Create/AuthReason.swift:39`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentMatch: `Core/Comments/CommentMatch.swift:28`
- CommentSource: `Core/Comments/CommentWire.swift:14`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- ModuleReview: `Core/Modules/ModuleReview.swift:38`
- PlayedSources: `Backend/Playback/PlayedSources.swift:17`
- ProfileColor: `Core/Models/ProfileColor.swift:8`
- SessionPlaceSteps.Failure: `Core/History/SessionPlaceSteps.swift:18`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:37`
- SongCopies: `Backend/Duplicates/SongCopies.swift:9`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:13`
- TallCoverKey: `Core/NowPlaying/TallCoverKey.swift:4`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:29`, `Core/Downloads/AlbumDownloadSummary.swift:34`
- TrailColor: `Core/History/TrailColor.swift:14`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:13`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:34`

### oldName (2 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:233`
- OperationSummary: `Core/History/HistoryModels.swift:80`

### opacity (3 types)

- Dissolve.Look: `Core/Shared/Dissolve.swift:5`
- LoadingRing.Light: `Core/Shared/LoadingRing.swift:17`
- MapBubblePlace: `Core/History/MapBubble.swift:17`

### operation (4 types)

- LibraryLedger: `Backend/History/LibraryLedger.swift:72`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:7`
- RevisionHeader: `Core/History/HistoryModels.swift:64`
- UndoLink: `Core/History/HistoryModels.swift:120`

### operations (3 types)

- LibraryIndex: `Core/History/HistoryModels.swift:114`
- LibraryLedger.Forgotten: `Backend/History/LibraryLedger.swift:26`
- LibraryMonth: `Core/History/HistoryModels.swift:134`

### order (9 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:48`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:53`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:6`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:62`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:6`
- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:4`
- PlaySessions: `Core/History/PlaySessions.swift:100`
- PlaySessions.Key: `Core/History/PlaySessions.swift:26`
- SessionFilters: `Views/History/SessionsHeader.swift:5`

### origin (6 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:24`
- ImageResult: `Backend/Artwork/ImageStore.swift:81`
- ListeningSession: `Core/History/ListeningSession.swift:34`
- PlayerSnapshot: `Core/History/ListeningSession.swift:95`
- SessionHeader: `Core/History/ListeningSession.swift:58`
- SessionRecorder: `Backend/History/SessionRecorder.swift:141`

### padding (4 types)

- MapBubble: `Core/History/MapBubble.swift:25`
- Picture: `Core/Shared/Picture.swift:60`
- PictureNest: `Core/Shared/Picture.swift:15`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:12`

### parent (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:30`
- NativeDotsMenu.Coordinator: `Views/Shared/NativeDotsMenu.swift:100`
- RevisionHeader: `Core/History/HistoryModels.swift:63`
- SessionHeader: `Core/History/ListeningSession.swift:54`

### parse (9 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:76`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:203`, `Backend/Search/AppleSearchRanking.swift:207`
- FLACTags: `Core/AudioFiles/FLACTags.swift:58`
- LRCParser: `Core/Lyrics/LRCParser.swift:4`
- OverpassRoads: `Core/History/RoadLimits.swift:75`
- RoadManifest: `Core/History/RoadPack.swift:64`
- RoadPack: `Core/History/RoadPack.swift:28`
- SpeedLimit: `Core/History/RoadLimits.swift:7`
- TTMLParser: `Backend/Lyrics/TTMLParser.swift:4`

### path (11 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- GlassRimRing: `Views/Shared/ArtworkView.swift:159`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:13`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- RoadPack: `Core/History/RoadPack.swift:16`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:71`
- SongKey.Place: `Core/Library/SongKey.swift:37`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:417`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### period (2 types)

- NoteMorph: `Core/Shared/NoteMorph.swift:13`
- SessionCalendar: `Core/History/ListeningSession.swift:222`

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

### places (2 types)

- PlaySessions.Key: `Core/History/PlaySessions.swift:28`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:35`

### played (2 types)

- ListenClock: `Core/Playback/ListenClock.swift:12`
- SessionHeader: `Core/History/ListeningSession.swift:60`

### playedAt (3 types)

- ListenedPlay: `Core/History/SessionArtists.swift:5`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:6`
- PlayShare.Row: `Core/Models/PlayShare.swift:8`

### playlist (7 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:93`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:110`

### playlistID (6 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:231`
- NamedSnapshot: `Core/History/HistoryModels.swift:106`
- PlaylistChangeInput: `Core/History/HistoryModels.swift:139`
- PlaylistDetailView: `Views/Library/PlaylistsView.swift:112`
- PlaylistHistoryView: `Views/History/PlaylistHistoryView.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:62`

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
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:1015`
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

### position (5 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:41`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:25`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:79`
- ListeningSession: `Core/History/ListeningSession.swift:37`
- PlayerSnapshot: `Core/History/ListeningSession.swift:90`

### problem (4 types)

- CommentTimeRule: `Core/Comments/CommentWire.swift:56`
- ModulePins: `Core/Modules/ModulePins.swift:30`
- OverpassRoads: `Core/History/RoadLimits.swift:47`
- RoadPacks: `Backend/History/RoadPacks.swift:50`

### purpose (3 types)

- NetworkHost: `Core/History/NetworkLedger.swift:14`
- NetworkVisit: `Core/History/NetworkLedger.swift:5`
- RoadPacks: `Backend/History/RoadPacks.swift:37`

### query (5 types)

- RoadTile: `Core/History/RoadLimits.swift:171`
- SchoolSearch: `Core/Models/SchoolSearch.swift:14`
- SearchSession: `Views/Search/SearchView.swift:9`
- SearchView: `Views/Search/SearchView.swift:45`
- SocialSongFind: `Core/Create/SocialSongFind.swift:26`

### queue (12 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:54`
- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:247`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:97`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Work/Work.swift:27`

### refused (2 types)

- ImportPace: `Core/Import/ImportPace.swift:44`
- NetworkLedger: `Core/History/NetworkLedger.swift:34`

### removed (7 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:17`
- ItemDelta: `Core/History/HistoryModels.swift:18`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:235`
- OperationSummary: `Core/History/HistoryModels.swift:82`
- Palette: `Views/Shared/Theme.swift:7`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:5`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:12`

### repeatMode (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:40`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:33`
- PlayerSnapshot: `Core/History/ListeningSession.swift:93`
- SessionRecorder: `Backend/History/SessionRecorder.swift:117`, `Backend/History/SessionRecorder.swift:125`

### requests (2 types)

- NetworkHost: `Core/History/NetworkLedger.swift:15`
- NetworkVisit: `Core/History/NetworkLedger.swift:6`

### restoredFrom (2 types)

- LibraryOperation: `Core/History/HistoryModels.swift:100`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:7`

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

### room (5 types)

- BottomStack: `Core/Shared/BottomStack.swift:123`
- BottomStack.ScrollRoom: `Core/Shared/BottomStack.swift:107`
- FolderTrim: `Core/Artwork/FolderTrim.swift:21`
- MapBubble: `Core/History/MapBubble.swift:31`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:73`

### runs (3 types)

- CleanBook: `Core/Clean/CleanRun.swift:36`
- MapDay: `Core/History/MapDays.swift:15`
- MapDays: `Core/History/MapDays.swift:22`

### said (2 types)

- OverpassFailure: `Core/History/RoadLimits.swift:32`
- RoadPackFailure: `Core/History/RoadPack.swift:4`

### scale (4 types)

- Dissolve.Look: `Core/Shared/Dissolve.swift:6`
- PageCard: `Views/Shared/SwipePager.swift:285`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:43`
- RoadPack: `Core/History/RoadPack.swift:12`

### schema (5 types)

- LibraryHeads: `Core/History/HistoryModels.swift:126`
- LibraryIndex: `Core/History/HistoryModels.swift:113`
- LibraryOperation: `Core/History/HistoryModels.swift:101`
- ListeningSession: `Core/History/ListeningSession.swift:45`
- SessionIndex: `Core/History/ListeningSession.swift:83`

### seconds (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:73`
- ArtistStats: `Core/Stats/PlayStats.swift:57`
- HomeScrollFade: `Views/Library/LibraryView.swift:115`
- MapTop: `Core/History/MapDays.swift:10`
- PlayShare.Row: `Core/Models/PlayShare.swift:7`
- PlayedStats: `Core/Stats/PlayStats.swift:5`
- SongStats: `Core/Stats/PlayStats.swift:64`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Core/Stats/PlayStats.swift:103`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:9`

### sessions (5 types)

- HistoryStore: `Backend/History/HistoryStore.swift:32`
- PlayHistory: `Backend/History/PlayHistory.swift:65`
- PlaySessions.Key: `Core/History/PlaySessions.swift:24`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:33`
- SessionIndex: `Core/History/ListeningSession.swift:84`

### share (6 types)

- BackroomCodeImage: `Views/Social/SocialProfileCode.swift:123`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:101`
- MapBubble: `Core/History/MapBubble.swift:29`
- NoteMorph: `Core/Shared/NoteMorph.swift:34`
- StatsShareBar: `Views/Shared/StatsLook.swift:107`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:30`

### shortest (3 types)

- EmailCode: `Core/Create/EmailCode.swift:4`
- MapScrub: `Core/History/MapSpan.swift:32`
- PlayCount: `Core/Library/PlayHistoryList.swift:15`

### shuffled (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:39`
- PlayerSnapshot: `Core/History/ListeningSession.swift:92`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:9`

### site (5 types)

- BackroomLink: `Core/Create/BackroomLink.swift:4`
- ExportifyImportSheet: `Views/Settings/ExportifyImportView.swift:5`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:190`
- NetworkLedger: `Core/History/NetworkLedger.swift:23`
- WebViewHandle: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:6`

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
- NetworkLedger: `Core/History/NetworkLedger.swift:79`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### snapshots (3 types)

- LibraryHeads: `Core/History/HistoryModels.swift:129`
- LibraryIndex: `Core/History/HistoryModels.swift:116`
- LibraryLedger: `Backend/History/LibraryLedger.swift:103`

### song (25 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- CommentMatchOption: `Core/Comments/CommentMatch.swift:15`
- CommentsService: `Backend/Comments/CommentsService.swift:50`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:281`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:214`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:165`
- SocialChats: `Views/Social/SocialChats.swift:43`
- SocialCover: `Views/Social/SocialSample.swift:307`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:46`
- SocialReaction: `Views/Social/SocialSample.swift:64`
- SocialRecap: `Views/Social/SocialSample.swift:94`
- SocialRecapTrack: `Views/Social/SocialSample.swift:77`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:210`
- SongLoading: `Backend/Playback/StartPlayback.swift:90`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- SpeedingMark: `Core/History/Speeding.swift:9`
- StartPlayback: `Backend/Playback/StartPlayback.swift:17`, `Backend/Playback/StartPlayback.swift:29`

### songCount (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:6`
- ImportBatch: `Core/Import/ImportBatch.swift:21`
- OperationText: `Core/History/OperationText.swift:8`

### source (7 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:14`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:15`
- ImageKey: `Backend/Artwork/ImageStore.swift:41`
- Lyrics: `Core/Models/MusicModels.swift:175`
- MediaItem: `Core/Models/MusicModels.swift:30`
- RoadManifest: `Core/History/RoadPack.swift:70`
- SocialSongFind: `Core/Create/SocialSongFind.swift:53`

### spacing (4 types)

- PictureCardLook: `Views/Shared/PictureCardLooks.swift:6`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:81`
- SocialFlow: `Views/Social/SocialProfile.swift:925`
- TrailFilter: `Core/History/TrailFilter.swift:34`

### span (3 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:230`
- HistoryMapBar: `Views/History/HistoryMapPieces.swift:106`
- HistoryText: `Core/History/HistoryText.swift:43`

### speed (4 types)

- PanacheField: `Views/NowPlaying/PanacheDirect.swift:62`
- SpeedingMark: `Core/History/Speeding.swift:7`
- TrailFix: `Core/History/TrailFilter.swift:16`
- TrailPoint: `Core/History/TrailFilter.swift:7`

### stale (2 types)

- RoadManifest: `Core/History/RoadPack.swift:75`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:77`

### stamp (7 types)

- FreezeEntry: `Debug/FreezeEntry.swift:34`
- HistoryText: `Core/History/HistoryText.swift:20`
- InboxNotice: `Core/Models/InboxNotices.swift:44`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:45`
- SocialFriends: `Backend/Create/SocialFriends.swift:111`
- SocialReaction: `Views/Social/SocialSample.swift:65`
- SocialStampView: `Views/Social/SocialSample.swift:320`

### startPlace (2 types)

- ListeningSession: `Core/History/ListeningSession.swift:43`
- SessionHeader: `Core/History/ListeningSession.swift:62`

### startedAt (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:31`
- SessionHeader: `Core/History/ListeningSession.swift:55`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:86`

### steps (4 types)

- CleanRun: `Core/Clean/CleanRun.swift:102`
- ImportService: `Core/Import/LibraryImportFile.swift:86`
- TourController: `Views/Onboarding/Tour.swift:102`
- TrailFilter: `Core/History/TrailFilter.swift:37`

### summary (4 types)

- LibraryLedger: `Backend/History/LibraryLedger.swift:307`
- LibraryOperation: `Core/History/HistoryModels.swift:97`
- PlayStats: `Core/Stats/PlayStats.swift:114`
- ScreenFacts: `Debug/ScreenFacts.swift:13`

### switched (2 types)

- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:24`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:51`

### take (5 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:12`
- ImportPace: `Core/Import/ImportPace.swift:24`
- ListenClock: `Core/Playback/ListenClock.swift:22`
- TrailFilter: `Core/History/TrailFilter.swift:53`
- Work.Latch: `Backend/Work/Work.swift:17`

### tiles (2 types)

- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:15`
- RoadManifest: `Core/History/RoadPack.swift:56`

### time (23 types)

- ActivityItem: `Core/Support/ActivityItem.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:160`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:14`
- ChatLine: `Core/Models/ChatThreads.swift:31`
- ChatSummary: `Core/Models/ChatThreads.swift:41`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:29`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:1016`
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

### titles (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:166`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:34`

### toggle (4 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:106`
- SessionFolds: `Core/History/PlaySessions.swift:172`
- SocialInboxState: `Views/Social/SocialView.swift:10`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:25`

### top (7 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- MapDay: `Core/History/MapDays.swift:16`
- MapDays: `Core/History/MapDays.swift:47`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`

### total (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:9`
- LibraryImport: `Core/Library/LibraryArchive.swift:35`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:12`
- NetworkLedger: `Core/History/NetworkLedger.swift:75`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:11`

### undo (3 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:81`
- HistoryStore: `Backend/History/HistoryStore.swift:389`
- UndoLink: `Core/History/HistoryModels.swift:121`

### undoes (2 types)

- LibraryOperation: `Core/History/HistoryModels.swift:98`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:6`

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

### window (5 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:41`
- ImportPace: `Core/Import/ImportPace.swift:4`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:72`
- SessionArtists: `Core/History/SessionArtists.swift:12`
- StatsGraphView: `Views/Stats/StatsGraph.swift:10`

### within (2 types)

- BoundedIntake: `Core/Shared/BoundedIntake.swift:6`
- SessionCalendar: `Core/History/ListeningSession.swift:270`

### x (3 types)

- ArtToy: `Core/Album/ArtToy.swift:6`
- LoadingRing.Point: `Core/Shared/LoadingRing.swift:11`
- MapXY: `Core/History/MapBubble.swift:4`

### y (4 types)

- ArtToy: `Core/Album/ArtToy.swift:7`
- LoadingRing.Point: `Core/Shared/LoadingRing.swift:12`
- MapXY: `Core/History/MapBubble.swift:5`
- ToastTop: `Core/Shared/ToastTop.swift:4`
