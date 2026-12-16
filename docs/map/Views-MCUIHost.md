# Views-MCUIHost

Folder `Backroom/Views/MCUIHost`: 5 files, 24 types, 108 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (9), Views-NowPlaying (7), Backend-Playback (5), Core-Models (4), Debug (4), Views-Library (2), Backend-Artwork (1), Backend-Lyrics (1), Backend-State (1), Backend-Work (1), Core-Artwork (1), Core-Shared (1), Views-Lyrics (1), Views-Onboarding (1).

Its types are used from: Views-NowPlaying (3), App (1), Views-Library (1).

## Files

- `Views/MCUIHost/BackroomAccessories.swift`: BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomLookupView, BackroomSelectLog, BackroomToggles, TrackNavMenuRows
- `Views/MCUIHost/BackroomController.swift`: BackroomController, MCUIArtworkTile
- `Views/MCUIHost/MCUIFeed.swift`: MCUIFeed
- `Views/MCUIHost/MCUIFrame.swift`: MCUIFrame, MCUIFrame (extension), MCUIFrame.Time, MCUIFrame.Track
- `Views/MCUIHost/MCUIMount.swift`: MCUIArtworkSwipeArea, MCUIArtworkSwipeArea.Marker, MCUIMiniSwipe, MCUIMiniSwipe.Direction, MCUIMiniSwipe.Transition, MCUIMount, MCUISession

## Types

### BackroomAnchor (class)

Declared: `Views/MCUIHost/BackroomAccessories.swift:155`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomLookupView, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `weak var view: UIView?` (Views/MCUIHost/BackroomAccessories.swift:156)

### BackroomAnchorView (struct)

Declared: `Views/MCUIHost/BackroomAccessories.swift:159`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomLookupView, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `let anchor: BackroomAnchor` (Views/MCUIHost/BackroomAccessories.swift:160)
- `func makeUIView(context: Context) -> TouchlessView` (Views/MCUIHost/BackroomAccessories.swift:162)
- `func updateUIView(_ view: TouchlessView, context: Context)` (Views/MCUIHost/BackroomAccessories.swift:168)

### BackroomContextMenuButton (struct)

Declared: `Views/MCUIHost/BackroomAccessories.swift:126`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomLookupView, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `var player: PlaybackCoordinator` (Views/MCUIHost/BackroomAccessories.swift:127)
- `var body: some View` (Views/MCUIHost/BackroomAccessories.swift:130)

### BackroomController (class)

Declared: `Views/MCUIHost/BackroomController.swift:5`

Used by 1 files: `Views/MCUIHost/MCUIMount.swift` 3

Uses: ArtworkView, BackroomHostedView, BackroomItem, BackroomLookup, Covers, MCUIArtworkSwipeArea, MCUIArtworkTile, MCUIFeed, MCUIFrame, MediaItem, MiniBarMenu, PlaybackCoordinator, SongCover.Shown, TouchLog, TrailingSwipeMarker.View

