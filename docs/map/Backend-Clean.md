# Backend-Clean

Folder `Backroom/Backend/Clean`: 5 files, 17 types, 67 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Clean (21), Core-Models (3), Backend-Create (2), Backend-Downloads (2), Backend-Work (2), Backend-Duplicates (1), Backend-Library (1), Backend-Lyrics (1), Backend-Playback (1), Backend-SavedData (1), Backend-Settings (1), Backend-Support (1), Core-Albums (1), Core-Search (1), Core-Shared (1), Views-Shared (1).

Its types are used from: Views-NowPlaying (4), Backend-Playback (2), Views-Settings (2), Backend-Library (1), Backend-State (1), Views-QueueTab (1), Views-Shared (1).

## Files

- `Backend/Clean/CleanAudio.swift`: CleanAudio, CleanAudioError, CleanMixer, CleanPrint (extension), RealFFT, StereoAudio, VocalSplitter
- `Backend/Clean/CleanJobs.swift`: CleanJobs
- `Backend/Clean/CleanLibrary.swift`: CleanAccess, CleanBadge, CleanLibrary, CleanRecord
- `Backend/Clean/CleanListener.swift`: CleanListener, CleanListenerError
- `Backend/Clean/CleanPipeline.swift`: CleanCandidate, CleanFadeCheck, CleanFailure, CleanPipeline

## Types

### CleanAccess (enum)

Declared: `Backend/Clean/CleanLibrary.swift:106`

Used by 1 files: `Backend/Clean/CleanJobs.swift` 2

Uses: AlbumDownloads, CleanBadge, CleanFade, CleanLibrary, CleanPrune, CleanRecord, Lantern, SavedFile

- `static var allowed: Bool` (Backend/Clean/CleanLibrary.swift:108)

### CleanAudio (enum)

Declared: `Backend/Clean/CleanAudio.swift:25`

Used by 2 files: `Backend/Clean/CleanListener.swift` 1, `Backend/Clean/CleanPipeline.swift` 2

Uses: CleanAudioError, CleanFade, CleanMixer, CleanPrint, DemucsLayout, RealFFT, SoundMatchLimits, StereoAudio, VocalSplitter, Work

- `static func read(_ url: URL) async throws -> StereoAudio` (Backend/Clean/CleanAudio.swift:26)
- `static func writeAAC(_ audio: StereoAudio, to url: URL) throws` (Backend/Clean/CleanAudio.swift:68)
- `static func writePCM(_ samples: [Float], to url: URL) throws` (Backend/Clean/CleanAudio.swift:80)

### CleanAudioError (enum)

Declared: `Backend/Clean/CleanAudio.swift:19`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 1

Uses: CleanAudio, CleanFade, CleanMixer, CleanPrint, DemucsLayout, RealFFT, SoundMatchLimits, StereoAudio, VocalSplitter, Work

Cases: unreadable, noModel, modelFailed

### CleanBadge (enum)

Declared: `Backend/Clean/CleanLibrary.swift:99`

Used by 1 files: `Views/Shared/ExplicitBadge.swift` 3

Uses: AlbumDownloads, CleanAccess, CleanFade, CleanLibrary, CleanPrune, CleanRecord, Lantern, SavedFile

- `static func letter(for id: String?) -> String` (Backend/Clean/CleanLibrary.swift:101)

### CleanCandidate (struct)

Declared: `Backend/Clean/CleanPipeline.swift:34`

Used by: no other file.

Uses: CleanAudio, CleanAudioError, CleanEvent, CleanFade, CleanFadeCheck, CleanFailure, CleanJobs, CleanLibrary, CleanListener, CleanMapRow, CleanMixer, CleanPipeline, CleanPlan, CleanPlanner, CleanPrint, CleanPrintCompare, CleanRecord, CleanStep, CleanText, CreateService, DatabaseStore, HeardWord, LyricLine, LyricsService, MediaItem, RecordingPick.Result, SongCopies, StereoAudio, TimedLyricLine, VocalSplitter, Work, WorkSafeWords

