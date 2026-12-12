# Core-Search

Folder `Backroom/Core/Search`: 9 files, 27 types, 143 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Support (1).

Its types are used from: Backend-Search (24), Views-Album (5), Views-Artist (5), Backend-Library (4), Backend-Playback (4), Views-Search (3), Core-Import (2), Backend-Albums (1), Backend-Clean (1), Backend-Import (1), Backend-Modules (1), Backend-Support (1), Backend-Tracker (1), Backend-Work (1), Core-Artist (1), Core-Create (1), Views-Lyrics (1).

## Files

- `Core/Search/AlbumFactsRules.swift`: AlbumFactsRules
- `Core/Search/ArtistCredit.swift`: ArtistCredit
- `Core/Search/ArtistPage.swift`: AppleArtistPage, AppleArtistPage (extension), ApplePageCard, ApplePageShelf
- `Core/Search/ArtistPhotoRules.swift`: ArtistPhotoFind, ArtistPhotoKind, ArtistPhotoRules, ArtistPhotoRules.CommonsImage
- `Core/Search/CatalogIdentity.swift`: AlbumArtistTarget, AlbumEditions, CatalogMerge, LibraryTwin, LibraryTwin.Song, RecordingPick, RecordingPick.Result, RecordingPick.Song, SongVideoPairs
- `Core/Search/CatalogRow.swift`: CatalogRow
- `Core/Search/SearchLead.swift`: SearchLead, SearchLead.ShelfAlbum
- `Core/Search/SearchRepeat.swift`: SearchRepeat
- `Core/Search/SearchSwipeModel.swift`: SearchPullOutcome, SearchSwipeKind, SearchSwipeModel, SearchTapGuard, SearchTapGuardBox

## Types

### AlbumArtistTarget (enum)

Declared: `Core/Search/CatalogIdentity.swift:106`

Used by 2 files: `Views/Album/AlbumDetailView.swift` 3, `Views/Album/OnlineAlbumView.swift` 1

Uses: AlbumEditions, ArtistCredit, CatalogMerge, LibraryTwin, RecordingPick, RecordingPick.Result, SongVideoPairs

Cases: online, library, none

- `static func resolve(tapped: String, credits: [String], artistID: String?, inLibrary: (String) -> Bool) -> AlbumArtistTarget` (Core/Search/CatalogIdentity.swift:111)

### AlbumEditions (enum)

Declared: `Core/Search/CatalogIdentity.swift:149`

Used by 4 files: `Backend/Albums/AlbumVersions.swift` 1, `Backend/Library/LibraryAlbumIndex.swift` 1, `Backend/Library/MediaLibrary.swift` 1, `Backend/Search/SearchProvider.swift` 2

Uses: AlbumArtistTarget, ArtistCredit, CatalogMerge, LibraryTwin, RecordingPick, RecordingPick.Result, SongVideoPairs

- `static func group<Item>(_ items: [Item], title: (Item) -> String, artists: (Item) -> Set<String>, trackCount: (Item) -> Int?, id: (Item) -> String, editionKey: (String) -> String) -> [[Item]]` (Core/Search/CatalogIdentity.swift:150)
- `static func members<Item>(of groups: [[Item]], id: (Item) -> String) -> [String: [String]]` (Core/Search/CatalogIdentity.swift:178)
- `static func otherAlbums<Item>(_ items: [Item], besides album: Item, title: (Item) -> String, artists: (Item) -> Set<String>, editionKey: (String) -> String) -> [Item]` (Core/Search/CatalogIdentity.swift:190)
- `static func distinct<Item>(_ items: [Item], title: (Item) -> String, artist: (Item) -> String, isExplicit: (Item) -> Bool, source: (Item) -> String) -> [Item]` (Core/Search/CatalogIdentity.swift:197)

### AlbumFactsRules (enum)

Declared: `Core/Search/AlbumFactsRules.swift:3`

Used by 1 files: `Backend/Search/AlbumFactsStore.swift` 2

- `static func worthKeeping(notes: String?, artworkURL: String?) -> Bool` (Core/Search/AlbumFactsRules.swift:4)

### AppleArtistPage (struct)

Declared: `Core/Search/ArtistPage.swift:17`; extended: `Core/Search/ArtistPage.swift:48`

Used by 4 files: `Backend/Search/ArtistAlbumIndex.swift` 1, `Backend/Search/CatalogProviders.swift` 3, `Backend/Search/SearchService.swift` 7, `Views/Artist/OnlineArtistView.swift` 2

