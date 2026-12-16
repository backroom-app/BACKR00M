# Core-Album

Folder `Backroom/Core/Album`: 4 files, 6 types, 42 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (1).

Its types are used from: Views-Album (6), Views-Artist (1).

## Files

- `Core/Album/AlbumDockPath.swift`: AlbumDockPath
- `Core/Album/AlbumHeaderLayout.swift`: AlbumHeaderLayout
- `Core/Album/AlbumShelf.swift`: AlbumShelf, AlbumShelfOrder, PagerArrows
- `Core/Album/ArtToy.swift`: ArtToy

## Types

### AlbumDockPath (enum)

Declared: `Core/Album/AlbumDockPath.swift:3`

Used by 1 files: `Views/Album/AlbumRowDownloads.swift` 4

- `static func start(_ home: CGPoint, dock: CGRect) -> CGPoint` (Core/Album/AlbumDockPath.swift:4)
- `static func point(from: CGPoint, to: CGPoint, progress: CGFloat) -> CGPoint` (Core/Album/AlbumDockPath.swift:8)
- `static func glass(from start: CGSize, to end: CGSize, progress: CGFloat) -> CGSize` (Core/Album/AlbumDockPath.swift:12)
- `static func labelShare(_ progress: CGFloat) -> CGFloat` (Core/Album/AlbumDockPath.swift:18)

### AlbumHeaderLayout (enum)

Declared: `Core/Album/AlbumHeaderLayout.swift:3`

Used by 1 files: `Views/Album/AlbumDetailView+Header.swift` 3

Cases: square, fullBleed

- `static func choose(hasTallCover: Bool, animatedCoversOn: Bool, isPlaylist: Bool) -> AlbumHeaderLayout` (Core/Album/AlbumHeaderLayout.swift:7)
- `static func coverHeight(width: CGFloat, titleBlockHeight: CGFloat) -> CGFloat` (Core/Album/AlbumHeaderLayout.swift:11)
- `static func fadeStart(coverHeight: CGFloat) -> CGFloat` (Core/Album/AlbumHeaderLayout.swift:15)

### AlbumShelf (struct)

Declared: `Core/Album/AlbumShelf.swift:3`

Used by 1 files: `Views/Album/OnlineAlbumView.swift` 5

Uses: AlbumShelfOrder, PagerArrows, PagerPages

- `let entries: [Entry]` (Core/Album/AlbumShelf.swift:4)
- `let index: Int` (Core/Album/AlbumShelf.swift:5)
- `init(_ entries: [Entry], at index: Int)` (Core/Album/AlbumShelf.swift:7)
- `init?(_ entries: [Entry], opening id: String, by key: (Entry) -> String)` (Core/Album/AlbumShelf.swift:12)
- `var arrows: PagerArrows` (Core/Album/AlbumShelf.swift:17)

### AlbumShelfOrder (enum)

Declared: `Core/Album/AlbumShelf.swift:33`

Used by 2 files: `Views/Album/OnlineAlbumView.swift` 3, `Views/Artist/OnlineArtistView.swift` 2

Uses: AlbumShelf, PagerArrows, PagerPages

- `static func releases<Item>(_ items: [Item], id: (Item) -> String, versions: (Item) -> [Item]) -> [Item]` (Core/Album/AlbumShelf.swift:34)
- `static func oneEach<Item>(_ items: [Item], keeping kept: Set<String>, id: (Item) -> String, name: (Item) -> String, isExplicit: (Item) -> Bool) -> [Item]` (Core/Album/AlbumShelf.swift:45)

### ArtToy (struct)

Declared: `Core/Album/ArtToy.swift:3`

Used by 1 files: `Views/Album/HeaderArtToy.swift` 1

- `var angle: Double` (Core/Album/ArtToy.swift:4)
- `var spin: Double` (Core/Album/ArtToy.swift:5)
- `var x: Double` (Core/Album/ArtToy.swift:6)
- `var y: Double` (Core/Album/ArtToy.swift:7)
- `var vx: Double` (Core/Album/ArtToy.swift:8)
- `var vy: Double` (Core/Album/ArtToy.swift:9)
- `private(set) var held` (Core/Album/ArtToy.swift:10)
- `static let flingSpeed: Double` (Core/Album/ArtToy.swift:15)
- `static let maxSpin: Double` (Core/Album/ArtToy.swift:16)
- `static let lean: Double` (Core/Album/ArtToy.swift:17)
- `static let friction: Double` (Core/Album/ArtToy.swift:18)
- `static let catchSpeed: Double` (Core/Album/ArtToy.swift:19)
- `static let nearMiddle: Double` (Core/Album/ArtToy.swift:20)
- `static let homeStiffness: Double` (Core/Album/ArtToy.swift:21)
- `static let homeDamping: Double` (Core/Album/ArtToy.swift:22)
- `static let uprightStiffness: Double` (Core/Album/ArtToy.swift:23)
- `static let uprightDamping: Double` (Core/Album/ArtToy.swift:24)
- `static let tick: Double` (Core/Album/ArtToy.swift:25)
- `static let longestFrame: Double` (Core/Album/ArtToy.swift:26)
- `var resting: Bool` (Core/Album/ArtToy.swift:28)
- `mutating func hold(at point: CGPoint, center: CGPoint)` (Core/Album/ArtToy.swift:32)
- `mutating func move(to point: CGPoint, center: CGPoint, reduceMotion: Bool)` (Core/Album/ArtToy.swift:42)
- `mutating func release(at point: CGPoint, velocity: CGSize, center: CGPoint, reduceMotion: Bool)` (Core/Album/ArtToy.swift:53)
- `mutating func advance(_ seconds: Double)` (Core/Album/ArtToy.swift:78)