- `let row: CleanMapRow` (Backend/Clean/CleanPipeline.swift:35)
- `let offset: Double` (Backend/Clean/CleanPipeline.swift:36)

### CleanFadeCheck (enum)

Declared: `Backend/Clean/CleanPipeline.swift:209`

Used by: no other file.

Uses: CleanAudio, CleanAudioError, CleanCandidate, CleanEvent, CleanFade, CleanFailure, CleanJobs, CleanLibrary, CleanListener, CleanMapRow, CleanMixer, CleanPipeline, CleanPlan, CleanPlanner, CleanPrint, CleanPrintCompare, CleanRecord, CleanStep, CleanText, CreateService, DatabaseStore, HeardWord, LyricLine, LyricsService, MediaItem, RecordingPick.Result, SongCopies, StereoAudio, TimedLyricLine, VocalSplitter, Work, WorkSafeWords

- `static let longest` (Backend/Clean/CleanPipeline.swift:210)
- `static func valid(_ fades: [CleanFade]) -> Bool` (Backend/Clean/CleanPipeline.swift:212)

### CleanFailure (enum)

Declared: `Backend/Clean/CleanPipeline.swift:3`

Used by 1 files: `Backend/Clean/CleanJobs.swift` 2

Uses: CleanAudio, CleanAudioError, CleanCandidate, CleanEvent, CleanFade, CleanFadeCheck, CleanJobs, CleanLibrary, CleanListener, CleanMapRow, CleanMixer, CleanPipeline, CleanPlan, CleanPlanner, CleanPrint, CleanPrintCompare, CleanRecord, CleanStep, CleanText, CreateService, DatabaseStore, HeardWord, LyricLine, LyricsService, MediaItem, RecordingPick.Result, SongCopies, StereoAudio, TimedLyricLine, VocalSplitter, Work, WorkSafeWords

Cases: noFile, unreadable, noModel, splitFailed, noListener, nothingHeard, stopped

- `var message: String` (Backend/Clean/CleanPipeline.swift:12)

### CleanJobs (class)

Declared: `Backend/Clean/CleanJobs.swift:7`

Used by 4 files: `Backend/Clean/CleanPipeline.swift` 1, `Backend/Playback/PlaybackCoordinator+Preload.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 3, `Views/Settings/BackendSettingsView.swift` 1

Uses: AlbumDownloads, CacheMisses, CleanAccess, CleanBook, CleanFailure, CleanLibrary, CleanPipeline, CleanRun, CleanStep, Haptics, MediaItem, ModSettings, MusicBackend, VocalSplitter

- `static let shared` (Backend/Clean/CleanJobs.swift:8)
- `private(set) var book` (Backend/Clean/CleanJobs.swift:10)
- `func run(for id: String) -> CleanRun?` (Backend/Clean/CleanJobs.swift:15)
- `func ring(_ step: CleanStep, of id: String) -> Double` (Backend/Clean/CleanJobs.swift:17)
- `var isBusy: Bool` (Backend/Clean/CleanJobs.swift:19)
- `func start(_ track: MediaItem, quiet: Bool = false) -> Bool` (Backend/Clean/CleanJobs.swift:22)
- `func cleanAhead(_ track: MediaItem?)` (Backend/Clean/CleanJobs.swift:45)
- `static func hasAudio(_ track: MediaItem) -> Bool` (Backend/Clean/CleanJobs.swift:58)
- `static func audioFile(for track: MediaItem) -> URL?` (Backend/Clean/CleanJobs.swift:62)
- `func clear(_ id: String)` (Backend/Clean/CleanJobs.swift:67)
- `func setClean(_ on: Bool, for track: MediaItem)` (Backend/Clean/CleanJobs.swift:71)

### CleanLibrary (class)

Declared: `Backend/Clean/CleanLibrary.swift:16`

Used by 9 files: `Backend/Clean/CleanJobs.swift` 2, `Backend/Clean/CleanPipeline.swift` 4, `Backend/Library/LibraryScanner.swift` 1, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 2, `Backend/State/LibraryStateShown.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/QueueTab/QueueTabView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: AlbumDownloads, CleanAccess, CleanBadge, CleanFade, CleanPrune, CleanRecord, Lantern, SavedFile

