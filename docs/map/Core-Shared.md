# Core-Shared

Folder `Backroom/Core/Shared`: 31 files, 79 types, 808 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Library (1), Core-Support (1).

Its types are used from: Views-Album (74), Views-Shared (67), Views-NowPlaying (66), Views-Social (45), Views-Settings (39), Views-Library (38), Views-Search (28), Views-Artist (26), Views-History (23), Views-Onboarding (15), Views-Stats (13), Views-Create (12), Backend-Artwork (11), Views-Lyrics (11), Views-Trackers (11), Views-QueueTab (8), Debug (7), Backend-History (6), Backend-Library (5), Backend-Search (5), Core-Library (5), Backend-Store (4), Backend-Create (3), Core-History (3), Core-NowPlaying (3), Backend-LastFM (2), Backend-Lyrics (2), Backend-Models (2), Backend-Modules (2), Backend-Playback (2), Backend-Support (2), Core-Create (2), Core-Import (2), Core-Models (2), Core-Playback (2), Core-Support (2), Backend-Albums (1), Backend-Clean (1), Backend-Downloads (1), Backend-Import (1), Backend-SavedData (1), Core-Album (1), Core-Artwork (1), Core-Downloads (1), Core-Tracker (1), Views-MCUIHost (1), Vitrine (1).

## Files

- `Core/Shared/BarWatch.swift`: BarTrack, BarWatch, BarWatch.Fact
- `Core/Shared/BottomStack.swift`: BottomStack, BottomStack.Insets, BottomStack.Lane, BottomStack.Layer, BottomStack.Memory, BottomStack.Rest, BottomStack.ScrollRoom
- `Core/Shared/BoundedIntake.swift`: BoundedIntake, BoundedIntake.Outcome
- `Core/Shared/Cancellation.swift`: Error (extension)
- `Core/Shared/ChatGap.swift`: ChatGap
- `Core/Shared/ClipHold.swift`: ClipHold
- `Core/Shared/ClipRelease.swift`: ClipRelease, ClipRelease.Link
- `Core/Shared/DebugLog.swift`: no types
- `Core/Shared/Design.swift`: Design, Design.Album, Design.Artist, Design.Card, Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Lyrics, Design.Map, Design.NowPlaying, Design.Onboarding, Design.Page, Design.QueueTab, Design.Search, Design.Settings, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock
- `Core/Shared/Dissolve.swift`: Dissolve, Dissolve.Look
- `Core/Shared/ErrorNotice.swift`: ErrorNotice
- `Core/Shared/FavoriteSymbol.swift`: FavoriteSymbol
- `Core/Shared/HandIconSize.swift`: HandIconSize
- `Core/Shared/Hashing.swift`: Hashing, ModuleHash
- `Core/Shared/Hex.swift`: Sequence (extension)
- `Core/Shared/InitialLetter.swift`: InitialLetter
- `Core/Shared/LRUCache.swift`: LRUCache, LRUCache (extension), LRUCache.Eviction, LRUEntry (extension)
- `Core/Shared/ListeningRow.swift`: ListeningRow
- `Core/Shared/LoadingRing.swift`: LoadingRing, LoadingRing.Light, LoadingRing.Point, LoadingRing.Pose, LoadingRing.Transform
- `Core/Shared/NoteMorph.swift`: NoteMorph, NoteMorph.Outline
- `Core/Shared/Notice.swift`: Notice, Notice.StringInterpolation
- `Core/Shared/PagerPages.swift`: ListRowIDs, PagerPages
- `Core/Shared/Picture.swift`: Picture, PictureFit, PictureNest
- `Core/Shared/RectEdge.swift`: no types
- `Core/Shared/ShareText.swift`: ShareText
- `Core/Shared/SheetFit.swift`: SheetFit, SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Footer, SheetFit.Heights, SheetFit.Screen
- `Core/Shared/SongLength.swift`: SongLength
- `Core/Shared/SongSwipe.swift`: SongSwipe
- `Core/Shared/StoreLookup.swift`: CacheMisses, CacheMisses.Growth, StoreLookup
- `Core/Shared/ToastTop.swift`: ToastTop
- `Core/Shared/Unavailable.swift`: no types

## Types

### BarTrack (struct)

Declared: `Core/Shared/BarWatch.swift:39`

Used by 1 files: `Views/Onboarding/Tips.swift` 2

Uses: BarWatch, BarWatch.Fact

- `static let stillFrames` (Core/Shared/BarWatch.swift:40)
- `private(set) var still` (Core/Shared/BarWatch.swift:42)
- `mutating func keepsTicking(animating keys: [String], changed: Bool) -> Bool` (Core/Shared/BarWatch.swift:44)

### BarWatch (enum)

Declared: `Core/Shared/BarWatch.swift:3`

Used by 1 files: `Views/Onboarding/Tips.swift` 3

Uses: BarTrack

- `static let partDepth` (Core/Shared/BarWatch.swift:4)
- `static func isMove(_ key: String) -> Bool` (Core/Shared/BarWatch.swift:10)
- `static func isFollowed(_ key: String) -> Bool` (Core/Shared/BarWatch.swift:14)
- `static func views<View: AnyObject>(bar: View?, capsule: View?, tabBar: View?, parent: (View) -> View?, children: (View) -> [View]) -> [View]` (Core/Shared/BarWatch.swift:18)

### BarWatch.Fact (enum)

Declared: `Core/Shared/BarWatch.swift:6`

Used by 1 files: `Views/Onboarding/Tips.swift` 2

Uses: BarTrack

Cases: position, bounds, transform, opacity, hidden

### BottomStack (enum)

Declared: `Core/Shared/BottomStack.swift:3`

Used by 3 files: `Views/Onboarding/Tips.swift` 11, `Views/Shared/BarAccessory.swift` 6, `Views/Shared/UniversalButton.swift` 4

Uses: Design, Design.List, Design.Shared, Design.Space, PageDotsPlacement

- `static func shows(_ layers: [Layer]) -> Bool` (Core/Shared/BottomStack.swift:51)
- `static func barGlass(view: CGRect, capsule: CGRect?) -> CGRect` (Core/Shared/BottomStack.swift:55)
- `static func measuredGap(bar: CGRect, tabBar: CGRect) -> CGFloat?` (Core/Shared/BottomStack.swift:60)
- `static func rest(bar: CGRect, tabBar: CGRect, screen: CGRect) -> Rest?` (Core/Shared/BottomStack.swift:66)
- `static let unmeasuredGap: CGFloat` (Core/Shared/BottomStack.swift:71)
- `static func glass(parts: [CGRect], tabBar: CGRect) -> CGRect` (Core/Shared/BottomStack.swift:73)
- `static func lane(bar: CGRect, tabBar: CGRect, screen: CGRect, remembered: Rest?, tabGlass: CGRect = .null) -> Lane?` (Core/Shared/BottomStack.swift:81)
- `static func lane(live: Lane?, held: Lane?, holds: Bool) -> Lane?` (Core/Shared/BottomStack.swift:94)
- `static func insets(lane: Lane, page: CGRect) -> Insets?` (Core/Shared/BottomStack.swift:116)
- `static let unplacedRoom: CGFloat` (Core/Shared/BottomStack.swift:121)
- `static func room(insets: Insets?, accessoryHeight: CGFloat) -> CGFloat` (Core/Shared/BottomStack.swift:123)
- `static let sheetGap: CGFloat` (Core/Shared/BottomStack.swift:127)
- `static let unplaced` (Core/Shared/BottomStack.swift:128)
- `static func sheetInsets(box: CGRect, page: CGRect) -> Insets` (Core/Shared/BottomStack.swift:130)

### BottomStack.Insets (struct)

Declared: `Core/Shared/BottomStack.swift:10`

Used by 1 files: `Views/Shared/UniversalButton.swift` 1

Uses: BottomStack.Layer, BottomStack.Memory, BottomStack.Rest, BottomStack.ScrollRoom, Design, Design.List, Design.Shared, Design.Space, PageDotsPlacement

- `var leading: CGFloat` (Core/Shared/BottomStack.swift:11)
- `var trailing: CGFloat` (Core/Shared/BottomStack.swift:12)
- `var bottom: CGFloat` (Core/Shared/BottomStack.swift:13)

### BottomStack.Lane (struct)

Declared: `Core/Shared/BottomStack.swift:4`

Used by: not traced (another type has the same name).

Uses: BottomStack.Insets, BottomStack.Layer, BottomStack.Memory, BottomStack.Rest, BottomStack.ScrollRoom, Design, Design.List, Design.Shared, Design.Space, PageDotsPlacement

- `var minX: CGFloat` (Core/Shared/BottomStack.swift:5)
- `var maxX: CGFloat` (Core/Shared/BottomStack.swift:6)
- `var maxY: CGFloat` (Core/Shared/BottomStack.swift:7)

### BottomStack.Layer (struct)

Declared: `Core/Shared/BottomStack.swift:46`

Used by 1 files: `Views/Onboarding/Tips.swift` 3

Uses: BottomStack.Insets, BottomStack.Memory, BottomStack.Rest, BottomStack.ScrollRoom, Design, Design.List, Design.Shared, Design.Space, PageDotsPlacement

- `var hidden: Bool` (Core/Shared/BottomStack.swift:47)
- `var alpha: CGFloat` (Core/Shared/BottomStack.swift:48)

### BottomStack.Memory (struct)

Declared: `Core/Shared/BottomStack.swift:25`

Used by 1 files: `Views/Onboarding/Tips.swift` 1

Uses: BottomStack.Insets, BottomStack.Layer, BottomStack.Rest, BottomStack.ScrollRoom, Design, Design.List, Design.Shared, Design.Space, PageDotsPlacement

- `init(saved: Data?, save: (Data) -> Void)` (Core/Shared/BottomStack.swift:29)
- `func rest(width: CGFloat) -> Rest?` (Core/Shared/BottomStack.swift:34)
- `mutating func see(_ seen: Rest?)` (Core/Shared/BottomStack.swift:38)

### BottomStack.Rest (struct)

Declared: `Core/Shared/BottomStack.swift:16`

Used by: no other file.

Uses: BottomStack.Insets, BottomStack.Layer, BottomStack.Memory, BottomStack.ScrollRoom, Design, Design.List, Design.Shared, Design.Space, PageDotsPlacement

- `var minX: CGFloat` (Core/Shared/BottomStack.swift:17)
- `var maxX: CGFloat` (Core/Shared/BottomStack.swift:18)
- `var gap: CGFloat` (Core/Shared/BottomStack.swift:19)
- `var screenWidth: CGFloat` (Core/Shared/BottomStack.swift:20)
- `var floats: Bool` (Core/Shared/BottomStack.swift:22)

### BottomStack.ScrollRoom (struct)

Declared: `Core/Shared/BottomStack.swift:103`

Used by 2 files: `Views/Shared/BarAccessory.swift` 1, `Views/Shared/UniversalButton.swift` 1

Uses: BottomStack.Insets, BottomStack.Layer, BottomStack.Memory, BottomStack.Rest, Design, Design.List, Design.Shared, Design.Space, PageDotsPlacement

- `mutating func room(wanted: CGFloat, pageHeight: CGFloat) -> CGFloat` (Core/Shared/BottomStack.swift:107)

### BoundedIntake (struct)

Declared: `Core/Shared/BoundedIntake.swift:3`

Used by 2 files: `Backend/Support/BoundedFetch.swift` 5, `Core/Artwork/ArtworkLimits.swift` 5

- `let limit: Int` (Core/Shared/BoundedIntake.swift:4)
- `let onlyTooBigRefused: Bool` (Core/Shared/BoundedIntake.swift:5)
- `let within: TimeInterval?` (Core/Shared/BoundedIntake.swift:6)
- `let began: TimeInterval` (Core/Shared/BoundedIntake.swift:7)
- `init(limit: Int, onlyTooBigRefused: Bool = false, within: TimeInterval? = nil, from began: TimeInterval = 0)` (Core/Shared/BoundedIntake.swift:13)
- `mutating func start(status: Int?, expected: Int64, at now: TimeInterval? = nil) -> Bool` (Core/Shared/BoundedIntake.swift:25)
- `mutating func add(_ chunk: Data, at now: TimeInterval? = nil) -> Bool` (Core/Shared/BoundedIntake.swift:38)
- `mutating func finish(failed: Bool, cancelled: Bool = false, timedOut: Bool = false) -> Outcome` (Core/Shared/BoundedIntake.swift:54)
- `static func isServerError(status: Int?) -> Bool` (Core/Shared/BoundedIntake.swift:80)
- `static func isGoodAnswer(status: Int?) -> Bool` (Core/Shared/BoundedIntake.swift:85)
- `static func fits(expected: Int64, limit: Int) -> Bool` (Core/Shared/BoundedIntake.swift:90)
- `static func isWebAddress(_ url: URL?) -> Bool` (Core/Shared/BoundedIntake.swift:94)

### BoundedIntake.Outcome (enum)

Declared: `Core/Shared/BoundedIntake.swift:67`

Used by: not traced (another type has the same name).

Cases: data, refused, failed

- `var data: Data?` (Core/Shared/BoundedIntake.swift:72)
- `var isWorthRetrying: Bool` (Core/Shared/BoundedIntake.swift:77)

### CacheMisses (struct)

Declared: `Core/Shared/StoreLookup.swift:16`