Uses: ApplePageCard, ApplePageShelf

- `var bannerURL: URL?` (Core/Search/ArtistPage.swift:18)
- `var shelves: [ApplePageShelf]` (Core/Search/ArtistPage.swift:19)
- `var topSongOrder: [String]` (Core/Search/ArtistPage.swift:20)
- `var bio: String?` (Core/Search/ArtistPage.swift:21)
- `var genres: [String]` (Core/Search/ArtistPage.swift:22)
- `var bornDate: String?` (Core/Search/ArtistPage.swift:23)
- `var origin: String?` (Core/Search/ArtistPage.swift:24)
- `var headerVideoURL: URL?` (Core/Search/ArtistPage.swift:25)
- `var headerVideoPoster: URL?` (Core/Search/ArtistPage.swift:26)
- `var backdropURL: URL?` (Core/Search/ArtistPage.swift:27)
- `var artistLogoTemplate: URL?` (Core/Search/ArtistPage.swift:28)
- `var artistLogoHeight: Int?` (Core/Search/ArtistPage.swift:29)
- `var hasContent: Bool` (Core/Search/ArtistPage.swift:31)
- `func cards(for heading: String) -> [ApplePageCard]` (Core/Search/ArtistPage.swift:35)
- `var bornFacts: (born: String?, from: String?)` (Core/Search/ArtistPage.swift:39)
- `static func kept(old: AppleArtistPage?, new: AppleArtistPage, scraped: Bool) -> AppleArtistPage?` (Core/Search/ArtistPage.swift:49)
- `static func isTotalFailure(landedParts: Int, page: AppleArtistPage?) -> Bool` (Core/Search/ArtistPage.swift:58)

### ApplePageCard (struct)

Declared: `Core/Search/ArtistPage.swift:3`

Used by 3 files: `Backend/Search/CatalogProviders.swift` 3, `Views/Artist/AppleSeeAllViews.swift` 4, `Views/Artist/OnlineArtistView.swift` 16

Uses: AppleArtistPage, ApplePageShelf

- `var title: String` (Core/Search/ArtistPage.swift:4)
- `var subtitle: String?` (Core/Search/ArtistPage.swift:5)
- `var artworkURL: URL?` (Core/Search/ArtistPage.swift:6)
- `var url: URL?` (Core/Search/ArtistPage.swift:7)
- `var isExplicit: Bool` (Core/Search/ArtistPage.swift:8)
- `var storeID: String?` (Core/Search/ArtistPage.swift:9)

### ApplePageShelf (struct)

Declared: `Core/Search/ArtistPage.swift:12`

Used by 1 files: `Backend/Search/CatalogProviders.swift` 4

Uses: AppleArtistPage, ApplePageCard

- `var heading: String` (Core/Search/ArtistPage.swift:13)
- `var cards: [ApplePageCard]` (Core/Search/ArtistPage.swift:14)

### ArtistCredit (struct)

Declared: `Core/Search/ArtistCredit.swift:3`

Used by 2 files: `Core/Import/LibraryImportFile.swift` 2, `Core/Search/CatalogIdentity.swift` 5

- `let names: [String]` (Core/Search/ArtistCredit.swift:4)
- `let keys: [Set<String>]` (Core/Search/ArtistCredit.swift:5)
- `let whole: String` (Core/Search/ArtistCredit.swift:6)
- `init(_ raw: String)` (Core/Search/ArtistCredit.swift:8)
- `var lead: String` (Core/Search/ArtistCredit.swift:24)
- `var isEmpty: Bool` (Core/Search/ArtistCredit.swift:26)
- `func matches(_ other: ArtistCredit) -> Bool` (Core/Search/ArtistCredit.swift:28)
- `static func key(_ name: String) -> String` (Core/Search/ArtistCredit.swift:35)
- `static let groups: Set<String>` (Core/Search/ArtistCredit.swift:60)
- `static func parts(of credit: String) -> [String]` (Core/Search/ArtistCredit.swift:72)

### ArtistPhotoFind (struct)

Declared: `Core/Search/ArtistPhotoRules.swift:9`

Used by 1 files: `Backend/Search/ArtistPhotos.swift` 9

Uses: ArtistPhotoKind, ArtistPhotoRules, ArtistPhotoRules.CommonsImage

- `var template: String` (Core/Search/ArtistPhotoRules.swift:10)
- `var credit: String?` (Core/Search/ArtistPhotoRules.swift:11)
- `var kind: ArtistPhotoKind` (Core/Search/ArtistPhotoRules.swift:12)

