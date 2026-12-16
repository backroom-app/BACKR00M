# Views-History

Folder `Backroom/Views/History`: 9 files, 31 types, 111 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-History (51), Views-Shared (34), Core-Shared (23), Backend-History (21), Backend-Search (5), Core-Models (5), Views-Album (5), Backend-Settings (4), Backend-Work (4), Backend-Playback (3), Backend-State (2), Core-Library (2), Backend-Library (1), Core-Artwork (1), Views-Artist (1), Views-Library (1), Views-NowPlaying (1).

Its types are used from: Views-Stats (4), Debug (1), Views-Library (1), Views-Settings (1).

## Files

- `Views/History/HistoryMapPieces.swift`: HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, NetworkActivityView, SpeedTick
- `Views/History/HistoryMapView.swift`: HistoryMapView, HistoryMapView.Stroke, MapCameraClock, TrailPaint, TrailPoint (extension)
- `Views/History/HistoryPieces.swift`: HistoryOutcomeAlert, HistorySongRow, ShowAllButton, UndoToasts, View (extension)
- `Views/History/HistorySessionPlays.swift`: HistoryJump, HistorySessionPlays
- `Views/History/HistorySongSection.swift`: HistorySongAction, HistorySongLine, HistorySongMark, HistorySongSection
- `Views/History/LibraryChangesView.swift`: ChangeCover, LibraryChangeDetailView, LibraryChangeDetailView.Side, LibraryChangesView, LibraryChangesView.ChangeDay
- `Views/History/PlaylistHistoryView.swift`: PlaylistHistoryView, RevisionDetailView, VersionRow
- `Views/History/SessionDetailView.swift`: SessionDetailView
- `Views/History/SessionsHeader.swift`: FilterPill, SessionFilters

## Types

### ChangeCover (struct)

Declared: `Views/History/LibraryChangesView.swift:398`

Used by: no other file.

Uses: Design.List, HistoryOutcomeAlert, HistorySongLine, HistorySongSection, HistoryStore, HistoryText, LibraryChangeDetailView, LibraryChangeDetailView.Side, LibraryChangesView, LibraryChangesView.ChangeDay, LibraryLedger, LibraryLedger.Rebuilt, LibraryOperation, ListActionSection, MediaItem, MosaicArtworkView, OperationSummary, OperationText, Palette, PlaylistDiff, PlaylistHistoryView, PlaylistState, PlaylistStore, RevisionHeader, SearchService.Section, TopBarMenu, TrailingSwipeMarker.View, Work

- `static let badgeOverhang: CGFloat` (Views/History/LibraryChangesView.swift:399)
- `let items: [MediaItem]` (Views/History/LibraryChangesView.swift:400)
- `let icon: String?` (Views/History/LibraryChangesView.swift:401)
- `let size: CGFloat` (Views/History/LibraryChangesView.swift:402)
- `var tone: Color?` (Views/History/LibraryChangesView.swift:403)
- `var body: some View` (Views/History/LibraryChangesView.swift:405)

### FilterPill (struct)

Declared: `Views/History/SessionsHeader.swift:54`

Used by: no other file.

Uses: ArtistPhotoView, Design, Design.Space, Palette, PickList, PickListPopover, PlaySessions, SessionFilters, TrailingSwipeMarker.View

- `let text: String` (Views/History/SessionsHeader.swift:55)
- `var icon: String?` (Views/History/SessionsHeader.swift:56)
- `var fills` (Views/History/SessionsHeader.swift:57)
- `var body: some View` (Views/History/SessionsHeader.swift:59)

### HistoryJump (class)

Declared: `Views/History/HistorySessionPlays.swift:3`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: ArtworkView, Design, Design.Control, Design.Space, Design.Stats, HistorySessionPlays, HistoryStore, HistoryText, ModSettings, MusicBackend, Notice, Palette, PlayArt, PlayHistory, PlayHistoryEntry, PlaySession, PlaySessions, PlaySessions.Listing, SessionDetailView, SessionFilters, SessionFolds, SessionHeader, SessionRecorder, SessionTracker, TrailingSwipeMarker.View

- `static let shared` (Views/History/HistorySessionPlays.swift:4)
- `var range: DateInterval?` (Views/History/HistorySessionPlays.swift:5)

### HistoryMapBar (struct)

Declared: `Views/History/HistoryMapPieces.swift:105`

Used by 1 files: `Views/History/HistoryMapView.swift` 1

