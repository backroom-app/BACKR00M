# Views-Album

Folder `Backroom/Views/Album`: 22 files, 97 types, 454 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (66), Core-Shared (53), Backend-Library (34), Backend-Search (16), Backend-Create (12), Backend-Playback (12), Debug (12), Backend-State (9), Core-Downloads (8), Views-Library (8), Core-Models (7), Backend-Downloads (6), Backend-Store (6), Backend-Albums (5), Core-Library (5), Core-Search (5), Backend-Settings (4), Core-Album (4), Backend-Artwork (3), Backend-Support (3), Views-Artist (3), Views-Onboarding (3), Core-Artwork (2), Views-NowPlaying (2), Views-Settings (2), Views-Stats (2), App (1), Backend-Models (1), Core-Tracker (1).

Its types are used from: Views-Library (22), Views-Settings (6), Debug (5), Views-Artist (5), Views-NowPlaying (5), Views-Search (4), Views-Create (3), Views-History (3), Views-Shared (3), App (2), Views-QueueTab (2), Views-Trackers (2), Backend-Duplicates (1), Backend-Playback (1), Views-Lyrics (1), Views-Stats (1).

## Files

- `Views/Album/AlbumActionMenu.swift`: AlbumDownloadControl, AlbumOfflineCopies, DeleteFromLibraryLabel, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LocalAlbumMenu, OnlineAlbumMenu, RowDownloadRing, View (extension)
- `Views/Album/AlbumActionRow.swift`: ActionPill, ActionWheel, AlbumActionRow, CircleActionButton, EnvironmentValues (extension), EraActionRow, ListActionSection, ListActionSection (extension), ListBoxGap, RowUnclip, RowUnclip.UnclipView, TiltedCapsule, View (extension), WheelCart
- `Views/Album/AlbumArtistsPopover.swift`: AlbumArtistsPopover
- `Views/Album/AlbumBackdrop.swift`: AlbumBackdrop, AlbumBackdrop.Coordinator, AlbumBackdropBlur, DiscBackdropLayer, DiscBackdropTops
- `Views/Album/AlbumDetailPieces.swift`: AlbumDescription, AlbumMenuAction, LosslessGlyph, PlayingMark, QualityPopover
- `Views/Album/AlbumDetailView.swift`: AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, View (extension)
- `Views/Album/AlbumDrawClock.swift`: AlbumDrawClock, AlbumLandingMeter, View (extension)
- `Views/Album/AlbumEditPanel.swift`: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft (extension), AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, BottomChromeTop
- `Views/Album/AlbumEditPieces.swift`: AlbumEditCart, AlbumMoveTarget, CoverEditButtons
- `Views/Album/AlbumLight.swift`: AlbumLightLayout, AlbumLightMatch, AlbumRowRule, AlbumRowRule.RuleView, TransitionEndProbe, TransitionEndProbe.ProbeView
- `Views/Album/AlbumMergerView.swift`: AlbumMergerSheet, AlbumMergerView
- `Views/Album/AlbumPageHost.swift`: AlbumPageActivity, AlbumPageHost, AlbumPageRetirement
- `Views/Album/AlbumPageLink.swift`: AlbumPageCloser, AlbumPageDestination, AlbumPageDismiss, AlbumPageDismissAction, AlbumPageLink, EnvironmentValues (extension)
- `Views/Album/AlbumPresentation.swift`: AlbumPresentation
- `Views/Album/AlbumRowDownloads.swift`: AlbumDockFlight, AlbumDockFlyer, AlbumDownloadHost, AlbumRowDownload, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, LazyMenuItems, RowDownloadAccessory, View (extension)
- `Views/Album/AlbumSongRow.swift`: EqualizerBars, SongFooter, SongRow, SongRow.DividerStyle
- `Views/Album/AlbumZoomPush.swift`: AlbumOpenClock, AlbumPageNavigator, AlbumZoomGrid, View (extension)
- `Views/Album/LocalAlbumView.swift`: AlbumDownloadIcon, AlbumVersionsPage, LocalAlbumPageModel, LocalAlbumPageModel.Snapshot, LocalAlbumView
- `Views/Album/OnlineAlbumView.swift`: EnvironmentValues (extension), OnlineAlbum (extension), OnlineAlbumVersionsPage, OnlineAlbumView, ShelfItem, ShelfPager
- `Views/Album/SongVideoSwitch.swift`: SongVideoChoice, SongVideoSwitchButton
- `Views/Album/TagEditorPopoverView.swift`: TagEditorPopoverView, TagEditorPopoverView.Mode
- `Views/Album/ZoomCoverHost.swift`: ZoomCoverGrow, ZoomCoverHost

## Types

### ActionPill (struct)

Declared: `Views/Album/AlbumActionRow.swift:155`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 4

Uses: ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let icon: String` (Views/Album/AlbumActionRow.swift:156)
- `let title: String` (Views/Album/AlbumActionRow.swift:157)
- `var transparent` (Views/Album/AlbumActionRow.swift:158)
- `let action: () -> Void` (Views/Album/AlbumActionRow.swift:159)
- `var body: some View` (Views/Album/AlbumActionRow.swift:162)

### ActionWheel (struct)

Declared: `Views/Album/AlbumActionRow.swift:212`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: ActionPill, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let carts: [WheelCart]` (Views/Album/AlbumActionRow.swift:213)
- `var startsOnSecond` (Views/Album/AlbumActionRow.swift:214)
- `var onFace: ((Int) -> Void)?` (Views/Album/AlbumActionRow.swift:215)
- `static let tilt` (Views/Album/AlbumActionRow.swift:227)
- `static let radius: CGFloat` (Views/Album/AlbumActionRow.swift:228)
- `static let lift: CGFloat` (Views/Album/AlbumActionRow.swift:229)
- `static let camera: Double` (Views/Album/AlbumActionRow.swift:230)
- `static let span: CGFloat` (Views/Album/AlbumActionRow.swift:231)
- `static let flickPerTurn: CGFloat` (Views/Album/AlbumActionRow.swift:232)
- `static let maxExtraTurns` (Views/Album/AlbumActionRow.swift:233)
- `static let settle: Double` (Views/Album/AlbumActionRow.swift:234)
- `static let ticks: Double` (Views/Album/AlbumActionRow.swift:235)
- `static let pairShift: CGFloat` (Views/Album/AlbumActionRow.swift:236)
- `static let fastTicks: Double` (Views/Album/AlbumActionRow.swift:237)
- `var body: some View` (Views/Album/AlbumActionRow.swift:243)
- `static func face(_ angle: Double) -> Int` (Views/Album/AlbumActionRow.swift:268)
- `static func springCurve(_ t: Double) -> Double` (Views/Album/AlbumActionRow.swift:272)

### AlbumActionRow (struct)

Declared: `Views/Album/AlbumActionRow.swift:4`

Used by 2 files: `Views/Album/AlbumDetailView.swift` 1, `Views/Settings/DirectoryListingView.swift` 1

Uses: ActionPill, ActionWheel, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let hasThird: Bool` (Views/Album/AlbumActionRow.swift:5)
- `var hidesSide` (Views/Album/AlbumActionRow.swift:6)
- `let onPlay: () -> Void` (Views/Album/AlbumActionRow.swift:7)
- `let onShuffle: () -> Void` (Views/Album/AlbumActionRow.swift:8)
- `let third: () -> Third` (Views/Album/AlbumActionRow.swift:9)
- `var body: some View` (Views/Album/AlbumActionRow.swift:11)

### AlbumArtistsPopover (struct)

Declared: `Views/Album/AlbumArtistsPopover.swift:3`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: ArtistPhotoView, PickList, PickListPopover, TrailingSwipeMarker.View

- `let names: [String]` (Views/Album/AlbumArtistsPopover.swift:4)
- `let onPick: (String) -> Void` (Views/Album/AlbumArtistsPopover.swift:5)
- `var body: some View` (Views/Album/AlbumArtistsPopover.swift:7)

### AlbumBackdrop (struct)

Declared: `Views/Album/AlbumBackdrop.swift:38`

Used by 3 files: `Views/Album/AlbumDetailView.swift` 1, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1

Uses: AlbumBackdropBlur, ArtworkCache, ArtworkView, Design, DiscBackdropLayer, DiscBackdropTops, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, Palette, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let url: URL?` (Views/Album/AlbumBackdrop.swift:39)
- `func makeUIView(context: Context) -> TouchlessView` (Views/Album/AlbumBackdrop.swift:41)
- `func updateUIView(_ container: TouchlessView, context: Context)` (Views/Album/AlbumBackdrop.swift:51)
- `func makeCoordinator() -> Coordinator` (Views/Album/AlbumBackdrop.swift:57)

### AlbumBackdrop.Coordinator (class)

Declared: `Views/Album/AlbumBackdrop.swift:59`

Used by: not traced (another type has the same name).

Uses: AlbumBackdropBlur, ArtworkCache, ArtworkView, Design, DiscBackdropLayer, DiscBackdropTops, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, Palette, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var url: URL?` (Views/Album/AlbumBackdrop.swift:60)

### AlbumBackdropBlur (enum)

Declared: `Views/Album/AlbumBackdrop.swift:125`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 2

Uses: AlbumBackdrop, ArtworkCache, ArtworkView, Design, DiscBackdropLayer, DiscBackdropTops, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, Palette, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static let canvasScale` (Views/Album/AlbumBackdrop.swift:129)
- `static func cached(_ url: URL?) -> UIImage?` (Views/Album/AlbumBackdrop.swift:144)
- `static func prepare(_ url: URL?)` (Views/Album/AlbumBackdrop.swift:149)
- `static func load(_ url: URL) async -> UIImage?` (Views/Album/AlbumBackdrop.swift:155)

### AlbumDescription (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:36`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumMenuAction, AlbumQuality, Design, Design.Space, Design.TextSize, LosslessGlyph, MusicBackend, Palette, PlayingMark, QualityPopover, SocialFriends.State, TrailingSwipeMarker.View

- `let text: String` (Views/Album/AlbumDetailPieces.swift:37)
- `var body: some View` (Views/Album/AlbumDetailPieces.swift:72)

### AlbumDetailView (struct)

Declared: `Views/Album/AlbumDetailView.swift:14`

Used by 6 files: `Views/Album/LocalAlbumView.swift` 8, `Views/Album/OnlineAlbumView.swift` 1, `Views/Create/CreateView.swift` 1, `Views/Library/FavoritesView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PlaylistsView.swift` 1

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumArtistTarget, AlbumArtistsPopover, AlbumBackdrop, AlbumDescription, AlbumDockFlight, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDrawClock, AlbumEditCart, AlbumLightLayout, AlbumLightMatch, AlbumMenuAction, AlbumOfflineCopies, AlbumPageLink, AlbumRowDownload, AlbumRowRule, AlbumSection, ArtistCredits, ArtistPageView, ArtworkView, CircleActionButton, CoverEditButtons, DebugSnapshot, DeleteFromLibraryLabel, Design, Design.Control, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, DiscBackdropLayer, DiscBackdropTops, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, ExplicitBadge, FavoriteSymbol, FavoritesStore, LazyMenuItems, LibraryPin, LibraryState, LosslessGlyph, OfflineDownloadManager, OnlineArtist, OnlineArtistView, Palette, PinMenuItem, QualityPopover, QualityTip, RowDownloadAccessory, SearchService.Section, SocialFriends.State, SongFooter, SongLength, SongRow, SongRow.DividerStyle, SongVideoSwitchButton, TileLabel, TopBarButton, TopBarMenu, TouchLog, TrackDownloadStatus, TrackSwipeTip, TrailingSwipeMarker.View, TransitionEndProbe, WheelCart