Used by 11 files: `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 3, `Backend/Artwork/NowPlayingArtwork.swift` 1, `Backend/Clean/CleanJobs.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 1, `Backend/Library/CoverColors.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Lyrics/LyricLockScreenService.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 2, `Backend/Search/AlbumFactsStore.swift` 2, `Backend/Search/SearchProvider.swift` 2

Uses: StoreLookup

- `static let firstWait: TimeInterval` (Core/Shared/StoreLookup.swift:22)
- `static let longestWait: TimeInterval` (Core/Shared/StoreLookup.swift:23)
- `let firstWait: TimeInterval` (Core/Shared/StoreLookup.swift:25)
- `let longestWait: TimeInterval` (Core/Shared/StoreLookup.swift:26)
- `let growth: Growth` (Core/Shared/StoreLookup.swift:27)
- `let freeMisses: Int` (Core/Shared/StoreLookup.swift:28)
- `let startsOverAfterWait: Bool` (Core/Shared/StoreLookup.swift:29)
- `let limit: Int?` (Core/Shared/StoreLookup.swift:30)
- `init(firstWait: TimeInterval = CacheMisses.firstWait, longestWait: TimeInterval = CacheMisses.longestWait, growth: Growth = .doubling, freeMisses: Int = 0, startsOverAfterWait: Bool = false, limit: Int? = nil)` (Core/Shared/StoreLookup.swift:33)
- `static func flat(_ wait: TimeInterval, after freeMisses: Int = 0, startsOver: Bool = false, limit: Int? = nil) -> CacheMisses` (Core/Shared/StoreLookup.swift:47)
- `static let untilForgotten` (Core/Shared/StoreLookup.swift:52)
- `func mayTry(_ key: String, now: Date) -> Bool` (Core/Shared/StoreLookup.swift:54)
- `func count(_ key: String) -> Int` (Core/Shared/StoreLookup.swift:59)
- `mutating func missed(_ key: String, now: Date)` (Core/Shared/StoreLookup.swift:63)
- `mutating func found(_ key: String)` (Core/Shared/StoreLookup.swift:75)
- `mutating func forgetAll()` (Core/Shared/StoreLookup.swift:79)
- `func wait(after count: Int) -> TimeInterval` (Core/Shared/StoreLookup.swift:83)

### CacheMisses.Growth (enum)

Declared: `Core/Shared/StoreLookup.swift:17`

Used by: no other file.

Uses: StoreLookup

Cases: doubling, flat

### ChatGap (enum)

Declared: `Core/Shared/ChatGap.swift:3`

Used by 1 files: `Views/Social/SocialChatPage.swift` 1

- `static func above(fromMe: Bool, after previous: Bool?, gap: CGFloat) -> CGFloat` (Core/Shared/ChatGap.swift:4)

### ClipHold (struct)

Declared: `Core/Shared/ClipHold.swift:3`

Used by 1 files: `Views/Album/AlbumActionRow.swift` 1

Uses: ClipRelease, PlanState.Held

- `init(clips: ReferenceWritableKeyPath<View, Bool>, parent: (View) -> View?, isCell: (View) -> Bool)` (Core/Shared/ClipHold.swift:14)
- `mutating func unclip(from start: View?) -> [View]` (Core/Shared/ClipHold.swift:20)
- `mutating func moved(inWindow: Bool, from start: View?) -> [View]` (Core/Shared/ClipHold.swift:30)
- `mutating func putBack()` (Core/Shared/ClipHold.swift:36)

### ClipRelease (struct)

Declared: `Core/Shared/ClipRelease.swift:3`

Used by 1 files: `Core/Shared/ClipHold.swift` 3

- `private(set) var released: [ID]` (Core/Shared/ClipRelease.swift:10)
- `mutating func release(up chain: [Link]) -> [ID]` (Core/Shared/ClipRelease.swift:12)
- `static func chain<View>(from start: View?, parent: (View) -> View?) -> [View]` (Core/Shared/ClipRelease.swift:19)
- `mutating func release<View>(up chain: [View], link: (View) -> Link, unclip: (View) -> Void) -> [View]` (Core/Shared/ClipRelease.swift:29)
- `mutating func putBack<View>(_ held: [View], id: (View) -> ID, clip: (View) -> Void)` (Core/Shared/ClipRelease.swift:37)
- `mutating func restore() -> [ID]` (Core/Shared/ClipRelease.swift:42)

### ClipRelease.Link (struct)

Declared: `Core/Shared/ClipRelease.swift:4`

Used by: not traced (another type has the same name).

- `let id: ID` (Core/Shared/ClipRelease.swift:5)
- `let clips: Bool` (Core/Shared/ClipRelease.swift:6)
- `let isCell: Bool` (Core/Shared/ClipRelease.swift:7)

### Design (enum)

Declared: `Core/Shared/Design.swift:3`

Used by 145 files: `Backend/Artwork/NowPlayingArtwork.swift` 1, `Core/Library/PageDotsPlacement.swift` 2, `Core/NowPlaying/NowPlayingPlacement.swift` 6, `Core/NowPlaying/WaveformBars.swift` 3, `Core/Shared/BottomStack.swift` 8, `Core/Shared/HandIconSize.swift` 3, `Core/Shared/InitialLetter.swift` 1, `Core/Shared/Picture.swift` 13, `Debug/CornersView.swift` 6, `Debug/EdgeGlassPick.swift` 3, `Debug/NoteRingSections.swift` 1, `Views/Album/AlbumActionMenu.swift` 14, `Views/Album/AlbumActionRow.swift` 15, `Views/Album/AlbumBackdrop.swift` 2, `Views/Album/AlbumDetailPieces.swift` 19, `Views/Album/AlbumDetailView+Artists.swift` 3, `Views/Album/AlbumDetailView+Duplicates.swift` 3, `Views/Album/AlbumDetailView+Footer.swift` 14, `Views/Album/AlbumDetailView+Header.swift` 13, `Views/Album/AlbumDetailView+LightPage.swift` 3, `Views/Album/AlbumDetailView+Popular.swift` 9, `Views/Album/AlbumDetailView+Row.swift` 2, `Views/Album/AlbumDetailView+RowMenu.swift` 4, `Views/Album/AlbumDetailView+Sections.swift` 7, `Views/Album/AlbumDetailView+SongList.swift` 7, `Views/Album/AlbumDetailView+Subtitle.swift` 9, `Views/Album/AlbumDetailView+Wheel.swift` 3, `Views/Album/AlbumEditPanel.swift` 6, `Views/Album/AlbumEditPieces.swift` 4, `Views/Album/AlbumLight.swift` 3, `Views/Album/AlbumMergerView.swift` 6, `Views/Album/AlbumRowDownloads.swift` 9, `Views/Album/AlbumSongRow.swift` 31, `Views/Album/LocalAlbumView.swift` 6, `Views/Album/SongVideoSwitch.swift` 4, `Views/Album/TagEditorPopoverView.swift` 3, `Views/Artist/AppleSeeAllViews.swift` 23, `Views/Artist/ArtistSectionHeader.swift` 4, `Views/Artist/OnlineArtistView+About.swift` 12, `Views/Artist/OnlineArtistView+Albums.swift` 24, `Views/Artist/OnlineArtistView+Header.swift` 26, `Views/Artist/OnlineArtistView+Similar.swift` 10, `Views/Artist/OnlineArtistView+TopSongs.swift` 13, `Views/Artist/OnlineArtistView+Videos.swift` 21, `Views/Create/CreateView.swift` 40, `Views/Create/NewPasswordSheet.swift` 10, `Views/History/HistoryMapPieces.swift` 32, `Views/History/HistoryMapView.swift` 3, `Views/History/HistorySessionPlays.swift` 17, `Views/History/SessionDetailView.swift` 4, `Views/History/SessionsHeader.swift` 1, `Views/Library/FavoritesView.swift` 5, `Views/Library/LibraryHome.swift` 9, `Views/Library/LibraryListsView.swift` 9, `Views/Library/LibraryView.swift` 15, `Views/Library/LocalArtistCatalogView.swift` 34, `Views/Library/PinHistoryView.swift` 11, `Views/Library/PlaylistsView.swift` 24, `Views/Lyrics/AttachLyricsSheet.swift` 7, `Views/Lyrics/LyricsPane.swift` 29, `Views/Lyrics/LyricsPopovers.swift` 10, `Views/NowPlaying/CleanSongSheet.swift` 12, `Views/NowPlaying/GlassMorph.swift` 2, `Views/NowPlaying/ListFadeMask.swift` 2, `Views/NowPlaying/MarqueeText.swift` 1, `Views/NowPlaying/NativeBackdrop.swift` 1, `Views/NowPlaying/NativeMorphDriver.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 11, `Views/NowPlaying/NowPlayingProgressBars.swift` 19, `Views/NowPlaying/NowPlayingView+Art.swift` 7, `Views/NowPlaying/NowPlayingView+ArtFlight.swift` 2, `Views/NowPlaying/NowPlayingView+BottomRow.swift` 21, `Views/NowPlaying/NowPlayingView+DragBar.swift` 4, `Views/NowPlaying/NowPlayingView+Layout.swift` 8, `Views/NowPlaying/NowPlayingView+Title.swift` 16, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 4, `Views/NowPlaying/NowPlayingView+Transport.swift` 13, `Views/NowPlaying/NowPlayingView+Volume.swift` 11, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 5, `Views/NowPlaying/PopupBar.swift` 5, `Views/NowPlaying/PopupTransition+Morph.swift` 1, `Views/NowPlaying/PressStyles.swift` 2, `Views/NowPlaying/QueueListView.swift` 40, `Views/NowPlaying/SongCommentsViews.swift` 72, `Views/NowPlaying/TrackDestination.swift` 2, `Views/NowPlaying/TrackInfoPopoverView.swift` 3, `Views/NowPlaying/UpNextList.swift` 26, `Views/Onboarding/OnboardingView.swift` 46, `Views/Onboarding/Tips.swift` 8, `Views/Onboarding/Tour.swift` 17, `Views/QueueTab/DuplicatesView.swift` 14, `Views/QueueTab/QueueFileRows.swift` 3, `Views/QueueTab/QueueTabView.swift` 10, `Views/Search/SearchView+FeatureRow.swift` 7, `Views/Search/SearchView+Genres.swift` 10, `Views/Search/SearchView+Lyrics.swift` 3, `Views/Search/SearchView+Recents.swift` 2, `Views/Search/SearchView+ResultsList.swift` 1, `Views/Search/SearchView+Rows.swift` 16, `Views/Search/SearchView.swift` 4, `Views/Settings/ArtworkManagerView.swift` 11, `Views/Settings/BackendSettingsView.swift` 4, `Views/Settings/DirectoryListingView.swift` 2, `Views/Settings/ExportifyImportView.swift` 7, `Views/Settings/ImportLibraryView.swift` 3, `Views/Settings/LegalView.swift` 2, `Views/Settings/ModuleReviewSheet.swift` 4, `Views/Settings/ModulesView.swift` 10, `Views/Settings/RoadmapView.swift` 1, `Views/Settings/SettingRow.swift` 3, `Views/Settings/TrimManagerView.swift` 3, `Views/Settings/UnlockSheet.swift` 33, `Views/Shared/ArrowPopover.swift` 9, `Views/Shared/ArtworkView.swift` 9, `Views/Shared/BackroomWatermark.swift` 1, `Views/Shared/ExplicitBadge.swift` 2, `Views/Shared/LoadingRingView.swift` 9, `Views/Shared/MessageBar.swift` 5, `Views/Shared/PictureCardLooks.swift` 30, `Views/Shared/SheetHeights.swift` 1, `Views/Shared/SongPages.swift` 2, `Views/Shared/StatsLook.swift` 16, `Views/Shared/SwipeDeckCard.swift` 3, `Views/Shared/SwipePager.swift` 2, `Views/Shared/Toast.swift` 9, `Views/Shared/ToolbarChrome.swift` 17, `Views/Shared/UniversalButton.swift` 5, `Views/Social/CommentNoticeRows.swift` 6, `Views/Social/InboxNoticeRows.swift` 6, `Views/Social/SocialChatPage.swift` 12, `Views/Social/SocialInbox.swift` 17, `Views/Social/SocialPictureOpen.swift` 1, `Views/Social/SocialProfile.swift` 54, `Views/Social/SocialProfileCode.swift` 14, `Views/Social/SocialRecapReveal.swift` 28, `Views/Social/SocialSchoolSearch.swift` 4, `Views/Social/SocialSettings.swift` 2, `Views/Social/SocialView.swift` 11, `Views/Social/SongShareSheet.swift` 31, `Views/Stats/RadioView.swift` 63, `Views/Stats/StatsGraph.swift` 13, `Views/Stats/StatsPageDots.swift` 7, `Views/Trackers/ArtistCatalogView.swift` 62, `Views/Trackers/HomeExploreView.swift` 11

### Design.Album (enum)

Declared: `Core/Shared/Design.swift:65`

Used by: not traced (another type has the same name).

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let listBottomRoom: CGFloat` (Core/Shared/Design.swift:66)
- `static let actionCircle: CGFloat` (Core/Shared/Design.swift:67)
- `static let actionCircleGlyph: CGFloat` (Core/Shared/Design.swift:68)
- `static let actionPillFont: CGFloat` (Core/Shared/Design.swift:69)
- `static let actionPillHeight: CGFloat` (Core/Shared/Design.swift:70)
- `static let actionPillWidth: CGFloat` (Core/Shared/Design.swift:71)
- `static let actionRowSpacing: CGFloat` (Core/Shared/Design.swift:72)
- `static let actionsTop: CGFloat` (Core/Shared/Design.swift:73)
- `static let actionWheelHeight: CGFloat` (Core/Shared/Design.swift:74)
- `static let albumScrollContentTop: CGFloat` (Core/Shared/Design.swift:75)
- `static let artistsPopoverRowGap: CGFloat` (Core/Shared/Design.swift:76)
- `static let backdropCanvasSide: CGFloat` (Core/Shared/Design.swift:77)
- `static let coverEditPillCorner: CGFloat` (Core/Shared/Design.swift:78)
- `static let coverEditPillPadX: CGFloat` (Core/Shared/Design.swift:79)
- `static let coverEditPillPadY: CGFloat` (Core/Shared/Design.swift:80)
- `static let descriptionFadeWidth: CGFloat` (Core/Shared/Design.swift:81)
- `static let descriptionFont: CGFloat` (Core/Shared/Design.swift:82)
- `static let descriptionLineSpacing: CGFloat` (Core/Shared/Design.swift:83)
- `static let descriptionMoreBottomPad: CGFloat` (Core/Shared/Design.swift:84)
- `static let descriptionMoreRowHeight: CGFloat` (Core/Shared/Design.swift:85)
- `static let descriptionPopoverMaxHeight: CGFloat` (Core/Shared/Design.swift:86)
- `static let descriptionPopoverWidth: CGFloat` (Core/Shared/Design.swift:87)
- `static let descriptionTop: CGFloat` (Core/Shared/Design.swift:88)
- `static let discHeaderBottom: CGFloat` (Core/Shared/Design.swift:89)
- `static let discHeaderHeight: CGFloat` (Core/Shared/Design.swift:90)
- `static let discHeaderTop: CGFloat` (Core/Shared/Design.swift:91)
- `static let dividerActiveNumberTop: CGFloat` (Core/Shared/Design.swift:92)
- `static let dividerBadgeGap: CGFloat` (Core/Shared/Design.swift:93)
- `static let dividerBottomPadNoSubtitle: CGFloat` (Core/Shared/Design.swift:94)
- `static let dividerBottomPadSubtitle: CGFloat` (Core/Shared/Design.swift:95)
- `static let dividerLeadingInset: CGFloat` (Core/Shared/Design.swift:96)
- `static let dividerNumberFontSize: CGFloat` (Core/Shared/Design.swift:97)
- `static let dividerNumberGap: CGFloat` (Core/Shared/Design.swift:98)
- `static let dividerNumberTop: CGFloat` (Core/Shared/Design.swift:99)
- `static let dividerNumberWidth: CGFloat` (Core/Shared/Design.swift:100)
- `static let dividerSubtitleGap: CGFloat` (Core/Shared/Design.swift:101)
- `static let dividerTopPadNoSubtitle: CGFloat` (Core/Shared/Design.swift:102)
- `static let dividerTopPadSubtitle: CGFloat` (Core/Shared/Design.swift:103)
- `static let dockFlyerSide: CGFloat` (Core/Shared/Design.swift:104)
- `static let downloadControlMark: CGFloat` (Core/Shared/Design.swift:105)
- `static let downloadControlMarkCorner: CGFloat` (Core/Shared/Design.swift:106)
- `static let downloadControlRing: CGFloat` (Core/Shared/Design.swift:107)
- `static let downloadedDisc: CGFloat` (Core/Shared/Design.swift:108)
- `static let downloadedDiscGlyph: CGFloat` (Core/Shared/Design.swift:109)
- `static let downloadGlyphSize: CGFloat` (Core/Shared/Design.swift:110)
- `static let editDotLift: CGFloat` (Core/Shared/Design.swift:111)
- `static let editDotSide: CGFloat` (Core/Shared/Design.swift:112)
- `static let equalizerBarCorner: CGFloat` (Core/Shared/Design.swift:113)
- `static let equalizerBarGap: CGFloat` (Core/Shared/Design.swift:114)
- `static let equalizerBarWidth: CGFloat` (Core/Shared/Design.swift:115)
- `static let equalizerHeight: CGFloat` (Core/Shared/Design.swift:116)
- `static let equalizerRestHeight: CGFloat` (Core/Shared/Design.swift:117)
- `static let equalizerStillHeight: CGFloat` (Core/Shared/Design.swift:118)
- `static let equalizerWidth: CGFloat` (Core/Shared/Design.swift:119)
- `static let genreLineBadgeGap: CGFloat` (Core/Shared/Design.swift:120)
- `static let genreLineBottom: CGFloat` (Core/Shared/Design.swift:121)
- `static let genreLineFont: CGFloat` (Core/Shared/Design.swift:122)
- `static let genreLineHeight: CGFloat` (Core/Shared/Design.swift:123)
- `static let genreLineLosslessGap: CGFloat` (Core/Shared/Design.swift:124)
- `static let genreLineMetricsSpacing: CGFloat` (Core/Shared/Design.swift:125)
- `static let genreLineTop: CGFloat` (Core/Shared/Design.swift:126)
- `static let headerArtistFont: CGFloat` (Core/Shared/Design.swift:127)
- `static let headerArtistHeight: CGFloat` (Core/Shared/Design.swift:128)
- `static let headerArtistTop: CGFloat` (Core/Shared/Design.swift:129)
- `static let headerBottomPad: CGFloat` (Core/Shared/Design.swift:130)
- `static let tallTitleBlock: CGFloat` (Core/Shared/Design.swift:131)
- `static let tallScrimOpacity: CGFloat` (Core/Shared/Design.swift:132)
- `static let tallTitleBottom: CGFloat` (Core/Shared/Design.swift:133)
- `static let headerDividerTop: CGFloat` (Core/Shared/Design.swift:134)
- `static let headerMetadataHeight: CGFloat` (Core/Shared/Design.swift:135)
- `static let headerMetadataTop: CGFloat` (Core/Shared/Design.swift:136)
- `static let headerTitleTop: CGFloat` (Core/Shared/Design.swift:137)
- `static let losslessGlyphInkHeight: CGFloat` (Core/Shared/Design.swift:138)
- `static let losslessGlyphInkWidth: CGFloat` (Core/Shared/Design.swift:139)
- `static let popoverMaxHeight: CGFloat` (Core/Shared/Design.swift:140)
- `static let popoverWidth: CGFloat` (Core/Shared/Design.swift:141)
- `static let relatedRailArtSide: CGFloat` (Core/Shared/Design.swift:142)
- `static let relatedRailTop: CGFloat` (Core/Shared/Design.swift:143)
- `static let relatedRowTop: CGFloat` (Core/Shared/Design.swift:144)
- `static let rowPitch: CGFloat` (Core/Shared/Design.swift:145)
- `static let ruleLeading: CGFloat` (Core/Shared/Design.swift:146)
- `static let ruleTrailing: CGFloat` (Core/Shared/Design.swift:147)
- `static let songDuplicateBottomPadding: CGFloat` (Core/Shared/Design.swift:148)
- `static let songDuplicateSpacing: CGFloat` (Core/Shared/Design.swift:149)
- `static let songFooterFontSize: CGFloat` (Core/Shared/Design.swift:150)
- `static let songFooterHeight: CGFloat` (Core/Shared/Design.swift:151)
- `static let songFooterLeadingInset: CGFloat` (Core/Shared/Design.swift:152)
- `static let songFooterTopPad: CGFloat` (Core/Shared/Design.swift:153)
- `static let tagEditorHeight: CGFloat` (Core/Shared/Design.swift:154)
- `static let tagEditorWidth: CGFloat` (Core/Shared/Design.swift:155)
- `static let trackTitleFontSize: CGFloat` (Core/Shared/Design.swift:156)
- `static let tvCapsuleHeight: CGFloat` (Core/Shared/Design.swift:157)
- `static let tvCapsuleWidth: CGFloat` (Core/Shared/Design.swift:158)
- `static let videoSwitchButtonWidth: CGFloat` (Core/Shared/Design.swift:159)

### Design.Artist (enum)

Declared: `Core/Shared/Design.swift:162`

Used by: not traced (another type has the same name).

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let avatarSide: CGFloat` (Core/Shared/Design.swift:163)
- `static let avatarTop: CGFloat` (Core/Shared/Design.swift:164)
- `static let cardWidth: CGFloat` (Core/Shared/Design.swift:165)
- `static let circleCardWidth: CGFloat` (Core/Shared/Design.swift:166)
- `static let heroHeight: CGFloat` (Core/Shared/Design.swift:167)
- `static let heroNameSize: CGFloat` (Core/Shared/Design.swift:168)
- `static let heroTitleBottom: CGFloat` (Core/Shared/Design.swift:169)
- `static let heroTitleInset: CGFloat` (Core/Shared/Design.swift:170)
- `static let heroTopBleed: CGFloat` (Core/Shared/Design.swift:171)
- `static let latestReleaseTop: CGFloat` (Core/Shared/Design.swift:172)
- `static let logoBoxHeight: CGFloat` (Core/Shared/Design.swift:173)
- `static let logoHeight: CGFloat` (Core/Shared/Design.swift:174)
- `static let logoMaxWidth: CGFloat` (Core/Shared/Design.swift:175)
- `static let playButtonBottom: CGFloat` (Core/Shared/Design.swift:176)
- `static let seeAllChevronSize: CGFloat` (Core/Shared/Design.swift:177)
- `static let songBadgeGap: CGFloat` (Core/Shared/Design.swift:178)
- `static let topSongsDividerInset: CGFloat` (Core/Shared/Design.swift:179)
- `static let videoArtHeight: CGFloat` (Core/Shared/Design.swift:180)