Uses: ArtworkView, Design, Design.Corner, Design.List, Design.Map, Design.Space, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, MapBubble, MapBubblePlace, MapCameraClock, MapDay, MapScrub, MapSpan, MapTop, MapXY, NetworkActivity, NetworkActivityView, NetworkLedger, Palette, PictureCard, PictureCardLook, ProgressBarView, RoadPacks, SearchService.Section, SongCover.Shown, SpeedTick, Speeding, SpeedingMark, TrailingSwipeMarker.View

- `var span: MapSpan` (Views/History/HistoryMapPieces.swift:106)
- `var scrub: MapScrub` (Views/History/HistoryMapPieces.swift:107)
- `var speeding: Bool` (Views/History/HistoryMapPieces.swift:108)
- `let marks: [ClosedRange<Double>]` (Views/History/HistoryMapPieces.swift:109)
- `let speedingAt: [Double]` (Views/History/HistoryMapPieces.swift:110)
- `let range: DateInterval` (Views/History/HistoryMapPieces.swift:111)
- `let downloading: (done: Int, of: Int)?` (Views/History/HistoryMapPieces.swift:112)
- `var body: some View` (Views/History/HistoryMapPieces.swift:118)

### HistoryMapBubbles (struct)

Declared: `Views/History/HistoryMapPieces.swift:4`

Used by 1 files: `Views/History/HistoryMapView.swift` 1

Uses: ArtworkView, Design, Design.Corner, Design.List, Design.Map, Design.Space, HistoryMapBar, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, MapBubble, MapBubblePlace, MapCameraClock, MapDay, MapScrub, MapSpan, MapTop, MapXY, NetworkActivity, NetworkActivityView, NetworkLedger, Palette, PictureCard, PictureCardLook, ProgressBarView, RoadPacks, SearchService.Section, SongCover.Shown, SpeedTick, Speeding, SpeedingMark, TrailingSwipeMarker.View

- `let days: [MapDay]` (Views/History/HistoryMapPieces.swift:5)
- `let proxy: MapProxy` (Views/History/HistoryMapPieces.swift:6)
- `let camera: MapCameraClock` (Views/History/HistoryMapPieces.swift:7)
- `var body: some View` (Views/History/HistoryMapPieces.swift:34)

### HistoryMapSpeedTicks (struct)

Declared: `Views/History/HistoryMapPieces.swift:292`

Used by 1 files: `Views/History/HistoryMapView.swift` 1

Uses: ArtworkView, Design, Design.Corner, Design.List, Design.Map, Design.Space, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedingCallout, MapBubble, MapBubblePlace, MapCameraClock, MapDay, MapScrub, MapSpan, MapTop, MapXY, NetworkActivity, NetworkActivityView, NetworkLedger, Palette, PictureCard, PictureCardLook, ProgressBarView, RoadPacks, SearchService.Section, SongCover.Shown, SpeedTick, Speeding, SpeedingMark, TrailingSwipeMarker.View

- `let ticks: [SpeedTick]` (Views/History/HistoryMapPieces.swift:293)
- `let proxy: MapProxy` (Views/History/HistoryMapPieces.swift:294)
- `let camera: MapCameraClock` (Views/History/HistoryMapPieces.swift:295)
- `var body: some View` (Views/History/HistoryMapPieces.swift:297)

### HistoryMapSpeedingCallout (struct)

Declared: `Views/History/HistoryMapPieces.swift:203`

Used by 1 files: `Views/History/HistoryMapView.swift` 1

Uses: ArtworkView, Design, Design.Corner, Design.List, Design.Map, Design.Space, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, MapBubble, MapBubblePlace, MapCameraClock, MapDay, MapScrub, MapSpan, MapTop, MapXY, NetworkActivity, NetworkActivityView, NetworkLedger, Palette, PictureCard, PictureCardLook, ProgressBarView, RoadPacks, SearchService.Section, SongCover.Shown, SpeedTick, Speeding, SpeedingMark, TrailingSwipeMarker.View

- `let mark: SpeedingMark` (Views/History/HistoryMapPieces.swift:204)
- `let miles: Bool` (Views/History/HistoryMapPieces.swift:205)
- `var body: some View` (Views/History/HistoryMapPieces.swift:207)

### HistoryMapView (struct)

Declared: `Views/History/HistoryMapView.swift:5`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: AlbumBackdropBlur, Design, Design.Map, DownloadMenuSymbol, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, MapCameraClock, MapColorBy, MapDay, MapDays, MapScrub, MapSpan, MapTop, ModSettings, NetworkActivity, NetworkActivityView, NetworkLedger, Notice, Palette, PlayHistory, RoadPacks, RoadTile, SpeedTick, Speeding, SpeedingMark, Toast, TopBarMenu, TrailColor, TrailPaint, TrailPoint, TrailRGB, TrailRecorder, TrailStore, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/History/HistoryMapView.swift:57)

