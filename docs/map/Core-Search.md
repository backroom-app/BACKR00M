# Core-Search

Folder `Backroom/Core/Search`: 12 files, 31 types, 158 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Support (1).

Its types are used from: Backend-Search (31), Views-Artist (9), Views-Album (7), Backend-Playback (5), Backend-Library (4), Views-Search (4), Backend-Albums (3), Backend-Modules (3), Core-Import (2), Backend-Clean (1), Backend-History (1), Backend-Import (1), Backend-Tracker (1), Core-Artist (1), Core-Create (1), Core-NowPlaying (1), Views-Lyrics (1).

## Files

- `Core/Search/AlbumFactsRules.swift`: AlbumFactsRules
- `Core/Search/ArtistCredit.swift`: ArtistCredit
- `Core/Search/ArtistPage.swift`: AppleArtistPage, AppleArtistPage (extension), ApplePageCard, ApplePageShelf
- `Core/Search/ArtistPhotoRules.swift`: ArtistPhotoFind, ArtistPhotoKind, ArtistPhotoRules, ArtistPhotoRules.CommonsImage
- `Core/Search/CatalogIdentity.swift`: AlbumArtistTarget, AlbumEditions, CatalogMerge, LibraryTwin, LibraryTwin.Song, RecordingPick, RecordingPick.Result, RecordingPick.Song, SongVideoPairs
- `Core/Search/CatalogRow.swift`: CatalogRow
- `Core/Search/DescriptionSource.swift`: DescriptionSource, WikipediaText
- `Core/Search/DescriptionText.swift`: DescriptionText
- `Core/Search/HTMLText.swift`: HTMLText
- `Core/Search/SearchLead.swift`: SearchLead, SearchLead.ShelfAlbum
- `Core/Search/SearchRepeat.swift`: SearchRepeat
- `Core/Search/SearchSwipeModel.swift`: SearchPullOutcome, SearchSwipeKind, SearchSwipeModel, SearchTapGuard, SearchTapGuardBox

## Types

### AlbumArtistTarget (enum)

Declared: `Core/Search/CatalogIdentity.swift:106`

Used by 3 files: `Views/Album/AlbumDetailView+Artists.swift` 1, `Views/Album/AlbumDetailView.swift` 2, `Views/Album/OnlineAlbumView.swift` 1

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

Used by 6 files: `Backend/Search/CatalogProviders.swift` 3, `Views/Artist/AppleSeeAllViews.swift` 4, `Views/Artist/OnlineArtistView+Albums.swift` 4, `Views/Artist/OnlineArtistView+Similar.swift` 2, `Views/Artist/OnlineArtistView+Videos.swift` 2, `Views/Artist/OnlineArtistView.swift` 8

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

