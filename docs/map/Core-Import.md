# Core-Import

Folder `Backroom/Core/Import`: 14 files, 34 types, 179 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Search (2), Core-Shared (2), Core-Models (1).

Its types are used from: Backend-Import (31), Views-Settings (12), Backend-Search (4), Core-Create (2), Backend-Create (1), Views-Shared (1), Views-Social (1).

## Files

- `Core/Import/ImportBatch.swift`: DeezerProfile, DeezerProfile.Page, DeezerProfile.Playlist, ImportBatch
- `Core/Import/ImportCapture.swift`: ImportCapture
- `Core/Import/ImportModuleTurn.swift`: ImportModuleTurn
- `Core/Import/ImportPace.swift`: ImportPace
- `Core/Import/ImportPlaylist.swift`: ImportPlaylist
- `Core/Import/ImportWindow.swift`: ImportWindow
- `Core/Import/LibraryImportFile.swift`: ImportMatch, ImportService, ImportedList, ImportedSong, LibraryImportFile, WebImportSite
- `Core/Import/SpotifyImportProblem.swift`: LibraryImportFile (extension), SpotifyImportProblem, WebImportSite (extension)
- `Core/Import/WebSession/DeezerGateway.swift`: DeezerGateway, DeezerGateway.Playlist
- `Core/Import/WebSession/SoundCloudLibrary.swift`: SoundCloudLibrary, SoundCloudLibrary.Entry, SoundCloudLibrary.Page, SoundCloudLibrary.Playlist, SoundCloudLibrary.PlaylistObject
- `Core/Import/WebSession/SpotifyLibrary.swift`: SpotifyLibrary, SpotifyLibrary.Page, SpotifyLibrary.Playlist
- `Core/Import/WebSession/TidalLibrary.swift`: TidalLibrary, TidalLibrary.Page, TidalLibrary.Playlist
- `Core/Import/WebSession/YouTubeMusicLibrary.swift`: YouTubeMusicLibrary, YouTubeMusicLibrary.Page, YouTubeMusicLibrary.Playlist
- `Core/Import/WebSignIn.swift`: WebImportSite (extension), WebSignIn, WebSignIn.Stop

## Types

### DeezerGateway (enum)

Declared: `Core/Import/WebSession/DeezerGateway.swift:3`

Used by 1 files: `Backend/Import/WebSessionImport/DeezerSession.swift` 17

Uses: ImportedSong

- `static let userMethod` (Core/Import/WebSession/DeezerGateway.swift:9)
- `static let favoritesMethod` (Core/Import/WebSession/DeezerGateway.swift:10)
- `static let profileMethod` (Core/Import/WebSession/DeezerGateway.swift:11)
- `static let songsMethod` (Core/Import/WebSession/DeezerGateway.swift:12)
- `static let playlistSongsMethod` (Core/Import/WebSession/DeezerGateway.swift:13)
- `static let batchSize` (Core/Import/WebSession/DeezerGateway.swift:14)
- `static let likedName` (Core/Import/WebSession/DeezerGateway.swift:15)
- `static func user(_ data: Data) -> (id: String, token: String)?` (Core/Import/WebSession/DeezerGateway.swift:34)
- `static func favoriteIDs(_ data: Data) -> [String]?` (Core/Import/WebSession/DeezerGateway.swift:40)
- `static func batches(_ ids: [String]) -> [[String]]` (Core/Import/WebSession/DeezerGateway.swift:45)
- `static func playlists(_ data: Data) -> [Playlist]?` (Core/Import/WebSession/DeezerGateway.swift:49)
- `static func songs(_ data: Data) -> [ImportedSong]?` (Core/Import/WebSession/DeezerGateway.swift:58)
- `static func body(_ arguments: [String: Any]) -> String?` (Core/Import/WebSession/DeezerGateway.swift:70)
- `static func playlistsArgs(user: String) -> String?` (Core/Import/WebSession/DeezerGateway.swift:74)
- `static func playlistArgs(id: String) -> String?` (Core/Import/WebSession/DeezerGateway.swift:78)
- `static func songsArgs(ids: [String]) -> String?` (Core/Import/WebSession/DeezerGateway.swift:82)
- `static var favoritesArgs: String?` (Core/Import/WebSession/DeezerGateway.swift:86)

### DeezerGateway.Playlist (struct)

Declared: `Core/Import/WebSession/DeezerGateway.swift:4`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `let id: String` (Core/Import/WebSession/DeezerGateway.swift:5)
- `let title: String` (Core/Import/WebSession/DeezerGateway.swift:6)

### DeezerProfile (enum)

Declared: `Core/Import/ImportBatch.swift:30`

Used by 2 files: `Backend/Import/DeezerClient.swift` 7, `Views/Settings/ImportLibraryView.swift` 1

Uses: ImportBatch, ImportedList, ImportedSong