- `let player: PlaybackCoordinator` (Views/MCUIHost/BackroomController.swift:9)
- `init(player: PlaybackCoordinator, feed: MCUIFeed)` (Views/MCUIHost/BackroomController.swift:13)
- `var viewModel: MCUI.NPVM.NowPlayingViewModel` (Views/MCUIHost/BackroomController.swift:21)
- `var viewProvider: MCUI.ViewProvider<MCUI.NowPlayingLookupID, BackroomLookup>` (Views/MCUIHost/BackroomController.swift:23)
- `var hostedContent: MCUI.ContentLookup<MCUI.NPVM.NowPlayingHostedContentID, BackroomHostedView>` (Views/MCUIHost/BackroomController.swift:30)
- `var miniPlayerContextInteractionDelegate: UIContextMenuInteractionDelegate?` (Views/MCUIHost/BackroomController.swift:41)
- `var footerButtonLayout: MCUI.NowPlayingFooterLayout` (Views/MCUIHost/BackroomController.swift:43)
- `var metadataAccessoryLayout: MCUI.NowPlayingMetadataAccessoryLayout` (Views/MCUIHost/BackroomController.swift:51)
- `var miniPlayerAccessoryLayout: MCUI.NowPlayingMiniPlayerAccessoryLayout` (Views/MCUIHost/BackroomController.swift:62)
- `func play()` (Views/MCUIHost/BackroomController.swift:77)
- `func stop()` (Views/MCUIHost/BackroomController.swift:82)
- `func performLeadingTransportAction(_ action: MCUI.NPVM.TransportButtonAction)` (Views/MCUIHost/BackroomController.swift:87)
- `func performTrailingTransportAction(_ action: MCUI.NPVM.TransportButtonAction)` (Views/MCUIHost/BackroomController.swift:96)
- `func performTimeControlAction(_ action: MCUI.NPVM.TimeControlAction)` (Views/MCUIHost/BackroomController.swift:105)
- `func performVolumeControlAction(_ action: MCUI.NPVM.VolumeControlAction)` (Views/MCUIHost/BackroomController.swift:111)

### BackroomFavoriteButton (struct)

Declared: `Views/MCUIHost/BackroomAccessories.swift:104`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomLookupView, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `var player: PlaybackCoordinator` (Views/MCUIHost/BackroomAccessories.swift:105)
- `var body: some View` (Views/MCUIHost/BackroomAccessories.swift:112)

### BackroomHostedView (struct)

Declared: `Views/MCUIHost/BackroomAccessories.swift:173`

Used by 1 files: `Views/MCUIHost/BackroomController.swift` 3

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomItem, BackroomLookup, BackroomLookupView, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `var player: PlaybackCoordinator` (Views/MCUIHost/BackroomAccessories.swift:174)
- `let hostedContent: MCUI.NPVM.HostedContent` (Views/MCUIHost/BackroomAccessories.swift:175)
- `let content: MCUI.NPVM.NowPlayingHostedContentID` (Views/MCUIHost/BackroomAccessories.swift:176)
- `var body: some View` (Views/MCUIHost/BackroomAccessories.swift:178)

### BackroomItem (enum)

Declared: `Views/MCUIHost/BackroomAccessories.swift:24`

Used by 1 files: `Views/MCUIHost/BackroomController.swift` 8

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomLookup, BackroomLookupView, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `static let favorite` (Views/MCUIHost/BackroomAccessories.swift:25)
- `static let contextMenu` (Views/MCUIHost/BackroomAccessories.swift:26)
- `static let lyricsButton` (Views/MCUIHost/BackroomAccessories.swift:27)
- `static let queueButton` (Views/MCUIHost/BackroomAccessories.swift:28)
- `static let lyrics` (Views/MCUIHost/BackroomAccessories.swift:29)
- `static let queue` (Views/MCUIHost/BackroomAccessories.swift:30)

### BackroomLookup (struct)

Declared: `Views/MCUIHost/BackroomAccessories.swift:44`

Used by 1 files: `Views/MCUIHost/BackroomController.swift` 3

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookupView, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `let player: PlaybackCoordinator` (Views/MCUIHost/BackroomAccessories.swift:45)
- `let hostedContent: MCUI.NPVM.HostedContent` (Views/MCUIHost/BackroomAccessories.swift:46)
- `let ids: [MCUI.NowPlayingLookupID]` (Views/MCUIHost/BackroomAccessories.swift:47)
- `var storage: EmptyView` (Views/MCUIHost/BackroomAccessories.swift:49)
- `func view(atIndex index: Int) -> BackroomLookupView` (Views/MCUIHost/BackroomAccessories.swift:51)

### BackroomLookupView (struct)

