# Backend-Albums

Folder `Backroom/Backend/Albums`: 4 files, 9 types, 45 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Library (4), Backend-Store (4), Core-Albums (3), Core-Search (3), Backend-Work (2), Core-Library (2), Core-Models (2), Backend-AudioFiles (1), Backend-Settings (1), Backend-Support (1), Core-Shared (1), Debug (1).

Its types are used from: Backend-Library (6), Views-Album (6), Backend-AudioFiles (1), Backend-Duplicates (1), Backend-Models (1), Backend-State (1), Debug (1), Views-QueueTab (1).

## Files

- `Backend/Albums/AlbumMergeSuggestions.swift`: AlbumMergeSuggestions
- `Backend/Albums/AlbumQuality.swift`: AlbumQuality, AlbumQuality.Row, AlbumQualityScanner
- `Backend/Albums/AlbumVersions.swift`: AlbumVersions, SameRecording
- `Backend/Albums/SoundMatch.swift`: SoundMatch, SoundMatch (extension), SoundMatch.Audio, SoundMatch.Verdict

## Types

### AlbumMergeSuggestions (enum)

Declared: `Backend/Albums/AlbumMergeSuggestions.swift:3`

Used by 2 files: `Views/Album/AlbumMergerView.swift` 1, `Views/QueueTab/QueueFileRows.swift` 1

Uses: ArtistCredits, LocalAlbum

- `static func suggestionGroups(in albums: [LocalAlbum]) -> [[LocalAlbum]]` (Backend/Albums/AlbumMergeSuggestions.swift:4)
- `static func foldAlbumTitle(_ title: String) -> String` (Backend/Albums/AlbumMergeSuggestions.swift:15)

### AlbumQuality (struct)

Declared: `Backend/Albums/AlbumQuality.swift:4`

Used by 3 files: `Backend/Models/Models.swift` 1, `Views/Album/AlbumDetailPieces.swift` 1, `Views/Album/LocalAlbumView.swift` 3

Uses: Activity, AlbumQualityScanner, AudioFileFormat, DatabaseStore, Hashing, MediaItem, Store, StorePolicy, TouchLog, Work

- `let label: String` (Backend/Albums/AlbumQuality.swift:10)
- `let rows: [Row]` (Backend/Albums/AlbumQuality.swift:11)
- `var isLossless: Bool` (Backend/Albums/AlbumQuality.swift:12)

### AlbumQuality.Row (struct)

Declared: `Backend/Albums/AlbumQuality.swift:5`

Used by: not traced (another type has the same name).

Uses: Activity, AlbumQualityScanner, AudioFileFormat, DatabaseStore, Hashing, MediaItem, Store, StorePolicy, TouchLog, Work

- `let title: String` (Backend/Albums/AlbumQuality.swift:6)
- `let detail: String` (Backend/Albums/AlbumQuality.swift:7)

### AlbumQualityScanner (enum)

Declared: `Backend/Albums/AlbumQuality.swift:16`

Used by 3 files: `Backend/Library/MediaLibrary.swift` 1, `Debug/LaunchHooks.swift` 3, `Views/Album/LocalAlbumView.swift` 2

Uses: Activity, AlbumQuality, AudioFileFormat, DatabaseStore, Hashing, MediaItem, Store, StorePolicy, TouchLog, Work

- `static func cached(_ tracks: [MediaItem]) -> AlbumQuality?` (Backend/Albums/AlbumQuality.swift:39)
- `nonisolated static func preload(_ albums: [[MediaItem]]) async` (Backend/Albums/AlbumQuality.swift:43)
- `static func scan(_ tracks: [MediaItem], albumID: String) async -> AlbumQuality?` (Backend/Albums/AlbumQuality.swift:54)
- `nonisolated static func majorityLabel(_ counts: [String: Int]) -> String?` (Backend/Albums/AlbumQuality.swift:94)
- `nonisolated static func key(_ tracks: [MediaItem]) -> String` (Backend/Albums/AlbumQuality.swift:101)
- `nonisolated static func losslessLabel(sampleRate: Double) -> String` (Backend/Albums/AlbumQuality.swift:141)

### AlbumVersions (enum)

Declared: `Backend/Albums/AlbumVersions.swift:4`

Used by 4 files: `Backend/Library/MediaLibrary.swift` 2, `Backend/State/LibraryStateLists.swift` 1, `Views/Album/LocalAlbumView.swift` 6, `Views/Album/OnlineAlbumView.swift` 1

Uses: AlbumEditionKey, AlbumEditions, CatalogMerge, DeluxeFold, FileDefaults, LibraryAlbumIndex, LocalAlbum, MediaItem, RecordingPick, SameRecording, SoundMatch, SoundMatchLimits, Store, StorePolicy, Work

