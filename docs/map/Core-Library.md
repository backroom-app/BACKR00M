# Core-Library

Folder `Backroom/Core/Library`: 27 files, 59 types, 241 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (10), Core-Shared (5), Core-History (1).

Its types are used from: Backend-Library (33), Backend-State (28), Views-Library (24), Views-Album (6), Backend-History (4), Views-Social (4), Views-Shared (3), Backend-Albums (2), Backend-Artwork (2), Backend-Playback (2), Backend-Search (2), Core-History (2), Core-Stats (2), Debug (2), Views-History (2), Views-NowPlaying (2), Views-Search (2), Views-Stats (2), App (1), Backend-Downloads (1), Backend-SavedData (1), Core-Shared (1), Core-SongState (1), Core-Support (1), Views-Onboarding (1), Views-QueueTab (1), Views-Settings (1).

## Files

- `Core/Library/AlbumEditionKey.swift`: AlbumEditionKey
- `Core/Library/AlbumLookup.swift`: AlbumLookup
- `Core/Library/AlbumOrder.swift`: AlbumOrder, AlbumOrder (extension), AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, CoverShade, CoverShade.Group
- `Core/Library/ArchivePick.swift`: ArchivePick
- `Core/Library/ArchiveTitle.swift`: ArchiveTitle, TrackNumberPrefix
- `Core/Library/ArtistCredits.swift`: ArtistCredits
- `Core/Library/FavoriteMove.swift`: FavoriteMove, FavoriteMove.Favorites
- `Core/Library/FavoritesFile.swift`: FavoritesFile
- `Core/Library/FileTags.swift`: FileTags
- `Core/Library/FirstScan.swift`: FirstScan
- `Core/Library/HomePage.swift`: HomeChrome, HomePage, HomePage.TabTapAgain, HomePage.TopButton, HomeScroll
- `Core/Library/LibraryArchive.swift`: ArchivedSong, EmptiedFolder, LibraryArchive, LibraryImport
- `Core/Library/LibraryHit.swift`: LibraryHit
- `Core/Library/LibraryImportWords.swift`: LibraryImport (extension)
- `Core/Library/LibraryLists.swift`: LibraryArtistRow, LibraryLists, LibrarySongSort
- `Core/Library/LibraryPinList.swift`: LibraryHomeShelves, LibraryHomeShelves.Entry, LibraryHomeShelves.PlaylistsHeader, LibraryHomeShelves.Shelf, LibraryPin, LibraryPinKind, LibraryPinList
- `Core/Library/MusicFolderChange.swift`: MusicFolderChange, MusicFolderWatchSwitch
- `Core/Library/PageDotsPlacement.swift`: PageDotsPlacement
- `Core/Library/PlayHistoryList.swift`: PlayCount, PlayHistoryEntry, PlayHistoryList, PlayHistoryList.Change
- `Core/Library/PlaylistBook.swift`: PlaylistBook, PlaylistEdit
- `Core/Library/ScanDiff.swift`: ScanDiff, ScanDiff.Plan, ScanDiff.Row
- `Core/Library/ScanProgressList.swift`: ScanProgressList
- `Core/Library/SongKey.swift`: SongKey, SongKey.Place
- `Core/Library/TagFold.swift`: String (extension)
- `Core/Library/UserPlaylist.swift`: UserPlaylist
- `Core/Library/VersionedMemo.swift`: VersionedMemo
- `Core/Library/ZIPDirectory.swift`: ZIPDirectory, ZIPDirectory.Entry, ZIPDirectory.Unreadable

## Types

### AlbumEditionKey (enum)

Declared: `Core/Library/AlbumEditionKey.swift:3`

Used by 6 files: `Backend/Albums/AlbumVersions.swift` 1, `Backend/Library/LibraryAlbumIndex.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1, `Backend/Search/ArtistAlbumIndex.swift` 2, `Backend/Search/SearchProvider.swift` 1

- `static func key(_ title: String) -> String` (Core/Library/AlbumEditionKey.swift:19)

### AlbumLookup (enum)

Declared: `Core/Library/AlbumLookup.swift:3`

Used by 1 files: `Backend/State/LibraryState.swift` 2

- `static func resolve(_ id: String, isPresent: (String) -> Bool, renamed: [String: String]) -> String` (Core/Library/AlbumLookup.swift:4)
- `static func renames(_ previous: [String: String], gone: [String: [String]], owner: [String: String], present: some Sequence<String>) -> [String: String]` (Core/Library/AlbumLookup.swift:13)
- `static func page<Album>(_ id: String, renamed: [String: String], last: Album, find: (String) -> Album?) -> (id: String, album: Album)` (Core/Library/AlbumLookup.swift:25)

### AlbumOrder (enum)

Declared: `Core/Library/AlbumOrder.swift:122`; extended: `Core/Library/AlbumOrder.swift:206`, `Core/Library/AlbumOrder.swift:217`

Used by 6 files: `Backend/Library/LibraryAlbumIndex.swift` 1, `Backend/Library/MediaLibrary.swift` 2, `Backend/State/LibraryState.swift` 1, `Backend/State/LibraryStateLists.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 6, `Views/Library/LibraryListsView.swift` 3

Uses: AlbumSort, AlbumSortChoice, AlbumSortKeys, CoverShade

- `static func titleBefore(_ l: String, _ r: String) -> Bool` (Core/Library/AlbumOrder.swift:123)
- `static func arrange<T>(_ recent: [T], sort: AlbumSort, flipped: Bool = false, saved: [String], resolve: (String) -> String = { $0 }, keys: (T) -> AlbumSortKeys) -> [T]` (Core/Library/AlbumOrder.swift:127)
- `static func dropZone(x: Double, y: Double) -> DropZone` (Core/Library/AlbumOrder.swift:185)
- `static func moving(_ ids: [String], _ id: String, to target: String) -> [String]` (Core/Library/AlbumOrder.swift:189)
- `static func encode(_ ids: [String]) -> String` (Core/Library/AlbumOrder.swift:197)
- `static func decode(_ raw: String) -> [String]` (Core/Library/AlbumOrder.swift:201)
- `static let edgeBand` (Core/Library/AlbumOrder.swift:207)
- `static let edgeMaxSpeed` (Core/Library/AlbumOrder.swift:208)
- `static func edgeScrollSpeed(y: Double, top: Double, bottom: Double) -> Double` (Core/Library/AlbumOrder.swift:210)
- `static func reconciled(_ order: [String], _ items: [String]) -> [String]` (Core/Library/AlbumOrder.swift:245)

### AlbumOrder.DropZone (enum)

Declared: `Core/Library/AlbumOrder.swift:183`

Used by 1 files: `Views/Library/LibraryAlbumOrdering.swift` 1

Uses: AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, CoverShade

Cases: move, merge

### AlbumOrder.Slots (struct)

Declared: `Core/Library/AlbumOrder.swift:218`

Used by 1 files: `Views/Library/LibraryAlbumOrdering.swift` 2

Uses: AlbumOrder.DropZone, AlbumSort, AlbumSortChoice, AlbumSortKeys, CoverShade

- `private(set) var ids: [String]` (Core/Library/AlbumOrder.swift:219)
- `var frames: [String: CGRect]` (Core/Library/AlbumOrder.swift:220)
- `init(ids: [String], frames: [String: CGRect] = [:])` (Core/Library/AlbumOrder.swift:222)
- `func hit(_ point: CGPoint, excluding id: String) -> String?` (Core/Library/AlbumOrder.swift:227)
- `mutating func move(_ id: String, over target: String) -> Bool` (Core/Library/AlbumOrder.swift:232)

### AlbumSort (enum)

Declared: `Core/Library/AlbumOrder.swift:6`

Used by 2 files: `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryListsView.swift` 2

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSortChoice, AlbumSortKeys, CoverShade

Cases: recentlyAdded, title, artist, year, mostListened, color, custom

- `var id: String` (Core/Library/AlbumOrder.swift:9)
- `var label: String` (Core/Library/AlbumOrder.swift:11)
- `var startsUp: Bool` (Core/Library/AlbumOrder.swift:23)

### AlbumSortChoice (struct)

Declared: `Core/Library/AlbumOrder.swift:31`

Used by 3 files: `Backend/State/LibraryStateLists.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/Library/LibraryListsView.swift` 2

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortKeys, CoverShade

- `var sort: AlbumSort` (Core/Library/AlbumOrder.swift:32)
- `var flipped` (Core/Library/AlbumOrder.swift:33)
- `init(sort: AlbumSort, flipped: Bool = false)` (Core/Library/AlbumOrder.swift:37)
- `init(raw: String)` (Core/Library/AlbumOrder.swift:42)
- `var raw: String` (Core/Library/AlbumOrder.swift:52)
- `func tapped(_ picked: AlbumSort) -> AlbumSortChoice` (Core/Library/AlbumOrder.swift:54)
- `var arrowSymbol: String` (Core/Library/AlbumOrder.swift:58)