- `let album: Album` (Views/Album/AlbumDetailView.swift:15)
- `var onPlay: (() -> Void)?` (Views/Album/AlbumDetailView.swift:29)
- `var onShuffle: (() -> Void)?` (Views/Album/AlbumDetailView.swift:30)
- `var onPlayAfter: (() -> Void)?` (Views/Album/AlbumDetailView.swift:33)
- `var onSelectSong: ((Int) -> Void)?` (Views/Album/AlbumDetailView.swift:34)
- `var menuActions: [AlbumMenuAction]` (Views/Album/AlbumDetailView.swift:37)
- `var opensArtistPage: Bool` (Views/Album/AlbumDetailView.swift:38)
- `var artistTarget: ((String) -> AlbumArtistTarget)?` (Views/Album/AlbumDetailView.swift:39)
- `var onAddSongToPlaylist: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:42)
- `var onMoveSongToPlaylist: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:43)
- `var onDownloadSong: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:45)
- `var onEditSongTags: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:47)
- `var onShowSongInfo: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:49)
- `var onReportSong: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:50)
- `var onDeleteSong: ((Song) -> Void)?` (Views/Album/AlbumDetailView.swift:53)
- `var onArchiveSong: ((Song) -> Bool)?` (Views/Album/AlbumDetailView.swift:58)
- `var onReorderSongs: (([String]) -> Void)?` (Views/Album/AlbumDetailView.swift:62)
- `var headerTrailing: AnyView?` (Views/Album/AlbumDetailView.swift:76)
- `var duplicateCopies: ((Song) -> [SongDuplicate])?` (Views/Album/AlbumDetailView.swift:82)
- `var onArchiveDuplicate: ((String) -> Bool)?` (Views/Album/AlbumDetailView.swift:86)
- `var deleteAlbumAction: AlbumMenuAction?` (Views/Album/AlbumDetailView.swift:90)
- `var onDeleteAlbumFromLibrary: (() -> Void)?` (Views/Album/AlbumDetailView.swift:96)
- `var activeSourceID: String?` (Views/Album/AlbumDetailView.swift:100)
- `var activeIsPlaying: Bool` (Views/Album/AlbumDetailView.swift:103)
- `var onDownloadAlbum: (() -> Void)?` (Views/Album/AlbumDetailView.swift:106)
- `var onCancelAlbumDownload: (() -> Void)?` (Views/Album/AlbumDetailView.swift:107)
- `var onAddAlbumToLibrary: (() -> Void)?` (Views/Album/AlbumDetailView.swift:110)
- `var onShareAlbum: (() -> Void)?` (Views/Album/AlbumDetailView.swift:113)
- `var editCart: AlbumEditCart?` (Views/Album/AlbumDetailView.swift:114)
- `var libraryPin: LibraryPin?` (Views/Album/AlbumDetailView.swift:115)
- `var moreByTitle: String?` (Views/Album/AlbumDetailView.swift:118)
- `var moreByAlbums: [RelatedAlbum]` (Views/Album/AlbumDetailView.swift:120)
- `var otherVersions: [RelatedAlbum]` (Views/Album/AlbumDetailView.swift:122)
- `var relatedDestination: ((RelatedAlbum) -> AnyView)?` (Views/Album/AlbumDetailView.swift:125)
- `var popularSongs: [Song]?` (Views/Album/AlbumDetailView.swift:177)
- `init(album: Album, opensArtistPage: Bool = true, artistTarget: ((String) -> AlbumArtistTarget)? = nil, onPlay: (() -> Void)? = nil, onShuffle: (() -> Void)? = nil, onPlayAfter: (() -> Void)? = nil, onSelectSong: ((Int) -> Void)? = nil, menuActions: [AlbumMenuAction] = [], onAddSongToPlaylist: ((Song) -> Void)? = nil, onMoveSongToPlaylist: ((Song) -> Void)? = nil, onDownloadSong: ((Song) -> Void)? = nil, onEditSongTags: ((Song) -> Void)? = nil, onShowSongInfo: ((Song) -> Void)? = nil, onReportSong: ((Song) -> Void)? = nil, onDeleteSong: ((Song) -> Void)? = nil, onArchiveSong: ((Song) -> Bool)? = nil, onReorderSongs: (([String]) -> Void)? = nil, headerTrailing: AnyView? = nil, duplicateCopies: ((Song) -> [SongDuplicate])? = nil, onArchiveDuplicate: ((String) -> Bool)? = nil, deleteAlbumAction: AlbumMenuAction? = nil, onDeleteAlbumFromLibrary: (() -> Void)? = nil, activeSourceID: String? = nil, activeIsPlaying: Bool = true, onDownloadAlbum: (() -> Void)? = nil, onCancelAlbumDownload: (() -> Void)? = nil, onAddAlbumToLibrary: (() -> Void)? = nil, onShareAlbum: (() -> Void)? = nil, editCart: AlbumEditCart? = nil, libraryPin: LibraryPin? = nil, moreByTitle: String? = nil, moreByAlbums: [RelatedAlbum] = [], otherVersions: [RelatedAlbum] = [], relatedDestination: ((RelatedAlbum) -> AnyView)? = nil, popularSongs: [Song]? = nil)` (Views/Album/AlbumDetailView.swift:179)
- `var body: some View` (Views/Album/AlbumDetailView.swift:450)

### AlbumDetailView.RelatedAlbum (struct)

Declared: `Views/Album/AlbumDetailView.swift:1720`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 6

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumArtistTarget, AlbumArtistsPopover, AlbumBackdrop, AlbumDescription, AlbumDetailView.SongDuplicate, AlbumDockFlight, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDrawClock, AlbumEditCart, AlbumLightLayout, AlbumLightMatch, AlbumMenuAction, AlbumOfflineCopies, AlbumPageLink, AlbumRowDownload, AlbumRowRule, AlbumSection, ArtistCredits, ArtistPageView, ArtworkView, CircleActionButton, CoverEditButtons, DebugSnapshot, DeleteFromLibraryLabel, Design, Design.Control, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, DiscBackdropLayer, DiscBackdropTops, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, ExplicitBadge, FavoriteSymbol, FavoritesStore, LazyMenuItems, LibraryPin, LibraryState, LosslessGlyph, OfflineDownloadManager, OnlineArtist, OnlineArtistView, Palette, PinMenuItem, QualityPopover, QualityTip, RowDownloadAccessory, SearchService.Section, SocialFriends.State, SongFooter, SongLength, SongRow, SongRow.DividerStyle, SongVideoSwitchButton, TileLabel, TopBarButton, TopBarMenu, TouchLog, TrackDownloadStatus, TrackSwipeTip, TrailingSwipeMarker.View, TransitionEndProbe, WheelCart

- `let id: String` (Views/Album/AlbumDetailView.swift:1721)
- `let title: String` (Views/Album/AlbumDetailView.swift:1722)
- `let artists: String` (Views/Album/AlbumDetailView.swift:1723)
- `var artworkURL: URL?` (Views/Album/AlbumDetailView.swift:1724)

### AlbumDetailView.SongDuplicate (struct)

Declared: `Views/Album/AlbumDetailView.swift:66`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumArtistTarget, AlbumArtistsPopover, AlbumBackdrop, AlbumDescription, AlbumDetailView.RelatedAlbum, AlbumDockFlight, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDrawClock, AlbumEditCart, AlbumLightLayout, AlbumLightMatch, AlbumMenuAction, AlbumOfflineCopies, AlbumPageLink, AlbumRowDownload, AlbumRowRule, AlbumSection, ArtistCredits, ArtistPageView, ArtworkView, CircleActionButton, CoverEditButtons, DebugSnapshot, DeleteFromLibraryLabel, Design, Design.Control, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, DiscBackdropLayer, DiscBackdropTops, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, ExplicitBadge, FavoriteSymbol, FavoritesStore, LazyMenuItems, LibraryPin, LibraryState, LosslessGlyph, OfflineDownloadManager, OnlineArtist, OnlineArtistView, Palette, PinMenuItem, QualityPopover, QualityTip, RowDownloadAccessory, SearchService.Section, SocialFriends.State, SongFooter, SongLength, SongRow, SongRow.DividerStyle, SongVideoSwitchButton, TileLabel, TopBarButton, TopBarMenu, TouchLog, TrackDownloadStatus, TrackSwipeTip, TrailingSwipeMarker.View, TransitionEndProbe, WheelCart

- `let sourceID: String` (Views/Album/AlbumDetailView.swift:67)
- `let albumTitle: String` (Views/Album/AlbumDetailView.swift:68)
- `var id: String` (Views/Album/AlbumDetailView.swift:69)

### AlbumDockFlight (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:181`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let homeRow: DockHomeRow` (Views/Album/AlbumRowDownloads.swift:182)
- `let slots: [Int]` (Views/Album/AlbumRowDownloads.swift:183)
- `let dockFrames: [Int: CGRect]` (Views/Album/AlbumRowDownloads.swift:184)
- `let target: CGFloat` (Views/Album/AlbumRowDownloads.swift:185)
- `let pillTitle: String?` (Views/Album/AlbumRowDownloads.swift:186)
- `let home: (Int, CGRect) -> CGPoint` (Views/Album/AlbumRowDownloads.swift:187)
- `let onSettled: (CGFloat) -> Void` (Views/Album/AlbumRowDownloads.swift:188)
- `let glyph: (Int) -> Glyph` (Views/Album/AlbumRowDownloads.swift:189)
- `init(homeRow: DockHomeRow, slots: [Int], dockFrames: [Int: CGRect], target: CGFloat, pillTitle: String?, home: (Int, CGRect) -> CGPoint, onSettled: (CGFloat) -> Void, glyph: (Int) -> Glyph)` (Views/Album/AlbumRowDownloads.swift:192)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:206)

### AlbumDockFlyer (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:128`

Used by: no other file.

Uses: AlbumDockFlight, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let from: CGPoint` (Views/Album/AlbumRowDownloads.swift:129)
- `let to: CGPoint` (Views/Album/AlbumRowDownloads.swift:130)
- `var progress: CGFloat` (Views/Album/AlbumRowDownloads.swift:131)
- `let title: String?` (Views/Album/AlbumRowDownloads.swift:132)
- `let glyph: () -> Glyph` (Views/Album/AlbumRowDownloads.swift:133)
- `nonisolated var animatableData: CGFloat` (Views/Album/AlbumRowDownloads.swift:135)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:163)

### AlbumDownloadControl (struct)

Declared: `Views/Album/AlbumActionMenu.swift:13`

Used by 2 files: `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumRowDownloads.swift` 1

Uses: AddToPlaylist, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let phase: AlbumDownloadPhase` (Views/Album/AlbumActionMenu.swift:14)
- `let fraction: Double` (Views/Album/AlbumActionMenu.swift:16)
- `let action: () -> Void` (Views/Album/AlbumActionMenu.swift:17)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:30)

### AlbumDownloadHost (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:41`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let songs: [Song]` (Views/Album/AlbumRowDownloads.swift:54)
- `let phase: AlbumDownloadPhase?` (Views/Album/AlbumRowDownloads.swift:55)
- `let onSettled: () -> Void` (Views/Album/AlbumRowDownloads.swift:56)
- `let action: (AlbumDownloadPhase) -> Void` (Views/Album/AlbumRowDownloads.swift:57)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:59)

### AlbumDownloadIcon (struct)

Declared: `Views/Album/LocalAlbumView.swift:643`

Used by 2 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumMergerSheet, AlbumOfflineCopies, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumVersions, AlbumVersionsPage, AppleEffectOverlay.V, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryScanner, LibraryState, LocalAlbum, LocalAlbumPageModel, LocalAlbumView, MediaItem, MediaLibrary, MediaLibrary.DuplicateCopy, MusicBackend, OfflineDownloadManager, ShareKit, ShareText, SocialFriends.State, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `static let side: CGFloat` (Views/Album/LocalAlbumView.swift:644)
- `let tracks: [MediaItem]` (Views/Album/LocalAlbumView.swift:645)
- `let label: String` (Views/Album/LocalAlbumView.swift:646)
- `var body: some View` (Views/Album/LocalAlbumView.swift:652)

### AlbumDrawClock (enum)

Declared: `Views/Album/AlbumDrawClock.swift:6`

Used by 5 files: `Debug/FrameHitchMeter.swift` 2, `Views/Album/AlbumDetailView.swift` 8, `Views/Album/AlbumSongRow.swift` 2, `Views/Album/AlbumZoomPush.swift` 4, `Views/Album/LocalAlbumView.swift` 4

Uses: AlbumLandingMeter, ArtworkCache, ArtworkView, FrameHitchMeter, TouchLog, TrailingSwipeMarker.View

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

