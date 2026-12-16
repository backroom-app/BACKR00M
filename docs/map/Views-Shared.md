# Views-Shared

Folder `Backroom/Views/Shared`: 35 files, 123 types, 490 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (67), Backend-Artwork (4), Backend-Settings (4), Backend-Work (4), Core-Library (3), Core-Models (3), Debug (3), Views-Album (3), Views-Onboarding (3), Backend-Playback (2), Backend-Search (2), Core-Artwork (2), Views-Library (2), Backend-Clean (1), Backend-Create (1), Core-Create (1), Core-History (1), Core-Import (1), Core-SongState (1), Core-Support (1), Views-Artist (1), Views-NowPlaying (1), Views-Social (1), Views-Stats (1).

Its types are used from: Views-Album (90), Views-Social (90), Views-NowPlaying (58), Views-Library (55), Views-Settings (42), Views-History (34), Views-Search (29), Views-Artist (28), Views-Stats (26), Debug (23), Views-QueueTab (17), Views-Create (14), Views-Lyrics (10), Views-Trackers (10), Views-MCUIHost (9), App (7), Backend-Playback (5), Views-Onboarding (4), Vitrine (4), Backend-Library (3), Backend-Artwork (1), Backend-Clean (1), Backend-History (1), Backend-Lyrics (1).

## Files

- `Views/Shared/AnimatedCover.swift`: CoverPlayhead, FrameVideoSource, FrameVideoView, LoopingVideoView, LoopingVideoView.PlayerView, View (extension)
- `Views/Shared/ArrowPopover.swift`: PickList, PickListPopover, PopoverStepButtonStyle, View (extension)
- `Views/Shared/ArtworkView.swift`: ArtworkBlank, ArtworkLoader, ArtworkView, ArtworkView (extension), BoxRowPlace, CoverPicture (extension), GlassRim, GlassRimRing, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardShape, PictureColumnCard, PictureColumnInset, View (extension)
- `Views/Shared/AvatarImage.swift`: AvatarImage, AvatarPicture, InitialPicture
- `Views/Shared/BackroomWatermark.swift`: BackroomWatermark
- `Views/Shared/BarAccessory.swift`: BarAccessoryRoom, View (extension)
- `Views/Shared/DissolveLook.swift`: Animation (extension), AnyTransition (extension), View (extension)
- `Views/Shared/ExplicitBadge.swift`: ExplicitBadge, ExplicitBadge (extension)
- `Views/Shared/FadingTitleBar.swift`: View (extension)
- `Views/Shared/FilePicker.swift`: FilePicker, FilePicker.Delegate
- `Views/Shared/HandIcons.swift`: BigIcon, Button (extension), ContentUnavailableView (extension), HandIcons, Image (extension), Label (extension), Menu (extension), Tab (extension), UIImage (extension)
- `Views/Shared/IconBox.swift`: IconBox, View (extension)
- `Views/Shared/LoadingRingView.swift`: LoadingRingView, View (extension), WholeNoteRingView
- `Views/Shared/MessageBar.swift`: MessageBar, MessageBar (extension)
- `Views/Shared/NativeDotsMenu.swift`: NativeDotsMenu, NativeDotsMenu.Coordinator
- `Views/Shared/PageSwipeLanding.swift`: CardSwipe, MeaningPages, PageSlide, PageSwipeDrag, PageSwipeLanding, PageSwipeStart
- `Views/Shared/PagerArrow.swift`: PagerArrow
- `Views/Shared/PictureCardLooks.swift`: PictureCardLook, PictureCardLook (extension)
- `Views/Shared/PresentedSheets.swift`: PresentedSheets
- `Views/Shared/ScreenMark.swift`: View (extension)
- `Views/Shared/ShareKit.swift`: ShareKit, TopController
- `Views/Shared/SheetHeights.swift`: FittedSheet, FittedSheetHost, Haptics, HostedSheet, SheetBottomStack, View (extension)
- `Views/Shared/SongMenu.swift`: SongMenu, SongMenu.Source, View (extension)
- `Views/Shared/SongPages.swift`: SongPages
- `Views/Shared/StatsLook.swift`: ArtworkGridTile, GridTile, GridTile (extension), NotCountedMark, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsRow (extension), StatsSectionTitle, StatsShareBar, TileGrid, TileGridView, TileLabel
- `Views/Shared/SwipeDeckCard.swift`: SwipeDeckCard, View (extension)
- `Views/Shared/SwipePager.swift`: EnvironmentValues (extension), FrameDriver, PageCard, PageSlideDriver, PageSwipeHaptic, PageSwipeShift, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, SwipePager, View (extension)
- `Views/Shared/TabBarStripBlocker.swift`: TabBarControllerProbe, TabBarControllerProbe.ProbeView, TabBarStripBlocker, TabBarStripBlockerView
- `Views/Shared/Theme.swift`: Color (extension), Palette, View (extension)
- `Views/Shared/Toast.swift`: Toast, Toast.Action, Toast.Item, ToastLayer, ToastPlacement, ToastTopBarHiding, ToastTopBarHiding.MarkView, ToastWindow, View (extension)
- `Views/Shared/ToolbarChrome.swift`: Button (extension), GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, Label (extension), PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TrailingSwipeMarker, TrailingSwipeMarker.View, View (extension)
- `Views/Shared/TouchlessView.swift`: TouchlessController, TouchlessControllerRepresentable, TouchlessRepresentable, TouchlessView
- `Views/Shared/TrailingFade.swift`: TrailingFade
- `Views/Shared/UniversalButton.swift`: ArtistPlayButton, DestructiveButton, GlassPillButtonStyle, ListBoxFrame, ListBoxProbe, ListBoxProbe.ProbeView, PrimitiveButtonStyle (extension), SolidGlassButtonStyle, View (extension)
- `Views/Shared/VideoHoldMenu.swift`: View (extension)

## Types

### ArtistPlayButton (struct)

Declared: `Views/Shared/UniversalButton.swift:82`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/Artist/OnlineArtistView+Header.swift` 2

Uses: BottomStack, BottomStack.Insets, BottomStack.ScrollRoom, Design, Design.List, Design.Space, DestructiveButton, GlassPillButtonStyle, ListBoxFrame, ListBoxProbe, ModSettings, Palette, SolidGlassButtonStyle, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `let action: () -> Void` (Views/Shared/UniversalButton.swift:83)
- `var body: some View` (Views/Shared/UniversalButton.swift:85)

### ArtworkBlank (enum)

Declared: `Views/Shared/ArtworkView.swift:175`

Used by: no other file.

Uses: ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

Cases: note, question

### ArtworkGridTile (struct)

Declared: `Views/Shared/StatsLook.swift:238`

Used by 3 files: `Debug/CornersView.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/Stats/RadioView.swift` 3

Uses: ArtistPhotoView, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `let url: URL?` (Views/Shared/StatsLook.swift:239)
- `let title: String` (Views/Shared/StatsLook.swift:240)
- `let subtitle: String?` (Views/Shared/StatsLook.swift:241)
- `let side: CGFloat` (Views/Shared/StatsLook.swift:242)
- `var artist` (Views/Shared/StatsLook.swift:243)
- `var nowPlaying: Bool?` (Views/Shared/StatsLook.swift:244)
- `var loadingID: String?` (Views/Shared/StatsLook.swift:245)
- `var body: some View` (Views/Shared/StatsLook.swift:247)

### ArtworkLoader (enum)

Declared: `Views/Shared/ArtworkView.swift:303`

Used by 6 files: `App/ContentView.swift` 4, `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 1, `Views/NowPlaying/AppleBackdropView.swift` 2, `Views/NowPlaying/PopupTransition+Morph.swift` 1, `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: ArtworkBlank, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `static func uiImage(from url: URL?) async -> UIImage?` (Views/Shared/ArtworkView.swift:304)
- `static func barImage(from url: URL?, dimmed: Bool = false) async -> UIImage?` (Views/Shared/ArtworkView.swift:321)
- `static func bakedBar(src: UIImage, key: String, dimmed: Bool = false) async -> UIImage?` (Views/Shared/ArtworkView.swift:329)
- `static let barPlaceholder: UIImage` (Views/Shared/ArtworkView.swift:366)

### ArtworkView (struct)

Declared: `Views/Shared/ArtworkView.swift:179`; extended: `Views/Shared/ArtworkView.swift:169`

Used by 43 files: `Debug/CornersView.swift` 1, `Views/Album/AlbumDetailView+Footer.swift` 1, `Views/Album/AlbumDetailView+Header.swift` 4, `Views/Album/AlbumDetailView.swift` 1, `Views/Album/AlbumMergerView.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/Album/AlbumZoomPush.swift` 1, `Views/Album/TagEditorPopoverView.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 2, `Views/Artist/ArtistMotionHeader.swift` 1, `Views/Artist/ArtistPhotoView.swift` 1, `Views/Artist/OnlineArtistView+Albums.swift` 3, `Views/Artist/OnlineArtistView+Header.swift` 1, `Views/Artist/OnlineArtistView+TopSongs.swift` 2, `Views/Artist/OnlineArtistView+Videos.swift` 2, `Views/Create/CreateView.swift` 1, `Views/History/HistoryMapPieces.swift` 1, `Views/History/HistoryPieces.swift` 1, `Views/History/HistorySessionPlays.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/PinHistoryView.swift` 1, `Views/Library/PlaylistsView.swift` 2, `Views/MCUIHost/BackroomController.swift` 1, `Views/NowPlaying/NowPlayingView+Art.swift` 2, `Views/NowPlaying/TrackDestination.swift` 2, `Views/NowPlaying/UpNextList.swift` 1, `Views/QueueTab/DuplicatesView.swift` 2, `Views/Search/SearchView+FeatureRow.swift` 1, `Views/Search/SearchView+Lyrics.swift` 1, `Views/Search/SearchView+Rows.swift` 1, `Views/Settings/ArtworkManagerView.swift` 2, `Views/Settings/ImportLibraryView.swift` 1, `Views/Settings/SettingRow.swift` 1, `Views/Shared/StatsLook.swift` 1, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialRecapReveal.swift` 2, `Views/Social/SongShareSheet.swift` 2, `Views/Stats/RadioView.swift` 3, `Views/Stats/StatsGraph.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 3, `Views/Trackers/HomeExploreView.swift` 1

Uses: ArtworkBlank, ArtworkLoader, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `init(cover: Covers.Shown, size: CGFloat, fit: PictureFit = .alone, keepsOnDisk: Bool = false)` (Views/Shared/ArtworkView.swift:170)
- `let url: URL?` (Views/Shared/ArtworkView.swift:180)
- `let size: CGFloat` (Views/Shared/ArtworkView.swift:181)
- `var fit: PictureFit` (Views/Shared/ArtworkView.swift:182)
- `var keepsOnDisk: Bool` (Views/Shared/ArtworkView.swift:183)
- `var dimmed: Bool` (Views/Shared/ArtworkView.swift:184)
- `var blank: ArtworkBlank` (Views/Shared/ArtworkView.swift:185)
- `var drawnSide: CGFloat?` (Views/Shared/ArtworkView.swift:186)
- `static let albumHeaderSide: CGFloat` (Views/Shared/ArtworkView.swift:198)
- `var body: some View` (Views/Shared/ArtworkView.swift:207)

### AvatarImage (struct)

Declared: `Views/Shared/AvatarImage.swift:3`

Used by 2 files: `Views/Settings/BackendSettingsView.swift` 1, `Views/Social/SocialSample.swift` 1

Uses: AvatarPicture, Covers, CreateService, InitialLetter, InitialPicture, PictureFit, TrailingSwipeMarker.View

- `let path: String?` (Views/Shared/AvatarImage.swift:4)
- `let side: CGFloat` (Views/Shared/AvatarImage.swift:5)
- `var fit: PictureFit` (Views/Shared/AvatarImage.swift:6)
- `let fallback: () -> Fallback` (Views/Shared/AvatarImage.swift:7)
- `var body: some View` (Views/Shared/AvatarImage.swift:10)

### AvatarPicture (enum)

Declared: `Views/Shared/AvatarImage.swift:59`

Used by 1 files: `Views/Social/SocialProfileCode.swift` 1

Uses: AvatarImage, Covers, CreateService, InitialLetter, InitialPicture, PictureFit, TrailingSwipeMarker.View

- `static func load(_ path: String?, side: CGFloat) async -> UIImage?` (Views/Shared/AvatarImage.swift:60)

### BackroomWatermark (struct)

Declared: `Views/Shared/BackroomWatermark.swift:5`

Used by 1 files: `App/ContentView.swift` 1

Uses: Design, Design.Shared, Palette, TrailingSwipeMarker.View

- `static let shade` (Views/Shared/BackroomWatermark.swift:6)
- `var body: some View` (Views/Shared/BackroomWatermark.swift:9)

### BarAccessoryRoom (enum)

Declared: `Views/Shared/BarAccessory.swift:3`

Used by: no other file.

Uses: BottomStack, BottomStack.ScrollRoom, MiniBarFrame, TrailingSwipeMarker.View

Cases: none, scrollContent, content

### BigIcon (struct)

Declared: `Views/Shared/HandIcons.swift:35`

Used by 1 files: `Views/NowPlaying/NowPlayingView+Transport.swift` 3

Uses: AlbumEditPanel.Tab, HandIconSize, HandIcons, TouchLog, TrailingSwipeMarker.View

- `let name: String` (Views/Shared/HandIcons.swift:36)
- `let size: CGFloat` (Views/Shared/HandIcons.swift:37)
- `var body: some View` (Views/Shared/HandIcons.swift:39)

### BoxRowPlace (enum)

Declared: `Views/Shared/ArtworkView.swift:3`

Used by 4 files: `Views/Album/AlbumEditPanel.swift` 1, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/SettingRow.swift` 5, `Views/Settings/TrimManagerView.swift` 1

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

Cases: first, middle, last, only

- `static func of(_ index: Int, count: Int, more: Bool = false) -> BoxRowPlace` (Views/Shared/ArtworkView.swift:6)

### CardSwipe (enum)

Declared: `Views/Shared/PageSwipeLanding.swift:83`

Used by 1 files: `Views/Shared/SwipeDeckCard.swift` 2

Uses: MeaningPages, PageSlide, PageSwipeDrag, PageSwipeLanding, PageSwipeStart

- `static func sideways(_ x: CGFloat, _ y: CGFloat) -> CGFloat` (Views/Shared/PageSwipeLanding.swift:84)

### CoverPlayhead (enum)

Declared: `Views/Shared/AnimatedCover.swift:140`

Used by: no other file.

Uses: Covers, FrameVideoSource, FrameVideoView, LoopingVideoView, LoopingVideoView.PlayerView, PictureFit, TrailingSwipeMarker.View, Work

- `static var times: [URL: CMTime]` (Views/Shared/AnimatedCover.swift:141)
- `static func save(_ player: AVPlayer, for url: URL)` (Views/Shared/AnimatedCover.swift:142)
- `static func restore(_ player: AVPlayer, for url: URL)` (Views/Shared/AnimatedCover.swift:146)

### DestructiveButton (struct)

Declared: `Views/Shared/UniversalButton.swift:62`

Used by 7 files: `Debug/CornersView.swift` 1, `Views/Album/AlbumEditPanel.swift` 1, `Views/Album/TagEditorPopoverView.swift` 1, `Views/QueueTab/QueueFileRows.swift` 1, `Views/QueueTab/QueueTabView.swift` 1, `Views/Settings/BackendSettingsView.swift` 2, `Views/Settings/ModulesView.swift` 1

Uses: ArtistPlayButton, BottomStack, BottomStack.Insets, BottomStack.ScrollRoom, Design, Design.List, Design.Space, GlassPillButtonStyle, ListBoxFrame, ListBoxProbe, ModSettings, Palette, SolidGlassButtonStyle, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `let title: String` (Views/Shared/UniversalButton.swift:63)
- `let action: () -> Void` (Views/Shared/UniversalButton.swift:64)
- `init(_ title: String, action: () -> Void)` (Views/Shared/UniversalButton.swift:66)
- `var body: some View` (Views/Shared/UniversalButton.swift:71)

### ExplicitBadge (struct)

Declared: `Views/Shared/ExplicitBadge.swift:3`; extended: `Views/Shared/ExplicitBadge.swift:33`

Used by 10 files: `Debug/CornersView.swift` 3, `Views/Album/AlbumDetailView+Popular.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 2, `Views/Artist/OnlineArtistView+Albums.swift` 2, `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/NowPlayingView+Title.swift` 2, `Views/Search/SearchView+FeatureRow.swift` 2

Uses: CleanBadge, Design, Design.Shared, Palette, SongShown, TrailingSwipeMarker.View

- `var width: CGFloat` (Views/Shared/ExplicitBadge.swift:6)
- `var height: CGFloat` (Views/Shared/ExplicitBadge.swift:7)
- `var cornerRadius: CGFloat` (Views/Shared/ExplicitBadge.swift:8)
- `var fontSize: CGFloat` (Views/Shared/ExplicitBadge.swift:11)
- `var fill` (Views/Shared/ExplicitBadge.swift:12)
- `var blend: BlendMode` (Views/Shared/ExplicitBadge.swift:13)
- `var letter` (Views/Shared/ExplicitBadge.swift:14)
- `var body: some View` (Views/Shared/ExplicitBadge.swift:16)
- `static func song(_ id: String?) -> ExplicitBadge` (Views/Shared/ExplicitBadge.swift:35)
- `static func song(shown: SongShown?) -> ExplicitBadge` (Views/Shared/ExplicitBadge.swift:39)
- `static func list(_ id: String? = nil) -> ExplicitBadge` (Views/Shared/ExplicitBadge.swift:44)
- `static func list(shown: SongShown) -> ExplicitBadge` (Views/Shared/ExplicitBadge.swift:48)
- `static func nowPlaying(_ id: String?) -> ExplicitBadge` (Views/Shared/ExplicitBadge.swift:58)
- `static func nowPlaying(letter: String) -> ExplicitBadge` (Views/Shared/ExplicitBadge.swift:62)