### AlbumSortKeys (struct)

Declared: `Core/Library/AlbumOrder.swift:112`

Used by 1 files: `Backend/State/LibraryStateLists.swift` 1

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, CoverShade

- `let id: String` (Core/Library/AlbumOrder.swift:113)
- `let title: String` (Core/Library/AlbumOrder.swift:114)
- `let artist: String` (Core/Library/AlbumOrder.swift:115)
- `let year: Int?` (Core/Library/AlbumOrder.swift:116)
- `var collaborators: [String]` (Core/Library/AlbumOrder.swift:117)
- `var plays` (Core/Library/AlbumOrder.swift:118)
- `var shade: CoverShade?` (Core/Library/AlbumOrder.swift:119)

### ArchivePick (enum)

Declared: `Core/Library/ArchivePick.swift:3`

Used by 1 files: `Backend/Library/LibraryDisk.swift` 1

Uses: MediaItem, SongKey

- `static func songs(_ songs: [MediaItem], archive: URL, exists: (URL) -> Bool) -> [MediaItem]` (Core/Library/ArchivePick.swift:4)

### ArchiveTitle (enum)

Declared: `Core/Library/ArchiveTitle.swift:11`

Used by 1 files: `Backend/State/LibraryState.swift` 1

Uses: TrackNumberPrefix

- `static func songTitle(fromFileStem stem: String) -> String` (Core/Library/ArchiveTitle.swift:12)
- `static func isSameSong(libraryTitle: String, libraryArtist: String, fileStem: String, savedTitle: String, savedArtist: String) -> Bool` (Core/Library/ArchiveTitle.swift:16)

### ArchivedSong (struct)

Declared: `Core/Library/LibraryArchive.swift:26`

Used by 5 files: `Backend/Library/LibraryDisk.swift` 1, `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 2, `Views/QueueTab/QueueFileRows.swift` 1, `Views/Settings/ArchiveView.swift` 2

Uses: EmptiedFolder, LibraryArchive, LibraryImport, MediaItem

- `var id: String` (Core/Library/LibraryArchive.swift:27)
- `let url: URL` (Core/Library/LibraryArchive.swift:28)
- `let filename: String` (Core/Library/LibraryArchive.swift:29)
- `let byteSize: Int64` (Core/Library/LibraryArchive.swift:30)
- `let modifiedDate: Date` (Core/Library/LibraryArchive.swift:31)

### ArtistCredits (enum)

Declared: `Core/Library/ArtistCredits.swift:3`; extended: `Backend/Library/MediaLibrary.swift:31`

Used by 9 files: `Backend/Albums/AlbumMergeSuggestions.swift` 1, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Library/LibraryAlbumIndex.swift` 1, `Backend/State/LibraryArtistIndex.swift` 1, `Backend/State/LibraryStateFiles.swift` 1, `Backend/State/LibraryStateLists.swift` 1, `Views/Album/AlbumDetailView+Artists.swift` 2, `Views/Album/OnlineAlbumView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 3

Uses: Activity, AlbumDownloads, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumVersions, CatalogMerge, Covers, DatabaseStore, DatabaseStore.TagOverride, DownloadNames, DownloadedVideos, FirstScan, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryLists, LibraryScanner, LibraryState, LocalAlbum, Locked, MediaItem, MediaLibrary, MediaLibrary.DuplicateCandidates, Notice, SameRecording, SameRecordings, ScanProgressList, ScanQueue, TagOverrideMatch, TouchLog, TrackOrder, VersionDuplicates, Work

- `static func learn(from tracks: [MediaItem])` (Backend/Library/MediaLibrary.swift:45)
- `static func relearn(from tracks: [MediaItem])` (Backend/Library/MediaLibrary.swift:50)
- `static func primary(_ credit: String) -> String` (Backend/Library/MediaLibrary.swift:54)
- `static func names(_ credit: String) -> [String]` (Backend/Library/MediaLibrary.swift:58)
- `static let mostParts` (Core/Library/ArtistCredits.swift:4)
- `static func primary(_ credit: String, known names: Set<String>) -> String` (Core/Library/ArtistCredits.swift:6)
- `static func names(_ credit: String, known: Set<String>) -> [String]` (Core/Library/ArtistCredits.swift:17)

### CoverShade (struct)

Declared: `Core/Library/AlbumOrder.swift:61`

Used by 2 files: `Backend/Artwork/Covers.swift` 1, `Backend/Library/CoverColors.swift` 5

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys

- `let group: Group` (Core/Library/AlbumOrder.swift:68)
- `let tone: Double` (Core/Library/AlbumOrder.swift:69)
- `var rank: Double` (Core/Library/AlbumOrder.swift:71)
- `static func of(pixels: [(Double, Double, Double)]) -> CoverShade?` (Core/Library/AlbumOrder.swift:73)

### CoverShade.Group (enum)

Declared: `Core/Library/AlbumOrder.swift:62`

Used by: not traced (another type has the same name).

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys

Cases: black, gray, white, red, orange, yellow, green, blue, purple

- `var name: String` (Core/Library/AlbumOrder.swift:65)

### EmptiedFolder (struct)

Declared: `Core/Library/LibraryArchive.swift:8`

Used by 5 files: `Backend/Downloads/OwnCopies.swift` 1, `Backend/Library/LibraryScanner.swift` 4, `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 1, `Views/Album/AlbumActionMenu.swift` 3

Uses: ArchivedSong, LibraryArchive, LibraryImport, MediaItem

- `let url: URL` (Core/Library/LibraryArchive.swift:9)
- `let contents: [String]` (Core/Library/LibraryArchive.swift:10)
- `var name: String` (Core/Library/LibraryArchive.swift:12)
- `var contentsSummary: String` (Core/Library/LibraryArchive.swift:14)
- `var message: String` (Core/Library/LibraryArchive.swift:20)

### FavoriteMove (enum)

Declared: `Core/Library/FavoriteMove.swift:3`

Used by 3 files: `Backend/Library/FavoritesStore.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/State/LibraryState.swift` 2

Uses: MediaItem, SongKey

- `static func downloaded(_ favorites: Favorites, streamIDs: [String], as localID: String) -> Favorites` (Core/Library/FavoriteMove.swift:9)
- `static func copy(of item: MediaItem, at file: URL) -> MediaItem` (Core/Library/FavoriteMove.swift:29)

### FavoriteMove.Favorites (struct)

Declared: `Core/Library/FavoriteMove.swift:4`

Used by 2 files: `Backend/Library/FavoritesStore.swift` 1, `Backend/State/LibraryState.swift` 1

Uses: MediaItem, SongKey

- `var keys: Set<String>` (Core/Library/FavoriteMove.swift:5)
- `var order: [String]` (Core/Library/FavoriteMove.swift:6)

### FavoritesFile (enum)

Declared: `Core/Library/FavoritesFile.swift:3`; extended: `Backend/Library/FavoritesStore.swift:4`

Used by 2 files: `Backend/SavedData/AppDataRegistry.swift` 1, `Debug/LibraryWriteProbes.swift` 1

Uses: AlbumDownloads, DatabaseStore, FavoriteMove, FavoriteMove.Favorites, FavoritesStore, FileDefaults, LibraryMirrors, LibraryShelf, LibraryState, LibraryWrite, MediaItem, OfflineDownloadManager, SavedFileFormat, SavedFileUnreadable, SavedMoveLog, SavedRead, SongKey

- `static let name` (Core/Library/FavoritesFile.swift:4)
- `static func entry(forKey key: String) -> String` (Core/Library/FavoritesFile.swift:9)
- `static func key(forEntry entry: String) -> String` (Core/Library/FavoritesFile.swift:18)
- `static func encode(keys: Set<String>) throws -> Data` (Core/Library/FavoritesFile.swift:26)
- `static func decode(_ data: Data) -> Set<String>?` (Core/Library/FavoritesFile.swift:31)

### FileTags (struct)

Declared: `Core/Library/FileTags.swift:3`

Used by 1 files: `Backend/Library/DatabaseStore.swift` 2

Uses: MediaItem

- `var title: String` (Core/Library/FileTags.swift:4)
- `var artistName: String` (Core/Library/FileTags.swift:5)
- `var albumTitle: String?` (Core/Library/FileTags.swift:6)
- `var albumArtistName: String?` (Core/Library/FileTags.swift:7)
- `var discNumber: Int?` (Core/Library/FileTags.swift:8)
- `var trackNumber: Int?` (Core/Library/FileTags.swift:9)
- `var genre: String?` (Core/Library/FileTags.swift:10)
- `var year: Int?` (Core/Library/FileTags.swift:11)
- `init(_ item: MediaItem)` (Core/Library/FileTags.swift:13)
- `func applied(to item: MediaItem) -> MediaItem` (Core/Library/FileTags.swift:24)
- `func restored(onto shown: MediaItem) -> MediaItem` (Core/Library/FileTags.swift:37)

