# Debug

Folder `Backroom/Debug`: 18 files, 32 types, 131 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (23), Views-Social (16), Backend-State (10), Backend-Search (9), Backend-Work (8), Core-Shared (7), Core-Support (6), Views-Album (5), App (4), Views-NowPlaying (4), Backend-Library (3), Backend-Settings (3), Backend-Support (3), Core-Models (3), Views-Library (3), Views-Settings (3), Core-Library (2), Backend-Albums (1), Backend-Playback (1), Backend-SavedData (1), Core-Create (1), Views-History (1), Views-Onboarding (1).

Its types are used from: Views-Album (12), Views-Search (12), App (11), Views-NowPlaying (8), Views-Library (5), Views-Settings (5), Backend-Library (4), Views-MCUIHost (4), Views-Onboarding (4), Views-Shared (3), Backend-Artwork (2), Backend-Playback (2), Backend-Support (2), Views-Artist (2), Views-Lyrics (2), Views-Stats (2), Backend-Albums (1), Backend-Downloads (1), Backend-Duplicates (1), Backend-Lyrics (1), Backend-SavedData (1), Backend-Search (1), Backend-State (1), Backend-Work (1), Views-Social (1), Views-Trackers (1).

## Files

- `Debug/CornersView.swift`: CornersView
- `Debug/EdgeGlassPick.swift`: EdgeGlass, EdgeGlassPick, EdgeGlassPickRim, EdgeGlassSections
- `Debug/FrameHitchMeter.swift`: FrameHitchMeter
- `Debug/FreezeEntry.swift`: FreezeEntry
- `Debug/FreezeLog.swift`: FreezeLog, FreezeLog.Saved, FreezeLogSections
- `Debug/HiddenNamesLog.swift`: PrivateSymbol (extension)
- `Debug/LaunchHooks.swift`: FlightRecorder, LaunchHooks, SheetSpike
- `Debug/LibraryWriteProbes.swift`: FavoritesStore (extension), LibraryWriteProbes, PlaylistStore (extension)
- `Debug/MenuHealth.swift`: MenuHealth
- `Debug/MenuLabView.swift`: MenuLabView
- `Debug/NoteRingSections.swift`: NoteRingSections
- `Debug/ScreenFacts+Current.swift`: ScreenFacts (extension)
- `Debug/ScreenFacts.swift`: ScreenFacts
- `Debug/ScreenLaunch.swift`: ScreenLaunch
- `Debug/ScreenPictureBook.swift`: ScreenPictureBook, ScreenPictureBook.Booking, ScreenPictureBook.Finger, ScreenPictureBook.Limits, ScreenPictureBook.Picture
- `Debug/ScreenPictureSections.swift`: ScreenPictureSections
- `Debug/ScreenPictures.swift`: ScreenPictures, UIViewController (extension), UIWindow (extension)
- `Debug/TouchLog.swift`: LastTouch, LastTouch.Probe, LastTouch.ProbeView, TouchLog, TouchLogProbe, TouchLogProbe.ProbeView

## Types

### CornersView (struct)

Declared: `Debug/CornersView.swift:5`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: ArtistPlayButton, ArtworkGridTile, ArtworkView, BackroomLink, BackroomShareTile, Design, Design.Space, DestructiveButton, ExplicitBadge, GlassSearchField, GlassSwitcher, HistorySongRow, LibraryAlbumTile, LibraryArtistTile, LibrarySongRow, LibraryState, ListActionSection, LocalAlbum, MediaItem, SearchService.Section, SettingsSongRow, SocialAvatar, SocialChatRow, SocialChips, SocialFaces, SocialLinkBar, SocialMessage, SocialMessageRow, SocialNotesRow, SocialRecapCard, SocialRecapPodium, SocialRepliedCard, SocialSample, SocialSentSongCard, SongCodeCard, StatsShareBar, TileGrid, TopBarSize, TrailingSwipeMarker.View, UpNextRow, Work

- `var body: some View` (Debug/CornersView.swift:19)

### EdgeGlass (enum)

Declared: `Debug/EdgeGlassPick.swift:5`

Used by: no other file.

Uses: Design, Design.Shared, EdgeGlassPick, EdgeGlassPickRim, EdgeGlassSections, FileDefaults, GlassRim, GlassRimRing, SearchService.Section, TrailingSwipeMarker.View

Cases: today, regularRing, regularWideRing, regularFade, clearFade

- `var id: String` (Debug/EdgeGlassPick.swift:12)
- `var label: String` (Debug/EdgeGlassPick.swift:14)

### EdgeGlassPick (class)

Declared: `Debug/EdgeGlassPick.swift:26`

Used by: no other file.

