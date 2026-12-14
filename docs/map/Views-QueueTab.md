# Views-QueueTab

Folder `Backroom/Views/QueueTab`: 3 files, 9 types, 15 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (17), Core-Shared (8), Views-Settings (4), Backend-Support (3), Core-Downloads (3), Backend-Duplicates (2), Backend-Library (2), Backend-State (2), Backend-Work (2), Core-Duplicates (2), Views-Album (2), Backend-Albums (1), Backend-Artwork (1), Backend-Clean (1), Backend-Downloads (1), Core-Library (1), Core-Models (1), Views-NowPlaying (1).

Its types are used from: App (1).

## Files

- `Views/QueueTab/DuplicatesView.swift`: DuplicateCard, DuplicateCopyRow, DuplicateOfferSheet, DuplicateOverview, DuplicateReviewView, DuplicateText, DuplicatesView, View (extension)
- `Views/QueueTab/QueueFileRows.swift`: QueueFileRows
- `Views/QueueTab/QueueTabView.swift`: QueueTabView

## Types

### DuplicateCard (struct)

Declared: `Views/QueueTab/DuplicatesView.swift:252`

Used by: no other file.

Uses: ArtworkView, Design, Design.List, Design.Space, DuplicateCopyRow, DuplicateFinder, DuplicateFinder.Review, DuplicateLibrary, DuplicateOfferSheet, DuplicateOverview, DuplicateReviewView, DuplicateText, DuplicatesView, Haptics, ListFadeMask, PictureCardLook, PictureColumnCard, SheetBottomStack, SongLength, TrailingSwipeMarker.View

- `let id: String` (Views/QueueTab/DuplicatesView.swift:254)
- `var body: some View` (Views/QueueTab/DuplicatesView.swift:256)

### DuplicateCopyRow (struct)

Declared: `Views/QueueTab/DuplicatesView.swift:25`

Used by: no other file.

Uses: ArtworkView, Design, Design.List, Design.Space, DuplicateCard, DuplicateFinder, DuplicateFinder.Review, DuplicateLibrary, DuplicateOfferSheet, DuplicateOverview, DuplicateReviewView, DuplicateText, DuplicatesView, Haptics, ListFadeMask, PictureCardLook, PictureColumnCard, SheetBottomStack, SongLength, TrailingSwipeMarker.View

- `let id: String` (Views/QueueTab/DuplicatesView.swift:27)
- `var body: some View` (Views/QueueTab/DuplicatesView.swift:29)

### DuplicateOfferSheet (struct)

Declared: `Views/QueueTab/DuplicatesView.swift:144`

Used by: no other file.

Uses: ArtworkView, Design, Design.List, Design.Space, DuplicateCard, DuplicateCopyRow, DuplicateFinder, DuplicateFinder.Review, DuplicateLibrary, DuplicateOverview, DuplicateReviewView, DuplicateText, DuplicatesView, Haptics, ListFadeMask, PictureCardLook, PictureColumnCard, SheetBottomStack, SongLength, TrailingSwipeMarker.View

- `var body: some View` (Views/QueueTab/DuplicatesView.swift:145)

### DuplicateOverview (struct)

Declared: `Views/QueueTab/DuplicatesView.swift:55`

Used by: no other file.

Uses: ArtworkView, Design, Design.List, Design.Space, DuplicateCard, DuplicateCopyRow, DuplicateFinder, DuplicateFinder.Review, DuplicateLibrary, DuplicateOfferSheet, DuplicateReviewView, DuplicateText, DuplicatesView, Haptics, ListFadeMask, PictureCardLook, PictureColumnCard, SheetBottomStack, SongLength, TrailingSwipeMarker.View

- `let inSheet: Bool` (Views/QueueTab/DuplicatesView.swift:56)
- `var body: some View` (Views/QueueTab/DuplicatesView.swift:62)

### DuplicateReviewView (struct)

Declared: `Views/QueueTab/DuplicatesView.swift:175`

Used by: no other file.

Uses: ArtworkView, Design, Design.List, Design.Space, DuplicateCard, DuplicateCopyRow, DuplicateFinder, DuplicateFinder.Review, DuplicateLibrary, DuplicateOfferSheet, DuplicateOverview, DuplicateText, DuplicatesView, Haptics, ListFadeMask, PictureCardLook, PictureColumnCard, SheetBottomStack, SongLength, TrailingSwipeMarker.View