### FirstScan (struct)

Declared: `Core/Library/FirstScan.swift:3`

Used by 1 files: `Backend/Library/MediaLibrary.swift` 1

- `mutating func loaded(scannedOnce: Bool) -> Bool` (Core/Library/FirstScan.swift:6)

### HomeChrome (struct)

Declared: `Core/Library/HomePage.swift:87`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: FavoriteSymbol, HomePage, HomePage.TabTapAgain, HomePage.TopButton, HomeScroll

- `private(set) var shown: HomeScroll` (Core/Library/HomePage.swift:88)
- `var hidden: Bool` (Core/Library/HomePage.swift:91)
- `mutating func scrolled(_ place: HomeScroll, away isAway: Bool)` (Core/Library/HomePage.swift:93)
- `mutating func show(_ place: HomeScroll)` (Core/Library/HomePage.swift:97)

### HomePage (enum)

Declared: `Core/Library/HomePage.swift:1`

Used by 7 files: `App/ContentView.swift` 1, `Core/Support/NamedScreen.swift` 1, `Views/Library/LibraryView.swift` 23, `Views/Onboarding/Tour.swift` 1, `Views/Shared/ToolbarChrome.swift` 2, `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialView.swift` 1

Uses: FavoriteSymbol, HomeChrome, HomeScroll

Cases: library, social

- `static let shown: [HomePage]` (Core/Library/HomePage.swift:5)
- `static let shown: [HomePage]` (Core/Library/HomePage.swift:7)
- `var title: String` (Core/Library/HomePage.swift:10)
- `static let topBarSlots` (Core/Library/HomePage.swift:40)
- `static func topBarButtons(on page: HomePage, editingPins: Bool, scrolledAway: Bool, covered: Bool) -> [TopButton]` (Core/Library/HomePage.swift:48)
- `static func tapAgain(on page: HomePage, atRoot: Bool, searchOpen: Bool) -> TabTapAgain` (Core/Library/HomePage.swift:62)
- `static func badgeText(_ count: Int) -> String?` (Core/Library/HomePage.swift:70)

### HomePage.TabTapAgain (enum)

Declared: `Core/Library/HomePage.swift:58`

Used by: no other file.

Uses: FavoriteSymbol, HomeChrome, HomePage.TopButton, HomeScroll

Cases: openSearch, toggleInbox, nothing

### HomePage.TopButton (enum)

Declared: `Core/Library/HomePage.swift:17`

Used by 3 files: `Views/Library/LibraryView.swift` 5, `Views/Shared/ToolbarChrome.swift` 2, `Views/Social/SocialProfile.swift` 1

Uses: FavoriteSymbol, HomeChrome, HomePage.TabTapAgain, HomeScroll

Cases: finishEditing, favorites, settings, findFriends, profile

- `var label: String` (Core/Library/HomePage.swift:20)
- `func symbol(favorites: Int) -> String?` (Core/Library/HomePage.swift:30)

### HomeScroll (enum)

Declared: `Core/Library/HomePage.swift:76`

Used by 1 files: `Views/Library/LibraryView.swift` 4

Uses: FavoriteSymbol, HomeChrome, HomePage, HomePage.TabTapAgain, HomePage.TopButton

Cases: library, social, inbox

- `static func shown(_ page: HomePage, inboxOpen: Bool) -> HomeScroll` (Core/Library/HomePage.swift:79)

### LibraryArchive (struct)

Declared: `Core/Library/LibraryArchive.swift:3`

Used by 3 files: `Backend/Library/LibraryScanner.swift` 2, `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 1

Uses: ArchivedSong, EmptiedFolder, LibraryImport, MediaItem

- `let moved: [MediaItem]` (Core/Library/LibraryArchive.swift:4)
- `let emptiedFolders: [EmptiedFolder]` (Core/Library/LibraryArchive.swift:5)

### LibraryArtistRow (struct)

Declared: `Core/Library/LibraryLists.swift:20`

Used by 1 files: `Backend/State/LibraryStateLists.swift` 2

Uses: LibraryLists, LibrarySongSort, MediaItem

- `let name: String` (Core/Library/LibraryLists.swift:21)
- `let count: Int` (Core/Library/LibraryLists.swift:22)
- `var id: String` (Core/Library/LibraryLists.swift:23)

### LibraryHit (enum)

Declared: `Core/Library/LibraryHit.swift:3`

Used by 4 files: `Backend/Library/LocalSearchIndex.swift` 1, `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 1, `Views/Search/SearchView.swift` 1

Uses: MediaItem

Cases: album, song

- `var id: String` (Core/Library/LibraryHit.swift:7)

### LibraryHomeShelves (struct)

Declared: `Core/Library/LibraryPinList.swift:100`

Used by 1 files: `Views/Library/LibraryHome.swift` 11

Uses: LibraryPin, LibraryPinKind, LibraryPinList

- `static let favorites` (Core/Library/LibraryPinList.swift:105)
- `static let fullHome` (Core/Library/LibraryPinList.swift:111)
- `static let artistColumns` (Core/Library/LibraryPinList.swift:112)
- `static let artistItems` (Core/Library/LibraryPinList.swift:113)
- `static func home(recentlyAdded: Int) -> [Shelf]` (Core/Library/LibraryPinList.swift:115)
- `init(pins: [LibraryPin], pinnedSongs: [[String]])` (Core/Library/LibraryPinList.swift:129)
- `func playlists(_ ids: [String], limit: Int) -> (header: PlaylistsHeader, ids: [String])` (Core/Library/LibraryPinList.swift:134)
- `mutating func pick<Value>(_ entries: some Sequence<Entry<Value>>, pinnedAs kind: LibraryPinKind?, limit: Int) -> [Value]` (Core/Library/LibraryPinList.swift:140)

### LibraryHomeShelves.Entry (struct)

Declared: `Core/Library/LibraryPinList.swift:120`

Used by: not traced (another type has the same name).

Uses: LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinKind, LibraryPinList

- `let key: String` (Core/Library/LibraryPinList.swift:121)
- `let songs: [String]` (Core/Library/LibraryPinList.swift:122)
- `let value: Value` (Core/Library/LibraryPinList.swift:123)

### LibraryHomeShelves.PlaylistsHeader (enum)

Declared: `Core/Library/LibraryPinList.swift:101`

Used by 1 files: `Views/Library/LibraryHome.swift` 2

Uses: LibraryPin, LibraryPinKind, LibraryPinList

Cases: seeAll, add

### LibraryHomeShelves.Shelf (enum)

Declared: `Core/Library/LibraryPinList.swift:107`

Used by: not traced (another type has the same name).

Uses: LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinKind, LibraryPinList

Cases: pinned, playlists, recentlyAdded, artists, songs

### LibraryImport (struct)

Declared: `Core/Library/LibraryArchive.swift:34`; extended: `Core/Library/LibraryImportWords.swift:3`

Used by 1 files: `Backend/State/LibraryState.swift` 2

Uses: ArchivedSong, EmptiedFolder, LibraryArchive, MediaItem, Notice

- `let total: Int` (Core/Library/LibraryArchive.swift:35)
- `var imported` (Core/Library/LibraryArchive.swift:36)
- `var failed` (Core/Library/LibraryArchive.swift:37)
- `var failureNotice: Notice?` (Core/Library/LibraryImportWords.swift:4)
- `var importedText: String` (Core/Library/LibraryImportWords.swift:8)

### LibraryLists (enum)

Declared: `Core/Library/LibraryLists.swift:26`

Used by 3 files: `Backend/Library/MediaLibrary.swift` 1, `Backend/State/LibraryState.swift` 2, `Backend/State/LibraryStateLists.swift` 2

Uses: LibraryArtistRow, LibrarySongSort, MediaItem

- `static func songIDs(albumIDs: [String], tracks: (String) -> [String]?) -> [String]` (Core/Library/LibraryLists.swift:27)
- `static func newestFirst<Album>(_ albums: [Album], tracks: (Album) -> [MediaItem]) -> [Int]` (Core/Library/LibraryLists.swift:31)
- `static func artistRows(_ named: [String: [Int]]) -> [LibraryArtistRow]` (Core/Library/LibraryLists.swift:36)
- `static func ordered(_ all: [MediaItem], sort: LibrarySongSort, albums: () -> [[String]]) -> [MediaItem]` (Core/Library/LibraryLists.swift:45)
- `static func albumPlace(_ albums: [[String]]) -> [String: Int]` (Core/Library/LibraryLists.swift:70)
- `static func albumOrder(_ a: MediaItem, _ b: MediaItem, _ place: [String: Int]) -> Bool` (Core/Library/LibraryLists.swift:78)