### FilePicker (enum)

Declared: `Views/Shared/FilePicker.swift:5`

Used by 2 files: `Views/Create/CreateView.swift` 1, `Views/Settings/ImportLibraryView.swift` 1

Uses: TopController

- `static func present(types: [UTType], multiple: Bool, onPick: ([URL]) -> Void)` (Views/Shared/FilePicker.swift:8)

### FilePicker.Delegate (class)

Declared: `Views/Shared/FilePicker.swift:19`

Used by 1 files: `Backend/Lyrics/TTMLParser.swift` 2

Uses: TopController

- `init(onPick: ([URL]) -> Void)` (Views/Shared/FilePicker.swift:22)
- `func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL])` (Views/Shared/FilePicker.swift:26)
- `func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController)` (Views/Shared/FilePicker.swift:31)

### FittedSheet (enum)

Declared: `Views/Shared/SheetHeights.swift:94`

Used by 1 files: `Views/Shared/ShareKit.swift` 1

Uses: Design, Design.Space, FittedSheetHost, Haptics, HostedSheet, SheetBottomStack, SheetFit, SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Heights, SheetFit.Screen, TopController, TrailingSwipeMarker.View

- `static func present<Content: View>(_ make: (() -> Void) -> Content)` (Views/Shared/SheetHeights.swift:95)

### FittedSheetHost (class)

Declared: `Views/Shared/SheetHeights.swift:137`

Used by: no other file.

Uses: Design, Design.Space, FittedSheet, Haptics, HostedSheet, SheetBottomStack, SheetFit, SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Heights, SheetFit.Screen, TopController, TrailingSwipeMarker.View

- `static let fitted` (Views/Shared/SheetHeights.swift:138)
- `override var preferredContentSize: CGSize` (Views/Shared/SheetHeights.swift:140)

### FrameDriver (class)

Declared: `Views/Shared/SwipePager.swift:341`

Used by 2 files: `Views/Album/AlbumActionRow.swift` 2, `Views/Library/LibraryAlbumOrdering.swift` 1

Uses: Design, Design.Shared, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static func easeOut(_ t: Double) -> Double` (Views/Shared/SwipePager.swift:350)
- `func run(from: CGFloat, to: CGFloat, duration: CFTimeInterval, curve: (Double) -> Double = FrameDriver.easeOut, onFrame: (CGFloat) -> Void)` (Views/Shared/SwipePager.swift:352)
- `func stop()` (Views/Shared/SwipePager.swift:367)
- `func finish()` (Views/Shared/SwipePager.swift:373)

### FrameVideoSource (class)

Declared: `Views/Shared/AnimatedCover.swift:193`

Used by 2 files: `Views/NowPlaying/FlightVideo.swift` 7, `Views/NowPlaying/NowPlayingView.swift` 1

Uses: CoverPlayhead, Covers, FrameVideoView, LoopingVideoView, LoopingVideoView.PlayerView, PictureFit, TrailingSwipeMarker.View, Work

- `static func lastFrame(_ url: URL) -> CGImage?` (Views/Shared/AnimatedCover.swift:196)
- `static func storeFrame(_ frame: CGImage, for url: URL)` (Views/Shared/AnimatedCover.swift:202)
- `static weak var nowPlaying: FrameVideoSource?` (Views/Shared/AnimatedCover.swift:206)
- `static var fullBleedActive` (Views/Shared/AnimatedCover.swift:208)
- `let url: URL` (Views/Shared/AnimatedCover.swift:209)
- `init(url: URL)` (Views/Shared/AnimatedCover.swift:226)
- `func setPaused(_ paused: Bool)` (Views/Shared/AnimatedCover.swift:267)
- `func frame() -> CGImage?` (Views/Shared/AnimatedCover.swift:280)

### FrameVideoView (struct)

Declared: `Views/Shared/AnimatedCover.swift:300`

Used by 2 files: `Views/Album/AlbumDetailView+Header.swift` 1, `Views/NowPlaying/NowPlayingView+Layout.swift` 1

Uses: CoverPlayhead, Covers, FrameVideoSource, LoopingVideoView, LoopingVideoView.PlayerView, PictureFit, TrailingSwipeMarker.View, Work

- `let paused: Bool` (Views/Shared/AnimatedCover.swift:303)
- `let nowPlaying: Bool` (Views/Shared/AnimatedCover.swift:304)
- `init(url: URL, paused: Bool = false, nowPlaying: Bool = false)` (Views/Shared/AnimatedCover.swift:306)
- `var body: some View` (Views/Shared/AnimatedCover.swift:312)

### GlassField (enum)

Declared: `Views/Shared/ToolbarChrome.swift:223`

Used by 5 files: `Views/Search/SearchView+Glass.swift` 1, `Views/Search/SearchView.swift` 3, `Views/Settings/ImportLibraryView.swift` 2, `Views/Settings/ModulesView.swift` 5, `Views/Social/SocialProfile.swift` 2

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `static let height: CGFloat` (Views/Shared/ToolbarChrome.swift:224)
- `static let inset: CGFloat` (Views/Shared/ToolbarChrome.swift:225)
- `static var barHeight: CGFloat` (Views/Shared/ToolbarChrome.swift:226)
- `static var textInset: CGFloat` (Views/Shared/ToolbarChrome.swift:227)
- `static let listFirstBoxTop: CGFloat` (Views/Shared/ToolbarChrome.swift:228)

### GlassFieldBox (struct)

Declared: `Views/Shared/ToolbarChrome.swift:231`

Used by 2 files: `Views/Search/SearchView+Glass.swift` 1, `Views/Settings/ModulesView.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `var filled` (Views/Shared/ToolbarChrome.swift:232)
- `let field: () -> Field` (Views/Shared/ToolbarChrome.swift:233)
- `var body: some View` (Views/Shared/ToolbarChrome.swift:235)

### GlassPillButtonStyle (struct)

Declared: `Views/Shared/UniversalButton.swift:42`

Used by: no other file.

Uses: ArtistPlayButton, BottomStack, BottomStack.Insets, BottomStack.ScrollRoom, Design, Design.List, Design.Space, DestructiveButton, ListBoxFrame, ListBoxProbe, ModSettings, Palette, SolidGlassButtonStyle, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `var useFullWidth` (Views/Shared/UniversalButton.swift:43)
- `func makeBody(configuration: Configuration) -> some View` (Views/Shared/UniversalButton.swift:45)

### GlassRim (struct)

Declared: `Views/Shared/ArtworkView.swift:132`

Used by 2 files: `Debug/EdgeGlassPick.swift` 1, `Views/Search/SearchView+Genres.swift` 1

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `let corner: CGFloat` (Views/Shared/ArtworkView.swift:133)
- `var side: CGFloat` (Views/Shared/ArtworkView.swift:134)
- `var body: some View` (Views/Shared/ArtworkView.swift:136)
- `var stock: some View` (Views/Shared/ArtworkView.swift:144)

### GlassRimRing (struct)

Declared: `Views/Shared/ArtworkView.swift:155`

Used by 1 files: `Debug/EdgeGlassPick.swift` 1

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `let corner: CGFloat` (Views/Shared/ArtworkView.swift:156)
- `let width: CGFloat` (Views/Shared/ArtworkView.swift:157)
- `func path(in rect: CGRect) -> Path` (Views/Shared/ArtworkView.swift:159)

### GlassSearchField (struct)

Declared: `Views/Shared/ToolbarChrome.swift:243`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `let prompt: String` (Views/Shared/ToolbarChrome.swift:244)
- `var text: String` (Views/Shared/ToolbarChrome.swift:245)
- `var body: some View` (Views/Shared/ToolbarChrome.swift:247)

### GlassSwitcher (struct)

Declared: `Views/Shared/ToolbarChrome.swift:260`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/Search/SearchView.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `let options: [Option]` (Views/Shared/ToolbarChrome.swift:261)
- `let selection: Option` (Views/Shared/ToolbarChrome.swift:262)
- `let title: (Option) -> String` (Views/Shared/ToolbarChrome.swift:263)
- `let onSelect: (Option) -> Void` (Views/Shared/ToolbarChrome.swift:264)
- `var body: some View` (Views/Shared/ToolbarChrome.swift:268)

### GridTile (struct)

Declared: `Views/Shared/StatsLook.swift:155`; extended: `Views/Shared/StatsLook.swift:232`

Used by 4 files: `Views/Library/LibraryHome.swift` 3, `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialView.swift` 1, `Views/Trackers/HomeExploreView.swift` 1

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `let title: String` (Views/Shared/StatsLook.swift:156)
- `let subtitle: String?` (Views/Shared/StatsLook.swift:157)
- `let side: CGFloat` (Views/Shared/StatsLook.swift:158)
- `var centered` (Views/Shared/StatsLook.swift:159)
- `var nowPlaying: Bool?` (Views/Shared/StatsLook.swift:160)
- `let art: () -> Art` (Views/Shared/StatsLook.swift:161)
- `var badge: () -> Badge` (Views/Shared/StatsLook.swift:162)
- `var body: some View` (Views/Shared/StatsLook.swift:164)
- `init(title: String, subtitle: String?, side: CGFloat, centered: Bool = false, nowPlaying: Bool? = nil, art: () -> Art)` (Views/Shared/StatsLook.swift:233)

### HandIcons (enum)

Declared: `Views/Shared/HandIcons.swift:4`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: AlbumEditPanel.Tab, BigIcon, HandIconSize, TouchLog, TrailingSwipeMarker.View

- `static func asset(_ name: String) -> String?` (Views/Shared/HandIcons.swift:5)
- `static func asset(_ name: String, drawnAt size: CGFloat) -> String?` (Views/Shared/HandIcons.swift:11)
- `static func drawn(_ name: String, _ configuration: UIImage.SymbolConfiguration, color: UIColor = .white, drawnAt size: CGFloat? = nil) -> UIImage?` (Views/Shared/HandIcons.swift:16)
- `static func drawBackArrow()` (Views/Shared/HandIcons.swift:27)

### Haptics (enum)

Declared: `Views/Shared/SheetHeights.swift:149`

Used by 10 files: `App/ContentView.swift` 1, `Backend/Clean/CleanJobs.swift` 1, `Views/QueueTab/DuplicatesView.swift` 3, `Views/Settings/UnlockSheet.swift` 1, `Views/Social/SocialInbox.swift` 2, `Views/Social/SocialProfile.swift` 4, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialRecapReveal.swift` 1, `Views/Social/SocialReportStore.swift` 1, `Views/Social/SongShareSheet.swift` 2

Uses: Design, Design.Space, FittedSheet, FittedSheetHost, HostedSheet, SheetBottomStack, SheetFit, SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Heights, SheetFit.Screen, TopController, TrailingSwipeMarker.View

- `static func success()` (Views/Shared/SheetHeights.swift:150)

### HostedSheet (enum)

Declared: `Views/Shared/SheetHeights.swift:112`

Used by 4 files: `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/Library/PlaylistsView.swift` 1, `Views/Settings/UnlockSheet.swift` 1

Uses: Design, Design.Space, FittedSheet, FittedSheetHost, Haptics, SheetBottomStack, SheetFit, SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Heights, SheetFit.Screen, TopController, TrailingSwipeMarker.View

- `static func present<Content: View>(_ content: Content)` (Views/Shared/SheetHeights.swift:113)

### IconBox (struct)

Declared: `Views/Shared/IconBox.swift:12`

Used by 2 files: `Views/Create/CreateView.swift` 2, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1

Uses: TrailingSwipeMarker.View

- `let systemName: String` (Views/Shared/IconBox.swift:13)
- `var size: CGFloat` (Views/Shared/IconBox.swift:14)
- `var font: Font` (Views/Shared/IconBox.swift:15)
- `var offsetY: CGFloat` (Views/Shared/IconBox.swift:16)
- `var touchTarget: CGFloat?` (Views/Shared/IconBox.swift:17)
- `var body: some View` (Views/Shared/IconBox.swift:19)

### InitialPicture (struct)

Declared: `Views/Shared/AvatarImage.swift:29`

Used by 5 files: `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/Settings/BackendSettingsView.swift` 1, `Views/Social/CommentNoticeRows.swift` 1, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialSample.swift` 1

Uses: AvatarImage, AvatarPicture, Covers, CreateService, InitialLetter, PictureFit, TrailingSwipeMarker.View

- `let name: String?` (Views/Shared/AvatarImage.swift:30)
- `let fill: Fill` (Views/Shared/AvatarImage.swift:31)
- `let side: CGFloat` (Views/Shared/AvatarImage.swift:32)
- `var fit: PictureFit` (Views/Shared/AvatarImage.swift:33)
- `var body: some View` (Views/Shared/AvatarImage.swift:35)

### ListBoxFrame (class)

Declared: `Views/Shared/UniversalButton.swift:98`

Used by: no other file.

Uses: ArtistPlayButton, BottomStack, BottomStack.Insets, BottomStack.ScrollRoom, Design, Design.List, Design.Space, DestructiveButton, GlassPillButtonStyle, ListBoxProbe, ModSettings, Palette, SolidGlassButtonStyle, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `static let shared` (Views/Shared/UniversalButton.swift:99)
- `private(set) var box: CGRect` (Views/Shared/UniversalButton.swift:100)
- `private(set) var list: CGRect` (Views/Shared/UniversalButton.swift:101)
- `func set(box newBox: CGRect, list newList: CGRect)` (Views/Shared/UniversalButton.swift:103)

### ListBoxProbe (struct)

Declared: `Views/Shared/UniversalButton.swift:109`

Used by: no other file.

Uses: ArtistPlayButton, BottomStack, BottomStack.Insets, BottomStack.ScrollRoom, Design, Design.List, Design.Space, DestructiveButton, GlassPillButtonStyle, ListBoxFrame, ModSettings, Palette, SolidGlassButtonStyle, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `func makeUIView(context: Context) -> ProbeView` (Views/Shared/UniversalButton.swift:110)
- `func updateUIView(_ uiView: ProbeView, context: Context)` (Views/Shared/UniversalButton.swift:112)

### ListBoxProbe.ProbeView (class)

Declared: `Views/Shared/UniversalButton.swift:114`

Used by: not traced (another type has the same name).

Uses: ArtistPlayButton, BottomStack, BottomStack.Insets, BottomStack.ScrollRoom, Design, Design.List, Design.Space, DestructiveButton, GlassPillButtonStyle, ListBoxFrame, ModSettings, Palette, SolidGlassButtonStyle, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `override func didMoveToWindow()` (Views/Shared/UniversalButton.swift:115)
- `override func layoutSubviews()` (Views/Shared/UniversalButton.swift:120)

### LoadingRingView (struct)

Declared: `Views/Shared/LoadingRingView.swift:3`

Used by 1 files: `Views/Album/AlbumSongRow.swift` 1

Uses: Design, Design.Shared, FileStorage, LoadingRing, LoadingRing.Point, LoadingRing.Pose, NoteMorph, NoteMorph.Outline, SongLoading, SongLoading.Match, TrailingSwipeMarker.View, WebSignIn.Stop, WholeNoteRingView

- `var side: CGFloat` (Views/Shared/LoadingRingView.swift:4)
- `var body: some View` (Views/Shared/LoadingRingView.swift:15)

### LoopingVideoView (struct)

Declared: `Views/Shared/AnimatedCover.swift:152`

Used by 1 files: `Vitrine/VitrineFullscreenPlayer.swift` 1

Uses: CoverPlayhead, Covers, FrameVideoSource, FrameVideoView, PictureFit, TrailingSwipeMarker.View, Work

- `let url: URL` (Views/Shared/AnimatedCover.swift:153)
- `func makeUIView(context: Context) -> PlayerView` (Views/Shared/AnimatedCover.swift:166)
- `func updateUIView(_ view: PlayerView, context: Context)` (Views/Shared/AnimatedCover.swift:180)
- `static func dismantleUIView(_ view: PlayerView, coordinator: ())` (Views/Shared/AnimatedCover.swift:182)

### LoopingVideoView.PlayerView (class)

Declared: `Views/Shared/AnimatedCover.swift:155`

Used by: no other file.

Uses: CoverPlayhead, Covers, FrameVideoSource, FrameVideoView, PictureFit, TrailingSwipeMarker.View, Work

- `override class var layerClass: AnyClass` (Views/Shared/AnimatedCover.swift:156)
- `var looper: AVPlayerLooper?` (Views/Shared/AnimatedCover.swift:157)
- `func watchForeground()` (Views/Shared/AnimatedCover.swift:162)

### MeaningPages (enum)

Declared: `Views/Shared/PageSwipeLanding.swift:182`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 2

Uses: CardSwipe, PageSlide, PageSwipeDrag, PageSwipeLanding, PageSwipeStart

- `static func lines(_ meanings: [String?]) -> [Int]` (Views/Shared/PageSwipeLanding.swift:183)
- `static func page(of line: Int, in meanings: [String?]) -> Int?` (Views/Shared/PageSwipeLanding.swift:190)

### MessageBar (struct)

Declared: `Views/Shared/MessageBar.swift:3`; extended: `Views/Shared/MessageBar.swift:23`

Used by 4 files: `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialInbox.swift` 1, `Views/Social/SongShareSheet.swift` 1