- `static let shared` (Backend/Clean/CleanLibrary.swift:17)
- `nonisolated static var folder: URL` (Backend/Clean/CleanLibrary.swift:19)
- `private(set) var records: [String: CleanRecord]` (Backend/Clean/CleanLibrary.swift:25)
- `nonisolated static func fileName(for id: String) -> String` (Backend/Clean/CleanLibrary.swift:31)
- `nonisolated static func fileURL(for id: String) -> URL` (Backend/Clean/CleanLibrary.swift:40)
- `func record(for id: String?) -> CleanRecord?` (Backend/Clean/CleanLibrary.swift:44)
- `func isClean(_ id: String?) -> Bool` (Backend/Clean/CleanLibrary.swift:50)
- `func hasCleanCopy(_ id: String?) -> Bool` (Backend/Clean/CleanLibrary.swift:54)
- `func badgeLetter(for id: String?) -> String` (Backend/Clean/CleanLibrary.swift:58)
- `func cleanURL(for id: String) -> URL?` (Backend/Clean/CleanLibrary.swift:62)
- `func store(_ record: CleanRecord, for id: String)` (Backend/Clean/CleanLibrary.swift:67)
- `func setPlayClean(_ on: Bool, for id: String)` (Backend/Clean/CleanLibrary.swift:72)
- `func prune(libraryIDs: Set<String>)` (Backend/Clean/CleanLibrary.swift:82)
- `func removeAll()` (Backend/Clean/CleanLibrary.swift:92)

### CleanListener (enum)

Declared: `Backend/Clean/CleanListener.swift:11`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 2

Uses: CleanAudio, CleanFade, CleanListenerError, CleanPlanner, HeardWord, StereoAudio

- `static let spotPad` (Backend/Clean/CleanListener.swift:12)
- `static let spotGap` (Backend/Clean/CleanListener.swift:13)
- `static func words(in samples: [Float], locale: Locale = Locale(identifier: "en-US")) async throws -> [HeardWord]` (Backend/Clean/CleanListener.swift:15)
- `static func words(in samples: [Float], around fades: [CleanFade], locale: Locale = Locale(identifier: "en-US")) async throws -> [HeardWord]` (Backend/Clean/CleanListener.swift:22)
- `static func words(inFile file: URL, locale: Locale) async throws -> [HeardWord]` (Backend/Clean/CleanListener.swift:45)

### CleanListenerError (enum)

Declared: `Backend/Clean/CleanListener.swift:6`

Used by: no other file.

Uses: CleanAudio, CleanFade, CleanListener, CleanPlanner, HeardWord, StereoAudio

Cases: unavailable, unsupportedLocale

### CleanMixer (enum)

Declared: `Backend/Clean/CleanAudio.swift:288`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 1

Uses: CleanAudio, CleanAudioError, CleanFade, CleanPrint, DemucsLayout, RealFFT, SoundMatchLimits, StereoAudio, VocalSplitter, Work

- `static let ramp` (Backend/Clean/CleanAudio.swift:289)
- `static func vocalGain(count: Int, fades: [CleanFade], sampleRate: Double = StereoAudio.sampleRate) -> [Float]` (Backend/Clean/CleanAudio.swift:291)
- `static func render(mix: StereoAudio, vocals: StereoAudio, fades: [CleanFade]) -> StereoAudio` (Backend/Clean/CleanAudio.swift:315)

### CleanPipeline (enum)

Declared: `Backend/Clean/CleanPipeline.swift:40`

Used by 1 files: `Backend/Clean/CleanJobs.swift` 1

Uses: CleanAudio, CleanAudioError, CleanCandidate, CleanEvent, CleanFade, CleanFadeCheck, CleanFailure, CleanJobs, CleanLibrary, CleanListener, CleanMapRow, CleanMixer, CleanPlan, CleanPlanner, CleanPrint, CleanPrintCompare, CleanRecord, CleanStep, CleanText, CreateService, DatabaseStore, HeardWord, LyricLine, LyricsService, MediaItem, RecordingPick.Result, SongCopies, StereoAudio, TimedLyricLine, VocalSplitter, Work, WorkSafeWords