- `static let apiHost` (Core/Import/ImportBatch.swift:41)
- `static func userID(_ link: String) -> String?` (Core/Import/ImportBatch.swift:43)
- `static func playlists(_ data: Data) -> Page<Playlist>?` (Core/Import/ImportBatch.swift:54)
- `static func tracks(_ data: Data) -> Page<ImportedSong>?` (Core/Import/ImportBatch.swift:64)

### DeezerProfile.Page (struct)

Declared: `Core/Import/ImportBatch.swift:31`

Used by: not traced (another type has the same name).

Uses: ImportBatch, ImportedList, ImportedSong

- `var items: [Item]` (Core/Import/ImportBatch.swift:32)
- `var next: URL?` (Core/Import/ImportBatch.swift:33)

### DeezerProfile.Playlist (struct)

Declared: `Core/Import/ImportBatch.swift:36`

Used by: not traced (another type has the same name).

Uses: ImportBatch, ImportedList, ImportedSong

- `let id: String` (Core/Import/ImportBatch.swift:37)
- `let title: String` (Core/Import/ImportBatch.swift:38)

### ImportBatch (enum)

Declared: `Core/Import/ImportBatch.swift:3`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 2

Uses: DeezerProfile, ImportedList, ImportedSong

- `static func merge(_ batches: [[ImportedList]]) -> [ImportedList]` (Core/Import/ImportBatch.swift:4)
- `static func songCount(_ lists: [ImportedList]) -> Int` (Core/Import/ImportBatch.swift:21)

### ImportCapture (enum)

Declared: `Core/Import/ImportCapture.swift:3`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 4

Uses: ImportedList, LibraryImportFile

- `static let largestFile` (Core/Import/ImportCapture.swift:4)
- `static func accepts(mimeType: String?, fileName: String?) -> Bool` (Core/Import/ImportCapture.swift:11)
- `static func lists(_ data: Data, fileName: String) -> [ImportedList]` (Core/Import/ImportCapture.swift:20)
- `static func storedEntries(_ data: Data) -> [(name: String, data: Data)]` (Core/Import/ImportCapture.swift:28)

### ImportMatch (enum)

Declared: `Core/Import/LibraryImportFile.swift:310`

