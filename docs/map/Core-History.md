# Core-History

Folder `Backroom/Core/History`: 12 files, 49 types, 243 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1), Core-Shared (1).

Its types are used from: Backend-History (51), Views-History (26), Backend-Library (2), Backend-Settings (1), Backend-State (1), Core-Library (1), Views-Social (1).

## Files

- `Core/History/HistoryModels.swift`: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, LibraryOperation.Kind, NamedSnapshot, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink
- `Core/History/HistoryPreview.swift`: HistoryPreview
- `Core/History/HistoryText.swift`: HistoryText
- `Core/History/ListeningSession.swift`: ListeningSession, PlayerSnapshot, SessionCalendar, SessionCalendar.Period, SessionHeader, SessionIndex, SessionOrigin, SessionOrigin.Kind, SessionPlace, SessionPlay, SessionRepeat, SessionTracker
- `Core/History/OperationText.swift`: OperationText
- `Core/History/PlaceLookup.swift`: PlaceLookup
- `Core/History/PlaceNames.swift`: PlaceNames
- `Core/History/PlaySessions.swift`: PlaySession, PlaySessions, PlaySessions.Key, PlaySessions.Listing, PlaySessions.Order, SessionFolds
- `Core/History/PlaylistHistoryChange.swift`: PlaylistHistoryChange
- `Core/History/PlaylistHistoryModel.swift`: PlaylistHistoryModel, PlaylistHistoryModel.Comparison, PlaylistHistoryModel.VersionLine
- `Core/History/SessionArtists.swift`: ListenedPlay, SessionArtists
- `Core/History/SessionPlaceSteps.swift`: SessionPlaceSteps, SessionPlaceSteps.Access, SessionPlaceSteps.Failure, SessionPlaceSteps.Step, SessionPlaceSteps.Wait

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

Used by 6 files: `Core/History/PlaySessions.swift` 2, `Core/History/PlaylistHistoryModel.swift` 4, `Views/History/HistorySessionPlays.swift` 2, `Views/History/LibraryChangesView.swift` 5, `Views/History/SessionDetailView.swift` 5, `Views/Social/SocialInbox.swift` 1

Uses: ListeningSession, OperationText, SessionCalendar, SessionHeader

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
- `static func continued(_ header: SessionHeader, parent: SessionHeader?, places: Bool = false) -> String?` (Core/History/HistoryText.swift:58)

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

### NamedSnapshot (struct)

Declared: `Core/History/HistoryModels.swift:104`

Used by 3 files: `Backend/History/HistoryStore.swift` 1, `Backend/History/LibraryLedger.swift` 3, `Views/History/PlaylistHistoryView.swift` 3

Uses: HistorySchema, ItemDelta, ItemDelta.Insert, LibraryHeads, LibraryIndex, LibraryMonth, LibraryOperation, OperationSummary, PlaylistChangeInput, PlaylistState, RevisionHeader, RevisionItems, UndoLink

- `let id: UUID` (Core/History/HistoryModels.swift:105)
- `let playlistID: UUID` (Core/History/HistoryModels.swift:106)
- `let revision: UUID` (Core/History/HistoryModels.swift:107)
- `var name: String` (Core/History/HistoryModels.swift:108)
- `let at: Date` (Core/History/HistoryModels.swift:109)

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

### PlaceLookup (enum)

Declared: `Core/History/PlaceLookup.swift:3`

Used by 3 files: `Backend/History/PlaceLookupStore.swift` 1, `Backend/History/SessionPlaceFinder.swift` 1, `Backend/Settings/ModSettings.swift` 1

- `static let askOnStatsOpen` (Core/History/PlaceLookup.swift:4)
- `static func asks(statsOpens: Int, answered: Bool) -> Bool` (Core/History/PlaceLookup.swift:6)
- `static func name(geocoded: String?, bundled: String?, allowed: Bool) -> String?` (Core/History/PlaceLookup.swift:10)
- `static func key(latitude: Double, longitude: Double) -> String` (Core/History/PlaceLookup.swift:15)