Uses: Design, Design.Control, Design.Space, TrailingSwipeMarker.View

- `let placeholder: String` (Views/Shared/MessageBar.swift:4)
- `var draft: String` (Views/Shared/MessageBar.swift:5)
- `let send: () -> Void` (Views/Shared/MessageBar.swift:6)
- `var trailing: () -> Trailing` (Views/Shared/MessageBar.swift:7)
- `var body: some View` (Views/Shared/MessageBar.swift:9)
- `init(placeholder: String, draft: Binding<String>, send: () -> Void)` (Views/Shared/MessageBar.swift:24)

### NativeDotsMenu (struct)

Declared: `Views/Shared/NativeDotsMenu.swift:7`

Used by 4 files: `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Search/SearchView+Rows.swift` 2, `Views/Stats/RadioView.swift` 1

Uses: DownloadMenuSymbol, MediaItem, ShareKit

- `let hasAlbum: Bool` (Views/Shared/NativeDotsMenu.swift:8)
- `let onPlay: () -> Void` (Views/Shared/NativeDotsMenu.swift:9)
- `let onGoToAlbum: () -> Void` (Views/Shared/NativeDotsMenu.swift:10)
- `let onAddToPlaylist: () -> Void` (Views/Shared/NativeDotsMenu.swift:11)
- `var addToLibrary: (() -> Void)?` (Views/Shared/NativeDotsMenu.swift:15)
- `var downloadOffline: (() -> Void)?` (Views/Shared/NativeDotsMenu.swift:16)
- `var shareItems: (() -> [any Sendable])?` (Views/Shared/NativeDotsMenu.swift:17)
- `var shareSong: MediaItem?` (Views/Shared/NativeDotsMenu.swift:18)
- `func makeCoordinator() -> Coordinator` (Views/Shared/NativeDotsMenu.swift:20)
- `func makeUIView(context: Context) -> UIButton` (Views/Shared/NativeDotsMenu.swift:22)
- `func updateUIView(_ button: UIButton, context: Context)` (Views/Shared/NativeDotsMenu.swift:37)

### NativeDotsMenu.Coordinator (class)

Declared: `Views/Shared/NativeDotsMenu.swift:99`

Used by: not traced (another type has the same name).

Uses: DownloadMenuSymbol, MediaItem, ShareKit

- `var parent: NativeDotsMenu` (Views/Shared/NativeDotsMenu.swift:100)
- `init(_ parent: NativeDotsMenu)` (Views/Shared/NativeDotsMenu.swift:101)

### NotCountedMark (struct)

Declared: `Views/Shared/StatsLook.swift:38`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `var body: some View` (Views/Shared/StatsLook.swift:39)

### PageCard (struct)

Declared: `Views/Shared/SwipePager.swift:279`

Used by: no other file.

Uses: Design, Design.Shared, FrameDriver, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let drag: PageSwipeDrag` (Views/Shared/SwipePager.swift:280)
- `let side: CGFloat` (Views/Shared/SwipePager.swift:281)
- `var height: CGFloat` (Views/Shared/SwipePager.swift:282)
- `var towardPage` (Views/Shared/SwipePager.swift:283)
- `static let scale: CGFloat` (Views/Shared/SwipePager.swift:285)
- `static let gap: CGFloat` (Views/Shared/SwipePager.swift:286)
- `static let shrinkAt: CGFloat` (Views/Shared/SwipePager.swift:287)
- `static func shrink(progress: CGFloat) -> CGFloat` (Views/Shared/SwipePager.swift:289)
- `static func revealedHeight(screen: CGFloat, moving: Bool) -> CGFloat?` (Views/Shared/SwipePager.swift:294)
- `func body(content: Content) -> some View` (Views/Shared/SwipePager.swift:299)

### PageSlide (struct)

Declared: `Views/Shared/PageSwipeLanding.swift:3`

Used by: no other file.

Uses: CardSwipe, MeaningPages, PageSwipeDrag, PageSwipeLanding, PageSwipeStart

- `var from: CGFloat` (Views/Shared/PageSwipeLanding.swift:4)
- `var to: CGFloat` (Views/Shared/PageSwipeLanding.swift:5)
- `var start` (Views/Shared/PageSwipeLanding.swift:6)
- `var landsPage` (Views/Shared/PageSwipeLanding.swift:7)
- `var velocity: CGFloat` (Views/Shared/PageSwipeLanding.swift:8)
- `func offset(at now: Date) -> CGFloat` (Views/Shared/PageSwipeLanding.swift:12)
- `func moving(at now: Date) -> Bool` (Views/Shared/PageSwipeLanding.swift:19)

### PageSlideDriver (class)

Declared: `Views/Shared/SwipePager.swift:150`

Used by: no other file.

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `func run(onFrame: (Date) -> Bool, done: () -> Void)` (Views/Shared/SwipePager.swift:155)
- `func stop()` (Views/Shared/SwipePager.swift:164)
- `func finish()` (Views/Shared/SwipePager.swift:171)

### PageSwipeDrag (struct)

Declared: `Views/Shared/PageSwipeLanding.swift:89`

Used by 5 files: `Views/Album/AlbumActionRow.swift` 2, `Views/Search/SearchView.swift` 1, `Views/Shared/SwipeDeckCard.swift` 2, `Views/Shared/SwipePager.swift` 3, `Views/Social/SocialChatPage.swift` 2

Uses: CardSwipe, MeaningPages, PageSlide, PageSwipeLanding, PageSwipeStart

- `var dragX: CGFloat` (Views/Shared/PageSwipeLanding.swift:90)
- `var pageWidth: CGFloat` (Views/Shared/PageSwipeLanding.swift:91)
- `private(set) var pending: Int?` (Views/Shared/PageSwipeLanding.swift:92)
- `private(set) var held: Int?` (Views/Shared/PageSwipeLanding.swift:93)
- `private(set) var dragging` (Views/Shared/PageSwipeLanding.swift:94)
- `func slideOffset(at now: Date) -> CGFloat` (Views/Shared/PageSwipeLanding.swift:100)
- `func sliding(at now: Date) -> Bool` (Views/Shared/PageSwipeLanding.swift:104)
- `func neighbor(of index: Int, count: Int) -> Int?` (Views/Shared/PageSwipeLanding.swift:106)
- `mutating func changed(_ dx: CGFloat, index: Int, count: Int, now: Date = Date()) -> Bool` (Views/Shared/PageSwipeLanding.swift:113)
- `mutating func ended(velocity: CGFloat, index: Int, count: Int, now: Date = Date()) -> (target: Int, haptic: Bool)` (Views/Shared/PageSwipeLanding.swift:134)
- `mutating func catchLanding(now: Date = Date()) -> Int?` (Views/Shared/PageSwipeLanding.swift:153)
- `mutating func landed(_ target: Int) -> Bool` (Views/Shared/PageSwipeLanding.swift:164)
- `mutating func settled()` (Views/Shared/PageSwipeLanding.swift:171)

### PageSwipeHaptic (enum)

Declared: `Views/Shared/SwipePager.swift:321`

Used by 6 files: `Views/Album/AlbumActionRow.swift` 2, `Views/Library/LibraryAlbumOrdering.swift` 3, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/NowPlaying/SongCommentsViews.swift` 3, `Views/Shared/SwipeDeckCard.swift` 3, `Views/Stats/RadioView.swift` 3

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static func prepare()` (Views/Shared/SwipePager.swift:325)
- `static func fire()` (Views/Shared/SwipePager.swift:330)
- `static func tick()` (Views/Shared/SwipePager.swift:335)

### PageSwipeLanding (enum)

Declared: `Views/Shared/PageSwipeLanding.swift:24`

Used by 6 files: `Views/Album/AlbumActionRow.swift` 1, `Views/Onboarding/Tour.swift` 1, `Views/Shared/SwipeDeckCard.swift` 3, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialPictureOpen.swift` 2, `Views/Social/SocialView.swift` 1

Uses: CardSwipe, MeaningPages, PageSlide, PageSwipeDrag, PageSwipeStart

- `static let flickSpeed: CGFloat` (Views/Shared/PageSwipeLanding.swift:25)
- `static let backSpeed: CGFloat` (Views/Shared/PageSwipeLanding.swift:26)
- `static let armShare: CGFloat` (Views/Shared/PageSwipeLanding.swift:27)
- `static let slideSpring` (Views/Shared/PageSwipeLanding.swift:28)
- `static let settleSpring` (Views/Shared/PageSwipeLanding.swift:29)
- `static func target(index: Int, count: Int, position: CGFloat, velocity: CGFloat, pageWidth: CGFloat) -> Int` (Views/Shared/PageSwipeLanding.swift:31)

### PageSwipeShift (struct)

Declared: `Views/Shared/SwipePager.swift:252`

Used by: no other file.

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let state: PageSwipeState` (Views/Shared/SwipePager.swift:253)
- `var side: CGFloat` (Views/Shared/SwipePager.swift:254)
- `var axis: Axis` (Views/Shared/SwipePager.swift:255)
- `nonisolated static func length(along axis: Axis, size: CGSize, insets: EdgeInsets) -> CGFloat` (Views/Shared/SwipePager.swift:257)
- `func body(content: Content) -> some View` (Views/Shared/SwipePager.swift:261)

### PageSwipeStart (enum)

Declared: `Views/Shared/PageSwipeLanding.swift:46`

Used by 2 files: `Views/Shared/SwipePager.swift` 1, `Views/Stats/HorizontalPageSwipe.swift` 11

Uses: CardSwipe, MeaningPages, PageSlide, PageSwipeDrag, PageSwipeLanding

- `static func pagerTakes(along: CGFloat, across: CGFloat, onRowWithTrailingActions: Bool) -> Bool` (Views/Shared/PageSwipeLanding.swift:47)
- `static func innerScrollerTakes(speed: CGFloat, offset: CGFloat, content: CGFloat, visible: CGFloat, leading: CGFloat = 0, trailing: CGFloat = 0) -> Bool` (Views/Shared/PageSwipeLanding.swift:52)
- `static func hasPage(toward speed: CGFloat, index: Int, count: Int) -> Bool` (Views/Shared/PageSwipeLanding.swift:60)
- `static func along(_ axis: Axis, _ point: CGPoint) -> CGFloat` (Views/Shared/PageSwipeLanding.swift:64)
- `static func across(_ axis: Axis, _ point: CGPoint) -> CGFloat` (Views/Shared/PageSwipeLanding.swift:68)
- `static func onRowWithTrailingActions<Node: AnyObject>(_ start: Node?, top: Node, parent: (Node) -> Node?, isRow: (Node) -> Bool, hasActions: (Node) -> Bool) -> Bool` (Views/Shared/PageSwipeLanding.swift:72)

### PageSwipeState (class)

Declared: `Views/Shared/SwipePager.swift:188`

Used by 4 files: `Views/Library/LocalArtistCatalogView.swift` 1, `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/Stats/RadioView.swift` 1, `Views/Stats/StatsPageDots.swift` 1

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var drag` (Views/Shared/SwipePager.swift:189)
- `private(set) var neighbor: Int?` (Views/Shared/SwipePager.swift:190)
- `private(set) var pending: Int?` (Views/Shared/SwipePager.swift:191)
- `var dragging: Bool` (Views/Shared/SwipePager.swift:194)
- `var sliding: Bool` (Views/Shared/SwipePager.swift:196)
- `func finishSlide()` (Views/Shared/SwipePager.swift:198)
- `func grab(dx: CGFloat, index: Int, count: Int, onLand: (Int) -> Void) -> Bool` (Views/Shared/SwipePager.swift:200)
- `func release(velocity: CGFloat, index: Int, count: Int, onFrame: () -> Void = {}, onLand: (Int) -> Void) -> (target: Int, haptic: Bool)` (Views/Shared/SwipePager.swift:216)

### PageTitleSwipe (class)

Declared: `Views/Shared/SwipePager.swift:388`

Used by 3 files: `Views/Library/LibraryView.swift` 1, `Views/Social/SocialView.swift` 1, `Views/Stats/RadioView.swift` 2

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static let stats` (Views/Shared/SwipePager.swift:401)
- `static let library` (Views/Shared/SwipePager.swift:402)
- `var progress: CGFloat` (Views/Shared/SwipePager.swift:404)
- `var neighborTitle: String?` (Views/Shared/SwipePager.swift:405)
- `var neighbor: Int?` (Views/Shared/SwipePager.swift:406)
- `var fadeTitle: String?` (Views/Shared/SwipePager.swift:407)
- `var fade: CGFloat` (Views/Shared/SwipePager.swift:408)
- `var pageWidth: CGFloat` (Views/Shared/SwipePager.swift:409)
- `func crossfade(to title: String?, _ fraction: CGFloat)` (Views/Shared/SwipePager.swift:411)
- `func follow(_ slide: Slide, title: (Int) -> String)` (Views/Shared/SwipePager.swift:417)

### PageTitleSwipe.Slide (struct)

Declared: `Views/Shared/SwipePager.swift:389`

Used by: no other file.

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var neighbor: Int?` (Views/Shared/SwipePager.swift:390)
- `var progress: CGFloat` (Views/Shared/SwipePager.swift:391)
- `var pageWidth: CGFloat` (Views/Shared/SwipePager.swift:392)
- `init(neighbor: Int?, drag: PageSwipeDrag)` (Views/Shared/SwipePager.swift:394)

### PageTitleText (struct)

Declared: `Views/Shared/SwipePager.swift:505`

Used by 1 files: `Views/Shared/FadingTitleBar.swift` 1

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let text: String` (Views/Shared/SwipePager.swift:506)
- `var body: some View` (Views/Shared/SwipePager.swift:508)

### PagerArrow (struct)

Declared: `Views/Shared/PagerArrow.swift:3`

Used by 2 files: `Views/Album/AlbumDetailView+Header.swift` 2, `Views/Social/SocialView.swift` 1

Uses: Palette, TrailingSwipeMarker.View

- `let icon: String` (Views/Shared/PagerArrow.swift:4)
- `var body: some View` (Views/Shared/PagerArrow.swift:6)

### PagerGate (class)

Declared: `Views/Shared/SwipePager.swift:14`

Used by: no other file.

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var open` (Views/Shared/SwipePager.swift:15)

### PagerProgress (struct)

Declared: `Views/Shared/SwipePager.swift:4`