Used by 2 files: `Backend/Import/LibraryImporter.swift` 1, `Core/Create/SocialSongFind.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportService, ImportedList, ImportedSong, LibraryImportFile, WebImportSite

- `static func best(_ song: ImportedSong, among candidates: [(title: String, artist: String)]) -> Int?` (Core/Import/LibraryImportFile.swift:311)

### ImportModuleTurn (struct)

Declared: `Core/Import/ImportModuleTurn.swift:3`

Used by 1 files: `Backend/Import/LibraryImporter.swift` 4

- `let order: [String]` (Core/Import/ImportModuleTurn.swift:4)
- `private(set) var out: Set<String>` (Core/Import/ImportModuleTurn.swift:5)
- `private(set) var tried: Set<String>` (Core/Import/ImportModuleTurn.swift:6)
- `init(order: [String])` (Core/Import/ImportModuleTurn.swift:8)
- `var next: String?` (Core/Import/ImportModuleTurn.swift:13)
- `func next(skipping tried: Set<String>) -> String?` (Core/Import/ImportModuleTurn.swift:17)
- `var anyLeft: Bool` (Core/Import/ImportModuleTurn.swift:21)
- `mutating func newSong()` (Core/Import/ImportModuleTurn.swift:25)
- `mutating func noMatch(in module: String)` (Core/Import/ImportModuleTurn.swift:29)
- `mutating func giveUp(on module: String)` (Core/Import/ImportModuleTurn.swift:33)
- `static let noModules` (Core/Import/ImportModuleTurn.swift:37)
- `static func stopped(names: [String]) -> String` (Core/Import/ImportModuleTurn.swift:39)

### ImportPace (struct)

Declared: `Core/Import/ImportPace.swift:3`

Used by 5 files: `Backend/Import/LibraryImporter.swift` 3, `Backend/Import/WebSessionImport/SpotifySession.swift` 1, `Backend/Search/SpotifyClient.swift` 2, `Core/Import/SpotifyImportProblem.swift` 3, `Views/Settings/ImportLibraryView.swift` 1

- `static let window: TimeInterval` (Core/Import/ImportPace.swift:4)
- `static let longestBackoff: TimeInterval` (Core/Import/ImportPace.swift:5)
- `static let refusalsInARow` (Core/Import/ImportPace.swift:6)
- `let perMinute: Double?` (Core/Import/ImportPace.swift:8)
- `private(set) var tokens: Double` (Core/Import/ImportPace.swift:9)
- `private(set) var checked: Date` (Core/Import/ImportPace.swift:10)
- `private(set) var heldUntil: Date?` (Core/Import/ImportPace.swift:11)
- `private(set) var refusals` (Core/Import/ImportPace.swift:12)
- `init(now: Date, perMinute: Double? = nil)` (Core/Import/ImportPace.swift:14)
- `var givenUp: Bool` (Core/Import/ImportPace.swift:20)
- `mutating func take(now: Date) -> TimeInterval` (Core/Import/ImportPace.swift:24)
- `func isHeld(now: Date) -> Bool` (Core/Import/ImportPace.swift:36)
- `mutating func answered()` (Core/Import/ImportPace.swift:40)
- `mutating func refused(retryAfter: TimeInterval?, now: Date)` (Core/Import/ImportPace.swift:44)
- `static func retryAfter(_ header: String?, now: Date) -> TimeInterval?` (Core/Import/ImportPace.swift:62)
- `static func retryAfter(inMessage message: String) -> TimeInterval?` (Core/Import/ImportPace.swift:73)
- `static func secondsLeft(until: Date, now: Date) -> Int` (Core/Import/ImportPace.swift:84)
- `static func line(done: Int, total: Int, waitingFor name: String?, until: Date?, now: Date) -> String` (Core/Import/ImportPace.swift:88)

### ImportPlaylist (struct)

Declared: `Core/Import/ImportPlaylist.swift:3`

Used by 1 files: `Backend/Import/LibraryImporter.swift` 1

Uses: MediaItem

- `mutating func open() -> (id: UUID, created: Bool)` (Core/Import/ImportPlaylist.swift:7)
- `mutating func keep(_ item: MediaItem)` (Core/Import/ImportPlaylist.swift:14)
- `mutating func save() -> (items: [MediaItem], id: UUID)?` (Core/Import/ImportPlaylist.swift:18)
- `mutating func close()` (Core/Import/ImportPlaylist.swift:25)
- `mutating func reset()` (Core/Import/ImportPlaylist.swift:29)

### ImportService (enum)

Declared: `Core/Import/LibraryImportFile.swift:60`

Used by 2 files: `Backend/Import/ImportAppIcons.swift` 4, `Views/Settings/ImportLibraryView.swift` 3

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportedList, ImportedSong, LibraryImportFile, WebImportSite

Cases: spotify, appleMusic, youtubeMusic, tidal, deezer, soundcloud

- `var id: String` (Core/Import/LibraryImportFile.swift:68)
- `var appStoreID: String` (Core/Import/LibraryImportFile.swift:70)
- `init?(appStoreID: String)` (Core/Import/LibraryImportFile.swift:81)
- `var steps: [String]` (Core/Import/LibraryImportFile.swift:86)
- `var webSite: WebImportSite?` (Core/Import/LibraryImportFile.swift:122)
- `var fallbackSite: WebImportSite?` (Core/Import/LibraryImportFile.swift:132)
- `var readsLink: Bool` (Core/Import/LibraryImportFile.swift:133)
- `var readsExportFile: Bool` (Core/Import/LibraryImportFile.swift:134)
- `var readsDeezerProfile: Bool` (Core/Import/LibraryImportFile.swift:135)
- `var readsPhone: Bool` (Core/Import/LibraryImportFile.swift:136)

### ImportWindow (struct)

Declared: `Core/Import/ImportWindow.swift:3`

Used by 1 files: `Backend/Import/LibraryImporter.swift` 1

- `static let songsAtOnce` (Core/Import/ImportWindow.swift:4)
- `let count: Int` (Core/Import/ImportWindow.swift:6)
- `let width: Int` (Core/Import/ImportWindow.swift:7)
- `private(set) var started` (Core/Import/ImportWindow.swift:8)
- `private(set) var handedOut` (Core/Import/ImportWindow.swift:9)
- `private(set) var landed: Set<Int>` (Core/Import/ImportWindow.swift:10)
- `init(count: Int, width: Int = songsAtOnce)` (Core/Import/ImportWindow.swift:12)
- `var inFlight: Int` (Core/Import/ImportWindow.swift:17)
- `var isDone: Bool` (Core/Import/ImportWindow.swift:21)
- `mutating func start() -> [Int]` (Core/Import/ImportWindow.swift:25)
- `mutating func land(_ index: Int) -> [Int]` (Core/Import/ImportWindow.swift:34)

### ImportedList (struct)

Declared: `Core/Import/LibraryImportFile.swift:10`

Used by 12 files: `Backend/Import/DeezerClient.swift` 4, `Backend/Import/LibraryImporter.swift` 6, `Backend/Import/WebSessionImport/DeezerSession.swift` 4, `Backend/Import/WebSessionImport/SoundCloudSession.swift` 4, `Backend/Import/WebSessionImport/SpotifySession.swift` 4, `Backend/Import/WebSessionImport/TidalSession.swift` 4, `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 4, `Backend/Search/SpotifyClient.swift` 3, `Core/Import/ImportBatch.swift` 5, `Core/Import/ImportCapture.swift` 1, `Views/Settings/ExportifyImportView.swift` 7, `Views/Settings/ImportLibraryView.swift` 1

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedSong, LibraryImportFile, WebImportSite