Used by 2 files: `Views/Album/AlbumDetailView.swift` 3, `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumMoveTarget, CoverEditButtons, Design, Design.Space, TrailingSwipeMarker.View

- `let onEdit: () -> Void` (Views/Album/AlbumEditPieces.swift:4)
- `let onArtwork: () -> Void` (Views/Album/AlbumEditPieces.swift:5)
- `let onMerge: () -> Void` (Views/Album/AlbumEditPieces.swift:6)
- `var editingCover` (Views/Album/AlbumEditPieces.swift:7)
- `var onChoosePhoto: () -> Void` (Views/Album/AlbumEditPieces.swift:8)
- `var onPasteCover: () -> Void` (Views/Album/AlbumEditPieces.swift:9)
- `var reordering` (Views/Album/AlbumEditPieces.swift:10)
- `var onSave: () -> Void` (Views/Album/AlbumEditPieces.swift:11)
- `var onCancel: () -> Void` (Views/Album/AlbumEditPieces.swift:12)
- `var startsOnEditSide` (Views/Album/AlbumEditPieces.swift:13)
- `var onReorder: ([String]) -> Void` (Views/Album/AlbumEditPieces.swift:14)
- `var moveTargets: [AlbumMoveTarget]` (Views/Album/AlbumEditPieces.swift:15)
- `var onMoveSong: (Song, String) -> Void` (Views/Album/AlbumEditPieces.swift:16)
- `var onUpload: (() -> Void)?` (Views/Album/AlbumEditPieces.swift:17)
- `static func drop(onEdit: () -> Void, onUpload: () -> Void) -> AlbumEditCart` (Views/Album/AlbumEditPieces.swift:19)

### AlbumEditDot (struct)

Declared: `Views/Album/AlbumEditPanel.swift:322`

Used by: no other file.

Uses: AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, ArtworkLimits, ArtworkStore, BottomChromeTop, BoxRowPlace, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Page, Design.Space, DestructiveButton, ImageStore, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaLibrary, SearchService.Section, SettingsSongRow, SocialFriends.State, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView, Work

- `let action: () -> Void` (Views/Album/AlbumEditPanel.swift:323)
- `var body: some View` (Views/Album/AlbumEditPanel.swift:325)

### AlbumEditDotLayer (struct)

Declared: `Views/Album/AlbumEditPanel.swift:388`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumEditDot, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, ArtworkLimits, ArtworkStore, BottomChromeTop, BoxRowPlace, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Page, Design.Space, DestructiveButton, ImageStore, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaLibrary, SearchService.Section, SettingsSongRow, SocialFriends.State, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView, Work

- `let shown: Bool` (Views/Album/AlbumEditPanel.swift:389)
- `let onTap: () -> Void` (Views/Album/AlbumEditPanel.swift:390)
- `var body: some View` (Views/Album/AlbumEditPanel.swift:393)

### AlbumEditDraft (class)

Declared: `Views/Album/AlbumEditPanel.swift:68`; extended: `Views/Album/AlbumEditPanel.swift:338`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 3

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, ArtworkLimits, ArtworkStore, BottomChromeTop, BoxRowPlace, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Page, Design.Space, DestructiveButton, ImageStore, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaLibrary, SearchService.Section, SettingsSongRow, SocialFriends.State, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView, Work

- `let albumID: String` (Views/Album/AlbumEditPanel.swift:78)
- `private(set) var saved: Fields` (Views/Album/AlbumEditPanel.swift:79)
- `var fields: Fields` (Views/Album/AlbumEditPanel.swift:85)
- `init(album: LocalAlbum)` (Views/Album/AlbumEditPanel.swift:89)
- `var hasChanges: Bool` (Views/Album/AlbumEditPanel.swift:101)
- `var canUndo: Bool` (Views/Album/AlbumEditPanel.swift:102)
- `var canRedo: Bool` (Views/Album/AlbumEditPanel.swift:103)
- `var staying: [String]` (Views/Album/AlbumEditPanel.swift:104)
- `var leaving: [String]` (Views/Album/AlbumEditPanel.swift:105)
- `func undo()` (Views/Album/AlbumEditPanel.swift:107)
- `func redo()` (Views/Album/AlbumEditPanel.swift:113)
- `func setOrder(_ ids: [String])` (Views/Album/AlbumEditPanel.swift:119)
- `func send(_ songID: String, to albumID: String?)` (Views/Album/AlbumEditPanel.swift:125)
- `func save()` (Views/Album/AlbumEditPanel.swift:129)
- `static func moveTargets(excluding albumID: String) -> [AlbumMoveTarget]` (Views/Album/AlbumEditPanel.swift:339)

### AlbumEditDraft.Fields (struct)

Declared: `Views/Album/AlbumEditPanel.swift:69`

Used by: no other file.

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, ArtworkLimits, ArtworkStore, BottomChromeTop, BoxRowPlace, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Page, Design.Space, DestructiveButton, ImageStore, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaLibrary, SearchService.Section, SettingsSongRow, SocialFriends.State, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView, Work

- `var title` (Views/Album/AlbumEditPanel.swift:70)
- `var artist` (Views/Album/AlbumEditPanel.swift:71)
- `var genre` (Views/Album/AlbumEditPanel.swift:72)
- `var year` (Views/Album/AlbumEditPanel.swift:73)
- `var order: [String]` (Views/Album/AlbumEditPanel.swift:74)
- `var moves: [String: String]` (Views/Album/AlbumEditPanel.swift:75)

### AlbumEditPanel (struct)

Declared: `Views/Album/AlbumEditPanel.swift:211`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEdits, AlbumMoveTarget, AlbumPresentation, ArtworkLimits, ArtworkStore, BottomChromeTop, BoxRowPlace, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Page, Design.Space, DestructiveButton, ImageStore, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaLibrary, SearchService.Section, SettingsSongRow, SocialFriends.State, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView, Work

- `let draft: AlbumEditDraft` (Views/Album/AlbumEditPanel.swift:212)
- `var onReset: () -> Void` (Views/Album/AlbumEditPanel.swift:213)
- `var body: some View` (Views/Album/AlbumEditPanel.swift:222)

### AlbumEditPanel.Tab (enum)

Declared: `Views/Album/AlbumEditPanel.swift:215`

Used by 2 files: `App/ContentView.swift` 2, `Views/Shared/HandIcons.swift` 1

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEdits, AlbumMoveTarget, AlbumPresentation, ArtworkLimits, ArtworkStore, BottomChromeTop, BoxRowPlace, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Page, Design.Space, DestructiveButton, ImageStore, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaLibrary, SearchService.Section, SettingsSongRow, SocialFriends.State, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView, Work

Cases: info, trim

### AlbumEdits (enum)

Declared: `Views/Album/AlbumEditPanel.swift:7`

Used by 3 files: `Views/Album/LocalAlbumView.swift` 3, `Views/Album/TagEditorPopoverView.swift` 3, `Views/Library/LibraryAlbumOrdering.swift` 1

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumMoveTarget, AlbumPresentation, ArtworkLimits, ArtworkStore, BottomChromeTop, BoxRowPlace, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Page, Design.Space, DestructiveButton, ImageStore, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaLibrary, SearchService.Section, SettingsSongRow, SocialFriends.State, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView, Work

- `static func storeCover(albumTitle: String, disc: Int, _ makeData: () async -> Data?) async -> URL?` (Views/Album/AlbumEditPanel.swift:8)
- `static func pastedCover() -> (() async -> Data?)?` (Views/Album/AlbumEditPanel.swift:19)
- `static func applyCover(_ file: URL, to album: LocalAlbum)` (Views/Album/AlbumEditPanel.swift:32)
- `static func resetTags(of album: LocalAlbum)` (Views/Album/AlbumEditPanel.swift:46)
- `static func refresh()` (Views/Album/AlbumEditPanel.swift:58)

### AlbumLandingMeter (class)

Declared: `Views/Album/AlbumDrawClock.swift:95`

Used by: no other file.

Uses: AlbumDrawClock, ArtworkCache, ArtworkView, FrameHitchMeter, TouchLog, TrailingSwipeMarker.View

- `static let shared` (Views/Album/AlbumDrawClock.swift:96)
- `func start()` (Views/Album/AlbumDrawClock.swift:105)

### AlbumLightLayout (enum)

Declared: `Views/Album/AlbumLight.swift:5`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 8

Uses: AlbumLightMatch, AlbumRowRule, AlbumRowRule.RuleView, Design, TouchLog, TouchlessRepresentable, TouchlessView, TransitionEndProbe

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

Uses: AlbumLightLayout, AlbumRowRule, AlbumRowRule.RuleView, Design, TouchLog, TouchlessRepresentable, TouchlessView, TransitionEndProbe

- `var pageGlobalY: CGFloat` (Views/Album/AlbumLight.swift:43)
- `func recordLight(header: CGRect)` (Views/Album/AlbumLight.swift:50)
- `func recordLight(firstRow: CGFloat)` (Views/Album/AlbumLight.swift:54)
- `func recordList(header: CGRect)` (Views/Album/AlbumLight.swift:58)
- `func recordList(firstRow: CGFloat)` (Views/Album/AlbumLight.swift:64)

### AlbumMenuAction (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:150`

Used by 6 files: `Views/Album/AlbumDetailView.swift` 4, `Views/Album/LocalAlbumView.swift` 5, `Views/Album/OnlineAlbumView.swift` 5, `Views/Create/CreateView.swift` 2, `Views/Library/OnlinePlaylistView.swift` 4, `Views/Library/PlaylistsView.swift` 3

Uses: AlbumDescription, AlbumQuality, Design, Design.Space, Design.TextSize, LosslessGlyph, MusicBackend, Palette, PlayingMark, QualityPopover, SocialFriends.State, TrailingSwipeMarker.View

- `let id: String` (Views/Album/AlbumDetailPieces.swift:151)
- `let title: String` (Views/Album/AlbumDetailPieces.swift:152)
- `let icon: String` (Views/Album/AlbumDetailPieces.swift:153)
- `var role: ButtonRole?` (Views/Album/AlbumDetailPieces.swift:154)
- `let action: () -> Void` (Views/Album/AlbumDetailPieces.swift:155)
- `init(id: String? = nil, title: String, icon: String, role: ButtonRole? = nil, action: () -> Void)` (Views/Album/AlbumDetailPieces.swift:157)

### AlbumMergerSheet (struct)

Declared: `Views/Album/AlbumMergerView.swift:248`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumMergeSuggestions, AlbumMergerView, ArtworkView, DatabaseStore, DatabaseStore.MergeRecord, Design, Design.List, Design.Space, LibraryState, LibraryWriter, LocalAlbum, MediaLibrary, ModSettings, SearchService.Section, SocialFriends.State, TrailingSwipeMarker.View

- `let sourceAlbum: LocalAlbum?` (Views/Album/AlbumMergerView.swift:249)
- `var body: some View` (Views/Album/AlbumMergerView.swift:251)

### AlbumMergerView (struct)

Declared: `Views/Album/AlbumMergerView.swift:7`

Used by 1 files: `Views/QueueTab/QueueFileRows.swift` 1

Uses: AlbumMergeSuggestions, AlbumMergerSheet, ArtworkView, DatabaseStore, DatabaseStore.MergeRecord, Design, Design.List, Design.Space, LibraryState, LibraryWriter, LocalAlbum, MediaLibrary, ModSettings, SearchService.Section, SocialFriends.State, TrailingSwipeMarker.View

- `var sourceAlbum: LocalAlbum?` (Views/Album/AlbumMergerView.swift:8)
- `var showsCancelButton` (Views/Album/AlbumMergerView.swift:9)
- `var dismissAfterMerge` (Views/Album/AlbumMergerView.swift:10)
- `var fitsSheet` (Views/Album/AlbumMergerView.swift:11)
- `var body: some View` (Views/Album/AlbumMergerView.swift:100)

### AlbumMoveTarget (struct)

Declared: `Views/Album/AlbumEditPieces.swift:24`

Used by 1 files: `Views/Album/AlbumEditPanel.swift` 2

Uses: AlbumEditCart, CoverEditButtons, Design, Design.Space, TrailingSwipeMarker.View

- `let id: String` (Views/Album/AlbumEditPieces.swift:25)
- `let title: String` (Views/Album/AlbumEditPieces.swift:26)

### AlbumOfflineCopies (enum)

Declared: `Views/Album/AlbumActionMenu.swift:197`

Used by 3 files: `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumDetailView.swift` 1, `Views/Album/LocalAlbumView.swift` 2

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `static func downloadedPaths(forIDs ids: [String]) -> [String]` (Views/Album/AlbumActionMenu.swift:200)
- `static func hasDownloads(_ ids: [String]) -> Bool` (Views/Album/AlbumActionMenu.swift:220)
- `static func remove(_ ids: [String]) async` (Views/Album/AlbumActionMenu.swift:229)
- `static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool` (Views/Album/AlbumActionMenu.swift:259)

### AlbumOpenClock (enum)

Declared: `Views/Album/AlbumZoomPush.swift:6`

Used by 1 files: `Views/Album/AlbumPageHost.swift` 4

Uses: AlbumBackdropBlur, AlbumDrawClock, AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageHost, AlbumPageNavigator, AlbumPageRetirement, AlbumVersionsPage, AlbumZoomGrid, ArtworkView, Design.Page, FrameHitchMeter, LaunchProbe, LocalAlbum, TouchLog, TouchlessController, TouchlessControllerRepresentable, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, ZoomCoverGrow, ZoomCoverHost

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