Used by 22 files: `Backend/Albums/AlbumVersions.swift` 2, `Backend/Import/LibraryImporter.swift` 3, `Backend/Library/MediaLibrary.swift` 1, `Backend/Playback/PlaybackCoordinator+Engine.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Backend/Playback/StartPlayback.swift` 1, `Backend/Search/AppleSearchRanking.swift` 3, `Backend/Search/ArtistAlbumIndex.swift` 2, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/CatalogProviders.swift` 1, `Backend/Search/DescriptionLookup.swift` 2, `Backend/Search/SearchProvider.swift` 1, `Backend/Search/SearchService.swift` 12, `Backend/Search/SpotifyClient.swift` 1, `Backend/Tracker/TrackerArtistMatch.swift` 1, `Core/Artist/ArtistReleaseList.swift` 1, `Core/Create/SocialSongFind.swift` 2, `Core/Import/LibraryImportFile.swift` 2, `Core/NowPlaying/TallCoverKey.swift` 3, `Core/Search/SearchLead.swift` 1, `Views/Album/OnlineAlbumView.swift` 1, `Views/Artist/OnlineArtistView.swift` 1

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

### DescriptionSource (enum)

Declared: `Core/Search/DescriptionSource.swift:15`

Used by 2 files: `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Search/DescriptionLookup.swift` 3

Uses: WikipediaText

- `static let missStays: TimeInterval` (Core/Search/DescriptionSource.swift:16)
- `static let foundStays: TimeInterval` (Core/Search/DescriptionSource.swift:17)
- `static func isFresh(found: Bool, age: TimeInterval) -> Bool` (Core/Search/DescriptionSource.swift:19)
- `static func note(wikipedia: WikipediaText?) -> String?` (Core/Search/DescriptionSource.swift:23)
- `static func moduleText(_ reply: [String: Any]?) -> WikipediaText?` (Core/Search/DescriptionSource.swift:38)

### DescriptionText (enum)

Declared: `Core/Search/DescriptionText.swift:3`

Used by 4 files: `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/CatalogProviders.swift` 2, `Views/Album/AlbumDetailPieces.swift` 1, `Views/Artist/OnlineArtistView.swift` 1

Uses: HTMLText

- `static func markdown(fromHTML html: String) -> String` (Core/Search/DescriptionText.swift:6)
- `static func hasTags(_ text: String) -> Bool` (Core/Search/DescriptionText.swift:16)
- `static func shown(_ text: String?) -> String?` (Core/Search/DescriptionText.swift:20)
- `static func about(apple: String?, wikipedia: String?) -> String?` (Core/Search/DescriptionText.swift:26)

### HTMLText (enum)

Declared: `Core/Search/HTMLText.swift:3`

Used by 3 files: `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/CatalogProviders.swift` 7, `Core/Search/DescriptionText.swift` 1

- `static func plain(_ fragment: String) -> String` (Core/Search/HTMLText.swift:8)
- `static func strippingTags(_ fragment: String) -> String` (Core/Search/HTMLText.swift:12)
- `static func decodingEntities(_ text: String) -> String` (Core/Search/HTMLText.swift:20)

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

Used by 3 files: `Backend/Albums/AlbumVersions.swift` 3, `Backend/Playback/PreloadStore.swift` 1, `Backend/Search/PlaybackResolver.swift` 9

Uses: AlbumArtistTarget, AlbumEditions, ArtistCredit, CatalogMerge, LibraryTwin, SongVideoPairs

- `static let rulesVersion` (Core/Search/CatalogIdentity.swift:268)
- `static let lengthSlack: TimeInterval` (Core/Search/CatalogIdentity.swift:269)
- `static func otherVersion(_ wantedSong: Song, _ candidate: Song) -> Bool` (Core/Search/CatalogIdentity.swift:284)
- `static func otherEdition(_ wantedAlbum: String?, _ album: String?, editionKey: (String) -> String) -> Bool` (Core/Search/CatalogIdentity.swift:294)
- `static func pick(_ wantedSong: Song, from candidates: [Song]) -> Result?` (Core/Search/CatalogIdentity.swift:334)

### RecordingPick.Result (struct)

Declared: `Core/Search/CatalogIdentity.swift:278`

Used by 6 files: `Backend/Clean/CleanPipeline.swift` 1, `Backend/History/RoadPacks.swift` 5, `Backend/Modules/ModuleEngine.swift` 2, `Backend/Search/PlaybackResolver.swift` 2, `Backend/Search/SearchService.swift` 4, `Views/Lyrics/AttachLyricsSheet.swift` 1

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

Used by 2 files: `Views/Search/SearchView+PullToClose.swift` 5, `Views/Search/SearchView.swift` 1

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

### WikipediaText (struct)

Declared: `Core/Search/DescriptionSource.swift:3`

Used by 2 files: `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Search/DescriptionLookup.swift` 1

Uses: DescriptionSource

- `var text: String` (Core/Search/DescriptionSource.swift:4)
- `var title: String` (Core/Search/DescriptionSource.swift:5)
- `var link: URL?` (Core/Search/DescriptionSource.swift:7)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### albumArtist (3 types)

- ScrobbleItem: `Core/Models/MusicModels.swift:184`
- SearchLead: `Core/Search/SearchLead.swift:52`
- SongShown: `Core/SongState/SongState.swift:35`

### allows (4 types)

- Lantern: `Backend/Support/Lantern+Device.swift:49`
- LanternAsk: `Core/Support/LanternOffer.swift:59`
- ModuleHosts: `Core/Modules/ModuleHosts.swift:45`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:67`