- `var name: String` (Core/Import/LibraryImportFile.swift:11)
- `var songs: [ImportedSong]` (Core/Import/LibraryImportFile.swift:12)

### ImportedSong (struct)

Declared: `Core/Import/LibraryImportFile.swift:3`

Used by 14 files: `Backend/Create/SocialSongFinder.swift` 3, `Backend/Import/LibraryImporter.swift` 5, `Backend/Import/WebSessionImport/DeezerSession.swift` 1, `Backend/Import/WebSessionImport/SoundCloudSession.swift` 2, `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 2, `Backend/Search/SpotifyClient.swift` 2, `Core/Create/SocialSongFind.swift` 14, `Core/Import/ImportBatch.swift` 3, `Core/Import/WebSession/DeezerGateway.swift` 2, `Core/Import/WebSession/SoundCloudLibrary.swift` 8, `Core/Import/WebSession/SpotifyLibrary.swift` 3, `Core/Import/WebSession/TidalLibrary.swift` 5, `Core/Import/WebSession/YouTubeMusicLibrary.swift` 4, `Views/Social/SocialSample.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedList, LibraryImportFile, WebImportSite

- `let title: String` (Core/Import/LibraryImportFile.swift:4)
- `let artist: String` (Core/Import/LibraryImportFile.swift:5)
- `var album: String?` (Core/Import/LibraryImportFile.swift:6)
- `var storeID: String?` (Core/Import/LibraryImportFile.swift:7)

### LibraryImportFile (enum)

Declared: `Core/Import/LibraryImportFile.swift:139`; extended: `Core/Import/SpotifyImportProblem.swift:58`

Used by 3 files: `Backend/Import/LibraryImporter.swift` 1, `Core/Import/ImportCapture.swift` 2, `Views/Settings/ImportLibraryView.swift` 3

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportPace, ImportService, ImportedList, ImportedSong, Notice, SpotifyImportProblem, WebImportSite

- `static func lists(_ data: Data, fileName: String) -> [ImportedList]` (Core/Import/LibraryImportFile.swift:145)
- `static func listName(_ fileName: String) -> String` (Core/Import/LibraryImportFile.swift:156)
- `static func spotifyPlaylistID(_ link: String) -> String?` (Core/Import/LibraryImportFile.swift:162)
- `static func rows(_ text: String) -> [[String]]` (Core/Import/LibraryImportFile.swift:182)
- `static func clean(_ lists: [ImportedList]) -> [ImportedList]` (Core/Import/LibraryImportFile.swift:301)
- `static func spotifyLinkProblem(_ text: String?) -> Notice` (Core/Import/SpotifyImportProblem.swift:59)

### SoundCloudLibrary (enum)

Declared: `Core/Import/WebSession/SoundCloudLibrary.swift:3`