Used by 1 files: `Views/Lyrics/LyricsPopovers.swift` 1

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var neighbor: Int?` (Views/Shared/SwipePager.swift:5)
- `var fraction: CGFloat` (Views/Shared/SwipePager.swift:6)

### Palette (enum)

Declared: `Views/Shared/Theme.swift:3`

Used by 53 files: `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/AlbumBackdrop.swift` 1, `Views/Album/AlbumDetailPieces.swift` 2, `Views/Album/AlbumDetailView+Artists.swift` 1, `Views/Album/AlbumDetailView+Footer.swift` 1, `Views/Album/AlbumDetailView+Popular.swift` 1, `Views/Album/AlbumDetailView+RowMenu.swift` 1, `Views/Album/AlbumDetailView+Subtitle.swift` 1, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Album/AlbumSongRow.swift` 4, `Views/Album/SongVideoSwitch.swift` 1, `Views/Artist/ArtistSectionHeader.swift` 1, `Views/Create/CreateView.swift` 1, `Views/History/HistoryMapPieces.swift` 4, `Views/History/HistoryMapView.swift` 3, `Views/History/HistorySessionPlays.swift` 1, `Views/History/HistorySongSection.swift` 2, `Views/History/LibraryChangesView.swift` 2, `Views/History/PlaylistHistoryView.swift` 3, `Views/History/SessionsHeader.swift` 1, `Views/Library/LibraryHome.swift` 5, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LibraryView.swift` 2, `Views/Library/LocalArtistCatalogView.swift` 3, `Views/Library/PinHistoryView.swift` 4, `Views/Library/PlaylistsView.swift` 3, `Views/Lyrics/AttachLyricsSheet.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/NowPlaying/SongCommentsViews.swift` 3, `Views/Search/SearchView+Genres.swift` 2, `Views/Search/SearchView+ResultsList.swift` 2, `Views/Settings/DirectoryListingView.swift` 1, `Views/Settings/SettingRow.swift` 1, `Views/Settings/UnlockSheet.swift` 3, `Views/Shared/ArtworkView.swift` 3, `Views/Shared/BackroomWatermark.swift` 1, `Views/Shared/ExplicitBadge.swift` 2, `Views/Shared/PagerArrow.swift` 1, `Views/Shared/StatsLook.swift` 1, `Views/Shared/ToolbarChrome.swift` 1, `Views/Shared/UniversalButton.swift` 1, `Views/Social/CommentNoticeRows.swift` 2, `Views/Social/InboxNoticeRows.swift` 2, `Views/Social/SocialChatPage.swift` 2, `Views/Social/SocialInbox.swift` 4, `Views/Social/SocialProfile.swift` 16, `Views/Social/SocialRecapReveal.swift` 12, `Views/Social/SocialSchoolSearch.swift` 1, `Views/Social/SocialSettings.swift` 1, `Views/Social/SocialView.swift` 2, `Views/Social/SongShareSheet.swift` 5, `Views/Trackers/ArtistCatalogView.swift` 10

Uses: ModSettings, TrailRGB, TrailingSwipeMarker.View

- `static let accent` (Views/Shared/Theme.swift:4)
- `static let link` (Views/Shared/Theme.swift:5)
- `static let success` (Views/Shared/Theme.swift:6)
- `static let removed` (Views/Shared/Theme.swift:7)
- `static let destructive` (Views/Shared/Theme.swift:8)
- `static let queueSwipe` (Views/Shared/Theme.swift:9)
- `static let gold` (Views/Shared/Theme.swift:10)
- `static func trail(_ rgb: TrailRGB) -> Color` (Views/Shared/Theme.swift:11)
- `static var pillIcon: Color` (Views/Shared/Theme.swift:16)
- `static let controlBackground` (Views/Shared/Theme.swift:17)
- `static let secondaryText` (Views/Shared/Theme.swift:18)
- `static let trackNumber` (Views/Shared/Theme.swift:20)
- `static let explicitBadge` (Views/Shared/Theme.swift:21)
- `static let rowDots` (Views/Shared/Theme.swift:22)
- `static let gridSubtitle` (Views/Shared/Theme.swift:24)
- `static let separator` (Views/Shared/Theme.swift:31)
- `static let albumArtworkMultiplier` (Views/Shared/Theme.swift:32)
- `static let commentBubble` (Views/Shared/Theme.swift:33)
- `static let commentMine` (Views/Shared/Theme.swift:34)
- `static let commentAvatars: [Color]` (Views/Shared/Theme.swift:35)
- `static let genreCards: [[Color]]` (Views/Shared/Theme.swift:39)

### PickList (enum)

Declared: `Views/Shared/ArrowPopover.swift:38`

Used by 3 files: `Views/Album/AlbumArtistsPopover.swift` 1, `Views/History/SessionsHeader.swift` 3, `Views/Social/SocialProfile.swift` 1

Uses: Design, Design.Shared, Design.Space, PickListPopover, PopoverStepButtonStyle, TileLabel, TrailingSwipeMarker.View

- `static let pictureSide: CGFloat` (Views/Shared/ArrowPopover.swift:39)

### PickListPopover (struct)

Declared: `Views/Shared/ArrowPopover.swift:42`

Used by 3 files: `Views/Album/AlbumArtistsPopover.swift` 1, `Views/History/SessionsHeader.swift` 1, `Views/Social/SocialProfile.swift` 1

Uses: Design, Design.Shared, Design.Space, PickList, PopoverStepButtonStyle, TileLabel, TrailingSwipeMarker.View

- `let items: [Item]` (Views/Shared/ArrowPopover.swift:43)
- `let name: (Item) -> String` (Views/Shared/ArrowPopover.swift:44)
- `let caption: String` (Views/Shared/ArrowPopover.swift:45)
- `let picture: (Item) -> Picture` (Views/Shared/ArrowPopover.swift:46)
- `let onPick: (Item) -> Void` (Views/Shared/ArrowPopover.swift:47)
- `var body: some View` (Views/Shared/ArrowPopover.swift:49)

### PictureBoxRow (struct)

Declared: `Views/Shared/ArtworkView.swift:18`

Used by: no other file.

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `let look: PictureCardLook` (Views/Shared/ArtworkView.swift:19)
- `let place: BoxRowPlace` (Views/Shared/ArtworkView.swift:20)
- `let trailing: CGFloat` (Views/Shared/ArtworkView.swift:21)
- `func body(content: Content) -> some View` (Views/Shared/ArtworkView.swift:23)

### PictureCard (struct)

Declared: `Views/Shared/ArtworkView.swift:67`

Used by 5 files: `Views/History/HistoryMapPieces.swift` 1, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialProfile.swift` 1, `Views/Social/SongShareSheet.swift` 1

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `let look: PictureCardLook` (Views/Shared/ArtworkView.swift:68)
- `var trailing: CGFloat?` (Views/Shared/ArtworkView.swift:69)
- `var fill: PictureCardFill` (Views/Shared/ArtworkView.swift:70)
- `let art: () -> Art` (Views/Shared/ArtworkView.swift:71)
- `let content: () -> Content` (Views/Shared/ArtworkView.swift:72)
- `var body: some View` (Views/Shared/ArtworkView.swift:74)

### PictureCardBackground (struct)

Declared: `Views/Shared/ArtworkView.swift:52`

Used by: no other file.

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `let fill: PictureCardFill` (Views/Shared/ArtworkView.swift:53)
- `let shape: PictureCardShape` (Views/Shared/ArtworkView.swift:54)
- `func body(content: Content) -> some View` (Views/Shared/ArtworkView.swift:56)

### PictureCardFill (enum)

Declared: `Views/Shared/ArtworkView.swift:44`

Used by: no other file.

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

Cases: glass, tintedGlass, color, material, plain

### PictureCardLook (struct)

Declared: `Views/Shared/PictureCardLooks.swift:3`; extended: `Views/Shared/PictureCardLooks.swift:15`

Used by 13 files: `Views/History/HistoryMapPieces.swift` 2, `Views/History/HistoryPieces.swift` 7, `Views/History/PlaylistHistoryView.swift` 6, `Views/QueueTab/DuplicatesView.swift` 4, `Views/Settings/BackendSettingsView.swift` 8, `Views/Settings/SettingRow.swift` 5, `Views/Shared/ArtworkView.swift` 4, `Views/Social/SocialChatPage.swift` 4, `Views/Social/SocialInbox.swift` 4, `Views/Social/SocialProfile.swift` 2, `Views/Social/SocialProfileCode.swift` 3, `Views/Social/SongShareSheet.swift` 8, `Views/Stats/StatsGraph.swift` 5

Uses: Design, Design.Map, Design.Social, Design.Space, Design.Stats, PictureNest

- `let name: String` (Views/Shared/PictureCardLooks.swift:4)
- `let side: CGFloat` (Views/Shared/PictureCardLooks.swift:5)
- `var spacing: CGFloat` (Views/Shared/PictureCardLooks.swift:6)
- `var textGap: CGFloat` (Views/Shared/PictureCardLooks.swift:7)
- `var title: Font?` (Views/Shared/PictureCardLooks.swift:8)
- `var subtitle: Font?` (Views/Shared/PictureCardLooks.swift:9)
- `var detail: Font?` (Views/Shared/PictureCardLooks.swift:10)
- `var nest: PictureNest` (Views/Shared/PictureCardLooks.swift:12)
- `static let chips` (Views/Shared/PictureCardLooks.swift:16)
- `static let replied` (Views/Shared/PictureCardLooks.swift:19)
- `static let sentSong` (Views/Shared/PictureCardLooks.swift:22)
- `static let historyRow` (Views/Shared/PictureCardLooks.swift:25)
- `static let settingsRow` (Views/Shared/PictureCardLooks.swift:28)
- `static let versionRow` (Views/Shared/PictureCardLooks.swift:31)
- `static let account` (Views/Shared/PictureCardLooks.swift:34)
- `static let recap` (Views/Shared/PictureCardLooks.swift:37)
- `static let mapBubble` (Views/Shared/PictureCardLooks.swift:40)
- `static let statsHold` (Views/Shared/PictureCardLooks.swift:41)
- `static let songCode` (Views/Shared/PictureCardLooks.swift:44)
- `static let profileCode` (Views/Shared/PictureCardLooks.swift:45)
- `static let duplicate` (Views/Shared/PictureCardLooks.swift:46)

### PictureCardShape (struct)

Declared: `Views/Shared/ArtworkView.swift:35`

Used by 1 files: `Views/Stats/StatsGraph.swift` 1

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureColumnCard, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `var side: CGFloat?` (Views/Shared/ArtworkView.swift:36)
- `func path(in rect: CGRect) -> Path` (Views/Shared/ArtworkView.swift:38)

### PictureColumnCard (struct)

Declared: `Views/Shared/ArtworkView.swift:86`

Used by 1 files: `Views/QueueTab/DuplicatesView.swift` 1

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnInset, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `let look: PictureCardLook` (Views/Shared/ArtworkView.swift:87)
- `var fill: PictureCardFill` (Views/Shared/ArtworkView.swift:88)
- `let content: () -> Content` (Views/Shared/ArtworkView.swift:89)
- `var body: some View` (Views/Shared/ArtworkView.swift:91)

### PictureColumnInset (struct)

Declared: `Views/Shared/ArtworkView.swift:97`

Used by: no other file.

Uses: ArtworkBlank, ArtworkLoader, ArtworkView, BoxRowPlace, CoverPicture, Covers, Design, Design.List, Design.Shared, EdgeGlassPickRim, GlassRim, GlassRimRing, ImagePayload, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureFit, SongCover.Shown, TrailingSwipeMarker.View, Work

- `func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize` (Views/Shared/ArtworkView.swift:98)
- `func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ())` (Views/Shared/ArtworkView.swift:106)

### PlainMenuTintModifier (struct)

Declared: `Views/Shared/ToolbarChrome.swift:3`

Used by: no other file.

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Shared/ToolbarChrome.swift:4)

### PopoverStepButtonStyle (struct)

Declared: `Views/Shared/ArrowPopover.swift:26`

Used by: no other file.

Uses: Design, Design.Shared, Design.Space, PickList, PickListPopover, TileLabel, TrailingSwipeMarker.View

- `func makeBody(configuration: Configuration) -> some View` (Views/Shared/ArrowPopover.swift:27)

### PresentedSheets (enum)

Declared: `Views/Shared/PresentedSheets.swift:4`

Used by 1 files: `Views/Social/SocialProfileCode.swift` 1

- `static func close(then next: () -> Void)` (Views/Shared/PresentedSheets.swift:5)

### SettingsTopBarButton (struct)

Declared: `Views/Shared/ToolbarChrome.swift:98`

Used by 3 files: `Views/Library/LibraryView.swift` 1, `Views/Stats/RadioView.swift` 1, `Views/Trackers/HomeExploreView.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `var look: TopBarLook` (Views/Shared/ToolbarChrome.swift:99)
- `let action: () -> Void` (Views/Shared/ToolbarChrome.swift:100)
- `var body: some View` (Views/Shared/ToolbarChrome.swift:102)

### ShareKit (enum)

Declared: `Views/Shared/ShareKit.swift:6`

Used by 19 files: `Debug/FreezeLog.swift` 1, `Debug/ScreenPictureSections.swift` 1, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/LocalAlbumView.swift` 2, `Views/Album/OnlineAlbumView.swift` 1, `Views/Create/CreateView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/SongListPage.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 1, `Views/Search/SearchView+Library.swift` 1, `Views/Search/SearchView+Rows.swift` 1, `Views/Shared/NativeDotsMenu.swift` 2, `Views/Shared/SongMenu.swift` 1, `Views/Shared/VideoHoldMenu.swift` 1, `Views/Social/SocialChats.swift` 1, `Views/Social/SocialProfileCode.swift` 2, `Views/Social/SongShareSheet.swift` 3, `Views/Stats/RadioView.swift` 1

Uses: BackroomLink, FittedSheet, MediaItem, SearchProviderID, ShareText, SongShareSheet, TopController

- `static func present(_ items: [any Sendable])` (Views/Shared/ShareKit.swift:11)
- `static func present(image: UIImage, link: URL)` (Views/Shared/ShareKit.swift:27)
- `static func song(_ item: MediaItem)` (Views/Shared/ShareKit.swift:39)
- `static func songLink(_ item: MediaItem) -> URL?` (Views/Shared/ShareKit.swift:47)
- `static func catalogID(_ item: MediaItem) -> String?` (Views/Shared/ShareKit.swift:51)
- `static func items(for item: MediaItem) -> [any Sendable]` (Views/Shared/ShareKit.swift:59)

### SheetBottomStack (struct)

Declared: `Views/Shared/SheetHeights.swift:70`

Used by 8 files: `Views/Create/CreateView.swift` 2, `Views/Lyrics/LyricsPopovers.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/QueueTab/DuplicatesView.swift` 1, `Views/Settings/ExportifyImportView.swift` 1, `Views/Settings/ModuleReviewSheet.swift` 1, `Views/Settings/UnlockSheet.swift` 1, `Views/Social/SocialInbox.swift` 1

Uses: Design, Design.Space, FittedSheet, FittedSheetHost, Haptics, HostedSheet, SheetFit, SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Heights, SheetFit.Screen, TopController, TrailingSwipeMarker.View

- `var onFooterHeight: (CGFloat) -> Void` (Views/Shared/SheetHeights.swift:71)
- `let content: Content` (Views/Shared/SheetHeights.swift:72)
- `let footer: Footer` (Views/Shared/SheetHeights.swift:73)
- `var body: some View` (Views/Shared/SheetHeights.swift:76)

### SidesOnlyClip (struct)

Declared: `Views/Shared/SwipePager.swift:314`

Used by: no other file.

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `func path(in rect: CGRect) -> Path` (Views/Shared/SwipePager.swift:315)

### SlidingPageTitle (struct)

Declared: `Views/Shared/SwipePager.swift:426`

Used by 2 files: `Views/Library/LibraryView.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingTopBarButtons, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var swipe: PageTitleSwipe` (Views/Shared/SwipePager.swift:427)
- `let title: String` (Views/Shared/SwipePager.swift:428)
- `var tip: (any Tip)?` (Views/Shared/SwipePager.swift:429)
- `var fadesChanges` (Views/Shared/SwipePager.swift:430)
- `var holdsWidthOf: [String]` (Views/Shared/SwipePager.swift:431)
- `var body: some View` (Views/Shared/SwipePager.swift:435)

### SlidingTopBarButtons (struct)

Declared: `Views/Shared/SwipePager.swift:479`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, StatsPageDots, SwipePager, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var swipe: PageTitleSwipe` (Views/Shared/SwipePager.swift:480)
- `let page: Int` (Views/Shared/SwipePager.swift:481)
- `let slots: Int` (Views/Shared/SwipePager.swift:482)
- `let buttons: (Int) -> Buttons` (Views/Shared/SwipePager.swift:483)
- `var body: some View` (Views/Shared/SwipePager.swift:485)

### SolidGlassButtonStyle (struct)

Declared: `Views/Shared/UniversalButton.swift:7`

Used by 1 files: `Views/Create/CreateView.swift` 2

Uses: ArtistPlayButton, BottomStack, BottomStack.Insets, BottomStack.ScrollRoom, Design, Design.List, Design.Space, DestructiveButton, GlassPillButtonStyle, ListBoxFrame, ListBoxProbe, ModSettings, Palette, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `var fill: Color` (Views/Shared/UniversalButton.swift:8)
- `var text: Color` (Views/Shared/UniversalButton.swift:9)
- `var shape: S` (Views/Shared/UniversalButton.swift:10)
- `var useFullWidth` (Views/Shared/UniversalButton.swift:11)
- `var padding: CGFloat` (Views/Shared/UniversalButton.swift:12)
- `var horizontalPadding: CGFloat?` (Views/Shared/UniversalButton.swift:13)
- `func makeBody(configuration: Configuration) -> some View` (Views/Shared/UniversalButton.swift:16)

### SongMenu (enum)

Declared: `Views/Shared/SongMenu.swift:3`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: AddToPlaylist, MediaItem, ShareKit, TrailingSwipeMarker.View

- `static func run(_ source: Source, _ action: (MediaItem) -> Void)` (Views/Shared/SongMenu.swift:10)

### SongMenu.Source (enum)

Declared: `Views/Shared/SongMenu.swift:4`

Used by: not traced (another type has the same name).

Uses: AddToPlaylist, MediaItem, ShareKit, TrailingSwipeMarker.View

Cases: item, lookup

### SongPages (struct)

Declared: `Views/Shared/SongPages.swift:3`

Used by 2 files: `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Library/LibraryHome.swift` 1

Uses: Design, TrailingSwipeMarker.View

- `let items: [Item]` (Views/Shared/SongPages.swift:4)
- `var perPage` (Views/Shared/SongPages.swift:5)
- `let row: (Item) -> Row` (Views/Shared/SongPages.swift:6)
- `static func pages(_ items: [Item], perPage: Int) -> [[Item]]` (Views/Shared/SongPages.swift:8)
- `var body: some View` (Views/Shared/SongPages.swift:12)

### SongSwipeAdd (struct)

Declared: `Views/Shared/ToolbarChrome.swift:54`

Used by 3 files: `Views/Album/AlbumDetailView+Row.swift` 1, `Views/History/HistorySongSection.swift` 1, `Views/Settings/ArchiveView.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `let title: String` (Views/Shared/ToolbarChrome.swift:55)
- `let icon: String` (Views/Shared/ToolbarChrome.swift:56)
- `let tint: Color` (Views/Shared/ToolbarChrome.swift:57)
- `let perform: () -> Void` (Views/Shared/ToolbarChrome.swift:58)
- `static func playNext(_ perform: () -> Void) -> SongSwipeAdd` (Views/Shared/ToolbarChrome.swift:60)

### StatNumber (struct)

Declared: `Views/Shared/StatsLook.swift:3`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 3

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumberRow, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `let value: String` (Views/Shared/StatsLook.swift:4)
- `let label: String` (Views/Shared/StatsLook.swift:5)
- `var big` (Views/Shared/StatsLook.swift:6)
- `var body: some View` (Views/Shared/StatsLook.swift:8)

### StatNumberRow (struct)

Declared: `Views/Shared/StatsLook.swift:24`

Used by 2 files: `Views/History/SessionDetailView.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `let numbers: [(value: String, label: String)]` (Views/Shared/StatsLook.swift:25)
- `var big` (Views/Shared/StatsLook.swift:26)
- `var body: some View` (Views/Shared/StatsLook.swift:28)

### StatsLook (enum)

Declared: `Views/Shared/StatsLook.swift:123`

Used by 3 files: `Views/QueueTab/QueueFileRows.swift` 2, `Views/QueueTab/QueueTabView.swift` 7, `Views/Stats/StatsGraph.swift` 2

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `static let gutter: CGFloat` (Views/Shared/StatsLook.swift:124)
- `static let rowPadding: CGFloat` (Views/Shared/StatsLook.swift:125)
- `static let sectionSpacing: CGFloat` (Views/Shared/StatsLook.swift:126)