### HistoryMapView.Stroke (struct)

Declared: `Views/History/HistoryMapView.swift:34`

Used by: no other file.

Uses: AlbumBackdropBlur, Design, Design.Map, DownloadMenuSymbol, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, MapCameraClock, MapColorBy, MapDay, MapDays, MapScrub, MapSpan, MapTop, ModSettings, NetworkActivity, NetworkActivityView, NetworkLedger, Notice, Palette, PlayHistory, RoadPacks, RoadTile, SpeedTick, Speeding, SpeedingMark, Toast, TopBarMenu, TrailColor, TrailPaint, TrailPoint, TrailRGB, TrailRecorder, TrailStore, TrailingSwipeMarker.View, Work

- `let id: String` (Views/History/HistoryMapView.swift:35)
- `let coordinates: [CLLocationCoordinate2D]` (Views/History/HistoryMapView.swift:36)
- `let color: Color` (Views/History/HistoryMapView.swift:37)

### HistoryOutcomeAlert (enum)

Declared: `Views/History/HistoryPieces.swift:89`

Used by 2 files: `Views/History/LibraryChangesView.swift` 1, `Views/History/PlaylistHistoryView.swift` 1

Uses: ArtworkView, HistorySongRow, HistoryStore, LibraryEditUndo, LibraryState, MediaItem, ModSettings, PictureCardLook, PlayArt, ShowAllButton, SongLength, Toast, Toast.Action, TrailingSwipeMarker.View, UndoToasts

- `static func title(_ outcome: HistoryStore.Outcome) -> String` (Views/History/HistoryPieces.swift:90)

### HistorySessionPlays (struct)

Declared: `Views/History/HistorySessionPlays.swift:8`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: ArtworkView, Design, Design.Control, Design.Space, Design.Stats, HistoryJump, HistoryStore, HistoryText, ModSettings, MusicBackend, Notice, Palette, PlayArt, PlayHistory, PlayHistoryEntry, PlaySession, PlaySessions, PlaySessions.Listing, SessionDetailView, SessionFilters, SessionFolds, SessionHeader, SessionRecorder, SessionTracker, TrailingSwipeMarker.View

- `let row: (PlayHistoryEntry) -> Row` (Views/History/HistorySessionPlays.swift:9)
- `var body: some View` (Views/History/HistorySessionPlays.swift:36)

### HistorySongAction (struct)

Declared: `Views/History/HistorySongSection.swift:22`

Used by 1 files: `Views/History/PlaylistHistoryView.swift` 2

Uses: HistoryPreview, HistorySongLine, HistorySongMark, HistorySongRow, HistorySongSection, MediaItem, OperationText, Palette, SearchService.Section, ShowAllButton, SongSwipeAdd, TrailingSwipeMarker.View

- `let title: String` (Views/History/HistorySongSection.swift:23)
- `let short: String` (Views/History/HistorySongSection.swift:24)
- `let icon: String` (Views/History/HistorySongSection.swift:25)
- `let tone: Color` (Views/History/HistorySongSection.swift:26)
- `let perform: () -> Void` (Views/History/HistorySongSection.swift:27)

### HistorySongLine (struct)

Declared: `Views/History/HistorySongSection.swift:3`

Used by 3 files: `Views/History/LibraryChangesView.swift` 1, `Views/History/PlaylistHistoryView.swift` 5, `Views/History/SessionDetailView.swift` 4

Uses: HistoryPreview, HistorySongAction, HistorySongMark, HistorySongRow, HistorySongSection, MediaItem, OperationText, Palette, SearchService.Section, ShowAllButton, SongSwipeAdd, TrailingSwipeMarker.View

- `let id: String` (Views/History/HistorySongSection.swift:4)
- `var detail: String?` (Views/History/HistorySongSection.swift:5)

### HistorySongMark (struct)

Declared: `Views/History/HistorySongSection.swift:8`

Used by 1 files: `Views/History/PlaylistHistoryView.swift` 1

Uses: HistoryPreview, HistorySongAction, HistorySongLine, HistorySongRow, HistorySongSection, MediaItem, OperationText, Palette, SearchService.Section, ShowAllButton, SongSwipeAdd, TrailingSwipeMarker.View

- `let icon: String` (Views/History/HistorySongSection.swift:9)
- `let tone: Color` (Views/History/HistorySongSection.swift:10)
- `let hint: String` (Views/History/HistorySongSection.swift:11)
- `static func added(_ hint: String) -> HistorySongMark` (Views/History/HistorySongSection.swift:13)
- `static func removed(_ hint: String) -> HistorySongMark` (Views/History/HistorySongSection.swift:17)