- `var body: some View` (Views/QueueTab/DuplicatesView.swift:180)

### DuplicateText (enum)

Declared: `Views/QueueTab/DuplicatesView.swift:3`

Used by: no other file.

Uses: ArtworkView, Design, Design.List, Design.Space, DuplicateCard, DuplicateCopyRow, DuplicateFinder, DuplicateFinder.Review, DuplicateLibrary, DuplicateOfferSheet, DuplicateOverview, DuplicateReviewView, DuplicatesView, Haptics, ListFadeMask, PictureCardLook, PictureColumnCard, SheetBottomStack, SongLength, TrailingSwipeMarker.View

- `static func size(_ bytes: Int64) -> String` (Views/QueueTab/DuplicatesView.swift:4)
- `static func detail(_ id: String, in library: DuplicateLibrary) -> String` (Views/QueueTab/DuplicatesView.swift:9)
- `static func going(_ count: Int) -> String` (Views/QueueTab/DuplicatesView.swift:16)
- `static func songs(_ count: Int) -> String` (Views/QueueTab/DuplicatesView.swift:20)

### DuplicatesView (struct)

Declared: `Views/QueueTab/DuplicatesView.swift:47`

Used by 1 files: `Views/QueueTab/QueueFileRows.swift` 1

Uses: ArtworkView, Design, Design.List, Design.Space, DuplicateCard, DuplicateCopyRow, DuplicateFinder, DuplicateFinder.Review, DuplicateLibrary, DuplicateOfferSheet, DuplicateOverview, DuplicateReviewView, DuplicateText, Haptics, ListFadeMask, PictureCardLook, PictureColumnCard, SheetBottomStack, SongLength, TrailingSwipeMarker.View

- `var body: some View` (Views/QueueTab/DuplicatesView.swift:48)

### QueueFileRows (struct)

Declared: `Views/QueueTab/QueueFileRows.swift:7`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 1

Uses: AlbumMergeSuggestions, AlbumMergerView, ArchiveView, ArchivedSong, ArtworkManagerView, Covers, DatabaseStore, Design, Design.Space, DestructiveButton, DirectoryListingView, DuplicateLibrary, DuplicatesView, LibraryState, LocalAlbum, MediaItem, RowChevron, StatsLook, StatsRow, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/QueueTab/QueueFileRows.swift:16)

### QueueTabView (struct)

Declared: `Views/QueueTab/QueueTabView.swift:3`

Used by 1 files: `App/ContentView.swift` 1

Uses: ActivityFeed, AlbumDownloads, AppStorageSizes, CleanLibrary, Design, Design.Space, DestructiveButton, DownloadBatchSnapshot, DownloadJobRows, DownloadJobSnapshot, DownloadRing, LibraryState, QueueFileRows, StatNumber, StatsLook, StatsRow, StatsSectionTitle, StatsShareBar, StorageBreakdown, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/QueueTab/QueueTabView.swift:11)

## Extensions here of types from elsewhere

### View (a system type)

Extended in: `Views/QueueTab/DuplicatesView.swift:154`

- `func duplicateOffer() -> some View` (Views/QueueTab/DuplicatesView.swift:155)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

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

### size (23 types)

- ArtistMotionHeader: `Views/Artist/OnlineArtistView.swift:1151`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:143`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:38`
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
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:262`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### songs (25 types)

- Album: `Backend/Models/Models.swift:81`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:22`
- AlbumSection: `Backend/Models/Models.swift:134`
- ArchivePick: `Core/Library/ArchivePick.swift:4`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Backend/State/LibraryArtistIndex.swift:40`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:45`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:69`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:16`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:46`, `Backend/State/LibraryArtistIndex.swift:82`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:267`, `Backend/State/LibraryState.swift:948`, `Backend/State/LibraryStateLists.swift:50`, `Backend/State/LibraryStateLists.swift:54`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:399`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:866`
- SocialListener: `Views/Social/SocialSample.swift:157`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:111`
- StatsDay: `Core/Stats/PlayStats.swift:106`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:30`
