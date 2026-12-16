# Backend-Search

Folder `Backroom/Backend/Search`: 18 files, 48 types, 304 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Search (31), Backend-Store (18), Backend-Modules (10), Backend-Work (8), Core-Models (8), Core-Support (7), Backend-Artwork (5), Core-Shared (5), Backend-Library (4), Core-Import (4), Backend-Support (3), Backend-History (2), Backend-SavedData (2), Backend-Settings (2), Core-Library (2), Core-Playback (2), Backend-Playback (1), Backend-State (1), Core-History (1), Core-Modules (1), Debug (1), Views-Trackers (1).

Its types are used from: Views-Artist (22), Views-Search (21), Views-Album (19), Views-Settings (13), Views-Library (10), Debug (9), Backend-Playback (5), Views-History (5), Views-Social (5), Backend-Artwork (4), Views-NowPlaying (4), App (2), Views-Create (2), Views-Shared (2), Backend-Create (1), Backend-Import (1), Backend-Library (1), Views-Lyrics (1).

## Files

- `Backend/Search/AlbumFactsStore.swift`: AlbumFactsStore
- `Backend/Search/ApplePlaylist.swift`: ApplePlaylist, ApplePlaylistStore, OnlinePlaylist
- `Backend/Search/AppleSearchRanking.swift`: AppleSearchRanking, AppleSearchRanking.CatalogItem, AppleSearchRanking.Order, AppleSearchRanking.Order.Positions, AppleSearchRanking.Snapshot
- `Backend/Search/AppleSearchSuggestions.swift`: AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts
- `Backend/Search/AppleStoreLookup.swift`: AppleStoreLookup
- `Backend/Search/AppleStorefront.swift`: AppleStorefront
- `Backend/Search/ArtistAlbumIndex.swift`: ArtistAlbumIndex
- `Backend/Search/ArtistPhotos.swift`: ArtistPhotos
- `Backend/Search/CatalogMerge.swift`: CatalogMerge (extension), CatalogMerge.Merged
- `Backend/Search/CatalogProviders.swift`: AppleArtistPageFetch, Dictionary (extension), ITunesProvider, ITunesProvider.Endpoint, MusicVideoPlayer
- `Backend/Search/DescriptionLookup.swift`: DescriptionLookup, WikipediaFind
- `Backend/Search/PlaybackResolver.swift`: PlaybackResolver, PlaybackResolver.ResolveError
- `Backend/Search/RecentSearches.swift`: RecentSearches
- `Backend/Search/SavedMatches.swift`: SavedMatches
- `Backend/Search/SearchProvider.swift`: AlbumTrackList, ArtistLogo, AudioQuality, MediaItem (extension), OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, URLComponents (extension)
- `Backend/Search/SearchService.swift`: ArtistPageLink, SearchService, SearchService.ArtistContent, SearchService.SearchRow, SearchService.SearchSnapshot, SearchService.Section
- `Backend/Search/SpotifyClient.swift`: SpotifyClient
- `Backend/Search/SpotifySettings.swift`: SpotifySettings, SpotifySettings.Keys

## Types

### AlbumFactsStore (enum)

Declared: `Backend/Search/AlbumFactsStore.swift:5`

Used by 8 files: `App/BackroomApp.swift` 1, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Library/PlaylistStore.swift` 1, `Backend/Playback/PlaybackCoordinator+QueueEdits.swift` 3, `Backend/Playback/PlaybackCoordinator.swift` 2, `Views/Album/LocalAlbumView.swift` 2, `Views/Album/OnlineAlbumView.swift` 3, `Views/Library/LibraryHome.swift` 1

Uses: AddressCheck, AlbumFactsRules, AnimatedArtworkService, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, CacheMisses, Covers, DatabaseStore, DatabaseStore.TagOverride, FileDefaults, LibraryState, LocalAlbum, MediaItem, PlayArt, SavedFile, SavedMoveLog, Work

- `nonisolated static let file` (Backend/Search/AlbumFactsStore.swift:9)
- `nonisolated static func all() -> Saved` (Backend/Search/AlbumFactsStore.swift:12)
- `nonisolated static func moveFromSettings(file: SavedFile<Saved> = AlbumFactsStore.file, defaults: FileDefaults = .shared)` (Backend/Search/AlbumFactsStore.swift:17)
- `static func facts(title: String, artist: String) -> AppleSearchSuggestions.AlbumFacts?` (Backend/Search/AlbumFactsStore.swift:38)
- `static func needsFetch(title: String, artist: String) -> Bool` (Backend/Search/AlbumFactsStore.swift:44)
- `static func save(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String)` (Backend/Search/AlbumFactsStore.swift:49)
- `static func coverMissing(_ facts: AppleSearchSuggestions.AlbumFacts, saved: (String) -> URL?) -> Bool` (Backend/Search/AlbumFactsStore.swift:61)
- `static func hasOwnCover(_ item: MediaItem) -> Bool` (Backend/Search/AlbumFactsStore.swift:89)
- `static func hasOwnCover(override: DatabaseStore.TagOverride?) -> Bool` (Backend/Search/AlbumFactsStore.swift:93)
- `static func resolved(_ item: MediaItem) -> MediaItem` (Backend/Search/AlbumFactsStore.swift:102)
- `static func resolved(_ items: [MediaItem]) -> [MediaItem]` (Backend/Search/AlbumFactsStore.swift:106)
- `static func applyArtwork(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) async` (Backend/Search/AlbumFactsStore.swift:116)
- `static func catalogTrackID(of album: LocalAlbum) -> String?` (Backend/Search/AlbumFactsStore.swift:120)
- `static func fetch(for album: LocalAlbum) async -> AppleSearchSuggestions.AlbumFacts?` (Backend/Search/AlbumFactsStore.swift:127)
- `static func fillCover(of album: LocalAlbum) async` (Backend/Search/AlbumFactsStore.swift:144)

### AlbumTrackList (struct)

Declared: `Backend/Search/SearchProvider.swift:91`

Used by 2 files: `Backend/Search/CatalogProviders.swift` 2, `Backend/Search/SearchService.swift` 2

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, Work

- `var tracks: [MediaItem]` (Backend/Search/SearchProvider.swift:92)
- `var artistID: String?` (Backend/Search/SearchProvider.swift:93)

### AppleArtistPageFetch (enum)

Declared: `Backend/Search/CatalogProviders.swift:190`

Used by 2 files: `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/SearchService.swift` 1

Uses: AddressCheck, AlbumTrackList, AppleArtistPage, ApplePageCard, ApplePageShelf, AppleSearchRanking, AppleSearchSuggestions, AppleStorefront, CatalogMerge, DescriptionText, HTMLText, ITunesProvider, ITunesProvider.Endpoint, MediaItem, ModuleRegistry, MusicVideoPlayer, OnlineAlbum, OnlineVideo, SearchError, SearchHTTP, SearchProvider, SearchProviderID, StartPlayback

- `static func html(artistID: String) async -> String?` (Backend/Search/CatalogProviders.swift:191)
- `static func fetch(artistID: String, artistName: String, parsed: (AppleArtistPage) -> Void) async -> (page: AppleArtistPage, scraped: Bool)` (Backend/Search/CatalogProviders.swift:197)
- `static func motion(in html: String) -> (video: URL?, poster: URL?)` (Backend/Search/CatalogProviders.swift:251)
- `static func motionVideoURL(_ object: Substring) -> URL?` (Backend/Search/CatalogProviders.swift:256)
- `static func motionPoster(_ object: Substring) -> URL?` (Backend/Search/CatalogProviders.swift:263)
- `static func headerBackdrop(_ html: String) -> URL?` (Backend/Search/CatalogProviders.swift:280)
- `static func filled(_ raw: Any?, width: Int, height: Int) -> URL?` (Backend/Search/CatalogProviders.swift:295)
- `static func parseArtistLogo(_ html: String) -> (template: URL?, height: Int?)` (Backend/Search/CatalogProviders.swift:301)
- `static func parseBio(_ html: String) -> String?` (Backend/Search/CatalogProviders.swift:307)
- `static func parseGenres(_ html: String) -> [String]` (Backend/Search/CatalogProviders.swift:314)
- `static func jsonValue(after key: String, in html: String) -> Any?` (Backend/Search/CatalogProviders.swift:318)
- `static func jsonText(after key: String, in html: String) -> Substring?` (Backend/Search/CatalogProviders.swift:323)
- `static func headings(in html: String) -> [Heading]` (Backend/Search/CatalogProviders.swift:364)
- `static func parseShelves(_ html: String) -> [ApplePageShelf]` (Backend/Search/CatalogProviders.swift:378)
- `static func parseShelves(_ html: String, heads: [Heading]) -> [ApplePageShelf]` (Backend/Search/CatalogProviders.swift:382)
- `static func topSongsSegment(_ html: String, heads: [Heading]) -> String` (Backend/Search/CatalogProviders.swift:398)
- `static func parseTopSongs(_ page: String) -> [String]` (Backend/Search/CatalogProviders.swift:404)
- `static func parseTopSongs(_ page: String, heads: [Heading]) -> [String]` (Backend/Search/CatalogProviders.swift:408)
- `static func parseCards(_ seg: String) -> [ApplePageCard]` (Backend/Search/CatalogProviders.swift:431)
- `static func cardStarts(in seg: String) -> [String.Index]` (Backend/Search/CatalogProviders.swift:484)
- `static func cardSlice(at index: String.Index, starts: [String.Index], in seg: String) -> Substring` (Backend/Search/CatalogProviders.swift:489)
- `static func storeID(from href: String) -> String?` (Backend/Search/CatalogProviders.swift:495)
- `static func artwork(near window: String) -> URL?` (Backend/Search/CatalogProviders.swift:508)
- `static func subtitle(near window: String) -> String?` (Backend/Search/CatalogProviders.swift:515)
- `static func firstMatch(_ s: String, start: String, end: String) -> String?` (Backend/Search/CatalogProviders.swift:527)

### ApplePlaylist (struct)

Declared: `Backend/Search/ApplePlaylist.swift:15`

Used by 1 files: `Views/Library/OnlinePlaylistView.swift` 1

Uses: ApplePlaylistStore, AppleSearchRanking, AppleStoreLookup, AppleStorefront, MediaItem, ModuleRegistry, OnlinePlaylist, Store, StorePolicy, Work

- `let id: String` (Backend/Search/ApplePlaylist.swift:16)
- `var title: String?` (Backend/Search/ApplePlaylist.swift:17)
- `var curator: String?` (Backend/Search/ApplePlaylist.swift:18)
- `var artworkURL: URL?` (Backend/Search/ApplePlaylist.swift:19)
- `var url: URL?` (Backend/Search/ApplePlaylist.swift:20)
- `var trackIDs: [String]` (Backend/Search/ApplePlaylist.swift:21)

### ApplePlaylistStore (class)

Declared: `Backend/Search/ApplePlaylist.swift:25`

Used by 1 files: `Views/Library/OnlinePlaylistView.swift` 3

Uses: ApplePlaylist, AppleSearchRanking, AppleStoreLookup, AppleStorefront, MediaItem, ModuleRegistry, OnlinePlaylist, Store, StorePolicy, Work

- `static let shared` (Backend/Search/ApplePlaylist.swift:26)
- `func playlist(id: String, url: URL?) async -> ApplePlaylist?` (Backend/Search/ApplePlaylist.swift:39)
- `func tracks(for playlist: ApplePlaylist) async -> [MediaItem]` (Backend/Search/ApplePlaylist.swift:53)
- `nonisolated static func pageURL(id: String) -> URL?` (Backend/Search/ApplePlaylist.swift:57)
- `nonisolated static func parse(_ html: String, id: String) -> ApplePlaylist?` (Backend/Search/ApplePlaylist.swift:76)

### AppleSearchRanking (class)

Declared: `Backend/Search/AppleSearchRanking.swift:6`

Used by 6 files: `Backend/Search/ApplePlaylist.swift` 2, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/CatalogProviders.swift` 2, `Backend/Search/SearchService.swift` 21, `Views/Search/SearchView+Open.swift` 3