Uses: AlbumPageActivity, AlbumPageDestination, AlbumPageDismiss, AlbumPageDismissAction, AlbumPageLink, AlbumPageNavigator, Design.Page, TrailingSwipeMarker.View

- `let close: () -> Void` (Views/Album/AlbumPageLink.swift:4)
- `var follow: ((CGSize) -> Void)?` (Views/Album/AlbumPageLink.swift:5)
- `var release: ((Bool) -> Void)?` (Views/Album/AlbumPageLink.swift:6)

### AlbumPageDestination (struct)

Declared: `Views/Album/AlbumPageLink.swift:54`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 1

Uses: AlbumPageActivity, AlbumPageCloser, AlbumPageDismiss, AlbumPageDismissAction, AlbumPageLink, AlbumPageNavigator, Design.Page, TrailingSwipeMarker.View

- `var item: Item?` (Views/Album/AlbumPageLink.swift:55)
- `let page: (Item) -> Page` (Views/Album/AlbumPageLink.swift:56)
- `func body(content: Content) -> some View` (Views/Album/AlbumPageLink.swift:59)

### AlbumPageDismiss (struct)

Declared: `Views/Album/AlbumPageLink.swift:18`

Used by 2 files: `Views/Album/LocalAlbumView.swift` 1, `Views/Search/SearchView.swift` 1

Uses: AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageDismissAction, AlbumPageLink, AlbumPageNavigator, Design.Page, TrailingSwipeMarker.View

- `var wrappedValue: AlbumPageDismissAction` (Views/Album/AlbumPageLink.swift:22)

### AlbumPageDismissAction (struct)

Declared: `Views/Album/AlbumPageLink.swift:25`

Used by: no other file.

Uses: AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageDismiss, AlbumPageLink, AlbumPageNavigator, Design.Page, TrailingSwipeMarker.View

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

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageDismiss, AlbumPageDismissAction, AlbumPageNavigator, Design.Page, TrailingSwipeMarker.View

- `let destination: () -> Destination` (Views/Album/AlbumPageLink.swift:41)
- `let label: () -> Label` (Views/Album/AlbumPageLink.swift:42)
- `var body: some View` (Views/Album/AlbumPageLink.swift:45)

### AlbumPageNavigator (struct)

Declared: `Views/Album/AlbumZoomPush.swift:247`

Used by 1 files: `Views/Album/AlbumPageLink.swift` 1

Uses: AlbumBackdropBlur, AlbumDrawClock, AlbumOpenClock, AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageHost, AlbumPageRetirement, AlbumVersionsPage, AlbumZoomGrid, ArtworkView, Design.Page, FrameHitchMeter, LaunchProbe, LocalAlbum, TouchLog, TouchlessController, TouchlessControllerRepresentable, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, ZoomCoverGrow, ZoomCoverHost

- `weak var nav: UINavigationController?` (Views/Album/AlbumZoomPush.swift:248)
- `func push<Page: View>(_ page: Page, zoomSource: (() -> UIView?)? = nil)` (Views/Album/AlbumZoomPush.swift:250)
- `func push(_ host: AlbumPageHost)` (Views/Album/AlbumZoomPush.swift:254)
- `func makeHost<Page: View>(_ page: Page, name: String = "", zoomSource: (() -> UIView?)? = nil) -> AlbumPageHost` (Views/Album/AlbumZoomPush.swift:266)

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

Used by 13 files: `Debug/LaunchHooks.swift` 2, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumEditPanel.swift` 2, `Views/Album/LocalAlbumView.swift` 3, `Views/Album/OnlineAlbumView.swift` 2, `Views/Artist/LocalArtistSections.swift` 1, `Views/Create/CreateView.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PlaylistsView.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 1, `Views/Search/SearchView.swift` 1

Uses: AlbumDownloads, DownloadPlan, MediaItem, SongLength, SongVideoPairs, TrackerRules

- `static func makeSong(from track: MediaItem, index: Int, albumArtists: String? = nil) -> Song` (Views/Album/AlbumPresentation.swift:7)
- `static func canonicalOrder(_ tracks: [MediaItem]) -> [MediaItem]` (Views/Album/AlbumPresentation.swift:91)
- `static func makeAlbum(title: String, artists: String, artworkURL: URL?, tracks: [MediaItem], placeholderCount: Int? = nil, fallbackGenreYear: String? = nil) -> Album` (Views/Album/AlbumPresentation.swift:112)
- `static func makePlaylistAlbum(name: String, curator: String = "By You", artworkURL: URL?, tracks: [MediaItem]) -> Album` (Views/Album/AlbumPresentation.swift:152)

### AlbumRowDownload (enum)

Declared: `Views/Album/AlbumRowDownloads.swift:5`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `static func status(_ song: Song) -> TrackDownloadStatus` (Views/Album/AlbumRowDownloads.swift:6)
- `static func statuses(_ songs: [Song]) -> [TrackDownloadStatus]` (Views/Album/AlbumRowDownloads.swift:10)

### AlbumRowRule (struct)

Declared: `Views/Album/AlbumLight.swift:89`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 4

Uses: AlbumLightLayout, AlbumLightMatch, Design, TouchLog, TouchlessRepresentable, TouchlessView, TransitionEndProbe

- `static let color` (Views/Album/AlbumLight.swift:90)
- `func makeUIView(context: Context) -> RuleView` (Views/Album/AlbumLight.swift:92)
- `func updateUIView(_ view: RuleView, context: Context)` (Views/Album/AlbumLight.swift:93)

### AlbumRowRule.RuleView (class)

Declared: `Views/Album/AlbumLight.swift:95`

Used by: no other file.

Uses: AlbumLightLayout, AlbumLightMatch, Design, TouchLog, TouchlessRepresentable, TouchlessView, TransitionEndProbe

- `override var frame: CGRect` (Views/Album/AlbumLight.swift:98)
- `override var center: CGPoint` (Views/Album/AlbumLight.swift:102)
- `override init(frame: CGRect)` (Views/Album/AlbumLight.swift:106)
- `required init?(coder: NSCoder)` (Views/Album/AlbumLight.swift:112)
- `override func didMoveToWindow()` (Views/Album/AlbumLight.swift:114)
- `override func layoutSubviews()` (Views/Album/AlbumLight.swift:119)

### AlbumVersionsPage (struct)

Declared: `Views/Album/LocalAlbumView.swift:703`

Used by 2 files: `App/ContentView.swift` 1, `Views/Album/AlbumZoomPush.swift` 1

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumMergerSheet, AlbumOfflineCopies, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumVersions, AppleEffectOverlay.V, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryScanner, LibraryState, LocalAlbum, LocalAlbumPageModel, LocalAlbumView, MediaItem, MediaLibrary, MediaLibrary.DuplicateCopy, MusicBackend, OfflineDownloadManager, ShareKit, ShareText, SocialFriends.State, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `let album: LocalAlbum` (Views/Album/LocalAlbumView.swift:704)
- `init(album: LocalAlbum)` (Views/Album/LocalAlbumView.swift:710)
- `var body: some View` (Views/Album/LocalAlbumView.swift:726)

### AlbumZoomGrid (class)

Declared: `Views/Album/AlbumZoomPush.swift:49`

Used by 4 files: `Views/Library/LibraryHome.swift` 4, `Views/Library/LibraryListsView.swift` 2, `Views/Library/LibraryView.swift` 2, `Views/Search/SearchView.swift` 1

Uses: AlbumBackdropBlur, AlbumDrawClock, AlbumOpenClock, AlbumPageActivity, AlbumPageCloser, AlbumPageDestination, AlbumPageHost, AlbumPageNavigator, AlbumPageRetirement, AlbumVersionsPage, ArtworkView, Design.Page, FrameHitchMeter, LaunchProbe, LocalAlbum, TouchLog, TouchlessController, TouchlessControllerRepresentable, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, ZoomCoverGrow, ZoomCoverHost

- `func open(_ album: LocalAlbum)` (Views/Album/AlbumZoomPush.swift:131)
- `func open<Page: View>(id: String, title: String, page: Page, onClosed: (() -> Void)? = nil) -> Bool` (Views/Album/AlbumZoomPush.swift:161)
- `var canCover: Bool` (Views/Album/AlbumZoomPush.swift:178)
- `func cover<Page: View>( id: String, page: Page, onClosing: (() -> Void)? = nil, onClosed: () -> Void ) -> Bool` (Views/Album/AlbumZoomPush.swift:181)

### BottomChromeTop (class)

Declared: `Views/Album/AlbumEditPanel.swift:351`

Used by: no other file.

Uses: AlbumEditDot, AlbumEditDotLayer, AlbumEditDraft, AlbumEditDraft.Fields, AlbumEditPanel, AlbumEditPanel.Tab, AlbumEdits, AlbumMoveTarget, AlbumPresentation, ArtworkLimits, ArtworkStore, BoxRowPlace, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Page, Design.Space, DestructiveButton, ImageStore, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaLibrary, SearchService.Section, SettingsSongRow, SocialFriends.State, TabBarControllerProbe, TopBarButton, TrailingSwipeMarker.View, TrimManagerView, Work

- `var gap: CGFloat` (Views/Album/AlbumEditPanel.swift:352)
- `func attach(_ tabs: UITabBarController)` (Views/Album/AlbumEditPanel.swift:356)
- `func stop()` (Views/Album/AlbumEditPanel.swift:365)

### CircleActionButton (struct)

Declared: `Views/Album/AlbumActionRow.swift:136`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 6

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let icon: String` (Views/Album/AlbumActionRow.swift:137)
- `let action: () -> Void` (Views/Album/AlbumActionRow.swift:138)
- `var body: some View` (Views/Album/AlbumActionRow.swift:139)

### CoverEditButtons (struct)

Declared: `Views/Album/AlbumEditPieces.swift:29`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumEditCart, AlbumMoveTarget, Design, Design.Space, TrailingSwipeMarker.View

- `let onChoosePhoto: () -> Void` (Views/Album/AlbumEditPieces.swift:30)
- `let onPaste: () -> Void` (Views/Album/AlbumEditPieces.swift:31)
- `let onClose: () -> Void` (Views/Album/AlbumEditPieces.swift:32)
- `var body: some View` (Views/Album/AlbumEditPieces.swift:34)

### DeleteFromLibraryLabel (struct)

Declared: `Views/Album/AlbumActionMenu.swift:332`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `var body: some View` (Views/Album/AlbumActionMenu.swift:333)

### DiscBackdropLayer (struct)

Declared: `Views/Album/AlbumBackdrop.swift:8`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumBackdrop, AlbumBackdropBlur, ArtworkCache, ArtworkView, Design, DiscBackdropTops, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, Palette, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let url: URL` (Views/Album/AlbumBackdrop.swift:9)
- `let disc: Int` (Views/Album/AlbumBackdrop.swift:10)
- `let tops: DiscBackdropTops` (Views/Album/AlbumBackdrop.swift:11)
- `var body: some View` (Views/Album/AlbumBackdrop.swift:14)

### DiscBackdropTops (class)