Uses: Design, Design.Shared, EdgeGlass, EdgeGlassPickRim, EdgeGlassSections, FileDefaults, GlassRim, GlassRimRing, SearchService.Section, TrailingSwipeMarker.View

- `static let shared` (Debug/EdgeGlassPick.swift:27)
- `static let key` (Debug/EdgeGlassPick.swift:28)
- `var edge: EdgeGlass` (Debug/EdgeGlassPick.swift:30)

### EdgeGlassPickRim (struct)

Declared: `Debug/EdgeGlassPick.swift:39`

Used by 1 files: `Views/Shared/ArtworkView.swift` 1

Uses: Design, Design.Shared, EdgeGlass, EdgeGlassPick, EdgeGlassSections, FileDefaults, GlassRim, GlassRimRing, SearchService.Section, TrailingSwipeMarker.View

- `let corner: CGFloat` (Debug/EdgeGlassPick.swift:40)
- `let side: CGFloat` (Debug/EdgeGlassPick.swift:41)
- `var body: some View` (Debug/EdgeGlassPick.swift:44)

### EdgeGlassSections (struct)

Declared: `Debug/EdgeGlassPick.swift:88`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: Design, Design.Shared, EdgeGlass, EdgeGlassPick, EdgeGlassPickRim, FileDefaults, GlassRim, GlassRimRing, SearchService.Section, TrailingSwipeMarker.View

- `var body: some View` (Debug/EdgeGlassPick.swift:91)

### FlightRecorder (class)

Declared: `Debug/LaunchHooks.swift:521`

Used by: no other file.

Uses: AlbumPresentation, AlbumQualityScanner, AppTab, AppleSearchSuggestions, DebugSnapshot, ITunesProvider, LNPopupSkipGate, LaunchHooks, LaunchProbe, LibraryState, LocalAlbum, MediaItem, NamedScreen, NativeNowPlayingPresenter, OnlineArtist, PlaybackCoordinator, SearchService, SheetSpike, Work

- `static var on: Bool` (Debug/LaunchHooks.swift:522)
- `static func record(_ tag: String, seconds: Double = 1.0)` (Debug/LaunchHooks.swift:528)

### FrameHitchMeter (class)

Declared: `Debug/FrameHitchMeter.swift:6`

Used by 6 files: `Views/Album/AlbumDrawClock.swift` 6, `Views/Album/AlbumZoomPush.swift` 1, `Views/Search/SearchView+PullToClose.swift` 3, `Views/Search/SearchView+ScopeSwipe.swift` 2, `Views/Search/SearchView.swift` 2, `Views/Social/SocialView.swift` 2

Uses: AlbumDrawClock, Lantern.Mark, TouchLog

- `static let shared` (Debug/FrameHitchMeter.swift:7)
- `func start(label: String = "album")` (Debug/FrameHitchMeter.swift:40)
- `func note(_ name: String)` (Debug/FrameHitchMeter.swift:60)
- `func watch(_ name: String, until ready: () -> Bool)` (Debug/FrameHitchMeter.swift:66)
- `func markCommits(_ count: Int)` (Debug/FrameHitchMeter.swift:71)
- `func finish()` (Debug/FrameHitchMeter.swift:94)
- `func cancel()` (Debug/FrameHitchMeter.swift:98)

### FreezeEntry (enum)

Declared: `Debug/FreezeEntry.swift:4`

Used by 1 files: `Debug/FreezeLog.swift` 8

Uses: ScreenFacts

- `static let marker` (Debug/FreezeEntry.swift:5)
- `static let reportPrefix` (Debug/FreezeEntry.swift:6)
- `static func opening(_ started: Date, stack: [String], recent: [String]) -> String` (Debug/FreezeEntry.swift:8)
- `static func closing(_ started: Date, lasted milliseconds: Int, screen: ScreenFacts) -> String` (Debug/FreezeEntry.swift:17)
- `static func count(in log: String) -> Int` (Debug/FreezeEntry.swift:21)
- `static func staleReports(_ names: [String], keep: Int) -> [String]` (Debug/FreezeEntry.swift:25)
- `static func reportName(_ ended: Date, index: Int) -> String` (Debug/FreezeEntry.swift:30)
- `static func stamp(_ date: Date) -> String` (Debug/FreezeEntry.swift:34)

### FreezeLog (enum)

Declared: `Debug/FreezeLog.swift:7`

Used by 1 files: `App/BackroomApp.swift` 6

Uses: DatabaseStore, FreezeEntry, FreezeLogSections, HangStack, ListActionSection, Locked, ScreenFacts, SearchService.Section, ShareKit, TouchLog, TrailingSwipeMarker.View, Work