### Design.Card (enum)

Declared: `Core/Shared/Design.swift:39`

Used by: not traced (another type has the same name).

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let chipArt: CGFloat` (Core/Shared/Design.swift:40)
- `static let recapArt: CGFloat` (Core/Shared/Design.swift:41)
- `static let rowArt: CGFloat` (Core/Shared/Design.swift:42)

### Design.Control (enum)

Declared: `Core/Shared/Design.swift:18`

Used by 26 files: `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/AlbumDetailView+Duplicates.swift` 2, `Views/Album/AlbumDetailView+Header.swift` 2, `Views/Album/AlbumDetailView+Popular.swift` 2, `Views/Album/AlbumDetailView+RowMenu.swift` 2, `Views/Album/LocalAlbumView.swift` 5, `Views/Album/SongVideoSwitch.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 2, `Views/Artist/OnlineArtistView+TopSongs.swift` 2, `Views/History/HistorySessionPlays.swift` 2, `Views/Library/LibraryHome.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/PinHistoryView.swift` 2, `Views/NowPlaying/NativeNowPlaying.swift` 4, `Views/NowPlaying/NowPlayingProgressBars.swift` 1, `Views/NowPlaying/NowPlayingView+BottomRow.swift` 6, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 2, `Views/NowPlaying/PlaybackMenuContent.swift` 3, `Views/NowPlaying/PopupBar.swift` 4, `Views/NowPlaying/QueueListView.swift` 2, `Views/NowPlaying/SongCommentsViews.swift` 7, `Views/Search/SearchView+Rows.swift` 6, `Views/Shared/MessageBar.swift` 1, `Views/Shared/ToolbarChrome.swift` 1, `Views/Social/SocialProfileCode.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let tap: CGFloat` (Core/Shared/Design.swift:19)
- `static let small: CGFloat` (Core/Shared/Design.swift:20)

### Design.Corner (enum)

Declared: `Core/Shared/Design.swift:45`

Used by 6 files: `Views/Create/CreateView.swift` 3, `Views/History/HistoryMapPieces.swift` 1, `Views/Library/PlaylistsView.swift` 1, `Views/NowPlaying/SongCommentsViews.swift` 2, `Views/NowPlaying/UpNextList.swift` 1, `Views/Search/SearchView+Genres.swift` 3

Uses: Design.Control, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let small: CGFloat` (Core/Shared/Design.swift:46)
- `static let medium: CGFloat` (Core/Shared/Design.swift:47)
- `static let large: CGFloat` (Core/Shared/Design.swift:48)
- `static let card: CGFloat` (Core/Shared/Design.swift:49)

### Design.Create (enum)

Declared: `Core/Shared/Design.swift:183`

Used by 2 files: `Views/Create/CreateView.swift` 18, `Views/Create/NewPasswordSheet.swift` 5

Uses: Design.Control, Design.Corner, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let artMarqueeSide: CGFloat` (Core/Shared/Design.swift:184)
- `static let cardPadding: CGFloat` (Core/Shared/Design.swift:185)
- `static let codeBoxHeight: CGFloat` (Core/Shared/Design.swift:186)
- `static let dropsSide: CGFloat` (Core/Shared/Design.swift:187)
- `static let dropsTop: CGFloat` (Core/Shared/Design.swift:188)
- `static let dropTileBottom: CGFloat` (Core/Shared/Design.swift:189)
- `static let dropTileSize: CGFloat` (Core/Shared/Design.swift:190)
- `static let pillHeight: CGFloat` (Core/Shared/Design.swift:191)
- `static let pillLeading: CGFloat` (Core/Shared/Design.swift:192)
- `static let pillTrailing: CGFloat` (Core/Shared/Design.swift:193)
- `static let sendArrowSize: CGFloat` (Core/Shared/Design.swift:194)
- `static let signInGap: CGFloat` (Core/Shared/Design.swift:195)
- `static let signInTextBottom: CGFloat` (Core/Shared/Design.swift:196)

### Design.Library (enum)

Declared: `Core/Shared/Design.swift:199`

Used by 6 files: `Core/Library/PageDotsPlacement.swift` 1, `Views/Library/FavoritesView.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LibraryView.swift` 12, `Views/Library/LocalArtistCatalogView.swift` 14, `Views/Library/PlaylistsView.swift` 11

Uses: Design.Control, Design.Corner, Design.Create, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let homeFadeTrigger: CGFloat` (Core/Shared/Design.swift:200)
- `static let addPlaylistArt: CGFloat` (Core/Shared/Design.swift:201)
- `static let addPlaylistRowGap: CGFloat` (Core/Shared/Design.swift:202)
- `static let albumCellLabelTop: CGFloat` (Core/Shared/Design.swift:203)
- `static let artistMenuIcon: CGFloat` (Core/Shared/Design.swift:204)
- `static let artistMenuTrailing: CGFloat` (Core/Shared/Design.swift:205)
- `static let artistTabHPad: CGFloat` (Core/Shared/Design.swift:206)
- `static let artistTabVPad: CGFloat` (Core/Shared/Design.swift:207)
- `static let artistTrackBottom: CGFloat` (Core/Shared/Design.swift:208)
- `static let artistTrackGap: CGFloat` (Core/Shared/Design.swift:209)
- `static let artistTrackNumberWidth: CGFloat` (Core/Shared/Design.swift:210)
- `static let artistTrackRuleLeading: CGFloat` (Core/Shared/Design.swift:211)
- `static let artistTrackTop: CGFloat` (Core/Shared/Design.swift:212)
- `static let artistTrackTrailing: CGFloat` (Core/Shared/Design.swift:213)
- `static let artistTrackTrailingPad: CGFloat` (Core/Shared/Design.swift:214)
- `static let emptyAlbumsIcon: CGFloat` (Core/Shared/Design.swift:215)
- `static let emptyButtonHeight: CGFloat` (Core/Shared/Design.swift:216)
- `static let emptyButtonsTop: CGFloat` (Core/Shared/Design.swift:217)
- `static let emptyButtonWidth: CGFloat` (Core/Shared/Design.swift:218)
- `static let emptyStateTop: CGFloat` (Core/Shared/Design.swift:219)
- `static let eraCoverSide: CGFloat` (Core/Shared/Design.swift:220)
- `static let favoritesEmptyIcon: CGFloat` (Core/Shared/Design.swift:221)
- `static let favoritesEmptyInset: CGFloat` (Core/Shared/Design.swift:222)
- `static let importButtonGap: CGFloat` (Core/Shared/Design.swift:223)
- `static let newPlaylistIcon: CGFloat` (Core/Shared/Design.swift:224)
- `static let pageDotsPillHeight: CGFloat` (Core/Shared/Design.swift:225)
- `static let playlistsSide: CGFloat` (Core/Shared/Design.swift:226)
- `static let playlistsTop: CGFloat` (Core/Shared/Design.swift:227)
- `static let playlistTileBottom: CGFloat` (Core/Shared/Design.swift:228)
- `static let playlistTileSide: CGFloat` (Core/Shared/Design.swift:229)
- `static let yearIndexFont: CGFloat` (Core/Shared/Design.swift:230)
- `static let yearIndexRowHeight: CGFloat` (Core/Shared/Design.swift:231)

### Design.Line (enum)

Declared: `Core/Shared/Design.swift:23`

Used by 8 files: `Backend/Artwork/LyricClipRenderer.swift` 9, `Backend/Artwork/LyricVideoStore.swift` 2, `Views/Album/AlbumDetailView+LightPage.swift` 1, `Views/Album/AlbumDetailView+Popular.swift` 1, `Views/Album/AlbumDetailView+SongList.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 3

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let hairline: CGFloat` (Core/Shared/Design.swift:24)

### Design.List (enum)

Declared: `Core/Shared/Design.swift:11`

Used by 29 files: `Core/Shared/BottomStack.swift` 2, `Core/Shared/Picture.swift` 2, `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumDetailView+SongList.swift` 1, `Views/Album/AlbumMergerView.swift` 1, `Views/Artist/ArtistShelves.swift` 1, `Views/Create/CreateView.swift` 1, `Views/History/HistoryMapPieces.swift` 1, `Views/History/LibraryChangesView.swift` 2, `Views/History/PlaylistHistoryView.swift` 2, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryListsView.swift` 2, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/PlaylistsView.swift` 1, `Views/NowPlaying/TrackInfoPopoverView.swift` 1, `Views/QueueTab/DuplicatesView.swift` 1, `Views/Search/SearchView+ResultsList.swift` 1, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/ArtworkManagerView.swift` 1, `Views/Settings/DirectoryListingView.swift` 1, `Views/Settings/ExportifyImportView.swift` 1, `Views/Settings/LegalView.swift` 1, `Views/Settings/ModulesView.swift` 1, `Views/Settings/RoadmapView.swift` 1, `Views/Settings/TrimManagerView.swift` 1, `Views/Shared/ArtworkView.swift` 1, `Views/Shared/UniversalButton.swift` 1, `Views/Social/SocialProfile.swift` 2, `Views/Social/SocialSchoolSearch.swift` 1

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let side: CGFloat` (Core/Shared/Design.swift:12)
- `static let boxGap: CGFloat` (Core/Shared/Design.swift:13)
- `static let rowInset: CGFloat` (Core/Shared/Design.swift:14)
- `static let boxCorner: CGFloat` (Core/Shared/Design.swift:15)

### Design.Lyrics (enum)

Declared: `Core/Shared/Design.swift:234`

Used by: not traced (another type has the same name).

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let attachLyricsEditorMinHeight: CGFloat` (Core/Shared/Design.swift:235)
- `static let lyricOffsetValueSize: CGFloat` (Core/Shared/Design.swift:236)
- `static let lyricsAnchorSide: CGFloat` (Core/Shared/Design.swift:237)
- `static let lyricsAttachLabelSize: CGFloat` (Core/Shared/Design.swift:238)
- `static let lyricsAttachPadY: CGFloat` (Core/Shared/Design.swift:239)
- `static let lyricsEmptyGap: CGFloat` (Core/Shared/Design.swift:240)
- `static let lyricsEmptyTop: CGFloat` (Core/Shared/Design.swift:241)
- `static let lyricsLineFontSize: CGFloat` (Core/Shared/Design.swift:242)
- `static let lyricsLinesBottom: CGFloat` (Core/Shared/Design.swift:243)
- `static let lyricsLinesTop: CGFloat` (Core/Shared/Design.swift:244)
- `static let lyricsOffsetButtonHeight: CGFloat` (Core/Shared/Design.swift:245)
- `static let lyricsSideInset: CGFloat` (Core/Shared/Design.swift:246)
- `static let lyricsSlotHeight: CGFloat` (Core/Shared/Design.swift:247)
- `static let lyricsSubheadHeight: CGFloat` (Core/Shared/Design.swift:248)
- `static let lyricsSubheadTop: CGFloat` (Core/Shared/Design.swift:249)
- `static let meaningLineSpacing: CGFloat` (Core/Shared/Design.swift:250)
- `static let popoverScrollEnd: CGFloat` (Core/Shared/Design.swift:251)

### Design.Map (enum)

Declared: `Core/Shared/Design.swift:254`