- `nonisolated static func groups(_ albums: [LocalAlbum]) -> [[LocalAlbum]]` (Backend/Albums/AlbumVersions.swift:5)
- `nonisolated static func folded(_ albums: [LocalAlbum]) -> [LocalAlbum]` (Backend/Albums/AlbumVersions.swift:10)
- `nonisolated static func versions(of album: LocalAlbum, in albums: [LocalAlbum]) -> [LocalAlbum]` (Backend/Albums/AlbumVersions.swift:14)
- `static func shownExtras(of version: LocalAlbum, beside regular: LocalAlbum) -> Set<String>?` (Backend/Albums/AlbumVersions.swift:52)
- `static func extrasSettled(of version: LocalAlbum, beside regular: LocalAlbum) -> Bool` (Backend/Albums/AlbumVersions.swift:56)
- `static func rememberKnownExtras(of version: LocalAlbum, beside regular: LocalAlbum)` (Backend/Albums/AlbumVersions.swift:61)
- `static func loadExtras(of version: LocalAlbum, beside regular: LocalAlbum) async -> Bool` (Backend/Albums/AlbumVersions.swift:67)
- `static func cachedExtras(of version: LocalAlbum, beside regular: LocalAlbum) -> [MediaItem]?` (Backend/Albums/AlbumVersions.swift:76)
- `nonisolated static func complete(_ album: LocalAlbum) -> Bool` (Backend/Albums/AlbumVersions.swift:93)
- `static func extras(of version: LocalAlbum, beside regular: LocalAlbum) async -> [MediaItem]` (Backend/Albums/AlbumVersions.swift:100)
- `static func fold(_ deluxe: LocalAlbum, into regular: LocalAlbum) -> DeluxeFold.Plan` (Backend/Albums/AlbumVersions.swift:121)
- `static func loadFold(_ deluxe: LocalAlbum, into regular: LocalAlbum) async -> DeluxeFold.Plan` (Backend/Albums/AlbumVersions.swift:134)
- `nonisolated static func catalogFold(standard: [MediaItem], deluxe: [MediaItem]) -> DeluxeFold.Plan` (Backend/Albums/AlbumVersions.swift:168)

### SameRecording (enum)

Declared: `Backend/Albums/AlbumVersions.swift:182`

Used by 6 files: `Backend/AudioFiles/AudioSpecs.swift` 1, `Backend/Duplicates/DuplicateLibrary.swift` 1, `Backend/Library/LibraryDisk.swift` 1, `Backend/Library/LibraryScanner.swift` 1, `Backend/Library/MediaLibrary.swift` 4, `Backend/Library/OfflineDownloadManager.swift` 2

Uses: AlbumEditionKey, AlbumEditions, AlbumVersions, CatalogMerge, DeluxeFold, FileDefaults, LibraryAlbumIndex, LocalAlbum, MediaItem, RecordingPick, SoundMatch, SoundMatchLimits, Store, StorePolicy, Work

- `private(set) static var heard` (Backend/Albums/AlbumVersions.swift:198)
- `static func fileReplaced(_ id: String)` (Backend/Albums/AlbumVersions.swift:202)
- `static func filesReplaced(_ ids: [String])` (Backend/Albums/AlbumVersions.swift:206)
- `static func fileStamp(_ id: String) -> String` (Backend/Albums/AlbumVersions.swift:221)
- `static func known(_ a: String, _ b: String, titleIsNew: Bool = false) -> Bool?` (Backend/Albums/AlbumVersions.swift:225)
- `static func check(_ a: String, _ aFile: URL, _ b: String, _ bFile: URL, titleIsNew: Bool = false) async -> Bool` (Backend/Albums/AlbumVersions.swift:238)

### SoundMatch (enum)

Declared: `Backend/Albums/SoundMatch.swift:5`; extended: `Backend/Albums/SoundMatch.swift:241`

Used by 1 files: `Backend/Albums/AlbumVersions.swift` 5

Uses: SoundMatchLimits

- `static let sampleRate: Double` (Backend/Albums/SoundMatch.swift:6)
- `static func compare(_ a: Audio, _ b: Audio, titleIsNew: Bool = false) -> Verdict` (Backend/Albums/SoundMatch.swift:43)
- `static func bestShift(_ a: [Float], _ b: [Float]) -> Int` (Backend/Albums/SoundMatch.swift:138)
- `static func seconds(_ url: URL) async -> Double?` (Backend/Albums/SoundMatch.swift:242)
- `static func load(_ url: URL) async -> Audio?` (Backend/Albums/SoundMatch.swift:247)