### HistorySongRow (struct)

Declared: `Views/History/HistoryPieces.swift:3`

Used by 2 files: `Debug/CornersView.swift` 2, `Views/History/HistorySongSection.swift` 1

Uses: ArtworkView, HistoryOutcomeAlert, HistoryStore, LibraryEditUndo, LibraryState, MediaItem, ModSettings, PictureCardLook, PlayArt, ShowAllButton, SongLength, Toast, Toast.Action, TrailingSwipeMarker.View, UndoToasts

- `let item: MediaItem?` (Views/History/HistoryPieces.swift:4)
- `let fallbackTitle: String` (Views/History/HistoryPieces.swift:5)
- `var detail: String?` (Views/History/HistoryPieces.swift:6)
- `var available` (Views/History/HistoryPieces.swift:7)
- `var body: some View` (Views/History/HistoryPieces.swift:10)

### HistorySongSection (struct)

Declared: `Views/History/HistorySongSection.swift:30`

Used by 3 files: `Views/History/LibraryChangesView.swift` 1, `Views/History/PlaylistHistoryView.swift` 1, `Views/History/SessionDetailView.swift` 1

Uses: HistoryPreview, HistorySongAction, HistorySongLine, HistorySongMark, HistorySongRow, MediaItem, OperationText, Palette, SearchService.Section, ShowAllButton, SongSwipeAdd, TrailingSwipeMarker.View

- `let title: String` (Views/History/HistorySongSection.swift:31)
- `let lines: [HistorySongLine]` (Views/History/HistorySongSection.swift:32)
- `let preview: Int` (Views/History/HistorySongSection.swift:33)
- `var expanded: Bool` (Views/History/HistorySongSection.swift:34)
- `var mark: HistorySongMark?` (Views/History/HistorySongSection.swift:35)
- `var note: String?` (Views/History/HistorySongSection.swift:36)
- `let item: (String) -> MediaItem?` (Views/History/HistorySongSection.swift:37)
- `let isAvailable: (String) -> Bool` (Views/History/HistorySongSection.swift:38)
- `var action: (String) -> HistorySongAction?` (Views/History/HistorySongSection.swift:39)
- `var body: some View` (Views/History/HistorySongSection.swift:41)

### LibraryChangeDetailView (struct)

Declared: `Views/History/LibraryChangesView.swift:225`

Used by: no other file.

Uses: ChangeCover, Design.List, HistoryOutcomeAlert, HistorySongLine, HistorySongSection, HistoryStore, HistoryText, LibraryChangesView, LibraryChangesView.ChangeDay, LibraryLedger, LibraryLedger.Rebuilt, LibraryOperation, ListActionSection, MediaItem, MosaicArtworkView, OperationSummary, OperationText, Palette, PlaylistDiff, PlaylistHistoryView, PlaylistState, PlaylistStore, RevisionHeader, SearchService.Section, TopBarMenu, TrailingSwipeMarker.View, Work

- `let operationID: UUID` (Views/History/LibraryChangesView.swift:226)
- `var body: some View` (Views/History/LibraryChangesView.swift:253)

### LibraryChangeDetailView.Side (struct)

Declared: `Views/History/LibraryChangesView.swift:229`

Used by: no other file.

Uses: ChangeCover, Design.List, HistoryOutcomeAlert, HistorySongLine, HistorySongSection, HistoryStore, HistoryText, LibraryChangesView, LibraryChangesView.ChangeDay, LibraryLedger, LibraryLedger.Rebuilt, LibraryOperation, ListActionSection, MediaItem, MosaicArtworkView, OperationSummary, OperationText, Palette, PlaylistDiff, PlaylistHistoryView, PlaylistState, PlaylistStore, RevisionHeader, SearchService.Section, TopBarMenu, TrailingSwipeMarker.View, Work

- `let id: UUID` (Views/History/LibraryChangesView.swift:230)
- `let playlistID: UUID` (Views/History/LibraryChangesView.swift:231)
- `let name: String` (Views/History/LibraryChangesView.swift:232)
- `let oldName: String?` (Views/History/LibraryChangesView.swift:233)
- `let added: [String]` (Views/History/LibraryChangesView.swift:234)
- `let removed: [String]` (Views/History/LibraryChangesView.swift:235)
- `let moved: Int` (Views/History/LibraryChangesView.swift:236)
- `let exists: Bool` (Views/History/LibraryChangesView.swift:237)

### LibraryChangesView (struct)

Declared: `Views/History/LibraryChangesView.swift:3`