### PlaceNames (enum)

Declared: `Core/History/PlaceNames.swift:3`

Used by 1 files: `Backend/History/SessionPlaceFinder.swift` 1

- `static let farthest: Double` (Core/History/PlaceNames.swift:4)
- `static let metersPerDegree: Double` (Core/History/PlaceNames.swift:5)
- `static func nearest(latitude: Double, longitude: Double) -> String?` (Core/History/PlaceNames.swift:7)
- `static func nearest(latitude: Double, longitude: Double, in table: String) -> String?` (Core/History/PlaceNames.swift:13)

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

Used by 5 files: `Backend/History/HistoryStore.swift` 1, `Backend/History/LibraryLedger.swift` 1, `Core/History/HistoryText.swift` 2, `Core/History/PlaySessions.swift` 1, `Views/History/SessionDetailView.swift` 4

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
- `mutating func answered(_ access: Access) -> [Step]` (Core/History/SessionPlaceSteps.swift:75)
- `mutating func located(at fix: Date) -> [Wait]` (Core/History/SessionPlaceSteps.swift:88)
- `mutating func failed(domain: String, code: Int, on: Bool, open: Bool) -> [Step]` (Core/History/SessionPlaceSteps.swift:93)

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
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:89`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:112`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:151`
- TourStep: `Views/Onboarding/Tour.swift:39`

### active (3 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:11`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:53`
- SessionTracker: `Core/History/ListeningSession.swift:105`

### added (4 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:13`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:234`
- OperationSummary: `Core/History/HistoryModels.swift:81`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:4`

### after (2 types)

- PlaylistChangeInput: `Core/History/HistoryModels.swift:141`
- PlaylistEdit: `Core/Library/PlaylistBook.swift:6`

### applied (2 types)

- FileTags: `Core/Library/FileTags.swift:24`
- ItemDelta: `Core/History/HistoryModels.swift:41`

### artist (25 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:45`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:97`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:251`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- DescriptionLookup: `Backend/Search/DescriptionLookup.swift:26`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:27`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:863`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:273`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:7`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:819`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:746`
- SocialSong: `Views/Social/SocialSample.swift:20`
- SongShown: `Core/SongState/SongState.swift:33`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### artists (14 types)

- Album: `Backend/Models/Models.swift:79`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView.swift:1800`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:71`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:79`
- SocialSample: `Views/Social/SocialSample.swift:202`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`

### artworkID (2 types)

- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:97`
- SessionHeader: `Core/History/ListeningSession.swift:61`

### at (12 types)

- HistoryStore.UndoOffer: `Backend/History/HistoryStore.swift:16`
- ItemDelta.Insert: `Core/History/HistoryModels.swift:14`
- Lantern.Mark: `Backend/Support/Lantern.swift:53`
- LibraryOperation: `Core/History/HistoryModels.swift:94`
- LoadingRing.Light: `Core/Shared/LoadingRing.swift:16`
- NamedSnapshot: `Core/History/HistoryModels.swift:109`
- PagerArrows: `Core/Album/AlbumShelf.swift:26`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:80`
- RevisionHeader: `Core/History/HistoryModels.swift:65`
- SessionPlace: `Core/History/ListeningSession.swift:25`
- SessionPlay: `Core/History/ListeningSession.swift:17`
- UndoLink: `Core/History/HistoryModels.swift:122`

### before (2 types)

- PlaylistChangeInput: `Core/History/HistoryModels.swift:140`
- PlaylistEdit: `Core/Library/PlaylistBook.swift:5`

### chunk (4 types)

- HistoryStore: `Backend/History/HistoryStore.swift:188`
- RevisionHeader: `Core/History/HistoryModels.swift:66`
- SessionCalendar: `Core/History/ListeningSession.swift:290`
- SessionHeader: `Core/History/ListeningSession.swift:64`