### StatsRow (struct)

Declared: `Views/Shared/StatsLook.swift:63`; extended: `Views/Shared/StatsLook.swift:100`

Used by 2 files: `Views/QueueTab/QueueFileRows.swift` 4, `Views/QueueTab/QueueTabView.swift` 12

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `var icon: String?` (Views/Shared/StatsLook.swift:64)
- `let title: String` (Views/Shared/StatsLook.swift:65)
- `var detail: String?` (Views/Shared/StatsLook.swift:66)
- `let trailing: Trailing` (Views/Shared/StatsLook.swift:67)
- `var body: some View` (Views/Shared/StatsLook.swift:69)
- `init(icon: String? = nil, title: String, detail: String? = nil)` (Views/Shared/StatsLook.swift:101)

### StatsSectionTitle (struct)

Declared: `Views/Shared/StatsLook.swift:48`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 3

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `let title: String` (Views/Shared/StatsLook.swift:49)
- `init(_ title: String)` (Views/Shared/StatsLook.swift:51)
- `var body: some View` (Views/Shared/StatsLook.swift:55)

### StatsShareBar (struct)

Declared: `Views/Shared/StatsLook.swift:106`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/QueueTab/QueueTabView.swift` 1

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsSectionTitle, TapMenuButton, TileGrid, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `let share: Double` (Views/Shared/StatsLook.swift:107)
- `var body: some View` (Views/Shared/StatsLook.swift:109)

### SwipeDeckCard (struct)

Declared: `Views/Shared/SwipeDeckCard.swift:9`

Used by: no other file.

Uses: CardSwipe, Design, Design.Space, PageSwipeDrag, PageSwipeHaptic, PageSwipeLanding, TrailingSwipeMarker.View

- `let onDecide: (Bool) -> Void` (Views/Shared/SwipeDeckCard.swift:10)
- `func body(content: Content) -> some View` (Views/Shared/SwipeDeckCard.swift:17)

### SwipePager (struct)

Declared: `Views/Shared/SwipePager.swift:18`

Used by 7 files: `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Library/LibraryView.swift` 1, `Views/Lyrics/LyricsPopovers.swift` 1, `Views/NowPlaying/TrackInfoPopoverView.swift` 1, `Views/Social/SocialRecapReveal.swift` 1, `Views/Social/SocialView.swift` 1

Uses: Design, Design.Shared, FrameDriver, PageCard, PageSlideDriver, PageSwipeDrag, PageSwipeHaptic, PageSwipeShift, PageSwipeStart, PageSwipeState, PageTitleSwipe, PageTitleSwipe.Slide, PageTitleText, PagerGate, PagerPages, PagerProgress, SidesOnlyClip, SlidingPageTitle, SlidingTopBarButtons, StatsPageDots, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let count: Int` (Views/Shared/SwipePager.swift:19)
- `var page: Int` (Views/Shared/SwipePager.swift:20)
- `var axis: Axis` (Views/Shared/SwipePager.swift:21)
- `var enabled` (Views/Shared/SwipePager.swift:22)
- `var dots` (Views/Shared/SwipePager.swift:23)
- `var cards` (Views/Shared/SwipePager.swift:24)
- `var background: ((Int) -> AnyView)?` (Views/Shared/SwipePager.swift:25)
- `var onProgress: (PagerProgress) -> Void` (Views/Shared/SwipePager.swift:26)
- `var onSlide: (PageTitleSwipe.Slide) -> Void` (Views/Shared/SwipePager.swift:27)
- `let content: (Int) -> Page` (Views/Shared/SwipePager.swift:28)
- `var body: some View` (Views/Shared/SwipePager.swift:100)

### TabBarControllerProbe (struct)

Declared: `Views/Shared/TabBarStripBlocker.swift:4`

Used by 2 files: `Views/Album/AlbumEditPanel.swift` 1, `Views/MCUIHost/MCUIMount.swift` 1

Uses: MiniBarFrame, TabBarStripBlocker, TabBarStripBlockerView, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let found: (UITabBarController) -> Void` (Views/Shared/TabBarStripBlocker.swift:5)
- `func makeUIView(context: Context) -> ProbeView` (Views/Shared/TabBarStripBlocker.swift:7)
- `func updateUIView(_ uiView: ProbeView, context: Context)` (Views/Shared/TabBarStripBlocker.swift:13)

### TabBarControllerProbe.ProbeView (class)

Declared: `Views/Shared/TabBarStripBlocker.swift:15`

Used by: not traced (another type has the same name).

Uses: MiniBarFrame, TabBarStripBlocker, TabBarStripBlockerView, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var found: ((UITabBarController) -> Void)?` (Views/Shared/TabBarStripBlocker.swift:16)
- `override func didMoveToWindow()` (Views/Shared/TabBarStripBlocker.swift:20)
- `override func layoutSubviews()` (Views/Shared/TabBarStripBlocker.swift:25)

### TabBarStripBlocker (struct)

Declared: `Views/Shared/TabBarStripBlocker.swift:58`

Used by 1 files: `App/ContentView.swift` 1

Uses: MiniBarFrame, TabBarControllerProbe, TabBarStripBlockerView, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Shared/TabBarStripBlocker.swift:59)

### TabBarStripBlockerView (class)

Declared: `Views/Shared/TabBarStripBlocker.swift:48`

Used by: no other file.

Uses: MiniBarFrame, TabBarControllerProbe, TabBarStripBlocker, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `weak var tabBar: UITabBar?` (Views/Shared/TabBarStripBlocker.swift:49)
- `override func point(inside point: CGPoint, with event: UIEvent?) -> Bool` (Views/Shared/TabBarStripBlocker.swift:51)

### TileGrid (enum)

Declared: `Views/Shared/StatsLook.swift:129`

Used by 11 files: `Debug/CornersView.swift` 4, `Views/Library/LibraryHome.swift` 11, `Views/Social/CommentNoticeRows.swift` 2, `Views/Social/InboxNoticeRows.swift` 2, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialInbox.swift` 5, `Views/Social/SocialProfile.swift` 7, `Views/Social/SocialRecapReveal.swift` 6, `Views/Social/SocialView.swift` 3, `Views/Stats/RadioView.swift` 3, `Views/Trackers/HomeExploreView.swift` 1

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGridView, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `static let inset: CGFloat` (Views/Shared/StatsLook.swift:130)
- `static let columnGap: CGFloat` (Views/Shared/StatsLook.swift:131)
- `static let rowGap: CGFloat` (Views/Shared/StatsLook.swift:132)
- `static func side(columns: Int = 3) -> CGFloat` (Views/Shared/StatsLook.swift:134)
- `static func columns(_ count: Int = 3) -> [GridItem]` (Views/Shared/StatsLook.swift:138)

### TileGridView (struct)

Declared: `Views/Shared/StatsLook.swift:144`

Used by 3 files: `Views/Library/LibraryHome.swift` 4, `Views/Stats/RadioView.swift` 3, `Views/Trackers/HomeExploreView.swift` 1

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileLabel, TrailingFade, TrailingSwipeMarker.View

- `var columns` (Views/Shared/StatsLook.swift:145)
- `var labels` (Views/Shared/StatsLook.swift:146)
- `let content: () -> Content` (Views/Shared/StatsLook.swift:147)
- `var body: some View` (Views/Shared/StatsLook.swift:149)

### TileLabel (struct)

Declared: `Views/Shared/StatsLook.swift:202`

Used by 8 files: `Views/Album/AlbumDetailView+Footer.swift` 2, `Views/Library/LibraryListsView.swift` 2, `Views/NowPlaying/QueueListView.swift` 2, `Views/Shared/ArrowPopover.swift` 1, `Views/Social/SocialProfile.swift` 12, `Views/Social/SocialRecapReveal.swift` 3, `Views/Social/SocialSchoolSearch.swift` 2, `Views/Social/SongShareSheet.swift` 2

Uses: ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Shared, Design.Space, EqualizerBars, GridTile, NotCountedMark, Palette, PlayCount, StatNumber, StatNumberRow, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, TapMenuButton, TileGrid, TileGridView, TrailingFade, TrailingSwipeMarker.View

- `let text: String` (Views/Shared/StatsLook.swift:203)
- `let font: Font` (Views/Shared/StatsLook.swift:204)
- `let color: Color` (Views/Shared/StatsLook.swift:205)
- `var alignment: Alignment` (Views/Shared/StatsLook.swift:206)
- `var tapMenu: (() -> [UIMenuElement])?` (Views/Shared/StatsLook.swift:207)
- `var body: some View` (Views/Shared/StatsLook.swift:213)

### Toast (class)

Declared: `Views/Shared/Toast.swift:5`

Used by 16 files: `Backend/History/SessionPlaceFinder.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 4, `Backend/Playback/PlaybackCoordinator.swift` 2, `Backend/Playback/StartPlayback.swift` 1, `Views/Album/AlbumDetailView+Wheel.swift` 1, `Views/Create/CreateView.swift` 9, `Views/Create/NewPasswordSheet.swift` 2, `Views/History/HistoryMapView.swift` 3, `Views/History/HistoryPieces.swift` 6, `Views/NowPlaying/SongComments.swift` 4, `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/Settings/ExportifyImportView.swift` 4, `Views/Settings/ImportLibraryView.swift` 6, `Views/Social/SocialChats.swift` 1, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialReportStore.swift` 1

Uses: AppRouter, Design, Design.Shared, Design.Space, Notice, ToastLayer, ToastPlacement, ToastTop, ToastTopBarHiding, ToastTopBarHiding.MarkView, ToastWindow, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `static let shared` (Views/Shared/Toast.swift:6)
- `nonisolated static let warning` (Views/Shared/Toast.swift:7)
- `static let shownFor: TimeInterval` (Views/Shared/Toast.swift:8)
- `static let withActionShownFor: TimeInterval` (Views/Shared/Toast.swift:9)
- `static let motion` (Views/Shared/Toast.swift:10)
- `private(set) var item: Item?` (Views/Shared/Toast.swift:26)
- `private(set) var top: CGFloat` (Views/Shared/Toast.swift:27)
- `private(set) var statusBarHidden` (Views/Shared/Toast.swift:28)
- `static func show(_ notice: Notice, icon: String = warning, action: Action? = nil)` (Views/Shared/Toast.swift:31)
- `func show(_ notice: Notice, icon: String = Toast.warning, action: Action? = nil)` (Views/Shared/Toast.swift:35)
- `func dismiss(_ id: UUID)` (Views/Shared/Toast.swift:52)
- `func place(_ frame: CGRect)` (Views/Shared/Toast.swift:63)
- `func follow()` (Views/Shared/Toast.swift:67)

### Toast.Action (struct)

Declared: `Views/Shared/Toast.swift:12`

Used by 4 files: `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Views/Create/CreateView.swift` 1, `Views/History/HistoryPieces.swift` 2

Uses: AppRouter, Design, Design.Shared, Design.Space, Notice, ToastLayer, ToastPlacement, ToastTop, ToastTopBarHiding, ToastTopBarHiding.MarkView, ToastWindow, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `let title: String` (Views/Shared/Toast.swift:13)
- `let run: () -> Void` (Views/Shared/Toast.swift:14)

### Toast.Item (struct)

Declared: `Views/Shared/Toast.swift:17`

Used by: not traced (another type has the same name).

Uses: AppRouter, Design, Design.Shared, Design.Space, Notice, Toast.Action, ToastLayer, ToastPlacement, ToastTop, ToastTopBarHiding, ToastTopBarHiding.MarkView, ToastWindow, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `let id` (Views/Shared/Toast.swift:18)
- `let text: String` (Views/Shared/Toast.swift:19)
- `let icon: String` (Views/Shared/Toast.swift:20)
- `let action: Action?` (Views/Shared/Toast.swift:21)
- `let shown: Date` (Views/Shared/Toast.swift:22)
- `let ends: Date` (Views/Shared/Toast.swift:23)

### ToastLayer (struct)

Declared: `Views/Shared/Toast.swift:103`

Used by: no other file.

Uses: AppRouter, Design, Design.Shared, Design.Space, Notice, Toast, Toast.Action, ToastPlacement, ToastTop, ToastTopBarHiding, ToastTopBarHiding.MarkView, ToastWindow, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/Shared/Toast.swift:106)

### ToastPlacement (enum)

Declared: `Views/Shared/Toast.swift:160`

Used by: no other file.

Uses: AppRouter, Design, Design.Shared, Design.Space, Notice, Toast, Toast.Action, ToastLayer, ToastTop, ToastTopBarHiding, ToastTopBarHiding.MarkView, ToastWindow, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `static func mark(_ view: UIView)` (Views/Shared/Toast.swift:164)
- `static func mark(hiding view: ToastTopBarHiding.MarkView)` (Views/Shared/Toast.swift:168)
- `static func barBottom() -> CGFloat` (Views/Shared/Toast.swift:172)

### ToastTopBarHiding (struct)

Declared: `Views/Shared/Toast.swift:223`

Used by: no other file.

Uses: AppRouter, Design, Design.Shared, Design.Space, Notice, Toast, Toast.Action, ToastLayer, ToastPlacement, ToastTop, ToastWindow, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `let hidden: Bool` (Views/Shared/Toast.swift:224)
- `func makeUIView(context: Context) -> MarkView` (Views/Shared/Toast.swift:226)
- `func updateUIView(_ view: MarkView, context: Context)` (Views/Shared/Toast.swift:232)

### ToastTopBarHiding.MarkView (class)

Declared: `Views/Shared/Toast.swift:238`

Used by: no other file.

Uses: AppRouter, Design, Design.Shared, Design.Space, Notice, Toast, Toast.Action, ToastLayer, ToastPlacement, ToastTop, ToastWindow, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `var barHidden` (Views/Shared/Toast.swift:239)
- `override func didMoveToWindow()` (Views/Shared/Toast.swift:241)
- `static func follow()` (Views/Shared/Toast.swift:247)

### ToastWindow (class)

Declared: `Views/Shared/Toast.swift:89`

Used by: no other file.

Uses: AppRouter, Design, Design.Shared, Design.Space, Notice, Toast, Toast.Action, ToastLayer, ToastPlacement, ToastTop, ToastTopBarHiding, ToastTopBarHiding.MarkView, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `var touchArea: CGRect` (Views/Shared/Toast.swift:90)
- `override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView?` (Views/Shared/Toast.swift:92)

### TopBarButton (struct)

Declared: `Views/Shared/ToolbarChrome.swift:107`

Used by 16 files: `Views/Album/AlbumDetailView+AlbumMenu.swift` 1, `Views/Album/AlbumDetailView+DockFlight.swift` 6, `Views/Album/AlbumEditPanel.swift` 2, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/PlaylistsView.swift` 1, `Views/Lyrics/AttachLyricsSheet.swift` 1, `Views/Lyrics/LyricsPane.swift` 2, `Views/Search/SearchView+Recents.swift` 2, `Views/Settings/ModulesView.swift` 1, `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialProfileCode.swift` 1, `Views/Stats/RadioView.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `let systemName: String` (Views/Shared/ToolbarChrome.swift:108)
- `let label: String` (Views/Shared/ToolbarChrome.swift:109)
- `var look: TopBarLook` (Views/Shared/ToolbarChrome.swift:110)
- `var tint: Color` (Views/Shared/ToolbarChrome.swift:111)
- `let action: () -> Void` (Views/Shared/ToolbarChrome.swift:112)
- `var body: some View` (Views/Shared/ToolbarChrome.swift:114)

### TopBarCheckmark (struct)

Declared: `Views/Shared/ToolbarChrome.swift:149`

Used by 3 files: `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `let label: String` (Views/Shared/ToolbarChrome.swift:150)
- `let action: () -> Void` (Views/Shared/ToolbarChrome.swift:151)
- `var body: some View` (Views/Shared/ToolbarChrome.swift:153)

### TopBarLook (enum)

Declared: `Views/Shared/ToolbarChrome.swift:94`

Used by: no other file.

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

Cases: system, plain, clearGlass, blueGlass, sliding

### TopBarMenu (struct)

Declared: `Views/Shared/ToolbarChrome.swift:138`

Used by 10 files: `Views/Album/AlbumDetailView+AlbumMenu.swift` 1, `Views/Artist/OnlineArtistView.swift` 1, `Views/Create/CreateView.swift` 1, `Views/History/HistoryMapView.swift` 1, `Views/History/LibraryChangesView.swift` 2, `Views/History/PlaylistHistoryView.swift` 2, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Social/SocialProfile.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarSize, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `let systemName: String` (Views/Shared/ToolbarChrome.swift:139)
- `let label: String` (Views/Shared/ToolbarChrome.swift:140)
- `let content: () -> Content` (Views/Shared/ToolbarChrome.swift:141)
- `var body: some View` (Views/Shared/ToolbarChrome.swift:143)

### TopBarSize (enum)

Declared: `Views/Shared/ToolbarChrome.swift:85`

Used by 7 files: `Debug/CornersView.swift` 2, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Search/SearchView+Recents.swift` 1, `Views/Shared/SwipePager.swift` 2, `Views/Social/SocialChatPage.swift` 3, `Views/Social/SocialProfile.swift` 2, `Views/Stats/StatsGraph.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker, TrailingSwipeMarker.View

- `static let glass: CGFloat` (Views/Shared/ToolbarChrome.swift:86)
- `static let gap: CGFloat` (Views/Shared/ToolbarChrome.swift:87)
- `static func cluster(_ slots: Int) -> CGFloat` (Views/Shared/ToolbarChrome.swift:89)