Used by 2 files: `Views/History/PlaylistHistoryView.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: ChangeCover, Design.List, HistoryOutcomeAlert, HistorySongLine, HistorySongSection, HistoryStore, HistoryText, LibraryChangeDetailView, LibraryChangeDetailView.Side, LibraryLedger, LibraryLedger.Rebuilt, LibraryOperation, ListActionSection, MediaItem, MosaicArtworkView, OperationSummary, OperationText, Palette, PlaylistDiff, PlaylistHistoryView, PlaylistState, PlaylistStore, RevisionHeader, SearchService.Section, TopBarMenu, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/History/LibraryChangesView.swift:44)
- `static func tone(_ summary: OperationSummary) -> Color?` (Views/History/LibraryChangesView.swift:201)
- `static func icon(_ kind: LibraryOperation.Kind) -> String` (Views/History/LibraryChangesView.swift:209)

### LibraryChangesView.ChangeDay (struct)

Declared: `Views/History/LibraryChangesView.swift:26`

Used by: no other file.

Uses: ChangeCover, Design.List, HistoryOutcomeAlert, HistorySongLine, HistorySongSection, HistoryStore, HistoryText, LibraryChangeDetailView, LibraryChangeDetailView.Side, LibraryLedger, LibraryLedger.Rebuilt, LibraryOperation, ListActionSection, MediaItem, MosaicArtworkView, OperationSummary, OperationText, Palette, PlaylistDiff, PlaylistHistoryView, PlaylistState, PlaylistStore, RevisionHeader, SearchService.Section, TopBarMenu, TrailingSwipeMarker.View, Work

- `let day: Date` (Views/History/LibraryChangesView.swift:27)
- `var changes: [LibraryOperation]` (Views/History/LibraryChangesView.swift:28)
- `static func grouped(_ operations: [LibraryOperation], calendar: Calendar = .current) -> [ChangeDay]` (Views/History/LibraryChangesView.swift:30)

### MapCameraClock (class)

Declared: `Views/History/HistoryMapView.swift:207`

Used by 1 files: `Views/History/HistoryMapPieces.swift` 2

Uses: AlbumBackdropBlur, Design, Design.Map, DownloadMenuSymbol, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, HistoryMapView, HistoryMapView.Stroke, MapColorBy, MapDay, MapDays, MapScrub, MapSpan, MapTop, ModSettings, NetworkActivity, NetworkActivityView, NetworkLedger, Notice, Palette, PlayHistory, RoadPacks, RoadTile, SpeedTick, Speeding, SpeedingMark, Toast, TopBarMenu, TrailColor, TrailPaint, TrailPoint, TrailRGB, TrailRecorder, TrailStore, TrailingSwipeMarker.View, Work

- `var tick` (Views/History/HistoryMapView.swift:208)

### NetworkActivityView (struct)

Declared: `Views/History/HistoryMapPieces.swift:227`

Used by 2 files: `Views/History/HistoryMapView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: ArtworkView, Design, Design.Corner, Design.List, Design.Map, Design.Space, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, MapBubble, MapBubblePlace, MapCameraClock, MapDay, MapScrub, MapSpan, MapTop, MapXY, NetworkActivity, NetworkLedger, Palette, PictureCard, PictureCardLook, ProgressBarView, RoadPacks, SearchService.Section, SongCover.Shown, SpeedTick, Speeding, SpeedingMark, TrailingSwipeMarker.View

- `var body: some View` (Views/History/HistoryMapPieces.swift:230)
- `static let recent` (Views/History/HistoryMapPieces.swift:283)

### PlaylistHistoryView (struct)

Declared: `Views/History/PlaylistHistoryView.swift:3`

Used by 2 files: `Views/History/LibraryChangesView.swift` 2, `Views/Library/PlaylistsView.swift` 1

Uses: Design.List, HistoryOutcomeAlert, HistorySongAction, HistorySongLine, HistorySongMark, HistorySongSection, HistoryStore, LibraryChangesView, LibraryState, ListActionSection, MediaItem, NamedSnapshot, OperationText, Palette, PictureCardLook, PlaylistDiff, PlaylistHistoryModel, PlaylistState, RevisionDetailView, RevisionHeader, SearchService.Section, StartPlayback, TopBarMenu, TrailingSwipeMarker.View, VersionComparison, VersionRow, Work

- `let playlistID: UUID` (Views/History/PlaylistHistoryView.swift:4)
- `var body: some View` (Views/History/PlaylistHistoryView.swift:20)

### RevisionDetailView (struct)

Declared: `Views/History/PlaylistHistoryView.swift:173`

Used by: no other file.