### ArtistPhotoKind (enum)

Declared: `Core/Search/ArtistPhotoRules.swift:3`

Used by: no other file.

Uses: ArtistPhotoFind, ArtistPhotoRules, ArtistPhotoRules.CommonsImage

Cases: apple, commons, tracker

### ArtistPhotoRules (enum)

Declared: `Core/Search/ArtistPhotoRules.swift:15`

Used by 4 files: `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/ArtistPhotos.swift` 16, `Backend/Search/SearchService.swift` 1, `Views/Artist/ArtistPhotoView.swift` 2

Uses: ArtistPhotoFind, ArtistPhotoKind

- `static let foundStays: TimeInterval` (Core/Search/ArtistPhotoRules.swift:16)
- `static let missingStays: TimeInterval` (Core/Search/ArtistPhotoRules.swift:17)
- `static let confirmedMissStays: TimeInterval` (Core/Search/ArtistPhotoRules.swift:18)
- `static let noPhoto` (Core/Search/ArtistPhotoRules.swift:19)
- `static func shown(photo: URL?, album: URL?) -> URL?` (Core/Search/ArtistPhotoRules.swift:21)
- `static func albumCover(_ covers: [URL?]) -> URL?` (Core/Search/ArtistPhotoRules.swift:23)
- `static let flatTolerance` (Core/Search/ArtistPhotoRules.swift:25)
- `static let flatShare` (Core/Search/ArtistPhotoRules.swift:26)
- `static func isFlat(rgba: [UInt8]) -> Bool` (Core/Search/ArtistPhotoRules.swift:28)
- `static let musicianWords` (Core/Search/ArtistPhotoRules.swift:43)
- `static func wikidataCandidates(inSearch data: Data, name: String) -> [String]` (Core/Search/ArtistPhotoRules.swift:46)
- `static func isMusician(_ description: String?) -> Bool` (Core/Search/ArtistPhotoRules.swift:57)
- `static func commonsFile(inClaims data: Data) -> String?` (Core/Search/ArtistPhotoRules.swift:63)
- `static func commonsImage(inInfo data: Data) -> CommonsImage?` (Core/Search/ArtistPhotoRules.swift:77)
- `static func isFree(license: String, nonFree: String?) -> Bool` (Core/Search/ArtistPhotoRules.swift:92)
- `static func isPublicDomain(_ license: String) -> Bool` (Core/Search/ArtistPhotoRules.swift:99)
- `static func credit(author: String?, license: String) -> String` (Core/Search/ArtistPhotoRules.swift:104)
- `static func photoURL(_ find: ArtistPhotoFind, filled: (String) -> URL?) -> URL?` (Core/Search/ArtistPhotoRules.swift:108)
- `static func isCommonsUpload(_ url: URL?) -> Bool` (Core/Search/ArtistPhotoRules.swift:117)
- `static func isFresh(_ template: String, age: TimeInterval) -> Bool` (Core/Search/ArtistPhotoRules.swift:127)
- `static func shouldSave(_ template: String) -> Bool` (Core/Search/ArtistPhotoRules.swift:132)
- `static func isPhoto(_ template: String) -> Bool` (Core/Search/ArtistPhotoRules.swift:134)
- `static func idIsFresh(_ id: String, age: TimeInterval) -> Bool` (Core/Search/ArtistPhotoRules.swift:136)
- `static func photo(inPage pages: [[String: Any]]) -> String?` (Core/Search/ArtistPhotoRules.swift:138)
- `static func photo(inCatalog data: Data) -> String?` (Core/Search/ArtistPhotoRules.swift:143)
- `static func photo(amp: String?, page: String?) -> String?` (Core/Search/ArtistPhotoRules.swift:148)
- `static func template(inCatalog data: Data) -> String?` (Core/Search/ArtistPhotoRules.swift:153)
- `static func template(inPage pages: [[String: Any]]) -> String?` (Core/Search/ArtistPhotoRules.swift:158)

### ArtistPhotoRules.CommonsImage (struct)

Declared: `Core/Search/ArtistPhotoRules.swift:71`

Used by: no other file.

Uses: ArtistPhotoFind, ArtistPhotoKind

- `let url: String` (Core/Search/ArtistPhotoRules.swift:72)
- `let license: String` (Core/Search/ArtistPhotoRules.swift:73)
- `let author: String?` (Core/Search/ArtistPhotoRules.swift:74)

### CatalogMerge (enum)