Used by 3 files: `Views/History/HistoryMapPieces.swift` 20, `Views/History/HistoryMapView.swift` 4, `Views/Shared/PictureCardLooks.swift` 1

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let barCorner: CGFloat` (Core/Shared/Design.swift:255)
- `static let barKnobRestShare: CGFloat` (Core/Shared/Design.swift:256)
- `static let barKnobSlot: CGFloat` (Core/Shared/Design.swift:257)
- `static let barMarkRow: CGFloat` (Core/Shared/Design.swift:258)
- `static let barMarkHeight: CGFloat` (Core/Shared/Design.swift:259)
- `static let bubbleArt: CGFloat` (Core/Shared/Design.swift:260)
- `static let bubbleArrow: CGFloat` (Core/Shared/Design.swift:261)
- `static let lineWidth: CGFloat` (Core/Shared/Design.swift:262)
- `static let speedingTickGap: CGFloat` (Core/Shared/Design.swift:263)
- `static let speedingTickHeight: CGFloat` (Core/Shared/Design.swift:264)
- `static let speedingTickLength: CGFloat` (Core/Shared/Design.swift:265)
- `static let speedingTickWidth: CGFloat` (Core/Shared/Design.swift:266)
- `static let tapReach: CGFloat` (Core/Shared/Design.swift:267)

### Design.NowPlaying (enum)

Declared: `Core/Shared/Design.swift:270`

Used by: not traced (another type has the same name).

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let airplayFont: CGFloat` (Core/Shared/Design.swift:271)
- `static let artistRowHeight: CGFloat` (Core/Shared/Design.swift:272)
- `static let artSlotSide: CGFloat` (Core/Shared/Design.swift:273)
- `static let artPlayingSide: CGFloat` (Core/Shared/Design.swift:274)
- `static let artTop: CGFloat` (Core/Shared/Design.swift:275)
- `static let audioSpecsHeight: CGFloat` (Core/Shared/Design.swift:276)
- `static let audioSpecsWidth: CGFloat` (Core/Shared/Design.swift:277)
- `static let backdropEffectInset: CGFloat` (Core/Shared/Design.swift:278)
- `static let buttonCircle: CGFloat` (Core/Shared/Design.swift:279)
- `static let cleanSheetCircle: CGFloat` (Core/Shared/Design.swift:280)
- `static let cleanSheetStack: CGFloat` (Core/Shared/Design.swift:281)
- `static let cleanSheetTop: CGFloat` (Core/Shared/Design.swift:282)
- `static let cleanStepGap: CGFloat` (Core/Shared/Design.swift:283)
- `static let cleanStepLineHeight: CGFloat` (Core/Shared/Design.swift:284)
- `static let cleanStepLineWidth: CGFloat` (Core/Shared/Design.swift:285)
- `static let commentBadgeHeight: CGFloat` (Core/Shared/Design.swift:286)
- `static let commentBubbleBottom: CGFloat` (Core/Shared/Design.swift:287)
- `static let commentBubbleCorner: CGFloat` (Core/Shared/Design.swift:288)
- `static let commentBubbleLead: CGFloat` (Core/Shared/Design.swift:289)
- `static let commentBubbleTrail: CGFloat` (Core/Shared/Design.swift:290)
- `static let commentChipGap: CGFloat` (Core/Shared/Design.swift:291)
- `static let commentChipsTop: CGFloat` (Core/Shared/Design.swift:292)
- `static let commentComposerSlot: CGFloat` (Core/Shared/Design.swift:293)
- `static let commentCountWidth: CGFloat` (Core/Shared/Design.swift:294)
- `static let commentEmptyTop: CGFloat` (Core/Shared/Design.swift:295)
- `static let commentEqualizerHeight: CGFloat` (Core/Shared/Design.swift:296)
- `static let commentEqualizerWidth: CGFloat` (Core/Shared/Design.swift:297)
- `static let commentKeyboardShade: CGFloat` (Core/Shared/Design.swift:298)
- `static let commentLikeGap: CGFloat` (Core/Shared/Design.swift:299)
- `static let commentLikeHeight: CGFloat` (Core/Shared/Design.swift:300)
- `static let commentLikeWidth: CGFloat` (Core/Shared/Design.swift:301)
- `static let commentReplyIndent: CGFloat` (Core/Shared/Design.swift:302)
- `static let commentReplyVertical: CGFloat` (Core/Shared/Design.swift:303)
- `static let commentReplyX: CGFloat` (Core/Shared/Design.swift:304)
- `static let commentRowGap: CGFloat` (Core/Shared/Design.swift:305)
- `static let commentRowVertical: CGFloat` (Core/Shared/Design.swift:306)
- `static let commentsOpenDrop: CGFloat` (Core/Shared/Design.swift:307)
- `static let commentWaveExpandedHeight: CGFloat` (Core/Shared/Design.swift:308)
- `static let commentWaveHeight: CGFloat` (Core/Shared/Design.swift:309)
- `static let controlRowAirplayGap: CGFloat` (Core/Shared/Design.swift:310)
- `static let controlRowBottom: CGFloat` (Core/Shared/Design.swift:311)
- `static let controlRowLeading: CGFloat` (Core/Shared/Design.swift:312)
- `static let controlRowQueueGap: CGFloat` (Core/Shared/Design.swift:313)
- `static let controlRowTop: CGFloat` (Core/Shared/Design.swift:314)
- `static let dragBarCorner: CGFloat` (Core/Shared/Design.swift:315)
- `static let dragBarHeight: CGFloat` (Core/Shared/Design.swift:316)
- `static let dragBarTop: CGFloat` (Core/Shared/Design.swift:317)
- `static let dragBarWidth: CGFloat` (Core/Shared/Design.swift:318)
- `static let favoriteIconFont: CGFloat` (Core/Shared/Design.swift:319)
- `static let glassArtMargin: CGFloat` (Core/Shared/Design.swift:320)
- `static let glassContainerRim: CGFloat` (Core/Shared/Design.swift:321)
- `static let iconGap: CGFloat` (Core/Shared/Design.swift:322)
- `static let landscapeArtSide: CGFloat` (Core/Shared/Design.swift:323)
- `static let landscapeBarBottom: CGFloat` (Core/Shared/Design.swift:324)
- `static let landscapeColumnPad: CGFloat` (Core/Shared/Design.swift:325)
- `static let listFadeBottomHeight: CGFloat` (Core/Shared/Design.swift:326)
- `static let listFadeTopHeight: CGFloat` (Core/Shared/Design.swift:327)
- `static let lyricsGlyphFont: CGFloat` (Core/Shared/Design.swift:328)
- `static let lyricsGlyphHeight: CGFloat` (Core/Shared/Design.swift:329)
- `static let lyricsGlyphWidth: CGFloat` (Core/Shared/Design.swift:330)
- `static let marqueeGap: CGFloat` (Core/Shared/Design.swift:331)
- `static let miniArtSide: CGFloat` (Core/Shared/Design.swift:332)
- `static let miniTrailingInset: CGFloat` (Core/Shared/Design.swift:333)
- `static let miniTransportFont: CGFloat` (Core/Shared/Design.swift:334)
- `static let nowPlayingViewPadding: CGFloat` (Core/Shared/Design.swift:335)
- `static let nowPlayingViewTrailingPadding: CGFloat` (Core/Shared/Design.swift:336)
- `static let playGlyphHeight: CGFloat` (Core/Shared/Design.swift:337)
- `static let playGlyphWidth: CGFloat` (Core/Shared/Design.swift:338)
- `static let playPressedCircle: CGFloat` (Core/Shared/Design.swift:339)
- `static let playRestCircle: CGFloat` (Core/Shared/Design.swift:340)
- `static let progressBarSlotWidth: CGFloat` (Core/Shared/Design.swift:341)
- `static let progressBarTop: CGFloat` (Core/Shared/Design.swift:342)
- `static let progressBarViewWidth: CGFloat` (Core/Shared/Design.swift:343)
- `static let progressBarWidth: CGFloat` (Core/Shared/Design.swift:344)
- `static let progressFillOverhang: CGFloat` (Core/Shared/Design.swift:345)
- `static let progressLabelTop: CGFloat` (Core/Shared/Design.swift:346)
- `static let progressTimeColumn: CGFloat` (Core/Shared/Design.swift:347)
- `static let progressTimeHeight: CGFloat` (Core/Shared/Design.swift:348)
- `static let queueEmptyTextTop: CGFloat` (Core/Shared/Design.swift:349)
- `static let queueFavoriteIcon: CGFloat` (Core/Shared/Design.swift:350)
- `static let queueGlyphFont: CGFloat` (Core/Shared/Design.swift:351)
- `static let queueHeaderArt: CGFloat` (Core/Shared/Design.swift:352)
- `static let queueHeaderHiddenDrop: CGFloat` (Core/Shared/Design.swift:353)
- `static let queueHeaderSide: CGFloat` (Core/Shared/Design.swift:354)
- `static let queueHeaderTextGap: CGFloat` (Core/Shared/Design.swift:355)
- `static let queueHeaderTextLead: CGFloat` (Core/Shared/Design.swift:356)
- `static let queueHeaderTop: CGFloat` (Core/Shared/Design.swift:357)
- `static let queueModePillGap: CGFloat` (Core/Shared/Design.swift:358)
- `static let queueModePillMaxHeight: CGFloat` (Core/Shared/Design.swift:359)
- `static let queueModePillWidth: CGFloat` (Core/Shared/Design.swift:360)
- `static let queuePillsTop: CGFloat` (Core/Shared/Design.swift:361)
- `static let queueSourceTop: CGFloat` (Core/Shared/Design.swift:362)
- `static let queueSubheadHeight: CGFloat` (Core/Shared/Design.swift:363)
- `static let queueSubheadSide: CGFloat` (Core/Shared/Design.swift:364)
- `static let queueSubheadTop: CGFloat` (Core/Shared/Design.swift:365)
- `static let queueTextLineHeight: CGFloat` (Core/Shared/Design.swift:366)
- `static let scrubCatcherReach: CGFloat` (Core/Shared/Design.swift:367)
- `static let scrubSnapReach: CGFloat` (Core/Shared/Design.swift:368)
- `static let songCommentRowPadding: CGFloat` (Core/Shared/Design.swift:369)
- `static let speakerIconFont: CGFloat` (Core/Shared/Design.swift:370)
- `static let speakerIconHeight: CGFloat` (Core/Shared/Design.swift:371)
- `static let speakerIconWidth: CGFloat` (Core/Shared/Design.swift:372)
- `static let speakerWaveFont: CGFloat` (Core/Shared/Design.swift:373)
- `static let speakerWaveHeight: CGFloat` (Core/Shared/Design.swift:374)
- `static let speakerWaveWidth: CGFloat` (Core/Shared/Design.swift:375)
- `static let swipeTextGap: CGFloat` (Core/Shared/Design.swift:376)
- `static let titleBadgeSpacing: CGFloat` (Core/Shared/Design.swift:377)
- `static let titleColumnSpacing: CGFloat` (Core/Shared/Design.swift:378)
- `static let titleRowHeight: CGFloat` (Core/Shared/Design.swift:379)
- `static let titleSide: CGFloat` (Core/Shared/Design.swift:380)
- `static let titleTop: CGFloat` (Core/Shared/Design.swift:381)
- `static let transportPlayGap: CGFloat` (Core/Shared/Design.swift:382)
- `static let transportPrevGap: CGFloat` (Core/Shared/Design.swift:383)
- `static let transportPauseFont: CGFloat` (Core/Shared/Design.swift:384)
- `static let transportPlayFont: CGFloat` (Core/Shared/Design.swift:385)
- `static let transportSkipFont: CGFloat` (Core/Shared/Design.swift:386)
- `static let transportSkipHeight: CGFloat` (Core/Shared/Design.swift:387)
- `static let transportSkipWidth: CGFloat` (Core/Shared/Design.swift:388)
- `static let transportTop: CGFloat` (Core/Shared/Design.swift:389)
- `static let upNextArtSide: CGFloat` (Core/Shared/Design.swift:390)
- `static let upNextDeleteHeight: CGFloat` (Core/Shared/Design.swift:391)
- `static let upNextDeleteReveal: CGFloat` (Core/Shared/Design.swift:392)
- `static let upNextDeleteWidth: CGFloat` (Core/Shared/Design.swift:393)
- `static let upNextDragInset: CGFloat` (Core/Shared/Design.swift:394)
- `static let upNextHandleHeight: CGFloat` (Core/Shared/Design.swift:395)
- `static let upNextHandleIcon: CGFloat` (Core/Shared/Design.swift:396)
- `static let upNextHandleWidth: CGFloat` (Core/Shared/Design.swift:397)
- `static let upNextListTop: CGFloat` (Core/Shared/Design.swift:398)
- `static let upNextRowHeight: CGFloat` (Core/Shared/Design.swift:399)
- `static let upNextRowHeightUpNextRow: CGFloat` (Core/Shared/Design.swift:400)
- `static let upNextRowLead: CGFloat` (Core/Shared/Design.swift:401)
- `static let upNextRowTrail: CGFloat` (Core/Shared/Design.swift:402)
- `static let upNextRowWidth: CGFloat` (Core/Shared/Design.swift:403)
- `static let upNextTextLead: CGFloat` (Core/Shared/Design.swift:404)
- `static let upNextTouchTrail: CGFloat` (Core/Shared/Design.swift:405)
- `static let upNextTouchWidth: CGFloat` (Core/Shared/Design.swift:406)
- `static let upNextTrashIcon: CGFloat` (Core/Shared/Design.swift:407)
- `static let volumeGroupLeading: CGFloat` (Core/Shared/Design.swift:408)
- `static let volumeGroupTrailing: CGFloat` (Core/Shared/Design.swift:409)
- `static let volumeRowTop: CGFloat` (Core/Shared/Design.swift:410)
- `static let volumeTrailing: CGFloat` (Core/Shared/Design.swift:411)
- `static let waveBarGap: CGFloat` (Core/Shared/Design.swift:412)
- `static let waveBarMinHeight: CGFloat` (Core/Shared/Design.swift:413)
- `static let waveBarMinWidth: CGFloat` (Core/Shared/Design.swift:414)

### Design.Onboarding (enum)

Declared: `Core/Shared/Design.swift:417`

Used by 3 files: `Views/Onboarding/OnboardingView.swift` 29, `Views/Onboarding/Tips.swift` 6, `Views/Onboarding/Tour.swift` 12

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let barGap: CGFloat` (Core/Shared/Design.swift:418)
- `static let buttonSide: CGFloat` (Core/Shared/Design.swift:419)
- `static let controlsSpacing: CGFloat` (Core/Shared/Design.swift:420)
- `static let dropBarsHeight: CGFloat` (Core/Shared/Design.swift:421)
- `static let dropCardPad: CGFloat` (Core/Shared/Design.swift:422)
- `static let dropCardStack: CGFloat` (Core/Shared/Design.swift:423)
- `static let featureIconSize: CGFloat` (Core/Shared/Design.swift:424)
- `static let featureIconTile: CGFloat` (Core/Shared/Design.swift:425)
- `static let featureListSpacing: CGFloat` (Core/Shared/Design.swift:426)
- `static let glassGroupSpacing: CGFloat` (Core/Shared/Design.swift:427)
- `static let heroSpacing: CGFloat` (Core/Shared/Design.swift:428)
- `static let heroTitleSize: CGFloat` (Core/Shared/Design.swift:429)
- `static let pageDotSize: CGFloat` (Core/Shared/Design.swift:430)
- `static let pageStack: CGFloat` (Core/Shared/Design.swift:431)
- `static let pageTitleSize: CGFloat` (Core/Shared/Design.swift:432)
- `static let pressDotSize: CGFloat` (Core/Shared/Design.swift:433)
- `static let pressRippleSize: CGFloat` (Core/Shared/Design.swift:434)
- `static let recordArcInset: CGFloat` (Core/Shared/Design.swift:435)
- `static let recordCenterSide: CGFloat` (Core/Shared/Design.swift:436)
- `static let recordIconSize: CGFloat` (Core/Shared/Design.swift:437)
- `static let recordSide: CGFloat` (Core/Shared/Design.swift:438)
- `static let shareChipPadX: CGFloat` (Core/Shared/Design.swift:439)
- `static let spotlightCorner: CGFloat` (Core/Shared/Design.swift:440)
- `static let textLineGap: CGFloat` (Core/Shared/Design.swift:441)
- `static let tipCloseSize: CGFloat` (Core/Shared/Design.swift:442)
- `static let tipIconSize: CGFloat` (Core/Shared/Design.swift:443)
- `static let tipIconWidth: CGFloat` (Core/Shared/Design.swift:444)
- `static let tipPadX: CGFloat` (Core/Shared/Design.swift:445)
- `static let tipPadY: CGFloat` (Core/Shared/Design.swift:446)
- `static let tourCardMaxWidth: CGFloat` (Core/Shared/Design.swift:447)
- `static let tourCardStack: CGFloat` (Core/Shared/Design.swift:448)
- `static let tourEdgeRoom: CGFloat` (Core/Shared/Design.swift:449)
- `static let tourIconSize: CGFloat` (Core/Shared/Design.swift:450)
- `static let tourIconTile: CGFloat` (Core/Shared/Design.swift:451)
- `static let tourTopRoom: CGFloat` (Core/Shared/Design.swift:452)
- `static let versionChipPadY: CGFloat` (Core/Shared/Design.swift:453)

### Design.Page (enum)

Declared: `Core/Shared/Design.swift:4`

Used by: not traced (another type has the same name).

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let side: CGFloat` (Core/Shared/Design.swift:5)
- `static let messageSide: CGFloat` (Core/Shared/Design.swift:6)
- `static let sectionTop: CGFloat` (Core/Shared/Design.swift:7)
- `static let barRoom: CGFloat` (Core/Shared/Design.swift:8)

### Design.QueueTab (enum)

Declared: `Core/Shared/Design.swift:472`

