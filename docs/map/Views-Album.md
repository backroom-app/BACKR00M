# Views-Album

Folder `Backroom/Views/Album`: 40 files, 98 types, 539 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (90), Core-Shared (74), Backend-Search (19), Backend-Library (18), Backend-Playback (13), Debug (12), Backend-State (11), Core-Downloads (10), Core-Models (9), Views-Library (9), Backend-Artwork (8), Backend-Downloads (7), Core-Search (7), Backend-Albums (6), Core-Album (6), Core-Library (6), Core-SongState (6), Backend-Settings (5), Backend-Models (3), Views-Artist (3), Views-Onboarding (3), Backend-Work (2), Views-Settings (2), Views-Stats (2), App (1), Backend-Support (1), Core-Albums (1), Core-Playback (1), Core-Tracker (1), Views-NowPlaying (1).

Its types are used from: Views-Library (19), Views-Artist (6), Views-Settings (6), Debug (5), Views-Create (5), Views-History (5), Views-NowPlaying (5), Views-Search (4), Views-Shared (3), Views-Trackers (3), App (2), Backend-State (2), Views-QueueTab (2), Views-Social (2), Backend-Downloads (1), Backend-Duplicates (1), Backend-Playback (1), Views-Lyrics (1), Views-Stats (1).

## Files

- `Views/Album/AlbumActionMenu.swift`: AlbumDownloadControl, DeleteFromLibraryLabel, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LocalAlbumMenu, OnlineAlbumMenu, RowDownloadRing, View (extension)
- `Views/Album/AlbumActionRow.swift`: ActionPill, ActionWheel, AlbumActionRow, CircleActionButton, EnvironmentValues (extension), EraActionRow, ListActionSection, ListActionSection (extension), ListBoxGap, RowUnclip, RowUnclip.UnclipView, TiltedCapsule, View (extension), WheelCart
- `Views/Album/AlbumArtistsPopover.swift`: AlbumArtistsPopover
- `Views/Album/AlbumBackdrop.swift`: AlbumBackdrop, AlbumBackdrop (extension), AlbumBackdrop.Coordinator, AlbumBackdropBlur, DiscBackdropLayer, DiscBackdropTops
- `Views/Album/AlbumDetailPieces.swift`: AlbumDescription, AlbumMenuAction, LosslessGlyph, PlayingMark, QualityPopover
- `Views/Album/AlbumDetailView+AlbumMenu.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Artists.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+DeleteAndArchive.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+DockFlight.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Downloads.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Duplicates.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Footer.swift`: AlbumDetailView (extension), AlbumDetailView.RelatedAlbum
- `Views/Album/AlbumDetailView+Header.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+LightPage.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Popular.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Row.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+RowMenu.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Sections.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+SongList.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Subtitle.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView+Wheel.swift`: AlbumDetailView (extension)
- `Views/Album/AlbumDetailView.swift`: AlbumDetailView, AlbumDetailView.SongDuplicate, View (extension)
- `Views/Album/AlbumDrawClock.swift`: AlbumDrawClock, AlbumLandingMeter, View (extension)
- `Views/Album/AlbumEditOpen.swift`: AlbumEditOpen
- `Views/Album/AlbumEditPanel.swift`: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft (extension), AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, BottomChromeTop
- `Views/Album/AlbumEditPieces.swift`: AlbumEditCart, AlbumMoveTarget, CoverEditButtons
- `Views/Album/AlbumLight.swift`: AlbumLightLayout, AlbumLightMatch, AlbumRowRule, AlbumRowRule.RuleView, TransitionEndProbe, TransitionEndProbe.ProbeView
- `Views/Album/AlbumMergerView.swift`: AlbumMergerView
- `Views/Album/AlbumPageHost.swift`: AlbumPageActivity, AlbumPageHost, AlbumPageRetirement
- `Views/Album/AlbumPageLink.swift`: AlbumPageCloser, AlbumPageDestination, AlbumPageDismiss, AlbumPageDismissAction, AlbumPageLink, EnvironmentValues (extension)
- `Views/Album/AlbumPresentation.swift`: AlbumPresentation
- `Views/Album/AlbumRowDownloads.swift`: AlbumDockFlight, AlbumDockFlyer, AlbumDownloadHost, AlbumRowDownload, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, LazyMenuItems, RowDownloadAccessory, RowDownloadMark, View (extension)
- `Views/Album/AlbumSongRow.swift`: EqualizerBars, SongFooter, SongRow, SongRow.DividerStyle
- `Views/Album/AlbumZoomPush.swift`: AlbumOpenClock, AlbumPageNavigator, AlbumZoomGrid, View (extension)
- `Views/Album/HeaderArtToy.swift`: HeaderArtToy
- `Views/Album/LocalAlbumView.swift`: AlbumDownloadIcon, AlbumVersionsPage, DeluxeExtras, LocalAlbumPageModel, LocalAlbumPageModel.Snapshot, LocalAlbumView
- `Views/Album/OnlineAlbumView.swift`: EnvironmentValues (extension), OnlineAlbum (extension), OnlineAlbumVersionsPage, OnlineAlbumView, ShelfItem, ShelfPager
- `Views/Album/SongVideoSwitch.swift`: SongVideoChoice, SongVideoSwitchButton
- `Views/Album/TagEditorPopoverView.swift`: TagEditorPopoverView, TagEditorPopoverView.Mode
- `Views/Album/ZoomCoverHost.swift`: ZoomCoverGrow, ZoomCoverHost

## Types

### ActionPill (struct)

Declared: `Views/Album/AlbumActionRow.swift:154`

Used by 1 files: `Views/Album/AlbumDetailView+Wheel.swift` 4

Uses: ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let icon: String` (Views/Album/AlbumActionRow.swift:155)
- `let title: String` (Views/Album/AlbumActionRow.swift:156)
- `var transparent` (Views/Album/AlbumActionRow.swift:157)
- `let action: () -> Void` (Views/Album/AlbumActionRow.swift:158)
- `var body: some View` (Views/Album/AlbumActionRow.swift:161)

### ActionWheel (struct)

Declared: `Views/Album/AlbumActionRow.swift:211`

Used by 1 files: `Views/Album/AlbumDetailView+Wheel.swift` 1

Uses: ActionPill, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let carts: [WheelCart]` (Views/Album/AlbumActionRow.swift:212)
- `var startsOnSecond` (Views/Album/AlbumActionRow.swift:213)
- `var onFace: ((Int) -> Void)?` (Views/Album/AlbumActionRow.swift:214)
- `static let tilt` (Views/Album/AlbumActionRow.swift:226)
- `static let radius: CGFloat` (Views/Album/AlbumActionRow.swift:227)
- `static let lift: CGFloat` (Views/Album/AlbumActionRow.swift:228)
- `static let camera: Double` (Views/Album/AlbumActionRow.swift:229)
- `static let span: CGFloat` (Views/Album/AlbumActionRow.swift:230)
- `static let flickPerTurn: CGFloat` (Views/Album/AlbumActionRow.swift:231)
- `static let maxExtraTurns` (Views/Album/AlbumActionRow.swift:232)
- `static let settle: Double` (Views/Album/AlbumActionRow.swift:233)
- `static let ticks: Double` (Views/Album/AlbumActionRow.swift:234)
- `static let pairShift: CGFloat` (Views/Album/AlbumActionRow.swift:235)
- `static let fastTicks: Double` (Views/Album/AlbumActionRow.swift:236)
- `var body: some View` (Views/Album/AlbumActionRow.swift:242)
- `static func face(_ angle: Double) -> Int` (Views/Album/AlbumActionRow.swift:267)
- `static func springCurve(_ t: Double) -> Double` (Views/Album/AlbumActionRow.swift:271)

### AlbumActionRow (struct)

Declared: `Views/Album/AlbumActionRow.swift:4`

Used by 2 files: `Views/Album/AlbumDetailView+Wheel.swift` 1, `Views/Settings/DirectoryListingView.swift` 1

Uses: ActionPill, ActionWheel, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let hasThird: Bool` (Views/Album/AlbumActionRow.swift:5)
- `var hidesSide` (Views/Album/AlbumActionRow.swift:6)
- `let onPlay: () -> Void` (Views/Album/AlbumActionRow.swift:7)
- `let onShuffle: () -> Void` (Views/Album/AlbumActionRow.swift:8)
- `let third: () -> Third` (Views/Album/AlbumActionRow.swift:9)
- `var body: some View` (Views/Album/AlbumActionRow.swift:11)

### AlbumArtistsPopover (struct)

Declared: `Views/Album/AlbumArtistsPopover.swift:3`

Used by 1 files: `Views/Album/AlbumDetailView+Artists.swift` 1

Uses: ArtistPhotoView, PickList, PickListPopover, TrailingSwipeMarker.View

- `let names: [String]` (Views/Album/AlbumArtistsPopover.swift:4)
- `let onPick: (String) -> Void` (Views/Album/AlbumArtistsPopover.swift:5)
- `var body: some View` (Views/Album/AlbumArtistsPopover.swift:7)

### AlbumBackdrop (struct)

Declared: `Views/Album/AlbumBackdrop.swift:38`; extended: `Views/Album/AlbumBackdrop.swift:73`

Used by 4 files: `Views/Album/AlbumDetailView.swift` 2, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Social/SocialRecapReveal.swift` 1

Uses: AlbumBackdropBlur, CoverPicture, Covers, Design, DiscBackdropLayer, DiscBackdropTops, Palette, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let url: URL?` (Views/Album/AlbumBackdrop.swift:39)
- `func makeUIView(context: Context) -> TouchlessView` (Views/Album/AlbumBackdrop.swift:41)
- `func updateUIView(_ container: TouchlessView, context: Context)` (Views/Album/AlbumBackdrop.swift:51)
- `func makeCoordinator() -> Coordinator` (Views/Album/AlbumBackdrop.swift:57)
- `static var base: Color` (Views/Album/AlbumBackdrop.swift:75)
- `static var shade: LinearGradient` (Views/Album/AlbumBackdrop.swift:76)

### AlbumBackdrop.Coordinator (class)

Declared: `Views/Album/AlbumBackdrop.swift:59`

Used by: not traced (another type has the same name).

Uses: AlbumBackdropBlur, CoverPicture, Covers, Design, DiscBackdropLayer, DiscBackdropTops, Palette, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var url: URL?` (Views/Album/AlbumBackdrop.swift:60)

### AlbumBackdropBlur (enum)

Declared: `Views/Album/AlbumBackdrop.swift:134`

Used by 2 files: `Views/Album/AlbumZoomPush.swift` 2, `Views/History/HistoryMapView.swift` 1

Uses: AlbumBackdrop, CoverPicture, Covers, Design, DiscBackdropLayer, DiscBackdropTops, Palette, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static let canvasScale` (Views/Album/AlbumBackdrop.swift:138)
- `static func cached(_ url: URL?) -> UIImage?` (Views/Album/AlbumBackdrop.swift:152)
- `static func prepare(_ url: URL?)` (Views/Album/AlbumBackdrop.swift:157)
- `static func load(_ url: URL) async -> UIImage?` (Views/Album/AlbumBackdrop.swift:163)

### AlbumDescription (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:36`

Used by 2 files: `Views/Album/AlbumDetailView+Footer.swift` 1, `Views/Album/AlbumDetailView+SongList.swift` 1

Uses: AlbumMenuAction, AlbumQuality, DescriptionText, Design, Design.Space, Design.TextSize, LosslessGlyph, MusicBackend, Palette, PlayingMark, QualityPopover, TrailingSwipeMarker.View

- `let text: String` (Views/Album/AlbumDetailPieces.swift:37)
- `var body: some View` (Views/Album/AlbumDetailPieces.swift:72)

### AlbumDetailView (struct)

Declared: `Views/Album/AlbumDetailView.swift:14`; extended: `Views/Album/AlbumDetailView+AlbumMenu.swift:8`, `Views/Album/AlbumDetailView+Artists.swift:8`, `Views/Album/AlbumDetailView+DeleteAndArchive.swift:8`, `Views/Album/AlbumDetailView+DockFlight.swift:8`, `Views/Album/AlbumDetailView+Downloads.swift:8`, `Views/Album/AlbumDetailView+Duplicates.swift:8`, `Views/Album/AlbumDetailView+Footer.swift:8`, `Views/Album/AlbumDetailView+Header.swift:8`, `Views/Album/AlbumDetailView+LightPage.swift:8`, `Views/Album/AlbumDetailView+Popular.swift:8`, `Views/Album/AlbumDetailView+Row.swift:8`, `Views/Album/AlbumDetailView+RowMenu.swift:8`, `Views/Album/AlbumDetailView+Sections.swift:8`, `Views/Album/AlbumDetailView+SongList.swift:8`, `Views/Album/AlbumDetailView+Subtitle.swift:8`, `Views/Album/AlbumDetailView+Wheel.swift:8`

Used by 5 files: `Views/Album/LocalAlbumView.swift` 8, `Views/Album/OnlineAlbumView.swift` 1, `Views/Create/CreateView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/SongListPage.swift` 1

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumArtistTarget, AlbumArtistsPopover, AlbumBackdrop, AlbumDescription, AlbumDockFlight, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumHeaderLayout, AlbumLightLayout, AlbumLightMatch, AlbumMenuAction, AlbumPageLink, AlbumRowDownload, AlbumRowRule, AlbumSection, ArtistCredits, ArtistPageView, ArtworkView, CircleActionButton, CoverEditButtons, Covers, DebugSnapshot, DeleteFromLibraryLabel, DescriptionLookup, Design, Design.Control, Design.Line, Design.List, Design.Space, Design.TextSize, DiscBackdropLayer, DiscBackdropTops, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, ExplicitBadge, FavoriteSymbol, FavoritesStore, FrameVideoView, HeaderArtToy, LazyMenuItems, LibraryPin, LibraryState, LosslessGlyph, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, OnlineArtist, OnlineArtistView, PagerArrow, Palette, PinMenuItem, QualityPopover, QualityTip, RowDownloadAccessory, RowDownloadMark, SearchService.Section, SongFooter, SongLength, SongRow, SongRow.DividerStyle, SongShown, SongSwipeAdd, SongVideoChoice, SongVideoSwitchButton, TileLabel, Toast, TopBarButton, TopBarMenu, TouchLog, TrackDownloadStatus, TrackSwipeTip, TrailingSwipeMarker.View, TransitionEndProbe, WheelCart