- `static let trustedAfter` (Backend/Clean/CleanPipeline.swift:41)
- `static func titleKey(for track: MediaItem) -> String` (Backend/Clean/CleanPipeline.swift:43)
- `static func run(_ track: MediaItem, send: (CleanEvent) -> Void) async throws -> CleanRecord` (Backend/Clean/CleanPipeline.swift:47)
- `nonisolated static func matching(_ rows: [CleanMapRow], print: CleanPrint) -> [CleanCandidate]` (Backend/Clean/CleanPipeline.swift:147)

### CleanRecord (struct)

Declared: `Backend/Clean/CleanLibrary.swift:4`

Used by 2 files: `Backend/Clean/CleanPipeline.swift` 2, `Views/NowPlaying/CleanSongSheet.swift` 1

Uses: AlbumDownloads, CleanAccess, CleanBadge, CleanFade, CleanLibrary, CleanPrune, Lantern, SavedFile

- `var file: String` (Backend/Clean/CleanLibrary.swift:5)
- `var fades: [CleanFade]` (Backend/Clean/CleanLibrary.swift:6)
- `var wordCount: Int` (Backend/Clean/CleanLibrary.swift:7)
- `var unclear: [Double]` (Backend/Clean/CleanLibrary.swift:8)
- `var listVersion: Int` (Backend/Clean/CleanLibrary.swift:9)
- `var playClean: Bool` (Backend/Clean/CleanLibrary.swift:10)
- `var made: Date` (Backend/Clean/CleanLibrary.swift:11)

### RealFFT (class)

Declared: `Backend/Clean/CleanAudio.swift:113`

Used by: no other file.

Uses: CleanAudio, CleanAudioError, CleanFade, CleanMixer, CleanPrint, DemucsLayout, SoundMatchLimits, StereoAudio, VocalSplitter, Work

- `let size: Int` (Backend/Clean/CleanAudio.swift:114)
- `init(log2n: Int)` (Backend/Clean/CleanAudio.swift:118)
- `func forward(_ frame: [Float], real: inout [Float], imag: inout [Float])` (Backend/Clean/CleanAudio.swift:126)
- `func inverse(real: inout [Float], imag: inout [Float], into frame: inout [Float])` (Backend/Clean/CleanAudio.swift:141)

### StereoAudio (struct)

Declared: `Backend/Clean/CleanAudio.swift:6`

Used by 2 files: `Backend/Clean/CleanListener.swift` 1, `Backend/Clean/CleanPipeline.swift` 3

Uses: CleanAudio, CleanAudioError, CleanFade, CleanMixer, CleanPrint, DemucsLayout, RealFFT, SoundMatchLimits, VocalSplitter, Work

- `var left: [Float]` (Backend/Clean/CleanAudio.swift:7)
- `var right: [Float]` (Backend/Clean/CleanAudio.swift:8)
- `static let sampleRate: Double` (Backend/Clean/CleanAudio.swift:9)
- `var count: Int` (Backend/Clean/CleanAudio.swift:11)
- `var seconds: Double` (Backend/Clean/CleanAudio.swift:12)
- `var mono: [Float]` (Backend/Clean/CleanAudio.swift:14)

### VocalSplitter (enum)

Declared: `Backend/Clean/CleanAudio.swift:161`

Used by 2 files: `Backend/Clean/CleanJobs.swift` 1, `Backend/Clean/CleanPipeline.swift` 1

Uses: CleanAudio, CleanAudioError, CleanFade, CleanMixer, CleanPrint, DemucsLayout, RealFFT, SoundMatchLimits, StereoAudio, Work

- `static var modelURL: URL?` (Backend/Clean/CleanAudio.swift:162)
- `static var isAvailable: Bool` (Backend/Clean/CleanAudio.swift:166)
- `static func vocals(of audio: StereoAudio, progress: (Double) -> Void) async throws -> StereoAudio` (Backend/Clean/CleanAudio.swift:168)