Uses: AddressCheck, AppleStorefront, CatalogMerge, ModuleRegistry, SearchHTTP, SearchLead, Store, StorePolicy, Work

- `static let shared` (Backend/Search/AppleSearchRanking.swift:7)
- `func snapshot(for query: String) async -> Snapshot` (Backend/Search/AppleSearchRanking.swift:72)
- `nonisolated static let listKinds: Set<String>` (Backend/Search/AppleSearchRanking.swift:98)
- `nonisolated static func catalogItems(in html: String) -> [CatalogItem]` (Backend/Search/AppleSearchRanking.swift:135)
- `nonisolated static func catalogItems(pages: [[String: Any]]) -> [CatalogItem]` (Backend/Search/AppleSearchRanking.swift:139)
- `nonisolated static func artwork(from raw: Any?) -> URL?` (Backend/Search/AppleSearchRanking.swift:165)
- `nonisolated static func snapshot(in html: String) -> Snapshot` (Backend/Search/AppleSearchRanking.swift:184)
- `nonisolated static func shelfAlbums(pages: [[String: Any]]) -> [CatalogItem]` (Backend/Search/AppleSearchRanking.swift:190)
- `nonisolated static func parse(_ html: String) -> Order?` (Backend/Search/AppleSearchRanking.swift:203)
- `nonisolated static func parse(pages: [[String: Any]]) -> Order?` (Backend/Search/AppleSearchRanking.swift:207)
- `nonisolated static func artist(from subtitle: String?) -> String` (Backend/Search/AppleSearchRanking.swift:251)
- `nonisolated static func ogImage(in html: String) -> String?` (Backend/Search/AppleSearchRanking.swift:262)
- `nonisolated static func pageData(in html: String) -> [[String: Any]]` (Backend/Search/AppleSearchRanking.swift:268)

### AppleSearchRanking.CatalogItem (struct)

Declared: `Backend/Search/AppleSearchRanking.swift:82`

Used by 2 files: `Backend/Search/SearchService.swift` 13, `Views/Search/SearchView+Open.swift` 2

Uses: AddressCheck, AppleSearchRanking.Order.Positions, AppleStorefront, CatalogMerge, ModuleRegistry, SearchHTTP, SearchLead, Store, StorePolicy, Work

- `let kind: String` (Backend/Search/AppleSearchRanking.swift:83)
- `let id: String` (Backend/Search/AppleSearchRanking.swift:84)
- `let title: String` (Backend/Search/AppleSearchRanking.swift:85)
- `let subtitle: String` (Backend/Search/AppleSearchRanking.swift:86)
- `let artworkURL: URL?` (Backend/Search/AppleSearchRanking.swift:87)
- `let url: URL?` (Backend/Search/AppleSearchRanking.swift:88)
- `let key: String` (Backend/Search/AppleSearchRanking.swift:89)
- `let isExplicit: Bool` (Backend/Search/AppleSearchRanking.swift:95)

### AppleSearchRanking.Order (struct)

Declared: `Backend/Search/AppleSearchRanking.swift:9`

Used by: not traced (another type has the same name).

Uses: AddressCheck, AppleSearchRanking.CatalogItem, AppleStorefront, CatalogMerge, ModuleRegistry, SearchHTTP, SearchLead, Store, StorePolicy, Work

- `var appleIDs: [String]` (Backend/Search/AppleSearchRanking.swift:10)
- `var keys: [String]` (Backend/Search/AppleSearchRanking.swift:11)
- `var fromSpotify: Bool?` (Backend/Search/AppleSearchRanking.swift:12)
- `var isEmpty: Bool` (Backend/Search/AppleSearchRanking.swift:14)
- `var spotifyWins: Bool` (Backend/Search/AppleSearchRanking.swift:15)
- `func preferring(_ other: [String]) -> Order` (Backend/Search/AppleSearchRanking.swift:17)
- `var positions: Positions` (Backend/Search/AppleSearchRanking.swift:37)
- `func position(appleID: String?, key: String) -> Int?` (Backend/Search/AppleSearchRanking.swift:41)

### AppleSearchRanking.Order.Positions (struct)

Declared: `Backend/Search/AppleSearchRanking.swift:21`

Used by: no other file.

Uses: AddressCheck, AppleSearchRanking.CatalogItem, AppleStorefront, CatalogMerge, ModuleRegistry, SearchHTTP, SearchLead, Store, StorePolicy, Work

- `let ids: [String: Int]` (Backend/Search/AppleSearchRanking.swift:22)
- `let keys: [String: Int]` (Backend/Search/AppleSearchRanking.swift:23)
- `func position(appleID: String?, key: String) -> Int?` (Backend/Search/AppleSearchRanking.swift:25)

### AppleSearchRanking.Snapshot (struct)

Declared: `Backend/Search/AppleSearchRanking.swift:52`

Used by: not traced (another type has the same name).

Uses: AddressCheck, AppleSearchRanking.CatalogItem, AppleSearchRanking.Order.Positions, AppleStorefront, CatalogMerge, ModuleRegistry, SearchHTTP, SearchLead, Store, StorePolicy, Work

- `let order: Order` (Backend/Search/AppleSearchRanking.swift:53)
- `let items: [CatalogItem]` (Backend/Search/AppleSearchRanking.swift:54)
- `var shelf: [CatalogItem]` (Backend/Search/AppleSearchRanking.swift:55)
- `var isEmpty: Bool` (Backend/Search/AppleSearchRanking.swift:57)

### AppleSearchSuggestions (class)

Declared: `Backend/Search/AppleSearchSuggestions.swift:4`