- `var headerTrailingMenu: some ToolbarContent` (Views/Album/AlbumDetailView+AlbumMenu.swift:14)
- `func artistsText(light: Bool) -> some View` (Views/Album/AlbumDetailView+Artists.swift:17)
- `var deletePromptTitle: String` (Views/Album/AlbumDetailView+DeleteAndArchive.swift:9)
- `var deletePromptButton: String` (Views/Album/AlbumDetailView+DeleteAndArchive.swift:14)
- `func confirmDelete()` (Views/Album/AlbumDetailView+DeleteAndArchive.swift:18)
- `func archiveRow(_ song: Song)` (Views/Album/AlbumDetailView+DeleteAndArchive.swift:33)
- `var dockingPlaySide: Bool` (Views/Album/AlbumDetailView+DockFlight.swift:15)
- `var dockingEditSide: Bool` (Views/Album/AlbumDetailView+DockFlight.swift:17)
- `var dockedWheelItems: some ToolbarContent` (Views/Album/AlbumDetailView+DockFlight.swift:27)
- `var flightLayer: some View` (Views/Album/AlbumDetailView+DockFlight.swift:125)
- `func updateWheelDock(midY: CGFloat)` (Views/Album/AlbumDetailView+DockFlight.swift:134)
- `var downloadStatuses: [TrackDownloadStatus]` (Views/Album/AlbumDetailView+Downloads.swift:11)
- `func removeAlbumDownloads()` (Views/Album/AlbumDetailView+Downloads.swift:20)
- `func beginAlbumDownload()` (Views/Album/AlbumDetailView+Downloads.swift:33)
- `func endAlbumDownload()` (Views/Album/AlbumDetailView+Downloads.swift:46)
- `func cancelAlbumDownload()` (Views/Album/AlbumDetailView+Downloads.swift:51)
- `func tracksDownload(_ song: Song) -> Bool` (Views/Album/AlbumDetailView+Downloads.swift:60)
- `func duplicateBadge(for song: Song, live: Bool = true) -> some View` (Views/Album/AlbumDetailView+Duplicates.swift:19)
- `var descriptionBlock: some View` (Views/Album/AlbumDetailView+Footer.swift:15)
- `func relatedRail(title: String, albums: [RelatedAlbum]) -> some View` (Views/Album/AlbumDetailView+Footer.swift:34)
- `func loadTallCover() async` (Views/Album/AlbumDetailView+Header.swift:11)
- `func header(light: Bool) -> some View` (Views/Album/AlbumDetailView+Header.swift:81)
- `var landed: Bool` (Views/Album/AlbumDetailView+LightPage.swift:9)
- `var showsList: Bool` (Views/Album/AlbumDetailView+LightPage.swift:15)
- `var showsLightPage: Bool` (Views/Album/AlbumDetailView+LightPage.swift:17)
- `func showListReady()` (Views/Album/AlbumDetailView+LightPage.swift:19)
- `var lightPage: some View` (Views/Album/AlbumDetailView+LightPage.swift:52)
- `var popularBlock: some View` (Views/Album/AlbumDetailView+Popular.swift:15)
- `func row(for song: Song, shown: SongShown?, dividerStyle: SongRow.DividerStyle, isActive: Bool = false, showSwipeTip: Bool = false, recordsFirstRow: Bool = false) -> some View` (Views/Album/AlbumDetailView+Row.swift:9)
- `func trailingReserve(for song: Song, shown: SongShown?) -> CGFloat` (Views/Album/AlbumDetailView+Row.swift:106)
- `func rowActions(for song: Song) -> some View` (Views/Album/AlbumDetailView+RowMenu.swift:16)
- `func rowMenuHost<Items: View, Glyph: View>(live: Bool, items: () -> Items, label: () -> Glyph) -> some View` (Views/Album/AlbumDetailView+RowMenu.swift:110)
- `func dotsMenu(for song: Song, live: Bool = true) -> some View` (Views/Album/AlbumDetailView+RowMenu.swift:128)
- `func songSection(_ section: AlbumSection, isFirstSection: Bool = false, isLastSection: Bool) -> some View` (Views/Album/AlbumDetailView+Sections.swift:16)
- `func sectionHeader(_ title: String) -> some View` (Views/Album/AlbumDetailView+Sections.swift:79)
- `func shownByID(_ rows: [Song]) -> [String: SongShown]` (Views/Album/AlbumDetailView+Sections.swift:117)
- `var discBackdrops: [(disc: Int, url: URL)]` (Views/Album/AlbumDetailView+SongList.swift:11)
- `var songList: some View` (Views/Album/AlbumDetailView+SongList.swift:21)
- `var fullDivider: some View` (Views/Album/AlbumDetailView+SongList.swift:127)
- `func subtitleLine(light: Bool) -> some View` (Views/Album/AlbumDetailView+Subtitle.swift:22)
- `func addAlbumToLibrary()` (Views/Album/AlbumDetailView+Wheel.swift:9)
- `var hasThirdButton: Bool` (Views/Album/AlbumDetailView+Wheel.swift:19)
- `var pillsRow: some View` (Views/Album/AlbumDetailView+Wheel.swift:23)
- `let album: Album` (Views/Album/AlbumDetailView.swift:15)
- `var rowAccessories` (Views/Album/AlbumDetailView.swift:16)
- `var drawGeneration` (Views/Album/AlbumDetailView.swift:18)
- `var drawGeneration: Int` (Views/Album/AlbumDetailView.swift:20)
- `var showQuality` (Views/Album/AlbumDetailView.swift:22)
- `var showArtists` (Views/Album/AlbumDetailView.swift:23)
- `var artistPage: String?` (Views/Album/AlbumDetailView.swift:24)
- `var onPlay: (() -> Void)?` (Views/Album/AlbumDetailView.swift:28)
- `var onShuffle: (() -> Void)?` (Views/Album/AlbumDetailView.swift:29)
- `var onPlayAfter: (() -> Void)?` (Views/Album/AlbumDetailView.swift:32)
- `var onSelectSong: ((Int) -> Void)?` (Views/Album/AlbumDetailView.swift:33)
- `var menuActions: [AlbumMenuAction]` (Views/Album/AlbumDetailView.swift:36)
- `var opensArtistPage: Bool` (Views/Album/AlbumDetailView.swift:37)
- `var artistTarget: ((String) -> AlbumArtistTarget)?` (Views/Album/AlbumDetailView.swift:38)
- `var onAddSongToPlaylist: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:41)
- `var onMoveSongToPlaylist: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:42)
- `var onDownloadSong: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:44)
- `var onEditSongTags: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:46)
- `var onShowSongInfo: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:48)
- `var onReportSong: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:49)
- `var onDeleteSong: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:52)
- `var onArchiveSong: ((Song) -> Bool)?` (Views/Album/AlbumDetailView.swift:57)
- `var onReorderSongs: (([String]) -> Void)?` (Views/Album/AlbumDetailView.swift:61)
- `var headerTrailing: AnyView?` (Views/Album/AlbumDetailView.swift:75)
- `var duplicateCopies: ((Song) -> [SongDuplicate])?` (Views/Album/AlbumDetailView.swift:81)
- `var onArchiveDuplicate: ((String) -> Bool)?` (Views/Album/AlbumDetailView.swift:85)
- `var deleteAlbumAction: AlbumMenuAction?` (Views/Album/AlbumDetailView.swift:89)
- `var onDeleteAlbumFromLibrary: (() -> Void)?` (Views/Album/AlbumDetailView.swift:95)
- `var activeSourceID: String?` (Views/Album/AlbumDetailView.swift:99)
- `var activeIsPlaying: Bool` (Views/Album/AlbumDetailView.swift:102)
- `var onDownloadAlbum: (() -> Void)?` (Views/Album/AlbumDetailView.swift:105)
- `var onCancelAlbumDownload: (() -> Void)?` (Views/Album/AlbumDetailView.swift:106)
- `var onAddAlbumToLibrary: (() -> Void)?` (Views/Album/AlbumDetailView.swift:109)
- `var onShareAlbum: (() -> Void)?` (Views/Album/AlbumDetailView.swift:112)
- `var editCart: AlbumEditCart?` (Views/Album/AlbumDetailView.swift:113)
- `var libraryPin: LibraryPin?` (Views/Album/AlbumDetailView.swift:114)
- `var moreByTitle: String?` (Views/Album/AlbumDetailView.swift:117)
- `var moreByAlbums: [RelatedAlbum]` (Views/Album/AlbumDetailView.swift:119)
- `var otherVersions: [RelatedAlbum]` (Views/Album/AlbumDetailView.swift:121)
- `var relatedDestination: ((RelatedAlbum) -> AnyView)?` (Views/Album/AlbumDetailView.swift:124)
- `var shownInPager` (Views/Album/AlbumDetailView.swift:126)
- `var pagerArrows` (Views/Album/AlbumDetailView.swift:129)
- `var wheelDocked` (Views/Album/AlbumDetailView.swift:130)
- `var dockLanded` (Views/Album/AlbumDetailView.swift:131)
- `var flightLive` (Views/Album/AlbumDetailView.swift:132)
- `var wheelFace` (Views/Album/AlbumDetailView.swift:133)
- `var dockFace` (Views/Album/AlbumDetailView.swift:134)
- `var flight: CGFloat` (Views/Album/AlbumDetailView.swift:135)
- `var homeRow` (Views/Album/AlbumDetailView.swift:136)
- `var dockFrames: [Int: CGRect]` (Views/Album/AlbumDetailView.swift:137)
- `var topBarBottom: CGFloat` (Views/Album/AlbumDetailView.swift:138)
- `var songs: [Song]` (Views/Album/AlbumDetailView.swift:142)
- `var discBackdropTops` (Views/Album/AlbumDetailView.swift:145)
- `var songPendingDeletion: Song?` (Views/Album/AlbumDetailView.swift:146)
- `var arrived` (Views/Album/AlbumDetailView.swift:147)
- `var tallURL: URL?` (Views/Album/AlbumDetailView.swift:148)
- `var wikiNote: String?` (Views/Album/AlbumDetailView.swift:149)
- `var modSettings` (Views/Album/AlbumDetailView.swift:150)
- `var listReady` (Views/Album/AlbumDetailView.swift:151)
- `var opensWithZoom` (Views/Album/AlbumDetailView.swift:152)
- `var builtBeforeOpen` (Views/Album/AlbumDetailView.swift:153)
- `var lightMatch` (Views/Album/AlbumDetailView.swift:154)
- `var downloadPhase: AlbumDownloadPhase?` (Views/Album/AlbumDetailView.swift:157)
- `var downloadTask: Task<Void, Never>?` (Views/Album/AlbumDetailView.swift:158)
- `var confirmRemoveDownload` (Views/Album/AlbumDetailView.swift:161)
- `var snapFlash` (Views/Album/AlbumDetailView.swift:165)
- `var popularSongs: [Song]?` (Views/Album/AlbumDetailView.swift:179)
- `var coverItems: [MediaItem]?` (Views/Album/AlbumDetailView.swift:180)
- `var marksFavorites: Bool` (Views/Album/AlbumDetailView.swift:181)
- `var playingBackdrop: URL?` (Views/Album/AlbumDetailView.swift:182)
- `init(album: Album, opensArtistPage: Bool = true, artistTarget: ((String) -> AlbumArtistTarget)? = nil, onPlay: (() -> Void)? = nil, onShuffle: (() -> Void)? = nil, onPlayAfter: (() -> Void)? = nil, onSelectSong: ((Int) -> Void)? = nil, menuActions: [AlbumMenuAction] = [], onAddSongToPlaylist: ((Song) -> Void)? = nil, onMoveSongToPlaylist: ((Song) -> Void)? = nil, onDownloadSong: ((Song) -> Void)? = nil, onEditSongTags: ((Song) -> Void)? = nil, onShowSongInfo: ((Song) -> Void)? = nil, onReportSong: ((Song) -> Void)? = nil, onDeleteSong: ((Song) -> Void)? = nil, onArchiveSong: ((Song) -> Bool)? = nil, onReorderSongs: (([String]) -> Void)? = nil, headerTrailing: AnyView? = nil, duplicateCopies: ((Song) -> [SongDuplicate])? = nil, onArchiveDuplicate: ((String) -> Bool)? = nil, deleteAlbumAction: AlbumMenuAction? = nil, onDeleteAlbumFromLibrary: (() -> Void)? = nil, activeSourceID: String? = nil, activeIsPlaying: Bool = true, onDownloadAlbum: (() -> Void)? = nil, onCancelAlbumDownload: (() -> Void)? = nil, onAddAlbumToLibrary: (() -> Void)? = nil, onShareAlbum: (() -> Void)? = nil, editCart: AlbumEditCart? = nil, libraryPin: LibraryPin? = nil, moreByTitle: String? = nil, moreByAlbums: [RelatedAlbum] = [], otherVersions: [RelatedAlbum] = [], relatedDestination: ((RelatedAlbum) -> AnyView)? = nil, popularSongs: [Song]? = nil, coverItems: [MediaItem]? = nil, marksFavorites: Bool = true, playingBackdrop: URL? = nil)` (Views/Album/AlbumDetailView.swift:184)
- `var isPlaylist: Bool` (Views/Album/AlbumDetailView.swift:266)
- `var rowsSwipe: Bool` (Views/Album/AlbumDetailView.swift:268)
- `var body: some View` (Views/Album/AlbumDetailView.swift:270)
- `var justAddedToLibrary` (Views/Album/AlbumDetailView.swift:361)

### AlbumDetailView.RelatedAlbum (struct)

Declared: `Views/Album/AlbumDetailView+Footer.swift:25`

Used by 2 files: `Views/Album/AlbumDetailView.swift` 6, `Views/Album/LocalAlbumView.swift` 6

Uses: AlbumDescription, AlbumPageLink, ArtworkView, Design, Design.Space, Design.TextSize, Palette, TileLabel, TrailingSwipeMarker.View

- `let id: String` (Views/Album/AlbumDetailView+Footer.swift:26)
- `let title: String` (Views/Album/AlbumDetailView+Footer.swift:27)
- `let artists: String` (Views/Album/AlbumDetailView+Footer.swift:28)
- `var artworkURL: URL?` (Views/Album/AlbumDetailView+Footer.swift:29)

### AlbumDetailView.SongDuplicate (struct)

Declared: `Views/Album/AlbumDetailView.swift:65`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumArtistTarget, AlbumBackdrop, AlbumDetailView.RelatedAlbum, AlbumDownloadPhase, AlbumDrawClock, AlbumEditCart, AlbumLightLayout, AlbumLightMatch, AlbumMenuAction, ArtworkView, Covers, DiscBackdropLayer, DiscBackdropTops, DockHomeRow, DownloadAccessoryIDs, LibraryPin, MediaItem, ModSettings, TrailingSwipeMarker.View, TransitionEndProbe

- `let sourceID: String` (Views/Album/AlbumDetailView.swift:66)
- `let albumTitle: String` (Views/Album/AlbumDetailView.swift:67)
- `var id: String` (Views/Album/AlbumDetailView.swift:68)

### AlbumDockFlight (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:148`