## Extensions here of types from elsewhere

### CleanPrint (from Core-Clean)

Extended in: `Backend/Clean/CleanAudio.swift:331`

- `static func make(_ audio: StereoAudio) -> CleanPrint` (Backend/Clean/CleanAudio.swift:332)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### allowed (2 types)

- CleanAccess: `Backend/Clean/CleanLibrary.swift:108`
- DownloadReuse: `Core/Downloads/DownloadReuse.swift:4`

### book (2 types)

- CleanJobs: `Backend/Clean/CleanJobs.swift:10`
- ScreenPictureBook.Booking: `Debug/ScreenPictureBook.swift:30`

### cleanAhead (3 types)

- CleanJobs: `Backend/Clean/CleanJobs.swift:45`
- ModSettings: `Backend/Settings/ModSettings.swift:35`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:20`

### clear (5 types)

- CleanBook: `Core/Clean/CleanRun.swift:81`
- CleanJobs: `Backend/Clean/CleanJobs.swift:67`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:103`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:82`
- SongLoudness: `Backend/Playback/SongLoudness.swift:67`

### count (19 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- Shelf: `Backend/Store/Cache.swift:377`
- ShowAllButton: `Views/History/HistoryPieces.swift:71`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### fades (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:830`
- CleanPlan: `Core/Clean/CleanPlan.swift:31`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:6`

### file (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### fileName (5 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:31`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:55`
- StoreKey: `Backend/Store/Cache.swift:4`
- String: `Backend/Store/Cache.swift:8`

### fileURL (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:95`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:407`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:40`
- PreloadStore: `Backend/Playback/PreloadStore.swift:26`

### folder (8 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:53`
- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:74`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:19`
- DatabaseStore: `Backend/Library/DatabaseStore.swift:6`
- HistoryChunks: `Backend/History/HistoryChunks.swift:5`
- PreloadStore: `Backend/Playback/PreloadStore.swift:4`
- ScreenPictures: `Debug/ScreenPictures.swift:7`
- SealedPlace: `Core/Store/SealedPlace.swift:4`

### forward (2 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:22`
- RealFFT: `Backend/Clean/CleanAudio.swift:126`

### isAvailable (3 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:38`
- HistoryStore: `Backend/History/HistoryStore.swift:383`
- VocalSplitter: `Backend/Clean/CleanAudio.swift:166`

### isBusy (3 types)

- CleanBook: `Core/Clean/CleanRun.swift:38`
- CleanJobs: `Backend/Clean/CleanJobs.swift:19`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:12`

### left (3 types)

- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:82`
- StereoAudio: `Backend/Clean/CleanAudio.swift:7`
- WheelCart: `Views/Album/AlbumActionRow.swift:204`

### letter (2 types)

- CleanBadge: `Backend/Clean/CleanLibrary.swift:101`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:14`

### listVersion (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:833`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:9`
- LibraryState: `Backend/State/LibraryState.swift:270`

### longest (4 types)

- CleanFadeCheck: `Backend/Clean/CleanPipeline.swift:210`
- EmailCode: `Core/Create/EmailCode.swift:5`
- SongLength: `Core/Shared/SongLength.swift:4`
- TagText: `Core/Support/TagText.swift:4`

### made (3 types)

- CleanRecord: `Backend/Clean/CleanLibrary.swift:11`
- CoverPicture: `Backend/Artwork/Covers.swift:17`
- Covers: `Backend/Artwork/Covers.swift:88`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:71`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:20`

### message (21 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:12`
- CreateService.APIError: `Backend/Create/CreateService.swift:38`
- EmptiedFolder: `Core/Library/LibraryArchive.swift:20`
- HistoryStore.Outcome: `Backend/History/HistoryStore.swift:24`
- LongPressTip: `Views/Onboarding/Tips.swift:79`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:42`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:72`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:65`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:51`
- LyricsStarTip: `Views/Onboarding/Tips.swift:58`
- MiniBarTip: `Views/Onboarding/Tips.swift:14`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:21`
- QualityTip: `Views/Onboarding/Tips.swift:93`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:35`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:154`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:130`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:100`
- TipCard: `Views/Onboarding/Tips.swift:183`
- TourStep: `Views/Onboarding/Tour.swift:47`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:86`

