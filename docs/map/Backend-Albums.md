# Backend-Albums

Folder `Backroom/Backend/Albums`: 4 files, 9 types, 36 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Library (4), Backend-Store (4), Backend-Work (2), Core-Albums (2), Core-Library (2), Core-Models (2), Debug (2), Backend-AudioFiles (1), Backend-Settings (1), Backend-Support (1), Core-Search (1), Core-Shared (1).

Its types are used from: Backend-Library (5), Views-Album (5), Backend-Duplicates (1), Backend-Models (1), Debug (1), Views-Library (1), Views-QueueTab (1).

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

Uses: Activity, AlbumQualityScanner, AudioFileFormat, DatabaseStore, FreezeLog.Saved, Hashing, MediaItem, Store, StorePolicy, TouchLog, Work

- `let label: String` (Backend/Albums/AlbumQuality.swift:10)
- `let rows: [Row]` (Backend/Albums/AlbumQuality.swift:11)
- `var isLossless: Bool` (Backend/Albums/AlbumQuality.swift:12)

### AlbumQuality.Row (struct)

Declared: `Backend/Albums/AlbumQuality.swift:5`

Used by: not traced (another type has the same name).

Uses: Activity, AlbumQualityScanner, AudioFileFormat, DatabaseStore, FreezeLog.Saved, Hashing, MediaItem, Store, StorePolicy, TouchLog, Work

- `let title: String` (Backend/Albums/AlbumQuality.swift:6)
- `let detail: String` (Backend/Albums/AlbumQuality.swift:7)

### AlbumQualityScanner (enum)

Declared: `Backend/Albums/AlbumQuality.swift:16`

Used by 3 files: `Backend/Library/MediaLibrary.swift` 1, `Debug/LaunchHooks.swift` 3, `Views/Album/LocalAlbumView.swift` 2

Uses: Activity, AlbumQuality, AudioFileFormat, DatabaseStore, FreezeLog.Saved, Hashing, MediaItem, Store, StorePolicy, TouchLog, Work

- `static func cached(_ tracks: [MediaItem]) -> AlbumQuality?` (Backend/Albums/AlbumQuality.swift:39)
- `nonisolated static func preload(_ albums: [[MediaItem]]) async` (Backend/Albums/AlbumQuality.swift:43)
- `static func scan(_ tracks: [MediaItem], albumID: String) async -> AlbumQuality?` (Backend/Albums/AlbumQuality.swift:56)
- `nonisolated static func majorityLabel(_ counts: [String: Int]) -> String?` (Backend/Albums/AlbumQuality.swift:97)
- `nonisolated static func key(_ tracks: [MediaItem]) -> String` (Backend/Albums/AlbumQuality.swift:104)
- `nonisolated static func losslessLabel(sampleRate: Double) -> String` (Backend/Albums/AlbumQuality.swift:144)

### AlbumVersions (enum)

Declared: `Backend/Albums/AlbumVersions.swift:4`

Used by 3 files: `Backend/Library/MediaLibrary.swift` 2, `Views/Album/LocalAlbumView.swift` 2, `Views/Library/LibraryListsView.swift` 1

Uses: AlbumEditionKey, AlbumEditions, FileDefaults, LibraryAlbumIndex, LocalAlbum, MediaItem, SameRecording, SoundMatch, SoundMatchLimits, Store, StorePolicy, Work

- `nonisolated static func groups(_ albums: [LocalAlbum]) -> [[LocalAlbum]]` (Backend/Albums/AlbumVersions.swift:5)
- `nonisolated static func folded(_ albums: [LocalAlbum]) -> [LocalAlbum]` (Backend/Albums/AlbumVersions.swift:10)
- `nonisolated static func versions(of album: LocalAlbum, in albums: [LocalAlbum]) -> [LocalAlbum]` (Backend/Albums/AlbumVersions.swift:14)
- `static func cachedExtras(of version: LocalAlbum, beside regular: LocalAlbum) -> [MediaItem]?` (Backend/Albums/AlbumVersions.swift:30)
- `nonisolated static func complete(_ album: LocalAlbum) -> Bool` (Backend/Albums/AlbumVersions.swift:47)
- `static func extras(of version: LocalAlbum, beside regular: LocalAlbum) async -> [MediaItem]` (Backend/Albums/AlbumVersions.swift:54)

### SameRecording (enum)

Declared: `Backend/Albums/AlbumVersions.swift:78`

Used by 4 files: `Backend/Duplicates/DuplicateLibrary.swift` 1, `Backend/Library/LibraryScanner.swift` 1, `Backend/Library/MediaLibrary.swift` 5, `Backend/Library/OfflineDownloadManager.swift` 2

