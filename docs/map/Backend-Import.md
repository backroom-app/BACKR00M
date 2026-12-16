# Backend-Import

Folder `Backroom/Backend/Import`: 8 files, 15 types, 34 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Import (31), Backend-History (4), Backend-Modules (3), Backend-Store (2), Backend-Work (2), Backend-Search (1), Backend-State (1), Core-Models (1), Core-Search (1), Core-Shared (1).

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

Uses: DeezerProfile, ImportedList, NetworkActivity

- `static func profile(_ userID: String) async -> [ImportedList]?` (Backend/Import/DeezerClient.swift:7)

### DeezerSession (enum)

Declared: `Backend/Import/WebSessionImport/DeezerSession.swift:4`

Used by 1 files: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 2

Uses: DeezerGateway, ImportedList, ImportedSong, WebSessionImport, WebSignIn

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

Declared: `Backend/Import/LibraryImporter.swift:6`

Used by 1 files: `Views/Settings/ImportLibraryView.swift` 2

Uses: CatalogMerge, ImportMatch, ImportModuleTurn, ImportPace, ImportPlaylist, ImportWindow, ImportedList, ImportedSong, LibraryImportFile, LibraryState, MediaItem, ModuleError, ModuleInfo, ModuleRegistry, Work

- `static let shared` (Backend/Import/LibraryImporter.swift:7)
- `private(set) var phase` (Backend/Import/LibraryImporter.swift:23)
- `var isWorking: Bool` (Backend/Import/LibraryImporter.swift:52)
- `func start(_ lists: [ImportedList])` (Backend/Import/LibraryImporter.swift:57)
- `func resume()` (Backend/Import/LibraryImporter.swift:72)
- `func cancel()` (Backend/Import/LibraryImporter.swift:77)
- `func phoneLists() async -> [ImportedList]?` (Backend/Import/LibraryImporter.swift:266)

### LibraryImporter.Phase (enum)

Declared: `Backend/Import/LibraryImporter.swift:16`

Used by 1 files: `Views/Search/PullDownToOpen.swift` 2

Uses: CatalogMerge, ImportMatch, ImportModuleTurn, ImportPace, ImportPlaylist, ImportWindow, ImportedList, ImportedSong, LibraryImportFile, LibraryImporter.Summary, LibraryState, MediaItem, ModuleError, ModuleInfo, ModuleRegistry, Work

Cases: idle, working, stopped, finished

### LibraryImporter.Summary (struct)

Declared: `Backend/Import/LibraryImporter.swift:9`

Used by: no other file.

Uses: CatalogMerge, ImportMatch, ImportModuleTurn, ImportPace, ImportPlaylist, ImportWindow, ImportedList, ImportedSong, LibraryImportFile, LibraryImporter.Phase, LibraryState, MediaItem, ModuleError, ModuleInfo, ModuleRegistry, Work

- `var lists` (Backend/Import/LibraryImporter.swift:10)
- `var found` (Backend/Import/LibraryImporter.swift:11)
- `var total` (Backend/Import/LibraryImporter.swift:12)
- `var missed: [ImportedSong]` (Backend/Import/LibraryImporter.swift:13)

### SoundCloudSession (enum)

Declared: `Backend/Import/WebSessionImport/SoundCloudSession.swift:4`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 1

Uses: ImportedList, ImportedSong, NetworkActivity, SoundCloudLibrary

- `static func read(authorization: String, clientID: String, progress: (String) -> Void) async -> Outcome` (Backend/Import/WebSessionImport/SoundCloudSession.swift:58)

### SoundCloudSession.Outcome (enum)

Declared: `Backend/Import/WebSessionImport/SoundCloudSession.swift:8`

Used by: not traced (another type has the same name).

Uses: ImportedList, ImportedSong, NetworkActivity, SoundCloudLibrary

Cases: anonymous, lists, failed

### SpotifySession (enum)

Declared: `Backend/Import/WebSessionImport/SpotifySession.swift:4`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 1

Uses: ImportPace, ImportedList, NetworkActivity, Notice, SpotifyImportProblem, SpotifyLibrary, Work

- `static func isSignedIn(token: String) async -> Bool` (Backend/Import/WebSessionImport/SpotifySession.swift:30)
- `static func read(token: String, progress: (String) -> Void) async -> Outcome` (Backend/Import/WebSessionImport/SpotifySession.swift:70)

### SpotifySession.Outcome (enum)

Declared: `Backend/Import/WebSessionImport/SpotifySession.swift:8`

Used by: not traced (another type has the same name).

Uses: ImportPace, ImportedList, NetworkActivity, Notice, SpotifyImportProblem, SpotifyLibrary, Work

Cases: anonymous, lists, failed

### TidalSession (enum)