Uses: Design.List, HistoryOutcomeAlert, HistorySongAction, HistorySongLine, HistorySongMark, HistorySongSection, HistoryStore, LibraryChangesView, LibraryState, ListActionSection, MediaItem, NamedSnapshot, OperationText, Palette, PictureCardLook, PlaylistDiff, PlaylistHistoryModel, PlaylistHistoryView, PlaylistState, RevisionHeader, SearchService.Section, StartPlayback, TopBarMenu, TrailingSwipeMarker.View, VersionComparison, VersionRow, Work

- `let revisionID: UUID` (Views/History/PlaylistHistoryView.swift:174)
- `let label: String?` (Views/History/PlaylistHistoryView.swift:175)
- `var body: some View` (Views/History/PlaylistHistoryView.swift:211)

### SessionDetailView (struct)

Declared: `Views/History/SessionDetailView.swift:3`

Used by 1 files: `Views/History/HistorySessionPlays.swift` 1

Uses: Design, Design.List, Design.Space, HistorySongLine, HistorySongSection, HistoryStore, HistoryText, ListActionSection, ListeningSession, MediaItem, ModSettings, MusicBackend, Notice, PlayCount, PlayHistory, SearchService.Section, SessionCalendar, SessionHeader, SessionOrigin, SessionRecorder, SongLength, StatNumberRow, TopBarMenu, TrailingSwipeMarker.View, Work

- `let sessionID: UUID` (Views/History/SessionDetailView.swift:4)
- `var body: some View` (Views/History/SessionDetailView.swift:26)

### SessionFilters (struct)

Declared: `Views/History/SessionsHeader.swift:3`

Used by 1 files: `Views/History/HistorySessionPlays.swift` 1

Uses: ArtistPhotoView, Design, Design.Space, FilterPill, Palette, PickList, PickListPopover, PlaySessions, TrailingSwipeMarker.View

- `var artist: String?` (Views/History/SessionsHeader.swift:4)
- `var order: PlaySessions.Order` (Views/History/SessionsHeader.swift:5)
- `let artistNames: [String]` (Views/History/SessionsHeader.swift:6)
- `var body: some View` (Views/History/SessionsHeader.swift:13)

### ShowAllButton (struct)

Declared: `Views/History/HistoryPieces.swift:79`

Used by 1 files: `Views/History/HistorySongSection.swift` 1

Uses: ArtworkView, HistoryOutcomeAlert, HistorySongRow, HistoryStore, LibraryEditUndo, LibraryState, MediaItem, ModSettings, PictureCardLook, PlayArt, SongLength, Toast, Toast.Action, TrailingSwipeMarker.View, UndoToasts

- `let count: Int` (Views/History/HistoryPieces.swift:80)
- `var expanded: Bool` (Views/History/HistoryPieces.swift:81)
- `var body: some View` (Views/History/HistoryPieces.swift:83)

### SpeedTick (struct)

Declared: `Views/History/HistoryMapPieces.swift:286`

Used by 1 files: `Views/History/HistoryMapView.swift` 4

Uses: ArtworkView, Design, Design.Corner, Design.List, Design.Map, Design.Space, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, MapBubble, MapBubblePlace, MapCameraClock, MapDay, MapScrub, MapSpan, MapTop, MapXY, NetworkActivity, NetworkActivityView, NetworkLedger, Palette, PictureCard, PictureCardLook, ProgressBarView, RoadPacks, SearchService.Section, SongCover.Shown, Speeding, SpeedingMark, TrailingSwipeMarker.View

- `let mark: SpeedingMark` (Views/History/HistoryMapPieces.swift:287)
- `let at: CLLocationCoordinate2D` (Views/History/HistoryMapPieces.swift:288)
- `let toward: CLLocationCoordinate2D` (Views/History/HistoryMapPieces.swift:289)

### TrailPaint (enum)

Declared: `Views/History/HistoryMapView.swift:212`

Used by: no other file.

Uses: AlbumBackdropBlur, Design, Design.Map, DownloadMenuSymbol, HistoryMapBar, HistoryMapBubbles, HistoryMapSpeedTicks, HistoryMapSpeedingCallout, HistoryMapView, HistoryMapView.Stroke, MapCameraClock, MapColorBy, MapDay, MapDays, MapScrub, MapSpan, MapTop, ModSettings, NetworkActivity, NetworkActivityView, NetworkLedger, Notice, Palette, PlayHistory, RoadPacks, RoadTile, SpeedTick, Speeding, SpeedingMark, Toast, TopBarMenu, TrailColor, TrailPoint, TrailRGB, TrailRecorder, TrailStore, TrailingSwipeMarker.View, Work

- `static func color(for top: MapTop) async -> Color` (Views/History/HistoryMapView.swift:213)

### UndoToasts (struct)