Used by 2 files: `Backend/Import/WebSessionImport/SoundCloudSession.swift` 14, `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 2

Uses: ImportedSong

- `static let host` (Core/Import/WebSession/SoundCloudLibrary.swift:28)
- `static let batchSize` (Core/Import/WebSession/SoundCloudLibrary.swift:29)
- `static func clientID(_ text: String) -> String?` (Core/Import/WebSession/SoundCloudLibrary.swift:31)
- `static func clientID(fromAddress address: String) -> String?` (Core/Import/WebSession/SoundCloudLibrary.swift:35)
- `static func authorization(from header: String) -> String?` (Core/Import/WebSession/SoundCloudLibrary.swift:41)
- `static func userID(_ data: Data) -> String?` (Core/Import/WebSession/SoundCloudLibrary.swift:49)
- `static func libraryAddress(clientID: String) -> URL` (Core/Import/WebSession/SoundCloudLibrary.swift:58)
- `static func likesAddress(user: String, clientID: String) -> URL?` (Core/Import/WebSession/SoundCloudLibrary.swift:62)
- `static func playlistAddress(id: String, clientID: String) -> URL?` (Core/Import/WebSession/SoundCloudLibrary.swift:66)
- `static func tracksAddress(ids: [String], clientID: String) -> URL?` (Core/Import/WebSession/SoundCloudLibrary.swift:70)
- `static func batches(_ ids: [String]) -> [[String]]` (Core/Import/WebSession/SoundCloudLibrary.swift:75)
- `static func likes(_ data: Data) -> Page<ImportedSong>?` (Core/Import/WebSession/SoundCloudLibrary.swift:79)
- `static func libraryPlaylists(_ data: Data) -> Page<Playlist>?` (Core/Import/WebSession/SoundCloudLibrary.swift:84)
- `static func playlist(_ data: Data) -> PlaylistObject?` (Core/Import/WebSession/SoundCloudLibrary.swift:93)
- `static func tracksByID(_ data: Data) -> [String: ImportedSong]?` (Core/Import/WebSession/SoundCloudLibrary.swift:102)
- `static func songs(_ list: PlaylistObject, resolved: [String: ImportedSong]) -> [ImportedSong]` (Core/Import/WebSession/SoundCloudLibrary.swift:111)

### SoundCloudLibrary.Entry (enum)

Declared: `Core/Import/WebSession/SoundCloudLibrary.swift:14`

Used by: not traced (another type has the same name).

Uses: ImportedSong, SoundCloudLibrary.PlaylistObject

Cases: song, stub

### SoundCloudLibrary.Page (struct)

Declared: `Core/Import/WebSession/SoundCloudLibrary.swift:9`

Used by: not traced (another type has the same name).

Uses: ImportedSong, SoundCloudLibrary.PlaylistObject

- `var items: [Item]` (Core/Import/WebSession/SoundCloudLibrary.swift:10)
- `var next: URL?` (Core/Import/WebSession/SoundCloudLibrary.swift:11)

### SoundCloudLibrary.Playlist (struct)

Declared: `Core/Import/WebSession/SoundCloudLibrary.swift:4`

Used by: not traced (another type has the same name).

Uses: ImportedSong, SoundCloudLibrary.PlaylistObject

- `let id: String` (Core/Import/WebSession/SoundCloudLibrary.swift:5)
- `let title: String?` (Core/Import/WebSession/SoundCloudLibrary.swift:6)

### SoundCloudLibrary.PlaylistObject (struct)

Declared: `Core/Import/WebSession/SoundCloudLibrary.swift:19`

Used by: no other file.

Uses: ImportedSong

- `var title: String?` (Core/Import/WebSession/SoundCloudLibrary.swift:20)
- `var entries: [Entry]` (Core/Import/WebSession/SoundCloudLibrary.swift:21)
- `var stubIDs: [String]` (Core/Import/WebSession/SoundCloudLibrary.swift:23)

### SpotifyImportProblem (enum)

Declared: `Core/Import/SpotifyImportProblem.swift:3`

Used by 3 files: `Backend/Import/WebSessionImport/SpotifySession.swift` 5, `Backend/Search/SpotifyClient.swift` 2, `Views/Settings/ImportLibraryView.swift` 1

Uses: ImportPace, LibraryImportFile, Notice, WebImportSite

Cases: noAppKey, notReadable, limited, unreachable, answered

- `static let longestWait` (Core/Import/SpotifyImportProblem.swift:10)
- `static let refusalsInARow` (Core/Import/SpotifyImportProblem.swift:11)
- `static func of(status: Int, retryAfter: TimeInterval?) -> SpotifyImportProblem?` (Core/Import/SpotifyImportProblem.swift:13)
- `static func wait(retryAfter: TimeInterval?, refusals: Int) -> TimeInterval?` (Core/Import/SpotifyImportProblem.swift:22)
- `var notice: Notice` (Core/Import/SpotifyImportProblem.swift:29)

### SpotifyLibrary (enum)

Declared: `Core/Import/WebSession/SpotifyLibrary.swift:3`

Used by 2 files: `Backend/Import/WebSessionImport/SpotifySession.swift` 10, `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 1

Uses: ImportedSong

- `static let likedName` (Core/Import/WebSession/SpotifyLibrary.swift:14)
- `static let host` (Core/Import/WebSession/SpotifyLibrary.swift:15)
- `static let likedAddress` (Core/Import/WebSession/SpotifyLibrary.swift:16)
- `static let playlistsAddress` (Core/Import/WebSession/SpotifyLibrary.swift:17)
- `static func tracksAddress(playlist id: String) -> URL?` (Core/Import/WebSession/SpotifyLibrary.swift:19)
- `static func bearer(from header: String) -> String?` (Core/Import/WebSession/SpotifyLibrary.swift:24)
- `static func playlists(_ data: Data) -> Page<Playlist>?` (Core/Import/WebSession/SpotifyLibrary.swift:31)
- `static func tracks(_ data: Data) -> Page<ImportedSong>?` (Core/Import/WebSession/SpotifyLibrary.swift:41)

### SpotifyLibrary.Page (struct)

Declared: `Core/Import/WebSession/SpotifyLibrary.swift:9`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `var items: [Item]` (Core/Import/WebSession/SpotifyLibrary.swift:10)
- `var next: URL?` (Core/Import/WebSession/SpotifyLibrary.swift:11)

### SpotifyLibrary.Playlist (struct)

Declared: `Core/Import/WebSession/SpotifyLibrary.swift:4`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `let id: String` (Core/Import/WebSession/SpotifyLibrary.swift:5)
- `let name: String` (Core/Import/WebSession/SpotifyLibrary.swift:6)

### TidalLibrary (enum)

Declared: `Core/Import/WebSession/TidalLibrary.swift:3`

Used by 1 files: `Backend/Import/WebSessionImport/TidalSession.swift` 14

Uses: ImportedSong

