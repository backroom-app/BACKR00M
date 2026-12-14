# Backend-Import

Folder `Backroom/Backend/Import`: 3 files, 5 types, 14 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Import (8), Backend-Search (2), Backend-Store (2), Backend-State (1), Backend-Work (1), Core-Models (1), Core-Search (1).

Its types are used from: Views-Settings (3), Views-Search (1).

## Files

- `Backend/Import/DeezerClient.swift`: DeezerClient
- `Backend/Import/ImportAppIcons.swift`: ImportAppIcons
- `Backend/Import/LibraryImporter.swift`: LibraryImporter, LibraryImporter.Phase, LibraryImporter.Summary

## Types

### DeezerClient (enum)

Declared: `Backend/Import/DeezerClient.swift:3`

Used by 1 files: `Views/Settings/ImportLibraryView.swift` 1

Uses: DeezerProfile, ImportedList

- `static func profile(_ userID: String) async -> [ImportedList]?` (Backend/Import/DeezerClient.swift:7)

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

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### found (7 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:75`
- CleanText: `Core/Clean/CleanRun.swift:166`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:10`
- StartPlayback: `Backend/Playback/StartPlayback.swift:26`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### lists (3 types)

- ImportCapture: `Core/Import/ImportCapture.swift:20`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:118`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:9`

### load (17 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:157`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:42`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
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
- SocialProfilePage: `Views/Social/SocialProfile.swift:442`
- SocialSample: `Views/Social/SocialSample.swift:183`

### resume (4 types)

- AlbumPageActivity: `Views/Album/AlbumPageHost.swift:13`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:56`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:10`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:1210`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:16`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:221`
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
- SocialListening: `Views/Social/SocialProfile.swift:311`
- StatsDay: `Core/Stats/PlayStats.swift:101`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

### total (4 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:57`
- LibraryImport: `Core/Library/LibraryArchive.swift:35`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:11`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`