Declared: `Views/MCUIHost/BackroomAccessories.swift:56`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `let player: PlaybackCoordinator` (Views/MCUIHost/BackroomAccessories.swift:57)
- `let hostedContent: MCUI.NPVM.HostedContent` (Views/MCUIHost/BackroomAccessories.swift:58)
- `let id: MCUI.NowPlayingLookupID` (Views/MCUIHost/BackroomAccessories.swift:59)
- `var body: some View` (Views/MCUIHost/BackroomAccessories.swift:61)

### BackroomSelectLog (struct)

Declared: `Views/MCUIHost/BackroomAccessories.swift:88`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomLookupView, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `let hostedContent: MCUI.NPVM.HostedContent` (Views/MCUIHost/BackroomAccessories.swift:89)
- `let button: String` (Views/MCUIHost/BackroomAccessories.swift:90)
- `func body(content: Content) -> some View` (Views/MCUIHost/BackroomAccessories.swift:92)

### BackroomToggles (enum)

Declared: `Views/MCUIHost/BackroomAccessories.swift:35`

Used by: no other file.

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomLookupView, BackroomSelectLog, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrackNavMenuRows, TrailingSwipeMarker.View, UpNextList

- `static let lyrics` (Views/MCUIHost/BackroomAccessories.swift:36)
- `static let queue` (Views/MCUIHost/BackroomAccessories.swift:39)

### MCUIArtworkSwipeArea (struct)

Declared: `Views/MCUIHost/MCUIMount.swift:376`

Used by 1 files: `Views/MCUIHost/BackroomController.swift` 1