Declared: `Views/History/HistoryPieces.swift:47`

Used by: no other file.

Uses: ArtworkView, HistoryOutcomeAlert, HistorySongRow, HistoryStore, LibraryEditUndo, LibraryState, MediaItem, ModSettings, PictureCardLook, PlayArt, ShowAllButton, SongLength, Toast, Toast.Action, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/History/HistoryPieces.swift:51)

### VersionRow (struct)

Declared: `Views/History/PlaylistHistoryView.swift:136`

Used by: no other file.

Uses: Design.List, HistoryOutcomeAlert, HistorySongAction, HistorySongLine, HistorySongMark, HistorySongSection, HistoryStore, LibraryChangesView, LibraryState, ListActionSection, MediaItem, NamedSnapshot, OperationText, Palette, PictureCardLook, PlaylistDiff, PlaylistHistoryModel, PlaylistHistoryView, PlaylistState, RevisionDetailView, RevisionHeader, SearchService.Section, StartPlayback, TopBarMenu, TrailingSwipeMarker.View, VersionComparison, Work

- `static let side: CGFloat` (Views/History/PlaylistHistoryView.swift:137)
- `let icon: String` (Views/History/PlaylistHistoryView.swift:138)
- `let title: String` (Views/History/PlaylistHistoryView.swift:139)
- `let line: String` (Views/History/PlaylistHistoryView.swift:140)
- `var delta: Int?` (Views/History/PlaylistHistoryView.swift:141)
- `var current` (Views/History/PlaylistHistoryView.swift:142)
- `var dimmed` (Views/History/PlaylistHistoryView.swift:143)
- `var body: some View` (Views/History/PlaylistHistoryView.swift:150)

## Extensions here of types from elsewhere

### TrailPoint (from Core-History)

Extended in: `Views/History/HistoryMapView.swift:246`

- `var coordinate: CLLocationCoordinate2D` (Views/History/HistoryMapView.swift:247)

### View (a system type)

Extended in: `Views/History/HistoryPieces.swift:73`

- `func undoToasts() -> some View` (Views/History/HistoryPieces.swift:74)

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

### added (4 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:13`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:234`
- OperationSummary: `Core/History/HistoryModels.swift:81`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:4`

### artistNames (2 types)

- PlayHistory: `Backend/History/PlayHistory.swift:87`
- SessionFilters: `Views/History/SessionsHeader.swift:6`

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

### available (2 types)

- HistorySongRow: `Views/History/HistoryPieces.swift:7`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:12`

### camera (3 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:229`
- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:7`
- HistoryMapSpeedTicks: `Views/History/HistoryMapPieces.swift:295`

### changes (5 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:211`, `Backend/SavedData/AppDataRegistry.swift:288`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:115`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:107`, `Backend/History/LibraryLedger.swift:111`
- ModuleReview: `Core/Modules/ModuleReview.swift:36`

### color (10 types)

- AlbumRowRule: `Views/Album/AlbumLight.swift:90`
- FittedMarquee: `Views/Library/LibraryListsView.swift:299`
- HistoryMapView.Stroke: `Views/History/HistoryMapView.swift:37`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:16`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:30`
- ProfileColor: `Views/Social/SocialSample.swift:10`
- SocialPerson: `Views/Social/SocialSample.swift:30`
- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:142`
- TileLabel: `Views/Shared/StatsLook.swift:205`
- TrailPaint: `Views/History/HistoryMapView.swift:213`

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

### dimmed (3 types)

- ArtworkView: `Views/Shared/ArtworkView.swift:184`
- SongCover.Shown: `Core/Artwork/SongCover.swift:12`
- VersionRow: `Views/History/PlaylistHistoryView.swift:143`

### exists (2 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:237`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:136`

### expanded (4 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:34`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:14`
- ShowAllButton: `Views/History/HistoryPieces.swift:81`
- SongComments: `Views/NowPlaying/SongComments.swift:96`

### grouped (3 types)

- InboxGroups: `Core/Models/InboxGroups.swift:29`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:30`
- SocialInbox: `Views/Social/SocialInbox.swift:33`

### hint (2 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:11`
- PasswordRule: `Core/Create/AccountForm.swift:4`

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

### isAvailable (3 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:38`
- HistoryStore: `Backend/History/HistoryStore.swift:383`
- VocalSplitter: `Backend/Clean/CleanAudio.swift:166`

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

### line (7 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:36`
- CommentNoticeText: `Core/Comments/CommentNotice.swift:48`
- ImportPace: `Core/Import/ImportPace.swift:88`
- NetworkLedger: `Core/History/NetworkLedger.swift:58`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:6`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:8`
- VersionRow: `Views/History/PlaylistHistoryView.swift:140`

