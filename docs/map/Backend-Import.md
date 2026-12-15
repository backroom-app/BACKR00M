# Backend-Import

Folder `Backroom/Backend/Import`: 8 files, 15 types, 32 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Import (24), Backend-Search (2), Backend-Store (2), Backend-State (1), Backend-Work (1), Core-Models (1), Core-Search (1).

Its types are used from: Views-Settings (8), Views-Search (1).

## Files

- `Backend/Import/DeezerClient.swift`: DeezerClient
- `Backend/Import/ImportAppIcons.swift`: ImportAppIcons
- `Backend/Import/LibraryImporter.swift`: LibraryImporter, LibraryImporter.Phase, LibraryImporter.Summary
- `Backend/Import/WebSessionImport/DeezerSession.swift`: DeezerSession
- `Backend/Import/WebSessionImport/SoundCloudSession.swift`: SoundCloudSession, SoundCloudSession.Outcome
- `Backend/Import/WebSessionImport/SpotifySession.swift`: SpotifySession, SpotifySession.Outcome
- `Backend/Import/WebSessionImport/TidalSession.swift`: TidalSession, TidalSession.Outcome
- `Backend/Import/WebSessionImport/YouTubeMusicSession.swift`: WebSessionImport, WebViewHandle, YouTubeMusicSession

## Types

### DeezerClient (enum)

Declared: `Backend/Import/DeezerClient.swift:3`

Used by 1 files: `Views/Settings/ImportLibraryView.swift` 1

Uses: DeezerProfile, ImportedList

- `static func profile(_ userID: String) async -> [ImportedList]?` (Backend/Import/DeezerClient.swift:7)

### DeezerSession (enum)

Declared: `Backend/Import/WebSessionImport/DeezerSession.swift:4`

Used by 1 files: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 2

Uses: DeezerGateway, ImportedList, ImportedSong, WebSessionImport

- `static func isLoggedIn(_ view: WKWebView) async -> Bool` (Backend/Import/WebSessionImport/DeezerSession.swift:29)
- `static func read(_ view: WKWebView, progress: (String) -> Void) async -> [ImportedList]?` (Backend/Import/WebSessionImport/DeezerSession.swift:33)

### ImportAppIcons (class)

Declared: `Backend/Import/ImportAppIcons.swift:4`

Used by 1 files: `Views/Settings/ImportLibraryView.swift` 1

Uses: ITunesProvider, ImportService, Store, StorePolicy

- `static let shared` (Backend/Import/ImportAppIcons.swift:5)
- `var icons: [ImportService: URL]` (Backend/Import/ImportAppIcons.swift:19)
- `func load() async` (Backend/Import/ImportAppIcons.swift:24)

### LibraryImporter (class)

Declared: `Backend/Import/LibraryImporter.swift:5`

Used by 1 files: `Views/Settings/ImportLibraryView.swift` 2

Uses: CatalogMerge, ITunesProvider, ImportMatch, ImportPlaylist, ImportedList, ImportedSong, LibraryImportFile, LibraryState, MediaItem, Work

- `static let shared` (Backend/Import/LibraryImporter.swift:6)
- `private(set) var phase` (Backend/Import/LibraryImporter.swift:22)
- `var isWorking: Bool` (Backend/Import/LibraryImporter.swift:35)
- `func start(_ lists: [ImportedList])` (Backend/Import/LibraryImporter.swift:40)
- `func resume()` (Backend/Import/LibraryImporter.swift:56)
- `func phoneLists() async -> [ImportedList]?` (Backend/Import/LibraryImporter.swift:160)

### LibraryImporter.Phase (enum)

Declared: `Backend/Import/LibraryImporter.swift:15`

Used by 1 files: `Views/Search/PullDownToOpen.swift` 2

Uses: CatalogMerge, ITunesProvider, ImportMatch, ImportPlaylist, ImportedList, ImportedSong, LibraryImportFile, LibraryImporter.Summary, LibraryState, MediaItem, Work

Cases: idle, working, stopped, finished

### LibraryImporter.Summary (struct)

Declared: `Backend/Import/LibraryImporter.swift:8`

Used by: no other file.

Uses: CatalogMerge, ITunesProvider, ImportMatch, ImportPlaylist, ImportedList, ImportedSong, LibraryImportFile, LibraryImporter.Phase, LibraryState, MediaItem, Work

- `var lists` (Backend/Import/LibraryImporter.swift:9)
- `var found` (Backend/Import/LibraryImporter.swift:10)
- `var total` (Backend/Import/LibraryImporter.swift:11)
- `var missed: [ImportedSong]` (Backend/Import/LibraryImporter.swift:12)

### SoundCloudSession (enum)

Declared: `Backend/Import/WebSessionImport/SoundCloudSession.swift:4`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 1

Uses: ImportedList, ImportedSong, SoundCloudLibrary

- `static func read(authorization: String, clientID: String, progress: (String) -> Void) async -> Outcome` (Backend/Import/WebSessionImport/SoundCloudSession.swift:57)

### SoundCloudSession.Outcome (enum)

Declared: `Backend/Import/WebSessionImport/SoundCloudSession.swift:8`

Used by: not traced (another type has the same name).

Uses: ImportedList, ImportedSong, SoundCloudLibrary

Cases: anonymous, lists, failed

### SpotifySession (enum)

Declared: `Backend/Import/WebSessionImport/SpotifySession.swift:4`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 1

Uses: ImportedList, SpotifyLibrary