Used by: not traced (another type has the same name).

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let duplicateEmptyInset: CGFloat` (Core/Shared/Design.swift:473)
- `static let duplicateReviewInset: CGFloat` (Core/Shared/Design.swift:474)
- `static let queueFileTrashSide: CGFloat` (Core/Shared/Design.swift:475)
- `static let queueSectionGap: CGFloat` (Core/Shared/Design.swift:476)
- `static let queueStorageStatGap: CGFloat` (Core/Shared/Design.swift:477)
- `static let queueTabViewLeadingPadding: CGFloat` (Core/Shared/Design.swift:478)

### Design.Search (enum)

Declared: `Core/Shared/Design.swift:481`

Used by 6 files: `Views/Search/SearchView+FeatureRow.swift` 3, `Views/Search/SearchView+Genres.swift` 4, `Views/Search/SearchView+Recents.swift` 1, `Views/Search/SearchView+Rows.swift` 4, `Views/Search/SearchView.swift` 3, `Views/Social/SocialProfile.swift` 2

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let chevronSize: CGFloat` (Core/Shared/Design.swift:482)
- `static let featureSubtitleSize: CGFloat` (Core/Shared/Design.swift:483)
- `static let featureTitleGap: CGFloat` (Core/Shared/Design.swift:484)
- `static let genreCardHeight: CGFloat` (Core/Shared/Design.swift:485)
- `static let genreCountSize: CGFloat` (Core/Shared/Design.swift:486)
- `static let genreGridGap: CGFloat` (Core/Shared/Design.swift:487)
- `static let rowIconGap: CGFloat` (Core/Shared/Design.swift:488)
- `static let searchBarSide: CGFloat` (Core/Shared/Design.swift:489)
- `static let searchIconSize: CGFloat` (Core/Shared/Design.swift:490)
- `static let searchIconWidth: CGFloat` (Core/Shared/Design.swift:491)
- `static let searchScopeInset: CGFloat` (Core/Shared/Design.swift:492)
- `static let suggestionRowHeight: CGFloat` (Core/Shared/Design.swift:493)

### Design.Settings (enum)

Declared: `Core/Shared/Design.swift:496`

Used by: not traced (another type has the same name).

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let accountAvatarSize: CGFloat` (Core/Shared/Design.swift:497)
- `static let accountGap: CGFloat` (Core/Shared/Design.swift:498)
- `static let artworkTileSize: CGFloat` (Core/Shared/Design.swift:499)
- `static let directoryRowInsetV: CGFloat` (Core/Shared/Design.swift:500)
- `static let directoryRowLeading: CGFloat` (Core/Shared/Design.swift:501)
- `static let moduleRankWidth: CGFloat` (Core/Shared/Design.swift:502)
- `static let settingsIconCorner: CGFloat` (Core/Shared/Design.swift:503)
- `static let settingsIconTile: CGFloat` (Core/Shared/Design.swift:504)
- `static let trimVerdictHeight: CGFloat` (Core/Shared/Design.swift:505)
- `static let trimVerdictWidth: CGFloat` (Core/Shared/Design.swift:506)

### Design.Shared (enum)

Declared: `Core/Shared/Design.swift:509`

Used by 17 files: `Backend/Artwork/NowPlayingArtwork.swift` 1, `Core/Shared/BottomStack.swift` 1, `Core/Shared/InitialLetter.swift` 1, `Core/Shared/Picture.swift` 11, `Debug/EdgeGlassPick.swift` 3, `Debug/NoteRingSections.swift` 1, `Views/NowPlaying/NativeMorphDriver.swift` 1, `Views/NowPlaying/PopupTransition+Morph.swift` 1, `Views/Shared/ArrowPopover.swift` 3, `Views/Shared/ArtworkView.swift` 8, `Views/Shared/BackroomWatermark.swift` 1, `Views/Shared/ExplicitBadge.swift` 2, `Views/Shared/LoadingRingView.swift` 9, `Views/Shared/StatsLook.swift` 3, `Views/Shared/SwipePager.swift` 2, `Views/Shared/Toast.swift` 6, `Views/Shared/ToolbarChrome.swift` 11

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let barAccessoryUnplacedRoom: CGFloat` (Core/Shared/Design.swift:510)
- `static let pictureGlassRim: CGFloat` (Core/Shared/Design.swift:511)
- `static let pictureGlassRimWide: CGFloat` (Core/Shared/Design.swift:512)
- `static let pictureGlassFadeBand: CGFloat` (Core/Shared/Design.swift:513)
- `static let pictureGlassRimHairline: CGFloat` (Core/Shared/Design.swift:514)
- `static let pictureGlassRimFrom: CGFloat` (Core/Shared/Design.swift:515)
- `static let pictureGlassRimSidePerPoint: CGFloat` (Core/Shared/Design.swift:516)
- `static let watermarkTracking: CGFloat` (Core/Shared/Design.swift:517)
- `static let albumHeaderArtSide: CGFloat` (Core/Shared/Design.swift:518)
- `static let artworkBarPixels: CGFloat` (Core/Shared/Design.swift:519)
- `static let artworkViewPadding: CGFloat` (Core/Shared/Design.swift:520)
- `static let goneCoverOpacity: CGFloat` (Core/Shared/Design.swift:521)
- `static let explicitBadgeListCorner: CGFloat` (Core/Shared/Design.swift:522)
- `static let explicitBadgeNowPlayingCorner: CGFloat` (Core/Shared/Design.swift:523)
- `static let glassFieldHeight: CGFloat` (Core/Shared/Design.swift:524)
- `static let glassSwitcherCorner: CGFloat` (Core/Shared/Design.swift:525)
- `static let glassSwitcherOptionHeight: CGFloat` (Core/Shared/Design.swift:526)
- `static let initialLetterShare: CGFloat` (Core/Shared/Design.swift:527)
- `static let listFirstBoxTop: CGFloat` (Core/Shared/Design.swift:528)
- `static let loadingRing: CGFloat` (Core/Shared/Design.swift:529)
- `static let loadingRingBand: CGFloat` (Core/Shared/Design.swift:530)
- `static let loadingRingLargest: CGFloat` (Core/Shared/Design.swift:531)
- `static let loadingRingRim: CGFloat` (Core/Shared/Design.swift:532)
- `static let loadingRingShare: CGFloat` (Core/Shared/Design.swift:533)
- `static let pageCardGap: CGFloat` (Core/Shared/Design.swift:534)
- `static let pickListPicture: CGFloat` (Core/Shared/Design.swift:535)
- `static let pictureCornerCap: CGFloat` (Core/Shared/Design.swift:536)
- `static let pictureCornerShare: CGFloat` (Core/Shared/Design.swift:537)
- `static let picturePadding: CGFloat` (Core/Shared/Design.swift:538)
- `static let picturePaddingSide: CGFloat` (Core/Shared/Design.swift:539)
- `static let placeholderNoteShare: CGFloat` (Core/Shared/Design.swift:540)
- `static let popoverGlassCorner: CGFloat` (Core/Shared/Design.swift:541)
- `static let popoverStepPadY: CGFloat` (Core/Shared/Design.swift:542)
- `static let slidingTitleEdgeFade: CGFloat` (Core/Shared/Design.swift:543)
- `static let statsIconWidth: CGFloat` (Core/Shared/Design.swift:544)
- `static let statsSectionSpacing: CGFloat` (Core/Shared/Design.swift:545)
- `static let statsShareBarMinWidth: CGFloat` (Core/Shared/Design.swift:546)
- `static let toastButtonInset: CGFloat` (Core/Shared/Design.swift:547)
- `static let toastGap: CGFloat` (Core/Shared/Design.swift:548)
- `static let toastPadX: CGFloat` (Core/Shared/Design.swift:549)
- `static let toastPadY: CGFloat` (Core/Shared/Design.swift:550)
- `static let topBarGlassSize: CGFloat` (Core/Shared/Design.swift:551)
- `static let topBarGlyphHeight: CGFloat` (Core/Shared/Design.swift:552)
- `static let topBarGlyphWidth: CGFloat` (Core/Shared/Design.swift:553)
- `static let viewPadding: CGFloat` (Core/Shared/Design.swift:554)

### Design.Social (enum)

Declared: `Core/Shared/Design.swift:557`