Used by 1 files: `Views/Album/AlbumDetailView+DockFlight.swift` 1

Uses: AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let homeRow: DockHomeRow` (Views/Album/AlbumRowDownloads.swift:149)
- `let slots: [Int]` (Views/Album/AlbumRowDownloads.swift:150)
- `let dockFrames: [Int: CGRect]` (Views/Album/AlbumRowDownloads.swift:151)
- `let target: CGFloat` (Views/Album/AlbumRowDownloads.swift:152)
- `let pillTitle: String?` (Views/Album/AlbumRowDownloads.swift:153)
- `let home: (Int, CGRect) -> CGPoint` (Views/Album/AlbumRowDownloads.swift:154)
- `let onSettled: (CGFloat) -> Void` (Views/Album/AlbumRowDownloads.swift:155)
- `let glyph: (Int) -> Glyph` (Views/Album/AlbumRowDownloads.swift:156)
- `init(homeRow: DockHomeRow, slots: [Int], dockFrames: [Int: CGRect], target: CGFloat, pillTitle: String?, home: (Int, CGRect) -> CGPoint, onSettled: (CGFloat) -> Void, glyph: (Int) -> Glyph)` (Views/Album/AlbumRowDownloads.swift:159)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:173)

### AlbumDockFlyer (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:95`

Used by: no other file.

Uses: AlbumDockFlight, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let from: CGPoint` (Views/Album/AlbumRowDownloads.swift:96)
- `let to: CGPoint` (Views/Album/AlbumRowDownloads.swift:97)
- `var progress: CGFloat` (Views/Album/AlbumRowDownloads.swift:98)
- `let title: String?` (Views/Album/AlbumRowDownloads.swift:99)
- `let glyph: () -> Glyph` (Views/Album/AlbumRowDownloads.swift:100)
- `nonisolated var animatableData: CGFloat` (Views/Album/AlbumRowDownloads.swift:102)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:130)

### AlbumDownloadControl (struct)

Declared: `Views/Album/AlbumActionMenu.swift:13`

Used by 2 files: `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumRowDownloads.swift` 1

Uses: AddToPlaylist, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolder, EmptiedFolderPrompt, LibraryPin, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let phase: AlbumDownloadPhase` (Views/Album/AlbumActionMenu.swift:14)
- `let fraction: Double` (Views/Album/AlbumActionMenu.swift:16)
- `let action: () -> Void` (Views/Album/AlbumActionMenu.swift:17)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:30)

### AlbumDownloadHost (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:10`

Used by 1 files: `Views/Album/AlbumDetailView+Wheel.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let songs: [Song]` (Views/Album/AlbumRowDownloads.swift:22)
- `let phase: AlbumDownloadPhase?` (Views/Album/AlbumRowDownloads.swift:23)
- `let onSettled: () -> Void` (Views/Album/AlbumRowDownloads.swift:24)
- `let action: (AlbumDownloadPhase) -> Void` (Views/Album/AlbumRowDownloads.swift:25)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:27)

### AlbumDownloadIcon (struct)

Declared: `Views/Album/LocalAlbumView.swift:665`

Used by 2 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditOpen, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumRemoval, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, DeluxeExtras, DeluxeFold, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryState, LocalAlbum, LocalAlbumPageModel, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineCopyHint, ShareKit, ShareText, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `static let side: CGFloat` (Views/Album/LocalAlbumView.swift:666)
- `let tracks: [MediaItem]` (Views/Album/LocalAlbumView.swift:667)
- `let label: String` (Views/Album/LocalAlbumView.swift:668)
- `var body: some View` (Views/Album/LocalAlbumView.swift:673)

### AlbumDrawClock (enum)

Declared: `Views/Album/AlbumDrawClock.swift:6`

Used by 7 files: `Debug/FrameHitchMeter.swift` 2, `Views/Album/AlbumDetailView+LightPage.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumDetailView.swift` 6, `Views/Album/AlbumSongRow.swift` 2, `Views/Album/AlbumZoomPush.swift` 4, `Views/Album/LocalAlbumView.swift` 4

Uses: AlbumLandingMeter, Covers, FrameHitchMeter, TouchLog, TrailingSwipeMarker.View

- `private(set) static var generation` (Views/Album/AlbumDrawClock.swift:10)
- `static func tileTapped(generation page: Int? = nil)` (Views/Album/AlbumDrawClock.swift:17)
- `static func cancel()` (Views/Album/AlbumDrawClock.swift:30)
- `static func listReady(generation page: Int)` (Views/Album/AlbumDrawClock.swift:35)
- `static func mark(_ part: String, generation page: Int)` (Views/Album/AlbumDrawClock.swift:41)
- `static func addRow(since started: CFAbsoluteTime, counted: Bool = true)` (Views/Album/AlbumDrawClock.swift:48)
- `static func addTitleMeasure(since started: CFAbsoluteTime)` (Views/Album/AlbumDrawClock.swift:54)
- `static func measureLanding(generation page: Int)` (Views/Album/AlbumDrawClock.swift:67)
- `static func countModelBuild() -> Int` (Views/Album/AlbumDrawClock.swift:72)
- `static func mark(_ part: String)` (Views/Album/AlbumDrawClock.swift:77)
- `static func watchCover(_ url: URL?, side: CGFloat, generation page: Int)` (Views/Album/AlbumDrawClock.swift:83)

### AlbumEditCart (struct)

Declared: `Views/Album/AlbumEditPieces.swift:3`

Used by 4 files: `Views/Album/AlbumDetailView+Wheel.swift` 1, `Views/Album/AlbumDetailView.swift` 2, `Views/Album/LocalAlbumView.swift` 1, `Views/Create/CreateView.swift` 1

Uses: AlbumMoveTarget, CoverEditButtons, Design, Design.Space, TrailingSwipeMarker.View

- `let onEdit: () -> Void` (Views/Album/AlbumEditPieces.swift:4)
- `let onArtwork: () -> Void` (Views/Album/AlbumEditPieces.swift:5)
- `var editingCover` (Views/Album/AlbumEditPieces.swift:6)
- `var onChoosePhoto: () -> Void` (Views/Album/AlbumEditPieces.swift:7)
- `var onPasteCover: () -> Void` (Views/Album/AlbumEditPieces.swift:8)
- `var reordering` (Views/Album/AlbumEditPieces.swift:9)
- `var onSave: () -> Void` (Views/Album/AlbumEditPieces.swift:10)
- `var onCancel: () -> Void` (Views/Album/AlbumEditPieces.swift:11)
- `var startsOnEditSide` (Views/Album/AlbumEditPieces.swift:12)
- `var onReorder: ([String]) -> Void` (Views/Album/AlbumEditPieces.swift:13)
- `var moveTargets: [AlbumMoveTarget]` (Views/Album/AlbumEditPieces.swift:14)
- `var onMoveSong: (Song, String) -> Void` (Views/Album/AlbumEditPieces.swift:15)
- `var onUpload: (() -> Void)?` (Views/Album/AlbumEditPieces.swift:16)
- `static func drop(onEdit: () -> Void, onUpload: () -> Void) -> AlbumEditCart` (Views/Album/AlbumEditPieces.swift:18)

### AlbumEditDot (struct)

Declared: `Views/Album/AlbumEditPanel.swift:294`

Used by: no other file.

Uses: AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, BottomChromeTop, BoxRowPlace, Covers, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, SearchService.Section, SettingsSongRow, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView

- `let action: () -> Void` (Views/Album/AlbumEditPanel.swift:295)
- `var body: some View` (Views/Album/AlbumEditPanel.swift:297)

### AlbumEditDotLayer (struct)

Declared: `Views/Album/AlbumEditPanel.swift:360`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumEditDot, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, BottomChromeTop, BoxRowPlace, Covers, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, SearchService.Section, SettingsSongRow, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView

- `let shown: Bool` (Views/Album/AlbumEditPanel.swift:361)
- `let onTap: () -> Void` (Views/Album/AlbumEditPanel.swift:362)
- `var body: some View` (Views/Album/AlbumEditPanel.swift:365)

### AlbumEditDraft (class)

Declared: `Views/Album/AlbumEditPanel.swift:42`; extended: `Views/Album/AlbumEditPanel.swift:310`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 3

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, BottomChromeTop, BoxRowPlace, Covers, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, SearchService.Section, SettingsSongRow, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView

- `let albumID: String` (Views/Album/AlbumEditPanel.swift:52)
- `private(set) var saved: Fields` (Views/Album/AlbumEditPanel.swift:53)
- `var fields: Fields` (Views/Album/AlbumEditPanel.swift:59)
- `init(album: LocalAlbum)` (Views/Album/AlbumEditPanel.swift:63)
- `var hasChanges: Bool` (Views/Album/AlbumEditPanel.swift:75)
- `var canUndo: Bool` (Views/Album/AlbumEditPanel.swift:76)
- `var canRedo: Bool` (Views/Album/AlbumEditPanel.swift:77)
- `var staying: [String]` (Views/Album/AlbumEditPanel.swift:78)
- `var leaving: [String]` (Views/Album/AlbumEditPanel.swift:79)
- `func undo()` (Views/Album/AlbumEditPanel.swift:81)
- `func redo()` (Views/Album/AlbumEditPanel.swift:87)
- `func setOrder(_ ids: [String])` (Views/Album/AlbumEditPanel.swift:93)
- `func send(_ songID: String, to albumID: String?)` (Views/Album/AlbumEditPanel.swift:99)
- `func save()` (Views/Album/AlbumEditPanel.swift:103)
- `static func moveTargets(excluding albumID: String) -> [AlbumMoveTarget]` (Views/Album/AlbumEditPanel.swift:311)

### AlbumEditDraft.Fields (struct)

Declared: `Views/Album/AlbumEditPanel.swift:43`

Used by: no other file.

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, BottomChromeTop, BoxRowPlace, Covers, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, SearchService.Section, SettingsSongRow, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView

- `var title` (Views/Album/AlbumEditPanel.swift:44)
- `var artist` (Views/Album/AlbumEditPanel.swift:45)
- `var genre` (Views/Album/AlbumEditPanel.swift:46)
- `var year` (Views/Album/AlbumEditPanel.swift:47)
- `var order: [String]` (Views/Album/AlbumEditPanel.swift:48)
- `var moves: [String: String]` (Views/Album/AlbumEditPanel.swift:49)

### AlbumEditOpen (enum)

Declared: `Views/Album/AlbumEditOpen.swift:4`

Used by 2 files: `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/LocalAlbumView.swift` 1

Uses: LibraryJump, LocalAlbum

- `static func open(_ album: LocalAlbum)` (Views/Album/AlbumEditOpen.swift:7)
- `static func take(_ id: String) -> Bool` (Views/Album/AlbumEditOpen.swift:12)

### AlbumEditPanel (struct)

Declared: `Views/Album/AlbumEditPanel.swift:183`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEdits, AlbumMoveTarget, AlbumPresentation, BottomChromeTop, BoxRowPlace, Covers, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, SearchService.Section, SettingsSongRow, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView

- `let draft: AlbumEditDraft` (Views/Album/AlbumEditPanel.swift:184)
- `var onReset: () -> Void` (Views/Album/AlbumEditPanel.swift:185)
- `var body: some View` (Views/Album/AlbumEditPanel.swift:194)

### AlbumEditPanel.Tab (enum)

Declared: `Views/Album/AlbumEditPanel.swift:187`

Used by 2 files: `App/ContentView.swift` 2, `Views/Shared/HandIcons.swift` 1

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEdits, AlbumMoveTarget, AlbumPresentation, BottomChromeTop, BoxRowPlace, Covers, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, SearchService.Section, SettingsSongRow, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView

Cases: info, trim

### AlbumEdits (enum)

Declared: `Views/Album/AlbumEditPanel.swift:7`

Used by 2 files: `Views/Album/LocalAlbumView.swift` 3, `Views/Album/TagEditorPopoverView.swift` 3

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumMoveTarget, AlbumPresentation, BottomChromeTop, BoxRowPlace, Covers, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, SearchService.Section, SettingsSongRow, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView

- `static func storeCover(albumTitle: String, disc: Int, _ makeData: () async -> Data?) async -> URL?` (Views/Album/AlbumEditPanel.swift:8)
- `static func pastedCover() -> (() async -> Data?)?` (Views/Album/AlbumEditPanel.swift:14)
- `static func applyCover(_ file: URL, to album: LocalAlbum)` (Views/Album/AlbumEditPanel.swift:19)
- `static func resetTags(of album: LocalAlbum)` (Views/Album/AlbumEditPanel.swift:31)

### AlbumLandingMeter (class)

Declared: `Views/Album/AlbumDrawClock.swift:95`

Used by: no other file.

Uses: AlbumDrawClock, Covers, FrameHitchMeter, TouchLog, TrailingSwipeMarker.View

- `static let shared` (Views/Album/AlbumDrawClock.swift:96)
- `func start()` (Views/Album/AlbumDrawClock.swift:105)

### AlbumLightLayout (enum)

Declared: `Views/Album/AlbumLight.swift:5`