### close (5 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:25`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

### continued (2 types)

- HistoryText: `Core/History/HistoryText.swift:58`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:36`

### count (19 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- Shelf: `Backend/Store/Cache.swift:377`
- ShowAllButton: `Views/History/HistoryPieces.swift:68`
- SongComments: `Views/NowPlaying/SongComments.swift:94`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### counts (3 types)

- OperationText: `Core/History/OperationText.swift:84`
- PlayCount: `Core/Library/PlayHistoryList.swift:17`
- SearchGenres: `Views/Search/SearchGenres.swift:22`

### cover (7 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:184`
- PlaySessions: `Core/History/PlaySessions.swift:108`
- SocialReactionRow: `Views/Social/SocialInbox.swift:231`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShown: `Core/SongState/SongState.swift:39`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:551`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### day (4 types)

- HistoryText: `Core/History/HistoryText.swift:4`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:27`
- SessionCalendar: `Core/History/ListeningSession.swift:248`
- SocialMessage: `Views/Social/SocialChatPage.swift:9`

### delta (3 types)

- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:7`
- RevisionItems: `Core/History/HistoryModels.swift:57`
- VersionRow: `Views/History/PlaylistHistoryView.swift:141`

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

### elapsed (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:38`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:13`
- PlayerSnapshot: `Core/History/ListeningSession.swift:91`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:7`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:124`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:1040`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### endPlace (2 types)

- ListeningSession: `Core/History/ListeningSession.swift:44`
- SessionHeader: `Core/History/ListeningSession.swift:63`

### endedAt (2 types)

- ListeningSession: `Core/History/ListeningSession.swift:32`
- SessionHeader: `Core/History/ListeningSession.swift:56`

### failed (6 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- LibraryImport: `Core/Library/LibraryArchive.swift:37`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:15`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:93`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:7`

### filter (2 types)

- PlaySessions: `Core/History/PlaySessions.swift:91`
- SongComments: `Views/NowPlaying/SongComments.swift:83`

### find (3 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:877`
- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:28`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:65`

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

### header (4 types)

- AlbumSection: `Backend/Models/Models.swift:132`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:82`
- PlaySession: `Core/History/PlaySessions.swift:5`

### heads (2 types)

- LibraryHeads: `Core/History/HistoryModels.swift:127`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:37`

### heard (6 types)

- ListenClock: `Core/Playback/ListenClock.swift:4`
- ListeningSession: `Core/History/ListeningSession.swift:33`
- PlaySession: `Core/History/PlaySessions.swift:10`
- SameRecording: `Backend/Albums/AlbumVersions.swift:140`
- SessionHeader: `Core/History/ListeningSession.swift:57`
- SessionPlay: `Core/History/ListeningSession.swift:18`

### heardSeconds (2 types)

- ListenedPlay: `Core/History/SessionArtists.swift:6`
- PlayHistoryEntry: `Backend/Library/PlayHistoryStore.swift:5`

### isDeleted (3 types)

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

### items (20 types)

- AddToPlaylistSheet: `Views/Library/PlaylistsView.swift:331`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:54`
- ChangeCover: `Views/History/LibraryChangesView.swift:400`
- DeezerProfile.Page: `Core/Import/ImportBatch.swift:32`
- EraActionRow: `Views/Album/AlbumActionRow.swift:50`
- HistoryStore: `Backend/History/HistoryStore.swift:370`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:9`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:261`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:537`
- PickListPopover: `Views/Shared/ArrowPopover.swift:43`
- PlaylistState: `Core/History/HistoryModels.swift:9`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:79`
- ShareKit: `Views/Shared/ShareKit.swift:55`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:291`
- SongPages: `Views/Shared/SongPages.swift:4`
- SoundCloudLibrary.Page: `Core/Import/WebSession/SoundCloudLibrary.swift:10`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:10`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:10`
- UserPlaylist: `Core/Library/UserPlaylist.swift:6`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:10`

### keeps (2 types)

- SessionTracker: `Core/History/ListeningSession.swift:117`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:11`