- `static let limit: TimeInterval` (Debug/FreezeLog.swift:8)
- `static let file` (Debug/FreezeLog.swift:9)
- `static func frozen()` (Debug/FreezeLog.swift:25)
- `static func thawed(after milliseconds: Int)` (Debug/FreezeLog.swift:33)
- `static func listenForHangReports()` (Debug/FreezeLog.swift:50)
- `static func saveReports(_ payloads: [MXDiagnosticPayload])` (Debug/FreezeLog.swift:54)
- `static func saved() -> Saved` (Debug/FreezeLog.swift:66)

### FreezeLog.Saved (struct)

Declared: `Debug/FreezeLog.swift:17`

Used by: not traced (another type has the same name).

Uses: DatabaseStore, FreezeEntry, FreezeLogSections, HangStack, ListActionSection, Locked, ScreenFacts, SearchService.Section, ShareKit, TouchLog, TrailingSwipeMarker.View, Work

- `var freezes` (Debug/FreezeLog.swift:18)
- `var log: URL?` (Debug/FreezeLog.swift:19)
- `var reports: [URL]` (Debug/FreezeLog.swift:20)
- `var files: [URL]` (Debug/FreezeLog.swift:22)

### FreezeLogSections (struct)

Declared: `Debug/FreezeLog.swift:116`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: DatabaseStore, FreezeEntry, FreezeLog, HangStack, ListActionSection, Locked, ScreenFacts, SearchService.Section, ShareKit, TouchLog, TrailingSwipeMarker.View, Work

- `var body: some View` (Debug/FreezeLog.swift:119)

### LastTouch (enum)

Declared: `Debug/TouchLog.swift:154`

Used by 5 files: `App/BackroomApp.swift` 1, `Views/Lyrics/LyricsPane.swift` 3, `Views/Search/SearchView+PullToClose.swift` 1, `Views/Search/SearchView+Recents.swift` 1, `Views/Search/SearchView+ScopeSwipe.swift` 2

Uses: BuildStamp, Locked, TouchLog, TouchLogProbe, TouchlessRepresentable, TouchlessView

- `static var global: CGPoint` (Debug/TouchLog.swift:155)

### LastTouch.Probe (struct)

Declared: `Debug/TouchLog.swift:157`

Used by: not traced (another type has the same name).

Uses: BuildStamp, Locked, TouchLog, TouchLogProbe, TouchlessRepresentable, TouchlessView

- `func makeUIView(context: Context) -> ProbeView` (Debug/TouchLog.swift:158)
- `func updateUIView(_ uiView: ProbeView, context: Context)` (Debug/TouchLog.swift:159)

### LastTouch.ProbeView (class)

Declared: `Debug/TouchLog.swift:162`

Used by: not traced (another type has the same name).

Uses: BuildStamp, Locked, TouchLog, TouchLogProbe, TouchlessRepresentable, TouchlessView

- `override func didMoveToWindow()` (Debug/TouchLog.swift:163)

### LaunchHooks (enum)

Declared: `Debug/LaunchHooks.swift:15`

Used by 13 files: `App/BackroomApp.swift` 3, `App/ContentView.swift` 1, `Debug/ScreenLaunch.swift` 1, `Views/Library/LibraryView.swift` 2, `Views/NowPlaying/BackdropEngine+Draw.swift` 1, `Views/NowPlaying/BackdropEngine+DrawFrame.swift` 2, `Views/NowPlaying/BackdropTuning.swift` 1, `Views/NowPlaying/NativeBackdrop.swift` 16, `Views/NowPlaying/NativeMorphDriver.swift` 1, `Views/NowPlaying/PopupTransition+ContentView.swift` 3, `Views/Onboarding/OnboardingView.swift` 1, `Views/Onboarding/Tips.swift` 1, `Views/Onboarding/Tour.swift` 1

Uses: AlbumPresentation, AlbumQualityScanner, AppTab, AppleSearchSuggestions, DebugSnapshot, FlightRecorder, ITunesProvider, LNPopupSkipGate, LaunchProbe, LibraryState, LocalAlbum, MediaItem, NamedScreen, NativeNowPlayingPresenter, OnlineArtist, PlaybackCoordinator, SearchService, SheetSpike, Work

- `static let enabled: Bool` (Debug/LaunchHooks.swift:17)
- `static func flag(_ key: String) -> Bool` (Debug/LaunchHooks.swift:24)
- `static func int(_ key: String) -> Int` (Debug/LaunchHooks.swift:31)
- `static func double(_ key: String) -> Double` (Debug/LaunchHooks.swift:38)
- `static func object(_ key: String) -> Any?` (Debug/LaunchHooks.swift:45)
- `static func argument(_ name: String) -> Bool` (Debug/LaunchHooks.swift:52)
- `static var screen: NamedScreen?` (Debug/LaunchHooks.swift:60)
- `static var homePage: String?` (Debug/LaunchHooks.swift:68)
- `static var tab: AppTab?` (Debug/LaunchHooks.swift:77)
- `static func runPlayerProbes(player: PlaybackCoordinator, setPopupOpen: (Bool) -> Void, presentAlbum: (LocalAlbum?) -> Void) async` (Debug/LaunchHooks.swift:104)