Used by 2 files: `Views/Album/AlbumDetailView+LightPage.swift` 7, `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumLightMatch, AlbumRowRule, AlbumRowRule.RuleView, Design, TouchLog, TouchlessRepresentable, TouchlessView, TransitionEndProbe, Work

- `static let space` (Views/Album/AlbumLight.swift:6)
- `static let ruleLeading: CGFloat` (Views/Album/AlbumLight.swift:7)
- `static let ruleTrailing: CGFloat` (Views/Album/AlbumLight.swift:8)
- `static let rowPitch: CGFloat` (Views/Album/AlbumLight.swift:9)
- `private(set) static var top: CGFloat` (Views/Album/AlbumLight.swift:15)
- `private(set) static var gap: CGFloat` (Views/Album/AlbumLight.swift:16)
- `private(set) static var minHeader: CGFloat` (Views/Album/AlbumLight.swift:17)
- `static func rowBudget(height: CGFloat) -> Int` (Views/Album/AlbumLight.swift:19)
- `static func correct(top dTop: CGFloat, gap dGap: CGFloat?, headerHeight: CGFloat)` (Views/Album/AlbumLight.swift:23)

### AlbumLightMatch (class)

Declared: `Views/Album/AlbumLight.swift:42`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumLightLayout, AlbumRowRule, AlbumRowRule.RuleView, Design, TouchLog, TouchlessRepresentable, TouchlessView, TransitionEndProbe, Work

- `var pageGlobalY: CGFloat` (Views/Album/AlbumLight.swift:43)
- `func recordLight(header: CGRect)` (Views/Album/AlbumLight.swift:50)
- `func recordLight(firstRow: CGFloat)` (Views/Album/AlbumLight.swift:54)
- `func recordList(header: CGRect)` (Views/Album/AlbumLight.swift:58)
- `func recordList(firstRow: CGFloat)` (Views/Album/AlbumLight.swift:64)

### AlbumMenuAction (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:150`

Used by 7 files: `Views/Album/AlbumDetailView.swift` 4, `Views/Album/LocalAlbumView.swift` 5, `Views/Album/OnlineAlbumView.swift` 5, `Views/Create/CreateView.swift` 2, `Views/Library/OnlinePlaylistView.swift` 4, `Views/Library/PlaylistsView.swift` 3, `Views/Library/SongListPage.swift` 3

Uses: AlbumDescription, AlbumQuality, DescriptionText, Design, Design.Space, Design.TextSize, LosslessGlyph, MusicBackend, Palette, PlayingMark, QualityPopover, TrailingSwipeMarker.View

- `let id: String` (Views/Album/AlbumDetailPieces.swift:151)
- `let title: String` (Views/Album/AlbumDetailPieces.swift:152)
- `let icon: String` (Views/Album/AlbumDetailPieces.swift:153)
- `var role: ButtonRole?` (Views/Album/AlbumDetailPieces.swift:154)
- `let action: () -> Void` (Views/Album/AlbumDetailPieces.swift:155)
- `init(id: String? = nil, title: String, icon: String, role: ButtonRole? = nil, action: () -> Void)` (Views/Album/AlbumDetailPieces.swift:157)

### AlbumMergerView (struct)

Declared: `Views/Album/AlbumMergerView.swift:7`

Used by 1 files: `Views/QueueTab/QueueFileRows.swift` 1

Uses: AlbumMergeSuggestions, ArtworkView, DatabaseStore, DatabaseStore.MergeRecord, Design, Design.List, Design.Space, LibraryState, LocalAlbum, ModSettings, SearchService.Section, TrailingSwipeMarker.View

- `var sourceAlbum: LocalAlbum?` (Views/Album/AlbumMergerView.swift:8)
- `var showsCancelButton` (Views/Album/AlbumMergerView.swift:9)
- `var dismissAfterMerge` (Views/Album/AlbumMergerView.swift:10)
- `var fitsSheet` (Views/Album/AlbumMergerView.swift:11)
- `var body: some View` (Views/Album/AlbumMergerView.swift:101)

### AlbumMoveTarget (struct)

Declared: `Views/Album/AlbumEditPieces.swift:23`

Used by 1 files: `Views/Album/AlbumEditPanel.swift` 2

Uses: AlbumEditCart, CoverEditButtons, Design, Design.Space, TrailingSwipeMarker.View

- `let id: String` (Views/Album/AlbumEditPieces.swift:24)
- `let title: String` (Views/Album/AlbumEditPieces.swift:25)

### AlbumOpenClock (enum)

Declared: `Views/Album/AlbumZoomPush.swift:6`

Used by 1 files: `Views/Album/AlbumPageHost.swift` 4

Uses: AlbumBackdropBlur, AlbumDrawClock, AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageHost, AlbumPageNavigator, AlbumPageRetirement, AlbumVersionsPage, AlbumZoomGrid, ArtworkView, Covers, FrameHitchMeter, LaunchProbe, LocalAlbum, TouchLog, TouchlessController, TouchlessControllerRepresentable, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, ZoomCoverGrow, ZoomCoverHost

- `static var downAt: CFAbsoluteTime` (Views/Album/AlbumZoomPush.swift:7)
- `static var tapAt: CFAbsoluteTime` (Views/Album/AlbumZoomPush.swift:8)
- `static var willAppearAt: CFAbsoluteTime` (Views/Album/AlbumZoomPush.swift:9)
- `static var zoomSourceAt: CFAbsoluteTime` (Views/Album/AlbumZoomPush.swift:10)
- `static var active` (Views/Album/AlbumZoomPush.swift:11)
- `static func ms(_ from: CFAbsoluteTime, _ to: CFAbsoluteTime = CFAbsoluteTimeGetCurrent()) -> String` (Views/Album/AlbumZoomPush.swift:13)
- `static func tapped()` (Views/Album/AlbumZoomPush.swift:17)
- `static func willAppear()` (Views/Album/AlbumZoomPush.swift:24)
- `static func zoomSource()` (Views/Album/AlbumZoomPush.swift:31)
- `static func finished()` (Views/Album/AlbumZoomPush.swift:42)

### AlbumPageActivity (class)

Declared: `Views/Album/AlbumPageHost.swift:5`

Used by 3 files: `Views/Album/AlbumPageLink.swift` 1, `Views/Album/AlbumZoomPush.swift` 1, `Views/Album/LocalAlbumView.swift` 2

Uses: AlbumOpenClock, AlbumPageHost, AlbumPageRetirement, HorizontalPageSwipe, HorizontalPageSwipe.LostSwipeLoggingPan, TouchLog

- `private(set) var isShown` (Views/Album/AlbumPageHost.swift:6)
- `var onResume: (() -> Void)?` (Views/Album/AlbumPageHost.swift:7)
- `func pause()` (Views/Album/AlbumPageHost.swift:9)
- `func resume()` (Views/Album/AlbumPageHost.swift:13)

### AlbumPageCloser (struct)

Declared: `Views/Album/AlbumPageLink.swift:3`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 2

Uses: AlbumPageActivity, AlbumPageDestination, AlbumPageDismiss, AlbumPageDismissAction, AlbumPageLink, AlbumPageNavigator, TrailingSwipeMarker.View

- `let close: () -> Void` (Views/Album/AlbumPageLink.swift:4)
- `var follow: ((CGSize) -> Void)?` (Views/Album/AlbumPageLink.swift:5)
- `var release: ((Bool) -> Void)?` (Views/Album/AlbumPageLink.swift:6)

### AlbumPageDestination (struct)

Declared: `Views/Album/AlbumPageLink.swift:54`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 1

Uses: AlbumPageActivity, AlbumPageCloser, AlbumPageDismiss, AlbumPageDismissAction, AlbumPageLink, AlbumPageNavigator, TrailingSwipeMarker.View

- `var item: Item?` (Views/Album/AlbumPageLink.swift:55)
- `let page: (Item) -> Page` (Views/Album/AlbumPageLink.swift:56)
- `func body(content: Content) -> some View` (Views/Album/AlbumPageLink.swift:59)

### AlbumPageDismiss (struct)

Declared: `Views/Album/AlbumPageLink.swift:18`

Used by 2 files: `Views/Album/LocalAlbumView.swift` 1, `Views/Search/SearchView.swift` 1

Uses: AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageDismissAction, AlbumPageLink, AlbumPageNavigator, TrailingSwipeMarker.View

- `var wrappedValue: AlbumPageDismissAction` (Views/Album/AlbumPageLink.swift:22)

### AlbumPageDismissAction (struct)

Declared: `Views/Album/AlbumPageLink.swift:25`

Used by: no other file.

Uses: AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageDismiss, AlbumPageLink, AlbumPageNavigator, TrailingSwipeMarker.View

- `let dismiss: DismissAction` (Views/Album/AlbumPageLink.swift:26)
- `let closer: AlbumPageCloser?` (Views/Album/AlbumPageLink.swift:27)
- `func callAsFunction()` (Views/Album/AlbumPageLink.swift:29)
- `var follows: Bool` (Views/Album/AlbumPageLink.swift:33)
- `func follow(_ moved: CGSize)` (Views/Album/AlbumPageLink.swift:35)
- `func release(closes: Bool)` (Views/Album/AlbumPageLink.swift:37)

### AlbumPageHost (class)

Declared: `Views/Album/AlbumPageHost.swift:122`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 8

Uses: AlbumOpenClock, AlbumPageActivity, AlbumPageRetirement, HorizontalPageSwipe, HorizontalPageSwipe.LostSwipeLoggingPan, TouchLog

- `var name` (Views/Album/AlbumPageHost.swift:126)
- `var drawGeneration` (Views/Album/AlbumPageHost.swift:127)
- `var activity: AlbumPageActivity?` (Views/Album/AlbumPageHost.swift:128)
- `var onClosed: ((AlbumPageHost) -> Void)?` (Views/Album/AlbumPageHost.swift:129)
- `static func insetsInStack(_ nav: UINavigationController) -> UIEdgeInsets` (Views/Album/AlbumPageHost.swift:136)
- `func layOutBehind(_ nav: UINavigationController)` (Views/Album/AlbumPageHost.swift:167)
- `func prepareReopen()` (Views/Album/AlbumPageHost.swift:186)
- `override func viewDidLoad()` (Views/Album/AlbumPageHost.swift:210)
- `override func viewWillAppear(_ animated: Bool)` (Views/Album/AlbumPageHost.swift:215)
- `override func viewIsAppearing(_ animated: Bool)` (Views/Album/AlbumPageHost.swift:250)
- `override func viewSafeAreaInsetsDidChange()` (Views/Album/AlbumPageHost.swift:260)
- `override func viewWillLayoutSubviews()` (Views/Album/AlbumPageHost.swift:266)
- `override func viewDidLayoutSubviews()` (Views/Album/AlbumPageHost.swift:275)
- `override func viewDidAppear(_ animated: Bool)` (Views/Album/AlbumPageHost.swift:287)
- `override func viewDidDisappear(_ animated: Bool)` (Views/Album/AlbumPageHost.swift:305)
- `override func viewWillDisappear(_ animated: Bool)` (Views/Album/AlbumPageHost.swift:313)

### AlbumPageLink (struct)

Declared: `Views/Album/AlbumPageLink.swift:40`

Used by 1 files: `Views/Album/AlbumDetailView+Footer.swift` 1

Uses: AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageDismiss, AlbumPageDismissAction, AlbumPageNavigator, TrailingSwipeMarker.View

- `let destination: () -> Destination` (Views/Album/AlbumPageLink.swift:41)
- `let label: () -> Label` (Views/Album/AlbumPageLink.swift:42)
- `var body: some View` (Views/Album/AlbumPageLink.swift:45)

### AlbumPageNavigator (struct)

Declared: `Views/Album/AlbumZoomPush.swift:250`

Used by 1 files: `Views/Album/AlbumPageLink.swift` 1

Uses: AlbumBackdropBlur, AlbumDrawClock, AlbumOpenClock, AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageHost, AlbumPageRetirement, AlbumVersionsPage, AlbumZoomGrid, ArtworkView, Covers, FrameHitchMeter, LaunchProbe, LocalAlbum, TouchLog, TouchlessController, TouchlessControllerRepresentable, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, ZoomCoverGrow, ZoomCoverHost

- `weak var nav: UINavigationController?` (Views/Album/AlbumZoomPush.swift:251)
- `func push<Page: View>(_ page: Page, zoomSource: (() -> UIView?)? = nil)` (Views/Album/AlbumZoomPush.swift:253)
- `func push(_ host: AlbumPageHost)` (Views/Album/AlbumZoomPush.swift:257)
- `func makeHost<Page: View>(_ page: Page, name: String = "", zoomSource: (() -> UIView?)? = nil) -> AlbumPageHost` (Views/Album/AlbumZoomPush.swift:269)

### AlbumPageRetirement (class)

Declared: `Views/Album/AlbumPageHost.swift:21`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 5

Uses: AlbumOpenClock, AlbumPageActivity, AlbumPageHost, HorizontalPageSwipe, HorizontalPageSwipe.LostSwipeLoggingPan, TouchLog

- `static let shared` (Views/Album/AlbumPageHost.swift:22)
- `func follow(_ nav: UINavigationController)` (Views/Album/AlbumPageHost.swift:33)
- `func noteActivity()` (Views/Album/AlbumPageHost.swift:42)
- `func retire(_ page: UIViewController)` (Views/Album/AlbumPageHost.swift:46)

### AlbumPresentation (enum)

Declared: `Views/Album/AlbumPresentation.swift:6`

Used by 13 files: `Backend/State/LibraryStateLists.swift` 1, `Debug/LaunchHooks.swift` 2, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumEditPanel.swift` 2, `Views/Album/LocalAlbumView.swift` 4, `Views/Album/OnlineAlbumView.swift` 3, `Views/Artist/LocalArtistSections.swift` 1, `Views/Create/CreateView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/SongListPage.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 1, `Views/Search/SearchView+Library.swift` 1

Uses: DownloadPlan, MediaItem, SongLength, SongVideoPairs, TrackerRules

- `static func makeSong(from track: MediaItem, index: Int, albumArtists: String? = nil) -> Song` (Views/Album/AlbumPresentation.swift:7)
- `static func canonicalOrder(_ tracks: [MediaItem]) -> [MediaItem]` (Views/Album/AlbumPresentation.swift:86)
- `static func makeAlbum(title: String, artists: String, artworkURL: URL?, tracks: [MediaItem], deluxeExtras: [MediaItem] = [], placeholderCount: Int? = nil, fallbackGenreYear: String? = nil) -> Album` (Views/Album/AlbumPresentation.swift:107)
- `static func makePlaylistAlbum(name: String, curator: String = "By You", artworkURL: URL?, tracks: [MediaItem]) -> Album` (Views/Album/AlbumPresentation.swift:153)

### AlbumRowDownload (enum)

Declared: `Views/Album/AlbumRowDownloads.swift:4`