### kind (14 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:29`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:24`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:19`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:41`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### label (25 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:654`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:5`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Artwork/ImageStore.swift:14`
- LibrarySongSort: `Core/Library/LibraryLists.swift:6`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:536`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:175`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:109`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:150`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:140`

### lastLive (2 types)

- LibraryHeads: `Core/History/HistoryModels.swift:128`
- LibraryLedger: `Backend/History/LibraryLedger.swift:84`

### line (2 types)

- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:6`
- VersionRow: `Views/History/PlaylistHistoryView.swift:140`

### listOrder (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:36`
- PlayerSnapshot: `Core/History/ListeningSession.swift:89`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:10`

### listenedArtist (2 types)

- ListenedPlay: `Core/History/SessionArtists.swift:4`
- PlayHistoryEntry: `Backend/History/HistoryStore.swift:592`

### minutes (2 types)

- HistoryText: `Core/History/HistoryText.swift:30`
- PlayedStats: `Core/Stats/PlayStats.swift:9`

### moved (7 types)

- ClipHold: `Core/Shared/ClipHold.swift:30`
- LibraryArchive: `Core/Library/LibraryArchive.swift:4`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:236`
- OperationSummary: `Core/History/HistoryModels.swift:83`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:6`
- ScreenLaunch: `Debug/ScreenLaunch.swift:71`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:65`

### names (6 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:103`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### numbers (2 types)

- HistoryText: `Core/History/HistoryText.swift:39`
- StatNumberRow: `Views/Shared/StatsLook.swift:24`

### of (10 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- SessionPlaceSteps.Failure: `Core/History/SessionPlaceSteps.swift:18`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:37`
- SongCopies: `Backend/Duplicates/SongCopies.swift:9`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:29`, `Core/Downloads/AlbumDownloadSummary.swift:34`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:13`

### oldName (2 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:233`
- OperationSummary: `Core/History/HistoryModels.swift:80`

### operation (4 types)

- LibraryLedger: `Backend/History/LibraryLedger.swift:72`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:7`
- RevisionHeader: `Core/History/HistoryModels.swift:64`
- UndoLink: `Core/History/HistoryModels.swift:120`

### operations (3 types)

- LibraryIndex: `Core/History/HistoryModels.swift:114`
- LibraryLedger.Forgotten: `Backend/History/LibraryLedger.swift:26`
- LibraryMonth: `Core/History/HistoryModels.swift:134`

### order (7 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:48`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:53`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:6`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:6`
- PlaySessions: `Core/History/PlaySessions.swift:100`
- PlaySessions.Key: `Core/History/PlaySessions.swift:26`
- SessionFilters: `Views/History/SessionsHeader.swift:5`

### origin (6 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:24`
- ImageResult: `Backend/Artwork/ImageStore.swift:81`
- ListeningSession: `Core/History/ListeningSession.swift:34`
- PlayerSnapshot: `Core/History/ListeningSession.swift:95`
- SessionHeader: `Core/History/ListeningSession.swift:58`
- SessionRecorder: `Backend/History/SessionRecorder.swift:140`

### parent (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:30`
- NativeDotsMenu.Coordinator: `Views/Shared/NativeDotsMenu.swift:100`
- RevisionHeader: `Core/History/HistoryModels.swift:63`
- SessionHeader: `Core/History/ListeningSession.swift:54`

### place (10 types)

- ArtistMenu.From: `Views/Library/LibraryPins.swift:163`
- HomeScrollFade: `Views/Library/LibraryView.swift:113`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:20`
- SessionCalendar: `Core/History/ListeningSession.swift:231`
- SessionRecorder: `Backend/History/SessionRecorder.swift:105`
- SessionTracker: `Core/History/ListeningSession.swift:170`
- SettingsArtRow: `Views/Settings/SettingRow.swift:55`
- SettingsSongRow: `Views/Settings/SettingRow.swift:24`
- SongShown: `Core/SongState/SongState.swift:42`
- Toast: `Views/Shared/Toast.swift:63`

### places (2 types)

- PlaySessions.Key: `Core/History/PlaySessions.swift:28`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:35`