Used by 8 files: `App/BackroomApp.swift` 1, `Backend/Search/AlbumFactsStore.swift` 12, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/CatalogProviders.swift` 1, `Backend/Search/SearchService.swift` 1, `Debug/LaunchHooks.swift` 1, `Views/Album/LocalAlbumView.swift` 3, `Views/Album/OnlineAlbumView.swift` 3

Uses: AddressCheck, AppleSearchRanking, AppleStorefront, ArtistPhotoRules, DescriptionText, ITunesProvider, ModuleRegistry, SearchQuery, Store, StorePolicy, Work

- `static let shared` (Backend/Search/AppleSearchSuggestions.swift:5)
- `func suggestions(for rawQuery: String) async -> [String]` (Backend/Search/AppleSearchSuggestions.swift:29)
- `nonisolated static func queryItems(for query: String, language: String) -> [URLQueryItem]` (Backend/Search/AppleSearchSuggestions.swift:47)
- `nonisolated static func terms(in data: Data) -> [String]?` (Backend/Search/AppleSearchSuggestions.swift:69)
- `func artistFacts(artistID: String) async -> (born: String?, from: String?)` (Backend/Search/AppleSearchSuggestions.swift:95)
- `func artistPhoto(artistID: String) async -> String?` (Backend/Search/AppleSearchSuggestions.swift:100)
- `func albumFacts(albumID: String) async -> AlbumFacts?` (Backend/Search/AppleSearchSuggestions.swift:117)
- `nonisolated static func pageArtwork(in html: String) -> String?` (Backend/Search/AppleSearchSuggestions.swift:136)
- `nonisolated static func pageNotes(in html: String) -> String?` (Backend/Search/AppleSearchSuggestions.swift:144)
- `func albumFacts(forTrackID trackID: String) async -> AlbumFacts?` (Backend/Search/AppleSearchSuggestions.swift:160)
- `nonisolated static func withTrackFallback(_ facts: AlbumFacts?, entry: [String: Any]) -> AlbumFacts?` (Backend/Search/AppleSearchSuggestions.swift:177)
- `nonisolated static func headerLine(genre: String?, releaseDate: String?) -> String?` (Backend/Search/AppleSearchSuggestions.swift:186)
- `nonisolated static func albumFacts(in data: Data) -> AlbumFacts?` (Backend/Search/AppleSearchSuggestions.swift:233)
- `nonisolated static func notesMarkdown(_ html: String) -> String` (Backend/Search/AppleSearchSuggestions.swift:241)
- `nonisolated static func artistFacts(in data: Data) -> (born: String?, from: String?)` (Backend/Search/AppleSearchSuggestions.swift:245)

### AppleSearchSuggestions.AlbumFacts (struct)

Declared: `Backend/Search/AppleSearchSuggestions.swift:110`

Used by 3 files: `Backend/Search/AlbumFactsStore.swift` 10, `Views/Album/LocalAlbumView.swift` 3, `Views/Album/OnlineAlbumView.swift` 2

Uses: AddressCheck, AppleSearchRanking, AppleStorefront, ArtistPhotoRules, DescriptionText, ITunesProvider, ModuleRegistry, SearchQuery, Store, StorePolicy, Work

- `var headerLine: String?` (Backend/Search/AppleSearchSuggestions.swift:111)
- `var notes: String?` (Backend/Search/AppleSearchSuggestions.swift:112)
- `var artworkURL: String?` (Backend/Search/AppleSearchSuggestions.swift:113)
- `var artworkFile: String?` (Backend/Search/AppleSearchSuggestions.swift:114)

### AppleStoreLookup (class)

Declared: `Backend/Search/AppleStoreLookup.swift:5`

Used by 2 files: `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/SearchService.swift` 1

Uses: ITunesProvider, Lantern.Ask, MediaItem, SafeLog, Store, StorePolicy

- `static let shared` (Backend/Search/AppleStoreLookup.swift:6)
- `init(items: Store<String, MediaItem?>, ask: Ask)` (Backend/Search/AppleStoreLookup.swift:39)
- `func rows(for ids: [String]) async -> [MediaItem]` (Backend/Search/AppleStoreLookup.swift:44)

### AppleStorefront (enum)

Declared: `Backend/Search/AppleStorefront.swift:3`

Used by 5 files: `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/CatalogProviders.swift` 2, `Views/Artist/OnlineArtistView.swift` 1

- `static var code: String` (Backend/Search/AppleStorefront.swift:4)
- `static func code(region: String?) -> String` (Backend/Search/AppleStorefront.swift:6)

### ArtistAlbumIndex (class)

Declared: `Backend/Search/ArtistAlbumIndex.swift:3`

Used by 2 files: `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView.swift` 5

Uses: AlbumEditionKey, AppleArtistPage, CatalogMerge, MediaItem, OnlineAlbum

- `let albums: [OnlineAlbum]` (Backend/Search/ArtistAlbumIndex.swift:4)
- `init(_ albums: [OnlineAlbum] = [])` (Backend/Search/ArtistAlbumIndex.swift:13)
- `func album(of song: MediaItem) -> OnlineAlbum?` (Backend/Search/ArtistAlbumIndex.swift:33)
- `func group(storeID: String, title: String) -> OnlineAlbum?` (Backend/Search/ArtistAlbumIndex.swift:38)
- `static func isSingle(_ album: OnlineAlbum) -> Bool` (Backend/Search/ArtistAlbumIndex.swift:44)
- `static func drawn(_ albums: [OnlineAlbum], page: AppleArtistPage?) -> [OnlineAlbum]` (Backend/Search/ArtistAlbumIndex.swift:48)

### ArtistLogo (enum)

Declared: `Backend/Search/SearchProvider.swift:118`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 6

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, Work

- `nonisolated static let pixels` (Backend/Search/SearchProvider.swift:119)
- `nonisolated static func address(template: URL?, sourceHeight: Int?) -> URL?` (Backend/Search/SearchProvider.swift:124)
- `static func load(template: URL?, sourceHeight: Int?, artistID: String) async -> URL?` (Backend/Search/SearchProvider.swift:132)

### ArtistPageLink (enum)

Declared: `Backend/Search/SearchService.swift:845`

Used by 3 files: `Backend/Search/ArtistPhotos.swift` 1, `Views/Artist/ArtistShelves.swift` 3, `Views/Library/LibraryPins.swift` 1

Uses: AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, AppleSearchRanking, AppleSearchRanking.CatalogItem, AppleSearchSuggestions, AppleStoreLookup, ArtistPhotoRules, CatalogMerge, Covers, ITunesProvider, MediaItem, ModuleRegistry, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, RecordingPick.Result, SearchError, SearchLead, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SearchRepeat, SearchService, SearchService.ArtistContent, SearchService.SearchRow, SearchService.SearchSnapshot, SearchService.Section, SpotifyClient, SpotifySettings, Store, StoreLoad, StoreLookup, StorePolicy, Work, Work.DeadlinePassed

- `static func cached(_ name: String) -> OnlineArtist?` (Backend/Search/SearchService.swift:861)
- `static func knownMissing(_ name: String) -> Bool` (Backend/Search/SearchService.swift:865)
- `static func id(_ name: String) async -> String?` (Backend/Search/SearchService.swift:870)
- `static func find(_ name: String) async -> OnlineArtist?` (Backend/Search/SearchService.swift:877)
- `static func warm(_ name: String) async` (Backend/Search/SearchService.swift:882)

### ArtistPhotos (enum)

Declared: `Backend/Search/ArtistPhotos.swift:4`

Used by 2 files: `Views/Artist/ArtistPhotoView.swift` 3, `Views/Artist/OnlineArtistView+About.swift` 2

Uses: AppleArtistPageFetch, AppleSearchRanking, AppleSearchSuggestions, ArtistPageLink, ArtistPhotoFind, ArtistPhotoRules, BoundedFetch, CatalogMerge, Covers, HTMLText, SearchHTTP, Store, StorePolicy, TrackerArtistPhotos, Work

- `static let answerBytes` (Backend/Search/ArtistPhotos.swift:8)
- `static let answerSeconds: TimeInterval` (Backend/Search/ArtistPhotos.swift:9)
- `static func cached(_ name: String) -> URL?` (Backend/Search/ArtistPhotos.swift:20)
- `static func credit(_ name: String) -> String?` (Backend/Search/ArtistPhotos.swift:24)
- `static func photo(_ name: String) async -> URL?` (Backend/Search/ArtistPhotos.swift:30)
- `static func finds(of name: String) -> AsyncStream<URL>` (Backend/Search/ArtistPhotos.swift:42)
- `static func answer(_ address: String, _ query: [String: String]) async -> Data?` (Backend/Search/ArtistPhotos.swift:130)

### AudioQuality (enum)

Declared: `Backend/Search/SearchProvider.swift:30`

Used by: no other file.

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, Work

Cases: preview, lossyLow, localFile

- `static func < (lhs: AudioQuality, rhs: AudioQuality) -> Bool` (Backend/Search/SearchProvider.swift:35)

### CatalogMerge.Merged (struct)

Declared: `Backend/Search/CatalogMerge.swift:4`

Used by: no other file.

Uses: MediaItem, OnlineAlbum

- `let rows: [MediaItem]` (Backend/Search/CatalogMerge.swift:5)
- `let alternates: [String: [MediaItem]]` (Backend/Search/CatalogMerge.swift:6)

### DescriptionLookup (enum)

Declared: `Backend/Search/DescriptionLookup.swift:8`

Used by 2 files: `Views/Album/AlbumDetailView+SongList.swift` 1, `Views/Artist/OnlineArtistView+About.swift` 1

Uses: CatalogMerge, DescriptionSource, ModuleRegistry, Store, StorePolicy, WikipediaFind, WikipediaText

- `static func album(title: String, artist: String) async -> String?` (Backend/Search/DescriptionLookup.swift:18)
- `static func artist(_ name: String) async -> String?` (Backend/Search/DescriptionLookup.swift:27)

### ITunesProvider (struct)

Declared: `Backend/Search/CatalogProviders.swift:6`

Used by 9 files: `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Create/SocialSongFinder.swift` 1, `Backend/Import/ImportAppIcons.swift` 2, `Backend/Search/AppleSearchSuggestions.swift` 2, `Backend/Search/AppleStoreLookup.swift` 2, `Backend/Search/SearchService.swift` 3, `Debug/LaunchHooks.swift` 1, `Views/Social/SocialChats.swift` 1, `Views/Social/SocialProfileCode.swift` 1

Uses: AddressCheck, AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, ApplePageCard, ApplePageShelf, AppleSearchRanking, AppleSearchSuggestions, AppleStorefront, CatalogMerge, DescriptionText, HTMLText, MediaItem, ModuleRegistry, MusicVideoPlayer, OnlineAlbum, OnlineVideo, SearchError, SearchHTTP, SearchProvider, SearchProviderID, StartPlayback

- `let id` (Backend/Search/CatalogProviders.swift:7)
- `static func results(_ endpoint: Endpoint, _ query: [String: String], what: String) async throws -> [[String: Any]]` (Backend/Search/CatalogProviders.swift:13)
- `static func artistID(named name: String) async throws -> String` (Backend/Search/CatalogProviders.swift:29)
- `static func appIcon(_ entry: [String: Any], side: Int) -> (id: String, url: URL)?` (Backend/Search/CatalogProviders.swift:40)
- `func search(_ query: String, limit: Int) async throws -> [MediaItem]` (Backend/Search/CatalogProviders.swift:53)
- `static func item(from entry: [String: Any], in album: OnlineAlbum? = nil) -> MediaItem?` (Backend/Search/CatalogProviders.swift:59)
- `static func collectionType(title: String, declared: String?) -> String?` (Backend/Search/CatalogProviders.swift:99)
- `func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum]` (Backend/Search/CatalogProviders.swift:105)
- `func albumTracks(_ album: OnlineAlbum) async throws -> AlbumTrackList` (Backend/Search/CatalogProviders.swift:111)
- `func artistSongs(_ artistID: String) async throws -> [MediaItem]` (Backend/Search/CatalogProviders.swift:122)
- `func artistAlbums(_ artistID: String) async throws -> [OnlineAlbum]` (Backend/Search/CatalogProviders.swift:129)
- `static func musicVideo(id: String) async -> MediaItem?` (Backend/Search/CatalogProviders.swift:134)
- `static func song(id: String) async -> MediaItem?` (Backend/Search/CatalogProviders.swift:143)
- `func artistVideos(_ artistID: String) async throws -> [OnlineVideo]` (Backend/Search/CatalogProviders.swift:152)

### ITunesProvider.Endpoint (enum)

Declared: `Backend/Search/CatalogProviders.swift:9`

Used by: no other file.

Uses: AddressCheck, AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, ApplePageCard, ApplePageShelf, AppleSearchRanking, AppleSearchSuggestions, AppleStorefront, CatalogMerge, DescriptionText, HTMLText, MediaItem, ModuleRegistry, MusicVideoPlayer, OnlineAlbum, OnlineVideo, SearchError, SearchHTTP, SearchProvider, SearchProviderID, StartPlayback

Cases: search, lookup

### MusicVideoPlayer (enum)

Declared: `Backend/Search/CatalogProviders.swift:177`

Used by 3 files: `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView+Videos.swift` 2, `Views/Shared/VideoHoldMenu.swift` 1

Uses: AddressCheck, AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, ApplePageCard, ApplePageShelf, AppleSearchRanking, AppleSearchSuggestions, AppleStorefront, CatalogMerge, DescriptionText, HTMLText, ITunesProvider, ITunesProvider.Endpoint, MediaItem, ModuleRegistry, OnlineAlbum, OnlineVideo, SearchError, SearchHTTP, SearchProvider, SearchProviderID, StartPlayback

- `static func play(id: String?) async` (Backend/Search/CatalogProviders.swift:181)

### OnlineAlbum (struct)

Declared: `Backend/Search/SearchProvider.swift:55`; extended: `Views/Album/OnlineAlbumView.swift:364`

Used by 16 files: `Backend/Search/ArtistAlbumIndex.swift` 10, `Backend/Search/CatalogMerge.swift` 3, `Backend/Search/CatalogProviders.swift` 6, `Backend/Search/SearchService.swift` 30, `Views/Album/AlbumActionMenu.swift` 2, `Views/Artist/AppleSeeAllViews.swift` 2, `Views/Artist/LocalArtistSections.swift` 1, `Views/Artist/OnlineArtistView+Albums.swift` 5, `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Artist/OnlineArtistView.swift` 8, `Views/Library/LocalArtistCatalogView.swift` 6, `Views/NowPlaying/TrackDestination.swift` 2, `Views/Search/SearchView+DebugRows.swift` 1, `Views/Search/SearchView+FeatureRow.swift` 1, `Views/Search/SearchView+Open.swift` 1, `Views/Search/SearchView+Rows.swift` 2

Uses: AddToPlaylist, AddressCheck, AlbumArtistTarget, AlbumBackdrop, AlbumDetailView, AlbumDownloads, AlbumEditionKey, AlbumEditions, AlbumFactsStore, AlbumMenuAction, AlbumPresentation, AlbumShelf, AlbumShelfOrder, AlbumTrackList, AlbumVersions, AlbumVersionsPage, AppleSearchSuggestions, AppleSearchSuggestions.AlbumFacts, ArtistCredits, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, DownloadMenuSymbol, ErrorNotice, LibraryAlbumIndex, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, ModuleRank, ModuleRegistry, MusicBackend, NetworkActivity, OnlineAlbumVersionsPage, OnlineAlbumView, OnlineArtist, OnlinePlaylist, OnlinePlaylistView, OnlineVideo, PagerArrows, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SearchService, ShareKit, ShareText, ShelfItem, ShelfPager, SongVideoChoice, StartPlayback, SwipePager, TouchLog, TrailingSwipeMarker.View, TransitionEndProbe, Work

- `let provider: SearchProviderID` (Backend/Search/SearchProvider.swift:56)
- `let albumID: String` (Backend/Search/SearchProvider.swift:57)
- `let title: String` (Backend/Search/SearchProvider.swift:58)
- `let artistName: String` (Backend/Search/SearchProvider.swift:59)
- `let artworkURL: URL?` (Backend/Search/SearchProvider.swift:60)
- `let trackCount: Int?` (Backend/Search/SearchProvider.swift:61)
- `let year: Int?` (Backend/Search/SearchProvider.swift:62)
- `var isExplicit: Bool` (Backend/Search/SearchProvider.swift:63)
- `var collectionType: String?` (Backend/Search/SearchProvider.swift:64)
- `var artistID: String?` (Backend/Search/SearchProvider.swift:65)
- `var versions: [OnlineAlbum]?` (Backend/Search/SearchProvider.swift:66)
- `var id: String` (Backend/Search/SearchProvider.swift:68)
- `var metadataPriority: Int` (Backend/Search/SearchProvider.swift:70)
- `var subtitle: String` (Backend/Search/SearchProvider.swift:72)
- `static func editions(_ albums: [OnlineAlbum]) -> [OnlineAlbum]` (Backend/Search/SearchProvider.swift:79)
- `static func releases(_ albums: [OnlineAlbum]) -> [OnlineAlbum]` (Views/Album/OnlineAlbumView.swift:365)

### OnlineArtist (struct)

Declared: `Backend/Search/SearchProvider.swift:96`; extended: `Views/Artist/ArtistShelves.swift:40`

Used by 7 files: `Backend/Search/SearchService.swift` 8, `Debug/LaunchHooks.swift` 1, `Views/Album/AlbumDetailView+Artists.swift` 1, `Views/Artist/OnlineArtistView+Similar.swift` 1, `Views/Artist/OnlineArtistView.swift` 2, `Views/NowPlaying/TrackDestination.swift` 2, `Views/Search/SearchView+Open.swift` 1

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, ArtistPageLink, ArtistPageView, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistShelf, AudioQuality, CacheMisses, CatalogMerge, Covers, Design.List, FileDefaults, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtistView, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, TrailingSwipeMarker.View, Work

- `let provider: SearchProviderID` (Backend/Search/SearchProvider.swift:97)
- `let artistID: String` (Backend/Search/SearchProvider.swift:98)
- `let name: String` (Backend/Search/SearchProvider.swift:99)
- `let artworkURL: URL?` (Backend/Search/SearchProvider.swift:100)
- `let subtitle: String` (Backend/Search/SearchProvider.swift:101)
- `var id: String` (Backend/Search/SearchProvider.swift:103)
- `static func library(_ name: String) -> OnlineArtist` (Views/Artist/ArtistShelves.swift:41)
- `var isLibraryOnly: Bool` (Views/Artist/ArtistShelves.swift:45)

### OnlinePlaylist (struct)

Declared: `Backend/Search/ApplePlaylist.swift:4`

Used by 4 files: `Views/Album/OnlineAlbumView.swift` 1, `Views/Artist/OnlineArtistView+Albums.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Search/SearchView+Open.swift` 1

Uses: ApplePlaylist, ApplePlaylistStore, AppleSearchRanking, AppleStoreLookup, AppleStorefront, MediaItem, ModuleRegistry, Store, StorePolicy, Work

- `let id: String` (Backend/Search/ApplePlaylist.swift:5)
- `let title: String` (Backend/Search/ApplePlaylist.swift:6)
- `var curator: String?` (Backend/Search/ApplePlaylist.swift:7)
- `var subtitle: String?` (Backend/Search/ApplePlaylist.swift:8)
- `var artworkURL: URL?` (Backend/Search/ApplePlaylist.swift:9)
- `var url: URL?` (Backend/Search/ApplePlaylist.swift:10)
- `var trackCount: Int?` (Backend/Search/ApplePlaylist.swift:11)
- `var isExplicit: Bool` (Backend/Search/ApplePlaylist.swift:12)

### OnlineVideo (struct)

Declared: `Backend/Search/SearchProvider.swift:106`

Used by 4 files: `Backend/Search/CatalogProviders.swift` 2, `Backend/Search/SearchService.swift` 2, `Views/Artist/OnlineArtistView+Videos.swift` 1, `Views/Artist/OnlineArtistView.swift` 2

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, Work

- `let provider: SearchProviderID` (Backend/Search/SearchProvider.swift:107)
- `let videoID: String` (Backend/Search/SearchProvider.swift:108)
- `let title: String` (Backend/Search/SearchProvider.swift:109)
- `let artworkURL: URL?` (Backend/Search/SearchProvider.swift:110)
- `let year: Int?` (Backend/Search/SearchProvider.swift:111)
- `let url: URL?` (Backend/Search/SearchProvider.swift:112)
- `var id: String` (Backend/Search/SearchProvider.swift:114)

### PlaybackResolver (class)

Declared: `Backend/Search/PlaybackResolver.swift:21`

Used by 2 files: `Backend/Playback/MusicBackend.swift` 2, `Backend/Playback/PlayedSources.swift` 1

Uses: MediaItem, ModuleInfo, ModuleRegistry, ModuleTrack, RecordingPick, RecordingPick.Result, SafeLog, SavedMatches, SearchService, SongLength, SourceBlock, SourceBlock.Blocked, Store, StorePolicy, TouchLog

- `static let shared` (Backend/Search/PlaybackResolver.swift:22)
- `func stream(_ item: MediaItem, link: (MediaItem) async throws -> URL) async throws -> URL` (Backend/Search/PlaybackResolver.swift:54)
- `func streamFailed(_ item: MediaItem)` (Backend/Search/PlaybackResolver.swift:107)
- `func bestMatch(for item: MediaItem, in candidates: [ModuleTrack]) -> ModuleTrack?` (Backend/Search/PlaybackResolver.swift:205)

### PlaybackResolver.ResolveError (enum)

Declared: `Backend/Search/PlaybackResolver.swift:40`; extended: `Backend/Playback/PlayedSources.swift:22`

Used by: no other file.

Uses: ListenerFacingError, MediaItem, ModuleInfo, ModuleRegistry, ModuleTrack, PlayedSource, PlayedSources, RecordingPick, RecordingPick.Result, SafeLog, SavedMatches, SearchService, SongLength, SourceBlock, SourceBlock.Blocked, Store, StorePolicy, TouchLog

Cases: noSource, noMatch

- `var errorDescription: String?` (Backend/Search/PlaybackResolver.swift:44)

### ProviderHealth (struct)

Declared: `Backend/Search/SearchProvider.swift:40`

Used by 1 files: `Backend/Search/SearchService.swift` 2

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, Work

- `var lastSuccess: Date?` (Backend/Search/SearchProvider.swift:41)
- `var lastFailure: Date?` (Backend/Search/SearchProvider.swift:42)
- `var lastError: String?` (Backend/Search/SearchProvider.swift:43)
- `static let healthy` (Backend/Search/SearchProvider.swift:45)
- `static let failuresBeforeBench` (Backend/Search/SearchProvider.swift:47)
- `static let benchSeconds: TimeInterval` (Backend/Search/SearchProvider.swift:48)
- `static func bench() -> CacheMisses` (Backend/Search/SearchProvider.swift:50)

### RecentSearches (enum)

Declared: `Backend/Search/RecentSearches.swift:3`

Used by 2 files: `Views/Search/SearchView+Recents.swift` 3, `Views/Search/SearchView.swift` 3

Uses: SearchQuery

- `static let storageKey` (Backend/Search/RecentSearches.swift:4)
- `static let libraryStorageKey` (Backend/Search/RecentSearches.swift:5)
- `static let lyricsStorageKey` (Backend/Search/RecentSearches.swift:6)
- `static let limit` (Backend/Search/RecentSearches.swift:7)
- `static func list(from raw: String) -> [String]` (Backend/Search/RecentSearches.swift:9)
- `static func remembering(_ text: String, in raw: String) -> String?` (Backend/Search/RecentSearches.swift:13)
- `static func removing(_ term: String, from raw: String) -> String` (Backend/Search/RecentSearches.swift:21)

### SavedMatches (class)

Declared: `Backend/Search/SavedMatches.swift:4`

Used by 1 files: `Backend/Search/PlaybackResolver.swift` 2

Uses: Store

- `init(_ store: Store<String, Match>, same: (Match, Match) -> Bool)` (Backend/Search/SavedMatches.swift:9)
- `func doubt(_ key: String)` (Backend/Search/SavedMatches.swift:14)
- `func play<Output>(_ key: String, search: () async throws -> Match, use: (Match) async throws -> Output) async throws -> Output` (Backend/Search/SavedMatches.swift:18)

### SearchError (enum)

Declared: `Backend/Search/SearchProvider.swift:169`

Used by 2 files: `Backend/Search/CatalogProviders.swift` 2, `Backend/Search/SearchService.swift` 6

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, Work

Cases: badStatus, limited, malformed, timedOut, unavailable

- `var errorDescription: String?` (Backend/Search/SearchProvider.swift:176)
- `var logDetail: String` (Backend/Search/SearchProvider.swift:185)

### SearchHTTP (enum)

Declared: `Backend/Search/SearchProvider.swift:206`

Used by 5 files: `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/ArtistPhotos.swift` 2, `Backend/Search/CatalogProviders.swift` 6

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, Work

- `static let session: URLSession` (Backend/Search/SearchProvider.swift:207)
- `static func jsonObject(_ url: URL) async throws -> Any` (Backend/Search/SearchProvider.swift:215)
- `static func filled(_ template: String, width: Int, height: Int, format: String = "jpg") -> URL?` (Backend/Search/SearchProvider.swift:231)
- `static func artworkSized(_ raw: String?, to size: Int) -> URL?` (Backend/Search/SearchProvider.swift:240)

### SearchProvider (protocol)

Declared: `Backend/Search/SearchProvider.swift:153`

Used by 2 files: `Backend/Search/CatalogProviders.swift` 1, `Backend/Search/SearchService.swift` 2

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProviderID, SearchQuery, SearchRelevance, Work

- `var id: SearchProviderID` (Backend/Search/SearchProvider.swift:154)
- `func search(_ query: String, limit: Int) async throws -> [MediaItem]` (Backend/Search/SearchProvider.swift:156)
- `func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum]` (Backend/Search/SearchProvider.swift:158)
- `func albumTracks(_ album: OnlineAlbum) async throws -> AlbumTrackList` (Backend/Search/SearchProvider.swift:160)
- `func artistSongs(_ artistID: String) async throws -> [MediaItem]` (Backend/Search/SearchProvider.swift:162)
- `func artistAlbums(_ artistID: String) async throws -> [OnlineAlbum]` (Backend/Search/SearchProvider.swift:164)
- `func artistVideos(_ artistID: String) async throws -> [OnlineVideo]` (Backend/Search/SearchProvider.swift:166)

### SearchProviderID (enum)

Declared: `Backend/Search/SearchProvider.swift:8`

Used by 3 files: `Backend/Search/CatalogProviders.swift` 1, `Backend/Search/SearchService.swift` 12, `Views/Shared/ShareKit.swift` 2

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchQuery, SearchRelevance, Work

Cases: itunes, deezer, youtube

- `var displayName: String` (Backend/Search/SearchProvider.swift:13)
- `var metadataPriority: Int` (Backend/Search/SearchProvider.swift:21)

### SearchQuery (enum)

Declared: `Backend/Search/SearchProvider.swift:4`

Used by 4 files: `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/RecentSearches.swift` 1, `Backend/Search/SearchService.swift` 1, `Views/Search/SearchView.swift` 1

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchRelevance, Work

- `static let minimumLength` (Backend/Search/SearchProvider.swift:5)

### SearchRelevance (enum)

Declared: `Backend/Search/SearchProvider.swift:355`

Used by 1 files: `Backend/Search/SearchService.swift` 1

Uses: AddressCheck, AlbumEditionKey, AlbumEditions, AlbumTrackList, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, LibraryAlbumIndex, MediaItem, ModuleRank, ModuleRegistry, NetworkActivity, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, Work

- `static func score(_ item: MediaItem, query: String) -> Int` (Backend/Search/SearchProvider.swift:356)

### SearchService (class)

Declared: `Backend/Search/SearchService.swift:6`

Used by 11 files: `Backend/Playback/MusicBackend.swift` 1, `Backend/Search/PlaybackResolver.swift` 1, `Debug/LaunchHooks.swift` 7, `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/OnlineAlbumView.swift` 4, `Views/Artist/OnlineArtistView.swift` 4, `Views/Library/LibraryPins.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Search/SearchView+DebugRows.swift` 2, `Views/Search/SearchView+Rows.swift` 3, `Views/Search/SearchView.swift` 1

Uses: AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, AppleSearchRanking, AppleSearchRanking.CatalogItem, AppleSearchSuggestions, AppleStoreLookup, ArtistPageLink, ArtistPhotoRules, CatalogMerge, Covers, ITunesProvider, MediaItem, ModuleRegistry, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, RecordingPick.Result, SearchError, SearchLead, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SearchRepeat, SpotifyClient, SpotifySettings, Store, StoreLoad, StoreLookup, StorePolicy, Work, Work.DeadlinePassed

- `static let shared` (Backend/Search/SearchService.swift:7)
- `private(set) var sections: [Section]` (Backend/Search/SearchService.swift:17)
- `private(set) var isSearching` (Backend/Search/SearchService.swift:18)
- `private(set) var isShowingCached` (Backend/Search/SearchService.swift:19)
- `private(set) var alternateSources: [String: [MediaItem]]` (Backend/Search/SearchService.swift:23)
- `private(set) var albums: [OnlineAlbum]` (Backend/Search/SearchService.swift:25)
- `private(set) var songAlbums: [String: OnlineAlbum]` (Backend/Search/SearchService.swift:26)
- `private(set) var rows: [SearchRow]` (Backend/Search/SearchService.swift:28)
- `private(set) var suggestions: [String]` (Backend/Search/SearchService.swift:36)
- `private(set) var settledQuery: String?` (Backend/Search/SearchService.swift:37)
- `func setRowsForSnapshot(_ posed: [SearchRow])` (Backend/Search/SearchService.swift:42)
- `func setSuggestionsForSnapshot(_ terms: [String])` (Backend/Search/SearchService.swift:49)
- `static func showsSavedNote(roundFinished: Bool, liveIsEmpty: Bool, usedSaved: Bool) -> Bool` (Backend/Search/SearchService.swift:101)
- `func search(_ rawQuery: String, limit: Int = 25)` (Backend/Search/SearchService.swift:126)
- `func album(for item: AppleSearchRanking.CatalogItem) -> OnlineAlbum` (Backend/Search/SearchService.swift:318)
- `static func rankedAlbum(_ item: AppleSearchRanking.CatalogItem) -> OnlineAlbum` (Backend/Search/SearchService.swift:322)
- `func setHiddenKindsForSnapshot(_ kinds: Set<String>)` (Backend/Search/SearchService.swift:336)
- `func alternates(for item: MediaItem) -> [MediaItem]` (Backend/Search/SearchService.swift:348)
- `func playbackCandidates(for item: MediaItem) -> [MediaItem]` (Backend/Search/SearchService.swift:352)
- `func tracks(for album: OnlineAlbum) async throws -> [MediaItem]` (Backend/Search/SearchService.swift:366)
- `func shownTracks(for album: OnlineAlbum) -> [MediaItem]?` (Backend/Search/SearchService.swift:378)
- `func loadShownTracks(for album: OnlineAlbum, order: ([MediaItem]) -> [MediaItem]) async -> Bool` (Backend/Search/SearchService.swift:382)
- `func trackList(for album: OnlineAlbum) async throws -> AlbumTrackList` (Backend/Search/SearchService.swift:389)
- `func cachedArtistContent(for artist: OnlineArtist) -> StoreLookup<ArtistContent>` (Backend/Search/SearchService.swift:421)
- `func artistContent(for artist: OnlineArtist, progress: ((ArtistContent) -> Void)? = nil) async throws -> ArtistContent` (Backend/Search/SearchService.swift:425)
- `static func reorder(songs: [MediaItem], to order: [String]) -> [MediaItem]` (Backend/Search/SearchService.swift:523)
- `nonisolated static func appleFirst(_ ranked: [MediaItem], _ searched: [MediaItem]) -> [MediaItem]` (Backend/Search/SearchService.swift:671)
- `nonisolated static func demoteVariants(_ songs: [MediaItem], query: String = "", spotifyOrdered: Bool = false) -> [MediaItem]` (Backend/Search/SearchService.swift:676)
- `nonisolated static func variantKey(_ song: MediaItem) -> String` (Backend/Search/SearchService.swift:692)
- `nonisolated static func isVariant(_ song: MediaItem) -> Bool` (Backend/Search/SearchService.swift:702)
- `nonisolated static func versionWords(in text: String) -> Set<String>` (Backend/Search/SearchService.swift:706)
- `static func buildRows(ranked: [AppleSearchRanking.CatalogItem], songs: [MediaItem], albums: [OnlineAlbum], query: String = "") -> [SearchRow]` (Backend/Search/SearchService.swift:712)
- `static func rank(_ rows: [MediaItem], query: String, ranking: AppleSearchRanking.Order) -> [MediaItem]` (Backend/Search/SearchService.swift:775)
- `static func songAlbums(in rows: [SearchRow], albums: [OnlineAlbum]) -> [String: OnlineAlbum]` (Backend/Search/SearchService.swift:799)

### SearchService.ArtistContent (struct)

Declared: `Backend/Search/SearchService.swift:398`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 2

Uses: AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, AppleSearchRanking, AppleSearchRanking.CatalogItem, AppleSearchSuggestions, AppleStoreLookup, ArtistPageLink, ArtistPhotoRules, CatalogMerge, Covers, ITunesProvider, MediaItem, ModuleRegistry, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, RecordingPick.Result, SearchError, SearchLead, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SearchRepeat, SearchService.SearchRow, SearchService.SearchSnapshot, SearchService.Section, SpotifyClient, SpotifySettings, Store, StoreLoad, StoreLookup, StorePolicy, Work, Work.DeadlinePassed

- `var songs: [MediaItem]` (Backend/Search/SearchService.swift:399)
- `var albums: [OnlineAlbum]` (Backend/Search/SearchService.swift:400)
- `var videos: [OnlineVideo]` (Backend/Search/SearchService.swift:401)
- `var page: AppleArtistPage?` (Backend/Search/SearchService.swift:402)
- `var partial: Bool?` (Backend/Search/SearchService.swift:403)
- `var bannerURL: URL?` (Backend/Search/SearchService.swift:405)
- `var hasData: Bool` (Backend/Search/SearchService.swift:406)

### SearchService.SearchRow (enum)

Declared: `Backend/Search/SearchService.swift:55`

Used by 2 files: `Views/Search/SearchView+DebugRows.swift` 2, `Views/Search/SearchView+Rows.swift` 1

Uses: AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, AppleSearchRanking, AppleSearchRanking.CatalogItem, AppleSearchSuggestions, AppleStoreLookup, ArtistPageLink, ArtistPhotoRules, CatalogMerge, Covers, ITunesProvider, MediaItem, ModuleRegistry, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, RecordingPick.Result, SearchError, SearchLead, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SearchRepeat, SearchService.ArtistContent, SearchService.SearchSnapshot, SearchService.Section, SpotifyClient, SpotifySettings, Store, StoreLoad, StoreLookup, StorePolicy, Work, Work.DeadlinePassed

Cases: song, album, ranked

- `var artworkURL: URL?` (Backend/Search/SearchService.swift:60)
- `var id: String` (Backend/Search/SearchService.swift:68)

### SearchService.SearchSnapshot (struct)

Declared: `Backend/Search/SearchService.swift:82`

Used by: no other file.

Uses: AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, AppleSearchRanking, AppleSearchRanking.CatalogItem, AppleSearchSuggestions, AppleStoreLookup, ArtistPageLink, ArtistPhotoRules, CatalogMerge, Covers, ITunesProvider, MediaItem, ModuleRegistry, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, RecordingPick.Result, SearchError, SearchLead, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SearchRepeat, SearchService.ArtistContent, SearchService.SearchRow, SearchService.Section, SpotifyClient, SpotifySettings, Store, StoreLoad, StoreLookup, StorePolicy, Work, Work.DeadlinePassed

- `var results: [SearchProviderID: [MediaItem]]` (Backend/Search/SearchService.swift:83)
- `var ranking` (Backend/Search/SearchService.swift:84)
- `var albums: [OnlineAlbum]?` (Backend/Search/SearchService.swift:85)
- `var ranked: [AppleSearchRanking.CatalogItem]` (Backend/Search/SearchService.swift:86)
- `var finished` (Backend/Search/SearchService.swift:87)
- `var module: String?` (Backend/Search/SearchService.swift:88)
- `func filling(from saved: SearchSnapshot?) -> SearchSnapshot` (Backend/Search/SearchService.swift:90)

### SearchService.Section (struct)

Declared: `Backend/Search/SearchService.swift:10`

Used by 41 files: `Debug/CornersView.swift` 15, `Debug/EdgeGlassPick.swift` 1, `Debug/FreezeLog.swift` 1, `Debug/NoteRingSections.swift` 1, `Debug/ScreenPictureSections.swift` 1, `Views/Album/AlbumActionRow.swift` 1, `Views/Album/AlbumDetailView+RowMenu.swift` 1, `Views/Album/AlbumDetailView+Sections.swift` 1, `Views/Album/AlbumDetailView+SongList.swift` 6, `Views/Album/AlbumEditPanel.swift` 2, `Views/Album/AlbumMergerView.swift` 4, `Views/Album/TagEditorPopoverView.swift` 2, `Views/Create/CreateView.swift` 1, `Views/Create/ReportSheet.swift` 2, `Views/History/HistoryMapPieces.swift` 3, `Views/History/HistorySongSection.swift` 1, `Views/History/LibraryChangesView.swift` 4, `Views/History/PlaylistHistoryView.swift` 8, `Views/History/SessionDetailView.swift` 4, `Views/Library/LocalArtistCatalogView.swift` 2, `Views/Library/PlaylistsView.swift` 1, `Views/Lyrics/AttachLyricsSheet.swift` 3, `Views/NowPlaying/PlaybackMenuContent.swift` 1, `Views/NowPlaying/TrackInfoPopoverView.swift` 4, `Views/Search/SearchView+Genres.swift` 1, `Views/Search/SearchView+Library.swift` 1, `Views/Search/SearchView+Lyrics.swift` 1, `Views/Search/SearchView+Recents.swift` 1, `Views/Search/SearchView+ResultsList.swift` 5, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/ArtworkManagerView.swift` 1, `Views/Settings/BackendSettingsView.swift` 7, `Views/Settings/DirectoryListingView.swift` 3, `Views/Settings/ExportifyImportView.swift` 1, `Views/Settings/ImportLibraryView.swift` 6, `Views/Settings/ModulesView.swift` 4, `Views/Settings/RoadmapView.swift` 2, `Views/Settings/TrimManagerView.swift` 3, `Views/Social/SocialProfile.swift` 4, `Views/Social/SocialSchoolSearch.swift` 1, `Views/Social/SocialSettings.swift` 4