Used by 1 files: `Views/Album/AlbumDetailView+Downloads.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `static func statuses(_ songs: [Song]) -> [TrackDownloadStatus]` (Views/Album/AlbumRowDownloads.swift:5)

### AlbumRowRule (struct)

Declared: `Views/Album/AlbumLight.swift:89`

Used by 4 files: `Views/Album/AlbumDetailView+LightPage.swift` 1, `Views/Album/AlbumDetailView+Popular.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumDetailView+SongList.swift` 1

Uses: AlbumLightLayout, AlbumLightMatch, Design, TouchLog, TouchlessRepresentable, TouchlessView, TransitionEndProbe, Work

- `static let color` (Views/Album/AlbumLight.swift:90)
- `func makeUIView(context: Context) -> RuleView` (Views/Album/AlbumLight.swift:92)
- `func updateUIView(_ view: RuleView, context: Context)` (Views/Album/AlbumLight.swift:93)

### AlbumRowRule.RuleView (class)

Declared: `Views/Album/AlbumLight.swift:95`

Used by: no other file.

Uses: AlbumLightLayout, AlbumLightMatch, Design, TouchLog, TouchlessRepresentable, TouchlessView, TransitionEndProbe, Work

- `override var frame: CGRect` (Views/Album/AlbumLight.swift:98)
- `override var center: CGPoint` (Views/Album/AlbumLight.swift:102)
- `override init(frame: CGRect)` (Views/Album/AlbumLight.swift:106)
- `required init?(coder: NSCoder)` (Views/Album/AlbumLight.swift:112)
- `override func didMoveToWindow()` (Views/Album/AlbumLight.swift:114)
- `override func layoutSubviews()` (Views/Album/AlbumLight.swift:119)

### AlbumVersionsPage (struct)

Declared: `Views/Album/LocalAlbumView.swift:724`

Used by 3 files: `App/ContentView.swift` 1, `Views/Album/AlbumZoomPush.swift` 1, `Views/Album/OnlineAlbumView.swift` 1

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditOpen, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumRemoval, AlbumVersions, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, DeluxeExtras, DeluxeFold, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryState, LocalAlbum, LocalAlbumPageModel, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineCopyHint, ShareKit, ShareText, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `let album: LocalAlbum` (Views/Album/LocalAlbumView.swift:725)
- `init(album: LocalAlbum)` (Views/Album/LocalAlbumView.swift:732)
- `var body: some View` (Views/Album/LocalAlbumView.swift:745)

### AlbumZoomGrid (class)

Declared: `Views/Album/AlbumZoomPush.swift:49`

Used by 7 files: `Views/Create/CreateView.swift` 1, `Views/Library/LibraryHome.swift` 4, `Views/Library/LibraryListsView.swift` 2, `Views/Library/LibraryView.swift` 2, `Views/Search/SearchView.swift` 1, `Views/Social/SocialZoom.swift` 1, `Views/Trackers/HomeExploreView.swift` 2

Uses: AlbumBackdropBlur, AlbumDrawClock, AlbumOpenClock, AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageHost, AlbumPageNavigator, AlbumPageRetirement, AlbumVersionsPage, ArtworkView, Covers, FrameHitchMeter, LaunchProbe, LocalAlbum, TouchLog, TouchlessController, TouchlessControllerRepresentable, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, ZoomCoverGrow, ZoomCoverHost

- `func open(_ album: LocalAlbum)` (Views/Album/AlbumZoomPush.swift:134)
- `func open<Page: View>(id: String, title: String, page: Page, onClosed: (() -> Void)? = nil) -> Bool` (Views/Album/AlbumZoomPush.swift:164)
- `var canCover: Bool` (Views/Album/AlbumZoomPush.swift:181)
- `func cover<Page: View>( id: String, page: Page, onClosing: (() -> Void)? = nil, onClosed: () -> Void ) -> Bool` (Views/Album/AlbumZoomPush.swift:184)

### BottomChromeTop (class)

Declared: `Views/Album/AlbumEditPanel.swift:323`

Used by: no other file.

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, BoxRowPlace, Covers, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, SearchService.Section, SettingsSongRow, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView

- `var gap: CGFloat` (Views/Album/AlbumEditPanel.swift:324)
- `func attach(_ tabs: UITabBarController)` (Views/Album/AlbumEditPanel.swift:328)
- `func stop()` (Views/Album/AlbumEditPanel.swift:337)

### CircleActionButton (struct)

Declared: `Views/Album/AlbumActionRow.swift:135`

Used by 1 files: `Views/Album/AlbumDetailView+Wheel.swift` 5

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let icon: String` (Views/Album/AlbumActionRow.swift:136)
- `let action: () -> Void` (Views/Album/AlbumActionRow.swift:137)
- `var body: some View` (Views/Album/AlbumActionRow.swift:138)

### CoverEditButtons (struct)

Declared: `Views/Album/AlbumEditPieces.swift:28`

Used by 1 files: `Views/Album/AlbumDetailView+Header.swift` 1

Uses: AlbumEditCart, AlbumMoveTarget, Design, Design.Space, TrailingSwipeMarker.View

- `let onChoosePhoto: () -> Void` (Views/Album/AlbumEditPieces.swift:29)
- `let onPaste: () -> Void` (Views/Album/AlbumEditPieces.swift:30)
- `let onClose: () -> Void` (Views/Album/AlbumEditPieces.swift:31)
- `var body: some View` (Views/Album/AlbumEditPieces.swift:33)

### DeleteFromLibraryLabel (struct)

Declared: `Views/Album/AlbumActionMenu.swift:237`

Used by 1 files: `Views/Album/AlbumDetailView+AlbumMenu.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolder, EmptiedFolderPrompt, LibraryPin, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `var body: some View` (Views/Album/AlbumActionMenu.swift:238)

### DeluxeExtras (struct)

Declared: `Views/Album/LocalAlbumView.swift:267`

Used by: no other file.

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditOpen, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumRemoval, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, DeluxeFold, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryState, LocalAlbum, LocalAlbumPageModel, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineCopyHint, ShareKit, ShareText, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `let album: LocalAlbum` (Views/Album/LocalAlbumView.swift:268)
- `let ids: [String]` (Views/Album/LocalAlbumView.swift:269)

### DiscBackdropLayer (struct)

Declared: `Views/Album/AlbumBackdrop.swift:8`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumBackdrop, AlbumBackdropBlur, CoverPicture, Covers, Design, DiscBackdropTops, Palette, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let url: URL` (Views/Album/AlbumBackdrop.swift:9)
- `let disc: Int` (Views/Album/AlbumBackdrop.swift:10)
- `let tops: DiscBackdropTops` (Views/Album/AlbumBackdrop.swift:11)
- `var body: some View` (Views/Album/AlbumBackdrop.swift:14)

### DiscBackdropTops (class)

Declared: `Views/Album/AlbumBackdrop.swift:34`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumBackdrop, AlbumBackdropBlur, CoverPicture, Covers, Design, DiscBackdropLayer, Palette, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var tops: [Int: CGFloat]` (Views/Album/AlbumBackdrop.swift:35)

### DockHomeRow (class)

Declared: `Views/Album/AlbumRowDownloads.swift:79`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `var rect: CGRect` (Views/Album/AlbumRowDownloads.swift:80)

### DockedDownloadButton (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:44`

Used by 1 files: `Views/Album/AlbumDetailView+DockFlight.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let songs: [Song]` (Views/Album/AlbumRowDownloads.swift:45)
- `let phase: AlbumDownloadPhase?` (Views/Album/AlbumRowDownloads.swift:46)
- `let onSettled: () -> Void` (Views/Album/AlbumRowDownloads.swift:47)
- `let action: (AlbumDownloadPhase) -> Void` (Views/Album/AlbumRowDownloads.swift:48)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:50)
- `static func symbol(_ phase: AlbumDownloadPhase) -> String` (Views/Album/AlbumRowDownloads.swift:59)

### DockedDownloadGlyph (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:68`

Used by 1 files: `Views/Album/AlbumDetailView+DockFlight.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let songs: [Song]` (Views/Album/AlbumRowDownloads.swift:69)
- `let phase: AlbumDownloadPhase?` (Views/Album/AlbumRowDownloads.swift:70)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:72)

### DownloadMenuSymbol (enum)

Declared: `Views/Album/AlbumActionMenu.swift:3`

Used by 8 files: `Views/Album/AlbumDetailView+AlbumMenu.swift` 1, `Views/Album/AlbumDetailView+RowMenu.swift` 1, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/History/HistoryMapView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Shared/NativeDotsMenu.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, DeleteFromLibraryLabel, Design, Design.Control, DownloadRing, DownloadedTrackDisc, EmptiedFolder, EmptiedFolderPrompt, LibraryPin, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `static let name` (Views/Album/AlbumActionMenu.swift:4)

### DownloadRing (struct)

Declared: `Views/Album/AlbumActionMenu.swift:146`

Used by 3 files: `Views/Album/LocalAlbumView.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/QueueTab/QueueTabView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadedTrackDisc, EmptiedFolder, EmptiedFolderPrompt, LibraryPin, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let progress: Double` (Views/Album/AlbumActionMenu.swift:147)
- `let diameter: CGFloat` (Views/Album/AlbumActionMenu.swift:148)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:150)

### DownloadedTrackDisc (struct)

Declared: `Views/Album/AlbumActionMenu.swift:168`

Used by 1 files: `Views/Album/AlbumRowDownloads.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, EmptiedFolder, EmptiedFolderPrompt, LibraryPin, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `var body: some View` (Views/Album/AlbumActionMenu.swift:169)

### EmptiedFolderPrompt (class)

Declared: `Views/Album/AlbumActionMenu.swift:187`

Used by 4 files: `Backend/Downloads/OwnCopies.swift` 1, `Backend/Duplicates/DuplicateLibrary.swift` 1, `Backend/State/LibraryStateFiles.swift` 1, `Views/Album/LocalAlbumView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolder, LibraryPin, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `static let shared` (Views/Album/AlbumActionMenu.swift:188)
- `private(set) var pending: [EmptiedFolder]` (Views/Album/AlbumActionMenu.swift:190)
- `func offer(_ folders: [EmptiedFolder])` (Views/Album/AlbumActionMenu.swift:192)
- `func offer(_ folder: EmptiedFolder?)` (Views/Album/AlbumActionMenu.swift:196)
- `func resolveFirst()` (Views/Album/AlbumActionMenu.swift:200)

### EqualizerBars (struct)

Declared: `Views/Album/AlbumSongRow.swift:278`

Used by 2 files: `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/Shared/StatsLook.swift` 2

Uses: AlbumDrawClock, ArtworkView, Design, Design.Line, Design.Space, Design.TextSize, ExplicitBadge, LoadingRingView, LoudnessBars, ModSettings, MusicBackend, Palette, SongFooter, SongLoading, SongLoudness, SongRow, SongRow.DividerStyle, SongShown, TrackSwipeTip, TrailingSwipeMarker.View

- `let playing: Bool` (Views/Album/AlbumSongRow.swift:279)
- `var body: some View` (Views/Album/AlbumSongRow.swift:283)

### EraActionRow (struct)

Declared: `Views/Album/AlbumActionRow.swift:49`

Used by 2 files: `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let items: [MediaItem]` (Views/Album/AlbumActionRow.swift:50)
- `let downloadItems: [MediaItem]` (Views/Album/AlbumActionRow.swift:51)
- `let onDownload: () -> Void` (Views/Album/AlbumActionRow.swift:52)
- `var body: some View` (Views/Album/AlbumActionRow.swift:55)

### HeaderArtToy (struct)

Declared: `Views/Album/HeaderArtToy.swift:3`

Used by 1 files: `Views/Album/AlbumDetailView+Header.swift` 1

Uses: ArtToy, TrailingSwipeMarker.View

- `let enabled: Bool` (Views/Album/HeaderArtToy.swift:4)
- `func body(content: Content) -> some View` (Views/Album/HeaderArtToy.swift:12)

### LazyMenuItems (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:201`

Used by 4 files: `Views/Album/AlbumDetailView+AlbumMenu.swift` 1, `Views/Album/AlbumDetailView+Popular.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumDetailView+RowMenu.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let build: () -> Content` (Views/Album/AlbumRowDownloads.swift:202)
- `init(build: () -> Content)` (Views/Album/AlbumRowDownloads.swift:204)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:208)

### ListActionSection (struct)

Declared: `Views/Album/AlbumActionRow.swift:81`; extended: `Views/Album/AlbumActionRow.swift:121`, `Views/Album/AlbumActionRow.swift:128`

Used by 14 files: `Debug/CornersView.swift` 1, `Debug/FreezeLog.swift` 1, `Debug/ScreenPictureSections.swift` 1, `Views/Album/AlbumEditPanel.swift` 1, `Views/Album/TagEditorPopoverView.swift` 2, `Views/History/LibraryChangesView.swift` 1, `Views/History/PlaylistHistoryView.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Lyrics/AttachLyricsSheet.swift` 3, `Views/Settings/BackendSettingsView.swift` 3, `Views/Settings/DirectoryListingView.swift` 1, `Views/Settings/ImportLibraryView.swift` 3, `Views/Settings/ModulesView.swift` 2, `Views/Settings/TrimManagerView.swift` 1

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `var header: String?` (Views/Album/AlbumActionRow.swift:82)
- `let content: () -> Content` (Views/Album/AlbumActionRow.swift:83)
- `let footer: () -> Footer` (Views/Album/AlbumActionRow.swift:84)
- `init(header: String? = nil, content: () -> Content, footer: () -> Footer)` (Views/Album/AlbumActionRow.swift:86)
- `var body: some View` (Views/Album/AlbumActionRow.swift:94)
- `init(header: String? = nil, footer: String?, content: () -> Content)` (Views/Album/AlbumActionRow.swift:122)
- `init(header: String? = nil, content: () -> Content)` (Views/Album/AlbumActionRow.swift:129)

### ListBoxGap (enum)

Declared: `Views/Album/AlbumActionRow.swift:111`

Used by: no other file.

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `static let points: CGFloat` (Views/Album/AlbumActionRow.swift:112)

### LocalAlbumMenu (struct)

Declared: `Views/Album/AlbumActionMenu.swift:252`

Used by 2 files: `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolder, EmptiedFolderPrompt, LibraryPin, LibraryState, LocalAlbum, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let album: LocalAlbum` (Views/Album/AlbumActionMenu.swift:253)
- `let onAddToPlaylist: ([MediaItem]) -> Void` (Views/Album/AlbumActionMenu.swift:254)
- `let onDelete: (LocalAlbum) -> Void` (Views/Album/AlbumActionMenu.swift:255)
- `var managesPins` (Views/Album/AlbumActionMenu.swift:256)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:265)

### LocalAlbumPageModel (class)

Declared: `Views/Album/LocalAlbumView.swift:14`