Declared: `Core/Search/CatalogIdentity.swift:3`; extended: `Backend/Search/CatalogMerge.swift:3`

Used by 18 files: `Backend/Import/LibraryImporter.swift` 3, `Backend/Library/MediaLibrary.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 2, `Backend/Playback/StartPlayback.swift` 1, `Backend/Search/AppleSearchRanking.swift` 3, `Backend/Search/ArtistAlbumIndex.swift` 2, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/CatalogProviders.swift` 1, `Backend/Search/SearchProvider.swift` 1, `Backend/Search/SearchService.swift` 12, `Backend/Search/SpotifyClient.swift` 1, `Backend/Tracker/TrackerArtistMatch.swift` 1, `Core/Artist/ArtistReleaseList.swift` 1, `Core/Create/SocialSongFind.swift` 2, `Core/Import/LibraryImportFile.swift` 2, `Core/Search/SearchLead.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Artist/OnlineArtistView.swift` 1

Uses: AlbumArtistTarget, AlbumEditions, ArtistCredit, LibraryTwin, MediaItem, OnlineAlbum, RecordingPick, RecordingPick.Result, SongVideoPairs

- `static func merge(_ items: [MediaItem]) -> Merged` (Backend/Search/CatalogMerge.swift:9)
- `static func audioOrder(_ items: [MediaItem]) -> [MediaItem]` (Backend/Search/CatalogMerge.swift:39)
- `static func matchKey(_ item: MediaItem) -> String` (Backend/Search/CatalogMerge.swift:46)
- `static func matchKey(_ album: OnlineAlbum) -> String` (Backend/Search/CatalogMerge.swift:50)
- `static func album(for song: MediaItem, in albums: [OnlineAlbum]) -> OnlineAlbum?` (Backend/Search/CatalogMerge.swift:54)
- `static func matchKey(title: String, artist: String) -> String` (Core/Search/CatalogIdentity.swift:4)
- `static func folded(_ raw: String) -> String` (Core/Search/CatalogIdentity.swift:8)
- `static func leadingArtist(_ raw: String) -> String` (Core/Search/CatalogIdentity.swift:13)
- `static func guestCreditBase(of credit: String, among credits: [String]) -> String?` (Core/Search/CatalogIdentity.swift:18)
- `static func artistID(named name: String, among rows: [(id: String?, name: String?)]) -> String?` (Core/Search/CatalogIdentity.swift:24)
- `static func normalizedTitle(_ raw: String) -> String` (Core/Search/CatalogIdentity.swift:33)
- `static let otherVersionWords: Set<String>` (Core/Search/CatalogIdentity.swift:73)

### CatalogRow (enum)

Declared: `Core/Search/CatalogRow.swift:3`

Used by: not traced (another type has the same name).

- `static func text(_ row: [String: Any], _ key: String) -> String?` (Core/Search/CatalogRow.swift:4)
- `static func number(_ row: [String: Any], _ key: String) -> Int?` (Core/Search/CatalogRow.swift:9)
- `static func appIcon(_ row: [String: Any]) -> (id: String, art: String)?` (Core/Search/CatalogRow.swift:16)

### LibraryTwin (enum)

Declared: `Core/Search/CatalogIdentity.swift:212`

Used by 2 files: `Backend/Library/OfflineDownloadManager.swift` 4, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1

Uses: AlbumArtistTarget, AlbumEditions, ArtistCredit, CatalogMerge, RecordingPick, RecordingPick.Result, SongVideoPairs

- `static func matches(_ wanted: Song, in songs: [Song], title: (String) -> String, version: (String) -> Int, editionKey: (String) -> String) -> [Int]` (Core/Search/CatalogIdentity.swift:220)
- `static func sameSong(_ wanted: Song, in songs: [Song], title: (String) -> String, version: (String) -> Int, editionKey: (String) -> String) -> [Int]` (Core/Search/CatalogIdentity.swift:228)

### LibraryTwin.Song (struct)

Declared: `Core/Search/CatalogIdentity.swift:213`

Used by: not traced (another type has the same name).

Uses: AlbumArtistTarget, AlbumEditions, ArtistCredit, CatalogMerge, RecordingPick, RecordingPick.Result, SongVideoPairs

- `let title: String` (Core/Search/CatalogIdentity.swift:214)
- `let artists: [String]` (Core/Search/CatalogIdentity.swift:215)
- `var album: String?` (Core/Search/CatalogIdentity.swift:216)
- `var fileName: String?` (Core/Search/CatalogIdentity.swift:217)