- `static let host` (Core/Import/WebSession/TidalLibrary.swift:15)
- `static let sessionAddress` (Core/Import/WebSession/TidalLibrary.swift:16)
- `static let trackLimit` (Core/Import/WebSession/TidalLibrary.swift:17)
- `static let playlistLimit` (Core/Import/WebSession/TidalLibrary.swift:18)
- `static func session(_ data: Data) -> (user: String, country: String)?` (Core/Import/WebSession/TidalLibrary.swift:20)
- `static func favoritesAddress(user: String, country: String, offset: Int) -> URL?` (Core/Import/WebSession/TidalLibrary.swift:38)
- `static func playlistsAddress(user: String, country: String, offset: Int) -> URL?` (Core/Import/WebSession/TidalLibrary.swift:43)
- `static func itemsAddress(playlist: String, country: String, offset: Int) -> URL?` (Core/Import/WebSession/TidalLibrary.swift:48)
- `static func nextOffset(offset: Int, total: Int, limit: Int) -> Int?` (Core/Import/WebSession/TidalLibrary.swift:53)
- `static func favorites(_ data: Data) -> Page<ImportedSong>?` (Core/Import/WebSession/TidalLibrary.swift:57)
- `static func playlistTracks(_ data: Data) -> Page<ImportedSong>?` (Core/Import/WebSession/TidalLibrary.swift:62)
- `static func playlists(_ data: Data) -> Page<Playlist>?` (Core/Import/WebSession/TidalLibrary.swift:71)

### TidalLibrary.Page (struct)

Declared: `Core/Import/WebSession/TidalLibrary.swift:9`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `var items: [Item]` (Core/Import/WebSession/TidalLibrary.swift:10)
- `var total: Int` (Core/Import/WebSession/TidalLibrary.swift:11)
- `var offset: Int` (Core/Import/WebSession/TidalLibrary.swift:12)

### TidalLibrary.Playlist (struct)

Declared: `Core/Import/WebSession/TidalLibrary.swift:4`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `let id: String` (Core/Import/WebSession/TidalLibrary.swift:5)
- `let title: String` (Core/Import/WebSession/TidalLibrary.swift:6)

### WebImportSite (enum)

Declared: `Core/Import/LibraryImportFile.swift:15`; extended: `Core/Import/SpotifyImportProblem.swift:47`, `Core/Import/WebSignIn.swift:60`

Used by 2 files: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 4, `Views/Settings/ExportifyImportView.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportPace, ImportService, ImportedList, ImportedSong, LibraryImportFile, Notice, SpotifyImportProblem, WebSignIn, WebSignIn.Stop

Cases: exportify, tuneMyMusic, youtubeMusic, spotify, soundcloud, tidal, deezer

- `var readsSession: Bool` (Core/Import/LibraryImportFile.swift:17)
- `var address: URL` (Core/Import/LibraryImportFile.swift:19)
- `var title: String` (Core/Import/LibraryImportFile.swift:31)
- `var tip: String?` (Core/Import/LibraryImportFile.swift:43)
- `var note: String` (Core/Import/LibraryImportFile.swift:47)
- `var readFailed: Notice` (Core/Import/SpotifyImportProblem.swift:48)
- `var before: String` (Core/Import/WebSignIn.swift:61)

### WebSignIn (enum)

Declared: `Core/Import/WebSignIn.swift:3`

Used by 3 files: `Backend/Import/WebSessionImport/DeezerSession.swift` 1, `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 1, `Views/Settings/ExportifyImportView.swift` 8

Uses: Notice, WebImportSite

- `static func stop(at url: URL?) -> Stop?` (Core/Import/WebSignIn.swift:13)
- `static func trusts(site: WebImportSite, origin: URL?, mainFrame: Bool) -> Bool` (Core/Import/WebSignIn.swift:22)
- `static func failedToLoad(domain: String, code: Int) -> Bool` (Core/Import/WebSignIn.swift:39)
- `static func notice(_ stop: Stop, site: WebImportSite) -> Notice` (Core/Import/WebSignIn.swift:45)

### WebSignIn.Stop (enum)

Declared: `Core/Import/WebSignIn.swift:4`

Used by 2 files: `Views/Settings/ExportifyImportView.swift` 4, `Views/Shared/LoadingRingView.swift` 2

Uses: Notice, WebImportSite

Cases: google, facebook, leavesForApp, didNotLoad

### YouTubeMusicLibrary (enum)

Declared: `Core/Import/WebSession/YouTubeMusicLibrary.swift:3`

Used by 1 files: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 7

Uses: ImportedSong

- `static let likedBrowseID` (Core/Import/WebSession/YouTubeMusicLibrary.swift:14)
- `static let likedName` (Core/Import/WebSession/YouTubeMusicLibrary.swift:15)
- `static let playlistsBrowseID` (Core/Import/WebSession/YouTubeMusicLibrary.swift:16)
- `static func playlists(_ data: Data) -> Page<Playlist>?` (Core/Import/WebSession/YouTubeMusicLibrary.swift:18)
- `static func songs(_ data: Data) -> Page<ImportedSong>?` (Core/Import/WebSession/YouTubeMusicLibrary.swift:30)