Uses: BackroomController, MCUIFeed, MCUIMiniSwipe, MCUIMiniSwipe.Direction, MCUIMiniSwipe.Transition, MCUIMount, MCUISession, MiniBarFrame, PlaybackCoordinator, TabBarControllerProbe, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static func frames(in view: UIView) -> [CGRect]` (Views/MCUIHost/MCUIMount.swift:385)
- `func makeUIView(context: Context) -> Marker` (Views/MCUIHost/MCUIMount.swift:398)
- `func updateUIView(_ uiView: Marker, context: Context)` (Views/MCUIHost/MCUIMount.swift:399)

### MCUIArtworkSwipeArea.Marker (class)

Declared: `Views/MCUIHost/MCUIMount.swift:377`

Used by: no other file.

Uses: BackroomController, MCUIFeed, MCUIMiniSwipe, MCUIMiniSwipe.Direction, MCUIMiniSwipe.Transition, MCUIMount, MCUISession, MiniBarFrame, PlaybackCoordinator, TabBarControllerProbe, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `override func didMoveToWindow()` (Views/MCUIHost/MCUIMount.swift:378)

### MCUIArtworkTile (struct)

Declared: `Views/MCUIHost/BackroomController.swift:119`

Used by 1 files: `Views/MCUIHost/BackroomAccessories.swift` 2

Uses: ArtworkView, BackroomController, BackroomHostedView, BackroomItem, BackroomLookup, Covers, MCUIArtworkSwipeArea, MCUIFeed, MCUIFrame, MediaItem, MiniBarMenu, PlaybackCoordinator, SongCover.Shown, TouchLog, TrailingSwipeMarker.View

- `var player: PlaybackCoordinator` (Views/MCUIHost/BackroomController.swift:120)
- `let trackID: MediaItem.ID?` (Views/MCUIHost/BackroomController.swift:121)
- `var body: some View` (Views/MCUIHost/BackroomController.swift:128)

### MCUIFeed (class)

Declared: `Views/MCUIHost/MCUIFeed.swift:6`

Used by 2 files: `Views/MCUIHost/BackroomController.swift` 2, `Views/MCUIHost/MCUIMount.swift` 1

Uses: AppleBackdropView, LyricsService.Availability, MCUIFrame, MCUIFrame.Time, MediaItem, PlaybackCoordinator, TouchLog, Work

- `let viewModel: MCUI.NPVM.NowPlayingViewModel` (Views/MCUIHost/MCUIFeed.swift:7)
- `init(player: PlaybackCoordinator)` (Views/MCUIHost/MCUIFeed.swift:22)
- `func refresh()` (Views/MCUIHost/MCUIFeed.swift:51)
- `static func push(_ time: MCUIFrame.Time?, to viewModel: MCUI.NPVM.NowPlayingViewModel)` (Views/MCUIHost/MCUIFeed.swift:139)
- `static func apply(_ frame: MCUIFrame, to viewModel: MCUI.NPVM.NowPlayingViewModel)` (Views/MCUIHost/MCUIFeed.swift:143)

### MCUIFrame (struct)

Declared: `Views/MCUIHost/MCUIFrame.swift:4`; extended: `Views/MCUIHost/MCUIFrame.swift:94`

Used by 2 files: `Views/MCUIHost/BackroomController.swift` 4, `Views/MCUIHost/MCUIFeed.swift` 15

Uses: MediaItem, PlaybackCoordinator

- `let track: Track?` (Views/MCUIHost/MCUIFrame.swift:51)
- `let isPlaying: Bool` (Views/MCUIHost/MCUIFrame.swift:52)
- `let canSkipBack: Bool` (Views/MCUIHost/MCUIFrame.swift:53)
- `let canSkipForward: Bool` (Views/MCUIHost/MCUIFrame.swift:54)
- `let volume: Float` (Views/MCUIHost/MCUIFrame.swift:55)
- `let time: Time?` (Views/MCUIHost/MCUIFrame.swift:56)
- `static func track(from player: PlaybackCoordinator) -> Track?` (Views/MCUIHost/MCUIFrame.swift:58)
- `static func project(_ player: PlaybackCoordinator, elapsed: TimeInterval, at now: Date = Date()) -> MCUIFrame` (Views/MCUIHost/MCUIFrame.swift:69)
- `static func project(_ player: PlaybackCoordinator, time: Time?) -> MCUIFrame` (Views/MCUIHost/MCUIFrame.swift:81)
- `static let placeholderArtworkID` (Views/MCUIHost/MCUIFrame.swift:95)
- `static func artworkID(for track: Track?) -> MCUI.NowPlayingLookupID` (Views/MCUIHost/MCUIFrame.swift:97)
- `static func centerButton(isPlaying: Bool) -> MCUI.NPVM.CenterTransportButtonState` (Views/MCUIHost/MCUIFrame.swift:102)
- `static func miniContentState(_ track: Track?) -> MCUI.NPVM.MiniPlayerMetadataContentState` (Views/MCUIHost/MCUIFrame.swift:106)

### MCUIFrame.Time (struct)

Declared: `Views/MCUIHost/MCUIFrame.swift:12`

Used by 1 files: `Views/MCUIHost/MCUIFeed.swift` 7

Uses: MediaItem, PlaybackCoordinator

- `let elapsed: TimeInterval` (Views/MCUIHost/MCUIFrame.swift:13)
- `let duration: TimeInterval` (Views/MCUIHost/MCUIFrame.swift:14)
- `let rate: Double` (Views/MCUIHost/MCUIFrame.swift:15)
- `let stampedAt: Date` (Views/MCUIHost/MCUIFrame.swift:16)
- `func extrapolated(at now: Date) -> TimeInterval` (Views/MCUIHost/MCUIFrame.swift:18)
- `var snapshot: MCUI.NPVM.DurationSnapshot` (Views/MCUIHost/MCUIFrame.swift:23)
- `func next(rate newRate: Double, duration newDuration: TimeInterval, sample: Time, at now: Date) -> Time?` (Views/MCUIHost/MCUIFrame.swift:34)
- `static let pausedTolerance: TimeInterval` (Views/MCUIHost/MCUIFrame.swift:47)
- `static let playingTolerance: TimeInterval` (Views/MCUIHost/MCUIFrame.swift:48)

### MCUIFrame.Track (struct)

Declared: `Views/MCUIHost/MCUIFrame.swift:5`

Used by: not traced (another type has the same name).

Uses: MCUIFrame.Time, MediaItem, PlaybackCoordinator

- `let id: MediaItem.ID` (Views/MCUIHost/MCUIFrame.swift:6)
- `let title: String` (Views/MCUIHost/MCUIFrame.swift:7)
- `let subtitle: String?` (Views/MCUIHost/MCUIFrame.swift:8)
- `let artworkURL: URL?` (Views/MCUIHost/MCUIFrame.swift:9)

### MCUIMiniSwipe (class)

Declared: `Views/MCUIHost/MCUIMount.swift:79`

Used by: no other file.

Uses: BackroomController, MCUIArtworkSwipeArea, MCUIArtworkSwipeArea.Marker, MCUIFeed, MCUIMount, MCUISession, MiniBarFrame, PlaybackCoordinator, TabBarControllerProbe, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `init(canSkip: (Direction) -> Bool, skip: (Direction) -> Void, slides: Bool, allowedAreas: ((UIView) -> [CGRect])?)` (Views/MCUIHost/MCUIMount.swift:116)
- `func install(on view: UIView)` (Views/MCUIHost/MCUIMount.swift:126)
- `func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool` (Views/MCUIHost/MCUIMount.swift:151)
- `func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool` (Views/MCUIHost/MCUIMount.swift:173)

### MCUIMiniSwipe.Direction (enum)

Declared: `Views/MCUIHost/MCUIMount.swift:80`

Used by: no other file.

Uses: BackroomController, MCUIArtworkSwipeArea, MCUIArtworkSwipeArea.Marker, MCUIFeed, MCUIMiniSwipe.Transition, MCUIMount, MCUISession, MiniBarFrame, PlaybackCoordinator, TabBarControllerProbe, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

Cases: previous, next

- `var description: String` (Views/MCUIHost/MCUIMount.swift:84)

### MCUIMiniSwipe.Transition (struct)

Declared: `Views/MCUIHost/MCUIMount.swift:92`

Used by: no other file.

Uses: BackroomController, MCUIArtworkSwipeArea, MCUIArtworkSwipeArea.Marker, MCUIFeed, MCUIMiniSwipe.Direction, MCUIMount, MCUISession, MiniBarFrame, PlaybackCoordinator, TabBarControllerProbe, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let direction: Direction` (Views/MCUIHost/MCUIMount.swift:93)
- `let sign: CGFloat` (Views/MCUIHost/MCUIMount.swift:94)
- `let canSkip: Bool` (Views/MCUIHost/MCUIMount.swift:95)
- `var progress: CGFloat` (Views/MCUIHost/MCUIMount.swift:96)
- `var passedMidpoint` (Views/MCUIHost/MCUIMount.swift:97)
- `var overSwiping` (Views/MCUIHost/MCUIMount.swift:98)
- `var translation: CGPoint` (Views/MCUIHost/MCUIMount.swift:99)
- `var velocity: CGPoint` (Views/MCUIHost/MCUIMount.swift:100)
- `var isActive` (Views/MCUIHost/MCUIMount.swift:101)
- `var animator: UIViewPropertyAnimator?` (Views/MCUIHost/MCUIMount.swift:102)