### RecordingPick (enum)

Declared: `Core/Search/CatalogIdentity.swift:267`

Used by 2 files: `Backend/Playback/PreloadStore.swift` 1, `Backend/Search/PlaybackResolver.swift` 9

Uses: AlbumArtistTarget, AlbumEditions, ArtistCredit, CatalogMerge, LibraryTwin, SongVideoPairs

- `static let rulesVersion` (Core/Search/CatalogIdentity.swift:268)
- `static let lengthSlack: TimeInterval` (Core/Search/CatalogIdentity.swift:269)
- `static func otherVersion(_ wantedSong: Song, _ candidate: Song) -> Bool` (Core/Search/CatalogIdentity.swift:284)
- `static func otherEdition(_ wantedAlbum: String?, _ album: String?, editionKey: (String) -> String) -> Bool` (Core/Search/CatalogIdentity.swift:294)
- `static func pick(_ wantedSong: Song, from candidates: [Song]) -> Result?` (Core/Search/CatalogIdentity.swift:334)

### RecordingPick.Result (struct)

Declared: `Core/Search/CatalogIdentity.swift:278`

Used by 7 files: `Backend/Clean/CleanPipeline.swift` 1, `Backend/Modules/ModuleEngine.swift` 2, `Backend/Search/PlaybackResolver.swift` 2, `Backend/Search/SearchService.swift` 4, `Backend/Support/PrivateSymbol.swift` 4, `Backend/Work/Locked.swift` 3, `Views/Lyrics/AttachLyricsSheet.swift` 1

Uses: AlbumArtistTarget, AlbumEditions, ArtistCredit, CatalogMerge, LibraryTwin, SongVideoPairs

- `let index: Int` (Core/Search/CatalogIdentity.swift:279)
- `let ownVersion: Bool` (Core/Search/CatalogIdentity.swift:280)
- `let audios: Int` (Core/Search/CatalogIdentity.swift:281)

### RecordingPick.Song (struct)

Declared: `Core/Search/CatalogIdentity.swift:271`

Used by: not traced (another type has the same name).

Uses: AlbumArtistTarget, AlbumEditions, ArtistCredit, CatalogMerge, LibraryTwin, RecordingPick.Result, SongVideoPairs

- `let title: String` (Core/Search/CatalogIdentity.swift:272)
- `let artist: String` (Core/Search/CatalogIdentity.swift:273)
- `var album: String?` (Core/Search/CatalogIdentity.swift:274)
- `var duration: TimeInterval?` (Core/Search/CatalogIdentity.swift:275)

### SearchLead (enum)

Declared: `Core/Search/SearchLead.swift:3`

Used by 2 files: `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/SearchService.swift` 4

Uses: AddressCheck, CatalogMerge

- `static func same(_ name: String, as query: String) -> Bool` (Core/Search/SearchLead.swift:13)
- `static func shelfAlbums(pages: [[String: Any]]) -> [ShelfAlbum]` (Core/Search/SearchLead.swift:18)
- `static func artistName(songArtists: [String], query: String) -> String?` (Core/Search/SearchLead.swift:44)
- `static func needsAlbum(titles: [String], query: String) -> Bool` (Core/Search/SearchLead.swift:48)
- `static func albumArtist(songs: [(artist: String, album: String)], query: String) -> String?` (Core/Search/SearchLead.swift:52)
- `static func lead<Item>(_ items: [Item], artist: Item?, albums: [Item], query: String, kind: (Item) -> String, title: (Item) -> String, id: (Item) -> String) -> [Item]` (Core/Search/SearchLead.swift:70)

### SearchLead.ShelfAlbum (struct)

Declared: `Core/Search/SearchLead.swift:4`

Used by: no other file.

Uses: AddressCheck, CatalogMerge

- `let id: String` (Core/Search/SearchLead.swift:5)
- `let title: String` (Core/Search/SearchLead.swift:6)
- `let artist: String` (Core/Search/SearchLead.swift:7)
- `let url: URL?` (Core/Search/SearchLead.swift:8)
- `let isExplicit: Bool` (Core/Search/SearchLead.swift:9)
- `let artwork: Any?` (Core/Search/SearchLead.swift:10)

### SearchPullOutcome (enum)

Declared: `Core/Search/SearchSwipeModel.swift:5`

Used by: no other file.

Uses: SearchSwipeKind, SearchSwipeModel, SearchTapGuard, SearchTapGuardBox

Cases: stay, toggleKeyboard

