# Core-Artist

Folder `Backroom/Core/Artist`: 3 files, 7 types, 13 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Search (1).

Its types are used from: Views-Artist (4), Views-Library (4).

## Files

- `Core/Artist/ArtistReleaseList.swift`: ArtistReleaseList, ArtistReleaseList.Entry
- `Core/Artist/ArtistSectionOrder.swift`: ArtistSectionOrder, ArtistShelf, ArtistShelfPage
- `Core/Artist/ArtistSongSource.swift`: ArtistMenuPlace, ArtistSongSource

## Types

### ArtistMenuPlace (enum)

Declared: `Core/Artist/ArtistSongSource.swift:9`

Used by 1 files: `Views/Library/LibraryPins.swift` 1

Uses: ArtistSongSource

Cases: trackers, library, search

- `var sources: [ArtistSongSource]` (Core/Artist/ArtistSongSource.swift:14)
- `func songs<Song: Sendable>(isolation: isolated (any Actor)? = #isolation, from load: (ArtistSongSource) async -> [Song]) async -> [Song]` (Core/Artist/ArtistSongSource.swift:21)

### ArtistReleaseList (enum)

Declared: `Core/Artist/ArtistReleaseList.swift:3`

Used by 1 files: `Views/Library/LocalArtistCatalogView.swift` 2

Uses: CatalogMerge

- `static func merged<Item>(library: [Entry<Item>], apple: [Entry<Item>]) -> [Item]` (Core/Artist/ArtistReleaseList.swift:10)

### ArtistReleaseList.Entry (struct)

Declared: `Core/Artist/ArtistReleaseList.swift:4`

Used by: not traced (another type has the same name).

Uses: CatalogMerge

- `let title: String` (Core/Artist/ArtistReleaseList.swift:5)
- `let year: Int?` (Core/Artist/ArtistReleaseList.swift:6)
- `let item: Item` (Core/Artist/ArtistReleaseList.swift:7)

### ArtistSectionOrder (enum)

Declared: `Core/Artist/ArtistSectionOrder.swift:27`

Used by 3 files: `Views/Artist/ArtistShelves.swift` 5, `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1

Uses: ArtistShelf, ArtistShelfPage

- `static let key` (Core/Artist/ArtistSectionOrder.swift:28)
- `static func arranged(saved: [String]) -> [ArtistShelf]` (Core/Artist/ArtistSectionOrder.swift:30)
- `static func saved(_ order: [ArtistShelf]) -> [String]` (Core/Artist/ArtistSectionOrder.swift:44)
- `static func moving(_ order: [ArtistShelf], from source: IndexSet, to destination: Int) -> [ArtistShelf]` (Core/Artist/ArtistSectionOrder.swift:48)
- `static func libraryPages(_ order: [ArtistShelf]) -> [ArtistShelfPage]` (Core/Artist/ArtistSectionOrder.swift:56)
- `static func libraryPage(for shelf: ArtistShelf) -> ArtistShelfPage?` (Core/Artist/ArtistSectionOrder.swift:68)

### ArtistShelf (enum)

Declared: `Core/Artist/ArtistSectionOrder.swift:3`

Used by 2 files: `Views/Artist/ArtistShelves.swift` 1, `Views/Artist/OnlineArtistView.swift` 2

Uses: ArtistSectionOrder, ArtistShelfPage

Cases: topSongs, essentials, albums, groups, videos, playlists, singles, appearsOn, moreToHear, about, similar

- `var title: String` (Core/Artist/ArtistSectionOrder.swift:6)

### ArtistShelfPage (enum)

Declared: `Core/Artist/ArtistSectionOrder.swift:23`

Used by: no other file.

Uses: ArtistSectionOrder, ArtistShelf

Cases: albums, groups, singles, compilations, featured

### ArtistSongSource (enum)

Declared: `Core/Artist/ArtistSongSource.swift:3`

Used by 1 files: `Views/Library/LibraryPins.swift` 1

Uses: ArtistMenuPlace

Cases: tracker, library, apple

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### item (20 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:678`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:97`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:257`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:64`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`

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

### merged (2 types)

- ArtistReleaseList: `Core/Artist/ArtistReleaseList.swift:10`
- CleanPlanner: `Core/Clean/CleanPlan.swift:86`

### moving (4 types)

- AlbumOrder: `Core/Library/AlbumOrder.swift:189`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:48`
- LibraryPinList: `Core/Library/LibraryPinList.swift:72`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:19`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:66`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### songs (23 types)

- Album: `Backend/Models/Models.swift:81`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:54`
- AlbumSection: `Backend/Models/Models.swift:134`
- ArchivePick: `Core/Library/ArchivePick.swift:4`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:78`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:103`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:10`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:129`, `Views/Artist/LocalArtistSections.swift:165`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:244`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:379`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:153`
- StatsDay: `Views/Stats/StatsGraph.swift:16`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:60`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- FileTags: `Core/Library/FileTags.swift:11`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:77`
- OnlineVideo: `Backend/Search/SearchProvider.swift:126`