### MCUIMount (struct)

Declared: `Views/MCUIHost/MCUIMount.swift:402`

Used by 1 files: `Views/NowPlaying/NowPlayingHost.swift` 1

Uses: BackroomController, MCUIArtworkSwipeArea, MCUIArtworkSwipeArea.Marker, MCUIFeed, MCUIMiniSwipe, MCUIMiniSwipe.Direction, MCUIMiniSwipe.Transition, MCUISession, MiniBarFrame, PlaybackCoordinator, TabBarControllerProbe, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let player: PlaybackCoordinator` (Views/MCUIHost/MCUIMount.swift:403)
- `func body(content: Content) -> some View` (Views/MCUIHost/MCUIMount.swift:405)

### MCUISession (class)

Declared: `Views/MCUIHost/MCUIMount.swift:5`

Used by 2 files: `App/ContentView.swift` 1, `Views/Library/LibraryJump.swift` 1

Uses: BackroomController, MCUIArtworkSwipeArea, MCUIArtworkSwipeArea.Marker, MCUIFeed, MCUIMiniSwipe, MCUIMiniSwipe.Direction, MCUIMiniSwipe.Transition, MCUIMount, MiniBarFrame, PlaybackCoordinator, TabBarControllerProbe, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static let shared` (Views/MCUIHost/MCUIMount.swift:6)
- `func attach(to tabBarController: UITabBarController, player: PlaybackCoordinator)` (Views/MCUIHost/MCUIMount.swift:14)
- `func artworkAreaMoved(_ marker: UIView)` (Views/MCUIHost/MCUIMount.swift:42)
- `func setOpen(_ open: Bool)` (Views/MCUIHost/MCUIMount.swift:66)
- `func logAccessory(_ step: String)` (Views/MCUIHost/MCUIMount.swift:71)

