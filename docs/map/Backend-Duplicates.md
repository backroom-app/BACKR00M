# Backend-Duplicates

Folder `Backroom/Backend/Duplicates`: 2 files, 3 types, 25 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-State (2), Backend-Albums (1), Backend-AudioFiles (1), Backend-Library (1), Backend-Settings (1), Backend-Work (1), Core-Duplicates (1), Core-Models (1), Debug (1), Views-Album (1).

Its types are used from: Views-QueueTab (2), Backend-Clean (1), Backend-Library (1).

## Files

- `Backend/Duplicates/DuplicateLibrary.swift`: DuplicateLibrary, DuplicateLibrary.Info
- `Backend/Duplicates/SongCopies.swift`: SongCopies

## Types

### DuplicateLibrary (class)

Declared: `Backend/Duplicates/DuplicateLibrary.swift:5`

Used by 3 files: `Backend/Library/LibraryScanner.swift` 1, `Views/QueueTab/DuplicatesView.swift` 7, `Views/QueueTab/QueueFileRows.swift` 1

Uses: AudioFileFormat, DatabaseStore, DuplicateFinder, EmptiedFolderPrompt, FileDefaults, LibraryState, MediaItem, SameRecording, SongCopies, TouchLog, Work

- `static let shared` (Backend/Duplicates/DuplicateLibrary.swift:6)
- `private(set) var groups: [DuplicateFinder.Group]` (Backend/Duplicates/DuplicateLibrary.swift:16)
- `private(set) var checked` (Backend/Duplicates/DuplicateLibrary.swift:17)
- `private(set) var toCheck` (Backend/Duplicates/DuplicateLibrary.swift:18)
- `private(set) var looking` (Backend/Duplicates/DuplicateLibrary.swift:19)
- `private(set) var tracks: [String: MediaItem]` (Backend/Duplicates/DuplicateLibrary.swift:20)
- `private(set) var info: [String: Info]` (Backend/Duplicates/DuplicateLibrary.swift:21)
- `var offerShown` (Backend/Duplicates/DuplicateLibrary.swift:22)
- `var isChecking: Bool` (Backend/Duplicates/DuplicateLibrary.swift:27)
- `var found: [DuplicateFinder.Group]` (Backend/Duplicates/DuplicateLibrary.swift:31)
- `var archiveCount: Int` (Backend/Duplicates/DuplicateLibrary.swift:32)
- `var archiveBytes: Int64` (Backend/Duplicates/DuplicateLibrary.swift:33)
- `func sweep()` (Backend/Duplicates/DuplicateLibrary.swift:35)
- `func refresh(offering: Bool = false)` (Backend/Duplicates/DuplicateLibrary.swift:40)
- `func offerDismissed()` (Backend/Duplicates/DuplicateLibrary.swift:162)
- `func keep(_ id: String)` (Backend/Duplicates/DuplicateLibrary.swift:167)
- `func keepBest()` (Backend/Duplicates/DuplicateLibrary.swift:176)
- `func archive(_ ids: [String])` (Backend/Duplicates/DuplicateLibrary.swift:181)

### DuplicateLibrary.Info (struct)

Declared: `Backend/Duplicates/DuplicateLibrary.swift:8`

Used by: no other file.

Uses: AudioFileFormat, DatabaseStore, DuplicateFinder, EmptiedFolderPrompt, FileDefaults, LibraryState, MediaItem, SameRecording, SongCopies, TouchLog, Work

- `let quality: String` (Backend/Duplicates/DuplicateLibrary.swift:9)
- `let bytes: Int64` (Backend/Duplicates/DuplicateLibrary.swift:10)
- `let isLossless: Bool` (Backend/Duplicates/DuplicateLibrary.swift:11)
- `let bitrate: Int` (Backend/Duplicates/DuplicateLibrary.swift:12)
- `var codec` (Backend/Duplicates/DuplicateLibrary.swift:13)

### SongCopies (enum)

Declared: `Backend/Duplicates/SongCopies.swift:4`

Used by 2 files: `Backend/Clean/CleanPipeline.swift` 2, `Backend/Duplicates/DuplicateLibrary.swift` 1

Uses: LibraryState

- `static func recordings() -> [[String]]` (Backend/Duplicates/SongCopies.swift:5)
- `static func of(_ id: String) -> [String]` (Backend/Duplicates/SongCopies.swift:9)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### archive (4 types)

- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:43`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:181`
- LibraryFiles: `Backend/State/LibraryFiles.swift:21`
- LibraryState: `Backend/State/LibraryState.swift:837`

### archiveCount (2 types)

- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:74`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:32`

### bitrate (3 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:7`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:12`
- ModuleStreamResult: `Backend/Modules/ModuleModels.swift:16`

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

### checked (4 types)

- CleanText: `Core/Clean/CleanRun.swift:174`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:17`
- ImportPace: `Core/Import/ImportPace.swift:10`
- PlanState: `Core/Support/PlanState.swift:16`

### codec (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:17`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:9`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:13`

### found (7 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:75`
- CleanText: `Core/Clean/CleanRun.swift:166`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:11`
- StartPlayback: `Backend/Playback/StartPlayback.swift:37`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### groups (8 types)

- AlbumSection: `Backend/Models/Models.swift:147`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:87`

### info (4 types)

- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:21`
- ModuleEngine.Prepared: `Backend/Modules/ModuleEngine.swift:339`
- ModuleRegistry.PendingModule: `Backend/Modules/ModuleRegistry.swift:60`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:60`

### isLossless (4 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:12`
- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:13`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:6`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:11`

### keep (9 types)

- Covers: `Backend/Artwork/Covers.swift:184`, `Backend/Artwork/Covers.swift:192`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:167`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:162`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:164`
- QueueScrollAnchor: `Core/Playback/QueueScrollAnchor.swift:4`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### of (20 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- AuthReason: `Core/Create/AuthReason.swift:32`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentMatch: `Core/Comments/CommentMatch.swift:28`
- CommentSource: `Core/Comments/CommentWire.swift:14`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- ModuleReview: `Core/Modules/ModuleReview.swift:15`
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

### quality (4 types)

- Album: `Backend/Models/Models.swift:94`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:9`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:731`
- QualityPopover: `Views/Album/AlbumDetailPieces.swift:169`

### recordings (4 types)

- CommentsService: `Backend/Comments/CommentsService.swift:58`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:68`
- SongCopies: `Backend/Duplicates/SongCopies.swift:5`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:43`

### refresh (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:215`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:40`
- Lantern: `Backend/Support/Lantern+Device.swift:120`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:25`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:127`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:298`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:19`

### tracks (21 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:667`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:527`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:400`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:274`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:13`
- SocialRecap: `Views/Social/SocialSample.swift:97`
- SocialRecapArtist: `Views/Social/SocialSample.swift:83`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:136`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:30`