### LibraryPin (struct)

Declared: `Core/Library/LibraryPinList.swift:15`

Used by 8 files: `Views/Album/AlbumActionMenu.swift` 3, `Views/Album/AlbumDetailView.swift` 2, `Views/Album/LocalAlbumView.swift` 1, `Views/Library/LibraryHome.swift` 5, `Views/Library/LibraryPins.swift` 15, `Views/Library/PinHistoryView.swift` 7, `Views/Library/PlaylistsView.swift` 2, `Views/Library/SongListPage.swift` 1

Uses: LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPinKind, LibraryPinList

- `let kind: LibraryPinKind` (Core/Library/LibraryPinList.swift:16)
- `let key: String` (Core/Library/LibraryPinList.swift:17)
- `var id: String` (Core/Library/LibraryPinList.swift:19)
- `init(kind: LibraryPinKind, key: String)` (Core/Library/LibraryPinList.swift:21)
- `init?(id: String)` (Core/Library/LibraryPinList.swift:26)

### LibraryPinKind (enum)

Declared: `Core/Library/LibraryPinList.swift:3`

Used by: no other file.

Uses: LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList

Cases: album, playlist, artist

- `var noun: String` (Core/Library/LibraryPinList.swift:6)

### LibraryPinList (enum)

Declared: `Core/Library/LibraryPinList.swift:35`