### played (2 types)

- ListenClock: `Core/Playback/ListenClock.swift:12`
- SessionHeader: `Core/History/ListeningSession.swift:60`

### playedAt (2 types)

- ListenedPlay: `Core/History/SessionArtists.swift:5`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:6`

### playlist (7 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:93`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:109`

### playlistID (6 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:231`
- NamedSnapshot: `Core/History/HistoryModels.swift:106`
- PlaylistChangeInput: `Core/History/HistoryModels.swift:139`
- PlaylistDetailView: `Views/Library/PlaylistsView.swift:112`
- PlaylistHistoryView: `Views/History/PlaylistHistoryView.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:62`

### playlists (9 types)

- DeezerProfile: `Core/Import/ImportBatch.swift:54`
- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:134`
- LibraryOperation: `Core/History/HistoryModels.swift:96`
- LibraryState: `Backend/State/LibraryState.swift:277`
- PlaylistBook: `Core/Library/PlaylistBook.swift:10`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:15`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:31`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:71`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:18`

### plays (12 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:28`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:864`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:14`
- PlaySession: `Core/History/PlaySessions.swift:6`
- PlaySessions.Key: `Core/History/PlaySessions.swift:23`
- SocialChartSong: `Views/Social/SocialSample.swift:149`
- SocialListener: `Views/Social/SocialSample.swift:155`
- SocialRecap: `Views/Social/SocialSample.swift:76`
- SocialRecapTrack: `Views/Social/SocialSample.swift:59`
- StatsRanked: `Core/Stats/PlayStats.swift:95`

### position (5 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:41`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:25`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:79`
- ListeningSession: `Core/History/ListeningSession.swift:37`
- PlayerSnapshot: `Core/History/ListeningSession.swift:90`

### queue (11 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:280`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:97`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Work/Work.swift:27`

### removed (7 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:17`
- ItemDelta: `Core/History/HistoryModels.swift:18`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:235`
- OperationSummary: `Core/History/HistoryModels.swift:82`
- Palette: `Views/Shared/Theme.swift:6`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:5`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:12`

### repeatMode (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:40`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:33`
- PlayerSnapshot: `Core/History/ListeningSession.swift:93`
- SessionRecorder: `Backend/History/SessionRecorder.swift:116`, `Backend/History/SessionRecorder.swift:124`

### restoredFrom (2 types)

- LibraryOperation: `Core/History/HistoryModels.swift:100`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:7`

### revision (3 types)

- HistoryStore: `Backend/History/HistoryStore.swift:34`
- LyricsService.Availability: `Backend/Lyrics/LyricsService.swift:26`
- NamedSnapshot: `Core/History/HistoryModels.swift:107`

### revisions (4 types)

- LibraryIndex: `Core/History/HistoryModels.swift:115`
- LibraryLedger: `Backend/History/LibraryLedger.swift:92`
- LibraryLedger.Forgotten: `Backend/History/LibraryLedger.swift:25`
- LibraryOperation: `Core/History/HistoryModels.swift:95`

### schema (5 types)

- LibraryHeads: `Core/History/HistoryModels.swift:126`
- LibraryIndex: `Core/History/HistoryModels.swift:113`
- LibraryOperation: `Core/History/HistoryModels.swift:101`
- ListeningSession: `Core/History/ListeningSession.swift:45`
- SessionIndex: `Core/History/ListeningSession.swift:83`

### sessions (5 types)