Uses: AlbumEditionKey, AlbumEditions, AlbumVersions, FileDefaults, LibraryAlbumIndex, LocalAlbum, MediaItem, SoundMatch, SoundMatchLimits, Store, StorePolicy, Work

- `static func fileReplaced(_ id: String)` (Backend/Albums/AlbumVersions.swift:97)
- `static func filesReplaced(_ ids: [String])` (Backend/Albums/AlbumVersions.swift:101)
- `static func known(_ a: String, _ b: String, titleIsNew: Bool = false) -> Bool?` (Backend/Albums/AlbumVersions.swift:115)
- `static func check(_ a: String, _ aFile: URL, _ b: String, _ bFile: URL, titleIsNew: Bool = false) async -> Bool` (Backend/Albums/AlbumVersions.swift:128)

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

### cached (9 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:143`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:839`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:19`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:169`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Cache.swift:92`

### check (2 types)

- Lantern: `Backend/Support/Lantern.swift:85`
- SameRecording: `Backend/Albums/AlbumVersions.swift:128`

### compare (2 types)

- CleanPrintCompare: `Core/Clean/CleanPrint.swift:96`
- SoundMatch: `Backend/Albums/SoundMatch.swift:43`

### detail (11 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:206`
- ActivityScan: `Backend/Support/WorkActivity.swift:61`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:70`
- StatsRow: `Views/Shared/StatsLook.swift:64`

### folded (2 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:10`
- CatalogMerge: `Core/Search/CatalogIdentity.swift:8`

### groups (7 types)

- AlbumSection: `Backend/Models/Models.swift:146`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`

### isLossless (4 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:12`
- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:13`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:6`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:11`

### isSame (3 types)

- CleanPrintMatch: `Core/Clean/CleanPrint.swift:56`
- SoundMatch.Verdict: `Backend/Albums/SoundMatch.swift:34`
- VersionComparison: `Backend/History/PlaylistDiff.swift:71`

### key (25 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:34`
- AlbumEditionKey: `Core/Library/AlbumEditionKey.swift:19`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:104`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:89`
- ArtistCredit: `Core/Search/ArtistCredit.swift:35`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:28`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:20`
- ArtworkStore.AlbumArtworkOptions: `Backend/Artwork/ArtworkStore.swift:398`
- ArtworkStore.ArtworkAlbumRecord: `Backend/Artwork/ArtworkStore.swift:29`
- BarWatch.Move: `Core/Shared/BarMotion.swift:41`
- DatabaseStore.MergeMember: `Backend/Library/DatabaseStore.swift:41`
- FavoritesFile: `Core/Library/FavoritesFile.swift:18`
- HistoryHash: `Backend/History/HistoryHash.swift:4`
- Lantern: `Backend/Support/Lantern.swift:81`
- LastFMClient.Session: `Backend/LastFM/LastFMClient.swift:8`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:121`
- LibraryPin: `Core/Library/LibraryPinList.swift:17`
- LoadingSong: `Core/Playback/PlaybackRules.swift:109`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:25`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:32`
- SocialSongFind: `Core/Create/SocialSongFind.swift:22`
- SongShown: `Core/SongState/SongState.swift:31`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:369`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:8`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:18`

### known (3 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:6`
- SameRecording: `Backend/Albums/AlbumVersions.swift:115`
- SongCover: `Core/Artwork/SongCover.swift:65`

### label (25 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:668`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:5`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Artwork/ImageStore.swift:13`
- LibrarySongSort: `Core/Library/LibraryLists.swift:6`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:704`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:175`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:78`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:119`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:109`

### load (15 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:154`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- Covers: `Backend/Artwork/Covers.swift:44`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:242`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:10`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### mid (2 types)

- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:9`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:9`

### rows (19 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:83`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:385`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:459`
- CacheBook: `Backend/Support/WorkActivity.swift:233`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:116`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:41`
- SearchService: `Backend/Search/SearchService.swift:27`
- Song: `Backend/Models/Models.swift:66`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### sampleRate (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:9`
- SoundMatch: `Backend/Albums/SoundMatch.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:9`

### scan (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:71`
- ActivityFeed: `Backend/Support/WorkActivity.swift:245`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:56`

### seconds (10 types)

- BarWatch.Move: `Core/Shared/BarMotion.swift:44`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:203`
- PlayHistoryStore.ArtistStats: `Backend/Library/PlayHistoryStore.swift:187`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:194`
- PlayedStats: `Backend/Library/PlayHistoryStore.swift:10`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Views/Stats/StatsGraph.swift:13`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`

### versions (10 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryState.swift:739`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:262`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:678`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:81`
- SongComments: `Views/NowPlaying/SongComments.swift:77`