### YouTubeMusicLibrary.Page (struct)

Declared: `Core/Import/WebSession/YouTubeMusicLibrary.swift:9`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `var items: [Item]` (Core/Import/WebSession/YouTubeMusicLibrary.swift:10)
- `var next: String?` (Core/Import/WebSession/YouTubeMusicLibrary.swift:11)

### YouTubeMusicLibrary.Playlist (struct)

Declared: `Core/Import/WebSession/YouTubeMusicLibrary.swift:4`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `let browseID: String` (Core/Import/WebSession/YouTubeMusicLibrary.swift:5)
- `let title: String` (Core/Import/WebSession/YouTubeMusicLibrary.swift:6)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### address (4 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:124`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:189`
- PlayedSource: `Core/Playback/PlayedSource.swift:14`
- WebImportSite: `Core/Import/LibraryImportFile.swift:19`

### answered (2 types)

- ImportPace: `Core/Import/ImportPace.swift:40`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:75`

### batchSize (2 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:14`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:29`

### batches (2 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:45`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:75`

### before (3 types)

- PlaylistChangeInput: `Core/History/HistoryModels.swift:140`
- PlaylistEdit: `Core/Library/PlaylistBook.swift:5`
- WebImportSite: `Core/Import/WebSignIn.swift:61`

### checked (3 types)

- CleanText: `Core/Clean/CleanRun.swift:174`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:17`
- ImportPace: `Core/Import/ImportPace.swift:10`

### clientID (3 types)

- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:31`, `Core/Import/WebSession/SoundCloudLibrary.swift:35`
- SpotifySettings: `Backend/Search/SpotifySettings.swift:8`
- SpotifySettings.Keys: `Backend/Search/SpotifySettings.swift:38`

### close (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:25`
- PresentedSheets: `Views/Shared/PresentedSheets.swift:5`
- SearchView: `Views/Search/SearchView.swift:46`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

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

### entries (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:4`
- CacheRow: `Backend/Support/WorkActivity.swift:166`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:684`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:31`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:12`
- SoundCloudLibrary.PlaylistObject: `Core/Import/WebSession/SoundCloudLibrary.swift:21`
- ZIPDirectory: `Core/Library/ZIPDirectory.swift:24`

### failedToLoad (2 types)

- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:13`
- WebSignIn: `Core/Import/WebSignIn.swift:39`

### favorites (7 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:240`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:550`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:138`
- SongShown.State: `Core/SongState/SongState.swift:23`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:57`

### host (8 types)

- NetworkHost: `Core/History/NetworkLedger.swift:13`
- NetworkVisit: `Core/History/NetworkLedger.swift:4`
- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:41`
- RoadPack: `Core/History/RoadPack.swift:10`
- RoadPacks: `Backend/History/RoadPacks.swift:36`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:28`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:15`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:15`

### isDone (2 types)

- ImportWindow: `Core/Import/ImportWindow.swift:21`
- PlayHistoryStore.Landing: `Backend/Library/PlayHistoryStore.swift:27`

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

### keep (9 types)

- Covers: `Backend/Artwork/Covers.swift:184`, `Backend/Artwork/Covers.swift:192`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:167`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:161`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:166`
- QueueScrollAnchor: `Core/Playback/QueueScrollAnchor.swift:4`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### land (2 types)

- ImportWindow: `Core/Import/ImportWindow.swift:34`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:49`

### landed (4 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+LightPage.swift:9`
- ImportWindow: `Core/Import/ImportWindow.swift:10`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:164`
- SocialRecapAlbum: `Views/Social/SocialRecapReveal.swift:88`

### likedName (3 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:15`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:14`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:15`

### likes (4 types)

- SongComment: `Views/NowPlaying/SongComments.swift:10`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:89`
- SongComments: `Views/NowPlaying/SongComments.swift:187`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:79`

### line (7 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:36`
- CommentNoticeText: `Core/Comments/CommentNotice.swift:48`
- ImportPace: `Core/Import/ImportPace.swift:88`
- NetworkLedger: `Core/History/NetworkLedger.swift:58`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:6`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:8`
- VersionRow: `Views/History/PlaylistHistoryView.swift:140`

### lists (3 types)

- ImportCapture: `Core/Import/ImportCapture.swift:20`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:145`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:10`

### longestWait (2 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:23`, `Core/Shared/StoreLookup.swift:26`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:10`

### merge (4 types)

- CatalogMerge: `Backend/Search/CatalogMerge.swift:9`
- ImportBatch: `Core/Import/ImportBatch.swift:4`
- LibraryWriter: `Backend/State/LibraryState.swift:38`
- ScanProgressList: `Core/Library/ScanProgressList.swift:21`

