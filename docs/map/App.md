# App

Folder `Backroom/App`: 3 files, 7 types, 14 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-NowPlaying (14), Debug (11), Views-Onboarding (10), Backend-Support (6), Views-Shared (6), Backend-Artwork (3), Backend-Create (3), Backend-Library (3), Views-Social (3), Backend-Playback (2), Backend-Search (2), Backend-Settings (2), Backend-State (2), Core-Models (2), Views-Album (2), Views-Library (2), Backend-Lyrics (1), Backend-Modules (1), Backend-Store (1), Core-Library (1), Views-Create (1), Views-MCUIHost (1), Views-QueueTab (1), Views-Stats (1), Views-Trackers (1).

Its types are used from: Debug (4), Views-Trackers (2), Backend-Library (1), Backend-Playback (1), Views-Album (1), Views-NowPlaying (1), Views-Onboarding (1), Views-Settings (1).

## Files

- `App/BackroomApp.swift`: AMRFileListDump, BackroomApp, HangStack, LaunchProbe
- `App/BuildStamp.swift`: BuildStamp
- `App/ContentView.swift`: AppTab, ContentView

## Types

### AMRFileListDump (enum)

Declared: `App/BackroomApp.swift:303`

Used by: no other file.

Uses: AlbumFactsStore, AnimatedArtworkService, AppDataRegistry, AppRouter, AppTips, AppleSearchSuggestions, BackdropTuning, BackroomApp, BakeSelfTest, BuildStamp, ContentView, CreateService, FileDefaults, FirstLaunchView, FreezeLog, HandIcons, HangStack, Lantern, LastTouch, LaunchHooks, LaunchProbe, LibraryMirrors, LyricsService, MediaItem, MenuLabView, ModuleRegistry, MusicBackend, OnboardingView, PrivateSymbol, ScreenLaunch, ScreenPictures, SocialFriends.State, SocialLinkAlert, SocialLinkOpener, SocialListening, TouchLog, TouchLogProbe, TourController, TrailingSwipeMarker.View, Work, Work.Latch

- `static func run()` (App/BackroomApp.swift:304)

### AppTab (enum)

Declared: `App/ContentView.swift:6`

Used by 2 files: `Debug/LaunchHooks.swift` 1, `Views/Onboarding/Tour.swift` 3

Uses: AlbumEditPanel.Tab, AlbumVersionsPage, AppRouter, ArtworkCache, ArtworkLoader, CenteredIconTipStyle, ContentView, CreateView, Haptics, HomeExploreView, HomePage, HomeUnread, LNPopupSkipGate, Lantern, LaunchHooks, LaunchProbe, LibraryState, LibraryView, LocalAlbum, LocalSearchIndex, MCUISession, MediaItem, MenuHealth, MiniBarFrame, MiniBarLoading, MiniBarMenu, MiniBarTip, MiniBarTipAnchor, ModSettings, MusicBackend, NativeMiniPlayerAccessory, NowPlayingHost, NowPlayingHostMount, NowPlayingScreen, OfflineDownloadManager, PopupBarMinimizationWatch, PopupBarProgressSink, PopupBarTransport, PopupCloseProbe, PopupTransitionProgress, QueueTabView, RadioView, SocialFriends.State, TabBarStripBlocker, TouchLog, TrailingSwipeMarker.View, TransitionFrameCapture, Work

Cases: home, radio, library, create, queue

- `static var libraryTabIcon: String` (App/ContentView.swift:10)

### BackroomApp (struct)

Declared: `App/BackroomApp.swift:5`

Used by: no other file.

Uses: AMRFileListDump, AlbumFactsStore, AnimatedArtworkService, AppDataRegistry, AppRouter, AppTips, AppleSearchSuggestions, BackdropTuning, BakeSelfTest, BuildStamp, ContentView, CreateService, FileDefaults, FirstLaunchView, FreezeLog, HandIcons, HangStack, Lantern, LastTouch, LaunchHooks, LaunchProbe, LibraryMirrors, LyricsService, MediaItem, MenuLabView, ModuleRegistry, MusicBackend, OnboardingView, PrivateSymbol, ScreenLaunch, ScreenPictures, SocialFriends.State, SocialLinkAlert, SocialLinkOpener, SocialListening, TouchLog, TouchLogProbe, TourController, TrailingSwipeMarker.View, Work, Work.Latch

- `init()` (App/BackroomApp.swift:11)
- `var body: some Scene` (App/BackroomApp.swift:181)

### BuildStamp (enum)

Declared: `App/BuildStamp.swift:3`