Used by: no other file.

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditOpen, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumRemoval, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, DeluxeExtras, DeluxeFold, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineCopyHint, ShareKit, ShareText, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `private(set) var snapshot: Snapshot` (Views/Album/LocalAlbumView.swift:33)
- `private(set) var deletable: AlbumRemoval?` (Views/Album/LocalAlbumView.swift:34)
- `private(set) var tracksRevision` (Views/Album/LocalAlbumView.swift:35)
- `private(set) var album: LocalAlbum` (Views/Album/LocalAlbumView.swift:36)
- `let drawGeneration` (Views/Album/LocalAlbumView.swift:48)
- `let drawGeneration` (Views/Album/LocalAlbumView.swift:50)
- `init(album: LocalAlbum, onlyTracks: Set<String>? = nil, deluxe: DeluxeExtras? = nil)` (Views/Album/LocalAlbumView.swift:53)
- `func follow(_ pageActivity: AlbumPageActivity?)` (Views/Album/LocalAlbumView.swift:87)
- `func refresh(album newAlbum: LocalAlbum? = nil)` (Views/Album/LocalAlbumView.swift:127)
- `func show(only tracks: Set<String>?)` (Views/Album/LocalAlbumView.swift:143)
- `func logFirstBody()` (Views/Album/LocalAlbumView.swift:149)
- `func setFacts(_ newFacts: AppleSearchSuggestions.AlbumFacts?)` (Views/Album/LocalAlbumView.swift:155)
- `func setQuality(_ newQuality: AlbumQuality?)` (Views/Album/LocalAlbumView.swift:165)
- `func setDeletable(_ items: AlbumRemoval, revision: Int)` (Views/Album/LocalAlbumView.swift:174)

### LocalAlbumPageModel.Snapshot (struct)

Declared: `Views/Album/LocalAlbumView.swift:15`

Used by: not traced (another type has the same name).

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditOpen, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumRemoval, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, DeluxeExtras, DeluxeFold, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineCopyHint, ShareKit, ShareText, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `let currentAlbum: LocalAlbum` (Views/Album/LocalAlbumView.swift:16)
- `let tracks: [MediaItem]` (Views/Album/LocalAlbumView.swift:17)
- `let duplicateMap: [String: [MediaLibrary.DuplicateCopy]]` (Views/Album/LocalAlbumView.swift:18)
- `let display: Album` (Views/Album/LocalAlbumView.swift:19)
- `let moreBy: [AlbumDetailView.RelatedAlbum]` (Views/Album/LocalAlbumView.swift:20)
- `let otherVersions: [AlbumDetailView.RelatedAlbum]` (Views/Album/LocalAlbumView.swift:21)

### LocalAlbumView (struct)

Declared: `Views/Album/LocalAlbumView.swift:272`

Used by 3 files: `Views/Album/OnlineAlbumView.swift` 2, `Views/NowPlaying/TrackDestination.swift` 1, `Views/Stats/RadioView.swift` 3

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditOpen, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumRemoval, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, DeluxeExtras, DeluxeFold, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryState, LocalAlbum, LocalAlbumPageModel, MediaItem, MediaLibrary, MusicBackend, OfflineCopyHint, ShareKit, ShareText, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `let album: LocalAlbum` (Views/Album/LocalAlbumView.swift:273)
- `var onlyTracks: Set<String>?` (Views/Album/LocalAlbumView.swift:274)
- `var deluxe: DeluxeExtras?` (Views/Album/LocalAlbumView.swift:275)
- `init(album: LocalAlbum, onlyTracks: Set<String>? = nil, deluxe: DeluxeExtras? = nil)` (Views/Album/LocalAlbumView.swift:300)
- `var body: some View` (Views/Album/LocalAlbumView.swift:311)

### LosslessGlyph (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:9`

Used by 1 files: `Views/Album/AlbumDetailView+Subtitle.swift` 1

Uses: AlbumDescription, AlbumMenuAction, AlbumQuality, DescriptionText, Design, Design.Space, Design.TextSize, MusicBackend, Palette, PlayingMark, QualityPopover, TrailingSwipeMarker.View

- `static let inkWidth: CGFloat` (Views/Album/AlbumDetailPieces.swift:17)
- `static let inkHeight: CGFloat` (Views/Album/AlbumDetailPieces.swift:18)
- `var body: some View` (Views/Album/AlbumDetailPieces.swift:20)

### OnlineAlbumMenu (struct)

Declared: `Views/Album/AlbumActionMenu.swift:314`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolder, EmptiedFolderPrompt, LibraryPin, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MusicBackend, OnlineAlbum, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let album: OnlineAlbum` (Views/Album/AlbumActionMenu.swift:315)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:318)

### OnlineAlbumVersionsPage (struct)

Declared: `Views/Album/OnlineAlbumView.swift:247`

Used by 4 files: `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Artist/OnlineArtistView.swift` 1, `Views/Search/SearchView+Open.swift` 1

Uses: AddToPlaylist, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, CatalogMerge, Covers, DownloadMenuSymbol, ErrorNotice, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumView, OnlinePlaylist, OnlinePlaylistView, PagerArrows, SearchService, ShareKit, ShareText, ShelfItem, ShelfPager, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe

- `let album: OnlineAlbum` (Views/Album/OnlineAlbumView.swift:248)
- `var body: some View` (Views/Album/OnlineAlbumView.swift:251)
- `static func tracks(of versions: [OnlineAlbum]) async -> [MediaItem]` (Views/Album/OnlineAlbumView.swift:274)

### OnlineAlbumView (struct)

Declared: `Views/Album/OnlineAlbumView.swift:10`

Used by 1 files: `Views/NowPlaying/TrackDestination.swift` 1

Uses: AddToPlaylist, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, CatalogMerge, Covers, DownloadMenuSymbol, ErrorNotice, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumVersionsPage, OnlinePlaylist, OnlinePlaylistView, PagerArrows, SearchService, ShareKit, ShareText, ShelfItem, ShelfPager, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe

- `init(album: OnlineAlbum, deluxeExtras: [MediaItem]? = nil)` (Views/Album/OnlineAlbumView.swift:14)
- `var body: some View` (Views/Album/OnlineAlbumView.swift:106)

### PlayingMark (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:194`

Used by 2 files: `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/SongListPage.swift` 1

Uses: AlbumDescription, AlbumMenuAction, AlbumQuality, DescriptionText, Design, Design.Space, Design.TextSize, LosslessGlyph, MusicBackend, Palette, QualityPopover, TrailingSwipeMarker.View

- `init(content: (_ activeSourceID: String?, _ activeIsPlaying: Bool) -> Content)` (Views/Album/AlbumDetailPieces.swift:198)
- `var body: some View` (Views/Album/AlbumDetailPieces.swift:202)

### QualityPopover (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:168`

Used by 1 files: `Views/Album/AlbumDetailView+Subtitle.swift` 1

Uses: AlbumDescription, AlbumMenuAction, AlbumQuality, DescriptionText, Design, Design.Space, Design.TextSize, LosslessGlyph, MusicBackend, Palette, PlayingMark, TrailingSwipeMarker.View

- `let quality: AlbumQuality` (Views/Album/AlbumDetailPieces.swift:169)
- `var body: some View` (Views/Album/AlbumDetailPieces.swift:171)

### RowDownloadAccessory (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:213`

Used by 3 files: `Views/Album/AlbumDetailView+LightPage.swift` 1, `Views/Album/AlbumDetailView+Popular.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadMark, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let song: Song` (Views/Album/AlbumRowDownloads.swift:214)
- `let shown: SongShown?` (Views/Album/AlbumRowDownloads.swift:215)
- `let tracked: Bool` (Views/Album/AlbumRowDownloads.swift:216)
- `var marksFavorite` (Views/Album/AlbumRowDownloads.swift:217)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:219)

### RowDownloadMark (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:256`

Used by 1 files: `Views/Album/AlbumDetailView+Row.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, LazyMenuItems, LibraryState, MediaItem, Palette, RowDownloadAccessory, RowDownloadRing, SongLength, SongShown, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let status: TrackDownloadStatus` (Views/Album/AlbumRowDownloads.swift:257)
- `static func draws(_ status: TrackDownloadStatus) -> Bool` (Views/Album/AlbumRowDownloads.swift:259)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:266)

### RowDownloadRing (struct)

Declared: `Views/Album/AlbumActionMenu.swift:133`

Used by 1 files: `Views/Album/AlbumRowDownloads.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloads, AlbumEditOpen, AlbumPresentation, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolder, EmptiedFolderPrompt, LibraryPin, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let progress: Double` (Views/Album/AlbumActionMenu.swift:135)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:137)

### RowUnclip (struct)

Declared: `Views/Album/AlbumActionRow.swift:446`

Used by: no other file.

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `func makeUIView(context: Context) -> UnclipView` (Views/Album/AlbumActionRow.swift:447)
- `func updateUIView(_ uiView: UnclipView, context: Context)` (Views/Album/AlbumActionRow.swift:451)
- `static func dismantleUIView(_ uiView: UnclipView, coordinator: ())` (Views/Album/AlbumActionRow.swift:453)

### RowUnclip.UnclipView (class)

Declared: `Views/Album/AlbumActionRow.swift:457`

Used by: no other file.

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `override func didMoveToWindow()` (Views/Album/AlbumActionRow.swift:461)
- `override func layoutSubviews()` (Views/Album/AlbumActionRow.swift:466)
- `func putBack()` (Views/Album/AlbumActionRow.swift:471)

### ShelfItem (enum)

Declared: `Views/Album/OnlineAlbumView.swift:283`

Used by 2 files: `Views/Album/AlbumActionMenu.swift` 2, `Views/Artist/OnlineArtistView+Albums.swift` 7

Uses: AddToPlaylist, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, CatalogMerge, Covers, DownloadMenuSymbol, ErrorNotice, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumVersionsPage, OnlineAlbumView, OnlinePlaylist, OnlinePlaylistView, PagerArrows, SearchService, ShareKit, ShareText, ShelfPager, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe

Cases: album, playlist, library

- `var id: String` (Views/Album/OnlineAlbumView.swift:288)
- `var artworkURL: URL?` (Views/Album/OnlineAlbumView.swift:296)
- `static func shelf(_ items: [ShelfItem]) -> [ShelfItem]` (Views/Album/OnlineAlbumView.swift:304)
- `var plain: ShelfItem` (Views/Album/OnlineAlbumView.swift:308)

### ShelfPager (struct)

Declared: `Views/Album/OnlineAlbumView.swift:315`

Used by 1 files: `Views/Artist/OnlineArtistView+Albums.swift` 3

Uses: AddToPlaylist, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, CatalogMerge, Covers, DownloadMenuSymbol, ErrorNotice, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MusicBackend, OnlineAlbum, OnlineAlbumVersionsPage, OnlineAlbumView, OnlinePlaylist, OnlinePlaylistView, PagerArrows, SearchService, ShareKit, ShareText, ShelfItem, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe

- `let items: [ShelfItem]` (Views/Album/OnlineAlbumView.swift:316)
- `let arrows: Bool` (Views/Album/OnlineAlbumView.swift:317)
- `init(_ shelf: AlbumShelf<ShelfItem>, arrows: Bool)` (Views/Album/OnlineAlbumView.swift:321)
- `static func opening(_ item: ShelfItem, in items: [ShelfItem]) -> ShelfPager` (Views/Album/OnlineAlbumView.swift:327)
- `var body: some View` (Views/Album/OnlineAlbumView.swift:333)

### SongFooter (struct)

Declared: `Views/Album/AlbumSongRow.swift:317`

Used by 1 files: `Views/Album/AlbumDetailView+SongList.swift` 1

Uses: AlbumDrawClock, ArtworkView, Design, Design.Line, Design.Space, Design.TextSize, EqualizerBars, ExplicitBadge, LoadingRingView, LoudnessBars, ModSettings, MusicBackend, Palette, SongLoading, SongLoudness, SongRow, SongRow.DividerStyle, SongShown, TrackSwipeTip, TrailingSwipeMarker.View

- `let text: String` (Views/Album/AlbumSongRow.swift:318)
- `var body: some View` (Views/Album/AlbumSongRow.swift:320)

### SongRow (struct)

Declared: `Views/Album/AlbumSongRow.swift:8`

Used by 2 files: `Views/Album/AlbumDetailView+LightPage.swift` 3, `Views/Album/AlbumDetailView+Row.swift` 2

Uses: AlbumDrawClock, ArtworkView, Design, Design.Line, Design.Space, Design.TextSize, EqualizerBars, ExplicitBadge, LoadingRingView, LoudnessBars, ModSettings, MusicBackend, Palette, SongFooter, SongLoading, SongLoudness, SongShown, TrackSwipeTip, TrailingSwipeMarker.View

- `let song: Song` (Views/Album/AlbumSongRow.swift:9)
- `let shown: SongShown?` (Views/Album/AlbumSongRow.swift:10)
- `var dividerStyle: DividerStyle` (Views/Album/AlbumSongRow.swift:12)
- `var isActive: Bool` (Views/Album/AlbumSongRow.swift:15)
- `var isPlaying: Bool` (Views/Album/AlbumSongRow.swift:17)
- `var trailingReserve: CGFloat` (Views/Album/AlbumSongRow.swift:21)
- `var showSwipeTip: Bool` (Views/Album/AlbumSongRow.swift:23)
- `var light: Bool` (Views/Album/AlbumSongRow.swift:24)
- `var body: some View` (Views/Album/AlbumSongRow.swift:55)

### SongRow.DividerStyle (enum)

Declared: `Views/Album/AlbumSongRow.swift:38`

Used by 2 files: `Views/Album/AlbumDetailView+LightPage.swift` 2, `Views/Album/AlbumDetailView+Row.swift` 1

Uses: AlbumDrawClock, ArtworkView, Design, Design.Line, Design.Space, Design.TextSize, EqualizerBars, ExplicitBadge, LoadingRingView, LoudnessBars, ModSettings, MusicBackend, Palette, SongFooter, SongLoading, SongLoudness, SongShown, TrackSwipeTip, TrailingSwipeMarker.View

Cases: indented, full

### SongVideoChoice (class)

Declared: `Views/Album/SongVideoSwitch.swift:4`