Declared: `Views/Album/AlbumBackdrop.swift:34`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumBackdrop, AlbumBackdropBlur, ArtworkCache, ArtworkView, Design, DiscBackdropLayer, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, Palette, SocialFriends.State, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var tops: [Int: CGFloat]` (Views/Album/AlbumBackdrop.swift:35)

### DockHomeRow (class)

Declared: `Views/Album/AlbumRowDownloads.swift:113`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `var rect: CGRect` (Views/Album/AlbumRowDownloads.swift:114)

### DockedDownloadButton (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:76`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let songs: [Song]` (Views/Album/AlbumRowDownloads.swift:78)
- `let phase: AlbumDownloadPhase?` (Views/Album/AlbumRowDownloads.swift:79)
- `let onSettled: () -> Void` (Views/Album/AlbumRowDownloads.swift:80)
- `let action: (AlbumDownloadPhase) -> Void` (Views/Album/AlbumRowDownloads.swift:81)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:83)
- `static func symbol(_ phase: AlbumDownloadPhase) -> String` (Views/Album/AlbumRowDownloads.swift:92)

### DockedDownloadGlyph (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:101`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let songs: [Song]` (Views/Album/AlbumRowDownloads.swift:103)
- `let phase: AlbumDownloadPhase?` (Views/Album/AlbumRowDownloads.swift:104)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:106)

### DownloadAccessoryIDs (class)

Declared: `Views/Album/AlbumRowDownloads.swift:16`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `private(set) var ids: Set<String>` (Views/Album/AlbumRowDownloads.swift:17)
- `init()` (Views/Album/AlbumRowDownloads.swift:20)

### DownloadMenuSymbol (enum)

Declared: `Views/Album/AlbumActionMenu.swift:3`

Used by 6 files: `Views/Album/AlbumDetailView.swift` 2, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Shared/NativeDotsMenu.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `static let name` (Views/Album/AlbumActionMenu.swift:4)

### DownloadRing (struct)

Declared: `Views/Album/AlbumActionMenu.swift:146`

Used by 3 files: `Views/Album/LocalAlbumView.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/QueueTab/QueueTabView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadedTrackDisc, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let progress: Double` (Views/Album/AlbumActionMenu.swift:147)
- `let diameter: CGFloat` (Views/Album/AlbumActionMenu.swift:148)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:150)

### DownloadedTrackDisc (struct)

Declared: `Views/Album/AlbumActionMenu.swift:168`

Used by 1 files: `Views/Album/AlbumRowDownloads.swift` 2

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `var body: some View` (Views/Album/AlbumActionMenu.swift:169)

### EmptiedFolderPrompt (class)

Declared: `Views/Album/AlbumActionMenu.swift:282`

Used by 2 files: `Backend/Duplicates/DuplicateLibrary.swift` 1, `Views/Album/LocalAlbumView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `static let shared` (Views/Album/AlbumActionMenu.swift:283)
- `private(set) var pending: [LibraryScanner.EmptiedFolder]` (Views/Album/AlbumActionMenu.swift:285)
- `func offer(_ folders: [LibraryScanner.EmptiedFolder])` (Views/Album/AlbumActionMenu.swift:287)
- `func offer(_ folder: LibraryScanner.EmptiedFolder?)` (Views/Album/AlbumActionMenu.swift:291)
- `func resolveFirst()` (Views/Album/AlbumActionMenu.swift:295)

### EqualizerBars (struct)

Declared: `Views/Album/AlbumSongRow.swift:261`

Used by 2 files: `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/Shared/StatsLook.swift` 2

Uses: AlbumDrawClock, ArtworkView, Design, Design.Line, Design.Page, Design.Space, Design.TextSize, ExplicitBadge, LoadingRingView, LoudnessBars, ModSettings, MusicBackend, Palette, SocialFriends.State, SongFooter, SongLoading, SongLoudness, SongRow, SongRow.DividerStyle, TrackSwipeTip, TrailingSwipeMarker.View

- `let playing: Bool` (Views/Album/AlbumSongRow.swift:262)
- `var body: some View` (Views/Album/AlbumSongRow.swift:266)

### EraActionRow (struct)

Declared: `Views/Album/AlbumActionRow.swift:49`

Used by 2 files: `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `let items: [MediaItem]` (Views/Album/AlbumActionRow.swift:50)
- `let downloadItems: [MediaItem]` (Views/Album/AlbumActionRow.swift:51)
- `let onDownload: () -> Void` (Views/Album/AlbumActionRow.swift:52)
- `var body: some View` (Views/Album/AlbumActionRow.swift:56)

### LazyMenuItems (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:234`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 4

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadAccessory, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let build: () -> Content` (Views/Album/AlbumRowDownloads.swift:235)
- `init(build: () -> Content)` (Views/Album/AlbumRowDownloads.swift:237)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:241)

### ListActionSection (struct)

Declared: `Views/Album/AlbumActionRow.swift:82`; extended: `Views/Album/AlbumActionRow.swift:122`, `Views/Album/AlbumActionRow.swift:129`

Used by 14 files: `Debug/CornersView.swift` 1, `Debug/FreezeLog.swift` 1, `Debug/ScreenPictureSections.swift` 1, `Views/Album/AlbumEditPanel.swift` 1, `Views/Album/TagEditorPopoverView.swift` 2, `Views/History/LibraryChangesView.swift` 1, `Views/History/PlaylistHistoryView.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Lyrics/AttachLyricsSheet.swift` 3, `Views/Settings/BackendSettingsView.swift` 2, `Views/Settings/DirectoryListingView.swift` 1, `Views/Settings/ImportLibraryView.swift` 2, `Views/Settings/ModulesView.swift` 2, `Views/Settings/TrimManagerView.swift` 1

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `var header: String?` (Views/Album/AlbumActionRow.swift:83)
- `let content: () -> Content` (Views/Album/AlbumActionRow.swift:84)
- `let footer: () -> Footer` (Views/Album/AlbumActionRow.swift:85)
- `init(header: String? = nil, content: () -> Content, footer: () -> Footer)` (Views/Album/AlbumActionRow.swift:87)
- `var body: some View` (Views/Album/AlbumActionRow.swift:95)
- `init(header: String? = nil, footer: String?, content: () -> Content)` (Views/Album/AlbumActionRow.swift:123)
- `init(header: String? = nil, content: () -> Content)` (Views/Album/AlbumActionRow.swift:130)

### ListBoxGap (enum)

Declared: `Views/Album/AlbumActionRow.swift:112`

Used by: no other file.

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `static let points: CGFloat` (Views/Album/AlbumActionRow.swift:113)

### LocalAlbumMenu (struct)

Declared: `Views/Album/AlbumActionMenu.swift:347`

Used by 2 files: `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let album: LocalAlbum` (Views/Album/AlbumActionMenu.swift:348)
- `let onAddToPlaylist: ([MediaItem]) -> Void` (Views/Album/AlbumActionMenu.swift:349)
- `let onDelete: (LocalAlbum) -> Void` (Views/Album/AlbumActionMenu.swift:350)
- `var managesPins` (Views/Album/AlbumActionMenu.swift:351)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:360)

### LocalAlbumPageModel (class)

Declared: `Views/Album/LocalAlbumView.swift:14`

Used by: no other file.

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumMergerSheet, AlbumOfflineCopies, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumVersions, AlbumVersionsPage, AppleEffectOverlay.V, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryScanner, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, MediaLibrary.DuplicateCopy, MusicBackend, OfflineDownloadManager, ShareKit, ShareText, SocialFriends.State, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `private(set) var snapshot: Snapshot` (Views/Album/LocalAlbumView.swift:32)
- `private(set) var deletable: [MediaItem]?` (Views/Album/LocalAlbumView.swift:33)
- `private(set) var tracksRevision` (Views/Album/LocalAlbumView.swift:34)
- `let drawGeneration` (Views/Album/LocalAlbumView.swift:45)
- `let drawGeneration` (Views/Album/LocalAlbumView.swift:47)
- `init(album: LocalAlbum, onlyTracks: Set<String>? = nil)` (Views/Album/LocalAlbumView.swift:50)
- `func follow(_ pageActivity: AlbumPageActivity?)` (Views/Album/LocalAlbumView.swift:68)
- `func refresh(album newAlbum: LocalAlbum? = nil)` (Views/Album/LocalAlbumView.swift:99)
- `func show(only tracks: Set<String>?)` (Views/Album/LocalAlbumView.swift:115)
- `func logFirstBody()` (Views/Album/LocalAlbumView.swift:121)
- `func setFacts(_ newFacts: AppleSearchSuggestions.AlbumFacts?)` (Views/Album/LocalAlbumView.swift:127)
- `func setQuality(_ newQuality: AlbumQuality?)` (Views/Album/LocalAlbumView.swift:137)
- `func setDeletable(_ items: [MediaItem], revision: Int)` (Views/Album/LocalAlbumView.swift:146)
- `nonisolated static func existingFiles(in tracks: [MediaItem]) -> [MediaItem]` (Views/Album/LocalAlbumView.swift:155)

### LocalAlbumPageModel.Snapshot (struct)

Declared: `Views/Album/LocalAlbumView.swift:15`

Used by: not traced (another type has the same name).

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumMergerSheet, AlbumOfflineCopies, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumVersions, AlbumVersionsPage, AppleEffectOverlay.V, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryScanner, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, MediaLibrary.DuplicateCopy, MusicBackend, OfflineDownloadManager, ShareKit, ShareText, SocialFriends.State, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `let currentAlbum: LocalAlbum` (Views/Album/LocalAlbumView.swift:16)
- `let tracks: [MediaItem]` (Views/Album/LocalAlbumView.swift:17)
- `let duplicateMap: [String: [MediaLibrary.DuplicateCopy]]` (Views/Album/LocalAlbumView.swift:18)
- `let display: Album` (Views/Album/LocalAlbumView.swift:19)
- `let moreBy: [AlbumDetailView.RelatedAlbum]` (Views/Album/LocalAlbumView.swift:20)
- `let otherVersions: [AlbumDetailView.RelatedAlbum]` (Views/Album/LocalAlbumView.swift:21)

### LocalAlbumView (struct)

Declared: `Views/Album/LocalAlbumView.swift:242`

Used by 3 files: `Views/Album/OnlineAlbumView.swift` 2, `Views/NowPlaying/TrackDestination.swift` 1, `Views/Stats/RadioView.swift` 3

Uses: AddToPlaylist, AlbumBackdrop, AlbumDetailView, AlbumDetailView.RelatedAlbum, AlbumDetailView.SongDuplicate, AlbumDownloadIcon, AlbumDownloads, AlbumDrawClock, AlbumEditCart, AlbumEditDotLayer, AlbumEditDraft, AlbumEditPanel, AlbumEdits, AlbumFactsStore, AlbumMenuAction, AlbumMergerSheet, AlbumOfflineCopies, AlbumPageActivity, AlbumPageDismiss, AlbumPresentation, AlbumQuality, AlbumQualityScanner, AlbumVersions, AlbumVersionsPage, AppleEffectOverlay.V, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, Design, Design.Control, DownloadRing, EmptiedFolderPrompt, ErrorNotice, LibraryPin, LibraryScanner, LibraryState, LocalAlbum, LocalAlbumPageModel, MediaItem, MediaLibrary, MediaLibrary.DuplicateCopy, MusicBackend, OfflineDownloadManager, ShareKit, ShareText, SocialFriends.State, SongVideoChoice, StartPlayback, SwipePager, TagEditorPopoverView, TouchLog, TrackInfoPopoverView, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `let album: LocalAlbum` (Views/Album/LocalAlbumView.swift:243)
- `var onlyTracks: Set<String>?` (Views/Album/LocalAlbumView.swift:244)
- `init(album: LocalAlbum, onlyTracks: Set<String>? = nil)` (Views/Album/LocalAlbumView.swift:271)
- `var body: some View` (Views/Album/LocalAlbumView.swift:281)

### LosslessGlyph (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:9`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDescription, AlbumMenuAction, AlbumQuality, Design, Design.Space, Design.TextSize, MusicBackend, Palette, PlayingMark, QualityPopover, SocialFriends.State, TrailingSwipeMarker.View

- `static let inkWidth: CGFloat` (Views/Album/AlbumDetailPieces.swift:17)
- `static let inkHeight: CGFloat` (Views/Album/AlbumDetailPieces.swift:18)
- `var body: some View` (Views/Album/AlbumDetailPieces.swift:20)

### OnlineAlbumMenu (struct)

Declared: `Views/Album/AlbumActionMenu.swift:408`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, Palette, PinManageMenuItems, PinMenuItem, RowDownloadRing, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let album: OnlineAlbum` (Views/Album/AlbumActionMenu.swift:409)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:412)

### OnlineAlbumVersionsPage (struct)

Declared: `Views/Album/OnlineAlbumView.swift:252`

Used by 3 files: `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView.swift` 2, `Views/Search/SearchView.swift` 1

Uses: AddToPlaylist, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, CatalogMerge, DatabaseStore, DownloadMenuSymbol, ErrorNotice, LibraryListsMemo, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumView, OnlinePlaylist, OnlinePlaylistView, PagerArrows, SearchService, ShareKit, ShareText, ShelfItem, ShelfPager, SocialFriends.State, SongCover, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe

- `let album: OnlineAlbum` (Views/Album/OnlineAlbumView.swift:253)
- `var body: some View` (Views/Album/OnlineAlbumView.swift:255)
- `static func tracks(of versions: [OnlineAlbum]) async -> [MediaItem]` (Views/Album/OnlineAlbumView.swift:263)

### OnlineAlbumView (struct)

Declared: `Views/Album/OnlineAlbumView.swift:10`

Used by 1 files: `Views/NowPlaying/TrackDestination.swift` 1

Uses: AddToPlaylist, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, CatalogMerge, DatabaseStore, DownloadMenuSymbol, ErrorNotice, LibraryListsMemo, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumVersionsPage, OnlinePlaylist, OnlinePlaylistView, PagerArrows, SearchService, ShareKit, ShareText, ShelfItem, ShelfPager, SocialFriends.State, SongCover, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe

- `init(album: OnlineAlbum)` (Views/Album/OnlineAlbumView.swift:13)
- `var body: some View` (Views/Album/OnlineAlbumView.swift:113)

### PlayingMark (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:194`