- `static func isSignedIn(token: String) async -> Bool` (Backend/Import/WebSessionImport/SpotifySession.swift:23)
- `static func read(token: String, progress: (String) -> Void) async -> Outcome` (Backend/Import/WebSessionImport/SpotifySession.swift:42)

### SpotifySession.Outcome (enum)

Declared: `Backend/Import/WebSessionImport/SpotifySession.swift:8`

Used by: not traced (another type has the same name).

Uses: ImportedList, SpotifyLibrary

Cases: anonymous, lists, failed

### TidalSession (enum)

Declared: `Backend/Import/WebSessionImport/TidalSession.swift:4`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 1

Uses: ImportedList, TidalLibrary

- `static func read(token: String, progress: (String) -> Void) async -> Outcome` (Backend/Import/WebSessionImport/TidalSession.swift:38)

### TidalSession.Outcome (enum)

Declared: `Backend/Import/WebSessionImport/TidalSession.swift:8`

Used by: not traced (another type has the same name).

Uses: ImportedList, TidalLibrary

Cases: anonymous, lists, failed

### WebSessionImport (enum)

Declared: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:24`

Used by 2 files: `Backend/Import/WebSessionImport/DeezerSession.swift` 1, `Views/Settings/ExportifyImportView.swift` 3

Uses: DeezerSession, ImportedList, ImportedSong, SoundCloudLibrary, SpotifyLibrary, WebImportSite, WebViewHandle, YouTubeMusicLibrary, YouTubeMusicSession

- `static let tokenMessage` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:25)
- `static let soundCloudMessage` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:26)
- `static func configure(_ configuration: WKWebViewConfiguration, site: WebImportSite, handle: WebViewHandle)` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:96)
- `static func run(_ script: String, _ arguments: [String: Any], in view: WKWebView) async -> String?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:109)
- `static func loggedIn(site: WebImportSite, in view: WKWebView) async -> Bool` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:114)
- `static func read(site: WebImportSite, in view: WKWebView, progress: (String) -> Void) async -> [ImportedList]?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:122)

### WebViewHandle (class)

Declared: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:4`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 2

Uses: DeezerSession, ImportedList, ImportedSong, SoundCloudLibrary, SpotifyLibrary, WebImportSite, WebSessionImport, YouTubeMusicLibrary, YouTubeMusicSession

- `weak var view: WKWebView?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:5)
- `var onToken: ((String) -> Void)?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:6)
- `var onSoundCloud: ((String, String) -> Void)?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:7)
- `func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage)` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:10)

### YouTubeMusicSession (enum)

Declared: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:132`

Used by: no other file.

Uses: DeezerSession, ImportedList, ImportedSong, SoundCloudLibrary, SpotifyLibrary, WebImportSite, WebSessionImport, WebViewHandle, YouTubeMusicLibrary

- `static func isLoggedIn(_ view: WKWebView) async -> Bool` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:158)
- `static func read(_ view: WKWebView, progress: (String) -> Void) async -> [ImportedList]?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:180)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### configure (2 types)

- AppTips: `Views/Onboarding/Tips.swift:221`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:96`

### found (7 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:75`
- CleanText: `Core/Clean/CleanRun.swift:157`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:10`
- StartPlayback: `Backend/Playback/StartPlayback.swift:26`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### isLoggedIn (2 types)

- DeezerSession: `Backend/Import/WebSessionImport/DeezerSession.swift:29`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:158`

### isSignedIn (3 types)

- CommentsService: `Backend/Comments/CommentsService.swift:12`
- CreateService: `Backend/Create/CreateService.swift:165`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:23`

### lists (3 types)

- ImportCapture: `Core/Import/ImportCapture.swift:20`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:145`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:9`

### load (17 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### missed (2 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:63`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:12`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:23`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:60`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:37`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:46`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:70`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:22`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### profile (4 types)

- BackroomLink: `Core/Create/BackroomLink.swift:11`
- DeezerClient: `Backend/Import/DeezerClient.swift:7`
- SocialProfilePage: `Views/Social/SocialProfile.swift:458`
- SocialSample: `Views/Social/SocialSample.swift:202`

### read (16 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:80`
- DeezerSession: `Backend/Import/WebSessionImport/DeezerSession.swift:33`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:45`
- SoundCloudSession: `Backend/Import/WebSessionImport/SoundCloudSession.swift:57`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:42`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- TidalSession: `Backend/Import/WebSessionImport/TidalSession.swift:38`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:122`
- Work.Lane: `Backend/Work/Work.swift:56`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:180`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:56`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+Session.swift:73`

### run (13 types)

- AMRFileListDump: `App/BackroomApp.swift:305`
- BackdropDump: `Views/NowPlaying/NativeBackdrop.swift:127`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:195`
- CleanBook: `Core/Clean/CleanRun.swift:40`
- CleanJobs: `Backend/Clean/CleanJobs.swift:15`
- CleanPipeline: `Backend/Clean/CleanPipeline.swift:47`
- FrameDriver: `Views/Shared/SwipePager.swift:352`
- PageSlideDriver: `Views/Shared/SwipePager.swift:155`
- PausingClock: `Core/Create/PausingClock.swift:11`
- Retry: `Core/Work/Retry.swift:6`
- SongMenu: `Views/Shared/SongMenu.swift:10`
- Toast.Action: `Views/Shared/Toast.swift:14`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:109`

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

### total (5 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:57`
- LibraryImport: `Core/Library/LibraryArchive.swift:35`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:11`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:11`

### view (5 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:116`
- BackroomAnchor: `Views/MCUIHost/BackroomAccessories.swift:156`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:72`
- WebViewHandle: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:5`