### LibraryWriteProbes (enum)

Declared: `Debug/LibraryWriteProbes.swift:5`

Used by: no other file.

Uses: FavoritesFile, FavoritesStore, LibraryChange, LibraryMirror, LibraryShelf, LibraryState, LibraryWrite, LibraryWriter, MediaItem, PlaylistStore, SavedFileFormat, SavedRead, UserPlaylist

- `static func playlistDeleteWithoutToken(_ id: UUID)` (Debug/LibraryWriteProbes.swift:6)
- `static func favoriteToggleWithoutToken(_ item: MediaItem)` (Debug/LibraryWriteProbes.swift:7)
- `static func diskWriterOutside(_ id: UUID)` (Debug/LibraryWriteProbes.swift:8)
- `static func secondStateOnDisk() -> LibraryState` (Debug/LibraryWriteProbes.swift:9)
- `static func tokenMadeOutside()` (Debug/LibraryWriteProbes.swift:10)
- `static func shelfBuiltWithoutToken() -> LibraryShelf<[UserPlaylist]>` (Debug/LibraryWriteProbes.swift:11)
- `static func shelfSetWithoutToken()` (Debug/LibraryWriteProbes.swift:12)
- `static func shelfValueAssigned()` (Debug/LibraryWriteProbes.swift:13)
- `static func savedFileReached()` (Debug/LibraryWriteProbes.swift:14)
- `static func favoritesFormatReached() -> SavedFileFormat<Set<String>>` (Debug/LibraryWriteProbes.swift:15)
- `static func playlistsShownWithoutStore()` (Debug/LibraryWriteProbes.swift:16)
- `static func favoritesShownWithoutStore()` (Debug/LibraryWriteProbes.swift:17)
- `static func mirrorMadeOutside()` (Debug/LibraryWriteProbes.swift:18)

### MenuHealth (enum)

Declared: `Debug/MenuHealth.swift:38`

Used by 1 files: `App/ContentView.swift` 4

- `static func healIfStuck(force: Bool = false, aggressiveWindowPans: Bool = true) -> Bool` (Debug/MenuHealth.swift:119)

### MenuLabView (struct)

Declared: `Debug/MenuLabView.swift:9`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: SpeedPitchMenuContent, TrailingSwipeMarker.View

- `var body: some View` (Debug/MenuLabView.swift:10)

### NoteRingSections (struct)

Declared: `Debug/NoteRingSections.swift:4`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: Design, Design.Shared, FileStorage, NoteMorph, SearchService.Section, SettingRow, TrailingSwipeMarker.View, WholeNoteRingView

- `var body: some View` (Debug/NoteRingSections.swift:7)

### ScreenFacts (struct)

Declared: `Debug/ScreenFacts.swift:4`; extended: `Debug/ScreenFacts+Current.swift:4`

Used by 5 files: `Debug/FreezeEntry.swift` 1, `Debug/FreezeLog.swift` 1, `Debug/ScreenLaunch.swift` 2, `Debug/ScreenPictureBook.swift` 3, `Debug/ScreenPictures.swift` 2

Uses: AppRouter

- `static func current() -> ScreenFacts` (Debug/ScreenFacts+Current.swift:6)
- `var tab: String` (Debug/ScreenFacts.swift:5)
- `var nowPlayingOpen: Bool` (Debug/ScreenFacts.swift:6)
- `var shown: [String]` (Debug/ScreenFacts.swift:7)
- `var pages: [String]` (Debug/ScreenFacts.swift:8)
- `var top: String` (Debug/ScreenFacts.swift:9)
- `var title: String?` (Debug/ScreenFacts.swift:10)
- `var presentedOnTop: Bool` (Debug/ScreenFacts.swift:11)
- `var summary: String` (Debug/ScreenFacts.swift:13)

### ScreenLaunch (class)

Declared: `Debug/ScreenLaunch.swift:6`

Used by 2 files: `App/BackroomApp.swift` 1, `Views/Shared/ScreenMark.swift` 3

Uses: LaunchHooks, LibraryState, NamedScreen, ScreenAction, ScreenFacts, ScreenMark, ScreenSettle, ScreenSettle.Tick, SocialInboxState

- `static func start()` (Debug/ScreenLaunch.swift:54)
- `static func appeared(_ mark: ScreenMark)` (Debug/ScreenLaunch.swift:63)
- `static func disappeared(_ mark: ScreenMark)` (Debug/ScreenLaunch.swift:67)
- `static func moved(_ mark: ScreenMark, to frame: CGRect)` (Debug/ScreenLaunch.swift:71)