Used by 3 files: `App/BackroomApp.swift` 2, `Debug/TouchLog.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

- `static let commit` (App/BuildStamp.swift:4)
- `static let builtAt` (App/BuildStamp.swift:5)
- `static let text` (App/BuildStamp.swift:6)

### ContentView (struct)

Declared: `App/ContentView.swift:34`

Used by 2 files: `App/BackroomApp.swift` 1, `Views/NowPlaying/NativeNowPlaying.swift` 4

Uses: AlbumEditPanel.Tab, AlbumVersionsPage, AppRouter, AppTab, ArtworkCache, ArtworkLoader, CenteredIconTipStyle, CreateView, Haptics, HomeExploreView, HomePage, HomeUnread, LNPopupSkipGate, Lantern, LaunchHooks, LaunchProbe, LibraryState, LibraryView, LocalAlbum, LocalSearchIndex, MCUISession, MediaItem, MenuHealth, MiniBarFrame, MiniBarLoading, MiniBarMenu, MiniBarTip, MiniBarTipAnchor, ModSettings, MusicBackend, NativeMiniPlayerAccessory, NowPlayingHost, NowPlayingHostMount, NowPlayingScreen, OfflineDownloadManager, PopupBarMinimizationWatch, PopupBarProgressSink, PopupBarTransport, PopupCloseProbe, PopupTransitionProgress, QueueTabView, RadioView, SocialFriends.State, TabBarStripBlocker, TouchLog, TrailingSwipeMarker.View, TransitionFrameCapture, Work

- `var body: some View` (App/ContentView.swift:323)
- `static func subtitle(for track: MediaItem) -> String` (App/ContentView.swift:541)

### HangStack (enum)

Declared: `App/BackroomApp.swift:397`

Used by 1 files: `Debug/FreezeLog.swift` 1

Uses: AMRFileListDump, AlbumFactsStore, AnimatedArtworkService, AppDataRegistry, AppRouter, AppTips, AppleSearchSuggestions, BackdropTuning, BackroomApp, BakeSelfTest, BuildStamp, ContentView, CreateService, FileDefaults, FirstLaunchView, FreezeLog, HandIcons, Lantern, LastTouch, LaunchHooks, LaunchProbe, LibraryMirrors, LyricsService, MediaItem, MenuLabView, ModuleRegistry, MusicBackend, OnboardingView, PrivateSymbol, ScreenLaunch, ScreenPictures, SocialFriends.State, SocialLinkAlert, SocialLinkOpener, SocialListening, TouchLog, TouchLogProbe, TourController, TrailingSwipeMarker.View, Work, Work.Latch

- `static func install()` (App/BackroomApp.swift:403)
- `static func capture() -> [String]` (App/BackroomApp.swift:413)

### LaunchProbe (enum)

Declared: `App/BackroomApp.swift:348`

Used by 7 files: `App/ContentView.swift` 1, `Backend/Library/MediaLibrary.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 3, `Debug/LaunchHooks.swift` 1, `Views/Album/AlbumZoomPush.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 4, `Views/Trackers/HomeExploreView.swift` 2

Uses: AMRFileListDump, AlbumFactsStore, AnimatedArtworkService, AppDataRegistry, AppRouter, AppTips, AppleSearchSuggestions, BackdropTuning, BackroomApp, BakeSelfTest, BuildStamp, ContentView, CreateService, FileDefaults, FirstLaunchView, FreezeLog, HandIcons, HangStack, Lantern, LastTouch, LaunchHooks, LibraryMirrors, LyricsService, MediaItem, MenuLabView, ModuleRegistry, MusicBackend, OnboardingView, PrivateSymbol, ScreenLaunch, ScreenPictures, SocialFriends.State, SocialLinkAlert, SocialLinkOpener, SocialListening, TouchLog, TouchLogProbe, TourController, TrailingSwipeMarker.View, Work, Work.Latch

- `static let signposter` (App/BackroomApp.swift:349)
- `static func mark(_ milestone: String)` (App/BackroomApp.swift:375)
- `static func mark(_ milestone: String)` (App/BackroomApp.swift:382)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### commit (3 types)

- BuildStamp: `App/BuildStamp.swift:4`
- HistoryStore: `Backend/History/HistoryStore.swift:546`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:20`

### install (5 types)

- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:10`
- HangStack: `App/BackroomApp.swift:403`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:126`
- MiniBarLoading: `Views/NowPlaying/PopupBar.swift:68`
- MiniBarMenu: `Views/NowPlaying/PlaybackMenuContent.swift:275`

### mark (4 types)

- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:41`, `Views/Album/AlbumDrawClock.swift:77`
- HistorySongSection: `Views/History/HistorySongSection.swift:35`
- LaunchProbe: `App/BackroomApp.swift:375`, `App/BackroomApp.swift:382`
- ToastPlacement: `Views/Shared/Toast.swift:164`, `Views/Shared/Toast.swift:168`

### run (11 types)

- AMRFileListDump: `App/BackroomApp.swift:304`
- BackdropDump: `Views/NowPlaying/NativeBackdrop.swift:127`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:194`
- CleanBook: `Core/Clean/CleanRun.swift:42`
- CleanJobs: `Backend/Clean/CleanJobs.swift:15`
- CleanPipeline: `Backend/Clean/CleanPipeline.swift:48`
- FrameDriver: `Views/Shared/SwipePager.swift:352`
- PageSlideDriver: `Views/Shared/SwipePager.swift:155`
- PausingClock: `Core/Create/PausingClock.swift:11`
- SongMenu: `Views/Shared/SongMenu.swift:10`
- Toast.Action: `Views/Shared/Toast.swift:14`

### subtitle (18 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:516`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:85`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:239`
- ContentView: `App/ContentView.swift:541`
- GridTile: `Views/Shared/StatsLook.swift:155`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:8`
- MCUIFrame.Track: `Views/MCUIHost/MCUIFrame.swift:8`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:87`
- OnlineArtist: `Backend/Search/SearchProvider.swift:116`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:8`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:9`
- SettingsArtRow: `Views/Settings/SettingRow.swift:54`
- SettingsSongRow: `Views/Settings/SettingRow.swift:23`
- SocialPageTitle: `Views/Social/SocialProfile.swift:654`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:19`