- HistoryStore: `Backend/History/HistoryStore.swift:32`
- PlayHistory: `Backend/History/PlayHistory.swift:59`
- PlaySessions.Key: `Core/History/PlaySessions.swift:24`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:33`
- SessionIndex: `Core/History/ListeningSession.swift:84`

### shuffled (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:39`
- PlayerSnapshot: `Core/History/ListeningSession.swift:92`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:9`

### size (23 types)

- ArtistMotionHeader: `Views/Artist/OnlineArtistView.swift:1151`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:143`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:38`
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
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:262`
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

### songCount (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:6`
- ImportBatch: `Core/Import/ImportBatch.swift:21`
- OperationText: `Core/History/OperationText.swift:8`

### songs (25 types)

- Album: `Backend/Models/Models.swift:81`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:22`
- AlbumSection: `Backend/Models/Models.swift:134`
- ArchivePick: `Core/Library/ArchivePick.swift:4`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Backend/State/LibraryArtistIndex.swift:40`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:45`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:69`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:16`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:46`, `Backend/State/LibraryArtistIndex.swift:82`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:267`, `Backend/State/LibraryState.swift:948`, `Backend/State/LibraryStateLists.swift:50`, `Backend/State/LibraryStateLists.swift:54`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:399`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:866`
- SocialListener: `Views/Social/SocialSample.swift:157`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:111`
- StatsDay: `Core/Stats/PlayStats.swift:106`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:30`

### span (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:230`
- HistoryText: `Core/History/HistoryText.swift:43`

### stamp (6 types)

- FreezeEntry: `Debug/FreezeEntry.swift:34`
- HistoryText: `Core/History/HistoryText.swift:20`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:45`
- SocialFriends: `Backend/Create/SocialFriends.swift:111`
- SocialReaction: `Views/Social/SocialSample.swift:46`
- SocialStampView: `Views/Social/SocialSample.swift:301`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:16`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:221`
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
- SocialListening: `Views/Social/SocialProfile.swift:311`
- StatsDay: `Core/Stats/PlayStats.swift:101`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

### startPlace (2 types)

- ListeningSession: `Core/History/ListeningSession.swift:43`
- SessionHeader: `Core/History/ListeningSession.swift:62`

### startedAt (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:31`
- SessionHeader: `Core/History/ListeningSession.swift:55`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:86`

### summary (5 types)

- DescriptionSource: `Core/Search/DescriptionSource.swift:61`
- LibraryLedger: `Backend/History/LibraryLedger.swift:307`
- LibraryOperation: `Core/History/HistoryModels.swift:97`
- PlayStats: `Core/Stats/PlayStats.swift:114`
- ScreenFacts: `Debug/ScreenFacts.swift:13`

### switched (2 types)

- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:24`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:51`

### time (20 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:37`
- ActivityRow: `Backend/Support/WorkActivity.swift:208`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:29`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:865`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:35`
- SocialListener: `Views/Social/SocialSample.swift:156`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:28`
- SocialReaction: `Views/Social/SocialSample.swift:47`
- SocialRecap: `Views/Social/SocialSample.swift:77`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:87`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:51`

### titles (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:166`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:34`

### toggle (4 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:106`
- SessionFolds: `Core/History/PlaySessions.swift:172`
- SocialInboxState: `Views/Social/SocialView.swift:10`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:25`

### undo (3 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:81`
- HistoryStore: `Backend/History/HistoryStore.swift:389`
- UndoLink: `Core/History/HistoryModels.swift:121`

### undoes (2 types)

- LibraryOperation: `Core/History/HistoryModels.swift:98`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:6`

### version (15 types)

- CoverColors: `Backend/Library/CoverColors.swift:14`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:320`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:356`
- StorePolicy: `Backend/Store/Cache.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### versions (11 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryState.swift:804`
- LibraryFiles: `Backend/State/LibraryState.swift:797`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:269`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:66`
- SongComments: `Views/NowPlaying/SongComments.swift:77`

### window (3 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:41`
- SessionArtists: `Core/History/SessionArtists.swift:12`
- StatsGraphView: `Views/Stats/StatsGraph.swift:10`