### TopController (enum)

Declared: `Views/Shared/ShareKit.swift:75`

Used by 4 files: `Views/Library/PlaylistsView.swift` 1, `Views/NowPlaying/MusicVideoScreen.swift` 1, `Views/Shared/FilePicker.swift` 1, `Views/Shared/SheetHeights.swift` 2

Uses: BackroomLink, FittedSheet, MediaItem, SearchProviderID, ShareKit, ShareText, SongShareSheet

- `static var shown: UIViewController?` (Views/Shared/ShareKit.swift:76)

### TouchlessController (class)

Declared: `Views/Shared/TouchlessView.swift:24`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 3

Uses: TouchlessControllerRepresentable, TouchlessRepresentable, TouchlessView

- `override final func loadView()` (Views/Shared/TouchlessView.swift:25)
- `override final var view: UIView!` (Views/Shared/TouchlessView.swift:30)

### TouchlessControllerRepresentable (protocol)

Declared: `Views/Shared/TouchlessView.swift:6`

Used by 1 files: `Views/Album/AlbumZoomPush.swift` 1

Uses: TouchlessController, TouchlessRepresentable, TouchlessView

### TouchlessRepresentable (protocol)

Declared: `Views/Shared/TouchlessView.swift:4`

Used by 15 files: `Debug/TouchLog.swift` 2, `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumBackdrop.swift` 1, `Views/Album/AlbumLight.swift` 2, `Views/Album/AlbumZoomPush.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/MCUIHost/MCUIMount.swift` 1, `Views/NowPlaying/NativeBackdrop.swift` 2, `Views/Search/PullDownToOpen.swift` 1, `Views/Shared/SwipePager.swift` 1, `Views/Shared/TabBarStripBlocker.swift` 1, `Views/Shared/Toast.swift` 2, `Views/Shared/ToolbarChrome.swift` 1, `Views/Shared/UniversalButton.swift` 1

Uses: TouchlessController, TouchlessControllerRepresentable, TouchlessView

### TouchlessView (class)

Declared: `Views/Shared/TouchlessView.swift:8`

Used by 15 files: `Debug/TouchLog.swift` 2, `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumBackdrop.swift` 3, `Views/Album/AlbumLight.swift` 2, `Views/Album/AlbumZoomPush.swift` 4, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/MCUIHost/BackroomAccessories.swift` 3, `Views/MCUIHost/MCUIMount.swift` 1, `Views/NowPlaying/NativeBackdrop.swift` 2, `Views/Search/PullDownToOpen.swift` 1, `Views/Shared/SwipePager.swift` 1, `Views/Shared/TabBarStripBlocker.swift` 1, `Views/Shared/Toast.swift` 2, `Views/Shared/ToolbarChrome.swift` 1, `Views/Shared/UniversalButton.swift` 1

Uses: TouchlessController, TouchlessControllerRepresentable, TouchlessRepresentable

- `override init(frame: CGRect)` (Views/Shared/TouchlessView.swift:9)
- `required init?(coder: NSCoder)` (Views/Shared/TouchlessView.swift:14)
- `override final var isUserInteractionEnabled: Bool` (Views/Shared/TouchlessView.swift:16)
- `override final func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView?` (Views/Shared/TouchlessView.swift:21)

### TrailingFade (struct)

Declared: `Views/Shared/TrailingFade.swift:3`

Used by 2 files: `Views/NowPlaying/MarqueeText.swift` 1, `Views/Shared/StatsLook.swift` 1

Uses: TrailingSwipeMarker.View

- `let width: CGFloat` (Views/Shared/TrailingFade.swift:4)
- `var body: some View` (Views/Shared/TrailingFade.swift:6)

### TrailingSwipeMarker (struct)

Declared: `Views/Shared/ToolbarChrome.swift:66`

Used by 1 files: `Views/Stats/HorizontalPageSwipe.swift` 1

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView

- `func makeUIView(context: Context) -> View` (Views/Shared/ToolbarChrome.swift:73)
- `func updateUIView(_ view: View, context: Context)` (Views/Shared/ToolbarChrome.swift:75)

### TrailingSwipeMarker.View (class)

Declared: `Views/Shared/ToolbarChrome.swift:67`

Used by 193 files: `App/BackroomApp.swift` 2, `App/ContentView.swift` 8, `Debug/CornersView.swift` 10, `Debug/EdgeGlassPick.swift` 6, `Debug/FreezeLog.swift` 2, `Debug/MenuLabView.swift` 2, `Debug/NoteRingSections.swift` 2, `Debug/ScreenPictureSections.swift` 2, `Views/Album/AlbumActionMenu.swift` 27, `Views/Album/AlbumActionRow.swift` 22, `Views/Album/AlbumArtistsPopover.swift` 2, `Views/Album/AlbumBackdrop.swift` 5, `Views/Album/AlbumDetailPieces.swift` 11, `Views/Album/AlbumDetailView+AlbumMenu.swift` 1, `Views/Album/AlbumDetailView+Artists.swift` 2, `Views/Album/AlbumDetailView+DockFlight.swift` 6, `Views/Album/AlbumDetailView+Duplicates.swift` 1, `Views/Album/AlbumDetailView+Footer.swift` 2, `Views/Album/AlbumDetailView+Header.swift` 7, `Views/Album/AlbumDetailView+LightPage.swift` 2, `Views/Album/AlbumDetailView+Popular.swift` 2, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumDetailView+RowMenu.swift` 5, `Views/Album/AlbumDetailView+Sections.swift` 2, `Views/Album/AlbumDetailView+SongList.swift` 3, `Views/Album/AlbumDetailView+Subtitle.swift` 3, `Views/Album/AlbumDetailView+Wheel.swift` 2, `Views/Album/AlbumDetailView.swift` 4, `Views/Album/AlbumDrawClock.swift` 3, `Views/Album/AlbumEditPanel.swift` 10, `Views/Album/AlbumEditPieces.swift` 3, `Views/Album/AlbumMergerView.swift` 9, `Views/Album/AlbumPageLink.swift` 6, `Views/Album/AlbumRowDownloads.swift` 27, `Views/Album/AlbumSongRow.swift` 7, `Views/Album/AlbumZoomPush.swift` 15, `Views/Album/HeaderArtToy.swift` 1, `Views/Album/LocalAlbumView.swift` 12, `Views/Album/OnlineAlbumView.swift` 8, `Views/Album/SongVideoSwitch.swift` 3, `Views/Album/TagEditorPopoverView.swift` 2, `Views/Artist/AppleSeeAllViews.swift` 8, `Views/Artist/ArtistMotionHeader.swift` 2, `Views/Artist/ArtistPhotoView.swift` 2, `Views/Artist/ArtistSectionHeader.swift` 5, `Views/Artist/ArtistShelves.swift` 4, `Views/Artist/OnlineArtistView+About.swift` 2, `Views/Artist/OnlineArtistView+Albums.swift` 12, `Views/Artist/OnlineArtistView+Header.swift` 9, `Views/Artist/OnlineArtistView+Similar.swift` 2, `Views/Artist/OnlineArtistView+TopSongs.swift` 3, `Views/Artist/OnlineArtistView+Videos.swift` 3, `Views/Artist/OnlineArtistView.swift` 2, `Views/Create/CreateView.swift` 24, `Views/Create/NewPasswordSheet.swift` 2, `Views/Create/ReportSheet.swift` 2, `Views/History/HistoryMapPieces.swift` 16, `Views/History/HistoryMapView.swift` 2, `Views/History/HistoryPieces.swift` 7, `Views/History/HistorySessionPlays.swift` 5, `Views/History/HistorySongSection.swift` 3, `Views/History/LibraryChangesView.swift` 10, `Views/History/PlaylistHistoryView.swift` 11, `Views/History/SessionDetailView.swift` 9, `Views/History/SessionsHeader.swift` 5, `Views/Library/FavoritesView.swift` 3, `Views/Library/LibraryAlbumOrdering.swift` 12, `Views/Library/LibraryHome.swift` 37, `Views/Library/LibraryJump.swift` 1, `Views/Library/LibraryListsView.swift` 12, `Views/Library/LibraryPins.swift` 8, `Views/Library/LibraryView.swift` 14, `Views/Library/LocalArtistCatalogView.swift` 11, `Views/Library/OnlinePlaylistView.swift` 2, `Views/Library/PinHistoryView.swift` 5, `Views/Library/PlaylistsView.swift` 15, `Views/Library/SongListPage.swift` 2, `Views/Lyrics/AttachLyricsSheet.swift` 2, `Views/Lyrics/LyricsPane.swift` 10, `Views/Lyrics/LyricsPopovers.swift` 9, `Views/MCUIHost/BackroomAccessories.swift` 9, `Views/MCUIHost/BackroomController.swift` 2, `Views/MCUIHost/MCUIMount.swift` 1, `Views/NowPlaying/AnimatedArtworkBackground.swift` 2, `Views/NowPlaying/ChoreographedBackdrop.swift` 2, `Views/NowPlaying/CleanSongSheet.swift` 8, `Views/NowPlaying/ListFadeMask.swift` 2, `Views/NowPlaying/MarqueeText.swift` 2, `Views/NowPlaying/NativeBackdrop.swift` 2, `Views/NowPlaying/NativeNowPlaying.swift` 6, `Views/NowPlaying/NowPlayingHost.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 10, `Views/NowPlaying/NowPlayingView+Art.swift` 3, `Views/NowPlaying/NowPlayingView+ArtFlight.swift` 1, `Views/NowPlaying/NowPlayingView+BottomRow.swift` 5, `Views/NowPlaying/NowPlayingView+DragBar.swift` 1, `Views/NowPlaying/NowPlayingView+Layout.swift` 3, `Views/NowPlaying/NowPlayingView+SongSwap.swift` 1, `Views/NowPlaying/NowPlayingView+Title.swift` 4, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/NowPlaying/NowPlayingView+Transport.swift` 1, `Views/NowPlaying/NowPlayingView+Volume.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 2, `Views/NowPlaying/PlaybackMenuContent.swift` 4, `Views/NowPlaying/PopupBar.swift` 4, `Views/NowPlaying/PressStyles.swift` 6, `Views/NowPlaying/QueueListView.swift` 10, `Views/NowPlaying/SongCommentsViews.swift` 29, `Views/NowPlaying/TrackDestination.swift` 3, `Views/NowPlaying/TrackInfoPopoverView.swift` 4, `Views/NowPlaying/TransitionVisibility.swift` 5, `Views/NowPlaying/UpNextList.swift` 9, `Views/Onboarding/OnboardingView.swift` 23, `Views/Onboarding/Tips.swift` 11, `Views/Onboarding/Tour.swift` 7, `Views/QueueTab/DuplicatesView.swift` 19, `Views/QueueTab/QueueFileRows.swift` 5, `Views/QueueTab/QueueTabView.swift` 13, `Views/Search/PullDownToOpen.swift` 2, `Views/Search/SearchView+FeatureRow.swift` 4, `Views/Search/SearchView+Genres.swift` 2, `Views/Search/SearchView+Glass.swift` 2, `Views/Search/SearchView+Library.swift` 3, `Views/Search/SearchView+Lyrics.swift` 1, `Views/Search/SearchView+Recents.swift` 1, `Views/Search/SearchView+ResultsList.swift` 5, `Views/Search/SearchView+Rows.swift` 7, `Views/Search/SearchView.swift` 3, `Views/Settings/ArchiveView.swift` 5, `Views/Settings/ArtworkManagerView.swift` 5, `Views/Settings/BackendSettingsView.swift` 16, `Views/Settings/DirectoryListingView.swift` 2, `Views/Settings/ExportifyImportView.swift` 2, `Views/Settings/ImportLibraryView.swift` 10, `Views/Settings/LegalView.swift` 4, `Views/Settings/ModuleReviewSheet.swift` 2, `Views/Settings/ModuleServersAsk.swift` 3, `Views/Settings/ModulesView.swift` 11, `Views/Settings/RoadmapView.swift` 3, `Views/Settings/SettingRow.swift` 13, `Views/Settings/TrimManagerView.swift` 7, `Views/Settings/UnlockSheet.swift` 10, `Views/Shared/AnimatedCover.swift` 5, `Views/Shared/ArrowPopover.swift` 8, `Views/Shared/ArtworkView.swift` 20, `Views/Shared/AvatarImage.swift` 6, `Views/Shared/BackroomWatermark.swift` 2, `Views/Shared/BarAccessory.swift` 6, `Views/Shared/DissolveLook.swift` 3, `Views/Shared/ExplicitBadge.swift` 2, `Views/Shared/FadingTitleBar.swift` 6, `Views/Shared/HandIcons.swift` 3, `Views/Shared/IconBox.swift` 4, `Views/Shared/LoadingRingView.swift` 17, `Views/Shared/MessageBar.swift` 3, `Views/Shared/PagerArrow.swift` 2, `Views/Shared/ScreenMark.swift` 3, `Views/Shared/SheetHeights.swift` 14, `Views/Shared/SongMenu.swift` 4, `Views/Shared/SongPages.swift` 3, `Views/Shared/StatsLook.swift` 24, `Views/Shared/SwipeDeckCard.swift` 4, `Views/Shared/SwipePager.swift` 18, `Views/Shared/TabBarStripBlocker.swift` 1, `Views/Shared/Theme.swift` 3, `Views/Shared/Toast.swift` 8, `Views/Shared/TrailingFade.swift` 2, `Views/Shared/UniversalButton.swift` 21, `Views/Shared/VideoHoldMenu.swift` 2, `Views/Social/CommentNoticeRows.swift` 4, `Views/Social/InboxNoticeRows.swift` 6, `Views/Social/PastRecapSync.swift` 2, `Views/Social/SocialChatPage.swift` 11, `Views/Social/SocialInbox.swift` 11, `Views/Social/SocialPictureOpen.swift` 6, `Views/Social/SocialProfile.swift` 57, `Views/Social/SocialProfileCode.swift` 19, `Views/Social/SocialRecapReveal.swift` 12, `Views/Social/SocialReportStore.swift` 2, `Views/Social/SocialSample.swift` 6, `Views/Social/SocialSchoolSearch.swift` 4, `Views/Social/SocialSettings.swift` 4, `Views/Social/SocialView.swift` 20, `Views/Social/SocialZoom.swift` 5, `Views/Social/SongShareSheet.swift` 14, `Views/Stats/HorizontalPageSwipe.swift` 3, `Views/Stats/RadioView.swift` 29, `Views/Stats/StatsGraph.swift` 7, `Views/Stats/StatsPageDots.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 13, `Views/Trackers/HomeExploreView.swift` 6, `Vitrine/VitrineFullscreenPlayer.swift` 5, `Vitrine/VitrineNowPlayingAdapter.swift` 2

Uses: Design, Design.Control, Design.Shared, Design.Space, GlassField, GlassFieldBox, GlassSearchField, GlassSwitcher, HomePage, HomePage.TopButton, ModSettings, Palette, PlainMenuTintModifier, SettingsTopBarButton, SongSwipeAdd, TopBarButton, TopBarCheckmark, TopBarLook, TopBarMenu, TopBarSize, TouchlessRepresentable, TouchlessView

- `static func isInside(_ root: UIView) -> Bool` (Views/Shared/ToolbarChrome.swift:68)

### WholeNoteRingView (struct)

Declared: `Views/Shared/LoadingRingView.swift:33`

Used by 1 files: `Debug/NoteRingSections.swift` 1

Uses: Design, Design.Shared, FileStorage, LoadingRing, LoadingRing.Point, LoadingRing.Pose, LoadingRingView, NoteMorph, NoteMorph.Outline, SongLoading, SongLoading.Match, TrailingSwipeMarker.View, WebSignIn.Stop

- `let side: CGFloat` (Views/Shared/LoadingRingView.swift:34)
- `var body: some View` (Views/Shared/LoadingRingView.swift:40)

## Extensions here of types from elsewhere

### Animation (a system type)

Extended in: `Views/Shared/DissolveLook.swift:29`

- `static var dissolve: Animation` (Views/Shared/DissolveLook.swift:30)

### AnyTransition (a system type)

Extended in: `Views/Shared/DissolveLook.swift:22`

- `static func dissolve(reduceMotion: Bool) -> AnyTransition` (Views/Shared/DissolveLook.swift:23)

### Button (a system type)

Extended in: `Views/Shared/HandIcons.swift:115`, `Views/Shared/ToolbarChrome.swift:170`

- `init(_ titleKey: LocalizedStringKey, icon name: String, role: ButtonRole? = nil, action: () -> Void)` (Views/Shared/HandIcons.swift:116)
- `init<S: StringProtocol>(_ title: S, icon name: String, role: ButtonRole? = nil, action: () -> Void)` (Views/Shared/HandIcons.swift:121)
- `init(_ titleKey: LocalizedStringKey, menuIcon name: String, role: ButtonRole? = nil, action: () -> Void)` (Views/Shared/ToolbarChrome.swift:171)
- `init<S: StringProtocol>(_ title: S, menuIcon name: String, role: ButtonRole? = nil, action: () -> Void)` (Views/Shared/ToolbarChrome.swift:176)

### Color (a system type)

Extended in: `Views/Shared/Theme.swift:47`

- `init(hex: UInt, alpha: Double = 1)` (Views/Shared/Theme.swift:48)

### ContentUnavailableView (a system type)

Extended in: `Views/Shared/HandIcons.swift:137`