### ScreenPictureBook (enum)

Declared: `Debug/ScreenPictureBook.swift:4`

Used by 2 files: `Debug/ScreenPictureSections.swift` 3, `Debug/ScreenPictures.swift` 9

Uses: ScreenFacts

- `static let folderName` (Debug/ScreenPictureBook.swift:5)
- `static let indexName` (Debug/ScreenPictureBook.swift:6)
- `static let zipName` (Debug/ScreenPictureBook.swift:7)
- `static let limits` (Debug/ScreenPictureBook.swift:8)
- `static let settingKey` (Debug/ScreenPictureBook.swift:9)
- `static func allLifted(_ fingers: [Finger]) -> Bool` (Debug/ScreenPictureBook.swift:41)
- `static func stamp(_ date: Date) -> String` (Debug/ScreenPictureBook.swift:45)
- `static func fileName(_ date: Date, facts: ScreenFacts) -> String` (Debug/ScreenPictureBook.swift:55)
- `static func indexLine(file: String, at date: Date, facts: ScreenFacts, touch: CGPoint?) -> String` (Debug/ScreenPictureBook.swift:63)
- `static func stale(_ pictures: [Picture], limits: Limits) -> [String]` (Debug/ScreenPictureBook.swift:77)
- `static func record(jpeg: Data, in folder: URL, at date: Date, facts: ScreenFacts, touch: CGPoint?, limits: Limits = limits)` (Debug/ScreenPictureBook.swift:89)
- `static func count(in folder: URL) -> Int` (Debug/ScreenPictureBook.swift:107)
- `static func keepIfNew(_ kept: inout [UInt8], _ small: [UInt8]) -> Bool` (Debug/ScreenPictureBook.swift:111)

### ScreenPictureBook.Booking (struct)

Declared: `Debug/ScreenPictureBook.swift:27`

Used by 1 files: `Debug/ScreenPictures.swift` 1

Uses: ScreenFacts, ScreenPictureBook.Finger, ScreenPictureBook.Limits

- `private(set) var booked` (Debug/ScreenPictureBook.swift:28)
- `mutating func book(isOn: Bool) -> Bool` (Debug/ScreenPictureBook.swift:30)
- `mutating func taken()` (Debug/ScreenPictureBook.swift:36)

### ScreenPictureBook.Finger (enum)

Declared: `Debug/ScreenPictureBook.swift:23`

Used by 1 files: `Debug/ScreenPictures.swift` 1

Uses: ScreenFacts, ScreenPictureBook.Booking, ScreenPictureBook.Limits

Cases: down, lifted

### ScreenPictureBook.Limits (struct)

Declared: `Debug/ScreenPictureBook.swift:13`

Used by: no other file.

Uses: ScreenFacts, ScreenPictureBook.Booking, ScreenPictureBook.Finger

- `var pictures: Int` (Debug/ScreenPictureBook.swift:14)
- `var bytes: Int` (Debug/ScreenPictureBook.swift:15)

### ScreenPictureBook.Picture (struct)

Declared: `Debug/ScreenPictureBook.swift:18`

Used by: not traced (another type has the same name).

Uses: ScreenFacts, ScreenPictureBook.Booking, ScreenPictureBook.Finger, ScreenPictureBook.Limits

- `var name: String` (Debug/ScreenPictureBook.swift:19)
- `var bytes: Int` (Debug/ScreenPictureBook.swift:20)

### ScreenPictureSections (struct)

Declared: `Debug/ScreenPictureSections.swift:4`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: ListActionSection, ScreenPictureBook, ScreenPictures, SearchService.Section, SettingRow, ShareKit, TrailingSwipeMarker.View, Work

- `var body: some View` (Debug/ScreenPictureSections.swift:9)

### ScreenPictures (enum)

Declared: `Debug/ScreenPictures.swift:6`

Used by 2 files: `App/BackroomApp.swift` 1, `Debug/ScreenPictureSections.swift` 4

Uses: DebugSnapshot, FileDefaults, Locked, ScreenFacts, ScreenPictureBook, ScreenPictureBook.Booking, ScreenPictureBook.Finger, TouchLog, Work

- `nonisolated static let folder` (Debug/ScreenPictures.swift:7)
- `static var isOn: Bool` (Debug/ScreenPictures.swift:18)
- `static func start()` (Debug/ScreenPictures.swift:23)
- `static func saw(_ event: UIEvent)` (Debug/ScreenPictures.swift:31)
- `static func screenChanged()` (Debug/ScreenPictures.swift:39)
- `nonisolated static func zipped() -> URL?` (Debug/ScreenPictures.swift:84)