Used by 5 files: `Backend/Playback/StartPlayback.swift` 1, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/LocalAlbumView.swift` 3, `Views/Album/OnlineAlbumView.swift` 1

Uses: Design, Design.Control, FileDefaults, MediaItem, ModSettings, Palette, SongVideoPairs, SongVideoSwitchButton, TrailingSwipeMarker.View

- `static let shared` (Views/Album/SongVideoSwitch.swift:5)
- `private(set) var picked: Set<String>` (Views/Album/SongVideoSwitch.swift:7)
- `func wantsVideo(_ song: Song) -> Bool` (Views/Album/SongVideoSwitch.swift:13)
- `func queue(_ items: [MediaItem], tapped: Int? = nil) -> (items: [MediaItem], tapped: Int?)` (Views/Album/SongVideoSwitch.swift:18)
- `func toggle(_ song: Song)` (Views/Album/SongVideoSwitch.swift:25)

### SongVideoSwitchButton (struct)

Declared: `Views/Album/SongVideoSwitch.swift:32`

Used by 2 files: `Views/Album/AlbumDetailView+LightPage.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 1

Uses: Design, Design.Control, FileDefaults, MediaItem, ModSettings, Palette, SongVideoChoice, SongVideoPairs, TrailingSwipeMarker.View

- `let song: Song` (Views/Album/SongVideoSwitch.swift:33)
- `var body: some View` (Views/Album/SongVideoSwitch.swift:36)

### TagEditorPopoverView (struct)

Declared: `Views/Album/TagEditorPopoverView.swift:7`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumEdits, ArtworkView, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, MediaItem, SearchService.Section, TrailingSwipeMarker.View

- `let mode: Mode` (Views/Album/TagEditorPopoverView.swift:13)
- `var opensPhotos` (Views/Album/TagEditorPopoverView.swift:14)
- `var body: some View` (Views/Album/TagEditorPopoverView.swift:35)

### TagEditorPopoverView.Mode (enum)

Declared: `Views/Album/TagEditorPopoverView.swift:8`

Used by: no other file.

Uses: AlbumEdits, ArtworkView, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, ListActionSection, LocalAlbum, MediaItem, SearchService.Section, TrailingSwipeMarker.View

Cases: track, album

### TiltedCapsule (struct)

Declared: `Views/Album/AlbumActionRow.swift:399`

Used by: no other file.

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `var lean: Double` (Views/Album/AlbumActionRow.swift:400)
- `static let eye: Double` (Views/Album/AlbumActionRow.swift:401)
- `var animatableData: EmptyAnimatableData` (Views/Album/AlbumActionRow.swift:403)
- `static func transform(lean: Double, width: Double, height: Double) -> CATransform3D` (Views/Album/AlbumActionRow.swift:408)
- `func path(in rect: CGRect) -> Path` (Views/Album/AlbumActionRow.swift:417)

### TransitionEndProbe (struct)

Declared: `Views/Album/AlbumLight.swift:138`

Used by 3 files: `Views/Album/AlbumDetailView.swift` 1, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1

Uses: AlbumLightLayout, AlbumLightMatch, AlbumRowRule, AlbumRowRule.RuleView, Design, TouchLog, TouchlessRepresentable, TouchlessView, Work

- `let onEnd: () -> Void` (Views/Album/AlbumLight.swift:139)
- `func makeUIView(context: Context) -> ProbeView` (Views/Album/AlbumLight.swift:140)
- `func updateUIView(_ uiView: ProbeView, context: Context)` (Views/Album/AlbumLight.swift:141)

### TransitionEndProbe.ProbeView (class)

Declared: `Views/Album/AlbumLight.swift:143`

Used by: not traced (another type has the same name).

Uses: AlbumLightLayout, AlbumLightMatch, AlbumRowRule, AlbumRowRule.RuleView, Design, TouchLog, TouchlessRepresentable, TouchlessView, Work

- `let onEnd: () -> Void` (Views/Album/AlbumLight.swift:144)
- `init(onEnd: () -> Void)` (Views/Album/AlbumLight.swift:146)
- `required init?(coder: NSCoder)` (Views/Album/AlbumLight.swift:150)
- `override func didMoveToWindow()` (Views/Album/AlbumLight.swift:152)

### WheelCart (struct)

Declared: `Views/Album/AlbumActionRow.swift:203`

Used by 1 files: `Views/Album/AlbumDetailView+Wheel.swift` 4

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let left: AnyView` (Views/Album/AlbumActionRow.swift:204)
- `let center: AnyView` (Views/Album/AlbumActionRow.swift:205)
- `var right: AnyView?` (Views/Album/AlbumActionRow.swift:206)
- `var hidesSides` (Views/Album/AlbumActionRow.swift:207)
- `var hidesCenter` (Views/Album/AlbumActionRow.swift:208)

### ZoomCoverGrow (class)

Declared: `Views/Album/ZoomCoverHost.swift:5`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 1

Uses: TouchLog, ZoomCoverHost

- `init(source: () -> UIView?)` (Views/Album/ZoomCoverHost.swift:8)
- `static func followTransform(moved: CGSize, width: CGFloat) -> CGAffineTransform` (Views/Album/ZoomCoverHost.swift:12)
- `func shrunkTransform(for page: UIView, in container: UIView) -> CGAffineTransform` (Views/Album/ZoomCoverHost.swift:18)

### ZoomCoverHost (class)

Declared: `Views/Album/ZoomCoverHost.swift:30`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 1

Uses: TouchLog, ZoomCoverGrow

- `var onClosed: (() -> Void)?` (Views/Album/ZoomCoverHost.swift:31)
- `var onClosing: (() -> Void)?` (Views/Album/ZoomCoverHost.swift:32)
- `var grow: ZoomCoverGrow?` (Views/Album/ZoomCoverHost.swift:33)
- `override func viewDidLoad()` (Views/Album/ZoomCoverHost.swift:35)
- `override func viewWillDisappear(_ animated: Bool)` (Views/Album/ZoomCoverHost.swift:40)
- `func follow(_ moved: CGSize)` (Views/Album/ZoomCoverHost.swift:46)
- `func release(closes: Bool)` (Views/Album/ZoomCoverHost.swift:50)
- `override func viewDidAppear(_ animated: Bool)` (Views/Album/ZoomCoverHost.swift:75)
- `override func viewDidDisappear(_ animated: Bool)` (Views/Album/ZoomCoverHost.swift:80)

## Extensions here of types from elsewhere

### EnvironmentValues (a system type)

Extended in: `Views/Album/AlbumActionRow.swift:186`, `Views/Album/AlbumPageLink.swift:9`, `Views/Album/OnlineAlbumView.swift:379`

- `var wheelDrawsGlass` (Views/Album/AlbumActionRow.swift:187)
- `var albumPageNavigator: AlbumPageNavigator?` (Views/Album/AlbumPageLink.swift:10)
- `var albumPageCloser: AlbumPageCloser?` (Views/Album/AlbumPageLink.swift:11)
- `var albumPageActivity: AlbumPageActivity?` (Views/Album/AlbumPageLink.swift:12)
- `var albumOpensWithZoom` (Views/Album/AlbumPageLink.swift:13)
- `var albumBuiltBeforeOpen` (Views/Album/AlbumPageLink.swift:14)
- `var albumVersionsShown: [OnlineAlbum]` (Views/Album/OnlineAlbumView.swift:380)
- `var pagerArrows` (Views/Album/OnlineAlbumView.swift:381)

### OnlineAlbum (from Backend-Search)

Extended in: `Views/Album/OnlineAlbumView.swift:364`

- `static func releases(_ albums: [OnlineAlbum]) -> [OnlineAlbum]` (Views/Album/OnlineAlbumView.swift:365)

### View (a system type)

Extended in: `Views/Album/AlbumActionMenu.swift:205`, `Views/Album/AlbumActionMenu.swift:349`, `Views/Album/AlbumActionMenu.swift:383`, `Views/Album/AlbumActionRow.swift:27`, `Views/Album/AlbumActionRow.swift:115`, `Views/Album/AlbumDetailView.swift:381`, `Views/Album/AlbumDrawClock.swift:148`, `Views/Album/AlbumRowDownloads.swift:83`, `Views/Album/AlbumZoomPush.swift:298`

- `func emptiedFolderAlert() -> some View` (Views/Album/AlbumActionMenu.swift:206)
- `func albumHoldMenu(_ album: OnlineAlbum) -> some View` (Views/Album/AlbumActionMenu.swift:350)
- `func albumHoldMenu(_ item: ShelfItem, deleting: Binding<LocalAlbum?>) -> some View` (Views/Album/AlbumActionMenu.swift:355)
- `func albumHoldMenu(_ album: LocalAlbum, deleting: Binding<LocalAlbum?>) -> some View` (Views/Album/AlbumActionMenu.swift:359)
- `func albumDeleteAlerts(_ pending: Binding<LocalAlbum?>, onRemoved: () -> Void = {}) -> some View` (Views/Album/AlbumActionMenu.swift:387)
- `func actionGlass<S: Shape>(in shape: S) -> some View` (Views/Album/AlbumActionRow.swift:28)
- `func removeDownloadsDialog(isPresented: Binding<Bool>, onlyRemoveDownload: () -> Void, deleteFromLibrary: (() -> Void)?) -> some View` (Views/Album/AlbumActionRow.swift:32)
- `func listBoxGap() -> some View` (Views/Album/AlbumActionRow.swift:116)
- `func albumListRow() -> some View` (Views/Album/AlbumDetailView.swift:382)
- `func albumDrawMark(_ part: String, generation: Int) -> some View` (Views/Album/AlbumDrawClock.swift:150)
- `func albumDrawGeometryMark(generation: Int) -> some View` (Views/Album/AlbumDrawClock.swift:159)
- `func hiddenWhile(_ condition: Bool) -> some View` (Views/Album/AlbumRowDownloads.swift:84)
- `func hiddenUntil(_ shown: Bool) -> some View` (Views/Album/AlbumRowDownloads.swift:90)
- `func albumZoomAnchor(id: String, in grid: AlbumZoomGrid?, side: CGFloat) -> some View` (Views/Album/AlbumZoomPush.swift:300)
- `func albumZoomAnchor(id: String, in grid: AlbumZoomGrid) -> some View` (Views/Album/AlbumZoomPush.swift:309)
- `func albumZoomSource(_ album: LocalAlbum, in grid: AlbumZoomGrid?, side: CGFloat) -> some View` (Views/Album/AlbumZoomPush.swift:314)
- `func albumZoomTap(_ album: LocalAlbum, in grid: AlbumZoomGrid?) -> some View` (Views/Album/AlbumZoomPush.swift:328)
- `func albumZoomProbe(_ grid: AlbumZoomGrid) -> some View` (Views/Album/AlbumZoomPush.swift:338)
- `func albumPageDestination<Item: Hashable, Page: View>( item: Binding<Item?>, page: (Item) -> Page ) -> some View` (Views/Album/AlbumZoomPush.swift:342)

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

### active (5 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:11`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:20`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:69`
- PlanState: `Core/Support/PlanState.swift:20`
- SessionTracker: `Core/History/ListeningSession.swift:105`

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:52`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:49`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:57`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albumTitle (8 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- AlbumStats: `Core/Stats/PlayStats.swift:69`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### animatableData (2 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:102`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:403`

### arrows (2 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:17`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:317`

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

### artistsText (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Artists.swift:17`
- UpNextList: `Views/NowPlaying/UpNextList.swift:16`

### attach (4 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:168`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:328`
- MCUISession: `Views/MCUIHost/MCUIMount.swift:14`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+ContentView.swift:12`

### build (2 types)

- LazyMenuItems: `Views/Album/AlbumRowDownloads.swift:202`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:29`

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

### callAsFunction (2 types)

- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:29`
- SocialPush: `Views/Social/SocialView.swift:119`

### camera (3 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:229`
- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:7`
- HistoryMapSpeedTicks: `Views/History/HistoryMapPieces.swift:295`

### cancel (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:77`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:468`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:227`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:639`

### center (3 types)

- MapBubblePlace: `Core/History/MapBubble.swift:14`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:12`
- WheelCart: `Views/Album/AlbumActionRow.swift:205`

### close (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:25`
- PresentedSheets: `Views/Shared/PresentedSheets.swift:5`
- SearchView: `Views/Search/SearchView.swift:46`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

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

### cover (8 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:184`
- DiscCover.Track: `Core/Artwork/DiscCover.swift:6`
- PlaySessions: `Core/History/PlaySessions.swift:108`
- SocialReactionRow: `Views/Social/SocialInbox.swift:262`
- SongCodeCard: `Views/Social/SongShareSheet.swift:219`
- SongShown: `Core/SongState/SongState.swift:39`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### deletable (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:168`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:34`

### destination (2 types)

- AlbumPageLink: `Views/Album/AlbumPageLink.swift:41`
- PreloadStore: `Backend/Playback/PreloadStore.swift:16`

### diameter (2 types)

- AccessoryCircle: `Views/NowPlaying/PlaybackMenuContent.swift:53`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:148`

### disc (5 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:24`
- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:404`
- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:10`
- DiscCover.Track: `Core/Artwork/DiscCover.swift:5`
- SongShown: `Core/SongState/SongState.swift:38`

### dismantleUIView (2 types)

- LoopingVideoView: `Views/Shared/AnimatedCover.swift:182`
- RowUnclip: `Views/Album/AlbumActionRow.swift:453`

### dismiss (2 types)

- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:26`
- Toast: `Views/Shared/Toast.swift:52`

### dockFrames (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:137`
- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:151`

### draft (2 types)

- AlbumEditPanel: `Views/Album/AlbumEditPanel.swift:184`
- MessageBar: `Views/Shared/MessageBar.swift:5`

### drawGeneration (3 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:18`, `Views/Album/AlbumDetailView.swift:20`
- AlbumPageHost: `Views/Album/AlbumPageHost.swift:127`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:48`, `Views/Album/LocalAlbumView.swift:50`

### drop (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:18`
- LibraryPins: `Views/Library/LibraryPins.swift:62`

### duplicateCopies (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:81`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:696`

### enabled (9 types)

- AppleSignInFlag: `Views/Create/CreateView.swift:39`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:58`
- HeaderArtToy: `Views/Album/HeaderArtToy.swift:4`
- LaunchHooks: `Debug/LaunchHooks.swift:17`
- MiniBarTipAnchor: `Views/Onboarding/Tips.swift:401`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:106`
- SongComments: `Views/NowPlaying/SongComments.swift:80`, `Views/NowPlaying/SongComments.swift:82`
- SwipePager: `Views/Shared/SwipePager.swift:22`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:17`

### face (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:267`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:73`

### fields (5 types)

- AccountFlow: `Core/Create/AccountForm.swift:31`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:59`
- ChatOutgoing: `Core/Models/ChatThreads.swift:52`
- FLACTags: `Core/AudioFiles/FLACTags.swift:46`
- SocialFriends: `Backend/Create/SocialFriends.swift:126`