- `init(_ titleKey: LocalizedStringKey, icon name: String, description: Text? = nil)` (Views/Shared/HandIcons.swift:138)
- `init<S: StringProtocol>(_ title: S, icon name: String, description: Text? = nil)` (Views/Shared/HandIcons.swift:149)

### CoverPicture (from Backend-Artwork)

Extended in: `Views/Shared/ArtworkView.swift:393`

- `var uiImage: UIImage?` (Views/Shared/ArtworkView.swift:394)
- `init?(drawn image: UIImage?)` (Views/Shared/ArtworkView.swift:396)

### EnvironmentValues (a system type)

Extended in: `Views/Shared/SwipePager.swift:273`

- `var pagerShowsPage` (Views/Shared/SwipePager.swift:274)
- `var pagerDrawsBackground` (Views/Shared/SwipePager.swift:275)
- `var pagerGate: PagerGate?` (Views/Shared/SwipePager.swift:276)

### Image (a system type)

Extended in: `Views/Shared/HandIcons.swift:45`, `Views/Shared/HandIcons.swift:63`

- `init(icon name: String)` (Views/Shared/HandIcons.swift:46)
- `init(icon name: String, drawnAt size: CGFloat)` (Views/Shared/HandIcons.swift:54)
- `init(barIcon name: String)` (Views/Shared/HandIcons.swift:64)
- `init(drawnIcon name: String, pointSize: CGFloat, weight: UIImage.SymbolWeight, color: UIColor)` (Views/Shared/HandIcons.swift:72)
- `init(menuIcon name: String, color: UIColor? = nil)` (Views/Shared/HandIcons.swift:80)

### Label (a system type)

Extended in: `Views/Shared/HandIcons.swift:104`, `Views/Shared/ToolbarChrome.swift:159`

- `init(_ titleKey: LocalizedStringKey, icon name: String)` (Views/Shared/HandIcons.swift:105)
- `init<S: StringProtocol>(_ title: S, icon name: String)` (Views/Shared/HandIcons.swift:110)
- `init(_ titleKey: LocalizedStringKey, menuIcon name: String)` (Views/Shared/ToolbarChrome.swift:160)
- `init<S: StringProtocol>(_ title: S, menuIcon name: String)` (Views/Shared/ToolbarChrome.swift:165)

### Menu (a system type)

Extended in: `Views/Shared/HandIcons.swift:126`

- `init(_ titleKey: LocalizedStringKey, icon name: String, content: () -> Content)` (Views/Shared/HandIcons.swift:127)
- `init<S: StringProtocol>(_ title: S, icon name: String, content: () -> Content)` (Views/Shared/HandIcons.swift:132)

### PrimitiveButtonStyle (a system type)

Extended in: `Views/Shared/UniversalButton.swift:31`, `Views/Shared/UniversalButton.swift:35`, `Views/Shared/UniversalButton.swift:57`

- `static var universalCircle: Self` (Views/Shared/UniversalButton.swift:32)
- `static var universal: Self` (Views/Shared/UniversalButton.swift:36)
- `static var universalCompact: Self` (Views/Shared/UniversalButton.swift:37)
- `static var solidRed: Self` (Views/Shared/UniversalButton.swift:38)
- `static var appleSignIn: Self` (Views/Shared/UniversalButton.swift:39)
- `static var glassPill: Self` (Views/Shared/UniversalButton.swift:58)
- `static var glassPillCompact: Self` (Views/Shared/UniversalButton.swift:59)

### Tab (a system type)

Extended in: `Views/Shared/HandIcons.swift:160`

- `init(_ title: String, icon name: String, value: Value, content: () -> Content)` (Views/Shared/HandIcons.swift:161)

### UIImage (a system type)

Extended in: `Views/Shared/HandIcons.swift:92`

- `static func icon(systemName name: String) -> UIImage?` (Views/Shared/HandIcons.swift:93)
- `static func icon(systemName name: String, withConfiguration configuration: UIImage.Configuration?) -> UIImage?` (Views/Shared/HandIcons.swift:98)

### View (a system type)

Extended in: `Views/Shared/AnimatedCover.swift:13`, `Views/Shared/ArrowPopover.swift:3`, `Views/Shared/ArtworkView.swift:113`, `Views/Shared/ArtworkView.swift:119`, `Views/Shared/BarAccessory.swift:9`, `Views/Shared/DissolveLook.swift:16`, `Views/Shared/FadingTitleBar.swift:3`, `Views/Shared/IconBox.swift:28`, `Views/Shared/LoadingRingView.swift:197`, `Views/Shared/ScreenMark.swift:3`, `Views/Shared/SheetHeights.swift:3`, `Views/Shared/SongMenu.swift:22`, `Views/Shared/SwipeDeckCard.swift:3`, `Views/Shared/SwipePager.swift:267`, `Views/Shared/SwipePager.swift:516`, `Views/Shared/Theme.swift:59`, `Views/Shared/Toast.swift:253`, `Views/Shared/ToolbarChrome.swift:9`, `Views/Shared/ToolbarChrome.swift:78`, `Views/Shared/ToolbarChrome.swift:207`, `Views/Shared/UniversalButton.swift:136`, `Views/Shared/VideoHoldMenu.swift:3`

- `func animatedCover(album: String?, artist: String?, side: CGFloat, fit: PictureFit = .alone, fetch: Bool = false, active: Bool = true, paused: Bool = false, nowPlaying: Bool = false, storeID: String? = nil) -> some View` (Views/Shared/AnimatedCover.swift:21)
- `func arrowPopoverStyle(width: CGFloat? = nil, padding: CGFloat = 16) -> some View` (Views/Shared/ArrowPopover.swift:8)
- `func glassPresentationBackground() -> some View` (Views/Shared/ArrowPopover.swift:17)
- `func glassCard() -> some View` (Views/Shared/ArrowPopover.swift:21)
- `func pictureBoxRow(_ look: PictureCardLook, _ place: BoxRowPlace, trailing: CGFloat = Design.List.side) -> some View` (Views/Shared/ArtworkView.swift:114)
- `func picture(_ side: CGFloat, _ fit: PictureFit = .alone) -> some View` (Views/Shared/ArtworkView.swift:120)
- `func picture(width: CGFloat, height: CGFloat, _ fit: PictureFit = .alone) -> some View` (Views/Shared/ArtworkView.swift:124)
- `func barAccessory<Accessory: View>(room: BarAccessoryRoom = .none, holds: Bool = false, _ accessory: () -> Accessory) -> some View` (Views/Shared/BarAccessory.swift:10)
- `func dissolved(_ hidden: Bool, reduceMotion: Bool) -> some View` (Views/Shared/DissolveLook.swift:17)
- `func fadingTitleBar(_ title: String) -> some View` (Views/Shared/FadingTitleBar.swift:4)
- `func fadingTitleBar<Trailing: View>(_ title: String, trailing: (Bool) -> Trailing) -> some View` (Views/Shared/FadingTitleBar.swift:8)
- `func tapZone(growBy grow: CGFloat) -> some View` (Views/Shared/IconBox.swift:29)
- `func countsAsLoadingRing(_ counts: Bool = true) -> some View` (Views/Shared/LoadingRingView.swift:198)
- `func songLoadingInPlace(_ id: String) -> some View` (Views/Shared/LoadingRingView.swift:202)
- `func songLoading(_ id: String?) -> some View` (Views/Shared/LoadingRingView.swift:206)
- `func songLoading(title: String, artist: String) -> some View` (Views/Shared/LoadingRingView.swift:210)
- `func songLoadingOfTappedSong() -> some View` (Views/Shared/LoadingRingView.swift:214)
- `func screenMark(_ mark: ScreenMark) -> some View` (Views/Shared/ScreenMark.swift:4)
- `func fittedSheetHeights(_ fitted: Bool = true) -> some View` (Views/Shared/SheetHeights.swift:4)
- `func fittedSheetHeights(content: CGFloat?) -> some View` (Views/Shared/SheetHeights.swift:8)
- `func panelSheetHeights() -> some View` (Views/Shared/SheetHeights.swift:12)
- `func songMenu(_ song: MediaItem) -> some View` (Views/Shared/SongMenu.swift:23)
- `func songMenu(finding find: () async -> MediaItem?) -> some View` (Views/Shared/SongMenu.swift:27)
- `func swipeDeckCard(onDecide: (Bool) -> Void) -> some View` (Views/Shared/SwipeDeckCard.swift:4)
- `func pageSwipeShift(_ state: PageSwipeState, side: CGFloat = 0, axis: Axis = .horizontal) -> some View` (Views/Shared/SwipePager.swift:268)
- `func tabBarFollowsShownPage(_ page: Int) -> some View` (Views/Shared/SwipePager.swift:517)
- `func seeThrough(_ color: Color) -> some View` (Views/Shared/Theme.swift:60)
- `func linkStyle() -> some View` (Views/Shared/Theme.swift:64)
- `func toastTopBar() -> some View` (Views/Shared/Toast.swift:254)
- `func toastTopBarHidden(_ hidden: Bool) -> some View` (Views/Shared/Toast.swift:258)
- `func toast(_ message: Binding<Notice?>, icon: String = Toast.warning) -> some View` (Views/Shared/Toast.swift:262)
- `func plainMenuTint() -> some View` (Views/Shared/ToolbarChrome.swift:10)
- `func controlAccent() -> some View` (Views/Shared/ToolbarChrome.swift:14)
- `func deleteSwipeAction(enabled: Bool = true, _ action: () -> Void) -> some View` (Views/Shared/ToolbarChrome.swift:18)
- `func songSwipeActions(add: SongSwipeAdd?, delete: (() -> Void)?) -> some View` (Views/Shared/ToolbarChrome.swift:31)
- `func hidesToolbarBackground() -> some View` (Views/Shared/ToolbarChrome.swift:79)
- `func topBarPictureGlass() -> some View` (Views/Shared/ToolbarChrome.swift:210)
- `func glassCardSurface(tint: Color? = nil, cornerRadius: CGFloat = 14) -> some View` (Views/Shared/ToolbarChrome.swift:217)
- `func universalButtonRow() -> some View` (Views/Shared/UniversalButton.swift:137)
- `func floatingUniversalButton(_ title: String, role: ButtonRole? = nil, action: () -> Void) -> some View` (Views/Shared/UniversalButton.swift:141)
- `func floatingUniversalButton(_ title: String, and second: String, action: () -> Void, secondAction: () -> Void) -> some View` (Views/Shared/UniversalButton.swift:152)
- `func floatingHalfUniversalButton(_ title: String, action: () -> Void) -> some View` (Views/Shared/UniversalButton.swift:164)
- `func floatingSheetButton(_ title: String, action: () -> Void) -> some View` (Views/Shared/UniversalButton.swift:170)
- `func floatingRowBelowContent<Row: View>(_ row: () -> Row) -> some View` (Views/Shared/UniversalButton.swift:177)
- `func videoHoldMenu(id: String?, title: String, artist: String) -> some View` (Views/Shared/VideoHoldMenu.swift:4)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### accent (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:144`
- Palette: `Views/Shared/Theme.swift:4`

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

### addToLibrary (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:430`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:15`

### art (4 types)

- GridTile: `Views/Shared/StatsLook.swift:161`
- PictureCard: `Views/Shared/ArtworkView.swift:71`
- SettingsArtRow: `Views/Settings/SettingRow.swift:56`
- SongCover.Shown: `Core/Artwork/SongCover.swift:11`

### asset (2 types)

- HandIcons: `Views/Shared/HandIcons.swift:5`, `Views/Shared/HandIcons.swift:11`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:80`

### axis (5 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:20`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:75`
- HorizontalPageSwipe.LostSwipeLoggingPan: `Views/Stats/HorizontalPageSwipe.swift:133`
- PageSwipeShift: `Views/Shared/SwipePager.swift:255`
- SwipePager: `Views/Shared/SwipePager.swift:21`

### background (3 types)

- PanacheField: `Views/NowPlaying/PanacheDirect.swift:28`
- SwipePager: `Views/Shared/SwipePager.swift:25`
- Work: `Backend/Work/Work.swift:72`, `Backend/Work/Work.swift:81`

### barHeight (3 types)

- GlassField: `Views/Shared/ToolbarChrome.swift:226`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:23`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:63`

### big (2 types)

- StatNumber: `Views/Shared/StatsLook.swift:6`
- StatNumberRow: `Views/Shared/StatsLook.swift:26`

### caption (6 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:33`
- Design.TextSize: `Core/Shared/Design.swift:54`
- PickListPopover: `Views/Shared/ArrowPopover.swift:45`
- SocialMessage: `Views/Social/SocialChatPage.swift:12`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:74`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:212`

### cards (5 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:35`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:98`
- ApplePageShelf: `Core/Search/ArtistPage.swift:14`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:78`
- SwipePager: `Views/Shared/SwipePager.swift:24`

### changed (3 types)

- LanternShop: `Backend/Support/Lantern+Shop.swift:36`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:113`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:112`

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

### columns (3 types)

- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:80`
- TileGrid: `Views/Shared/StatsLook.swift:138`
- TileGridView: `Views/Shared/StatsLook.swift:145`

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

### corner (4 types)

- EdgeGlassPickRim: `Debug/EdgeGlassPick.swift:40`
- GlassRim: `Views/Shared/ArtworkView.swift:133`
- GlassRimRing: `Views/Shared/ArtworkView.swift:156`
- Picture: `Core/Shared/Picture.swift:20`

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

### detail (14 types)

- ActivityItem: `Core/Support/ActivityItem.swift:34`
- ActivityRow: `Backend/Support/WorkActivity.swift:158`
- ActivityScan: `Backend/Support/WorkActivity.swift:13`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:9`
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

### dismantleUIView (2 types)

- LoopingVideoView: `Views/Shared/AnimatedCover.swift:182`
- RowUnclip: `Views/Album/AlbumActionRow.swift:453`

### dismiss (2 types)

- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:26`
- Toast: `Views/Shared/Toast.swift:52`

### dissolve (2 types)

- Animation: `Views/Shared/DissolveLook.swift:30`
- AnyTransition: `Views/Shared/DissolveLook.swift:23`

### draft (2 types)

- AlbumEditPanel: `Views/Album/AlbumEditPanel.swift:184`
- MessageBar: `Views/Shared/MessageBar.swift:5`

### drag (3 types)

- MapScrub: `Core/History/MapSpan.swift:38`
- PageCard: `Views/Shared/SwipePager.swift:280`
- PageSwipeState: `Views/Shared/SwipePager.swift:189`

### dragX (2 types)

- LNPopupSkipGate: `Views/NowPlaying/LNPopupSkipInstaller.swift:42`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:90`

### dragging (3 types)

- LNPopupSkipGate: `Views/NowPlaying/LNPopupSkipInstaller.swift:43`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:94`
- PageSwipeState: `Views/Shared/SwipePager.swift:194`

### drawn (2 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:48`
- HandIcons: `Views/Shared/HandIcons.swift:16`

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

### ends (2 types)

- PlanState.Held: `Core/Support/PlanState.swift:50`
- Toast.Item: `Views/Shared/Toast.swift:23`

### fade (3 types)

- CleanPlanner: `Core/Clean/CleanPlan.swift:68`
- MapBubble: `Core/History/MapBubble.swift:30`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:408`

### fallback (2 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:7`
- AvatarImage: `Views/Shared/AvatarImage.swift:7`

### fill (6 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:12`
- InitialPicture: `Views/Shared/AvatarImage.swift:31`
- PictureCard: `Views/Shared/ArtworkView.swift:70`
- PictureCardBackground: `Views/Shared/ArtworkView.swift:53`
- PictureColumnCard: `Views/Shared/ArtworkView.swift:88`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:8`

### filled (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:295`
- GlassFieldBox: `Views/Shared/ToolbarChrome.swift:232`
- SearchHTTP: `Backend/Search/SearchProvider.swift:230`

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

### fit (5 types)

- ArtworkView: `Views/Shared/ArtworkView.swift:182`
- AvatarImage: `Views/Shared/AvatarImage.swift:6`
- InitialPicture: `Views/Shared/AvatarImage.swift:33`
- SocialAvatar: `Views/Social/SocialSample.swift:297`
- SocialCover: `Views/Social/SocialSample.swift:309`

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

### font (3 types)

- IconBox: `Views/Shared/IconBox.swift:15`
- SocialStampView: `Views/Social/SocialSample.swift:321`
- TileLabel: `Views/Shared/StatsLook.swift:204`

### fontSize (2 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:11`
- TapMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:160`

### footer (4 types)

- ListActionSection: `Views/Album/AlbumActionRow.swift:84`
- SheetBottomStack: `Views/Shared/SheetHeights.swift:73`
- SheetFit.BottomButtons: `Core/Shared/SheetFit.swift:22`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:71`

### found (7 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:75`
- CleanText: `Core/Clean/CleanRun.swift:166`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:11`
- StartPlayback: `Backend/Playback/StartPlayback.swift:37`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### fraction (4 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:83`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:45`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### frame (3 types)

- FrameVideoSource: `Views/Shared/AnimatedCover.swift:280`
- MapBubblePlace: `Core/History/MapBubble.swift:19`
- MiniBarFrame: `Views/Onboarding/Tips.swift:241`

### from (3 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:96`
- ArtistMenu: `Views/Library/LibraryPins.swift:173`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:4`

### fullBleedActive (2 types)

- FrameVideoSource: `Views/Shared/AnimatedCover.swift:208`
- NowPlayingView: `Views/NowPlaying/NowPlayingView+Art.swift:9`

### gap (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:16`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:324`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:19`
- Lantern: `Backend/Support/Lantern+Device.swift:44`
- MediaGrid: `Views/Library/LibraryListsView.swift:5`
- PageCard: `Views/Shared/SwipePager.swift:286`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:4`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:87`