### SheetSpike (class)

Declared: `Debug/LaunchHooks.swift:396`

Used by: no other file.

Uses: AlbumPresentation, AlbumQualityScanner, AppTab, AppleSearchSuggestions, DebugSnapshot, FlightRecorder, ITunesProvider, LNPopupSkipGate, LaunchHooks, LaunchProbe, LibraryState, LocalAlbum, MediaItem, NamedScreen, NativeNowPlayingPresenter, OnlineArtist, PlaybackCoordinator, SearchService, Work

- `static var current: SheetSpike?` (Debug/LaunchHooks.swift:397)
- `let useSourceFrame: Bool` (Debug/LaunchHooks.swift:398)
- `var sourceFrame: CGRect` (Debug/LaunchHooks.swift:399)
- `var link: CADisplayLink?` (Debug/LaunchHooks.swift:400)
- `weak var sheetVC: UIViewController?` (Debug/LaunchHooks.swift:401)
- `var t0: CFTimeInterval` (Debug/LaunchHooks.swift:402)
- `init(useSourceFrame: Bool)` (Debug/LaunchHooks.swift:404)
- `static func present(useSourceFrame: Bool)` (Debug/LaunchHooks.swift:406)
- `static func barFrame(in window: UIWindow) -> CGRect?` (Debug/LaunchHooks.swift:444)
- `func logSpring()` (Debug/LaunchHooks.swift:454)
- `func animator(reversed: Bool) -> UIViewControllerAnimatedTransitioning?` (Debug/LaunchHooks.swift:470)
- `func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning?` (Debug/LaunchHooks.swift:478)
- `func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning?` (Debug/LaunchHooks.swift:483)
- `func tapped()` (Debug/LaunchHooks.swift:489)
- `func startLog()` (Debug/LaunchHooks.swift:491)
- `func tick()` (Debug/LaunchHooks.swift:499)

### TouchLog (enum)

Declared: `Debug/TouchLog.swift:7`

Used by 58 files: `App/BackroomApp.swift` 2, `App/ContentView.swift` 2, `Backend/Albums/AlbumQuality.swift` 1, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/ImageStore.swift` 1, `Backend/Downloads/Downloads.swift` 1, `Backend/Duplicates/DuplicateLibrary.swift` 6, `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/MediaLibrary.swift` 6, `Backend/Library/MusicFolderWatch.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 3, `Backend/Lyrics/LyricsService.swift` 3, `Backend/Playback/PlaybackCoordinator+Interruptions.swift` 2, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 2, `Backend/SavedData/SavedFile.swift` 3, `Backend/Search/PlaybackResolver.swift` 3, `Backend/State/LibraryState.swift` 3, `Backend/Support/Lantern+Device.swift` 1, `Backend/Support/PushDevices.swift` 2, `Backend/Work/Work.swift` 1, `Debug/FrameHitchMeter.swift` 2, `Debug/FreezeLog.swift` 2, `Debug/HiddenNamesLog.swift` 1, `Debug/ScreenPictures.swift` 1, `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumDetailView+Downloads.swift` 2, `Views/Album/AlbumDrawClock.swift` 4, `Views/Album/AlbumLight.swift` 1, `Views/Album/AlbumPageHost.swift` 6, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/AlbumZoomPush.swift` 18, `Views/Album/LocalAlbumView.swift` 6, `Views/Album/OnlineAlbumView.swift` 2, `Views/Album/ZoomCoverHost.swift` 1, `Views/Artist/LocalArtistSections.swift` 1, `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 4, `Views/Library/LibraryHome.swift` 3, `Views/Library/LibraryJump.swift` 1, `Views/Library/LibraryView.swift` 4, `Views/Lyrics/LyricsPane.swift` 8, `Views/MCUIHost/BackroomAccessories.swift` 3, `Views/MCUIHost/BackroomController.swift` 5, `Views/MCUIHost/MCUIFeed.swift` 6, `Views/MCUIHost/MCUIMount.swift` 14, `Views/NowPlaying/LNPopupSkipInstaller.swift` 4, `Views/NowPlaying/PopupBar.swift` 1, `Views/Onboarding/Tips.swift` 2, `Views/Search/PullDownToOpen.swift` 12, `Views/Search/SearchView+Glass.swift` 4, `Views/Search/SearchView+PullToClose.swift` 3, `Views/Search/SearchView+Recents.swift` 2, `Views/Search/SearchView+ScopeSwipe.swift` 5, `Views/Search/SearchView.swift` 5, `Views/Shared/HandIcons.swift` 1, `Views/Stats/HorizontalPageSwipe.swift` 4, `Views/Stats/RadioView.swift` 1, `Views/Trackers/ArtistCatalogRegroup.swift` 1