Used by 3 files: `Views/Library/FavoritesView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PlaylistsView.swift` 1

Uses: AlbumDescription, AlbumMenuAction, AlbumQuality, Design, Design.Space, Design.TextSize, LosslessGlyph, MusicBackend, Palette, QualityPopover, SocialFriends.State, TrailingSwipeMarker.View

- `init(content: (_ activeSourceID: String?, _ activeIsPlaying: Bool) -> Content)` (Views/Album/AlbumDetailPieces.swift:198)
- `var body: some View` (Views/Album/AlbumDetailPieces.swift:202)

### QualityPopover (struct)

Declared: `Views/Album/AlbumDetailPieces.swift:168`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDescription, AlbumMenuAction, AlbumQuality, Design, Design.Space, Design.TextSize, LosslessGlyph, MusicBackend, Palette, PlayingMark, SocialFriends.State, TrailingSwipeMarker.View

- `let quality: AlbumQuality` (Views/Album/AlbumDetailPieces.swift:169)
- `var body: some View` (Views/Album/AlbumDetailPieces.swift:171)

### RowDownloadAccessory (struct)

Declared: `Views/Album/AlbumRowDownloads.swift:246`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 3

Uses: AlbumDockFlight, AlbumDockFlyer, AlbumDockPath, AlbumDownloadControl, AlbumDownloadHost, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloads, AlbumRowDownload, Design, Design.Space, Design.TextSize, DockHomeRow, DockedDownloadButton, DockedDownloadGlyph, DownloadAccessoryIDs, DownloadMenuSymbol, DownloadedTrackDisc, FavoriteSymbol, FavoritesStore, LazyMenuItems, OfflineDownloadManager, OfflineDownloadManager.JobProgress, Palette, RowDownloadRing, SocialFriends.State, SongLength, TopBarButton, TopBarSize, TouchLog, TrackDownloadStatus, TrailingSwipeMarker.View

- `let song: Song` (Views/Album/AlbumRowDownloads.swift:247)
- `let tracked: Bool` (Views/Album/AlbumRowDownloads.swift:248)
- `var body: some View` (Views/Album/AlbumRowDownloads.swift:250)

### RowDownloadRing (struct)

Declared: `Views/Album/AlbumActionMenu.swift:133`

Used by 1 files: `Views/Album/AlbumRowDownloads.swift` 1

Uses: AddToPlaylist, AlbumDownloadControl, AlbumDownloadPhase, AlbumOfflineCopies, AlbumPresentation, AutoLibraryDownloader, DatabaseStore, DeleteFromLibraryLabel, Design, Design.Control, DownloadMenuSymbol, DownloadRing, DownloadedTrackDisc, EmptiedFolderPrompt, LibraryPin, LibraryScanner, LibraryScanner.EmptiedFolder, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumMenu, Palette, PinManageMenuItems, PinMenuItem, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongVideoChoice, StartPlayback, TrailingSwipeMarker.View

- `let progress: Double` (Views/Album/AlbumActionMenu.swift:135)
- `var body: some View` (Views/Album/AlbumActionMenu.swift:137)

### RowUnclip (struct)

Declared: `Views/Album/AlbumActionRow.swift:447`

Used by: no other file.

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `func makeUIView(context: Context) -> UnclipView` (Views/Album/AlbumActionRow.swift:448)
- `func updateUIView(_ uiView: UnclipView, context: Context)` (Views/Album/AlbumActionRow.swift:452)
- `static func dismantleUIView(_ uiView: UnclipView, coordinator: ())` (Views/Album/AlbumActionRow.swift:454)

### RowUnclip.UnclipView (class)

Declared: `Views/Album/AlbumActionRow.swift:458`

Used by: no other file.

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `override func didMoveToWindow()` (Views/Album/AlbumActionRow.swift:462)
- `override func layoutSubviews()` (Views/Album/AlbumActionRow.swift:467)
- `func putBack()` (Views/Album/AlbumActionRow.swift:472)

### ShelfItem (enum)

Declared: `Views/Album/OnlineAlbumView.swift:272`

Used by 2 files: `Views/Album/AlbumActionMenu.swift` 2, `Views/Artist/OnlineArtistView.swift` 7

Uses: AddToPlaylist, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, CatalogMerge, DatabaseStore, DownloadMenuSymbol, ErrorNotice, LibraryListsMemo, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumVersionsPage, OnlineAlbumView, OnlinePlaylist, OnlinePlaylistView, PagerArrows, SearchService, ShareKit, ShareText, ShelfPager, SocialFriends.State, SongCover, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe

Cases: album, playlist, library

- `var id: String` (Views/Album/OnlineAlbumView.swift:277)
- `var artworkURL: URL?` (Views/Album/OnlineAlbumView.swift:285)
- `static func shelf(_ items: [ShelfItem]) -> [ShelfItem]` (Views/Album/OnlineAlbumView.swift:293)
- `var plain: ShelfItem` (Views/Album/OnlineAlbumView.swift:297)

### ShelfPager (struct)

Declared: `Views/Album/OnlineAlbumView.swift:304`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 3

Uses: AddToPlaylist, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, CatalogMerge, DatabaseStore, DownloadMenuSymbol, ErrorNotice, LibraryListsMemo, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, OnlineAlbum, OnlineAlbumVersionsPage, OnlineAlbumView, OnlinePlaylist, OnlinePlaylistView, PagerArrows, SearchService, ShareKit, ShareText, ShelfItem, SocialFriends.State, SongCover, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe

- `let items: [ShelfItem]` (Views/Album/OnlineAlbumView.swift:305)
- `let arrows: Bool` (Views/Album/OnlineAlbumView.swift:306)
- `init(_ shelf: AlbumShelf<ShelfItem>, arrows: Bool)` (Views/Album/OnlineAlbumView.swift:310)
- `static func opening(_ item: ShelfItem, in items: [ShelfItem]) -> ShelfPager` (Views/Album/OnlineAlbumView.swift:316)
- `var body: some View` (Views/Album/OnlineAlbumView.swift:322)

### SongFooter (struct)

Declared: `Views/Album/AlbumSongRow.swift:300`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 1

Uses: AlbumDrawClock, ArtworkView, Design, Design.Line, Design.Page, Design.Space, Design.TextSize, EqualizerBars, ExplicitBadge, LoadingRingView, LoudnessBars, ModSettings, MusicBackend, Palette, SocialFriends.State, SongLoading, SongLoudness, SongRow, SongRow.DividerStyle, TrackSwipeTip, TrailingSwipeMarker.View

- `let text: String` (Views/Album/AlbumSongRow.swift:301)
- `var body: some View` (Views/Album/AlbumSongRow.swift:303)

### SongRow (struct)

Declared: `Views/Album/AlbumSongRow.swift:8`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 5

Uses: AlbumDrawClock, ArtworkView, Design, Design.Line, Design.Page, Design.Space, Design.TextSize, EqualizerBars, ExplicitBadge, LoadingRingView, LoudnessBars, ModSettings, MusicBackend, Palette, SocialFriends.State, SongFooter, SongLoading, SongLoudness, TrackSwipeTip, TrailingSwipeMarker.View

- `let song: Song` (Views/Album/AlbumSongRow.swift:9)
- `var dividerStyle: DividerStyle` (Views/Album/AlbumSongRow.swift:11)
- `var isActive: Bool` (Views/Album/AlbumSongRow.swift:14)
- `var isPlaying: Bool` (Views/Album/AlbumSongRow.swift:16)
- `var trailingReserve: CGFloat` (Views/Album/AlbumSongRow.swift:20)
- `var showSwipeTip: Bool` (Views/Album/AlbumSongRow.swift:22)
- `var light: Bool` (Views/Album/AlbumSongRow.swift:23)
- `var body: some View` (Views/Album/AlbumSongRow.swift:39)

### SongRow.DividerStyle (enum)

Declared: `Views/Album/AlbumSongRow.swift:37`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 3

Uses: AlbumDrawClock, ArtworkView, Design, Design.Line, Design.Page, Design.Space, Design.TextSize, EqualizerBars, ExplicitBadge, LoadingRingView, LoudnessBars, ModSettings, MusicBackend, Palette, SocialFriends.State, SongFooter, SongLoading, SongLoudness, TrackSwipeTip, TrailingSwipeMarker.View

Cases: indented, full

### SongVideoChoice (class)

Declared: `Views/Album/SongVideoSwitch.swift:4`

Used by 4 files: `Backend/Playback/StartPlayback.swift` 1, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/LocalAlbumView.swift` 3, `Views/Album/OnlineAlbumView.swift` 1

Uses: Design, Design.Control, FileDefaults, MediaItem, ModSettings, Palette, SongVideoPairs, SongVideoSwitchButton, TrailingSwipeMarker.View

- `static let shared` (Views/Album/SongVideoSwitch.swift:5)
- `private(set) var picked: Set<String>` (Views/Album/SongVideoSwitch.swift:7)
- `func wantsVideo(_ song: Song) -> Bool` (Views/Album/SongVideoSwitch.swift:13)
- `func queue(_ items: [MediaItem], tapped: Int? = nil) -> (items: [MediaItem], tapped: Int?)` (Views/Album/SongVideoSwitch.swift:18)
- `func toggle(_ song: Song)` (Views/Album/SongVideoSwitch.swift:25)

### SongVideoSwitchButton (struct)

Declared: `Views/Album/SongVideoSwitch.swift:32`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 2

Uses: Design, Design.Control, FileDefaults, MediaItem, ModSettings, Palette, SongVideoChoice, SongVideoPairs, TrailingSwipeMarker.View

- `let song: Song` (Views/Album/SongVideoSwitch.swift:33)
- `var body: some View` (Views/Album/SongVideoSwitch.swift:36)

### TagEditorPopoverView (struct)

Declared: `Views/Album/TagEditorPopoverView.swift:7`

Used by 1 files: `Views/Album/LocalAlbumView.swift` 1

Uses: AlbumEdits, ArtworkView, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaItem, MediaLibrary, SearchService.Section, SocialFriends.State, TrailingSwipeMarker.View

- `let mode: Mode` (Views/Album/TagEditorPopoverView.swift:13)
- `var opensPhotos` (Views/Album/TagEditorPopoverView.swift:14)
- `var body: some View` (Views/Album/TagEditorPopoverView.swift:35)

### TagEditorPopoverView.Mode (enum)

Declared: `Views/Album/TagEditorPopoverView.swift:8`

Used by: no other file.

Uses: AlbumEdits, ArtworkView, DatabaseStore, DatabaseStore.TagOverride, Design, Design.Space, DestructiveButton, LibraryState, LibraryWriter, ListActionSection, LocalAlbum, MediaItem, MediaLibrary, SearchService.Section, SocialFriends.State, TrailingSwipeMarker.View

Cases: track, album

### TiltedCapsule (struct)

Declared: `Views/Album/AlbumActionRow.swift:400`

Used by: no other file.

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, WheelCart

- `var lean: Double` (Views/Album/AlbumActionRow.swift:401)
- `static let eye: Double` (Views/Album/AlbumActionRow.swift:402)
- `var animatableData: EmptyAnimatableData` (Views/Album/AlbumActionRow.swift:404)
- `static func transform(lean: Double, width: Double, height: Double) -> CATransform3D` (Views/Album/AlbumActionRow.swift:409)
- `func path(in rect: CGRect) -> Path` (Views/Album/AlbumActionRow.swift:418)

### TransitionEndProbe (struct)

Declared: `Views/Album/AlbumLight.swift:138`

Used by 3 files: `Views/Album/AlbumDetailView.swift` 1, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1

Uses: AlbumLightLayout, AlbumLightMatch, AlbumRowRule, AlbumRowRule.RuleView, Design, TouchLog, TouchlessRepresentable, TouchlessView

- `let onEnd: () -> Void` (Views/Album/AlbumLight.swift:139)
- `func makeUIView(context: Context) -> ProbeView` (Views/Album/AlbumLight.swift:140)
- `func updateUIView(_ uiView: ProbeView, context: Context)` (Views/Album/AlbumLight.swift:141)

### TransitionEndProbe.ProbeView (class)

Declared: `Views/Album/AlbumLight.swift:143`

Used by: not traced (another type has the same name).

Uses: AlbumLightLayout, AlbumLightMatch, AlbumRowRule, AlbumRowRule.RuleView, Design, TouchLog, TouchlessRepresentable, TouchlessView

- `let onEnd: () -> Void` (Views/Album/AlbumLight.swift:144)
- `init(onEnd: () -> Void)` (Views/Album/AlbumLight.swift:146)
- `required init?(coder: NSCoder)` (Views/Album/AlbumLight.swift:150)
- `override func didMoveToWindow()` (Views/Album/AlbumLight.swift:152)

### WheelCart (struct)

Declared: `Views/Album/AlbumActionRow.swift:204`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 4

Uses: ActionPill, ActionWheel, AlbumActionRow, AlbumDownloadControl, AlbumDownloads, AlbumOfflineCopies, CircleActionButton, ClipHold, Design, Design.List, Design.Space, EraActionRow, FrameDriver, ListActionSection, ListBoxGap, MediaItem, OfflineDownloadManager, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, RowUnclip, RowUnclip.UnclipView, SearchService.Section, SheetFit.Footer, SocialFriends.State, StartPlayback, TiltedCapsule, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let left: AnyView` (Views/Album/AlbumActionRow.swift:205)
- `let center: AnyView` (Views/Album/AlbumActionRow.swift:206)
- `var right: AnyView?` (Views/Album/AlbumActionRow.swift:207)
- `var hidesSides` (Views/Album/AlbumActionRow.swift:208)
- `var hidesCenter` (Views/Album/AlbumActionRow.swift:209)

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