### genreCards (2 types)

- Palette: `Views/Shared/Theme.swift:39`
- SearchView: `Views/Search/SearchView.swift:314`

### glass (4 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:12`
- BottomStack: `Core/Shared/BottomStack.swift:73`
- LoadingRing: `Core/Shared/LoadingRing.swift:38`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:86`

### grab (2 types)

- PageSwipeState: `Views/Shared/SwipePager.swift:200`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:58`

### hasPage (3 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:23`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:78`
- PageSwipeStart: `Views/Shared/PageSwipeLanding.swift:60`

### height (5 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:36`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:7`
- GlassField: `Views/Shared/ToolbarChrome.swift:224`
- PageCard: `Views/Shared/SwipePager.swift:282`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:32`

### held (4 types)

- ArtToy: `Core/Album/ArtToy.swift:10`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:477`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:93`
- ReorderLock: `Views/Library/LibraryAlbumOrdering.swift:49`

### hidden (5 types)

- BottomStack.Layer: `Core/Shared/BottomStack.swift:47`
- HomeChrome: `Core/Library/HomePage.swift:91`
- LibraryChromeState: `Views/Library/LibraryView.swift:56`
- StatsChromeState: `Views/Stats/RadioView.swift:11`
- ToastTopBarHiding: `Views/Shared/Toast.swift:224`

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

### inset (2 types)

- GlassField: `Views/Shared/ToolbarChrome.swift:225`
- TileGrid: `Views/Shared/StatsLook.swift:130`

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

### length (5 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:9`
- PageSwipeShift: `Views/Shared/SwipePager.swift:257`
- SocialGhost: `Views/Social/SocialProfile.swift:289`
- SongComments: `Views/NowPlaying/SongComments.swift:428`
- SongShown: `Core/SongState/SongState.swift:36`

### letter (2 types)

- CleanBadge: `Backend/Clean/CleanLibrary.swift:101`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:14`

### library (4 types)

- OnlineArtist: `Views/Artist/ArtistShelves.swift:41`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:62`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:402`
- SongShown.State: `Core/SongState/SongState.swift:22`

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

### link (13 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:31`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:98`
- CommentsService: `Backend/Comments/CommentsService.swift:34`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:6`
- LegalDoc: `Views/Settings/LegalView.swift:18`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:153`
- Palette: `Views/Shared/Theme.swift:5`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:182`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:71`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongComments: `Views/NowPlaying/SongComments.swift:378`
- WikipediaText: `Core/Search/DescriptionSource.swift:7`

### list (8 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:44`, `Views/Shared/ExplicitBadge.swift:48`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:101`
- ListPlayOrigin: `Core/Playback/ListBackdrop.swift:4`
- RecentSearches: `Backend/Search/RecentSearches.swift:9`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:74`
- SocialChats: `Views/Social/SocialChats.swift:15`
- SocialFriends.People: `Backend/Create/SocialFriends.swift:26`
- SongShown: `Core/SongState/SongState.swift:72`

### listFirstBoxTop (2 types)

- Design.Shared: `Core/Shared/Design.swift:528`
- GlassField: `Views/Shared/ToolbarChrome.swift:228`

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

### loadingID (2 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:245`
- SongShown.State: `Core/SongState/SongState.swift:27`

### look (6 types)

- Dissolve: `Core/Shared/Dissolve.swift:12`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:19`
- PictureCard: `Views/Shared/ArtworkView.swift:68`
- PictureColumnCard: `Views/Shared/ArtworkView.swift:87`
- SettingsTopBarButton: `Views/Shared/ToolbarChrome.swift:99`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:110`

### makeBody (7 types)

- CenteredIconTipStyle: `Views/Onboarding/Tips.swift:107`
- DimPressStyle: `Views/NowPlaying/PressStyles.swift:37`
- GlassPillButtonStyle: `Views/Shared/UniversalButton.swift:45`
- PlayCirclePressStyle: `Views/NowPlaying/PressStyles.swift:18`
- PopoverStepButtonStyle: `Views/Shared/ArrowPopover.swift:27`
- SocialMoveLabel: `Views/Social/SocialProfile.swift:776`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:16`

### mark (6 types)

- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:41`, `Views/Album/AlbumDrawClock.swift:77`
- HistoryMapSpeedingCallout: `Views/History/HistoryMapPieces.swift:204`
- HistorySongSection: `Views/History/HistorySongSection.swift:35`
- LaunchProbe: `App/BackroomApp.swift:377`, `App/BackroomApp.swift:384`
- SpeedTick: `Views/History/HistoryMapPieces.swift:287`
- ToastPlacement: `Views/Shared/Toast.swift:164`, `Views/Shared/Toast.swift:168`

### motion (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:251`
- Covers: `Backend/Artwork/Covers.swift:139`
- Toast: `Views/Shared/Toast.swift:10`

### moving (5 types)

- AlbumOrder: `Core/Library/AlbumOrder.swift:189`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:48`
- LibraryPinList: `Core/Library/LibraryPinList.swift:72`
- ModuleRank: `Core/Modules/ModuleRank.swift:45`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:19`

### neighbor (5 types)

- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:106`
- PageSwipeState: `Views/Shared/SwipePager.swift:190`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:406`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:390`
- PagerProgress: `Views/Shared/SwipePager.swift:5`

### nowPlaying (10 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:244`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:58`, `Views/Shared/ExplicitBadge.swift:62`
- FrameVideoSource: `Views/Shared/AnimatedCover.swift:206`
- FrameVideoView: `Views/Shared/AnimatedCover.swift:304`
- GridTile: `Views/Shared/StatsLook.swift:160`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:414`
- LibraryArtistTile: `Views/Library/LibraryHome.swift:474`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:441`
- LibraryState: `Backend/State/LibraryState.swift:323`
- SongShown.State: `Core/SongState/SongState.swift:26`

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

### offset (7 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:37`
- CleanPrintCompare: `Core/Clean/CleanPrint.swift:67`
- CleanPrintMatch: `Core/Clean/CleanPrint.swift:53`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:104`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:12`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:44`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:12`

### onAddToPlaylist (7 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:60`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:113`
- LibraryHome: `Views/Library/LibraryHome.swift:90`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:254`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:11`
- PinnedTile: `Views/Library/LibraryHome.swift:327`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`

### onPick (2 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:5`
- PickListPopover: `Views/Shared/ArrowPopover.swift:47`

### onPlay (4 types)

- AlbumActionRow: `Views/Album/AlbumActionRow.swift:7`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:28`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:9`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:155`

### onSelect (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:170`
- GlassSwitcher: `Views/Shared/ToolbarChrome.swift:264`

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

### options (3 types)

- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:407`
- GlassSwitcher: `Views/Shared/ToolbarChrome.swift:261`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:29`

### padding (4 types)

- MapBubble: `Core/History/MapBubble.swift:25`
- Picture: `Core/Shared/Picture.swift:60`
- PictureNest: `Core/Shared/Picture.swift:15`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:12`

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

### pageWidth (3 types)

- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:91`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:409`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:392`

### pages (3 types)

- ScreenFacts: `Debug/ScreenFacts.swift:8`
- SettingsSearch: `Views/Settings/BackendSettingsView.swift:540`
- SongPages: `Views/Shared/SongPages.swift:8`

### parent (4 types)

- ListeningSession: `Core/History/ListeningSession.swift:30`
- NativeDotsMenu.Coordinator: `Views/Shared/NativeDotsMenu.swift:100`
- RevisionHeader: `Core/History/HistoryModels.swift:63`
- SessionHeader: `Core/History/ListeningSession.swift:54`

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

### pending (5 types)

- CommentOutbox: `Core/Comments/CommentWire.swift:251`
- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:190`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:92`
- PageSwipeState: `Views/Shared/SwipePager.swift:191`
- Song: `Backend/Models/Models.swift:43`

### perform (2 types)

- HistorySongAction: `Views/History/HistorySongSection.swift:27`
- SongSwipeAdd: `Views/Shared/ToolbarChrome.swift:58`

### picture (5 types)

- FLACTags: `Core/AudioFiles/FLACTags.swift:47`
- PickListPopover: `Views/Shared/ArrowPopover.swift:46`
- PictureNest: `Core/Shared/Picture.swift:14`
- SongCover.Shown: `Core/Artwork/SongCover.swift:25`
- View: `Views/Shared/ArtworkView.swift:120`, `Views/Shared/ArtworkView.swift:124`

### place (13 types)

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

### placeSubviews (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:106`
- SocialFlow: `Views/Social/SocialProfile.swift:935`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:52`

### playNext (2 types)

- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueEdits.swift:59`
- SongSwipeAdd: `Views/Shared/ToolbarChrome.swift:60`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:15`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:371`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:104`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

### present (7 types)

- AddToPlaylist: `Views/Library/PlaylistsView.swift:171`
- FilePicker: `Views/Shared/FilePicker.swift:8`
- FittedSheet: `Views/Shared/SheetHeights.swift:95`
- HostedSheet: `Views/Shared/SheetHeights.swift:113`
- ShareKit: `Views/Shared/ShareKit.swift:11`, `Views/Shared/ShareKit.swift:27`
- SheetSpike: `Debug/LaunchHooks.swift:406`
- TrackInfoPresenter: `Views/NowPlaying/PlaybackMenuContent.swift:254`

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

### recap (5 types)

- PastRecapRow: `Backend/Create/CreateService.swift:1001`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:37`
- SocialRecapCard: `Views/Social/SocialInbox.swift:231`
- SocialRecapReveal: `Views/Social/SocialRecapReveal.swift:21`
- SocialSample: `Views/Social/SocialSample.swift:274`

### release (8 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:6`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:37`
- ArtToy: `Core/Album/ArtToy.swift:53`
- ClipRelease: `Core/Shared/ClipRelease.swift:12`, `Core/Shared/ClipRelease.swift:29`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:219`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:676`
- PageSwipeState: `Views/Shared/SwipePager.swift:216`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:50`

### removed (7 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:17`
- ItemDelta: `Core/History/HistoryModels.swift:18`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:235`
- OperationSummary: `Core/History/HistoryModels.swift:82`
- Palette: `Views/Shared/Theme.swift:7`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:5`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:12`

### restore (9 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:146`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:61`
- LanternShop: `Backend/Support/Lantern+Shop.swift:68`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:159`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Cache.swift:143`

### row (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Row.swift:9`
- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- PlayShare: `Core/Models/PlayShare.swift:15`
- SocialChartRow: `Views/Social/SocialProfile.swift:734`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### rowPadding (2 types)

- Design.Unlock: `Core/Shared/Design.swift:466`
- StatsLook: `Views/Shared/StatsLook.swift:125`

### run (13 types)

- AMRFileListDump: `App/BackroomApp.swift:306`
- BackdropDump: `Views/NowPlaying/NativeBackdrop.swift:127`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:195`
- CleanBook: `Core/Clean/CleanRun.swift:42`
- CleanJobs: `Backend/Clean/CleanJobs.swift:15`
- CleanPipeline: `Backend/Clean/CleanPipeline.swift:48`
- FrameDriver: `Views/Shared/SwipePager.swift:352`
- PageSlideDriver: `Views/Shared/SwipePager.swift:155`
- PausingClock: `Core/Create/PausingClock.swift:11`
- Retry: `Core/Work/Retry.swift:6`
- SongMenu: `Views/Shared/SongMenu.swift:10`
- Toast.Action: `Views/Shared/Toast.swift:14`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:116`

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

### scale (4 types)

- Dissolve.Look: `Core/Shared/Dissolve.swift:6`
- PageCard: `Views/Shared/SwipePager.swift:285`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:43`
- RoadPack: `Core/History/RoadPack.swift:12`

### send (8 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:99`
- CreateService: `Backend/Create/CreateService.swift:816`
- DropUpload: `Core/Create/DropUpload.swift:5`
- MessageBar: `Views/Shared/MessageBar.swift:6`
- SocialChats: `Views/Social/SocialChats.swift:32`
- SocialReportStore: `Views/Social/SocialReportStore.swift:32`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:50`
- SongOutbox: `Views/Social/SongShareSheet.swift:247`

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
- SongLoading: `Backend/Playback/StartPlayback.swift:93`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### settled (2 types)

- LibraryWriter: `Backend/State/LibraryState.swift:105`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:171`

### shade (5 types)

- AlbumBackdrop: `Views/Album/AlbumBackdrop.swift:76`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:119`
- BackroomWatermark: `Views/Shared/BackroomWatermark.swift:6`
- CoverColors: `Backend/Library/CoverColors.swift:29`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:9`

### shape (3 types)

- PictureCardBackground: `Views/Shared/ArtworkView.swift:54`
- PlayerGlass: `Views/NowPlaying/PressStyles.swift:45`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:10`

### share (6 types)

- BackroomCodeImage: `Views/Social/SocialProfileCode.swift:123`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:101`
- MapBubble: `Core/History/MapBubble.swift:29`
- NoteMorph: `Core/Shared/NoteMorph.swift:34`
- StatsShareBar: `Views/Shared/StatsLook.swift:107`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:30`

### show (6 types)

- HomeChrome: `Core/Library/HomePage.swift:97`
- LibraryChromeState: `Views/Library/LibraryView.swift:68`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:143`
- SongComments: `Views/NowPlaying/SongComments.swift:231`
- Toast: `Views/Shared/Toast.swift:31`, `Views/Shared/Toast.swift:35`
- UnlockSheet: `Views/Settings/UnlockSheet.swift:16`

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
- NetworkLedger: `Core/History/NetworkLedger.swift:72`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### sizeThatFits (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:98`
- SocialFlow: `Views/Social/SocialProfile.swift:927`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:48`

### sliding (2 types)

- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:104`
- PageSwipeState: `Views/Shared/SwipePager.swift:196`

### slots (4 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:150`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:15`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:60`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:482`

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

### spacing (4 types)

- PictureCardLook: `Views/Shared/PictureCardLooks.swift:6`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:81`
- SocialFlow: `Views/Social/SocialProfile.swift:925`
- TrailFilter: `Core/History/TrailFilter.swift:34`

### state (12 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:10`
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

### subtitle (18 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:515`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:86`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ContentView: `App/ContentView.swift:556`
- GridTile: `Views/Shared/StatsLook.swift:157`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:8`
- MCUIFrame.Track: `Views/MCUIHost/MCUIFrame.swift:8`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:72`
- OnlineArtist: `Backend/Search/SearchProvider.swift:101`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:8`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:9`
- SettingsArtRow: `Views/Settings/SettingRow.swift:54`
- SettingsSongRow: `Views/Settings/SettingRow.swift:23`
- SocialPageTitle: `Views/Social/SocialProfile.swift:691`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:19`

### success (2 types)

- Haptics: `Views/Shared/SheetHeights.swift:150`
- Palette: `Views/Shared/Theme.swift:6`

### swipe (3 types)

- SlidingPageTitle: `Views/Shared/SwipePager.swift:427`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:480`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:8`

### systemName (3 types)

- IconBox: `Views/Shared/IconBox.swift:13`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:108`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:139`

### tabBar (2 types)

- MiniBarFrame: `Views/Onboarding/Tips.swift:243`
- TabBarStripBlockerView: `Views/Shared/TabBarStripBlocker.swift:49`

### target (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:152`
- PageSwipeLanding: `Views/Shared/PageSwipeLanding.swift:31`
- ScreenRoute: `Core/Support/NamedScreen.swift:93`

### tick (5 types)

- ArtToy: `Core/Album/ArtToy.swift:25`
- MapCameraClock: `Views/History/HistoryMapView.swift:208`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:335`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+Tick.swift:25`
- SheetSpike: `Debug/LaunchHooks.swift:499`

### tint (2 types)

- SongSwipeAdd: `Views/Shared/ToolbarChrome.swift:57`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:111`

### tip (3 types)

- LoadingRing.Pose: `Core/Shared/LoadingRing.swift:6`
- SlidingPageTitle: `Views/Shared/SwipePager.swift:429`
- WebImportSite: `Core/Import/LibraryImportFile.swift:43`

### to (2 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:97`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:5`

### top (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- Design.Unlock: `Core/Shared/Design.swift:469`
- MapDay: `Core/History/MapDays.swift:16`
- MapDays: `Core/History/MapDays.swift:47`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`

### trackNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:28`
- FileTags: `Core/Library/FileTags.swift:9`
- MediaItem: `Core/Models/MusicModels.swift:32`
- Palette: `Views/Shared/Theme.swift:20`

### trailing (8 types)

- BottomStack.Insets: `Core/Shared/BottomStack.swift:12`
- MessageBar: `Views/Shared/MessageBar.swift:7`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:21`
- PictureCard: `Views/Shared/ArtworkView.swift:69`
- SettingsArtRow: `Views/Settings/SettingRow.swift:57`
- SettingsSongRow: `Views/Settings/SettingRow.swift:25`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:61`
- StatsRow: `Views/Shared/StatsLook.swift:67`

### uiImage (2 types)

- ArtworkLoader: `Views/Shared/ArtworkView.swift:304`
- CoverPicture: `Views/Shared/ArtworkView.swift:394`

### useFullWidth (2 types)

- GlassPillButtonStyle: `Views/Shared/UniversalButton.swift:43`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:11`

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

### velocity (2 types)

- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:100`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:8`

### width (9 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:35`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:37`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:6`
- GlassRimRing: `Views/Shared/ArtworkView.swift:157`
- ImportWindow: `Core/Import/ImportWindow.swift:7`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:250`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:15`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:10`
- TrailingFade: `Views/Shared/TrailingFade.swift:4`