### appIcon (2 types)

- CatalogRow: `Core/Search/CatalogRow.swift:16`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:40`

### artistID (5 types)

- AlbumTrackList: `Backend/Search/SearchProvider.swift:93`
- CatalogMerge: `Core/Search/CatalogIdentity.swift:24`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:29`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:65`
- OnlineArtist: `Backend/Search/SearchProvider.swift:98`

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

### artists (16 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView+Footer.swift:28`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:93`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:98`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:162`
- SocialSample: `Views/Social/SocialSample.swift:221`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:239`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:31`

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:508`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:165`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:92`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:10`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### author (2 types)

- ArtistPhotoRules.CommonsImage: `Core/Search/ArtistPhotoRules.swift:74`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:38`

### bannerURL (3 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:18`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:24`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:405`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:65`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:249`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:141`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### cards (5 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:35`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:98`
- ApplePageShelf: `Core/Search/ArtistPage.swift:14`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:78`
- SwipePager: `Views/Shared/SwipePager.swift:24`

### credit (4 types)

- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:11`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:104`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:24`
- RoadPacks: `Backend/History/RoadPacks.swift:32`

### distinct (2 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:197`
- ListRowIDs: `Core/Shared/PagerPages.swift:16`

### duration (13 types)

- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:31`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:145`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:8`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:76`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:316`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### fileName (5 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:31`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:55`
- StoreKey: `Backend/Store/Cache.swift:4`
- String: `Backend/Store/Cache.swift:8`

### finish (10 types)

- BoundedIntake: `Core/Shared/BoundedIntake.swift:54`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- CommentOutbox: `Core/Comments/CommentWire.swift:258`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:145`

### finished (4 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:42`
- CleanRun: `Core/Clean/CleanRun.swift:114`
- SearchRepeat: `Core/Search/SearchRepeat.swift:12`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:87`

### folded (2 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:10`
- CatalogMerge: `Core/Search/CatalogIdentity.swift:8`

### foundStays (2 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:16`
- DescriptionSource: `Core/Search/DescriptionSource.swift:17`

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

### groups (8 types)

- AlbumSection: `Backend/Models/Models.swift:147`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:87`

### index (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:68`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:70`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:103`

### isEmpty (5 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:14`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:57`
- ArtistCredit: `Core/Search/ArtistCredit.swift:26`
- PlayHistory: `Backend/History/PlayHistory.swift:25`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:32`

### isExplicit (8 types)

- ApplePageCard: `Core/Search/ArtistPage.swift:8`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:95`
- MediaItem: `Core/Models/MusicModels.swift:36`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:63`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:12`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:9`
- Song: `Backend/Models/Models.swift:46`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:88`

### isFresh (4 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:127`
- DescriptionSource: `Core/Search/DescriptionSource.swift:19`
- SongComment: `Views/NowPlaying/SongComments.swift:16`
- StorePolicy: `Backend/Store/Cache.swift:15`

### kept (4 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:49`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:235`
- NetworkLedger: `Core/History/NetworkLedger.swift:20`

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

### lead (2 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:24`
- SearchLead: `Core/Search/SearchLead.swift:70`

### lengthSlack (2 types)

- CleanPrintCompare: `Core/Clean/CleanPrint.swift:61`
- RecordingPick: `Core/Search/CatalogIdentity.swift:269`

### link (13 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:31`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:98`
- CommentsService: `Backend/Comments/CommentsService.swift:34`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:6`
- LegalDoc: `Views/Settings/LegalView.swift:18`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:153`
- Palette: `Views/Shared/Theme.swift:5`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:182`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:71`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongComments: `Views/NowPlaying/SongComments.swift:378`
- WikipediaText: `Core/Search/DescriptionSource.swift:7`

### matches (5 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:181`
- LibraryTwin: `Core/Search/CatalogIdentity.swift:220`
- LyricSearchIndex: `Core/Lyrics/LyricMatch.swift:31`
- SettingsSearch: `Views/Settings/BackendSettingsView.swift:554`