Used by 3 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryPins.swift` 15, `Views/Library/PinHistoryView.swift` 3

Uses: LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinKind

- `static let limit` (Core/Library/LibraryPinList.swift:36)
- `static func decode(_ ids: [String]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:38)
- `static func encode(_ pins: [LibraryPin]) -> [String]` (Core/Library/LibraryPinList.swift:43)
- `static func canPin(_ pins: [LibraryPin]) -> Bool` (Core/Library/LibraryPinList.swift:45)
- `static func makingRoom(in pins: [LibraryPin], shown: [LibraryPin]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:47)
- `static func pinning(_ pin: LibraryPin, in pins: [LibraryPin], at index: Int? = nil) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:51)
- `static func dropping(_ payloads: [String], in pins: [LibraryPin]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:58)
- `static func unpinning(_ pin: LibraryPin, in pins: [LibraryPin]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:63)
- `static func reordering(_ ids: [String], in pins: [LibraryPin]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:67)
- `static func moving(_ pin: LibraryPin, to index: Int, in pins: [LibraryPin]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:72)
- `static let historyLimit` (Core/Library/LibraryPinList.swift:80)
- `static func decodeHistory(_ ids: [String]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:82)
- `static func remembering(_ pin: LibraryPin, in history: [LibraryPin]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:87)
- `static func earlier(_ history: [LibraryPin], pins: [LibraryPin]) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:91)
- `static func keeping(_ pins: [LibraryPin], exists: (LibraryPin) -> Bool) -> [LibraryPin]` (Core/Library/LibraryPinList.swift:95)

### LibrarySongSort (enum)

Declared: `Core/Library/LibraryLists.swift:3`

Used by 2 files: `Backend/State/LibraryState.swift` 1, `Views/Library/LibraryListsView.swift` 4

Uses: LibraryArtistRow, LibraryLists, MediaItem

Cases: recent, title, artist, album

- `var id: String` (Core/Library/LibraryLists.swift:5)
- `var label: String` (Core/Library/LibraryLists.swift:6)
- `init(raw: String)` (Core/Library/LibraryLists.swift:15)

### MusicFolderChange (enum)

Declared: `Core/Library/MusicFolderChange.swift:3`

Used by 1 files: `Backend/Library/MusicFolderWatch.swift` 1

Uses: MusicFolderWatchSwitch

- `static func matters(_ url: URL, in root: URL, audio: Set<String>, appFolders: [String]) -> Bool` (Core/Library/MusicFolderChange.swift:4)

### MusicFolderWatchSwitch (struct)

Declared: `Core/Library/MusicFolderChange.swift:17`

Used by 1 files: `Backend/Library/MusicFolderWatch.swift` 1

Uses: MusicFolderChange

- `private(set) var isOn` (Core/Library/MusicFolderChange.swift:18)
- `mutating func turnOn() -> Bool` (Core/Library/MusicFolderChange.swift:21)
- `mutating func turnOff() -> Bool` (Core/Library/MusicFolderChange.swift:27)
- `func rescans(scannedOnce: Bool) -> Bool` (Core/Library/MusicFolderChange.swift:34)

### PageDotsPlacement (enum)

Declared: `Core/Library/PageDotsPlacement.swift:3`

Used by 2 files: `Core/Shared/BottomStack.swift` 1, `Views/Stats/StatsPageDots.swift` 4

Uses: Design, Design.Library, Design.Space

- `static let gap: CGFloat` (Core/Library/PageDotsPlacement.swift:4)
- `static let pillHeight: CGFloat` (Core/Library/PageDotsPlacement.swift:5)
- `static let fadeAfter: CGFloat` (Core/Library/PageDotsPlacement.swift:7)
- `static func shade(openProgress: CGFloat, popupOpen: Bool) -> CGFloat` (Core/Library/PageDotsPlacement.swift:9)
- `static func holds(shade: CGFloat) -> Bool` (Core/Library/PageDotsPlacement.swift:14)
- `static func pillSize(count: Int) -> CGSize` (Core/Library/PageDotsPlacement.swift:18)
- `static func activeDot(page: Int, dragX: CGFloat, pageWidth: CGFloat, count: Int) -> CGFloat` (Core/Library/PageDotsPlacement.swift:22)

### PlayCount (enum)

Declared: `Core/Library/PlayHistoryList.swift:14`

Used by 4 files: `Backend/Playback/PlaybackCoordinator.swift` 1, `Core/Stats/WeeklyRecapData.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Shared/StatsLook.swift` 1

Uses: MediaItem, PlayHistoryEntry, PlayHistoryList

- `static let shortest: TimeInterval` (Core/Library/PlayHistoryList.swift:15)
- `static func counts(_ heard: TimeInterval) -> Bool` (Core/Library/PlayHistoryList.swift:17)

### PlayHistoryEntry (struct)

Declared: `Core/Library/PlayHistoryList.swift:3`; extended: `Backend/History/HistoryStore.swift:591`, `Backend/Library/PlayHistoryStore.swift:4`

Used by 10 files: `Backend/History/PlayHistory.swift` 2, `Backend/History/StatsDaily.swift` 1, `Core/History/MapDays.swift` 2, `Core/History/Speeding.swift` 1, `Core/Stats/WeeklyRecapData.swift` 9, `Views/History/HistorySessionPlays.swift` 4, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/Social/SocialProfile.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: AlbumStats, AppDataRegistry, ArtistStats, Covers, DatabaseStore, FileDefaults, HistoryChunks, HistoryHash, HistorySchema, HistoryStore, HistoryStore.UndoOffer, LibraryFiles, LibraryHeads, LibraryIndex, LibraryLedger, LibraryLedger.Rebuilt, LibraryMonth, LibraryOperation, LibraryState, ListenedPlay, ListeningSession, MediaItem, NamedSnapshot, Notice, OperationText, PlayArt, PlayArt.Cover, PlayCount, PlayHistoryList, PlayHistoryStore, PlayHistoryStore.Landing, PlayedStats, PlaylistChangeInput, PlaylistDiff, PlaylistMerge, PlaylistState, PlaylistStore, RevisionHeader, RevisionItems, SavedFile, SavedFolder, SavedFolder.Read, SessionCalendar, SessionHeader, SessionIndex, SessionTracker, SongLength, SongStats, StatsSortMetric, StatsSummary, StatsWindow, UserPlaylist, Work

- `var listenedArtist: String` (Backend/History/HistoryStore.swift:592)
- `var heardSeconds: TimeInterval` (Backend/Library/PlayHistoryStore.swift:5)
- `let id: UUID` (Core/Library/PlayHistoryList.swift:4)
- `var item: MediaItem` (Core/Library/PlayHistoryList.swift:5)
- `let playedAt: Date` (Core/Library/PlayHistoryList.swift:6)
- `var secondsListened: TimeInterval?` (Core/Library/PlayHistoryList.swift:7)
- `var completed: Bool?` (Core/Library/PlayHistoryList.swift:8)
- `var counted: Bool?` (Core/Library/PlayHistoryList.swift:9)
- `var isCounted: Bool` (Core/Library/PlayHistoryList.swift:11)

### PlayHistoryList (struct)

Declared: `Core/Library/PlayHistoryList.swift:22`

Used by 1 files: `Backend/Library/PlayHistoryStore.swift` 4

Uses: MediaItem, PlayCount, PlayHistoryEntry

- `static let limit` (Core/Library/PlayHistoryList.swift:23)
- `let limit: Int` (Core/Library/PlayHistoryList.swift:30)
- `private(set) var entries: [PlayHistoryEntry]` (Core/Library/PlayHistoryList.swift:31)
- `private(set) var isLoaded` (Core/Library/PlayHistoryList.swift:32)
- `init(limit: Int = Self.limit)` (Core/Library/PlayHistoryList.swift:35)
- `static func counted(_ entries: [PlayHistoryEntry]) -> [PlayHistoryEntry]` (Core/Library/PlayHistoryList.swift:39)
- `mutating func apply(_ change: Change) -> Bool` (Core/Library/PlayHistoryList.swift:44)
- `mutating func land(_ stored: [PlayHistoryEntry]) -> Bool` (Core/Library/PlayHistoryList.swift:49)

### PlayHistoryList.Change (enum)

Declared: `Core/Library/PlayHistoryList.swift:25`

Used by: not traced (another type has the same name).

Uses: MediaItem, PlayCount, PlayHistoryEntry

Cases: record, remove

### PlaylistBook (struct)

Declared: `Core/Library/PlaylistBook.swift:9`

Used by 1 files: `Backend/Library/PlaylistStore.swift` 13

Uses: MediaItem, PlaylistEdit, PlaylistState, UserPlaylist

- `private(set) var playlists: [UserPlaylist]` (Core/Library/PlaylistBook.swift:10)
- `init(_ playlists: [UserPlaylist])` (Core/Library/PlaylistBook.swift:12)
- `func playlist(_ id: UUID) -> UserPlaylist?` (Core/Library/PlaylistBook.swift:16)
- `mutating func create(id: UUID, name: String, at now: Date) -> PlaylistEdit` (Core/Library/PlaylistBook.swift:20)
- `mutating func rename(id: UUID, name: String, at now: Date) -> PlaylistEdit?` (Core/Library/PlaylistBook.swift:28)
- `mutating func delete(id: UUID) -> PlaylistEdit?` (Core/Library/PlaylistBook.swift:38)
- `func missing(_ items: [MediaItem], from id: UUID) -> [MediaItem]?` (Core/Library/PlaylistBook.swift:44)
- `mutating func add(_ items: [MediaItem], to id: UUID, at now: Date) -> PlaylistEdit?` (Core/Library/PlaylistBook.swift:50)
- `mutating func remove(itemID: String, from id: UUID, at now: Date) -> PlaylistEdit?` (Core/Library/PlaylistBook.swift:54)
- `mutating func reorder(id: UUID, orderedItemIDs: [String], at now: Date) -> PlaylistEdit?` (Core/Library/PlaylistBook.swift:58)
- `mutating func move(itemIDs: [String], from source: UUID, to target: UUID, at now: Date) -> [PlaylistEdit]` (Core/Library/PlaylistBook.swift:62)
- `mutating func replaceArtwork(file: URL, where match: (MediaItem) -> Bool) -> Bool` (Core/Library/PlaylistBook.swift:78)
- `static func wanted(_ targets: [(UUID, PlaylistState?)]) -> [String]` (Core/Library/PlaylistBook.swift:89)
- `var knownItems: [String: MediaItem]` (Core/Library/PlaylistBook.swift:93)
- `mutating func restore(_ targets: [(UUID, PlaylistState?)], known: [String: MediaItem], at now: Date) -> [PlaylistEdit]?` (Core/Library/PlaylistBook.swift:97)

### PlaylistEdit (struct)

Declared: `Core/Library/PlaylistBook.swift:3`

Used by 1 files: `Backend/Library/PlaylistStore.swift` 1

Uses: MediaItem, PlaylistBook, PlaylistState, UserPlaylist

- `let id: UUID` (Core/Library/PlaylistBook.swift:4)
- `let before: UserPlaylist?` (Core/Library/PlaylistBook.swift:5)
- `let after: UserPlaylist?` (Core/Library/PlaylistBook.swift:6)

### ScanDiff (enum)

Declared: `Core/Library/ScanDiff.swift:3`

Used by 2 files: `Backend/Library/DatabaseStore.swift` 1, `Backend/Library/LibraryScanner.swift` 2

- `static func plan(files: [String], modified: [String: TimeInterval], rows: [String: Row], version: Int, key: (String) -> String) -> Plan` (Core/Library/ScanDiff.swift:15)
- `static func applying<Entry>(removed: [String], upserted: [String: Entry], to fresh: [String: Entry], fileExists: (String) -> Bool) -> [String: Entry]` (Core/Library/ScanDiff.swift:29)

### ScanDiff.Plan (struct)

Declared: `Core/Library/ScanDiff.swift:10`

Used by: not traced (another type has the same name).

- `let toParse: [String]` (Core/Library/ScanDiff.swift:11)
- `let removed: [String]` (Core/Library/ScanDiff.swift:12)

### ScanDiff.Row (struct)

Declared: `Core/Library/ScanDiff.swift:4`

Used by: not traced (another type has the same name).

- `let fileBacked: Bool` (Core/Library/ScanDiff.swift:5)
- `let version: Int?` (Core/Library/ScanDiff.swift:6)
- `let modified: TimeInterval` (Core/Library/ScanDiff.swift:7)

### ScanProgressList (struct)

Declared: `Core/Library/ScanProgressList.swift:3`

Used by 2 files: `Backend/Library/LibraryScanner.swift` 2, `Backend/Library/MediaLibrary.swift` 4

Uses: MediaItem

- `init(_ tracks: [MediaItem])` (Core/Library/ScanProgressList.swift:6)
- `static func identityKey(_ item: MediaItem) -> String` (Core/Library/ScanProgressList.swift:17)
- `mutating func merge(_ batch: [MediaItem])` (Core/Library/ScanProgressList.swift:21)
- `var tracks: [MediaItem]` (Core/Library/ScanProgressList.swift:27)

### SongKey (enum)

Declared: `Core/Library/SongKey.swift:3`

Used by 7 files: `Backend/Library/DatabaseStore.swift` 5, `Backend/Library/FavoritesStore.swift` 1, `Backend/Library/LibraryScanner.swift` 4, `Backend/State/LibraryState.swift` 2, `Core/Library/ArchivePick.swift` 2, `Core/Library/FavoriteMove.swift` 4, `Core/SongState/SongState.swift` 3

- `static func canonicalPath(_ key: String) -> String` (Core/Library/SongKey.swift:4)
- `static func stable(_ id: String) -> String` (Core/Library/SongKey.swift:13)
- `static func overrideKey(songID id: String) -> String` (Core/Library/SongKey.swift:19)
- `static func filePath(_ path: String) -> String` (Core/Library/SongKey.swift:24)
- `static func localID(path: String) -> String` (Core/Library/SongKey.swift:28)
- `static func rowKey(path: String) -> String` (Core/Library/SongKey.swift:32)
- `static func rebased(path: String, id: String, documents: String) -> Place?` (Core/Library/SongKey.swift:41)

### SongKey.Place (struct)

Declared: `Core/Library/SongKey.swift:36`

Used by: not traced (another type has the same name).

- `let path: String` (Core/Library/SongKey.swift:37)
- `let id: String` (Core/Library/SongKey.swift:38)

### TrackNumberPrefix (enum)

Declared: `Core/Library/ArchiveTitle.swift:3`

Used by 2 files: `Backend/Library/DatabaseStore.swift` 2, `Backend/Library/LibraryScanner.swift` 3

Uses: ArchiveTitle

- `static func stripped(_ title: String) -> String` (Core/Library/ArchiveTitle.swift:4)

### UserPlaylist (struct)

Declared: `Core/Library/UserPlaylist.swift:3`

Used by 6 files: `Backend/History/HistoryStore.swift` 7, `Backend/History/SessionRecorder.swift` 1, `Backend/Library/PlaylistStore.swift` 6, `Backend/State/LibraryState.swift` 2, `Core/Library/PlaylistBook.swift` 8, `Debug/LibraryWriteProbes.swift` 2

Uses: MediaItem

- `let id: UUID` (Core/Library/UserPlaylist.swift:4)
- `var name: String` (Core/Library/UserPlaylist.swift:5)
- `private(set) var items: [MediaItem]` (Core/Library/UserPlaylist.swift:6)
- `var createdAt: Date` (Core/Library/UserPlaylist.swift:7)
- `var updatedAt: Date` (Core/Library/UserPlaylist.swift:8)
- `init(id: UUID, name: String, items: [MediaItem], createdAt: Date, updatedAt: Date)` (Core/Library/UserPlaylist.swift:10)
- `mutating func setItems(_ next: [MediaItem]) -> Bool` (Core/Library/UserPlaylist.swift:19)
- `mutating func append(_ added: [MediaItem]) -> Bool` (Core/Library/UserPlaylist.swift:26)
- `mutating func remove(itemID: String) -> Bool` (Core/Library/UserPlaylist.swift:28)
- `mutating func arrange(listedFirst ids: [String]) -> Bool` (Core/Library/UserPlaylist.swift:30)

### VersionedMemo (class)

Declared: `Core/Library/VersionedMemo.swift:4`

Used by 3 files: `Backend/State/LibraryState.swift` 2, `Backend/State/LibraryStateLists.swift` 6, `Views/Search/SearchGenres.swift` 1

- `func value(version current: Int, key: String = "", build: () -> Value) -> Value` (Core/Library/VersionedMemo.swift:8)
- `func peek(version current: Int, key: String = "") -> Value?` (Core/Library/VersionedMemo.swift:19)

### ZIPDirectory (enum)

Declared: `Core/Library/ZIPDirectory.swift:3`

Used by 1 files: `Backend/Library/LibraryScanner.swift` 4

- `static let storedMethod: UInt16` (Core/Library/ZIPDirectory.swift:13)
- `static let deflateMethod: UInt16` (Core/Library/ZIPDirectory.swift:14)
- `static let maxEntries` (Core/Library/ZIPDirectory.swift:15)
- `static let maxEntrySize` (Core/Library/ZIPDirectory.swift:16)
- `static let maxRatio` (Core/Library/ZIPDirectory.swift:17)
- `static let ratioFreeSize` (Core/Library/ZIPDirectory.swift:18)
- `static func entries(in data: Data, keeping wanted: (String) -> Bool) throws -> [Entry]` (Core/Library/ZIPDirectory.swift:24)

### ZIPDirectory.Entry (struct)

Declared: `Core/Library/ZIPDirectory.swift:4`

Used by: not traced (another type has the same name).

- `let path: String` (Core/Library/ZIPDirectory.swift:5)
- `let method: UInt16` (Core/Library/ZIPDirectory.swift:6)
- `let data: Range<Int>` (Core/Library/ZIPDirectory.swift:7)
- `let size: Int` (Core/Library/ZIPDirectory.swift:8)

### ZIPDirectory.Unreadable (struct)

Declared: `Core/Library/ZIPDirectory.swift:11`

Used by: not traced (another type has the same name).

## Extensions here of types from elsewhere

### String (a system type)

Extended in: `Core/Library/TagFold.swift:3`, `Core/Library/TagFold.swift:10`

- `var tagFolded: String` (Core/Library/TagFold.swift:4)
- `var searchFolded: String` (Core/Library/TagFold.swift:13)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (9 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:38`
- CacheBook: `Backend/Support/WorkActivity.swift:180`
- CommentOutbox: `Core/Comments/CommentWire.swift:253`
- PlayArt.Cover: `Core/History/PlayArt.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`
- TrailStore: `Backend/History/TrailStore.swift:27`