Uses: AlbumTrackList, AppleArtistPage, AppleArtistPageFetch, AppleSearchRanking, AppleSearchRanking.CatalogItem, AppleSearchSuggestions, AppleStoreLookup, ArtistPageLink, ArtistPhotoRules, CatalogMerge, Covers, ITunesProvider, MediaItem, ModuleRegistry, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, RecordingPick.Result, SearchError, SearchLead, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SearchRepeat, SearchService.ArtistContent, SearchService.SearchRow, SearchService.SearchSnapshot, SpotifyClient, SpotifySettings, Store, StoreLoad, StoreLookup, StorePolicy, Work, Work.DeadlinePassed

- `let id: String` (Backend/Search/SearchService.swift:11)
- `let name: String` (Backend/Search/SearchService.swift:12)
- `let providers: [SearchProviderID]` (Backend/Search/SearchService.swift:13)
- `let hits: [MediaItem]` (Backend/Search/SearchService.swift:14)

### SpotifyClient (class)

Declared: `Backend/Search/SpotifyClient.swift:6`

Used by 3 files: `Backend/Search/SearchService.swift` 1, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/ImportLibraryView.swift` 2

Uses: CatalogMerge, ImportPace, ImportedList, ImportedSong, NetworkActivity, Notice, SpotifyImportProblem, SpotifySettings

- `static let shared` (Backend/Search/SpotifyClient.swift:7)
- `private(set) var lastError: Notice?` (Backend/Search/SpotifyClient.swift:9)
- `nonisolated static func pausedUntil(retryAfter: String?, now: Date) -> Date?` (Backend/Search/SpotifyClient.swift:41)
- `nonisolated static func searchLimit(_ wanted: Int) -> Int` (Backend/Search/SpotifyClient.swift:50)
- `func ranking(for query: String, limit: Int) async -> [String]` (Backend/Search/SpotifyClient.swift:54)
- `func playlist(_ id: String) async -> ImportedList?` (Backend/Search/SpotifyClient.swift:110)
- `func connect() async -> Bool` (Backend/Search/SpotifyClient.swift:196)

### SpotifySettings (class)

Declared: `Backend/Search/SpotifySettings.swift:5`

Used by 4 files: `Backend/Search/SearchService.swift` 1, `Backend/Search/SpotifyClient.swift` 3, `Views/Settings/BackendSettingsView.swift` 1, `Views/Settings/ImportLibraryView.swift` 1

Uses: FileDefaults, KeychainStore

- `static let shared` (Backend/Search/SpotifySettings.swift:6)
- `var clientID: String` (Backend/Search/SpotifySettings.swift:8)
- `var clientSecret: String` (Backend/Search/SpotifySettings.swift:15)
- `var isEnabled: Bool` (Backend/Search/SpotifySettings.swift:22)
- `var isConfigured: Bool` (Backend/Search/SpotifySettings.swift:28)
- `func basicAuthorization() -> String?` (Backend/Search/SpotifySettings.swift:30)
- `init(defaults: FileDefaults = .shared, secretAccount: String = Keys.clientSecret)` (Backend/Search/SpotifySettings.swift:46)

### SpotifySettings.Keys (enum)

Declared: `Backend/Search/SpotifySettings.swift:37`

Used by: not traced (another type has the same name).

Uses: FileDefaults, KeychainStore

- `static let clientID` (Backend/Search/SpotifySettings.swift:38)
- `static let clientSecret` (Backend/Search/SpotifySettings.swift:39)
- `static let isEnabled` (Backend/Search/SpotifySettings.swift:40)

### WikipediaFind (struct)

Declared: `Backend/Search/DescriptionLookup.swift:3`

Used by: no other file.

Uses: CatalogMerge, DescriptionLookup, DescriptionSource, ModuleRegistry, Store, StorePolicy, WikipediaText

- `var text: WikipediaText?` (Backend/Search/DescriptionLookup.swift:4)

## Extensions here of types from elsewhere

### CatalogMerge (from Core-Search)

Extended in: `Backend/Search/CatalogMerge.swift:3`

- `static func merge(_ items: [MediaItem]) -> Merged` (Backend/Search/CatalogMerge.swift:9)
- `static func audioOrder(_ items: [MediaItem]) -> [MediaItem]` (Backend/Search/CatalogMerge.swift:39)
- `static func matchKey(_ item: MediaItem) -> String` (Backend/Search/CatalogMerge.swift:46)
- `static func matchKey(_ album: OnlineAlbum) -> String` (Backend/Search/CatalogMerge.swift:50)
- `static func album(for song: MediaItem, in albums: [OnlineAlbum]) -> OnlineAlbum?` (Backend/Search/CatalogMerge.swift:54)

### Dictionary (a system type)

Extended in: `Backend/Search/CatalogProviders.swift:536`


### MediaItem (from Core-Models)

Extended in: `Backend/Search/SearchProvider.swift:257`

- `static func catalog( provider: SearchProviderID, trackID: String, title: String, artist: String, album: String?, albumArtist: String? = nil, duration: TimeInterval?, artworkURL: URL?, streamURL: URL, genre: String? = nil, year: Int? = nil ) -> MediaItem` (Backend/Search/SearchProvider.swift:258)
- `var appleStoreID: String?` (Backend/Search/SearchProvider.swift:293)
- `var audioQuality: AudioQuality` (Backend/Search/SearchProvider.swift:299)
- `var sourceIdentity: String` (Backend/Search/SearchProvider.swift:310)
- `static func moduleLabel(_ moduleID: String, names: [String: String]) -> String` (Backend/Search/SearchProvider.swift:319)
- `var sourceLabel: String` (Backend/Search/SearchProvider.swift:327)
- `var metadataPriority: Int` (Backend/Search/SearchProvider.swift:341)
- `var primaryArtistName: String` (Backend/Search/SearchProvider.swift:352)

### URLComponents (a system type)

Extended in: `Backend/Search/SearchProvider.swift:196`

- `var plusSafeQuery: String?` (Backend/Search/SearchProvider.swift:197)
- `var plusSafeURL: URL?` (Backend/Search/SearchProvider.swift:199)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### address (4 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:124`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:189`
- PlayedSource: `Core/Playback/PlayedSource.swift:14`
- WebImportSite: `Core/Import/LibraryImportFile.swift:19`

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:52`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:49`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:57`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albumTracks (2 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:111`
- SearchProvider: `Backend/Search/SearchProvider.swift:160`

### albums (13 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:47`
- LibraryState: `Backend/State/LibraryState.swift:233`, `Backend/State/LibraryStateLists.swift:26`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:20`
- SearchService: `Backend/Search/SearchService.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:400`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:85`
- StatsDay: `Core/Stats/PlayStats.swift:105`

### all (5 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:12`
- DefaultModules: `Core/Modules/DefaultModules.swift:14`
- ModulePins: `Core/Modules/ModulePins.swift:11`
- TourStep: `Views/Onboarding/Tour.swift:57`
- TrailStore: `Backend/History/TrailStore.swift:58`

### alternates (2 types)

- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:6`
- SearchService: `Backend/Search/SearchService.swift:348`

### answer (4 types)

- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:130`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:14`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:19`
- Store: `Backend/Store/Cache.swift:123`

### appIcon (2 types)

- CatalogRow: `Core/Search/CatalogRow.swift:16`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:40`

### artistAlbums (2 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:129`
- SearchProvider: `Backend/Search/SearchProvider.swift:164`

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

### artistSongs (2 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:122`
- SearchProvider: `Backend/Search/SearchProvider.swift:162`

### artistVideos (2 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:152`
- SearchProvider: `Backend/Search/SearchProvider.swift:166`

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:508`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:165`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:92`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:10`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### bannerURL (3 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:18`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:24`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:405`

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

### catalog (3 types)

- MediaItem: `Backend/Search/SearchProvider.swift:258`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:75`, `Backend/Modules/ModuleRegistry.swift:86`
- SearchView: `Views/Search/SearchView.swift:52`

### clientID (3 types)

- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:31`, `Core/Import/WebSession/SoundCloudLibrary.swift:35`
- SpotifySettings: `Backend/Search/SpotifySettings.swift:8`
- SpotifySettings.Keys: `Backend/Search/SpotifySettings.swift:38`

### clientSecret (2 types)

- SpotifySettings: `Backend/Search/SpotifySettings.swift:15`
- SpotifySettings.Keys: `Backend/Search/SpotifySettings.swift:39`

### code (3 types)

- AppleStorefront: `Backend/Search/AppleStorefront.swift:4`, `Backend/Search/AppleStorefront.swift:6`
- BackroomLink: `Core/Create/BackroomLink.swift:52`
- CreateService.APIError: `Backend/Create/CreateService.swift:41`

### collectionType (2 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:99`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:64`

### credit (4 types)

- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:11`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:104`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:24`
- RoadPacks: `Backend/History/RoadPacks.swift:38`

### curator (3 types)

- ApplePlaylist: `Backend/Search/ApplePlaylist.swift:18`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:7`
- SongListPage: `Views/Library/SongListPage.swift:6`

### displayName (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:117`
- CommentRow: `Core/Comments/CommentWire.swift:79`
- SearchProviderID: `Backend/Search/SearchProvider.swift:13`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:12`

### drawn (2 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:48`
- HandIcons: `Views/Shared/HandIcons.swift:16`

### errorDescription (13 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:43`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:18`
- ModuleError: `Backend/Modules/ModuleEngine.swift:834`
- OverpassFailure: `Core/History/RoadLimits.swift:34`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:17`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- PreviewRefused: `Core/Playback/PlayedSource.swift:51`
- RoadPackFailure: `Core/History/RoadPack.swift:6`
- SearchError: `Backend/Search/SearchProvider.swift:176`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:240`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:13`
- StallError: `Core/Playback/StallWatch.swift:41`

### fetch (3 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:127`
- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:197`
- Covers: `Backend/Artwork/Covers.swift:227`

### file (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:69`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:64`
- ModuleLoadMark: `Core/Modules/ModuleLoadMark.swift:11`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### filled (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:295`
- GlassFieldBox: `Views/Shared/ToolbarChrome.swift:232`
- SearchHTTP: `Backend/Search/SearchProvider.swift:231`

### find (3 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:877`
- SessionPlaceFinder: `Backend/History/SessionPlaceFinder.swift:28`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:65`

### finished (4 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:42`
- CleanRun: `Core/Clean/CleanRun.swift:114`
- SearchRepeat: `Core/Search/SearchRepeat.swift:12`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:87`

### group (8 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:554`
- PlaySessions: `Core/History/PlaySessions.swift:63`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### headerLine (2 types)

- AppleSearchSuggestions: `Backend/Search/AppleSearchSuggestions.swift:186`
- AppleSearchSuggestions.AlbumFacts: `Backend/Search/AppleSearchSuggestions.swift:111`

### hits (5 types)

- CacheRow: `Backend/Support/WorkActivity.swift:167`
- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:89`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:43`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:8`
- SearchService.Section: `Backend/Search/SearchService.swift:14`

### ids (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:219`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:22`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:47`
- DeluxeExtras: `Views/Album/LocalAlbumView.swift:269`
- DownloadAccessoryIDs: `Backend/Downloads/Downloads.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:38`

### isConfigured (3 types)

- LastFMSettings: `Backend/LastFM/LastFMSettings.swift:15`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:42`
- SpotifySettings: `Backend/Search/SpotifySettings.swift:28`

### isEmpty (5 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:14`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:57`
- ArtistCredit: `Core/Search/ArtistCredit.swift:26`
- PlayHistory: `Backend/History/PlayHistory.swift:25`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:32`

### isEnabled (4 types)

- LNPopupSkipGate: `Views/NowPlaying/LNPopupSkipInstaller.swift:27`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:112`
- SpotifySettings: `Backend/Search/SpotifySettings.swift:22`
- SpotifySettings.Keys: `Backend/Search/SpotifySettings.swift:40`

### isExplicit (8 types)

- ApplePageCard: `Core/Search/ArtistPage.swift:8`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:95`
- MediaItem: `Core/Models/MusicModels.swift:36`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:63`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:12`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:9`
- Song: `Backend/Models/Models.swift:46`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:88`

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
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:536`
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
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:547`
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
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:85`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### lastError (3 types)

- ProviderHealth: `Backend/Search/SearchProvider.swift:43`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:16`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:9`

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

### list (8 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:44`, `Views/Shared/ExplicitBadge.swift:48`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:101`
- ListPlayOrigin: `Core/Playback/ListBackdrop.swift:4`
- RecentSearches: `Backend/Search/RecentSearches.swift:9`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:74`
- SocialChats: `Views/Social/SocialChats.swift:15`
- SocialFriends.People: `Backend/Create/SocialFriends.swift:26`
- SongShown: `Core/SongState/SongState.swift:72`

### load (17 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### merge (4 types)

- CatalogMerge: `Backend/Search/CatalogMerge.swift:9`
- ImportBatch: `Core/Import/ImportBatch.swift:4`
- LibraryWriter: `Backend/State/LibraryState.swift:38`
- ScanProgressList: `Core/Library/ScanProgressList.swift:21`

### metadataPriority (3 types)

- MediaItem: `Backend/Search/SearchProvider.swift:341`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:70`
- SearchProviderID: `Backend/Search/SearchProvider.swift:21`

### module (3 types)

- ModuleReviewSheet: `Views/Settings/ModuleReviewSheet.swift:4`
- NetworkLedger: `Core/History/NetworkLedger.swift:30`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:88`

### motion (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:251`
- Covers: `Backend/Artwork/Covers.swift:139`
- Toast: `Views/Shared/Toast.swift:10`

### notes (4 types)

- AppleSearchSuggestions.AlbumFacts: `Backend/Search/AppleSearchSuggestions.swift:112`
- ListeningRow: `Core/Shared/ListeningRow.swift:4`
- SocialNotesRow: `Views/Social/SocialView.swift:290`
- SocialSample: `Views/Social/SocialSample.swift:254`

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

### parse (9 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:76`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:203`, `Backend/Search/AppleSearchRanking.swift:207`
- FLACTags: `Core/AudioFiles/FLACTags.swift:58`
- LRCParser: `Core/Lyrics/LRCParser.swift:4`
- OverpassRoads: `Core/History/RoadLimits.swift:75`
- RoadManifest: `Core/History/RoadPack.swift:64`
- RoadPack: `Core/History/RoadPack.swift:28`
- SpeedLimit: `Core/History/RoadLimits.swift:7`
- TTMLParser: `Backend/Lyrics/TTMLParser.swift:4`

### photo (3 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:138`, `Core/Search/ArtistPhotoRules.swift:143`, `Core/Search/ArtistPhotoRules.swift:148`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:30`
- TrackerArtistPhotos: `Views/Trackers/TrackerArtistPhotos.swift:6`

### pixels (5 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:119`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:10`
- Covers: `Backend/Artwork/Covers.swift:39`
- ImageKey: `Backend/Artwork/ImageStore.swift:42`
- PictureAddress: `Core/Artwork/PictureAddress.swift:19`

### play (6 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:77`
- MusicVideoPlayer: `Backend/Search/CatalogProviders.swift:181`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:288`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:226`
- SavedMatches: `Backend/Search/SavedMatches.swift:18`
- SocialPlay: `Views/Social/SocialSample.swift:108`, `Views/Social/SocialSample.swift:124`

### playlist (7 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:93`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:110`

### position (5 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:41`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:25`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:79`
- ListeningSession: `Core/History/ListeningSession.swift:37`
- PlayerSnapshot: `Core/History/ListeningSession.swift:90`

### positions (2 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:37`
- ArtistSongIndex: `Backend/State/LibraryArtistIndex.swift:28`

### provider (3 types)

- OnlineAlbum: `Backend/Search/SearchProvider.swift:56`
- OnlineArtist: `Backend/Search/SearchProvider.swift:97`
- OnlineVideo: `Backend/Search/SearchProvider.swift:107`

### rank (6 types)

- CoverShade: `Core/Library/AlbumOrder.swift:71`
- DownloadJobRows: `Core/Downloads/DownloadJobSnapshot.swift:36`
- SearchService: `Backend/Search/SearchService.swift:775`
- SocialChartRow: `Views/Social/SocialProfile.swift:733`
- SocialRank: `Views/Social/SocialProfile.swift:723`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:785`

### ranked (3 types)

- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:97`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:39`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:86`

### ranking (2 types)

- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:84`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:54`

### remembering (2 types)

- LibraryPinList: `Core/Library/LibraryPinList.swift:87`
- RecentSearches: `Backend/Search/RecentSearches.swift:13`

### reorder (4 types)

- LibraryPins: `Views/Library/LibraryPins.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:58`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:78`
- SearchService: `Backend/Search/SearchService.swift:523`

### resolved (4 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:102`, `Backend/Search/AlbumFactsStore.swift:106`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:9`
- PrivateSymbol: `Backend/Support/PrivateSymbol.swift:20`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:6`

### results (3 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:13`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:83`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:31`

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
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:51`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:67`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:103`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:142`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/SavedData/SavedFile.swift:94`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:145`

### score (2 types)

- SearchRelevance: `Backend/Search/SearchProvider.swift:356`
- SongComment: `Views/NowPlaying/SongComments.swift:29`

### search (10 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LibraryFiles: `Backend/State/LibraryFiles.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:890`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:446`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:20`
- SearchProvider: `Backend/Search/SearchProvider.swift:156`
- SearchService: `Backend/Search/SearchService.swift:126`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:14`

### searchAlbums (2 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:105`
- SearchProvider: `Backend/Search/SearchProvider.swift:158`

### searchLimit (2 types)

- SocialFriends: `Backend/Create/SocialFriends.swift:123`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:50`

### sections (3 types)

- Album: `Backend/Models/Models.swift:108`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:26`
- SearchService: `Backend/Search/SearchService.swift:17`

### session (5 types)

- CreateService: `Backend/Create/CreateService.swift:104`
- CreateService.Keys: `Backend/Create/CreateService.swift:127`
- HistoryStore: `Backend/History/HistoryStore.swift:563`
- SearchHTTP: `Backend/Search/SearchProvider.swift:207`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:20`

### shelf (5 types)

- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:55`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:27`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:6`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:304`
- SongComments: `Views/NowPlaying/SongComments.swift:87`

### shelfAlbums (2 types)

- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:190`
- SearchLead: `Core/Search/SearchLead.swift:18`

### snapshot (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:215`, `Backend/SavedData/AppDataRegistry.swift:289`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:72`, `Backend/Search/AppleSearchRanking.swift:184`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:33`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:23`

### song (25 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- CommentMatchOption: `Core/Comments/CommentMatch.swift:15`
- CommentsService: `Backend/Comments/CommentsService.swift:50`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:281`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:214`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:165`
- SocialChats: `Views/Social/SocialChats.swift:43`
- SocialCover: `Views/Social/SocialSample.swift:307`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:46`
- SocialReaction: `Views/Social/SocialSample.swift:64`
- SocialRecap: `Views/Social/SocialSample.swift:94`
- SocialRecapTrack: `Views/Social/SocialSample.swift:77`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:210`
- SongLoading: `Backend/Playback/StartPlayback.swift:90`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- SpeedingMark: `Core/History/Speeding.swift:9`
- StartPlayback: `Backend/Playback/StartPlayback.swift:17`, `Backend/Playback/StartPlayback.swift:29`

### sourceLabel (2 types)

- MediaItem: `Backend/Search/SearchProvider.swift:327`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:52`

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

### suggestions (2 types)

- AppleSearchSuggestions: `Backend/Search/AppleSearchSuggestions.swift:29`
- SearchService: `Backend/Search/SearchService.swift:36`

### trackCount (4 types)

- CreateService.Drop: `Backend/Create/CreateService.swift:24`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:61`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:11`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:40`

### tracks (21 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:667`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:545`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:442`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:274`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:13`
- SocialRecap: `Views/Social/SocialSample.swift:97`
- SocialRecapArtist: `Views/Social/SocialSample.swift:83`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:136`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:30`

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

### videos (2 types)

- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:23`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:401`

### warm (4 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:882`
- CoverColors: `Backend/Library/CoverColors.swift:34`
- SocialPlay: `Views/Social/SocialSample.swift:116`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:27`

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