### TrackNavMenuRows (enum)

Declared: `Views/MCUIHost/BackroomAccessories.swift:4`

Used by 2 files: `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 1

Uses: AccessoryCircle, AddToPlaylist, BackroomAnchor, BackroomAnchorView, BackroomContextMenuButton, BackroomFavoriteButton, BackroomHostedView, BackroomItem, BackroomLookup, BackroomLookupView, BackroomSelectLog, BackroomToggles, DotMenuButton, FavoriteSymbol, LibraryJump, LibraryState, LyricsPane, MCUIArtworkTile, MediaItem, PlaybackCoordinator, TouchLog, TouchlessRepresentable, TouchlessView, TrackDestination, TrackInfoPresenter, TrailingSwipeMarker.View, UpNextList

- `static func rows(for track: MediaItem?, albumSymbol: String) -> [UIMenuElement]` (Views/MCUIHost/BackroomAccessories.swift:5)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### anchor (3 types)

- BackroomAnchorView: `Views/MCUIHost/BackroomAccessories.swift:160`
- MapBubblePlace: `Core/History/MapBubble.swift:13`
- SocialZoom: `Views/Social/SocialZoom.swift:9`

### animator (2 types)

- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:102`
- SheetSpike: `Debug/LaunchHooks.swift:470`

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:331`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:575`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController+Apply.swift:6`

### artworkID (2 types)

- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:97`
- SessionHeader: `Core/History/ListeningSession.swift:61`

### attach (4 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:168`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:328`
- MCUISession: `Views/MCUIHost/MCUIMount.swift:14`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+ContentView.swift:12`

### button (2 types)

- BackroomSelectLog: `Views/MCUIHost/BackroomAccessories.swift:90`
- LanternOfferText: `Core/Support/LanternOffer.swift:107`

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

### favorite (2 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:25`
- LibraryWriter: `Backend/State/LibraryState.swift:39`

### frames (5 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:220`
- DemucsLayout: `Core/Clean/DemucsLayout.swift:7`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:242`
- MCUIArtworkSwipeArea: `Views/MCUIHost/MCUIMount.swift:385`
- WaveformBars: `Core/NowPlaying/WaveformBars.swift:6`

### gestureRecognizer (2 types)

- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:126`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:173`

### gestureRecognizerShouldBegin (2 types)

- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:81`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:151`

### hostedContent (5 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:30`
- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:175`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:46`
- BackroomLookupView: `Views/MCUIHost/BackroomAccessories.swift:58`
- BackroomSelectLog: `Views/MCUIHost/BackroomAccessories.swift:89`

### ids (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:219`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:22`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:47`
- DeluxeExtras: `Views/Album/LocalAlbumView.swift:269`
- DownloadAccessoryIDs: `Backend/Downloads/Downloads.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:38`