### after (3 types)

- LyricReload: `Core/Lyrics/LyricReload.swift:9`
- PlaylistChangeInput: `Core/History/HistoryModels.swift:141`
- PlaylistEdit: `Core/Library/PlaylistBook.swift:6`

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:7`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumTitle (8 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- AlbumStats: `Core/Stats/PlayStats.swift:69`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### applied (2 types)

- FileTags: `Core/Library/FileTags.swift:24`
- ItemDelta: `Core/History/HistoryModels.swift:41`

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:331`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:575`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController+Apply.swift:6`

### arrange (2 types)

- AlbumOrder: `Core/Library/AlbumOrder.swift:127`
- UserPlaylist: `Core/Library/UserPlaylist.swift:30`

### artistName (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:70`
- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:6`
- ArtistStats: `Core/Stats/PlayStats.swift:54`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- FileTags: `Core/Library/FileTags.swift:5`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:753`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:59`
- SearchLead: `Core/Search/SearchLead.swift:44`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

### before (3 types)

- PlaylistChangeInput: `Core/History/HistoryModels.swift:140`
- PlaylistEdit: `Core/Library/PlaylistBook.swift:5`
- WebImportSite: `Core/Import/WebSignIn.swift:61`

### byteSize (2 types)

- ArchivedSong: `Core/Library/LibraryArchive.swift:30`
- LibraryScanner.ArchivedAudioFile: `Backend/Library/LibraryScanner.swift:458`

### canPin (2 types)

- LibraryPinList: `Core/Library/LibraryPinList.swift:45`
- LibraryPins: `Views/Library/LibraryPins.swift:19`

### contents (2 types)

- EmptiedFolder: `Core/Library/LibraryArchive.swift:10`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:50`

### copy (3 types)

- FavoriteMove: `Core/Library/FavoriteMove.swift:29`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:184`
- SongShown: `Core/SongState/SongState.swift:46`

### count (21 types)

- ActivityItem: `Core/Support/ActivityItem.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:159`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- ImportWindow: `Core/Import/ImportWindow.swift:6`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- NoteMorph: `Core/Shared/NoteMorph.swift:11`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- Shelf: `Backend/Store/Cache.swift:377`
- ShowAllButton: `Views/History/HistoryPieces.swift:80`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### counted (2 types)

- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:9`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:39`

### counts (3 types)

- OperationText: `Core/History/OperationText.swift:84`
- PlayCount: `Core/Library/PlayHistoryList.swift:17`
- SearchGenres: `Views/Search/SearchGenres.swift:22`

### create (2 types)

- PlaylistBook: `Core/Library/PlaylistBook.swift:20`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:40`

### createdAt (7 types)

- ChatRow: `Core/Models/ChatThreads.swift:12`
- CommentNotice: `Core/Comments/CommentNotice.swift:20`
- CommentReplyRow: `Core/Comments/CommentWire.swift:124`
- CommentRow: `Core/Comments/CommentWire.swift:91`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:51`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:19`
- UserPlaylist: `Core/Library/UserPlaylist.swift:7`

### data (5 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:4`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:10`
- BoundedIntake.Outcome: `Core/Shared/BoundedIntake.swift:72`
- FileDefaults: `Backend/Settings/FileDefaults.swift:67`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:7`

### delete (5 types)

- CommentsService: `Backend/Comments/CommentsService.swift:116`
- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:299`

### discNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:27`
- FileTags: `Core/Library/FileTags.swift:8`
- MediaItem: `Core/Models/MusicModels.swift:31`, `Core/Models/MusicModels.swift:143`
- Song: `Backend/Models/Models.swift:20`

### earlier (2 types)

- LibraryPinList: `Core/Library/LibraryPinList.swift:91`
- LibraryPins: `Views/Library/LibraryPins.swift:23`

### entries (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:4`
- CacheRow: `Backend/Support/WorkActivity.swift:166`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:684`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:31`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:12`
- SoundCloudLibrary.PlaylistObject: `Core/Import/WebSession/SoundCloudLibrary.swift:21`
- ZIPDirectory: `Core/Library/ZIPDirectory.swift:24`

### entry (2 types)

- FavoritesFile: `Core/Library/FavoritesFile.swift:9`
- PinnedTile: `Views/Library/LibraryHome.swift:324`

### failed (9 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- LanternShop: `Backend/Support/Lantern+Shop.swift:24`
- LibraryImport: `Core/Library/LibraryArchive.swift:37`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:15`
- PushDevices: `Backend/Support/PushDevices.swift:36`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:8`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:95`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:7`

### favorites (7 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:240`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:549`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:138`
- SongShown.State: `Core/SongState/SongState.swift:23`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:57`

### filePath (2 types)

- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:14`
- SongKey: `Core/Library/SongKey.swift:24`

### filename (3 types)

- ArchivedSong: `Core/Library/LibraryArchive.swift:29`
- LibraryScanner.ArchivedAudioFile: `Backend/Library/LibraryScanner.swift:457`
- TagOverrideMatch: `Backend/Library/TagOverrideMatch.swift:4`

### frames (5 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:220`
- DemucsLayout: `Core/Clean/DemucsLayout.swift:7`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:242`
- MCUIArtworkSwipeArea: `Views/MCUIHost/MCUIMount.swift:385`
- WaveformBars: `Core/NowPlaying/WaveformBars.swift:6`

### gap (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:16`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:324`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:19`
- Lantern: `Backend/Support/Lantern+Device.swift:44`
- MediaGrid: `Views/Library/LibraryListsView.swift:5`
- PageCard: `Views/Shared/SwipePager.swift:286`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:4`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:87`

### genre (4 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:46`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:29`
- FileTags: `Core/Library/FileTags.swift:10`
- MediaItem: `Core/Models/MusicModels.swift:33`

### group (9 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LanternShop: `Backend/Support/Lantern+Shop.swift:23`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:554`
- PlaySessions: `Core/History/PlaySessions.swift:63`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### hidden (5 types)