### SearchRepeat (struct)

Declared: `Core/Search/SearchRepeat.swift:3`

Used by 2 files: `Backend/Search/SearchService.swift` 3, `Views/Search/SearchView.swift` 1

- `static let reuseFor: TimeInterval` (Core/Search/SearchRepeat.swift:4)
- `private(set) var shown: String?` (Core/Search/SearchRepeat.swift:6)
- `static func reuses(finished: Bool, age: TimeInterval) -> Bool` (Core/Search/SearchRepeat.swift:8)
- `static func finished(complete: Bool, albums: Bool, spotifyWanted: Bool, spotifyAnswered: Bool) -> Bool` (Core/Search/SearchRepeat.swift:12)
- `mutating func begin(_ query: String) -> Bool` (Core/Search/SearchRepeat.swift:16)
- `mutating func finish(_ query: String, answered: Bool)` (Core/Search/SearchRepeat.swift:22)

### SearchSwipeKind (enum)

Declared: `Core/Search/SearchSwipeModel.swift:3`

Used by: no other file.

Uses: SearchPullOutcome, SearchSwipeModel, SearchTapGuard, SearchTapGuardBox

Cases: tabs, backEdge

### SearchSwipeModel (struct)

Declared: `Core/Search/SearchSwipeModel.swift:7`

Used by 1 files: `Views/Search/SearchView.swift` 6

Uses: SearchPullOutcome, SearchSwipeKind, SearchTapGuard, SearchTapGuardBox

- `static let edgeZone: CGFloat` (Core/Search/SearchSwipeModel.swift:8)
- `private(set) var kind: SearchSwipeKind?` (Core/Search/SearchSwipeModel.swift:10)
- `mutating func classify(startX: CGFloat) -> SearchSwipeKind` (Core/Search/SearchSwipeModel.swift:13)
- `mutating func end()` (Core/Search/SearchSwipeModel.swift:20)
- `static let keyboardPull: CGFloat` (Core/Search/SearchSwipeModel.swift:22)
- `static func pullOutcome(pulled: CGFloat) -> SearchPullOutcome` (Core/Search/SearchSwipeModel.swift:24)
- `static let maxPull: CGFloat` (Core/Search/SearchSwipeModel.swift:29)
- `static func pullOffset(dragged: CGFloat) -> CGFloat` (Core/Search/SearchSwipeModel.swift:31)
- `static func keyboardAfterEdgeSwipe(wasUp: Bool, closed: Bool) -> Bool` (Core/Search/SearchSwipeModel.swift:36)
- `static func edgeCloses(pulled: CGFloat, predicted: CGFloat) -> Bool` (Core/Search/SearchSwipeModel.swift:40)

### SearchTapGuard (struct)

Declared: `Core/Search/SearchSwipeModel.swift:51`

Used by: no other file.

Uses: SearchPullOutcome, SearchSwipeKind, SearchSwipeModel, SearchTapGuardBox

- `static let slop: CGFloat` (Core/Search/SearchSwipeModel.swift:52)
- `mutating func note(touch point: CGPoint, moved: CGFloat)` (Core/Search/SearchSwipeModel.swift:57)
- `func moved(of point: CGPoint) -> CGFloat` (Core/Search/SearchSwipeModel.swift:65)
- `func allows(touch point: CGPoint) -> Bool` (Core/Search/SearchSwipeModel.swift:67)

### SearchTapGuardBox (class)

Declared: `Core/Search/SearchSwipeModel.swift:47`

Used by 1 files: `Views/Search/SearchView.swift` 1

Uses: SearchPullOutcome, SearchSwipeKind, SearchSwipeModel, SearchTapGuard

- `var `guard`` (Core/Search/SearchSwipeModel.swift:48)

### SongVideoPairs (enum)

Declared: `Core/Search/CatalogIdentity.swift:120`

Used by 2 files: `Views/Album/AlbumPresentation.swift` 1, `Views/Album/SongVideoSwitch.swift` 1

Uses: AlbumArtistTarget, AlbumEditions, ArtistCredit, CatalogMerge, LibraryTwin, RecordingPick, RecordingPick.Result