### newSong (2 types)

- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:25`
- PendingComment: `Core/Comments/CommentWire.swift:212`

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

### note (9 types)

- Activity: `Backend/Support/WorkActivity.swift:88`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:111`
- DescriptionSource: `Core/Search/DescriptionSource.swift:23`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- NetworkActivity: `Backend/History/RoadPacks.swift:16`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`
- WebImportSite: `Core/Import/LibraryImportFile.swift:47`

### notice (8 types)

- CommentNoticeRow: `Views/Social/CommentNoticeRows.swift:40`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:38`
- InboxFriendRow: `Views/Social/InboxNoticeRows.swift:76`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:7`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:29`
- WebSignIn: `Core/Import/WebSignIn.swift:45`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:7`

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

### offset (7 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:37`
- CleanPrintCompare: `Core/Clean/CleanPrint.swift:67`
- CleanPrintMatch: `Core/Clean/CleanPrint.swift:53`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:104`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:12`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:44`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:12`

### open (10 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:7`
- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:134`, `Views/Album/AlbumZoomPush.swift:164`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:11`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:218`
- SocialPush: `Views/Social/SocialView.swift:117`
- SocialRoute: `Views/Social/SocialView.swift:137`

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

### playlist (7 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:93`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:110`

### playlistAddress (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:168`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:66`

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

### playlistsAddress (2 types)

- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:17`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:43`

### refusalsInARow (2 types)

- ImportPace: `Core/Import/ImportPace.swift:6`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:11`

### refused (2 types)

- ImportPace: `Core/Import/ImportPace.swift:44`
- NetworkLedger: `Core/History/NetworkLedger.swift:34`

### reset (2 types)

- ImportPlaylist: `Core/Import/ImportPlaylist.swift:29`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:205`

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

### session (5 types)

- CreateService: `Backend/Create/CreateService.swift:104`
- CreateService.Keys: `Backend/Create/CreateService.swift:127`
- HistoryStore: `Backend/History/HistoryStore.swift:563`
- SearchHTTP: `Backend/Search/SearchProvider.swift:207`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:20`

### songCount (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:6`
- ImportBatch: `Core/Import/ImportBatch.swift:21`
- OperationText: `Core/History/OperationText.swift:8`

### started (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:10`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:74`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- ImportWindow: `Core/Import/ImportWindow.swift:8`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:74`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:156`

### steps (4 types)

- CleanRun: `Core/Clean/CleanRun.swift:102`
- ImportService: `Core/Import/LibraryImportFile.swift:86`
- TourController: `Views/Onboarding/Tour.swift:102`
- TrailFilter: `Core/History/TrailFilter.swift:37`

### stop (9 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:337`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:269`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:162`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`
- WebSignIn: `Core/Import/WebSignIn.swift:13`

### storeID (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:495`
- ApplePageCard: `Core/Search/ArtistPage.swift:9`
- ImportedSong: `Core/Import/LibraryImportFile.swift:7`

### take (5 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:12`
- ImportPace: `Core/Import/ImportPace.swift:24`
- ListenClock: `Core/Playback/ListenClock.swift:22`
- TrailFilter: `Core/History/TrailFilter.swift:53`
- Work.Latch: `Backend/Work/Work.swift:17`

### tip (3 types)

- LoadingRing.Pose: `Core/Shared/LoadingRing.swift:6`
- SlidingPageTitle: `Views/Shared/SwipePager.swift:429`
- WebImportSite: `Core/Import/LibraryImportFile.swift:43`

### total (6 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:9`
- LibraryImport: `Core/Library/LibraryArchive.swift:35`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:12`
- NetworkLedger: `Core/History/NetworkLedger.swift:75`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:34`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:11`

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

### tracksAddress (2 types)

- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:70`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:19`

### user (4 types)

- DeezerGateway: `Core/Import/WebSession/DeezerGateway.swift:34`
- Lantern.Pass: `Backend/Support/Lantern.swift:16`
- SongComment: `Views/NowPlaying/SongComments.swift:5`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:67`

### userID (4 types)

- DeezerProfile: `Core/Import/ImportBatch.swift:43`
- SocialFriends: `Backend/Create/SocialFriends.swift:223`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:83`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:49`

### wait (3 types)

- CacheMisses: `Core/Shared/StoreLookup.swift:83`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:22`
- Work.Latch: `Backend/Work/Work.swift:21`

### width (9 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:35`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:37`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:6`
- GlassRimRing: `Views/Shared/ArtworkView.swift:157`
- ImportWindow: `Core/Import/ImportWindow.swift:7`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:250`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:15`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:10`
- TrailingFade: `Views/Shared/TrailingFade.swift:4`

### window (5 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:41`
- ImportPace: `Core/Import/ImportPace.swift:4`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:72`
- SessionArtists: `Core/History/SessionArtists.swift:12`
- StatsGraphView: `Views/Stats/StatsGraph.swift:10`