### install (8 types)

- DefaultModules: `Core/Modules/DefaultModules.swift:37`
- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:10`
- HangStack: `App/BackroomApp.swift:405`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:126`
- MiniBarLoading: `Views/NowPlaying/PopupBar.swift:68`
- MiniBarMenu: `Views/NowPlaying/PlaybackMenuContent.swift:270`
- MiniBarSlide: `Views/NowPlaying/PopupBar.swift:86`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:231`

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

### lyrics (4 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:29`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:36`
- LyricsService: `Backend/Lyrics/LyricsService.swift:36`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:6`

### next (12 types)

- AccountFlow: `Core/Create/AccountForm.swift:35`
- DeezerProfile.Page: `Core/Import/ImportBatch.swift:33`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:13`, `Core/Import/ImportModuleTurn.swift:17`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- NewestAnswer: `Core/Work/Newest.swift:15`
- NewestAnswerByKey: `Core/Work/Newest.swift:42`
- ScreenSettle: `Core/Support/NamedScreen.swift:155`
- SoundCloudLibrary.Page: `Core/Import/WebSession/SoundCloudLibrary.swift:11`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:11`
- TourController: `Views/Onboarding/Tour.swift:135`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:11`

### play (6 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:77`
- MusicVideoPlayer: `Backend/Search/CatalogProviders.swift:181`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:288`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:226`
- SavedMatches: `Backend/Search/SavedMatches.swift:18`
- SocialPlay: `Views/Social/SocialSample.swift:108`, `Views/Social/SocialSample.swift:124`

### player (17 types)

- BackroomContextMenuButton: `Views/MCUIHost/BackroomAccessories.swift:127`
- BackroomController: `Views/MCUIHost/BackroomController.swift:9`
- BackroomFavoriteButton: `Views/MCUIHost/BackroomAccessories.swift:105`
- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:174`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:45`
- BackroomLookupView: `Views/MCUIHost/BackroomAccessories.swift:57`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:37`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:120`
- MCUIMount: `Views/MCUIHost/MCUIMount.swift:403`
- MiniPlayerSlot: `Views/NowPlaying/NativeNowPlaying.swift:506`
- MusicBackend: `Backend/Playback/MusicBackend.swift:10`
- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:37`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:107`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:42`
- NowPlayingScreen: `Views/NowPlaying/NativeNowPlaying.swift:124`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:82`
- PopupBarTransport: `Views/NowPlaying/PopupBar.swift:17`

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

### rate (2 types)

- LockScreenSync.State: `Core/Playback/LockScreenSync.swift:6`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:15`

### refresh (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:215`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:40`
- Lantern: `Backend/Support/Lantern+Device.swift:120`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:25`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:127`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:298`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:19`

### rows (22 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:82`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:399`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:473`
- CacheBook: `Backend/Support/WorkActivity.swift:185`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- CommentNoticeSamples: `Views/Social/CommentNoticeRows.swift:71`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:182`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:50`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:67`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### sign (4 types)

- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:94`
- SocialRecap: `Views/Social/SocialSample.swift:99`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:163`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:32`

### snapshot (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:215`, `Backend/SavedData/AppDataRegistry.swift:289`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:72`, `Backend/Search/AppleSearchRanking.swift:184`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:33`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:23`

### stampedAt (2 types)

- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:16`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:8`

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

### storage (2 types)

- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:49`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:61`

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
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:994`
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

### trackID (7 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LockScreenSync.State: `Core/Playback/LockScreenSync.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:147`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`

### translation (2 types)

- LyricLine: `Core/Models/MusicModels.swift:168`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:99`

### velocity (2 types)

- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:100`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:8`

### view (5 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:116`
- BackroomAnchor: `Views/MCUIHost/BackroomAccessories.swift:156`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:72`
- WebViewHandle: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:5`

### viewModel (2 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:21`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:7`

### volume (2 types)

- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:55`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:32`
