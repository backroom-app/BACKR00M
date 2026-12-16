# Core-Duplicates

Folder `Backroom/Core/Duplicates`: 1 files, 4 types, 28 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Views-QueueTab (2), Backend-Duplicates (1).

## Files

- `Core/Duplicates/DuplicateFinder.swift`: DuplicateFinder, DuplicateFinder.Copy, DuplicateFinder.Group, DuplicateFinder.Review

## Types

### DuplicateFinder (enum)

Declared: `Core/Duplicates/DuplicateFinder.swift:3`

Used by 2 files: `Backend/Duplicates/DuplicateLibrary.swift` 12, `Views/QueueTab/DuplicatesView.swift` 3

- `static let sameBitrateSlack` (Core/Duplicates/DuplicateFinder.swift:12)
- `static func identical(_ a: Copy, _ b: Copy) -> Bool` (Core/Duplicates/DuplicateFinder.swift:14)
- `static func automatic(_ groups: [Group], quality: [String: Copy], keptByHand: Set<String> = []) -> [String]` (Core/Duplicates/DuplicateFinder.swift:21)
- `static func better(_ a: Copy, _ b: Copy) -> Bool` (Core/Duplicates/DuplicateFinder.swift:50)
- `static func groups(_ recordings: [[String]], quality: [String: Copy]) -> [Group]` (Core/Duplicates/DuplicateFinder.swift:57)
- `static func songProgress(_ pairs: [(String, String)], done: Int) -> (checked: Int, total: Int)` (Core/Duplicates/DuplicateFinder.swift:65)
- `static func archiveCount(_ groups: [Group]) -> Int` (Core/Duplicates/DuplicateFinder.swift:74)

### DuplicateFinder.Copy (struct)

Declared: `Core/Duplicates/DuplicateFinder.swift:4`

Used by: not traced (another type has the same name).

Uses: DuplicateFinder.Review

- `let trackID: String` (Core/Duplicates/DuplicateFinder.swift:5)
- `let isLossless: Bool` (Core/Duplicates/DuplicateFinder.swift:6)
- `let bitrate: Int` (Core/Duplicates/DuplicateFinder.swift:7)
- `let bytes: Int64` (Core/Duplicates/DuplicateFinder.swift:8)
- `var codec` (Core/Duplicates/DuplicateFinder.swift:9)

### DuplicateFinder.Group (struct)

Declared: `Core/Duplicates/DuplicateFinder.swift:37`

Used by: not traced (another type has the same name).

Uses: DuplicateFinder.Review

- `let ids: [String]` (Core/Duplicates/DuplicateFinder.swift:38)
- `let kept: Set<String>` (Core/Duplicates/DuplicateFinder.swift:39)
- `var id: String` (Core/Duplicates/DuplicateFinder.swift:41)
- `var keep: String?` (Core/Duplicates/DuplicateFinder.swift:42)
- `var archive: [String]` (Core/Duplicates/DuplicateFinder.swift:43)
- `func keeping(_ chosen: Set<String>) -> Group` (Core/Duplicates/DuplicateFinder.swift:45)

### DuplicateFinder.Review (struct)

Declared: `Core/Duplicates/DuplicateFinder.swift:77`

Used by 1 files: `Views/QueueTab/DuplicatesView.swift` 3

- `let cards: [String]` (Core/Duplicates/DuplicateFinder.swift:78)
- `private(set) var position` (Core/Duplicates/DuplicateFinder.swift:79)
- `private(set) var archived: [String]` (Core/Duplicates/DuplicateFinder.swift:80)
- `init(_ groups: [Group])` (Core/Duplicates/DuplicateFinder.swift:82)
- `var current: String?` (Core/Duplicates/DuplicateFinder.swift:86)
- `var next: String?` (Core/Duplicates/DuplicateFinder.swift:87)
- `var done: Bool` (Core/Duplicates/DuplicateFinder.swift:88)
- `var shown: Int` (Core/Duplicates/DuplicateFinder.swift:89)
- `var remaining: [String]` (Core/Duplicates/DuplicateFinder.swift:90)
- `mutating func decide(keep: Bool)` (Core/Duplicates/DuplicateFinder.swift:92)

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

### archived (2 types)

- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:80`
- LibraryFiles: `Backend/State/LibraryFiles.swift:24`

### automatic (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:7`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:547`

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

### cards (5 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:35`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:98`
- ApplePageShelf: `Core/Search/ArtistPage.swift:14`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:78`
- SwipePager: `Views/Shared/SwipePager.swift:24`

### codec (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:17`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:9`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:13`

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

### done (2 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:8`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:88`

### groups (8 types)

- AlbumSection: `Backend/Models/Models.swift:147`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:87`

### ids (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:219`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:22`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:47`
- DeluxeExtras: `Views/Album/LocalAlbumView.swift:269`
- DownloadAccessoryIDs: `Backend/Downloads/Downloads.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:38`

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
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:166`
- QueueScrollAnchor: `Core/Playback/QueueScrollAnchor.swift:4`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### keeping (2 types)

- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:45`
- LibraryPinList: `Core/Library/LibraryPinList.swift:95`

### kept (4 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:49`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:235`
- NetworkLedger: `Core/History/NetworkLedger.swift:20`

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

### position (5 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:41`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:25`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:79`
- ListeningSession: `Core/History/ListeningSession.swift:37`
- PlayerSnapshot: `Core/History/ListeningSession.swift:90`

### trackID (7 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LockScreenSync.State: `Core/Playback/LockScreenSync.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:147`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`