Uses: BuildStamp, LastTouch, Locked, TouchLogProbe, TouchlessRepresentable, TouchlessView

- `static func begin()` (Debug/TouchLog.swift:35)
- `static func recentLines() -> [String]` (Debug/TouchLog.swift:41)
- `static func log(_ line: String)` (Debug/TouchLog.swift:49)

### TouchLogProbe (struct)

Declared: `Debug/TouchLog.swift:72`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: BuildStamp, LastTouch, Locked, TouchLog, TouchlessRepresentable, TouchlessView

- `func makeUIView(context: Context) -> ProbeView` (Debug/TouchLog.swift:73)
- `func updateUIView(_ uiView: ProbeView, context: Context)` (Debug/TouchLog.swift:74)

### TouchLogProbe.ProbeView (class)

Declared: `Debug/TouchLog.swift:76`

Used by: not traced (another type has the same name).

Uses: BuildStamp, LastTouch, Locked, TouchLog, TouchlessRepresentable, TouchlessView

- `override func didMoveToWindow()` (Debug/TouchLog.swift:78)

## Extensions here of types from elsewhere

### FavoritesStore (from Backend-Library)

Extended in: `Debug/LibraryWriteProbes.swift:25`

- `func clearWithoutToken()` (Debug/LibraryWriteProbes.swift:26)

### PlaylistStore (from Backend-Library)

Extended in: `Debug/LibraryWriteProbes.swift:21`

- `func wipeWithoutToken()` (Debug/LibraryWriteProbes.swift:22)

### PrivateSymbol (from Backend-Support)

Extended in: `Debug/HiddenNamesLog.swift:3`

- `static func logPresence()` (Debug/HiddenNamesLog.swift:4)

### UIViewController (a system type)

Extended in: `Debug/ScreenPictures.swift:110`

- `func screenPicturesViewDidAppear(_ animated: Bool)` (Debug/ScreenPictures.swift:111)

### UIWindow (a system type)

Extended in: `Debug/ScreenPictures.swift:103`

- `func screenPicturesSendEvent(_ event: UIEvent)` (Debug/ScreenPictures.swift:104)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### animationController (2 types)

- NativeNowPlayingPresenter: `Views/NowPlaying/NativeNowPlaying.swift:486`, `Views/NowPlaying/NativeNowPlaying.swift:494`
- SheetSpike: `Debug/LaunchHooks.swift:478`, `Debug/LaunchHooks.swift:483`

### animator (2 types)

- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:102`
- SheetSpike: `Debug/LaunchHooks.swift:470`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:65`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:249`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:141`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### book (2 types)

- CleanJobs: `Backend/Clean/CleanJobs.swift:10`
- ScreenPictureBook.Booking: `Debug/ScreenPictureBook.swift:30`

### bytes (9 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:40`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:8`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:10`
- ModuleFetchReply: `Backend/Modules/ModuleHostScripts.swift:6`
- NetworkHost: `Core/History/NetworkLedger.swift:16`
- NetworkVisit: `Core/History/NetworkLedger.swift:7`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:110`
- ScreenPictureBook.Limits: `Debug/ScreenPictureBook.swift:15`
- ScreenPictureBook.Picture: `Debug/ScreenPictureBook.swift:20`

### cancel (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:77`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:468`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:234`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:640`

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

### double (2 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:70`
- LaunchHooks: `Debug/LaunchHooks.swift:38`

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

### file (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:11`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### fileName (5 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:31`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:55`
- StoreKey: `Backend/Store/Cache.swift:4`
- String: `Backend/Store/Cache.swift:8`

### files (3 types)

- AlbumRemoval: `Backend/State/LibraryState.swift:960`
- FreezeLog.Saved: `Debug/FreezeLog.swift:22`
- LibraryWriter: `Backend/State/LibraryState.swift:57`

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

### folder (9 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:5`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:6`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### folderName (2 types)

- HistoryStore: `Backend/History/HistoryStore.swift:10`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:5`

### homePage (2 types)

- LaunchHooks: `Debug/LaunchHooks.swift:68`
- NamedScreen: `Core/Support/NamedScreen.swift:13`

### isOn (5 types)

- ModuleRoles: `Backend/Modules/ModuleRoles.swift:35`
- MusicFolderWatchSwitch: `Core/Library/MusicFolderChange.swift:18`
- ScreenPictures: `Debug/ScreenPictures.swift:18`
- SelectionMark: `Views/Trackers/ArtistCatalogView.swift:778`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:5`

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

### limits (2 types)

- RoadPacks: `Backend/History/RoadPacks.swift:72`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:8`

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

### log (5 types)

- FreezeLog.Saved: `Debug/FreezeLog.swift:19`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:311`
- SavedFiles: `Backend/SavedData/SavedFile.swift:43`
- SavedMoveLog: `Backend/SavedData/SavedFile.swift:34`
- TouchLog: `Debug/TouchLog.swift:49`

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