Extended in: `Views/Album/AlbumActionRow.swift:187`, `Views/Album/AlbumPageLink.swift:9`, `Views/Album/OnlineAlbumView.swift:368`

- `var wheelDrawsGlass` (Views/Album/AlbumActionRow.swift:188)
- `var albumPageNavigator: AlbumPageNavigator?` (Views/Album/AlbumPageLink.swift:10)
- `var albumPageCloser: AlbumPageCloser?` (Views/Album/AlbumPageLink.swift:11)
- `var albumPageActivity: AlbumPageActivity?` (Views/Album/AlbumPageLink.swift:12)
- `var albumOpensWithZoom` (Views/Album/AlbumPageLink.swift:13)
- `var albumBuiltBeforeOpen` (Views/Album/AlbumPageLink.swift:14)
- `var albumVersionsShown: [OnlineAlbum]` (Views/Album/OnlineAlbumView.swift:369)
- `var pagerArrows` (Views/Album/OnlineAlbumView.swift:370)

### OnlineAlbum (from Backend-Search)

Extended in: `Views/Album/OnlineAlbumView.swift:353`

- `static func releases(_ albums: [OnlineAlbum]) -> [OnlineAlbum]` (Views/Album/OnlineAlbumView.swift:354)

### View (a system type)

Extended in: `Views/Album/AlbumActionMenu.swift:300`, `Views/Album/AlbumActionMenu.swift:443`, `Views/Album/AlbumActionMenu.swift:477`, `Views/Album/AlbumActionRow.swift:27`, `Views/Album/AlbumActionRow.swift:116`, `Views/Album/AlbumDetailView.swift:1896`, `Views/Album/AlbumDrawClock.swift:148`, `Views/Album/AlbumRowDownloads.swift:117`, `Views/Album/AlbumZoomPush.swift:295`

- `func emptiedFolderAlert() -> some View` (Views/Album/AlbumActionMenu.swift:301)
- `func albumHoldMenu(_ album: OnlineAlbum) -> some View` (Views/Album/AlbumActionMenu.swift:444)
- `func albumHoldMenu(_ item: ShelfItem, deleting: Binding<LocalAlbum?>) -> some View` (Views/Album/AlbumActionMenu.swift:449)
- `func albumHoldMenu(_ album: LocalAlbum, deleting: Binding<LocalAlbum?>) -> some View` (Views/Album/AlbumActionMenu.swift:453)
- `func albumDeleteAlerts(_ pending: Binding<LocalAlbum?>, onRemoved: () -> Void = {}) -> some View` (Views/Album/AlbumActionMenu.swift:481)
- `func actionGlass<S: Shape>(in shape: S) -> some View` (Views/Album/AlbumActionRow.swift:28)
- `func removeDownloadsDialog(isPresented: Binding<Bool>, onlyRemoveDownload: () -> Void, deleteFromLibrary: (() -> Void)?) -> some View` (Views/Album/AlbumActionRow.swift:32)
- `func listBoxGap() -> some View` (Views/Album/AlbumActionRow.swift:117)
- `func albumDrawMark(_ part: String, generation: Int) -> some View` (Views/Album/AlbumDrawClock.swift:150)
- `func albumDrawGeometryMark(generation: Int) -> some View` (Views/Album/AlbumDrawClock.swift:159)
- `func hiddenWhile(_ condition: Bool) -> some View` (Views/Album/AlbumRowDownloads.swift:119)
- `func hiddenUntil(_ shown: Bool) -> some View` (Views/Album/AlbumRowDownloads.swift:123)
- `func albumZoomAnchor(id: String, in grid: AlbumZoomGrid?, side: CGFloat) -> some View` (Views/Album/AlbumZoomPush.swift:297)
- `func albumZoomAnchor(id: String, in grid: AlbumZoomGrid) -> some View` (Views/Album/AlbumZoomPush.swift:306)
- `func albumZoomSource(_ album: LocalAlbum, in grid: AlbumZoomGrid?, side: CGFloat) -> some View` (Views/Album/AlbumZoomPush.swift:311)
- `func albumZoomTap(_ album: LocalAlbum, in grid: AlbumZoomGrid?) -> some View` (Views/Album/AlbumZoomPush.swift:325)
- `func albumZoomProbe(_ grid: AlbumZoomGrid) -> some View` (Views/Album/AlbumZoomPush.swift:335)
- `func albumPageDestination<Item: Hashable, Page: View>( item: Binding<Item?>, page: (Item) -> Page ) -> some View` (Views/Album/AlbumZoomPush.swift:339)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### action (21 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:159`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:57`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:323`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:138`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:81`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:89`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:81`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:120`
- TourStep: `Views/Onboarding/Tour.swift:39`

### active (3 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:11`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:53`
- SessionTracker: `Core/History/ListeningSession.swift:105`