- `static func partners(titles: [String], isVideo: [Bool]) -> [Int: Int]` (Core/Search/CatalogIdentity.swift:121)
- `static func queue(titles: [String], isVideo: [Bool], videoPicked: (Int) -> Bool, tapped: Int?) -> (kept: [Int], tapped: Int?)` (Core/Search/CatalogIdentity.swift:134)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### album (25 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:728`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:321`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:353`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:408`
- LibraryState: `Backend/State/LibraryState.swift:276`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:216`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:348`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:35`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:267`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:409`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:274`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:317`
- ShareText: `Core/Shared/ShareText.swift:6`
- SongShown: `Core/SongState/SongState.swift:34`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### albumArtist (3 types)

- ScrobbleItem: `Core/Models/MusicModels.swift:184`
- SearchLead: `Core/Search/SearchLead.swift:52`
- SongShown: `Core/SongState/SongState.swift:35`

### allows (2 types)

- Lantern: `Backend/Support/Lantern+Device.swift:40`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:67`

### appIcon (2 types)

- CatalogRow: `Core/Search/CatalogRow.swift:16`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:40`

### artist (22 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:58`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:251`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:273`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:7`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- SongShown: `Core/SongState/SongState.swift:33`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### artistID (5 types)

- AlbumTrackList: `Backend/Search/SearchProvider.swift:108`
- CatalogMerge: `Core/Search/CatalogIdentity.swift:24`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:29`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:80`
- OnlineArtist: `Backend/Search/SearchProvider.swift:113`

### artistName (13 types)

- ArtistSongIndex.Song: `Views/Artist/LocalArtistSections.swift:89`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- FileTags: `Core/Library/FileTags.swift:5`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:755`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:74`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:200`
- PlayHistoryStore.ArtistStats: `Backend/Library/PlayHistoryStore.swift:184`
- SearchLead: `Core/Search/SearchLead.swift:44`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

### artists (13 types)

- Album: `Backend/Models/Models.swift:79`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView.swift:1731`
- LibraryListsMemo: `Views/Library/LibraryListsView.swift:56`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:79`
- SocialSample: `Views/Social/SocialSample.swift:198`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Views/Stats/StatsGraph.swift:14`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:509`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:165`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Playback/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Playback/NowPlayingArtwork.swift:92`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:10`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### author (2 types)

- ArtistPhotoRules.CommonsImage: `Core/Search/ArtistPhotoRules.swift:74`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:38`

### bannerURL (2 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:18`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:385`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:113`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:270`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:147`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### cards (5 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:35`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:96`
- ApplePageShelf: `Core/Search/ArtistPage.swift:14`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:78`
- SwipePager: `Views/Shared/SwipePager.swift:24`

### credit (3 types)

- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:11`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:104`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:23`

### distinct (2 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:197`
- ListRowIDs: `Core/Shared/PagerPages.swift:16`

### duration (13 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:293`
- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:30`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:129`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:124`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:275`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:1040`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Views/Stats/StatsGraph.swift:12`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### fileName (5 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:31`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:55`
- StoreKey: `Backend/Store/Cache.swift:4`
- String: `Backend/Store/Cache.swift:8`

### finish (9 types)

- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:211`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:126`

### finished (4 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:42`
- CleanRun: `Core/Clean/CleanRun.swift:114`
- SearchRepeat: `Core/Search/SearchRepeat.swift:12`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:86`

### folded (2 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:10`
- CatalogMerge: `Core/Search/CatalogIdentity.swift:8`

### group (8 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:552`
- PlaySessions: `Core/History/PlaySessions.swift:60`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### groups (7 types)

- AlbumSection: `Backend/Models/Models.swift:146`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`

### index (5 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:84`

### isEmpty (4 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:14`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:57`
- ArtistCredit: `Core/Search/ArtistCredit.swift:26`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:32`

### isExplicit (9 types)

- ApplePageCard: `Core/Search/ArtistPage.swift:8`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:95`
- MediaItem: `Core/Models/MusicModels.swift:36`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:78`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:12`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:9`
- Song: `Backend/Models/Models.swift:46`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:88`

### isFresh (3 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:127`
- SongComment: `Views/NowPlaying/SongComments.swift:16`
- StorePolicy: `Backend/Store/Cache.swift:15`

### kept (3 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:49`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:241`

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

### keys (5 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:11`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:23`
- ArtistCredit: `Core/Search/ArtistCredit.swift:5`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:5`
- FileDefaults: `Backend/Settings/FileDefaults.swift:61`

### kind (13 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:29`
- AppDataRegistry.Change: `Backend/Store/AppDataRegistry.swift:23`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:41`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:90`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### lead (2 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:24`
- SearchLead: `Core/Search/SearchLead.swift:70`

### lengthSlack (2 types)