### object (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:63`
- ImagePayload: `Backend/Artwork/ImageStore.swift:47`
- LaunchHooks: `Debug/LaunchHooks.swift:45`

### on (2 types)

- FlightRecorder: `Debug/LaunchHooks.swift:522`
- PlayerGlass: `Views/NowPlaying/PressStyles.swift:46`

### opening (2 types)

- FreezeEntry: `Debug/FreezeEntry.swift:8`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:327`

### pages (3 types)

- ScreenFacts: `Debug/ScreenFacts.swift:8`
- SettingsSearch: `Views/Settings/BackendSettingsView.swift:529`
- SongPages: `Views/Shared/SongPages.swift:8`

### present (7 types)

- AddToPlaylist: `Views/Library/PlaylistsView.swift:171`
- FilePicker: `Views/Shared/FilePicker.swift:8`
- FittedSheet: `Views/Shared/SheetHeights.swift:95`
- HostedSheet: `Views/Shared/SheetHeights.swift:113`
- ShareKit: `Views/Shared/ShareKit.swift:11`, `Views/Shared/ShareKit.swift:27`
- SheetSpike: `Debug/LaunchHooks.swift:406`
- TrackInfoPresenter: `Views/NowPlaying/PlaybackMenuContent.swift:254`

### record (8 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:44`
- FlightRecorder: `Debug/LaunchHooks.swift:528`
- HistoryStore: `Backend/History/HistoryStore.swift:211`
- LibraryLedger: `Backend/History/LibraryLedger.swift:188`
- NetworkActivity: `Backend/History/RoadPacks.swift:22`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:95`
- PlayedSources: `Backend/Playback/PlayedSources.swift:13`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:89`

### reports (2 types)

- FreezeLog.Saved: `Debug/FreezeLog.swift:20`
- SocialReportStore: `Views/Social/SocialReportStore.swift:8`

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

### screen (2 types)

- LaunchHooks: `Debug/LaunchHooks.swift:60`
- TipArea: `Views/Onboarding/Tips.swift:138`

### settingKey (2 types)

- NoteMorph: `Core/Shared/NoteMorph.swift:12`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:9`

### stale (2 types)

- RoadManifest: `Core/History/RoadPack.swift:75`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:77`

### stamp (7 types)

- FreezeEntry: `Debug/FreezeEntry.swift:34`
- HistoryText: `Core/History/HistoryText.swift:20`
- InboxNotice: `Core/Models/InboxNotices.swift:44`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:45`
- SocialFriends: `Backend/Create/SocialFriends.swift:111`
- SocialReaction: `Views/Social/SocialSample.swift:65`
- SocialStampView: `Views/Social/SocialSample.swift:320`

### summary (4 types)

- LibraryLedger: `Backend/History/LibraryLedger.swift:307`
- LibraryOperation: `Core/History/HistoryModels.swift:97`
- PlayStats: `Core/Stats/PlayStats.swift:114`
- ScreenFacts: `Debug/ScreenFacts.swift:13`

### tab (4 types)

- AppRouter: `Views/Onboarding/Tour.swift:13`
- LaunchHooks: `Debug/LaunchHooks.swift:77`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:63`
- ScreenFacts: `Debug/ScreenFacts.swift:5`

### tapped (3 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:17`
- AlbumSortChoice: `Core/Library/AlbumOrder.swift:54`
- SheetSpike: `Debug/LaunchHooks.swift:489`

### tick (5 types)

- ArtToy: `Core/Album/ArtToy.swift:25`
- MapCameraClock: `Views/History/HistoryMapView.swift:208`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:335`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition+Tick.swift:25`
- SheetSpike: `Debug/LaunchHooks.swift:499`

### top (7 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:15`
- MapDay: `Core/History/MapDays.swift:16`
- MapDays: `Core/History/MapDays.swift:47`
- ScreenFacts: `Debug/ScreenFacts.swift:9`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:42`
- TipArea: `Views/Onboarding/Tips.swift:139`
- Toast: `Views/Shared/Toast.swift:27`

### watch (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:204`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:204`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:66`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:27`, `Backend/State/LibraryState.swift:16`, `Backend/State/LibraryState.swift:22`
- LibraryShelf: `Backend/State/LibraryShelf.swift:30`, `Backend/State/LibraryShelf.swift:38`
- LibraryState: `Backend/State/LibraryState.swift:471`
- PopupBarMinimizationWatch: `Views/NowPlaying/PopupBar.swift:115`
- PopupCloseProbe: `Views/NowPlaying/LNPopupSkipInstaller.swift:237`