### lines (9 types)

- ChatThreads: `Core/Models/ChatThreads.swift:62`
- HistorySongSection: `Views/History/HistorySongSection.swift:32`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:4`, `Backend/Lyrics/LyricFileRead.swift:18`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:6`
- Lyrics: `Core/Models/MusicModels.swift:172`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:183`
- ModuleReview: `Core/Modules/ModuleReview.swift:35`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:129`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:16`

### mark (7 types)

- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:41`, `Views/Album/AlbumDrawClock.swift:77`
- HistoryMapSpeedingCallout: `Views/History/HistoryMapPieces.swift:204`
- HistorySongSection: `Views/History/HistorySongSection.swift:35`
- LaunchProbe: `App/BackroomApp.swift:377`, `App/BackroomApp.swift:384`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:19`
- SpeedTick: `Views/History/HistoryMapPieces.swift:287`
- ToastPlacement: `Views/Shared/Toast.swift:164`, `Views/Shared/Toast.swift:168`

### marks (4 types)

- HistoryMapBar: `Views/History/HistoryMapPieces.swift:109`
- MapDays: `Core/History/MapDays.swift:70`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:107`
- Speeding: `Core/History/Speeding.swift:17`

### moved (7 types)

- ClipHold: `Core/Shared/ClipHold.swift:30`
- LibraryArchive: `Core/Library/LibraryArchive.swift:4`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:236`
- OperationSummary: `Core/History/HistoryModels.swift:83`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:6`
- ScreenLaunch: `Debug/ScreenLaunch.swift:71`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:65`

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

### oldName (2 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:233`
- OperationSummary: `Core/History/HistoryModels.swift:80`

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

### perform (2 types)

- HistorySongAction: `Views/History/HistorySongSection.swift:27`
- SongSwipeAdd: `Views/Shared/ToolbarChrome.swift:58`

### playlistID (6 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:231`
- NamedSnapshot: `Core/History/HistoryModels.swift:106`
- PlaylistChangeInput: `Core/History/HistoryModels.swift:139`
- PlaylistDetailView: `Views/Library/PlaylistsView.swift:112`
- PlaylistHistoryView: `Views/History/PlaylistHistoryView.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:62`

### preview (3 types)

- ChatSummary: `Core/Models/ChatThreads.swift:40`
- HistorySongSection: `Views/History/HistorySongSection.swift:33`
- SocialChatSummary: `Views/Social/SocialSample.swift:53`

### proxy (2 types)

- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:6`
- HistoryMapSpeedTicks: `Views/History/HistoryMapPieces.swift:294`

### range (3 types)

- HistoryJump: `Views/History/HistorySessionPlays.swift:5`
- HistoryMapBar: `Views/History/HistoryMapPieces.swift:111`
- StatsDay: `Core/Stats/PlayStats.swift:108`

### recent (4 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:22`
- ActivityFeed: `Backend/Support/WorkActivity.swift:196`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:16`
- NetworkActivityView: `Views/History/HistoryMapPieces.swift:283`

### removed (7 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:17`
- ItemDelta: `Core/History/HistoryModels.swift:18`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:235`
- OperationSummary: `Core/History/HistoryModels.swift:82`
- Palette: `Views/Shared/Theme.swift:7`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:5`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:12`

### row (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Row.swift:9`
- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- PlayShare: `Core/Models/PlayShare.swift:15`
- SocialChartRow: `Views/Social/SocialProfile.swift:734`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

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

### span (3 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:230`
- HistoryMapBar: `Views/History/HistoryMapPieces.swift:106`
- HistoryText: `Core/History/HistoryText.swift:43`

### speeding (2 types)

- HistoryMapBar: `Views/History/HistoryMapPieces.swift:108`
- PlayHistory: `Backend/History/PlayHistory.swift:79`

### tick (5 types)

- ArtToy: `Core/Album/ArtToy.swift:25`
- MapCameraClock: `Views/History/HistoryMapView.swift:208`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:335`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+Tick.swift:25`
- SheetSpike: `Debug/LaunchHooks.swift:499`

### ticks (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:234`
- HistoryMapSpeedTicks: `Views/History/HistoryMapPieces.swift:293`

### tone (5 types)

- ChangeCover: `Views/History/LibraryChangesView.swift:403`
- CoverShade: `Core/Library/AlbumOrder.swift:69`
- HistorySongAction: `Views/History/HistorySongSection.swift:26`
- HistorySongMark: `Views/History/HistorySongSection.swift:10`
- LibraryChangesView: `Views/History/LibraryChangesView.swift:201`