Used by 11 files: `Views/Shared/PictureCardLooks.swift` 7, `Views/Social/CommentNoticeRows.swift` 1, `Views/Social/InboxNoticeRows.swift` 1, `Views/Social/SocialChatPage.swift` 5, `Views/Social/SocialInbox.swift` 5, `Views/Social/SocialPictureOpen.swift` 1, `Views/Social/SocialProfile.swift` 19, `Views/Social/SocialProfileCode.swift` 8, `Views/Social/SocialRecapReveal.swift` 13, `Views/Social/SocialView.swift` 3, `Views/Social/SongShareSheet.swift` 16

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Space, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let backroomShareTileCorner: CGFloat` (Core/Shared/Design.swift:558)
- `static let backroomShareTileGap: CGFloat` (Core/Shared/Design.swift:559)
- `static let backroomShareTileMinHeight: CGFloat` (Core/Shared/Design.swift:560)
- `static let chartArt: CGFloat` (Core/Shared/Design.swift:561)
- `static let chartFace: CGFloat` (Core/Shared/Design.swift:562)
- `static let chatBubbleCorner: CGFloat` (Core/Shared/Design.swift:563)
- `static let chatBubbleSide: CGFloat` (Core/Shared/Design.swift:564)
- `static let chatBubbleVertical: CGFloat` (Core/Shared/Design.swift:565)
- `static let chatTimesWidth: CGFloat` (Core/Shared/Design.swift:566)
- `static let codeCardBottom: CGFloat` (Core/Shared/Design.swift:567)
- `static let codeCardCorner: CGFloat` (Core/Shared/Design.swift:568)
- `static let codeCardInset: CGFloat` (Core/Shared/Design.swift:569)
- `static let codeExportInset: CGFloat` (Core/Shared/Design.swift:570)
- `static let codeFaceSide: CGFloat` (Core/Shared/Design.swift:571)
- `static let codeSheetGap: CGFloat` (Core/Shared/Design.swift:572)
- `static let coverTextGap: CGFloat` (Core/Shared/Design.swift:573)
- `static let facesCountGap: CGFloat` (Core/Shared/Design.swift:574)
- `static let facesOverlap: CGFloat` (Core/Shared/Design.swift:575)
- `static let facesRing: CGFloat` (Core/Shared/Design.swift:576)
- `static let findFace: CGFloat` (Core/Shared/Design.swift:577)
- `static let iconButton: CGFloat` (Core/Shared/Design.swift:578)
- `static let linkBarGap: CGFloat` (Core/Shared/Design.swift:579)
- `static let linkBarInset: CGFloat` (Core/Shared/Design.swift:580)
- `static let listenersRankVertical: CGFloat` (Core/Shared/Design.swift:581)
- `static let mutualFace: CGFloat` (Core/Shared/Design.swift:582)
- `static let noteAvatar: CGFloat` (Core/Shared/Design.swift:583)
- `static let noteHang: CGFloat` (Core/Shared/Design.swift:584)
- `static let noteSide: CGFloat` (Core/Shared/Design.swift:585)
- `static let podiumBadge: CGFloat` (Core/Shared/Design.swift:586)
- `static let podiumBadgeBorder: CGFloat` (Core/Shared/Design.swift:587)
- `static let podiumDrop: CGFloat` (Core/Shared/Design.swift:588)
- `static let podiumGap: CGFloat` (Core/Shared/Design.swift:589)
- `static let podiumMedalBottom: CGFloat` (Core/Shared/Design.swift:590)
- `static let podiumSignCorner: CGFloat` (Core/Shared/Design.swift:591)
- `static let podiumSignGap: CGFloat` (Core/Shared/Design.swift:592)
- `static let podiumSignInset: CGFloat` (Core/Shared/Design.swift:593)
- `static let pictureOpenSide: CGFloat` (Core/Shared/Design.swift:594)
- `static let profileAvatar: CGFloat` (Core/Shared/Design.swift:595)
- `static let rankWidth: CGFloat` (Core/Shared/Design.swift:596)
- `static let reactionCover: CGFloat` (Core/Shared/Design.swift:597)
- `static let noticeAvatar: CGFloat` (Core/Shared/Design.swift:598)
- `static let reactionSheetCover: CGFloat` (Core/Shared/Design.swift:599)
- `static let reactionSheetStamp: CGFloat` (Core/Shared/Design.swift:600)
- `static let repliedArt: CGFloat` (Core/Shared/Design.swift:601)
- `static let repliedCardGap: CGFloat` (Core/Shared/Design.swift:602)
- `static let replyStamp: CGFloat` (Core/Shared/Design.swift:603)
- `static let sectionGap: CGFloat` (Core/Shared/Design.swift:604)
- `static let sentSongArt: CGFloat` (Core/Shared/Design.swift:605)
- `static let socialMessageRowTrailingPadding: CGFloat` (Core/Shared/Design.swift:606)
- `static let socialSentSongMaxWidth: CGFloat` (Core/Shared/Design.swift:607)
- `static let socialSentSongPlaySide: CGFloat` (Core/Shared/Design.swift:608)
- `static let socialSentSongTextGap: CGFloat` (Core/Shared/Design.swift:609)
- `static let songCodeCardCoverSide: CGFloat` (Core/Shared/Design.swift:610)
- `static let songSendFaceBadgeOverhang: CGFloat` (Core/Shared/Design.swift:611)
- `static let songSendFaceBadgeSide: CGFloat` (Core/Shared/Design.swift:612)
- `static let songSendFaceSide: CGFloat` (Core/Shared/Design.swift:613)
- `static let songShareComposerTop: CGFloat` (Core/Shared/Design.swift:614)
- `static let songShareFaceGap: CGFloat` (Core/Shared/Design.swift:615)
- `static let songShareFacesMinHeight: CGFloat` (Core/Shared/Design.swift:616)
- `static let songShareTilesTop: CGFloat` (Core/Shared/Design.swift:617)
- `static let topListenerFace: CGFloat` (Core/Shared/Design.swift:618)

### Design.Space (enum)

Declared: `Core/Shared/Design.swift:27`

Used by 101 files: `Core/Library/PageDotsPlacement.swift` 1, `Core/NowPlaying/NowPlayingPlacement.swift` 1, `Core/Shared/BottomStack.swift` 5, `Debug/CornersView.swift` 6, `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumDetailPieces.swift` 4, `Views/Album/AlbumDetailView+Footer.swift` 4, `Views/Album/AlbumDetailView+Popular.swift` 3, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumDetailView+RowMenu.swift` 1, `Views/Album/AlbumDetailView+Sections.swift` 1, `Views/Album/AlbumEditPanel.swift` 2, `Views/Album/AlbumEditPieces.swift` 1, `Views/Album/AlbumMergerView.swift` 6, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Album/AlbumSongRow.swift` 1, `Views/Album/TagEditorPopoverView.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 9, `Views/Artist/ArtistSectionHeader.swift` 2, `Views/Artist/OnlineArtistView+About.swift` 3, `Views/Artist/OnlineArtistView+Albums.swift` 14, `Views/Artist/OnlineArtistView+Header.swift` 2, `Views/Artist/OnlineArtistView+Similar.swift` 6, `Views/Artist/OnlineArtistView+TopSongs.swift` 5, `Views/Artist/OnlineArtistView+Videos.swift` 6, `Views/Create/CreateView.swift` 17, `Views/Create/NewPasswordSheet.swift` 5, `Views/History/HistoryMapPieces.swift` 11, `Views/History/HistorySessionPlays.swift` 8, `Views/History/SessionDetailView.swift` 2, `Views/History/SessionsHeader.swift` 1, `Views/Library/FavoritesView.swift` 1, `Views/Library/LibraryHome.swift` 6, `Views/Library/LibraryListsView.swift` 5, `Views/Library/LibraryView.swift` 2, `Views/Library/LocalArtistCatalogView.swift` 8, `Views/Library/PinHistoryView.swift` 5, `Views/Library/PlaylistsView.swift` 8, `Views/Lyrics/AttachLyricsSheet.swift` 4, `Views/Lyrics/LyricsPane.swift` 7, `Views/Lyrics/LyricsPopovers.swift` 4, `Views/NowPlaying/CleanSongSheet.swift` 6, `Views/NowPlaying/NativeNowPlaying.swift` 2, `Views/NowPlaying/NowPlayingView+BottomRow.swift` 1, `Views/NowPlaying/NowPlayingView+Layout.swift` 2, `Views/NowPlaying/NowPlayingView+Title.swift` 1, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/NowPlaying/NowPlayingView+Volume.swift` 1, `Views/NowPlaying/PopupBar.swift` 1, `Views/NowPlaying/QueueListView.swift` 3, `Views/NowPlaying/SongCommentsViews.swift` 33, `Views/NowPlaying/TrackDestination.swift` 1, `Views/NowPlaying/UpNextList.swift` 2, `Views/Onboarding/OnboardingView.swift` 12, `Views/Onboarding/Tips.swift` 2, `Views/Onboarding/Tour.swift` 3, `Views/QueueTab/DuplicatesView.swift` 10, `Views/QueueTab/QueueFileRows.swift` 1, `Views/QueueTab/QueueTabView.swift` 5, `Views/Search/SearchView+FeatureRow.swift` 3, `Views/Search/SearchView+Genres.swift` 2, `Views/Search/SearchView+Lyrics.swift` 3, `Views/Search/SearchView+Recents.swift` 1, `Views/Search/SearchView+ResultsList.swift` 1, `Views/Search/SearchView+Rows.swift` 5, `Views/Settings/ArtworkManagerView.swift` 7, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/DirectoryListingView.swift` 1, `Views/Settings/ExportifyImportView.swift` 7, `Views/Settings/ImportLibraryView.swift` 2, `Views/Settings/LegalView.swift` 2, `Views/Settings/ModuleReviewSheet.swift` 4, `Views/Settings/ModulesView.swift` 9, `Views/Settings/RoadmapView.swift` 1, `Views/Settings/SettingRow.swift` 3, `Views/Settings/TrimManagerView.swift` 1, `Views/Settings/UnlockSheet.swift` 9, `Views/Shared/ArrowPopover.swift` 3, `Views/Shared/MessageBar.swift` 4, `Views/Shared/PictureCardLooks.swift` 13, `Views/Shared/SheetHeights.swift` 1, `Views/Shared/StatsLook.swift` 11, `Views/Shared/SwipeDeckCard.swift` 3, `Views/Shared/Toast.swift` 2, `Views/Shared/ToolbarChrome.swift` 5, `Views/Shared/UniversalButton.swift` 4, `Views/Social/CommentNoticeRows.swift` 5, `Views/Social/InboxNoticeRows.swift` 5, `Views/Social/SocialChatPage.swift` 7, `Views/Social/SocialInbox.swift` 12, `Views/Social/SocialProfile.swift` 32, `Views/Social/SocialProfileCode.swift` 5, `Views/Social/SocialRecapReveal.swift` 11, `Views/Social/SocialSchoolSearch.swift` 4, `Views/Social/SocialSettings.swift` 2, `Views/Social/SocialView.swift` 8, `Views/Social/SongShareSheet.swift` 9, `Views/Stats/RadioView.swift` 22, `Views/Stats/StatsGraph.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 9, `Views/Trackers/HomeExploreView.swift` 1

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Stats, Design.TextSize, Design.Trackers, Design.Unlock

- `static let xxs: CGFloat` (Core/Shared/Design.swift:28)
- `static let xs: CGFloat` (Core/Shared/Design.swift:29)
- `static let s: CGFloat` (Core/Shared/Design.swift:30)
- `static let m: CGFloat` (Core/Shared/Design.swift:31)
- `static let ml: CGFloat` (Core/Shared/Design.swift:32)
- `static let l: CGFloat` (Core/Shared/Design.swift:33)
- `static let xl: CGFloat` (Core/Shared/Design.swift:34)
- `static let xxl: CGFloat` (Core/Shared/Design.swift:35)
- `static let xxxl: CGFloat` (Core/Shared/Design.swift:36)

### Design.Stats (enum)

Declared: `Core/Shared/Design.swift:621`

Used by 5 files: `Views/History/HistorySessionPlays.swift` 3, `Views/Shared/PictureCardLooks.swift` 2, `Views/Stats/RadioView.swift` 18, `Views/Stats/StatsGraph.swift` 7, `Views/Stats/StatsPageDots.swift` 7

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.TextSize, Design.Trackers, Design.Unlock

- `static let cardLineGap: CGFloat` (Core/Shared/Design.swift:622)
- `static let cardNoteFont: CGFloat` (Core/Shared/Design.swift:623)
- `static let cardRowGap: CGFloat` (Core/Shared/Design.swift:624)
- `static let chevronSize: CGFloat` (Core/Shared/Design.swift:625)
- `static let connectHintSide: CGFloat` (Core/Shared/Design.swift:626)
- `static let dotsCellWidth: CGFloat` (Core/Shared/Design.swift:627)
- `static let graphArrowCorner: CGFloat` (Core/Shared/Design.swift:628)
- `static let graphArrowSide: CGFloat` (Core/Shared/Design.swift:629)
- `static let graphBarGap: CGFloat` (Core/Shared/Design.swift:630)
- `static let graphBarsHeight: CGFloat` (Core/Shared/Design.swift:631)
- `static let graphCardCoverSize: CGFloat` (Core/Shared/Design.swift:632)
- `static let graphCardGap: CGFloat` (Core/Shared/Design.swift:633)
- `static let graphCardWidth: CGFloat` (Core/Shared/Design.swift:634)
- `static let headerStatGap: CGFloat` (Core/Shared/Design.swift:635)
- `static let historyRowGap: CGFloat` (Core/Shared/Design.swift:636)
- `static let keyRowSubtitle: CGFloat` (Core/Shared/Design.swift:637)
- `static let pageDotGap: CGFloat` (Core/Shared/Design.swift:638)
- `static let pageDotSize: CGFloat` (Core/Shared/Design.swift:639)
- `static let periodChevronSize: CGFloat` (Core/Shared/Design.swift:640)
- `static let periodPillHeight: CGFloat` (Core/Shared/Design.swift:641)
- `static let periodPillPadX: CGFloat` (Core/Shared/Design.swift:642)
- `static let rankedPageGap: CGFloat` (Core/Shared/Design.swift:643)
- `static let sessionArt: CGFloat` (Core/Shared/Design.swift:644)
- `static let sessionGap: CGFloat` (Core/Shared/Design.swift:645)

### Design.TextSize (enum)

Declared: `Core/Shared/Design.swift:52`

Used by 38 files: `Views/Album/AlbumDetailPieces.swift` 4, `Views/Album/AlbumDetailView+Duplicates.swift` 1, `Views/Album/AlbumDetailView+Footer.swift` 1, `Views/Album/AlbumDetailView+Header.swift` 2, `Views/Album/AlbumDetailView+Popular.swift` 2, `Views/Album/AlbumDetailView+RowMenu.swift` 1, `Views/Album/AlbumDetailView+Sections.swift` 1, `Views/Album/AlbumDetailView+Subtitle.swift` 1, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 4, `Views/Artist/OnlineArtistView+About.swift` 4, `Views/Artist/OnlineArtistView+Albums.swift` 2, `Views/Artist/OnlineArtistView+Header.swift` 2, `Views/Artist/OnlineArtistView+TopSongs.swift` 3, `Views/Artist/OnlineArtistView+Videos.swift` 4, `Views/Create/CreateView.swift` 2, `Views/Library/FavoritesView.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 3, `Views/Library/PlaylistsView.swift` 4, `Views/Lyrics/AttachLyricsSheet.swift` 2, `Views/Lyrics/LyricsPane.swift` 5, `Views/Lyrics/LyricsPopovers.swift` 2, `Views/NowPlaying/NativeNowPlaying.swift` 2, `Views/NowPlaying/NowPlayingProgressBars.swift` 4, `Views/NowPlaying/PlaybackMenuContent.swift` 2, `Views/NowPlaying/QueueListView.swift` 6, `Views/NowPlaying/TrackDestination.swift` 1, `Views/NowPlaying/TrackInfoPopoverView.swift` 1, `Views/NowPlaying/UpNextList.swift` 2, `Views/Search/SearchView+FeatureRow.swift` 1, `Views/Search/SearchView+Genres.swift` 1, `Views/Search/SearchView+Rows.swift` 1, `Views/Stats/RadioView.swift` 11, `Views/Stats/StatsGraph.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 16, `Views/Trackers/HomeExploreView.swift` 3

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.Trackers, Design.Unlock

- `static let caption2: CGFloat` (Core/Shared/Design.swift:53)
- `static let caption: CGFloat` (Core/Shared/Design.swift:54)
- `static let footnote: CGFloat` (Core/Shared/Design.swift:55)
- `static let subheadline: CGFloat` (Core/Shared/Design.swift:56)
- `static let callout: CGFloat` (Core/Shared/Design.swift:57)
- `static let body: CGFloat` (Core/Shared/Design.swift:58)
- `static let title3: CGFloat` (Core/Shared/Design.swift:59)
- `static let title2: CGFloat` (Core/Shared/Design.swift:60)
- `static let title: CGFloat` (Core/Shared/Design.swift:61)
- `static let largeTitle: CGFloat` (Core/Shared/Design.swift:62)

### Design.Trackers (enum)

Declared: `Core/Shared/Design.swift:648`

Used by 2 files: `Views/Trackers/ArtistCatalogView.swift` 25, `Views/Trackers/HomeExploreView.swift` 5

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Unlock

- `static let eraArtistTop: CGFloat` (Core/Shared/Design.swift:649)
- `static let eraCountTop: CGFloat` (Core/Shared/Design.swift:650)
- `static let eraCoverTop: CGFloat` (Core/Shared/Design.swift:651)
- `static let eraRuleTop: CGFloat` (Core/Shared/Design.swift:652)
- `static let eraTitleTop: CGFloat` (Core/Shared/Design.swift:653)
- `static let exploreSectionTop: CGFloat` (Core/Shared/Design.swift:654)
- `static let exploreStackGap: CGFloat` (Core/Shared/Design.swift:655)
- `static let failurePad: CGFloat` (Core/Shared/Design.swift:656)
- `static let loadingFont: CGFloat` (Core/Shared/Design.swift:657)
- `static let scrollBottom: CGFloat` (Core/Shared/Design.swift:658)
- `static let trackNumberWidth: CGFloat` (Core/Shared/Design.swift:659)
- `static let trackRowGap: CGFloat` (Core/Shared/Design.swift:660)
- `static let trackRowInsetBottom: CGFloat` (Core/Shared/Design.swift:661)
- `static let trackRowInsetLeading: CGFloat` (Core/Shared/Design.swift:662)
- `static let trackRowInsetTop: CGFloat` (Core/Shared/Design.swift:663)
- `static let trackSeparatorLeading: CGFloat` (Core/Shared/Design.swift:664)
- `static let versionBannerArt: CGFloat` (Core/Shared/Design.swift:665)
- `static let versionBannerTop: CGFloat` (Core/Shared/Design.swift:666)

### Design.Unlock (enum)

Declared: `Core/Shared/Design.swift:456`

Used by 1 files: `Views/Settings/UnlockSheet.swift` 24

Uses: Design.Control, Design.Corner, Design.Create, Design.Library, Design.Line, Design.List, Design.Map, Design.Onboarding, Design.Search, Design.Shared, Design.Social, Design.Space, Design.Stats, Design.TextSize, Design.Trackers

- `static let badgeSide: CGFloat` (Core/Shared/Design.swift:457)
- `static let compareColumn: CGFloat` (Core/Shared/Design.swift:458)
- `static let compareRowGap: CGFloat` (Core/Shared/Design.swift:459)
- `static let headerGap: CGFloat` (Core/Shared/Design.swift:460)
- `static let linkGap: CGFloat` (Core/Shared/Design.swift:461)
- `static let planGap: CGFloat` (Core/Shared/Design.swift:462)
- `static let planHeight: CGFloat` (Core/Shared/Design.swift:463)
- `static let ring: CGFloat` (Core/Shared/Design.swift:464)
- `static let rowCorner: CGFloat` (Core/Shared/Design.swift:465)
- `static let rowPadding: CGFloat` (Core/Shared/Design.swift:466)
- `static let side: CGFloat` (Core/Shared/Design.swift:467)
- `static let stack: CGFloat` (Core/Shared/Design.swift:468)
- `static let top: CGFloat` (Core/Shared/Design.swift:469)

### Dissolve (enum)

Declared: `Core/Shared/Dissolve.swift:3`

Used by 1 files: `Views/Shared/DissolveLook.swift` 2

- `static let appearSeconds` (Core/Shared/Dissolve.swift:10)
- `static func look(hidden: Bool, reduceMotion: Bool) -> Look` (Core/Shared/Dissolve.swift:12)

### Dissolve.Look (struct)

Declared: `Core/Shared/Dissolve.swift:4`

Used by: no other file.

- `let opacity: Double` (Core/Shared/Dissolve.swift:5)
- `let scale: Double` (Core/Shared/Dissolve.swift:6)
- `let blur: Double` (Core/Shared/Dissolve.swift:7)

### ErrorNotice (enum)

Declared: `Core/Shared/ErrorNotice.swift:3`

Used by 9 files: `Core/Shared/Notice.swift` 1, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Artist/OnlineArtistView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/ModulesView.swift` 3, `Views/Social/SocialProfile.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 1, `Views/Trackers/HomeExploreView.swift` 1

- `static func text(_ error: any Error) -> String?` (Core/Shared/ErrorNotice.swift:4)
- `static func text(_ error: any Error, _ wrap: (String) -> String) -> String?` (Core/Shared/ErrorNotice.swift:10)

### FavoriteSymbol (enum)

Declared: `Core/Shared/FavoriteSymbol.swift:1`

Used by 12 files: `Core/Library/HomePage.swift` 1, `Views/Album/AlbumDetailView+AlbumMenu.swift` 2, `Views/Album/AlbumDetailView+RowMenu.swift` 4, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/PlaylistsView.swift` 1, `Views/Lyrics/AttachLyricsSheet.swift` 1, `Views/MCUIHost/BackroomAccessories.swift` 2, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 2, `Views/NowPlaying/QueueListView.swift` 1, `Views/Social/SocialView.swift` 1

- `static func state(_ favorited: Bool) -> String` (Core/Shared/FavoriteSymbol.swift:2)
- `static func action(_ favorited: Bool) -> String` (Core/Shared/FavoriteSymbol.swift:3)
- `static func actionTitle(_ favorited: Bool) -> String` (Core/Shared/FavoriteSymbol.swift:4)

### HandIconSize (enum)

Declared: `Core/Shared/HandIconSize.swift:3`

Used by 1 files: `Views/Shared/HandIcons.swift` 3

Uses: Design

- `static let plainFrom: CGFloat` (Core/Shared/HandIconSize.swift:4)
- `static let alwaysPlain: Set<String>` (Core/Shared/HandIconSize.swift:6)
- `static func drawsHand(at size: CGFloat) -> Bool` (Core/Shared/HandIconSize.swift:11)
- `static func drawsHand(_ name: String, at size: CGFloat) -> Bool` (Core/Shared/HandIconSize.swift:15)
- `static func drawsHand(_ name: String) -> Bool` (Core/Shared/HandIconSize.swift:19)

### Hashing (enum)

Declared: `Core/Shared/Hashing.swift:8`

Used by 13 files: `Backend/Albums/AlbumQuality.swift` 1, `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Artwork/ImageStore.swift` 1, `Backend/Create/CreateService.swift` 1, `Backend/History/HistoryHash.swift` 2, `Backend/History/SessionRecorder.swift` 1, `Backend/LastFM/LastFMClient.swift` 1, `Backend/Playback/PreloadStore.swift` 1, `Backend/SavedData/AppDataRegistry.swift` 1, `Backend/Store/Cache.swift` 1, `Core/Models/ChatThreads.swift` 1, `Core/Models/SocialReport.swift` 1, `Core/Support/AppAttestRequest.swift` 2

Uses: ModuleHash

- `static func sha256(_ data: Data) -> [UInt8]` (Core/Shared/Hashing.swift:9)
- `static func sha256Hex(_ data: Data) -> String` (Core/Shared/Hashing.swift:13)
- `static func sha256Hex(_ text: String) -> String` (Core/Shared/Hashing.swift:17)
- `static func md5Hex(_ text: String) -> String` (Core/Shared/Hashing.swift:21)

### InitialLetter (enum)

Declared: `Core/Shared/InitialLetter.swift:3`

Used by 2 files: `Views/Settings/BackendSettingsView.swift` 1, `Views/Shared/AvatarImage.swift` 4

Uses: Design, Design.Shared

- `static let darken: Double` (Core/Shared/InitialLetter.swift:4)
- `static func of(_ name: String) -> String` (Core/Shared/InitialLetter.swift:6)
- `static func size(for side: CGFloat) -> CGFloat` (Core/Shared/InitialLetter.swift:11)

### LRUCache (struct)

Declared: `Core/Shared/LRUCache.swift:1`; extended: `Core/Shared/LRUCache.swift:99`

Used by 1 files: `Backend/Store/Cache.swift` 6

- `private(set) var totalCost` (Core/Shared/LRUCache.swift:15)
- `init(limit: Int, costLimit: Int? = nil, eviction: Eviction = .leastRecent)` (Core/Shared/LRUCache.swift:17)
- `var count: Int` (Core/Shared/LRUCache.swift:23)
- `var keys: [Key]` (Core/Shared/LRUCache.swift:25)
- `mutating func value(for key: Key) -> Value?` (Core/Shared/LRUCache.swift:27)
- `func peek(_ key: Key) -> Value?` (Core/Shared/LRUCache.swift:34)
- `mutating func set(_ value: Value, for key: Key, cost: Int = 0) -> [Key]` (Core/Shared/LRUCache.swift:39)
- `mutating func removeValue(forKey key: Key) -> Bool` (Core/Shared/LRUCache.swift:49)
- `mutating func removeAll()` (Core/Shared/LRUCache.swift:55)
- `mutating func removeAll(where shouldRemove: (Key, Value) -> Bool) -> [Key]` (Core/Shared/LRUCache.swift:61)