### finished (4 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:42`
- CleanRun: `Core/Clean/CleanRun.swift:114`
- SearchRepeat: `Core/Search/SearchRepeat.swift:12`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:87`

### follow (14 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:87`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:22`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### footer (4 types)

- ListActionSection: `Views/Album/AlbumActionRow.swift:84`
- SheetBottomStack: `Views/Shared/SheetHeights.swift:73`
- SheetFit.BottomButtons: `Core/Shared/SheetFit.swift:22`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:71`

### fraction (4 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:83`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:45`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### from (3 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:96`
- ArtistMenu: `Views/Library/LibraryPins.swift:173`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:4`

### gap (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:16`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:324`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:19`
- Lantern: `Backend/Support/Lantern+Device.swift:44`
- MediaGrid: `Views/Library/LibraryListsView.swift:5`
- PageCard: `Views/Shared/SwipePager.swift:286`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:4`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:87`

### genre (4 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:46`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:29`
- FileTags: `Core/Library/FileTags.swift:10`
- MediaItem: `Core/Models/MusicModels.swift:33`

### glyph (2 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:156`
- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:100`

### header (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Header.swift:81`
- AlbumSection: `Backend/Models/Models.swift:133`
- ChatThreads: `Core/Models/ChatThreads.swift:139`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:82`
- OnlineArtistView: `Views/Artist/OnlineArtistView+Header.swift:18`
- PlaySession: `Core/History/PlaySessions.swift:5`

### home (2 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:154`
- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:115`

### homeRow (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:136`
- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:149`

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

### ids (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:219`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:22`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:47`
- DeluxeExtras: `Views/Album/LocalAlbumView.swift:269`
- DownloadAccessoryIDs: `Backend/Downloads/Downloads.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:38`

### isActive (5 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:25`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:39`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:101`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:343`
- SongRow: `Views/Album/AlbumSongRow.swift:15`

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

### isShown (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:6`
- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:26`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:40`
- ScreenMark: `Core/Support/NamedScreen.swift:80`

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
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:535`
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
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:546`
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

### landed (4 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+LightPage.swift:9`
- ImportWindow: `Core/Import/ImportWindow.swift:10`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:164`
- SocialRecapAlbum: `Views/Social/SocialRecapReveal.swift:88`

### lean (2 types)

- ArtToy: `Core/Album/ArtToy.swift:17`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:400`

### left (4 types)

- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:82`
- PasswordRule: `Core/Create/AuthReason.swift:76`
- StereoAudio: `Backend/Clean/CleanAudio.swift:7`
- WheelCart: `Views/Album/AlbumActionRow.swift:204`

### libraryPin (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:114`
- SongListPage: `Views/Library/SongListPage.swift:13`

### listReady (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:151`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:35`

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

### managesPins (3 types)

- ArtistMenu: `Views/Library/LibraryPins.swift:174`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:256`
- PlaylistMenu: `Views/Library/LibraryPins.swift:138`

### mark (6 types)

- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:41`, `Views/Album/AlbumDrawClock.swift:77`
- HistoryMapSpeedingCallout: `Views/History/HistoryMapPieces.swift:204`
- HistorySongSection: `Views/History/HistorySongSection.swift:35`
- LaunchProbe: `App/BackroomApp.swift:377`, `App/BackroomApp.swift:384`
- SpeedTick: `Views/History/HistoryMapPieces.swift:287`
- ToastPlacement: `Views/Shared/Toast.swift:164`, `Views/Shared/Toast.swift:168`

### marksFavorites (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:181`
- SongListPage: `Views/Library/SongListPage.swift:9`

### menuActions (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:36`
- SongListPage: `Views/Library/SongListPage.swift:8`

### modSettings (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:150`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:121`

### moveTargets (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:14`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:311`

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### offer (2 types)

- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:192`, `Views/Album/AlbumActionMenu.swift:196`
- LanternShop: `Backend/Support/Lantern+Shop.swift:32`

### onAddToPlaylist (7 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:60`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:113`
- LibraryHome: `Views/Library/LibraryHome.swift:90`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:254`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:11`
- PinnedTile: `Views/Library/LibraryHome.swift:327`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`

### onChoosePhoto (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:7`
- CoverEditButtons: `Views/Album/AlbumEditPieces.swift:29`

### onClose (4 types)

- CoverEditButtons: `Views/Album/AlbumEditPieces.swift:31`
- TipCard: `Views/Onboarding/Tips.swift:184`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:134`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:78`

### onClosed (2 types)

- AlbumPageHost: `Views/Album/AlbumPageHost.swift:129`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:31`

### onDelete (4 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:169`
- LibraryHome: `Views/Library/LibraryHome.swift:91`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:255`
- PinnedTile: `Views/Library/LibraryHome.swift:328`

### onEnd (2 types)

- TransitionEndProbe: `Views/Album/AlbumLight.swift:139`
- TransitionEndProbe.ProbeView: `Views/Album/AlbumLight.swift:144`

### onMoveSong (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:15`
- SongListPage: `Views/Library/SongListPage.swift:10`

### onPick (2 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:5`
- PickListPopover: `Views/Shared/ArrowPopover.swift:47`

### onPlay (4 types)

- AlbumActionRow: `Views/Album/AlbumActionRow.swift:7`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:28`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:9`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:155`

### onReorder (3 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:13`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:82`
- SongListPage: `Views/Library/SongListPage.swift:12`

### onSettled (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:155`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:24`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:47`

### onShuffle (2 types)

- AlbumActionRow: `Views/Album/AlbumActionRow.swift:8`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:29`

### onTap (3 types)

- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:362`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:154`
- SocialNotesRow: `Views/Social/SocialView.swift:291`

### open (10 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:7`
- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:134`, `Views/Album/AlbumZoomPush.swift:164`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:11`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:218`
- SocialPush: `Views/Social/SocialView.swift:117`
- SocialRoute: `Views/Social/SocialView.swift:137`

### opening (2 types)

- FreezeEntry: `Debug/FreezeEntry.swift:8`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:327`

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

### otherVersions (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:121`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:21`

### page (14 types)

- AlbumLookup: `Core/Library/AlbumLookup.swift:25`
- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- CommentsService: `Backend/Comments/CommentsService.swift:71`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:402`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:481`
- SocialPage: `Views/Social/SocialView.swift:84`
- SocialPageHost: `Views/Social/SocialView.swift:151`
- SocialRoute: `Views/Social/SocialView.swift:135`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:27`

### pagerArrows (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:129`
- EnvironmentValues: `Views/Album/OnlineAlbumView.swift:381`

### pastedCover (3 types)

- AlbumEdits: `Views/Album/AlbumEditPanel.swift:14`
- Covers: `Backend/Artwork/Covers.swift:241`
- ImageStore: `Backend/Artwork/ImageStore.swift:350`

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

### pause (3 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:9`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+Transport.swift:42`
- Work: `Backend/Work/Work.swift:162`

### pending (5 types)

- CommentOutbox: `Core/Comments/CommentWire.swift:251`
- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:190`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:92`
- PageSwipeState: `Views/Shared/SwipePager.swift:191`
- Song: `Backend/Models/Models.swift:43`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:23`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:60`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:37`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:46`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:70`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:23`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### picked (2 types)

- SongSendFace: `Views/Social/SongShareSheet.swift:165`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:7`

### plain (4 types)

- AccountEmail: `Core/Create/AccountForm.swift:13`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:63`
- HTMLText: `Core/Search/HTMLText.swift:8`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:308`

### playing (2 types)

- CommentVersionShelf: `Core/Comments/CommentVersions.swift:33`
- EqualizerBars: `Views/Album/AlbumSongRow.swift:279`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:15`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:371`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:104`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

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
- RoadPacks: `Backend/History/RoadPacks.swift:43`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### push (2 types)

- AlbumPageNavigator: `Views/Album/AlbumZoomPush.swift:253`, `Views/Album/AlbumZoomPush.swift:257`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:139`

### putBack (3 types)

- ClipHold: `Core/Shared/ClipHold.swift:36`
- ClipRelease: `Core/Shared/ClipRelease.swift:37`
- RowUnclip.UnclipView: `Views/Album/AlbumActionRow.swift:471`

### quality (4 types)

- Album: `Backend/Models/Models.swift:94`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:9`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:731`
- QualityPopover: `Views/Album/AlbumDetailPieces.swift:169`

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

### radius (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:227`
- GlassMorph: `Views/NowPlaying/GlassMorph.swift:39`, `Views/NowPlaying/GlassMorph.swift:44`

### refresh (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:215`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:40`
- Lantern: `Backend/Support/Lantern+Device.swift:120`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:25`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:127`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:298`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:19`

### release (8 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:6`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:37`
- ArtToy: `Core/Album/ArtToy.swift:53`
- ClipRelease: `Core/Shared/ClipRelease.swift:12`, `Core/Shared/ClipRelease.swift:29`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:219`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:676`
- PageSwipeState: `Views/Shared/SwipePager.swift:216`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:50`

### releases (3 types)

- AlbumShelfOrder: `Core/Album/AlbumShelf.swift:34`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:47`
- OnlineAlbum: `Views/Album/OnlineAlbumView.swift:365`

### reordering (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:9`
- LibraryPinList: `Core/Library/LibraryPinList.swift:67`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:72`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+Session.swift:73`

### retire (2 types)

- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:46`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:174`

### right (2 types)

- StereoAudio: `Backend/Clean/CleanAudio.swift:8`
- WheelCart: `Views/Album/AlbumActionRow.swift:206`

### row (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Row.swift:9`
- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- PlayShare: `Core/Models/PlayShare.swift:15`
- SocialChartRow: `Views/Social/SocialProfile.swift:734`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### rowPitch (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:9`
- Design.Album: `Core/Shared/Design.swift:145`

### rowsSwipe (3 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:268`
- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:21`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:76`

### ruleLeading (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:7`
- Design.Album: `Core/Shared/Design.swift:146`

### ruleTrailing (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:8`
- Design.Album: `Core/Shared/Design.swift:147`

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

### sectionHeader (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Sections.swift:79`
- OnlineArtistView: `Views/Artist/OnlineArtistView+Header.swift:110`

### send (8 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:99`
- CreateService: `Backend/Create/CreateService.swift:816`
- DropUpload: `Core/Create/DropUpload.swift:5`
- MessageBar: `Views/Shared/MessageBar.swift:6`
- SocialChats: `Views/Social/SocialChats.swift:32`
- SocialReportStore: `Views/Social/SocialReportStore.swift:32`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:50`
- SongOutbox: `Views/Social/SongShareSheet.swift:247`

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

### show (6 types)

- HomeChrome: `Core/Library/HomePage.swift:97`
- LibraryChromeState: `Views/Library/LibraryView.swift:68`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:143`
- SongComments: `Views/NowPlaying/SongComments.swift:231`
- Toast: `Views/Shared/Toast.swift:31`, `Views/Shared/Toast.swift:35`
- UnlockSheet: `Views/Settings/UnlockSheet.swift:16`

### showSwipeTip (2 types)

- SongRow: `Views/Album/AlbumSongRow.swift:23`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:240`

### shownByID (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Sections.swift:117`
- SearchView: `Views/Search/SearchView+FeatureRow.swift:33`

### slots (4 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:150`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:15`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:60`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:482`

### snapshot (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:215`, `Backend/SavedData/AppDataRegistry.swift:289`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:72`, `Backend/Search/AppleSearchRanking.swift:184`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:33`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:23`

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

### sourceID (3 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:66`
- Song: `Backend/Models/Models.swift:16`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:13`

### space (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:6`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:126`

### span (3 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:230`
- HistoryMapBar: `Views/History/HistoryMapPieces.swift:106`
- HistoryText: `Core/History/HistoryText.swift:43`

### status (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:12`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CommentRow: `Core/Comments/CommentWire.swift:84`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:257`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### statuses (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:16`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:5`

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

### symbol (4 types)

- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:59`
- HomePage.TopButton: `Core/Library/HomePage.swift:30`
- LyricReload: `Core/Lyrics/LyricReload.swift:13`
- TourStep: `Views/Onboarding/Tour.swift:45`

### take (5 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:12`
- ImportPace: `Core/Import/ImportPace.swift:24`
- ListenClock: `Core/Playback/ListenClock.swift:22`
- TrailFilter: `Core/History/TrailFilter.swift:53`
- Work.Latch: `Backend/Work/Work.swift:17`

### tapped (3 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:17`
- AlbumSortChoice: `Core/Library/AlbumOrder.swift:54`
- SheetSpike: `Debug/LaunchHooks.swift:489`

### target (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:152`
- PageSwipeLanding: `Views/Shared/PageSwipeLanding.swift:31`
- ScreenRoute: `Core/Support/NamedScreen.swift:93`

### ticks (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:234`
- HistoryMapSpeedTicks: `Views/History/HistoryMapPieces.swift:293`

### to (2 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:97`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:5`

### toggle (4 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:106`
- SessionFolds: `Core/History/PlaySessions.swift:172`
- SocialInboxState: `Views/Social/SocialView.swift:10`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:25`

### top (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- Design.Unlock: `Core/Shared/Design.swift:469`
- MapDay: `Core/History/MapDays.swift:16`
- MapDays: `Core/History/MapDays.swift:47`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`

### tops (2 types)

- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:11`
- DiscBackdropTops: `Views/Album/AlbumBackdrop.swift:35`

### tracked (2 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:8`, `Backend/SavedData/AppDataRegistry.swift:75`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:216`

### tracks (21 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:667`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:560`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:433`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:274`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:13`
- SocialRecap: `Views/Social/SocialSample.swift:97`
- SocialRecapArtist: `Views/Social/SocialSample.swift:83`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:136`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:30`

### trailingReserve (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Row.swift:106`
- SongRow: `Views/Album/AlbumSongRow.swift:21`

### transform (2 types)

- LoadingRing: `Core/Shared/LoadingRing.swift:54`, `Core/Shared/LoadingRing.swift:58`, `Core/Shared/LoadingRing.swift:62`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:408`

### undo (3 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:81`
- HistoryStore: `Backend/History/HistoryStore.swift:389`
- UndoLink: `Core/History/HistoryModels.swift:121`

### wrappedValue (3 types)

- AlbumPageDismiss: `Views/Album/AlbumPageLink.swift:22`
- DefaultFalse: `Core/Models/MusicModels.swift:5`
- FileStorage: `Backend/Settings/FileDefaults.swift:91`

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