- BottomStack.Layer: `Core/Shared/BottomStack.swift:47`
- HomeChrome: `Core/Library/HomePage.swift:91`
- LibraryChromeState: `Views/Library/LibraryView.swift:56`
- StatsChromeState: `Views/Stats/RadioView.swift:11`
- ToastTopBarHiding: `Views/Shared/Toast.swift:224`

### holds (4 types)

- LibraryState: `Backend/State/LibraryState.swift:297`
- NewestAnswer: `Core/Work/Newest.swift:20`
- NewestAnswerByKey: `Core/Work/Newest.swift:48`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:14`

### home (2 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:154`
- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:115`

### identityKey (2 types)

- LibraryScanner: `Backend/Library/LibraryScanner.swift:235`
- ScanProgressList: `Core/Library/ScanProgressList.swift:17`

### ids (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:219`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:22`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:47`
- DeluxeExtras: `Views/Album/LocalAlbumView.swift:269`
- DownloadAccessoryIDs: `Backend/Downloads/Downloads.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:38`

### isLoaded (4 types)

- HistoryStore: `Backend/History/HistoryStore.swift:33`
- LibraryFiles: `Backend/State/LibraryFiles.swift:11`
- LibraryState: `Backend/State/LibraryState.swift:779`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:32`

### isOn (5 types)

- ModuleRoles: `Backend/Modules/ModuleRoles.swift:35`
- MusicFolderWatchSwitch: `Core/Library/MusicFolderChange.swift:18`
- ScreenPictures: `Debug/ScreenPictures.swift:18`
- SelectionMark: `Views/Trackers/ArtistCatalogView.swift:778`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:5`

### item (23 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- MapTop: `Core/History/MapDays.swift:9`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:535`
- PlayArt.Cover: `Core/History/PlayArt.swift:19`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:120`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:263`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:65`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:238`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:14`

### items (21 types)

- AddToPlaylistSheet: `Views/Library/PlaylistsView.swift:281`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:54`
- ChangeCover: `Views/History/LibraryChangesView.swift:400`
- DeezerProfile.Page: `Core/Import/ImportBatch.swift:32`
- EraActionRow: `Views/Album/AlbumActionRow.swift:50`
- HistoryStore: `Backend/History/HistoryStore.swift:370`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:9`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:219`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:546`
- PickListPopover: `Views/Shared/ArrowPopover.swift:43`
- PlaylistState: `Core/History/HistoryModels.swift:9`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:79`
- ShareKit: `Views/Shared/ShareKit.swift:59`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:316`
- SongListPage: `Views/Library/SongListPage.swift:7`
- SongPages: `Views/Shared/SongPages.swift:4`
- SoundCloudLibrary.Page: `Core/Import/WebSession/SoundCloudLibrary.swift:10`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:10`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:10`
- UserPlaylist: `Core/Library/UserPlaylist.swift:6`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:10`

### keeping (2 types)

- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:45`
- LibraryPinList: `Core/Library/LibraryPinList.swift:95`

### keys (7 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:11`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:23`
- ArtistCredit: `Core/Search/ArtistCredit.swift:5`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:5`
- FileDefaults: `Backend/Settings/FileDefaults.swift:61`
- LRUCache: `Core/Shared/LRUCache.swift:25`
- SentKeys: `Core/Models/SocialReport.swift:89`

### kind (24 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:28`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:24`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- ChatLine: `Core/Models/ChatThreads.swift:28`
- CommentNotice: `Core/Comments/CommentNotice.swift:11`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:19`
- InboxEvent: `Core/Models/InboxGroups.swift:9`
- InboxGroup: `Core/Models/InboxGroups.swift:16`
- InboxNotice: `Core/Models/InboxNotices.swift:40`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:18`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:5`
- LibraryEditUndo: `Core/History/LibraryEditUndo.swift:20`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:68`
- PlayedSource: `Core/Playback/PlayedSource.swift:13`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:84`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### land (2 types)

- ImportWindow: `Core/Import/ImportWindow.swift:34`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:49`

### limit (13 types)

- Activity: `Backend/Support/WorkActivity.swift:17`
- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:88`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:4`
- CacheMisses: `Core/Shared/StoreLookup.swift:30`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:60`
- FreezeLog: `Debug/FreezeLog.swift:8`
- LibraryPinList: `Core/Library/LibraryPinList.swift:36`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:23`, `Core/Library/PlayHistoryList.swift:30`
- RecentSearches: `Backend/Search/RecentSearches.swift:7`
- RoadLimits: `Core/History/RoadLimits.swift:117`
- RoadSegment: `Core/History/RoadLimits.swift:28`
- ScreenSettle: `Core/Support/NamedScreen.swift:133`
- SpeedingMark: `Core/History/Speeding.swift:8`

### loaded (4 types)

- FirstScan: `Core/Library/FirstScan.swift:6`
- HistoryStore: `Backend/History/HistoryStore.swift:158`
- LibraryFiles: `Backend/State/LibraryFiles.swift:13`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:48`

### localID (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:133`
- SongKey: `Core/Library/SongKey.swift:28`

### merge (4 types)

- CatalogMerge: `Backend/Search/CatalogMerge.swift:9`
- ImportBatch: `Core/Import/ImportBatch.swift:4`
- LibraryWriter: `Backend/State/LibraryState.swift:38`
- ScanProgressList: `Core/Library/ScanProgressList.swift:21`

### message (24 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- ChatSend: `Core/Models/ChatThreads.swift:155`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:13`
- CreateService.APIError: `Backend/Create/CreateService.swift:38`
- EmptiedFolder: `Core/Library/LibraryArchive.swift:20`
- HistoryStore.Outcome: `Backend/History/HistoryStore.swift:24`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:22`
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
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:155`
- SocialChats: `Views/Social/SocialChats.swift:47`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:151`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:100`
- TipCard: `Views/Onboarding/Tips.swift:183`
- TourStep: `Views/Onboarding/Tour.swift:47`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:86`

### missing (2 types)

- PlaylistBook: `Core/Library/PlaylistBook.swift:44`
- RoadPacks: `Backend/History/RoadPacks.swift:62`

### modified (2 types)

- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:57`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:7`

### modifiedDate (2 types)

- ArchivedSong: `Core/Library/LibraryArchive.swift:31`
- LibraryScanner.ArchivedAudioFile: `Backend/Library/LibraryScanner.swift:459`

### move (7 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtToy: `Core/Album/ArtToy.swift:42`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:166`

### moved (7 types)

- ClipHold: `Core/Shared/ClipHold.swift:30`
- LibraryArchive: `Core/Library/LibraryArchive.swift:4`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:236`
- OperationSummary: `Core/History/HistoryModels.swift:83`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:6`
- ScreenLaunch: `Debug/ScreenLaunch.swift:71`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:65`

### moving (5 types)

- AlbumOrder: `Core/Library/AlbumOrder.swift:189`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:48`
- LibraryPinList: `Core/Library/LibraryPinList.swift:72`
- ModuleRank: `Core/Modules/ModuleRank.swift:45`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:19`

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### of (20 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- AuthReason: `Core/Create/AuthReason.swift:39`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentMatch: `Core/Comments/CommentMatch.swift:28`
- CommentSource: `Core/Comments/CommentWire.swift:14`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- ModuleReview: `Core/Modules/ModuleReview.swift:38`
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

### order (9 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:48`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:53`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:6`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:62`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:6`
- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:4`
- PlaySessions: `Core/History/PlaySessions.swift:100`
- PlaySessions.Key: `Core/History/PlaySessions.swift:26`
- SessionFilters: `Views/History/SessionsHeader.swift:5`

### ordered (2 types)

- LibraryLists: `Core/Library/LibraryLists.swift:45`
- ModuleRank: `Core/Modules/ModuleRank.swift:11`

### overrideKey (2 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:97`
- SongKey: `Core/Library/SongKey.swift:19`

### page (14 types)

- AlbumLookup: `Core/Library/AlbumLookup.swift:25`
- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- CommentsService: `Backend/Comments/CommentsService.swift:71`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:402`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:481`
- SocialPage: `Views/Social/SocialView.swift:84`
- SocialPageHost: `Views/Social/SocialView.swift:151`
- SocialRoute: `Views/Social/SocialView.swift:135`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:27`

### path (11 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- GlassRimRing: `Views/Shared/ArtworkView.swift:159`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:13`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- RoadPack: `Core/History/RoadPack.swift:16`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:71`
- SongKey.Place: `Core/Library/SongKey.swift:37`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:417`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### peek (8 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Core/Shared/LRUCache.swift:34`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:108`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Shelf: `Backend/Store/Cache.swift:341`
- Store: `Backend/Store/Cache.swift:102`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

### pick (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:140`
- RecordingPick: `Core/Search/CatalogIdentity.swift:334`
- SocialSongFind: `Core/Create/SocialSongFind.swift:59`
- SongCover: `Core/Artwork/SongCover.swift:47`
- TrackerArtistMatch: `Backend/Tracker/TrackerArtistMatch.swift:7`