### members (2 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:178`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:50`

### moved (7 types)

- ClipHold: `Core/Shared/ClipHold.swift:30`
- LibraryArchive: `Core/Library/LibraryArchive.swift:4`
- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:236`
- OperationSummary: `Core/History/HistoryModels.swift:83`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:6`
- ScreenLaunch: `Debug/ScreenLaunch.swift:71`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:65`

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### note (8 types)

- Activity: `Backend/Support/WorkActivity.swift:88`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:111`
- DescriptionSource: `Core/Search/DescriptionSource.swift:23`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`
- WebImportSite: `Core/Import/LibraryImportFile.swift:47`

### number (3 types)

- CatalogRow: `Core/Search/CatalogRow.swift:9`
- Song: `Backend/Models/Models.swift:8`
- SongShown: `Core/SongState/SongState.swift:37`

### origin (6 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:24`
- ImageResult: `Backend/Artwork/ImageStore.swift:81`
- ListeningSession: `Core/History/ListeningSession.swift:34`
- PlayerSnapshot: `Core/History/ListeningSession.swift:95`
- SessionHeader: `Core/History/ListeningSession.swift:58`
- SessionRecorder: `Backend/History/SessionRecorder.swift:141`

### photo (3 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:138`, `Core/Search/ArtistPhotoRules.swift:143`, `Core/Search/ArtistPhotoRules.swift:148`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:30`
- TrackerArtistPhotos: `Views/Trackers/TrackerArtistPhotos.swift:6`

### pick (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:140`
- RecordingPick: `Core/Search/CatalogIdentity.swift:334`
- SocialSongFind: `Core/Create/SocialSongFind.swift:59`
- SongCover: `Core/Artwork/SongCover.swift:47`
- TrackerArtistMatch: `Backend/Tracker/TrackerArtistMatch.swift:7`

### plain (4 types)

- AccountEmail: `Core/Create/AccountForm.swift:13`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:63`
- HTMLText: `Core/Search/HTMLText.swift:8`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:308`

### pullOffset (2 types)

- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:31`
- SearchView: `Views/Search/SearchView.swift:64`

### queue (12 types)

- BackdropRenderer: `Views/NowPlaying/BackdropEngine.swift:54`
- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:30`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:39`
- LibraryState: `Backend/State/LibraryState.swift:247`
- ListeningSession: `Core/History/ListeningSession.swift:35`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:97`
- PlayerSnapshot: `Core/History/ListeningSession.swift:88`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:5`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:18`
- SongVideoPairs: `Core/Search/CatalogIdentity.swift:134`
- StreamAssetLoader: `Backend/Playback/StreamAssetLoader.swift:25`
- Work.Lane: `Backend/Work/Work.swift:27`

### resolve (5 types)

- AlbumArtistTarget: `Core/Search/CatalogIdentity.swift:111`
- AlbumLookup: `Core/Library/AlbumLookup.swift:4`
- LibraryState: `Backend/State/LibraryState.swift:273`
- LockScreenSlot: `Backend/Artwork/LockScreenSlot.swift:7`
- PlanState: `Core/Support/PlanState.swift:64`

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

### storeID (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:495`
- ApplePageCard: `Core/Search/ArtistPage.swift:9`
- ImportedSong: `Core/Import/LibraryImportFile.swift:7`

### subtitle (18 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:515`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:86`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ContentView: `App/ContentView.swift:556`
- GridTile: `Views/Shared/StatsLook.swift:157`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:8`
- MCUIFrame.Track: `Views/MCUIHost/MCUIFrame.swift:8`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:72`
- OnlineArtist: `Backend/Search/SearchProvider.swift:101`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:8`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:9`
- SettingsArtRow: `Views/Settings/SettingRow.swift:54`
- SettingsSongRow: `Views/Settings/SettingRow.swift:23`
- SocialPageTitle: `Views/Social/SocialProfile.swift:691`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:19`

### template (2 types)

- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:10`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:153`, `Core/Search/ArtistPhotoRules.swift:158`

### whole (2 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:6`
- SongLength: `Core/Shared/SongLength.swift:16`