### PagerArrows (struct)

Declared: `Core/Album/AlbumShelf.swift:20`

Used by 1 files: `Views/Album/OnlineAlbumView.swift` 3

Uses: AlbumShelf, AlbumShelfOrder, PagerPages

- `var back` (Core/Album/AlbumShelf.swift:21)
- `var forward` (Core/Album/AlbumShelf.swift:22)
- `static let none` (Core/Album/AlbumShelf.swift:24)
- `static func at(_ index: Int, count: Int) -> PagerArrows` (Core/Album/AlbumShelf.swift:26)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### advance (2 types)

- ArtToy: `Core/Album/ArtToy.swift:78`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+QueueEdits.swift:153`

### arrows (2 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:17`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:292`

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
- SpeedTick: `Views/History/HistoryMapPieces.swift:300`
- SpeedingMark: `Core/History/Speeding.swift:4`
- TrailFix: `Core/History/TrailFilter.swift:15`
- TrailPoint: `Core/History/TrailFilter.swift:6`
- UndoLink: `Core/History/HistoryModels.swift:122`

### back (2 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:21`
- TourController: `Views/Onboarding/Tour.swift:140`

### choose (4 types)

- AlbumHeaderLayout: `Core/Album/AlbumHeaderLayout.swift:7`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:78`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:28`
- SongComments: `Views/NowPlaying/SongComments.swift:402`

### entries (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:4`
- CacheRow: `Backend/Support/WorkActivity.swift:214`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:684`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:31`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:12`
- SoundCloudLibrary.PlaylistObject: `Core/Import/WebSession/SoundCloudLibrary.swift:21`
- ZIPDirectory: `Core/Library/ZIPDirectory.swift:24`

### forward (2 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:22`
- RealFFT: `Backend/Clean/CleanAudio.swift:126`

### glass (4 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:12`
- BottomStack: `Core/Shared/BottomStack.swift:73`
- LoadingRing: `Core/Shared/LoadingRing.swift:38`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:86`

### held (4 types)

- ArtToy: `Core/Album/ArtToy.swift:10`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:477`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:93`
- ReorderLock: `Views/Library/LibraryAlbumOrdering.swift:49`

### hold (3 types)

- ArtToy: `Core/Album/ArtToy.swift:32`
- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:107`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:23`

### index (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:68`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:70`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:103`

### lean (2 types)

- ArtToy: `Core/Album/ArtToy.swift:17`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:400`

### move (8 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtToy: `Core/Album/ArtToy.swift:42`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- BarWatch: `Core/Shared/BarMotion.swift:47`, `Core/Shared/BarMotion.swift:72`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:166`

### none (4 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:24`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:9`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:90`
- SongCover.Shown: `Core/Artwork/SongCover.swift:14`

### point (2 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:8`
- LoadingRing: `Core/Shared/LoadingRing.swift:76`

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
- OnlineAlbum: `Views/Album/OnlineAlbumView.swift:340`

### spin (2 types)

- ArtToy: `Core/Album/ArtToy.swift:5`
- LoadingRing.Pose: `Core/Shared/LoadingRing.swift:5`

### tick (5 types)

- ArtToy: `Core/Album/ArtToy.swift:25`
- MapCameraClock: `Views/History/HistoryMapView.swift:210`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:335`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+Tick.swift:25`
- SheetSpike: `Debug/LaunchHooks.swift:499`

### x (3 types)

- ArtToy: `Core/Album/ArtToy.swift:6`
- LoadingRing.Point: `Core/Shared/LoadingRing.swift:11`
- MapXY: `Core/History/MapBubble.swift:4`

### y (4 types)

- ArtToy: `Core/Album/ArtToy.swift:7`
- LoadingRing.Point: `Core/Shared/LoadingRing.swift:12`
- MapXY: `Core/History/MapBubble.swift:5`
- ToastTop: `Core/Shared/ToastTop.swift:4`