### pillHeight (2 types)

- Design.Create: `Core/Shared/Design.swift:191`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:5`

### plan (9 types)

- CleanMapJoin: `Core/Clean/CleanPlan.swift:37`
- CleanPlanner: `Core/Clean/CleanPlan.swift:47`
- CleanPrune: `Core/Clean/CleanPlan.swift:151`
- DefaultModules: `Core/Modules/DefaultModules.swift:43`
- DeluxeFold: `Core/Albums/DeluxeFold.swift:10`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:7`
- LanternHeld: `Core/Support/LanternOffer.swift:16`
- ScanDiff: `Core/Library/ScanDiff.swift:15`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:16`

### playedAt (3 types)

- ListenedPlay: `Core/History/SessionArtists.swift:5`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:6`
- PlayShare.Row: `Core/Models/PlayShare.swift:8`

### playlist (7 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:93`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:110`

### playlists (10 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:49`
- DeezerProfile: `Core/Import/ImportBatch.swift:54`
- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:134`
- LibraryOperation: `Core/History/HistoryModels.swift:96`
- LibraryState: `Backend/State/LibraryState.swift:244`
- PlaylistBook: `Core/Library/PlaylistBook.swift:10`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:15`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:31`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:71`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:18`

### plays (16 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:28`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:993`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:14`
- PlaySession: `Core/History/PlaySessions.swift:6`
- PlaySessions.Key: `Core/History/PlaySessions.swift:23`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:60`
- SocialChartSong: `Views/Social/SocialSample.swift:168`
- SocialListener: `Views/Social/SocialSample.swift:174`
- SocialRecap: `Views/Social/SocialSample.swift:95`
- SocialRecapTrack: `Views/Social/SocialSample.swift:78`
- StatsRanked: `Core/Stats/PlayStats.swift:95`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:8`
- WeeklyRecapData.Artist: `Core/Stats/WeeklyRecapData.swift:20`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:15`

### rank (6 types)

- CoverShade: `Core/Library/AlbumOrder.swift:71`
- DownloadJobRows: `Core/Downloads/DownloadJobSnapshot.swift:36`
- SearchService: `Backend/Search/SearchService.swift:775`
- SocialChartRow: `Views/Social/SocialProfile.swift:733`
- SocialRank: `Views/Social/SocialProfile.swift:723`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:785`

### rebased (3 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:81`
- SongCover: `Core/Artwork/SongCover.swift:72`
- SongKey: `Core/Library/SongKey.swift:41`

### remembering (2 types)

- LibraryPinList: `Core/Library/LibraryPinList.swift:87`
- RecentSearches: `Backend/Search/RecentSearches.swift:13`

### remove (15 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
- LibraryState: `Backend/State/LibraryStateFiles.swift:17`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:486`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- Shelf: `Backend/Store/Cache.swift:360`
- StoreDisk: `Backend/Store/StoreDisk.swift:56`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### removed (7 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:17`
- ItemDelta: `Core/History/HistoryModels.swift:18`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:235`
- OperationSummary: `Core/History/HistoryModels.swift:82`
- Palette: `Views/Shared/Theme.swift:7`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:5`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:12`

### rename (2 types)

- PlaylistBook: `Core/Library/PlaylistBook.swift:28`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:52`

### reorder (4 types)

- LibraryPins: `Views/Library/LibraryPins.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:58`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:78`
- SearchService: `Backend/Search/SearchService.swift:523`

### reordering (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:9`
- LibraryPinList: `Core/Library/LibraryPinList.swift:67`

### replaceArtwork (3 types)

- DatabaseStore: `Backend/Library/DatabaseStore.swift:476`
- PlaylistBook: `Core/Library/PlaylistBook.swift:78`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:46`

### resolve (5 types)

- AlbumArtistTarget: `Core/Search/CatalogIdentity.swift:111`
- AlbumLookup: `Core/Library/AlbumLookup.swift:4`
- LibraryState: `Backend/State/LibraryState.swift:273`
- LockScreenSlot: `Backend/Artwork/LockScreenSlot.swift:7`
- PlanState: `Core/Support/PlanState.swift:64`

### restore (9 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:146`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:61`
- LanternShop: `Backend/Support/Lantern+Shop.swift:68`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:159`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Cache.swift:143`

### shade (5 types)

- AlbumBackdrop: `Views/Album/AlbumBackdrop.swift:76`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:119`
- BackroomWatermark: `Views/Shared/BackroomWatermark.swift:6`
- CoverColors: `Backend/Library/CoverColors.swift:29`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:9`

### shortest (3 types)

- EmailCode: `Core/Create/EmailCode.swift:4`
- MapScrub: `Core/History/MapSpan.swift:32`
- PlayCount: `Core/Library/PlayHistoryList.swift:15`

### show (6 types)

- HomeChrome: `Core/Library/HomePage.swift:97`
- LibraryChromeState: `Views/Library/LibraryView.swift:68`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:143`
- SongComments: `Views/NowPlaying/SongComments.swift:231`
- Toast: `Views/Shared/Toast.swift:31`, `Views/Shared/Toast.swift:35`
- UnlockSheet: `Views/Settings/UnlockSheet.swift:16`

### size (24 types)

- ArtistMotionHeader: `Views/Artist/ArtistMotionHeader.swift:9`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:181`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:37`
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
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:220`
- NetworkLedger: `Core/History/NetworkLedger.swift:72`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### songIDs (3 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:26`
- LibraryLists: `Core/Library/LibraryLists.swift:27`
- ListPlayOrigin: `Core/Playback/ListBackdrop.swift:5`

### songTitle (6 types)

- ArchiveTitle: `Core/Library/ArchiveTitle.swift:12`
- ChatLine: `Core/Models/ChatThreads.swift:33`
- ChatRow: `Core/Models/ChatThreads.swift:9`
- CommentNotice: `Core/Comments/CommentNotice.swift:14`
- InboxNotice: `Core/Models/InboxNotices.swift:45`
- InboxNoticeRow.Message: `Core/Models/InboxNotices.swift:7`

### sort (2 types)

- AlbumSortChoice: `Core/Library/AlbumOrder.swift:32`
- SongComments: `Views/NowPlaying/SongComments.swift:93`

### symbol (4 types)

- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:59`
- HomePage.TopButton: `Core/Library/HomePage.swift:30`
- LyricReload: `Core/Lyrics/LyricReload.swift:13`
- TourStep: `Views/Onboarding/Tour.swift:45`

### tapped (3 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:17`
- AlbumSortChoice: `Core/Library/AlbumOrder.swift:54`
- SheetSpike: `Debug/LaunchHooks.swift:489`

### toParse (2 types)

- LibraryScanner.ScanPlan: `Backend/Library/LibraryScanner.swift:244`
- ScanDiff.Plan: `Core/Library/ScanDiff.swift:11`

### tone (5 types)

- ChangeCover: `Views/History/LibraryChangesView.swift:403`
- CoverShade: `Core/Library/AlbumOrder.swift:69`
- HistorySongAction: `Views/History/HistorySongSection.swift:26`
- HistorySongMark: `Views/History/HistorySongSection.swift:10`
- LibraryChangesView: `Views/History/LibraryChangesView.swift:201`

### total (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:9`
- LibraryImport: `Core/Library/LibraryArchive.swift:35`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:12`
- NetworkLedger: `Core/History/NetworkLedger.swift:68`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:11`

### trackNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:28`
- FileTags: `Core/Library/FileTags.swift:9`
- MediaItem: `Core/Models/MusicModels.swift:32`
- Palette: `Views/Shared/Theme.swift:20`

### tracks (21 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:667`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:560`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:433`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:274`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:13`
- SocialRecap: `Views/Social/SocialSample.swift:97`
- SocialRecapArtist: `Views/Social/SocialSample.swift:83`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:136`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:30`

### value (17 types)

- CoverColorsVersion: `Backend/Library/CoverColors.swift:7`
- LRUCache: `Core/Shared/LRUCache.swift:27`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/SavedData/SavedFile.swift:90`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- Shelf: `Backend/Store/Cache.swift:333`, `Backend/Store/Cache.swift:353`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Cache.swift:116`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Cache.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Work/Work.swift:114`

### version (19 types)

- AppAttestRequest: `Core/Support/AppAttestRequest.swift:4`
- CoverColors: `Backend/Library/CoverColors.swift:14`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:289`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- RoadPack: `Core/History/RoadPack.swift:11`
- RoadPacks: `Backend/History/RoadPacks.swift:46`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:10`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:47`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- FileTags: `Core/Library/FileTags.swift:11`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:62`
- OnlineVideo: `Backend/Search/SearchProvider.swift:111`