### SoundMatch.Audio (struct)

Declared: `Backend/Albums/SoundMatch.swift:8`

Used by: no other file.

Uses: SoundMatchLimits

- `let mid: [Float]` (Backend/Albums/SoundMatch.swift:9)
- `let side: [Float]` (Backend/Albums/SoundMatch.swift:10)
- `var seconds: Double` (Backend/Albums/SoundMatch.swift:11)
- `init(left: [Float], right: [Float])` (Backend/Albums/SoundMatch.swift:13)
- `init(mid: [Float], side: [Float])` (Backend/Albums/SoundMatch.swift:25)

### SoundMatch.Verdict (struct)

Declared: `Backend/Albums/SoundMatch.swift:31`

Used by: not traced (another type has the same name).

Uses: SoundMatch.Audio, SoundMatchLimits

- `let differentShare: Double` (Backend/Albums/SoundMatch.swift:32)
- `let sameLength: Bool` (Backend/Albums/SoundMatch.swift:33)
- `let isSame: Bool` (Backend/Albums/SoundMatch.swift:34)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### cached (10 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:152`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:861`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:20`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:40`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:142`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Cache.swift:96`

### check (2 types)

- Lantern: `Backend/Support/Lantern.swift:85`
- SameRecording: `Backend/Albums/AlbumVersions.swift:238`

### compare (2 types)

- CleanPrintCompare: `Core/Clean/CleanPrint.swift:96`
- SoundMatch: `Backend/Albums/SoundMatch.swift:43`

### detail (14 types)

- ActivityItem: `Core/Support/ActivityItem.swift:34`
- ActivityRow: `Backend/Support/WorkActivity.swift:158`
- ActivityScan: `Backend/Support/WorkActivity.swift:13`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:9`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:89`
- SongCommentMatchPicker: `Views/NowPlaying/SongCommentsViews.swift:231`
- StatsRow: `Views/Shared/StatsLook.swift:66`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:26`

### fold (2 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:121`
- LyricMatch: `Core/Lyrics/LyricMatch.swift:4`

### folded (2 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:10`
- CatalogMerge: `Core/Search/CatalogIdentity.swift:8`

### groups (8 types)

- AlbumSection: `Backend/Models/Models.swift:147`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:87`

### heard (7 types)

- ListenClock: `Core/Playback/ListenClock.swift:4`
- ListeningSession: `Core/History/ListeningSession.swift:33`
- PlaySession: `Core/History/PlaySessions.swift:10`
- SameRecording: `Backend/Albums/AlbumVersions.swift:198`
- SessionHeader: `Core/History/ListeningSession.swift:57`
- SessionPlay: `Core/History/ListeningSession.swift:18`
- TrailRecorder: `Backend/History/TrailRecorder.swift:41`

### isLossless (4 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:12`
- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:13`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:6`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:11`

### isSame (3 types)

- CleanPrintMatch: `Core/Clean/CleanPrint.swift:56`
- SoundMatch.Verdict: `Backend/Albums/SoundMatch.swift:34`
- VersionComparison: `Backend/History/PlaylistDiff.swift:71`

### known (3 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:6`
- SameRecording: `Backend/Albums/AlbumVersions.swift:225`
- SongCover: `Core/Artwork/SongCover.swift:65`

### load (18 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LanternShop: `Backend/Support/Lantern+Shop.swift:40`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### mid (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:9`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:9`

### rows (22 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:82`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:399`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:473`
- CacheBook: `Backend/Support/WorkActivity.swift:185`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- CommentNoticeSamples: `Views/Social/CommentNoticeRows.swift:71`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:182`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:50`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:67`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### sampleRate (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:9`
- SoundMatch: `Backend/Albums/SoundMatch.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:9`

### scan (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:23`
- ActivityFeed: `Backend/Support/WorkActivity.swift:197`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:54`

### seconds (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:73`
- ArtistStats: `Core/Stats/PlayStats.swift:57`
- HomeScrollFade: `Views/Library/LibraryView.swift:115`
- MapTop: `Core/History/MapDays.swift:10`
- PlayShare.Row: `Core/Models/PlayShare.swift:7`
- PlayedStats: `Core/Stats/PlayStats.swift:5`
- SongStats: `Core/Stats/PlayStats.swift:64`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Core/Stats/PlayStats.swift:103`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:9`

### versions (12 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:32`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryFiles.swift:39`
- LibraryFiles: `Backend/State/LibraryFiles.swift:32`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:236`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:66`
- SongComments: `Views/NowPlaying/SongComments.swift:112`