### album (24 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:704`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:380`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:412`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:407`
- LibraryState: `Backend/State/LibraryState.swift:270`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:218`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:348`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:243`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:761`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:409`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:276`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:282`
- ShareText: `Core/Shared/ShareText.swift:6`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:78`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:49`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:72`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albumTitle (9 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:68`
- DatabaseStore.OwnTags: `Backend/Library/DatabaseStore.swift:57`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- MediaItem: `Core/Models/MusicModels.swift:26`
- MediaLibrary.DuplicateCopy: `Backend/Library/MediaLibrary.swift:666`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:199`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### animatableData (2 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:135`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:404`

### arrows (2 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:17`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:306`

### artist (20 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:71`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:236`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### artists (13 types)

- Album: `Backend/Models/Models.swift:78`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView.swift:1723`
- LibraryListsMemo: `Views/Library/LibraryListsView.swift:62`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:79`
- SocialSample: `Views/Social/SocialSample.swift:198`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Views/Stats/StatsGraph.swift:14`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`

### attach (4 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:168`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:356`
- MCUISession: `Views/MCUIHost/MCUIMount.swift:14`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:733`

### build (2 types)

- LazyMenuItems: `Views/Album/AlbumRowDownloads.swift:235`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:29`

### cached (9 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:144`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:804`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:19`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Store/ImageStore.swift:168`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Store.swift:92`

### callAsFunction (2 types)

- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:29`
- SocialPush: `Views/Social/SocialView.swift:101`

### cancel (7 types)

- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:44`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:471`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:773`

### center (3 types)

- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:9`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:12`
- WheelCart: `Views/Album/AlbumActionRow.swift:206`

### close (5 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:26`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

### color (7 types)

- AlbumRowRule: `Views/Album/AlbumLight.swift:90`
- FittedMarquee: `Views/Library/LibraryListsView.swift:432`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:16`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:30`
- SocialPerson: `Views/Social/SocialSample.swift:11`
- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:141`
- TileLabel: `Views/Shared/StatsLook.swift:203`

### content (10 types)

- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:178`
- HistoryHash: `Backend/History/HistoryHash.swift:9`
- ListActionSection: `Views/Album/AlbumActionRow.swift:84`
- PictureCard: `Views/Shared/ArtworkView.swift:72`
- PictureColumnCard: `Views/Shared/ArtworkView.swift:89`
- SettingRow: `Views/Settings/SettingRow.swift:6`
- SheetBottomStack: `Views/Shared/SheetHeights.swift:72`
- SwipePager: `Views/Shared/SwipePager.swift:28`
- TileGridView: `Views/Shared/StatsLook.swift:145`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:110`

### cover (5 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:181`
- SocialReactionRow: `Views/Social/SocialInbox.swift:172`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### deletable (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:168`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:33`

### destination (2 types)

- AlbumPageLink: `Views/Album/AlbumPageLink.swift:41`
- PreloadStore: `Backend/Playback/PreloadStore.swift:16`

### diameter (2 types)

- AccessoryCircle: `Views/NowPlaying/PlaybackMenuContent.swift:53`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:148`

### disc (3 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:24`
- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:390`
- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:10`

### dismantleUIView (2 types)

- LoopingVideoView: `Views/Shared/AnimatedCover.swift:183`
- RowUnclip: `Views/Album/AlbumActionRow.swift:454`

### dismiss (2 types)

- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:26`
- Toast: `Views/Shared/Toast.swift:52`

### downloadedPaths (2 types)

- AlbumOfflineCopies: `Views/Album/AlbumActionMenu.swift:200`
- SourceState: `Backend/Models/SourceState.swift:7`

### draft (2 types)

- AlbumEditPanel: `Views/Album/AlbumEditPanel.swift:212`
- SocialComposer: `Views/Social/SocialChatPage.swift:121`

### drawGeneration (2 types)

- AlbumPageHost: `Views/Album/AlbumPageHost.swift:127`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:45`, `Views/Album/LocalAlbumView.swift:47`

### drop (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:19`
- LibraryPins: `Views/Library/LibraryPins.swift:63`

### duplicateCopies (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:82`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:698`

### face (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:268`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:73`

### fields (3 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:85`
- FLACTags: `Core/AudioFiles/FLACTags.swift:46`
- SocialFriends: `Backend/Create/SocialFriends.swift:126`

### finished (4 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:42`
- CleanRun: `Core/Clean/CleanRun.swift:114`
- SearchRepeat: `Core/Search/SearchRepeat.swift:12`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:86`

### follow (15 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- BottomStack: `Core/Shared/BottomStack.swift:94`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:68`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1617`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### footer (4 types)

- ListActionSection: `Views/Album/AlbumActionRow.swift:85`
- SheetBottomStack: `Views/Shared/SheetHeights.swift:73`
- SheetFit.BottomButtons: `Core/Shared/SheetFit.swift:22`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:71`

### fraction (4 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:80`
- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:40`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### from (3 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:129`
- ArtistMenu: `Views/Library/LibraryPins.swift:174`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:4`

### gap (7 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:16`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:352`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:19`
- MediaGrid: `Views/Library/LibraryListsView.swift:5`
- PageCard: `Views/Shared/SwipePager.swift:286`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:4`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:65`

### genre (4 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:72`
- DatabaseStore.OwnTags: `Backend/Library/DatabaseStore.swift:61`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:29`
- MediaItem: `Core/Models/MusicModels.swift:33`

### glyph (2 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:189`
- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:133`

### header (4 types)

- AlbumSection: `Backend/Models/Models.swift:131`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:83`
- PlaySession: `Core/History/PlaySessions.swift:5`

### home (2 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:187`
- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:115`

### icon (18 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:156`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:153`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:193`
- ChangeCover: `Views/History/LibraryChangesView.swift:401`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:137`
- FilterPill: `Views/History/SessionsHeader.swift:56`
- FriendSymbol: `Views/Social/SocialProfile.swift:6`
- HistorySongAction: `Views/History/HistorySongSection.swift:25`
- HistorySongMark: `Views/History/HistorySongSection.swift:9`
- LibraryChangesView: `Views/History/LibraryChangesView.swift:209`
- ModuleRole: `Backend/Modules/ModuleRoles.swift:7`
- SocialIcon: `Views/Social/SocialProfile.swift:25`
- SocialIconButton: `Views/Social/SocialProfile.swift:38`
- StatsRow: `Views/Shared/StatsLook.swift:62`
- StorageCategory: `Backend/Support/StorageBreakdown.swift:12`
- Toast.Item: `Views/Shared/Toast.swift:20`
- UIImage: `Views/Shared/HandIcons.swift:92`, `Views/Shared/HandIcons.swift:97`
- VersionRow: `Views/History/PlaylistHistoryView.swift:143`

### ids (5 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:219`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:22`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:47`
- DownloadAccessoryIDs: `Views/Album/AlbumRowDownloads.swift:17`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:38`

### isActive (5 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:25`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:39`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:101`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:1136`
- SongRow: `Views/Album/AlbumSongRow.swift:14`

### isPlaying (9 types)

- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:20`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:30`
- ChoreographedBackdrop: `Views/NowPlaying/ChoreographedBackdrop.swift:16`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:52`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:23`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:182`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:22`
- PlayerSnapshot: `Core/History/ListeningSession.swift:94`
- SongRow: `Views/Album/AlbumSongRow.swift:16`

### isShown (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:6`
- AnimatedArtworkBackground: `Views/NowPlaying/AnimatedArtworkBackground.swift:26`
- AppleBackdropView: `Views/NowPlaying/AppleBackdropView.swift:40`
- ScreenMark: `Core/Support/NamedScreen.swift:77`

### item (19 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:91`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:118`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:670`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:97`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:270`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:18`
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
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:683`
- PickListPopover: `Views/Shared/ArrowPopover.swift:43`
- PlaylistState: `Core/History/HistoryModels.swift:9`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:100`
- ShareKit: `Views/Shared/ShareKit.swift:55`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:305`
- SongPages: `Views/Shared/SongPages.swift:4`
- UserPlaylist: `Core/Library/UserPlaylist.swift:6`

### label (23 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:646`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Store/ImageStore.swift:13`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:682`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:180`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:78`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:119`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:109`

### left (3 types)

- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:82`
- StereoAudio: `Backend/Clean/CleanAudio.swift:7`
- WheelCart: `Views/Album/AlbumActionRow.swift:205`

### load (15 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:155`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- CoverPicture: `Views/Social/SongShareSheet.swift:242`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Store/ImageStore.swift:241`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:10`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/Store/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### managesPins (3 types)

- ArtistMenu: `Views/Library/LibraryPins.swift:175`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:351`
- PlaylistMenu: `Views/Library/LibraryPins.swift:139`

### mark (4 types)

- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:41`, `Views/Album/AlbumDrawClock.swift:77`
- HistorySongSection: `Views/History/HistorySongSection.swift:35`
- LaunchProbe: `App/BackroomApp.swift:375`, `App/BackroomApp.swift:382`
- ToastPlacement: `Views/Shared/Toast.swift:164`, `Views/Shared/Toast.swift:168`

### moveTargets (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:15`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:339`

### names (5 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- SavedFolder: `Backend/Store/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### onAddToPlaylist (7 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:60`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:113`
- LibraryHome: `Views/Library/LibraryHome.swift:90`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:349`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:11`
- PinnedTile: `Views/Library/LibraryHome.swift:329`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:211`

### onChoosePhoto (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:8`
- CoverEditButtons: `Views/Album/AlbumEditPieces.swift:30`

### onClose (4 types)

- CoverEditButtons: `Views/Album/AlbumEditPieces.swift:32`
- TipCard: `Views/Onboarding/Tips.swift:184`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:134`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:78`

### onClosed (2 types)

- AlbumPageHost: `Views/Album/AlbumPageHost.swift:129`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:31`

### onDelete (4 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:169`
- LibraryHome: `Views/Library/LibraryHome.swift:91`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:350`
- PinnedTile: `Views/Library/LibraryHome.swift:330`

### onEnd (2 types)

- TransitionEndProbe: `Views/Album/AlbumLight.swift:139`
- TransitionEndProbe.ProbeView: `Views/Album/AlbumLight.swift:144`

### onMerge (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:6`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:104`

### onPick (2 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:5`
- PickListPopover: `Views/Shared/ArrowPopover.swift:47`

### onPlay (4 types)

- AlbumActionRow: `Views/Album/AlbumActionRow.swift:7`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:29`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:9`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:139`

### onReorder (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:14`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:103`

### onSettled (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:188`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:56`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:80`

### onShuffle (2 types)

- AlbumActionRow: `Views/Album/AlbumActionRow.swift:8`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:30`

### onTap (3 types)

- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:390`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:138`
- SocialNotesRow: `Views/Social/SocialView.swift:230`

### open (9 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:131`, `Views/Album/AlbumZoomPush.swift:161`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1606`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:219`
- SocialPush: `Views/Social/SocialView.swift:99`
- SocialRoute: `Views/Social/SocialView.swift:119`

### opening (2 types)

- FreezeEntry: `Debug/FreezeEntry.swift:8`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:316`

### order (6 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:74`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:53`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:6`
- PlaySessions: `Core/History/PlaySessions.swift:97`
- PlaySessions.Key: `Core/History/PlaySessions.swift:26`
- SessionFilters: `Views/History/SessionsHeader.swift:5`

### otherVersions (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:122`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:21`

### page (11 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:347`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:479`
- SocialPage: `Views/Social/SocialView.swift:66`
- SocialPageHost: `Views/Social/SocialView.swift:133`
- SocialRoute: `Views/Social/SocialView.swift:117`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:23`

### path (8 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:21`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:70`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:418`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### pause (2 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:9`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:957`

### pending (4 types)

- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:285`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:92`
- PageSwipeState: `Views/Shared/SwipePager.swift:191`
- Song: `Backend/Models/Models.swift:43`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:55`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:62`
- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:36`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:79`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:104`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:22`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### picked (2 types)

- SongSendFace: `Views/Social/SongShareSheet.swift:164`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:7`

### plain (3 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:63`
- HTMLText: `Backend/Search/HTMLText.swift:8`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:297`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:149`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:14`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:346`
- NowPlayingArtworkStore: `Backend/Playback/NowPlayingArtwork.swift:105`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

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

### push (2 types)

- AlbumPageNavigator: `Views/Album/AlbumZoomPush.swift:250`, `Views/Album/AlbumZoomPush.swift:254`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:139`

### putBack (3 types)

- ClipHold: `Core/Shared/ClipHold.swift:36`
- ClipRelease: `Core/Shared/ClipRelease.swift:37`
- RowUnclip.UnclipView: `Views/Album/AlbumActionRow.swift:472`

### quality (4 types)

- Album: `Backend/Models/Models.swift:92`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:9`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:695`
- QualityPopover: `Views/Album/AlbumDetailPieces.swift:169`

### queue (11 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:242`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:96`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:136`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Support/Work.swift:24`

### radius (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:228`
- GlassMorph: `Views/NowPlaying/GlassMorph.swift:39`, `Views/NowPlaying/GlassMorph.swift:44`

### refresh (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:263`
- AlbumEdits: `Views/Album/AlbumEditPanel.swift:58`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:35`
- Lantern: `Backend/Support/Lantern+Device.swift:93`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:99`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:297`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:27`

### release (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:6`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:37`
- ClipRelease: `Core/Shared/ClipRelease.swift:12`, `Core/Shared/ClipRelease.swift:29`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:219`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:678`
- PageSwipeState: `Views/Shared/SwipePager.swift:216`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:50`

### releases (3 types)

- AlbumShelfOrder: `Core/Album/AlbumShelf.swift:34`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:47`
- OnlineAlbum: `Views/Album/OnlineAlbumView.swift:354`

### remove (13 types)

- AlbumOfflineCopies: `Views/Album/AlbumActionMenu.swift:229`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Store/ImageStore.swift:226`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:57`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/Store/SavedFile.swift:123`
- SavedFolder: `Backend/Store/SavedFolder.swift:149`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### reordering (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:10`
- LibraryPinList: `Core/Library/LibraryPinList.swift:67`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:56`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:1207`

### retire (2 types)

- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:46`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:171`

### right (2 types)

- StereoAudio: `Backend/Clean/CleanAudio.swift:8`
- WheelCart: `Views/Album/AlbumActionRow.swift:207`

### rowPitch (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:9`
- Design.Album: `Core/Shared/Design.swift:141`

### ruleLeading (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:7`
- Design.Album: `Core/Shared/Design.swift:142`

### ruleTrailing (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:8`
- Design.Album: `Core/Shared/Design.swift:143`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:129`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:143`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:20`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/Store/SavedFile.swift:94`
- SavedFolder: `Backend/Store/SavedFolder.swift:145`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:79`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### send (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:125`
- DropUpload: `Core/Create/DropUpload.swift:5`
- SocialComposer: `Views/Social/SocialChatPage.swift:122`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:50`
- SongOutbox: `Views/Social/SongShareSheet.swift:258`

### setOrder (2 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:119`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:65`

### shelf (3 types)

- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:27`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:6`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:293`

### show (3 types)

- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:115`
- SongComments: `Views/NowPlaying/SongComments.swift:154`
- Toast: `Views/Shared/Toast.swift:31`, `Views/Shared/Toast.swift:35`

### showSwipeTip (2 types)

- SongRow: `Views/Album/AlbumSongRow.swift:22`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:229`

### shown (16 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:69`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:389`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Store/ImageStore.swift:69`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### slots (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:183`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:81`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:480`

### snapshot (4 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:214`, `Backend/Store/AppDataRegistry.swift:288`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:71`, `Backend/Search/AppleSearchRanking.swift:183`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:32`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:23`

### song (21 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:480`
- LibraryState: `Backend/State/LibraryState.swift:274`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:247`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:142`
- SocialCover: `Views/Social/SocialSample.swift:283`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:27`
- SocialReaction: `Views/Social/SocialSample.swift:45`
- SocialRecap: `Views/Social/SocialSample.swift:75`
- SocialRecapTrack: `Views/Social/SocialSample.swift:58`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:186`
- SongLoading: `Backend/Playback/StartPlayback.swift:68`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- StartPlayback: `Backend/Playback/StartPlayback.swift:14`, `Backend/Playback/StartPlayback.swift:19`

### songs (22 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:54`
- AlbumSection: `Backend/Models/Models.swift:133`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:78`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:103`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:10`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:129`, `Views/Artist/LocalArtistSections.swift:165`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:230`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:344`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:153`
- StatsDay: `Views/Stats/StatsGraph.swift:16`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### sourceAlbum (2 types)

- AlbumMergerSheet: `Views/Album/AlbumMergerView.swift:249`
- AlbumMergerView: `Views/Album/AlbumMergerView.swift:8`

### sourceID (4 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- MediaLibrary.DuplicateCopy: `Backend/Library/MediaLibrary.swift:665`
- Song: `Backend/Models/Models.swift:16`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:13`

### span (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:231`
- HistoryText: `Core/History/HistoryText.swift:43`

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
- ImageStore: `Backend/Store/ImageStore.swift:249`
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

### status (7 types)

- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:9`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:6`
- ArtworkDownload.Answer: `Backend/Artwork/ArtworkDownload.swift:6`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### statuses (2 types)

- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:13`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:10`

### stop (8 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:365`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:290`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:157`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`

### symbol (3 types)

- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:92`
- HomePage.TopButton: `Core/Library/HomePage.swift:30`
- TourStep: `Views/Onboarding/Tour.swift:32`

### tapped (3 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:17`
- AlbumSortChoice: `Core/Library/AlbumOrder.swift:54`
- SheetSpike: `Debug/LaunchHooks.swift:492`

### target (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:185`
- PageSwipeLanding: `Views/Shared/PageSwipeLanding.swift:31`
- ScreenRoute: `Core/Support/NamedScreen.swift:90`

### to (2 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:130`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:5`

### toggle (4 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:99`
- SessionFolds: `Core/History/PlaySessions.swift:162`
- SocialInboxState: `Views/Social/SocialView.swift:10`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:25`

### top (5 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:41`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`

### tops (2 types)

- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:11`
- DiscBackdropTops: `Views/Album/AlbumBackdrop.swift:35`

### tracked (2 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:8`, `Backend/Store/AppDataRegistry.swift:74`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:248`

### tracks (16 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:645`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:107`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:522`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:306`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:263`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:330`
- SocialRecap: `Views/Social/SocialSample.swift:78`
- SocialRecapArtist: `Views/Social/SocialSample.swift:64`

### transform (2 types)

- LoadingRing: `Core/Shared/LoadingRing.swift:54`, `Core/Shared/LoadingRing.swift:58`, `Core/Shared/LoadingRing.swift:62`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:409`

### undo (3 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:107`
- HistoryStore: `Backend/History/HistoryStore.swift:389`
- UndoLink: `Core/History/HistoryModels.swift:121`

### wrappedValue (3 types)

- AlbumPageDismiss: `Views/Album/AlbumPageLink.swift:22`
- DefaultFalse: `Core/Models/MusicModels.swift:5`
- FileStorage: `Backend/Settings/FileDefaults.swift:91`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:73`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.OwnTags: `Backend/Library/DatabaseStore.swift:62`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:77`
- OnlineVideo: `Backend/Search/SearchProvider.swift:126`