- CleanPrintCompare: `Core/Clean/CleanPrint.swift:61`
- RecordingPick: `Core/Search/CatalogIdentity.swift:269`

### matches (4 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:181`
- LibraryTwin: `Core/Search/CatalogIdentity.swift:220`
- LyricSearchIndex: `Core/Lyrics/LyricMatch.swift:31`

### members (2 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:178`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:50`

### moved (7 types)

- ClipHold: `Core/Shared/ClipHold.swift:30`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:236`
- LibraryScanner.AlbumArchive: `Backend/Library/LibraryScanner.swift:105`
- OperationSummary: `Core/History/HistoryModels.swift:83`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:6`
- ScreenLaunch: `Debug/ScreenLaunch.swift:71`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:65`

### names (6 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- SavedFolder: `Backend/Store/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### note (6 types)

- Activity: `Backend/Support/WorkActivity.swift:136`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:115`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`

### number (3 types)

- CatalogRow: `Core/Search/CatalogRow.swift:9`
- Song: `Backend/Models/Models.swift:8`
- SongShown: `Core/SongState/SongState.swift:37`

### origin (6 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:24`
- ImageResult: `Backend/Store/ImageStore.swift:80`
- ListeningSession: `Core/History/ListeningSession.swift:34`
- PlayerSnapshot: `Core/History/ListeningSession.swift:95`
- SessionHeader: `Core/History/ListeningSession.swift:58`
- SessionRecorder: `Backend/History/SessionRecorder.swift:128`

### photo (3 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:138`, `Core/Search/ArtistPhotoRules.swift:143`, `Core/Search/ArtistPhotoRules.swift:148`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:29`
- TrackerArtistPhotos: `Views/Trackers/TrackerArtistPhotos.swift:6`

### pick (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:140`
- RecordingPick: `Core/Search/CatalogIdentity.swift:334`
- SocialSongFind: `Core/Create/SocialSongFind.swift:59`
- SongCover: `Core/Artwork/SongCover.swift:47`
- TrackerArtistMatch: `Backend/Tracker/TrackerArtistMatch.swift:7`

### queue (11 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:252`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:96`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Work/Work.swift:26`

### resolve (4 types)

- AlbumArtistTarget: `Core/Search/CatalogIdentity.swift:111`
- AlbumLookup: `Core/Library/AlbumLookup.swift:4`
- LibraryState: `Backend/State/LibraryState.swift:272`
- LockScreenSlot: `Backend/Artwork/LockScreenSlot.swift:7`

### rulesVersion (2 types)

- RecordingPick: `Core/Search/CatalogIdentity.swift:268`
- SilenceTrimmer: `Backend/AudioFiles/SilenceTrimmer.swift:6`

### same (2 types)

- PictureAddress: `Core/Artwork/PictureAddress.swift:4`
- SearchLead: `Core/Search/SearchLead.swift:13`

### shelfAlbums (2 types)

- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:190`
- SearchLead: `Core/Search/SearchLead.swift:18`

### shouldSave (2 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:132`
- StorePolicy: `Backend/Store/Cache.swift:16`

### shown (22 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:73`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:374`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- Covers: `Backend/Artwork/Covers.swift:16`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HistoryPreview: `Core/History/HistoryPreview.swift:4`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Store/ImageStore.swift:70`
- LibrarySongRow: `Views/Library/LibraryHome.swift:482`
- LibraryState: `Backend/State/LibraryStateShown.swift:4`, `Backend/State/LibraryStateShown.swift:8`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:248`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- SongRow: `Views/Album/AlbumSongRow.swift:10`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### storeID (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:496`
- ApplePageCard: `Core/Search/ArtistPage.swift:9`
- ImportedSong: `Core/Import/LibraryImportFile.swift:7`

### subtitle (18 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:516`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:86`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:239`
- ContentView: `App/ContentView.swift:540`
- GridTile: `Views/Shared/StatsLook.swift:155`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:8`
- MCUIFrame.Track: `Views/MCUIHost/MCUIFrame.swift:8`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:87`
- OnlineArtist: `Backend/Search/SearchProvider.swift:116`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:8`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:9`
- SettingsArtRow: `Views/Settings/SettingRow.swift:54`
- SettingsSongRow: `Views/Settings/SettingRow.swift:23`
- SocialPageTitle: `Views/Social/SocialProfile.swift:654`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:19`

### template (2 types)

- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:10`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:153`, `Core/Search/ArtistPhotoRules.swift:158`

### whole (2 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:6`
- SongLength: `Core/Shared/SongLength.swift:16`