Declared: `Backend/Import/WebSessionImport/TidalSession.swift:4`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 1

Uses: ImportedList, NetworkActivity, TidalLibrary

- `static func read(token: String, progress: (String) -> Void) async -> Outcome` (Backend/Import/WebSessionImport/TidalSession.swift:39)

### TidalSession.Outcome (enum)

Declared: `Backend/Import/WebSessionImport/TidalSession.swift:8`

Used by: not traced (another type has the same name).

Uses: ImportedList, NetworkActivity, TidalLibrary

Cases: anonymous, lists, failed

### WebSessionImport (enum)

Declared: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:30`

Used by 2 files: `Backend/Import/WebSessionImport/DeezerSession.swift` 1, `Views/Settings/ExportifyImportView.swift` 3

Uses: DeezerSession, ImportedList, ImportedSong, SoundCloudLibrary, SpotifyLibrary, WebImportSite, WebSignIn, WebViewHandle, YouTubeMusicLibrary, YouTubeMusicSession

- `static let tokenMessage` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:31)
- `static let soundCloudMessage` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:32)
- `static func configure(_ configuration: WKWebViewConfiguration, site: WebImportSite, handle: WebViewHandle)` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:102)
- `static func run(_ script: String, _ arguments: [String: Any], in view: WKWebView) async -> String?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:116)
- `static func loggedIn(site: WebImportSite, in view: WKWebView) async -> Bool` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:121)
- `static func read(site: WebImportSite, in view: WKWebView, progress: (String) -> Void) async -> [ImportedList]?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:129)

### WebViewHandle (class)

Declared: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:4`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 2

Uses: DeezerSession, ImportedList, ImportedSong, SoundCloudLibrary, SpotifyLibrary, WebImportSite, WebSessionImport, WebSignIn, YouTubeMusicLibrary, YouTubeMusicSession

- `weak var view: WKWebView?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:5)
- `var site: WebImportSite` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:6)
- `var onToken: ((String) -> Void)?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:7)
- `var onSoundCloud: ((String, String) -> Void)?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:8)
- `func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage)` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:11)

### YouTubeMusicSession (enum)

Declared: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:139`

Used by: no other file.

Uses: DeezerSession, ImportedList, ImportedSong, SoundCloudLibrary, SpotifyLibrary, WebImportSite, WebSessionImport, WebSignIn, WebViewHandle, YouTubeMusicLibrary

- `static func isLoggedIn(_ view: WKWebView) async -> Bool` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:165)
- `static func read(_ view: WKWebView, progress: (String) -> Void) async -> [ImportedList]?` (Backend/Import/WebSessionImport/YouTubeMusicSession.swift:187)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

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

### configure (2 types)

- AppTips: `Views/Onboarding/Tips.swift:221`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:102`

### found (7 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:75`
- CleanText: `Core/Clean/CleanRun.swift:166`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:11`
- StartPlayback: `Backend/Playback/StartPlayback.swift:37`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### isLoggedIn (2 types)

- DeezerSession: `Backend/Import/WebSessionImport/DeezerSession.swift:29`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:165`

### isSignedIn (3 types)

- CommentsService: `Backend/Comments/CommentsService.swift:12`
- CreateService: `Backend/Create/CreateService.swift:178`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:30`

### lists (3 types)

- ImportCapture: `Core/Import/ImportCapture.swift:20`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:145`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:10`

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
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:13`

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

### profile (4 types)

- BackroomLink: `Core/Create/BackroomLink.swift:11`
- DeezerClient: `Backend/Import/DeezerClient.swift:7`
- SocialProfilePage: `Views/Social/SocialProfile.swift:470`
- SocialSample: `Views/Social/SocialSample.swift:202`

### read (17 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:80`
- DeezerSession: `Backend/Import/WebSessionImport/DeezerSession.swift:33`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:25`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:45`
- SoundCloudSession: `Backend/Import/WebSessionImport/SoundCloudSession.swift:58`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:70`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- TidalSession: `Backend/Import/WebSessionImport/TidalSession.swift:39`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:129`
- Work.Lane: `Backend/Work/Work.swift:56`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:187`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:72`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+Session.swift:73`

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

### site (5 types)

- BackroomLink: `Core/Create/BackroomLink.swift:4`
- ExportifyImportSheet: `Views/Settings/ExportifyImportView.swift:5`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:190`
- NetworkLedger: `Core/History/NetworkLedger.swift:23`
- WebViewHandle: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:6`

### total (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:9`
- LibraryImport: `Core/Library/LibraryArchive.swift:35`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:12`
- NetworkLedger: `Core/History/NetworkLedger.swift:75`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:11`

### view (5 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:116`
- BackroomAnchor: `Views/MCUIHost/BackroomAccessories.swift:156`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:72`
- WebViewHandle: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:5`
