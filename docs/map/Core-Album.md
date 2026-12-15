# Core-Album

Folder `Backroom/Core/Album`: 3 files, 5 types, 18 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (1).

Its types are used from: Views-Album (5), Views-Artist (1).

## Files

- `Core/Album/AlbumDockPath.swift`: AlbumDockPath
- `Core/Album/AlbumHeaderLayout.swift`: AlbumHeaderLayout
- `Core/Album/AlbumShelf.swift`: AlbumShelf, AlbumShelfOrder, PagerArrows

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

### arrows (2 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:17`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:292`

### at (16 types)

- ChatLine: `Core/Models/ChatThreads.swift:30`
- HistoryStore.UndoOffer: `Backend/History/HistoryStore.swift:16`
- InboxEvent: `Core/Models/InboxGroups.swift:12`
- InboxNotice: `Core/Models/InboxNotices.swift:42`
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
- SocialReport: `Core/Models/SocialReport.swift:21`
- UndoLink: `Core/History/HistoryModels.swift:122`

### back (2 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:21`
- TourController: `Views/Onboarding/Tour.swift:134`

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

### index (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:68`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:70`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:97`

### none (4 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:24`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:9`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:88`
- SongCover.Shown: `Core/Artwork/SongCover.swift:14`

### point (2 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:8`
- LoadingRing: `Core/Shared/LoadingRing.swift:76`

### releases (3 types)

- AlbumShelfOrder: `Core/Album/AlbumShelf.swift:34`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:47`
- OnlineAlbum: `Views/Album/OnlineAlbumView.swift:340`

### start (25 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:25`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:122`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:221`
- Lantern: `Backend/Support/Lantern+Device.swift:68`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:40`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:8`
- LyricWord: `Core/Models/MusicModels.swift:156`
- NetworkPath: `Backend/Playback/NetworkPath.swift:51`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:6`
- PlaySession: `Core/History/PlaySessions.swift:7`
- PushDevices: `Backend/Support/PushDevices.swift:18`
- ScreenLaunch: `Debug/ScreenLaunch.swift:54`
- ScreenPictures: `Debug/ScreenPictures.swift:23`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:9`
- SocialListening: `Views/Social/SocialProfile.swift:311`
- StatsDay: `Core/Stats/PlayStats.swift:101`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:119`