### LRUCache.Eviction (enum)

Declared: `Core/Shared/LRUCache.swift:2`

Used by 1 files: `Backend/Store/Cache.swift` 1

Cases: leastRecent, oldestAdded, everything

### ListRowIDs (enum)

Declared: `Core/Shared/PagerPages.swift:15`

Used by 1 files: `Backend/Models/Models.swift` 1

Uses: PagerPages

- `static func distinct(_ ids: [String]) -> [String]` (Core/Shared/PagerPages.swift:16)

### ListeningRow (enum)

Declared: `Core/Shared/ListeningRow.swift:3`

Used by 1 files: `Views/Social/SocialView.swift` 2

- `static func notes<Note>(live: [Note]?, signedIn: Bool, samplesForSignedIn: Bool, samples: [Note]) -> [Note]` (Core/Shared/ListeningRow.swift:4)
- `static let samplesForSignedIn` (Core/Shared/ListeningRow.swift:11)
- `static let samplesForSignedIn` (Core/Shared/ListeningRow.swift:13)

### LoadingRing (enum)

Declared: `Core/Shared/LoadingRing.swift:3`

Used by 2 files: `Core/Shared/NoteMorph.swift` 1, `Views/Shared/LoadingRingView.swift` 11

- `static let spinPeriod` (Core/Shared/LoadingRing.swift:29)
- `static let tipPeriod` (Core/Shared/LoadingRing.swift:30)
- `static let turnPeriod` (Core/Shared/LoadingRing.swift:31)
- `static let loop` (Core/Shared/LoadingRing.swift:32)
- `static let tipLeast` (Core/Shared/LoadingRing.swift:33)
- `static let tipMost` (Core/Shared/LoadingRing.swift:34)
- `static let outerRim` (Core/Shared/LoadingRing.swift:35)
- `static let innerRim` (Core/Shared/LoadingRing.swift:36)
- `static let glass` (Core/Shared/LoadingRing.swift:38)
- `static func pose(at time: Double) -> Pose` (Core/Shared/LoadingRing.swift:47)
- `static func transform(at time: Double, side: Double) -> Transform` (Core/Shared/LoadingRing.swift:54)
- `static func transform(on date: Date, side: Double) -> Transform` (Core/Shared/LoadingRing.swift:58)
- `static func transform(_ pose: Pose, side: Double) -> Transform` (Core/Shared/LoadingRing.swift:62)
- `static func point(_ angle: Double, at pose: Pose) -> Point` (Core/Shared/LoadingRing.swift:76)
- `static func outline(at time: Double, points: Int = 72) -> [Point]` (Core/Shared/LoadingRing.swift:82)

### LoadingRing.Light (struct)

Declared: `Core/Shared/LoadingRing.swift:15`

Used by: no other file.

Uses: LoadingRing.Point, LoadingRing.Pose, LoadingRing.Transform

- `let at: Double` (Core/Shared/LoadingRing.swift:16)
- `let opacity: Double` (Core/Shared/LoadingRing.swift:17)

### LoadingRing.Point (struct)

Declared: `Core/Shared/LoadingRing.swift:10`

Used by 3 files: `Core/History/RoadLimits.swift` 2, `Core/Shared/NoteMorph.swift` 16, `Views/Shared/LoadingRingView.swift` 1

Uses: LoadingRing.Light, LoadingRing.Pose, LoadingRing.Transform

- `let x: Double` (Core/Shared/LoadingRing.swift:11)
- `let y: Double` (Core/Shared/LoadingRing.swift:12)

### LoadingRing.Pose (struct)

Declared: `Core/Shared/LoadingRing.swift:4`

Used by 1 files: `Views/Shared/LoadingRingView.swift` 1

Uses: LoadingRing.Light, LoadingRing.Point, LoadingRing.Transform

- `let spin: Double` (Core/Shared/LoadingRing.swift:5)
- `let tip: Double` (Core/Shared/LoadingRing.swift:6)
- `let turn: Double` (Core/Shared/LoadingRing.swift:7)

### LoadingRing.Transform (struct)

Declared: `Core/Shared/LoadingRing.swift:20`

Used by: no other file.

Uses: LoadingRing.Light, LoadingRing.Point, LoadingRing.Pose

- `let a: Double` (Core/Shared/LoadingRing.swift:21)
- `let b: Double` (Core/Shared/LoadingRing.swift:22)
- `let c: Double` (Core/Shared/LoadingRing.swift:23)
- `let d: Double` (Core/Shared/LoadingRing.swift:24)
- `let tx: Double` (Core/Shared/LoadingRing.swift:25)
- `let ty: Double` (Core/Shared/LoadingRing.swift:26)

### ModuleHash (enum)

Declared: `Core/Shared/Hashing.swift:32`

Used by 1 files: `Backend/Modules/ModuleEngine.swift` 2

Uses: Hashing

Cases: sha1, sha256, sha384, sha512, md5

- `init?(name: String)` (Core/Shared/Hashing.swift:35)
- `func digest(_ data: Data) -> Data` (Core/Shared/Hashing.swift:39)
- `func hmac(_ data: Data, key: Data) -> Data?` (Core/Shared/Hashing.swift:49)

### NoteMorph (enum)

Declared: `Core/Shared/NoteMorph.swift:3`

Used by 2 files: `Debug/NoteRingSections.swift` 1, `Views/Shared/LoadingRingView.swift` 7

Uses: LoadingRing, LoadingRing.Point

- `static let count` (Core/Shared/NoteMorph.swift:11)
- `static let settingKey` (Core/Shared/NoteMorph.swift:12)
- `static let period` (Core/Shared/NoteMorph.swift:13)
- `static let start` (Core/Shared/NoteMorph.swift:14)
- `static let noteHeight` (Core/Shared/NoteMorph.swift:15)
- `static let holeLength` (Core/Shared/NoteMorph.swift:16)
- `static let holeWidth` (Core/Shared/NoteMorph.swift:17)
- `static let holeTilt` (Core/Shared/NoteMorph.swift:18)
- `static func ring(band: Double) -> Outline` (Core/Shared/NoteMorph.swift:21)
- `static func wholeNote() -> Outline` (Core/Shared/NoteMorph.swift:25)
- `static func between(_ from: Outline, _ to: Outline, t: Double) -> Outline` (Core/Shared/NoteMorph.swift:30)
- `static func share(at time: Double) -> Double` (Core/Shared/NoteMorph.swift:34)
- `static func outline(at time: Double, from ring: Outline, to note: Outline) -> Outline` (Core/Shared/NoteMorph.swift:41)

### NoteMorph.Outline (struct)

Declared: `Core/Shared/NoteMorph.swift:6`

Used by 1 files: `Views/Shared/LoadingRingView.swift` 2

Uses: LoadingRing, LoadingRing.Point

- `let outer: [Point]` (Core/Shared/NoteMorph.swift:7)
- `let inner: [Point]` (Core/Shared/NoteMorph.swift:8)

### Notice (struct)

Declared: `Core/Shared/Notice.swift:3`

Used by 32 files: `Backend/Create/CreateService.swift` 5, `Backend/History/HistoryStore.swift` 6, `Backend/History/PlaylistMerge.swift` 1, `Backend/History/SessionRecorder.swift` 1, `Backend/Import/WebSessionImport/SpotifySession.swift` 1, `Backend/Library/MediaLibrary.swift` 1, `Backend/Search/SpotifyClient.swift` 2, `Backend/Support/Lantern+Shop.swift` 2, `Core/Create/DropUpload.swift` 3, `Core/Downloads/DownloadPlan.swift` 4, `Core/History/LibraryEditUndoText.swift` 1, `Core/History/OperationText.swift` 1, `Core/Import/SpotifyImportProblem.swift` 3, `Core/Import/WebSignIn.swift` 2, `Core/Library/LibraryImportWords.swift` 1, `Core/Playback/PlainReason.swift` 4, `Core/Playback/SourceBlock.swift` 1, `Core/Support/LanternOffer.swift` 3, `Views/Create/CreateView.swift` 7, `Views/Create/ReportSheet.swift` 2, `Views/History/HistoryMapView.swift` 1, `Views/History/HistorySessionPlays.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryView.swift` 2, `Views/Lyrics/AttachLyricsSheet.swift` 1, `Views/Search/SearchView+Playback.swift` 3, `Views/Search/SearchView.swift` 1, `Views/Settings/ExportifyImportView.swift` 3, `Views/Settings/UnlockSheet.swift` 1, `Views/Shared/Toast.swift` 3, `Views/Social/SocialChats.swift` 1, `Views/Stats/RadioView.swift` 2

Uses: ErrorNotice

- `let text: String` (Core/Shared/Notice.swift:4)
- `init(stringLiteral text: StaticString)` (Core/Shared/Notice.swift:6)
- `init(stringInterpolation: StringInterpolation)` (Core/Shared/Notice.swift:10)
- `var description: String` (Core/Shared/Notice.swift:18)
- `static func error(_ error: any Error) -> Notice?` (Core/Shared/Notice.swift:20)

### Notice.StringInterpolation (struct)

Declared: `Core/Shared/Notice.swift:24`

Used by: no other file.

Uses: ErrorNotice

- `init(literalCapacity: Int, interpolationCount: Int)` (Core/Shared/Notice.swift:27)
- `mutating func appendLiteral(_ literal: StaticString)` (Core/Shared/Notice.swift:31)
- `mutating func appendInterpolation(_ number: Int)` (Core/Shared/Notice.swift:35)
- `mutating func appendInterpolation(name: String)` (Core/Shared/Notice.swift:39)
- `mutating func appendInterpolation(_ notice: Notice)` (Core/Shared/Notice.swift:43)

### PagerPages (enum)

Declared: `Core/Shared/PagerPages.swift:3`

Used by 2 files: `Core/Album/AlbumShelf.swift` 2, `Views/Shared/SwipePager.swift` 2

Uses: ListRowIDs

- `static func shown(_ page: Int, count: Int) -> Int` (Core/Shared/PagerPages.swift:4)
- `static func built(around page: Int, count: Int) -> [Int]` (Core/Shared/PagerPages.swift:8)

### Picture (enum)

Declared: `Core/Shared/Picture.swift:19`

Used by: not traced (another type has the same name).

Uses: Design, Design.List, Design.Shared, PictureFit, PictureNest

- `static func corner(_ side: CGFloat, _ fit: PictureFit = .alone) -> CGFloat` (Core/Shared/Picture.swift:20)
- `static func rim(_ side: CGFloat, base: CGFloat) -> CGFloat` (Core/Shared/Picture.swift:40)
- `static func ring(around side: CGFloat, padding: CGFloat, _ fit: PictureFit = .alone) -> CGFloat` (Core/Shared/Picture.swift:45)
- `static func card(_ side: CGFloat) -> PictureNest` (Core/Shared/Picture.swift:49)
- `static func boxCorner(height: CGFloat) -> CGFloat` (Core/Shared/Picture.swift:56)
- `static func padding(_ side: CGFloat) -> CGFloat` (Core/Shared/Picture.swift:60)
- `static func columnPadding(_ width: CGFloat) -> CGFloat` (Core/Shared/Picture.swift:64)

### PictureFit (enum)

Declared: `Core/Shared/Picture.swift:3`

Used by 5 files: `Views/Settings/SettingRow.swift` 1, `Views/Shared/AnimatedCover.swift` 3, `Views/Shared/ArtworkView.swift` 4, `Views/Shared/AvatarImage.swift` 2, `Views/Social/SocialSample.swift` 2

Uses: Design, Design.List, Design.Shared, PictureNest

Cases: alone, inBox, inCard, cell, person, topBar, card

### PictureNest (struct)

Declared: `Core/Shared/Picture.swift:13`

Used by 1 files: `Views/Shared/PictureCardLooks.swift` 1

Uses: Design, Design.List, Design.Shared, PictureFit

- `let picture: CGFloat` (Core/Shared/Picture.swift:14)
- `let padding: CGFloat` (Core/Shared/Picture.swift:15)
- `let container: CGFloat` (Core/Shared/Picture.swift:16)

### ShareText (enum)

Declared: `Core/Shared/ShareText.swift:3`

Used by 13 files: `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/LocalAlbumView.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Create/CreateView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/SongListPage.swift` 1, `Views/Search/SearchView+Library.swift` 1, `Views/Search/SearchView+Rows.swift` 1, `Views/Shared/ShareKit.swift` 1, `Views/Shared/VideoHoldMenu.swift` 1, `Views/Social/SocialRecapReveal.swift` 1, `Views/Social/SocialView.swift` 1, `Views/Stats/RadioView.swift` 1

- `static func card(_ title: String, _ artist: String) -> String` (Core/Shared/ShareText.swift:4)
- `static func album(_ title: String, _ artist: String, trackTitles: [String]) -> String` (Core/Shared/ShareText.swift:6)

### SheetFit (enum)

Declared: `Core/Shared/SheetFit.swift:3`

Used by 1 files: `Views/Shared/SheetHeights.swift` 12

- `static func listNeed(content: CGSize, insetTop: CGFloat, container: CGSize) -> CGFloat?` (Core/Shared/SheetFit.swift:51)
- `static func heights(after old: Heights, need: CGFloat?, list: Bool, screen: Screen) -> Heights` (Core/Shared/SheetFit.swift:56)

### SheetFit.BottomButtons (struct)

Declared: `Core/Shared/SheetFit.swift:17`

Used by 1 files: `Views/Shared/SheetHeights.swift` 1

Uses: SheetFit.Fitter, SheetFit.Footer, SheetFit.Heights, SheetFit.Screen

- `init()` (Core/Shared/SheetFit.swift:20)
- `var footer: Footer` (Core/Shared/SheetFit.swift:22)
- `mutating func measured(_ height: CGFloat)` (Core/Shared/SheetFit.swift:24)

### SheetFit.Fitter (struct)

Declared: `Core/Shared/SheetFit.swift:64`

Used by 1 files: `Views/Shared/SheetHeights.swift` 1

Uses: SheetFit.BottomButtons, SheetFit.Footer, SheetFit.Heights, SheetFit.Screen

- `private(set) var heights` (Core/Shared/SheetFit.swift:65)
- `mutating func footer(_ footer: Footer, screen: Screen)` (Core/Shared/SheetFit.swift:71)
- `mutating func own(_ height: CGFloat, screen: Screen)` (Core/Shared/SheetFit.swift:72)
- `mutating func room(_ height: CGFloat, screen: Screen)` (Core/Shared/SheetFit.swift:73)
- `mutating func list(_ need: CGFloat?, screen: Screen)` (Core/Shared/SheetFit.swift:74)

### SheetFit.Footer (enum)

Declared: `Core/Shared/SheetFit.swift:27`

Used by: no other file.

Uses: SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Heights, SheetFit.Screen

Cases: none, pending, measured

- `var height: CGFloat` (Core/Shared/SheetFit.swift:32)
- `static func of(_ measured: CGFloat?) -> Footer` (Core/Shared/SheetFit.swift:37)
- `static func combined(_ a: Footer, _ b: Footer) -> Footer` (Core/Shared/SheetFit.swift:41)

### SheetFit.Heights (enum)

Declared: `Core/Shared/SheetFit.swift:4`

Used by 1 files: `Views/Shared/SheetHeights.swift` 1

Uses: SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Footer, SheetFit.Screen

Cases: measuring, fits, grows

- `var showsDragBar: Bool` (Core/Shared/SheetFit.swift:9)

### SheetFit.Screen (struct)

Declared: `Core/Shared/SheetFit.swift:12`

Used by 1 files: `Views/Shared/SheetHeights.swift` 3

Uses: SheetFit.BottomButtons, SheetFit.Fitter, SheetFit.Footer, SheetFit.Heights

- `var full: CGFloat` (Core/Shared/SheetFit.swift:13)
- `var medium: CGFloat` (Core/Shared/SheetFit.swift:14)

### SongLength (enum)

Declared: `Core/Shared/SongLength.swift:3`