### offset (7 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- CleanPrintCompare: `Core/Clean/CleanPrint.swift:67`
- CleanPrintMatch: `Core/Clean/CleanPrint.swift:53`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:104`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:12`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:44`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:12`

### playClean (3 types)

- CleanRecord: `Backend/Clean/CleanLibrary.swift:10`
- ModSettings: `Backend/Settings/ModSettings.swift:38`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:21`

### prune (3 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:82`
- PreloadStore: `Backend/Playback/PreloadStore.swift:46`
- StoreDisk: `Backend/Store/StoreDisk.swift:45`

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

### record (7 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:44`
- FlightRecorder: `Debug/LaunchHooks.swift:528`
- HistoryStore: `Backend/History/HistoryStore.swift:211`
- LibraryLedger: `Backend/History/LibraryLedger.swift:188`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:94`
- PlayedSources: `Backend/Playback/PlayedSources.swift:13`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:89`

### removeAll (6 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:92`
- LRUCache: `Core/Shared/LRUCache.swift:55`, `Core/Shared/LRUCache.swift:61`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:181`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:153`
- Shelf: `Backend/Store/Cache.swift:365`, `Backend/Store/Cache.swift:373`
- StoreDisk: `Backend/Store/StoreDisk.swift:60`

### render (3 types)

- CleanMixer: `Backend/Clean/CleanAudio.swift:315`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:22`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:26`

### right (2 types)

- StereoAudio: `Backend/Clean/CleanAudio.swift:8`
- WheelCart: `Views/Album/AlbumActionRow.swift:206`

### ring (3 types)

- CleanBook: `Core/Clean/CleanRun.swift:42`
- CleanJobs: `Backend/Clean/CleanJobs.swift:17`
- Picture: `Core/Shared/Picture.swift:40`

### row (6 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Row.swift:9`
- CleanCandidate: `Backend/Clean/CleanPipeline.swift:35`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- SocialChartRow: `Views/Social/SocialProfile.swift:722`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### run (13 types)

- AMRFileListDump: `App/BackroomApp.swift:308`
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

### sampleRate (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:9`
- SoundMatch: `Backend/Albums/SoundMatch.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:9`

### seconds (12 types)

- AlbumStats: `Core/Stats/PlayStats.swift:73`
- ArtistStats: `Core/Stats/PlayStats.swift:57`
- BarWatch.Move: `Core/Shared/BarMotion.swift:44`
- HomeScrollFade: `Views/Library/LibraryView.swift:115`
- PlayedStats: `Core/Stats/PlayStats.swift:5`
- SongStats: `Core/Stats/PlayStats.swift:64`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Core/Stats/PlayStats.swift:103`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:9`

### size (23 types)

- ArtistMotionHeader: `Views/Artist/ArtistMotionHeader.swift:9`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:169`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:40`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:297`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:6`
- IconBox: `Views/Shared/IconBox.swift:14`
- InitialLetter: `Core/Shared/InitialLetter.swift:11`
- ItemDelta: `Core/History/HistoryModels.swift:21`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:14`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:8`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:14`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:219`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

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

### store (3 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:67`
- CreateService: `Backend/Create/CreateService.swift:434`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:86`

### unclear (4 types)

- CleanPlan: `Core/Clean/CleanPlan.swift:33`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:8`
- CleanRun: `Core/Clean/CleanRun.swift:102`
- CleanText: `Core/Clean/CleanRun.swift:171`

### wordCount (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:831`
- CleanPlan: `Core/Clean/CleanPlan.swift:32`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:7`

### words (5 types)

- CleanListener: `Backend/Clean/CleanListener.swift:15`, `Backend/Clean/CleanListener.swift:22`, `Backend/Clean/CleanListener.swift:45`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:20`
- LyricLine: `Core/Models/MusicModels.swift:166`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:14`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:16`
