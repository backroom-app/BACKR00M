# Core-Work

Folder `Backroom/Core/Work`: 3 files, 6 types, 11 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-Work (4).

## Files

- `Core/Work/Debounce.swift`: Debounce
- `Core/Work/Newest.swift`: NewestAnswer, NewestAnswer.Ticket, NewestAnswerByKey, NewestAnswerByKey.Ticket
- `Core/Work/Retry.swift`: Retry

## Types

### Debounce (class)

Declared: `Core/Work/Debounce.swift:4`

Used by 1 files: `Backend/Work/Waits.swift` 2

- `init(after quiet: Duration, sleep: Sleep)` (Core/Work/Debounce.swift:12)
- `func call(_ body: () async -> Void)` (Core/Work/Debounce.swift:17)
- `func cancel()` (Core/Work/Debounce.swift:31)

### NewestAnswer (struct)

Declared: `Core/Work/Newest.swift:3`

Used by 1 files: `Backend/Work/Work.swift` 1

Uses: NewestAnswerByKey

- `var latest: Ticket` (Core/Work/Newest.swift:12)
- `mutating func next() -> Ticket` (Core/Work/Newest.swift:15)
- `func holds(_ ticket: Ticket?) -> Bool` (Core/Work/Newest.swift:20)

### NewestAnswer.Ticket (struct)

Declared: `Core/Work/Newest.swift:4`

Used by: not traced (another type has the same name).

Uses: NewestAnswerByKey

### NewestAnswerByKey (struct)

Declared: `Core/Work/Newest.swift:26`

Used by 1 files: `Backend/Work/Work.swift` 1

Uses: NewestAnswer

- `func latest(_ key: Key) -> Ticket?` (Core/Work/Newest.swift:37)
- `mutating func next(_ key: Key) -> Ticket` (Core/Work/Newest.swift:42)
- `func holds(_ ticket: Ticket?) -> Bool` (Core/Work/Newest.swift:48)
- `mutating func forget(_ key: Key)` (Core/Work/Newest.swift:53)

### NewestAnswerByKey.Ticket (struct)

Declared: `Core/Work/Newest.swift:27`

Used by: not traced (another type has the same name).

Uses: NewestAnswer

### Retry (enum)

Declared: `Core/Work/Retry.swift:3`

Used by 1 files: `Backend/Work/Waits.swift` 1

- `static func run( waits: [Duration], isolation: isolated (any Actor)? = #isolation, sleep: Sleep, _ body: () async -> Bool ) async -> Bool` (Core/Work/Retry.swift:6)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### call (3 types)

- CreateService: `Backend/Create/CreateService.swift:664`
- Debounce: `Core/Work/Debounce.swift:17`
- SocialReports: `Core/Models/SocialReport.swift:60`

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

### forget (9 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:293`
- Lantern: `Backend/Support/Lantern+Device.swift:189`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:179`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### holds (4 types)

- LibraryState: `Backend/State/LibraryState.swift:297`
- NewestAnswer: `Core/Work/Newest.swift:20`
- NewestAnswerByKey: `Core/Work/Newest.swift:48`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:14`

### latest (5 types)

- ArtistCatalogView.VersionGroup: `Views/Trackers/ArtistCatalogView.swift:376`
- InboxGroup: `Core/Models/InboxGroups.swift:20`
- NewestAnswer: `Core/Work/Newest.swift:12`
- NewestAnswerByKey: `Core/Work/Newest.swift:37`
- SongCover: `Core/Artwork/SongCover.swift:82`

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