Used by 23 files: `Backend/Artwork/LyricClipRenderer.swift` 1, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Create/CreateService.swift` 1, `Backend/History/SessionRecorder.swift` 1, `Backend/LastFM/LastFMClient.swift` 2, `Backend/Library/LibraryScanner.swift` 1, `Backend/Library/PlayHistoryStore.swift` 1, `Backend/Models/Models.swift` 1, `Backend/Modules/ModuleEngine.swift` 1, `Backend/Search/PlaybackResolver.swift` 2, `Core/Tracker/TrackerRules+Text.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 1, `Views/Album/AlbumPresentation.swift` 3, `Views/Album/AlbumRowDownloads.swift` 1, `Views/History/HistoryPieces.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 3, `Views/NowPlaying/SongCommentsViews.swift` 9, `Views/QueueTab/DuplicatesView.swift` 1, `Vitrine/VitrineNowPlayingAdapter.swift` 1

- `static let longest: TimeInterval` (Core/Shared/SongLength.swift:4)
- `static func usable(_ seconds: TimeInterval?) -> TimeInterval?` (Core/Shared/SongLength.swift:6)
- `static func reported(seconds: Any?, milliseconds: Any?) -> TimeInterval?` (Core/Shared/SongLength.swift:11)
- `static func whole(_ seconds: TimeInterval?) -> Int` (Core/Shared/SongLength.swift:16)
- `static func clock(_ seconds: TimeInterval) -> String` (Core/Shared/SongLength.swift:20)
- `static func text(_ seconds: TimeInterval?) -> String?` (Core/Shared/SongLength.swift:26)

### SongSwipe (enum)

Declared: `Core/Shared/SongSwipe.swift:3`

Used by 1 files: `Views/NowPlaying/UpNextList.swift` 2

- `static func deleteReveal(base: CGFloat, travel: CGFloat, reach: CGFloat) -> CGFloat` (Core/Shared/SongSwipe.swift:4)
- `static func deleteOpens(offset: CGFloat, travel: CGFloat, reveal: CGFloat) -> Bool` (Core/Shared/SongSwipe.swift:8)

### StoreLookup (enum)

Declared: `Core/Shared/StoreLookup.swift:3`

Used by 4 files: `Backend/Lyrics/LyricsService.swift` 1, `Backend/Search/SearchService.swift` 1, `Backend/Store/Cache.swift` 3, `Core/Create/SocialSongFind.swift` 1

Uses: CacheMisses, CacheMisses.Growth

Cases: fresh, stale, notReady

- `var value: Value?` (Core/Shared/StoreLookup.swift:8)

### ToastTop (enum)

Declared: `Core/Shared/ToastTop.swift:3`

Used by 1 files: `Views/Shared/Toast.swift` 1

- `static func y(safeTop: CGFloat, nowPlayingOpen: Bool, customBars: [CGFloat], barBottom: CGFloat?, barHidden: Bool) -> CGFloat` (Core/Shared/ToastTop.swift:4)

## Extensions here of types from elsewhere

### Error (a system type)

Extended in: `Core/Shared/Cancellation.swift:3`

- `var isCancellation: Bool` (Core/Shared/Cancellation.swift:4)

### LRUEntry (a system type)

Extended in: `Core/Shared/LRUCache.swift:108`


### Sequence (a system type)

Extended in: `Core/Shared/Hex.swift:3`

- `var hex: String` (Core/Shared/Hex.swift:4)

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

### boxCorner (2 types)

- Design.List: `Core/Shared/Design.swift:15`
- Picture: `Core/Shared/Picture.swift:56`

### built (2 types)

- PagerPages: `Core/Shared/PagerPages.swift:8`
- RoadManifest: `Core/History/RoadPack.swift:55`

### caption (6 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:33`
- Design.TextSize: `Core/Shared/Design.swift:54`
- PickListPopover: `Views/Shared/ArrowPopover.swift:45`
- SocialMessage: `Views/Social/SocialChatPage.swift:12`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:74`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:212`

### card (5 types)

- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:100`
- Design.Corner: `Core/Shared/Design.swift:49`
- Picture: `Core/Shared/Picture.swift:49`
- ShareText: `Core/Shared/ShareText.swift:4`
- SocialRecap: `Views/Social/SocialSample.swift:103`

### chain (2 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:19`
- LibraryLedger: `Backend/History/LibraryLedger.swift:135`

### chevronSize (2 types)

- Design.Search: `Core/Shared/Design.swift:482`
- Design.Stats: `Core/Shared/Design.swift:625`

### clock (11 types)

- ChatThreads: `Core/Models/ChatThreads.swift:135`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:33`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:51`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:180`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:29`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:144`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:68`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:477`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:241`
- SongLength: `Core/Shared/SongLength.swift:20`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:75`

### commentWaveExpandedHeight (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:308`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:217`

### commentWaveHeight (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:309`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:216`

### commentsOpenDrop (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:307`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:125`

### container (2 types)

- PictureNest: `Core/Shared/Picture.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:22`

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

### data (5 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:4`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:10`
- BoundedIntake.Outcome: `Core/Shared/BoundedIntake.swift:72`
- FileDefaults: `Backend/Settings/FileDefaults.swift:67`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:7`

### distinct (2 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:197`
- ListRowIDs: `Core/Shared/PagerPages.swift:16`

### error (4 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:199`
- Notice: `Core/Shared/Notice.swift:20`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:31`
- SafeLog: `Core/Support/SafeLog.swift:4`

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

### fits (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:160`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:90`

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

### full (3 types)

- CleanStep: `Core/Clean/CleanRun.swift:8`
- RevisionItems: `Core/History/HistoryModels.swift:56`
- SheetFit.Screen: `Core/Shared/SheetFit.swift:13`

### gap (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:16`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:324`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:19`
- Lantern: `Backend/Support/Lantern+Device.swift:44`
- MediaGrid: `Views/Library/LibraryListsView.swift:5`
- PageCard: `Views/Shared/SwipePager.swift:286`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:4`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:87`

### glass (4 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:12`
- BottomStack: `Core/Shared/BottomStack.swift:73`
- LoadingRing: `Core/Shared/LoadingRing.swift:38`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:86`

### headerGap (2 types)

- ChatThreads: `Core/Models/ChatThreads.swift:56`
- Design.Unlock: `Core/Shared/Design.swift:460`

### height (5 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:36`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:7`
- GlassField: `Views/Shared/ToolbarChrome.swift:224`
- PageCard: `Views/Shared/SwipePager.swift:282`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:32`

### heights (3 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:18`
- SheetFit: `Core/Shared/SheetFit.swift:56`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:65`

### hex (3 types)

- ModuleOrigin: `Core/Modules/ModuleMoves.swift:53`
- PushRules: `Core/Support/PushRules.swift:6`
- Sequence: `Core/Shared/Hex.swift:4`

### hidden (5 types)

- BottomStack.Layer: `Core/Shared/BottomStack.swift:47`
- HomeChrome: `Core/Library/HomePage.swift:91`
- LibraryChromeState: `Views/Library/LibraryView.swift:56`
- StatsChromeState: `Views/Stats/RadioView.swift:11`
- ToastTopBarHiding: `Views/Shared/Toast.swift:224`

### isGoodAnswer (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:156`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:85`

### isWebAddress (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:164`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:94`

### keys (7 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:11`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:23`
- ArtistCredit: `Core/Search/ArtistCredit.swift:5`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:5`
- FileDefaults: `Backend/Settings/FileDefaults.swift:61`
- LRUCache: `Core/Shared/LRUCache.swift:25`
- SentKeys: `Core/Models/SocialReport.swift:89`

### lane (2 types)

- BottomStack: `Core/Shared/BottomStack.swift:81`, `Core/Shared/BottomStack.swift:94`
- MiniBarFrame: `Views/Onboarding/Tips.swift:245`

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

### longest (4 types)

- CleanFadeCheck: `Backend/Clean/CleanPipeline.swift:223`
- EmailCode: `Core/Create/EmailCode.swift:5`
- SongLength: `Core/Shared/SongLength.swift:4`
- TagText: `Core/Support/TagText.swift:4`

### longestWait (2 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:23`, `Core/Shared/StoreLookup.swift:26`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:10`

### look (6 types)

- Dissolve: `Core/Shared/Dissolve.swift:12`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:19`
- PictureCard: `Views/Shared/ArtworkView.swift:68`
- PictureColumnCard: `Views/Shared/ArtworkView.swift:87`
- SettingsTopBarButton: `Views/Shared/ToolbarChrome.swift:99`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:110`

### maxX (2 types)

- BottomStack.Lane: `Core/Shared/BottomStack.swift:6`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:18`

### medium (2 types)

- Design.Corner: `Core/Shared/Design.swift:47`
- SheetFit.Screen: `Core/Shared/SheetFit.swift:14`

### minX (2 types)

- BottomStack.Lane: `Core/Shared/BottomStack.swift:5`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:17`

### missed (2 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:63`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:13`

### moved (7 types)

- ClipHold: `Core/Shared/ClipHold.swift:30`
- LibraryArchive: `Core/Library/LibraryArchive.swift:4`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:236`
- OperationSummary: `Core/History/HistoryModels.swift:83`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:6`
- ScreenLaunch: `Debug/ScreenLaunch.swift:71`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:65`

### notes (4 types)

- AppleSearchSuggestions.AlbumFacts: `Backend/Search/AppleSearchSuggestions.swift:112`
- ListeningRow: `Core/Shared/ListeningRow.swift:4`
- SocialNotesRow: `Views/Social/SocialView.swift:290`
- SocialSample: `Views/Social/SocialSample.swift:254`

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

### opacity (3 types)

- Dissolve.Look: `Core/Shared/Dissolve.swift:5`
- LoadingRing.Light: `Core/Shared/LoadingRing.swift:17`
- MapBubblePlace: `Core/History/MapBubble.swift:17`

### outline (2 types)

- LoadingRing: `Core/Shared/LoadingRing.swift:82`
- NoteMorph: `Core/Shared/NoteMorph.swift:41`

### own (2 types)

- SheetFit.Fitter: `Core/Shared/SheetFit.swift:72`
- SongCover.Facts: `Core/Artwork/SongCover.swift:40`

### padding (4 types)

- MapBubble: `Core/History/MapBubble.swift:25`
- Picture: `Core/Shared/Picture.swift:60`
- PictureNest: `Core/Shared/Picture.swift:15`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:12`

### pageDotSize (2 types)

- Design.Onboarding: `Core/Shared/Design.swift:430`
- Design.Stats: `Core/Shared/Design.swift:639`

### peek (8 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Core/Shared/LRUCache.swift:34`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:108`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Shelf: `Backend/Store/Cache.swift:341`
- Store: `Backend/Store/Cache.swift:102`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

### period (2 types)

- NoteMorph: `Core/Shared/NoteMorph.swift:13`
- SessionCalendar: `Core/History/ListeningSession.swift:222`

### picture (5 types)

- FLACTags: `Core/AudioFiles/FLACTags.swift:47`
- PickListPopover: `Views/Shared/ArrowPopover.swift:46`
- PictureNest: `Core/Shared/Picture.swift:14`
- SongCover.Shown: `Core/Artwork/SongCover.swift:25`
- View: `Views/Shared/ArtworkView.swift:120`, `Views/Shared/ArtworkView.swift:124`

### pillHeight (2 types)

- Design.Create: `Core/Shared/Design.swift:191`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:5`

### point (2 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:8`
- LoadingRing: `Core/Shared/LoadingRing.swift:76`

### putBack (3 types)

- ClipHold: `Core/Shared/ClipHold.swift:36`
- ClipRelease: `Core/Shared/ClipRelease.swift:37`
- RowUnclip.UnclipView: `Views/Album/AlbumActionRow.swift:471`

### release (8 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:6`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:37`
- ArtToy: `Core/Album/ArtToy.swift:53`
- ClipRelease: `Core/Shared/ClipRelease.swift:12`, `Core/Shared/ClipRelease.swift:29`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:219`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:676`
- PageSwipeState: `Views/Shared/SwipePager.swift:216`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:50`

### removeAll (6 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:92`
- LRUCache: `Core/Shared/LRUCache.swift:55`, `Core/Shared/LRUCache.swift:61`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:184`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:153`
- Shelf: `Backend/Store/Cache.swift:365`, `Backend/Store/Cache.swift:373`
- StoreDisk: `Backend/Store/StoreDisk.swift:60`

### rest (2 types)

- BottomStack: `Core/Shared/BottomStack.swift:66`
- BottomStack.Memory: `Core/Shared/BottomStack.swift:34`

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

### ring (5 types)

- CleanBook: `Core/Clean/CleanRun.swift:44`
- CleanJobs: `Backend/Clean/CleanJobs.swift:17`
- Design.Unlock: `Core/Shared/Design.swift:464`
- NoteMorph: `Core/Shared/NoteMorph.swift:21`
- Picture: `Core/Shared/Picture.swift:45`

### room (5 types)

- BottomStack: `Core/Shared/BottomStack.swift:123`
- BottomStack.ScrollRoom: `Core/Shared/BottomStack.swift:107`
- FolderTrim: `Core/Artwork/FolderTrim.swift:21`
- MapBubble: `Core/History/MapBubble.swift:31`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:73`

### rowPadding (2 types)

- Design.Unlock: `Core/Shared/Design.swift:466`
- StatsLook: `Views/Shared/StatsLook.swift:125`

### rowPitch (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:9`
- Design.Album: `Core/Shared/Design.swift:145`

### ruleLeading (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:7`
- Design.Album: `Core/Shared/Design.swift:146`

### ruleTrailing (2 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:8`
- Design.Album: `Core/Shared/Design.swift:147`

### scale (4 types)

- Dissolve.Look: `Core/Shared/Dissolve.swift:6`
- PageCard: `Views/Shared/SwipePager.swift:285`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:43`
- RoadPack: `Core/History/RoadPack.swift:12`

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

### settingKey (2 types)

- NoteMorph: `Core/Shared/NoteMorph.swift:12`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:9`

### share (6 types)

- BackroomCodeImage: `Views/Social/SocialProfileCode.swift:123`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:101`
- MapBubble: `Core/History/MapBubble.swift:29`
- NoteMorph: `Core/Shared/NoteMorph.swift:34`
- StatsShareBar: `Views/Shared/StatsLook.swift:107`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:30`

### shows (8 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:88`
- LanternAsk: `Core/Support/LanternOffer.swift:51`
- LoadingSong: `Core/Playback/PlaybackRules.swift:122`
- LyricReload: `Core/Lyrics/LyricReload.swift:31`
- OfflineCopyHint: `Core/Playback/OfflineCopyHint.swift:4`
- SongLoading: `Backend/Playback/StartPlayback.swift:105`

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

### small (2 types)

- Design.Control: `Core/Shared/Design.swift:20`
- Design.Corner: `Core/Shared/Design.swift:46`

### spin (2 types)

- ArtToy: `Core/Album/ArtToy.swift:5`
- LoadingRing.Pose: `Core/Shared/LoadingRing.swift:5`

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

### suggestionRowHeight (2 types)

- Design.Search: `Core/Shared/Design.swift:493`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:30`

### swipeTextGap (2 types)

- Design.NowPlaying: `Core/Shared/Design.swift:376`
- NowPlayingView: `Views/NowPlaying/NowPlayingView+Title.swift:14`

### tap (4 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:48`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:93`
- Design.Control: `Core/Shared/Design.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:417`

### tip (3 types)

- LoadingRing.Pose: `Core/Shared/LoadingRing.swift:6`
- SlidingPageTitle: `Views/Shared/SwipePager.swift:429`
- WebImportSite: `Core/Import/LibraryImportFile.swift:43`

### top (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- Design.Unlock: `Core/Shared/Design.swift:469`
- MapDay: `Core/History/MapDays.swift:16`
- MapDays: `Core/History/MapDays.swift:47`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`

### trailing (8 types)

- BottomStack.Insets: `Core/Shared/BottomStack.swift:12`
- MessageBar: `Views/Shared/MessageBar.swift:7`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:21`
- PictureCard: `Views/Shared/ArtworkView.swift:69`
- SettingsArtRow: `Views/Settings/SettingRow.swift:57`
- SettingsSongRow: `Views/Settings/SettingRow.swift:25`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:61`
- StatsRow: `Views/Shared/StatsLook.swift:67`

### transform (2 types)

- LoadingRing: `Core/Shared/LoadingRing.swift:54`, `Core/Shared/LoadingRing.swift:58`, `Core/Shared/LoadingRing.swift:62`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:408`

### usable (2 types)

- AppAttestRequest: `Core/Support/AppAttestRequest.swift:70`
- SongLength: `Core/Shared/SongLength.swift:6`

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

### wait (3 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:83`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:22`
- Work.Latch: `Backend/Work/Work.swift:21`

### whole (2 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:6`
- SongLength: `Core/Shared/SongLength.swift:16`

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
