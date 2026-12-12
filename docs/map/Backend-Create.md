# Backend-Create

Folder `Backroom/Backend/Create`: 4 files, 26 types, 157 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Library (5), Backend-Support (4), Backend-Playback (3), Core-Shared (3), Backend-Store (2), Core-Models (2), Backend-Search (1), Backend-State (1), Core-Clean (1), Core-Create (1), Core-Import (1), Core-Support (1).

Its types are used from: Views-Social (25), Views-Settings (13), Views-Album (12), Views-NowPlaying (10), Views-Shared (9), Views-Library (8), Views-Create (7), Backend-Support (5), Views-History (5), Backend-Store (4), Views-Artist (4), App (3), Backend-Playback (3), Debug (3), Views-Lyrics (3), Views-Onboarding (3), Views-QueueTab (3), Views-Stats (3), Backend-Clean (2), Views-Trackers (2), Backend-Artwork (1), Backend-Settings (1), Views-MCUIHost (1), Views-Search (1).

## Files

- `Backend/Create/CreateService.swift`: AccountStorage, AccountStorage.CodingKeys, CleanMapRow, CleanMapRow.CodingKeys, CreateService, CreateService (extension), CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, CreateService.Session, CreateService.Track
- `Backend/Create/OwnAvatar.swift`: AvatarPhoto, OwnAvatar
- `Backend/Create/SocialFriends.swift`: SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Listen.CodingKeys, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person, SocialFriends.Person (extension), SocialFriends.Person.CodingKeys, SocialFriends.Settings, SocialFriends.Settings.CodingKeys, SocialFriends.Song, SocialFriends.State
- `Backend/Create/SocialSongFinder.swift`: SocialSongFinder, Store (extension)

## Types

### AccountStorage (struct)

Declared: `Backend/Create/CreateService.swift:676`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: CleanFade, CleanMapRow, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

- `let usedBytes: Int64` (Backend/Create/CreateService.swift:677)
- `let limitBytes: Int64` (Backend/Create/CreateService.swift:678)
- `var text: String?` (Backend/Create/CreateService.swift:685)

### AccountStorage.CodingKeys (enum)

Declared: `Backend/Create/CreateService.swift:680`

Used by: not traced (another type has the same name).

Uses: CleanFade, CleanMapRow, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

Cases: usedBytes, limitBytes

### AvatarPhoto (enum)

Declared: `Backend/Create/OwnAvatar.swift:4`

Used by: no other file.

Uses: CreateService, ImageStore, OwnAvatar, Work

- `static let side` (Backend/Create/OwnAvatar.swift:5)
- `static let largestBytes` (Backend/Create/OwnAvatar.swift:6)
- `static func jpeg(from data: Data?) -> Data?` (Backend/Create/OwnAvatar.swift:8)

### CleanMapRow (struct)

Declared: `Backend/Create/CreateService.swift:826`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 2

Uses: AccountStorage, CleanFade, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

- `let id: String` (Backend/Create/CreateService.swift:827)
- `let lengthMs: Int` (Backend/Create/CreateService.swift:828)
- `let print: String` (Backend/Create/CreateService.swift:829)
- `let fades: [CleanFade]` (Backend/Create/CreateService.swift:830)
- `let wordCount: Int` (Backend/Create/CreateService.swift:831)
- `let confirmations: Int` (Backend/Create/CreateService.swift:832)
- `let listVersion: Int` (Backend/Create/CreateService.swift:833)

### CleanMapRow.CodingKeys (enum)

Declared: `Backend/Create/CreateService.swift:835`

Used by: not traced (another type has the same name).

Uses: AccountStorage, CleanFade, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

Cases: id, print, fades, confirmations, lengthMs, wordCount, listVersion

### CreateService (class)

Declared: `Backend/Create/CreateService.swift:6`; extended: `Backend/Create/CreateService.swift:696`, `Backend/Create/CreateService.swift:843`

Used by 16 files: `App/BackroomApp.swift` 1, `Backend/Clean/CleanPipeline.swift` 3, `Backend/Create/OwnAvatar.swift` 3, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Backend/Support/Lantern+Device.swift` 5, `Backend/Support/Lantern+Store.swift` 7, `Views/Create/CreateView.swift` 21, `Views/Create/ReportSheet.swift` 2, `Views/Settings/BackendSettingsView.swift` 1, `Views/Shared/AvatarImage.swift` 1, `Views/Social/SocialProfile.swift` 10, `Views/Social/SocialProfileCode.swift` 2, `Views/Social/SocialSettings.swift` 3, `Views/Social/SocialView.swift` 1, `Views/Social/SongShareSheet.swift` 1

Uses: AccountStorage, CleanFade, CleanMapRow, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

- `static let shared` (Backend/Create/CreateService.swift:7)
- `static func friendlyMessage(for error: Error, action: AuthAction) -> Notice?` (Backend/Create/CreateService.swift:74)
- `private(set) var session: Session?` (Backend/Create/CreateService.swift:93)
- `init(keychainPrefix: String = "create.", protocolClasses: [AnyClass] = [])` (Backend/Create/CreateService.swift:136)
- `var isSignedIn: Bool` (Backend/Create/CreateService.swift:164)
- `func sendCode(to email: String, create: Bool = true) async throws` (Backend/Create/CreateService.swift:166)
- `static let callback` (Backend/Create/CreateService.swift:172)
- `var callbackError: Notice?` (Backend/Create/CreateService.swift:173)
- `private(set) var avatarsAvailable` (Backend/Create/CreateService.swift:174)
- `func noteLinkRequested(for email: String, at time: Date = Date())` (Backend/Create/CreateService.swift:179)
- `func handleCallback(_ url: URL) -> Task<Void, Never>?` (Backend/Create/CreateService.swift:193)
- `func verify(email: String, code: String) async throws` (Backend/Create/CreateService.swift:243)
- `func signIn(email: String, password: String) async throws` (Backend/Create/CreateService.swift:250)
- `var savedEmail: String` (Backend/Create/CreateService.swift:257)
- `var savedPassword: String` (Backend/Create/CreateService.swift:258)
- `func remember(email: String, password: String? = nil)` (Backend/Create/CreateService.swift:266)
- `func signUp(email: String, password: String) async throws` (Backend/Create/CreateService.swift:273)
- `func sendPasswordReset(to email: String) async throws` (Backend/Create/CreateService.swift:283)
- `func signOut(purge: Bool = true, everywhere: Bool = false)` (Backend/Create/CreateService.swift:287)
- `func endServerSessions() async` (Backend/Create/CreateService.swift:333)
- `func purgeLocalCreateData()` (Backend/Create/CreateService.swift:387)
- `func deleteAccount() async throws` (Backend/Create/CreateService.swift:435)
- `func store(tokenResponse data: Data, email: String?) throws` (Backend/Create/CreateService.swift:446)
- `func drops() async throws -> [Drop]` (Backend/Create/CreateService.swift:487)
- `func renameDrop(_ id: String, to title: String) async throws` (Backend/Create/CreateService.swift:492)
- `func report(trackID: String, reason: String) async throws` (Backend/Create/CreateService.swift:496)
- `nonisolated static let reportLimit` (Backend/Create/CreateService.swift:500)
- `nonisolated static func reportReason(_ text: String) -> String` (Backend/Create/CreateService.swift:502)
- `func createDrop(title: String) async throws -> Drop` (Backend/Create/CreateService.swift:513)
- `func tracks(in dropID: String) async throws -> [Track]` (Backend/Create/CreateService.swift:522)
- `static let mimeByExtension` (Backend/Create/CreateService.swift:527)
- `func upload(fileAt url: URL, to dropID: String) async throws` (Backend/Create/CreateService.swift:531)
- `static let lanternLimit: Duration` (Backend/Create/CreateService.swift:572)
- `func lanternPass(device: String, nonce: String) async throws -> String?` (Backend/Create/CreateService.swift:574)
- `func lanternClaim(jws: String, device: String, nonce: String) async throws -> String?` (Backend/Create/CreateService.swift:578)
- `func playURL(trackID: String) async throws -> URL` (Backend/Create/CreateService.swift:599)
- `func mediaItem(_ track: Track, dropTitle: String) -> MediaItem` (Backend/Create/CreateService.swift:605)
- `func myStorage() async throws -> AccountStorage?` (Backend/Create/CreateService.swift:697)
- `var socialUserID: String?` (Backend/Create/CreateService.swift:702)
- `func findPeople(_ text: String) async throws -> [SocialFriends.Person]` (Backend/Create/CreateService.swift:706)
- `func people(ids: [String]) async throws -> [SocialFriends.Person]` (Backend/Create/CreateService.swift:711)
- `func socialProfile(_ id: String) async throws -> SocialFriends.Person?` (Backend/Create/CreateService.swift:715)
- `func saveSocialProfile(favorites: [SocialFriends.Song]) async throws` (Backend/Create/CreateService.swift:733)
- `func shareListening(title: String, artist: String) async throws` (Backend/Create/CreateService.swift:739)
- `func clearListening() async throws` (Backend/Create/CreateService.swift:746)
- `func saveGhost(until: String?) async throws` (Backend/Create/CreateService.swift:752)
- `func socialSettings() async throws -> SocialFriends.Settings?` (Backend/Create/CreateService.swift:758)
- `func saveSocialSettings(_ settings: SocialFriends.Settings) async throws` (Backend/Create/CreateService.swift:764)
- `func friendsListening() async throws -> [SocialFriends.Listen]` (Backend/Create/CreateService.swift:769)
- `func friendships() async throws -> [SocialFriends.Friendship]` (Backend/Create/CreateService.swift:775)
- `func requestFriend(_ id: String) async throws` (Backend/Create/CreateService.swift:779)
- `func acceptFriend(_ id: String) async throws` (Backend/Create/CreateService.swift:783)
- `func endFriendship(_ id: String) async throws` (Backend/Create/CreateService.swift:790)
- `func avatarURL(_ path: String) -> URL?` (Backend/Create/CreateService.swift:795)
- `func uploadAvatar(_ jpeg: Data) async throws -> String` (Backend/Create/CreateService.swift:800)
- `func deleteAvatar(_ path: String) async throws` (Backend/Create/CreateService.swift:809)
- `func clearAvatarPath() async throws` (Backend/Create/CreateService.swift:814)
- `var canShareCleanMaps: Bool` (Backend/Create/CreateService.swift:844)
- `func findCleanMaps(isrc: String?, titleKey: String, lengthMs: Int) async throws -> [CleanMapRow]` (Backend/Create/CreateService.swift:846)
- `func submitCleanMap(id: String?, isrc: String?, titleKey: String, lengthMs: Int, print: String, fades: [CleanFade], wordCount: Int, listVersion: Int) async throws` (Backend/Create/CreateService.swift:852)

### CreateService.APIError (struct)

Declared: `Backend/Create/CreateService.swift:37`

Used by 2 files: `Backend/Support/Lantern+Device.swift` 1, `Backend/Support/Lantern+Store.swift` 4

Uses: AccountStorage, CleanFade, CleanMapRow, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

- `let message: String` (Backend/Create/CreateService.swift:38)
- `var status: Int?` (Backend/Create/CreateService.swift:39)
- `var serverText: String?` (Backend/Create/CreateService.swift:40)
- `var code: String?` (Backend/Create/CreateService.swift:41)
- `var errorDescription: String?` (Backend/Create/CreateService.swift:42)
- `static let signInFirst` (Backend/Create/CreateService.swift:44)
- `static let somethingWentWrong` (Backend/Create/CreateService.swift:46)
- `static func httpFailure(status: Int, body: Data) -> APIError` (Backend/Create/CreateService.swift:48)
- `static func httpFailure(status: Int, serverText: String?) -> APIError` (Backend/Create/CreateService.swift:59)

### CreateService.AuthAction (enum)

Declared: `Backend/Create/CreateService.swift:72`

Used by 1 files: `Views/Create/CreateView.swift` 2

Uses: AccountStorage, CleanFade, CleanMapRow, CreateService.APIError, CreateService.Drop, CreateService.Drop.Count, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

Cases: signIn, signUp, reset

### CreateService.Drop (struct)

Declared: `Backend/Create/CreateService.swift:19`

Used by 1 files: `Views/Create/CreateView.swift` 5

Uses: AccountStorage, CleanFade, CleanMapRow, CreateService.APIError, CreateService.AuthAction, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

- `let id: String` (Backend/Create/CreateService.swift:20)
- `var title: String` (Backend/Create/CreateService.swift:21)
- `var tracks: [Count]?` (Backend/Create/CreateService.swift:22)
- `var trackCount: Int` (Backend/Create/CreateService.swift:24)

### CreateService.Drop.Count (struct)

Declared: `Backend/Create/CreateService.swift:23`

Used by: no other file.

Uses: AccountStorage, CleanFade, CleanMapRow, CreateService.APIError, CreateService.AuthAction, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

- `let count: Int` (Backend/Create/CreateService.swift:23)

### CreateService.Session (struct)

Declared: `Backend/Create/CreateService.swift:12`

Used by: not traced (another type has the same name).

Uses: AccountStorage, CleanFade, CleanMapRow, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

- `var accessToken: String` (Backend/Create/CreateService.swift:13)
- `var refreshToken: String` (Backend/Create/CreateService.swift:14)
- `var expiresAt: Date` (Backend/Create/CreateService.swift:15)
- `var email: String?` (Backend/Create/CreateService.swift:16)

### CreateService.Track (struct)

Declared: `Backend/Create/CreateService.swift:27`

Used by: not traced (another type has the same name).

Uses: AccountStorage, CleanFade, CleanMapRow, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, FavoritesStore, Hashing, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, OfflineDownloadManager, PlayHistoryStore, PlaybackSessionStore, PlaylistStore, PreloadStore, SafeLog, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SongLength, Work

- `let id: String` (Backend/Create/CreateService.swift:28)
- `let drop_id: String` (Backend/Create/CreateService.swift:29)
- `let title: String` (Backend/Create/CreateService.swift:30)
- `let artist_text: String?` (Backend/Create/CreateService.swift:31)
- `let duration_s: Double?` (Backend/Create/CreateService.swift:32)
- `var itemID: String` (Backend/Create/CreateService.swift:34)

### OwnAvatar (class)

Declared: `Backend/Create/OwnAvatar.swift:18`

Used by 3 files: `Views/Create/CreateView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1, `Views/Social/SocialProfile.swift` 2

Uses: AvatarPhoto, CreateService, ImageStore, Work

- `static let shared` (Backend/Create/OwnAvatar.swift:19)
- `private(set) var path: String?` (Backend/Create/OwnAvatar.swift:21)
- `private(set) var busy` (Backend/Create/OwnAvatar.swift:22)
- `private(set) var failed` (Backend/Create/OwnAvatar.swift:23)
- `func refresh() async` (Backend/Create/OwnAvatar.swift:27)
- `func choose(_ picked: Data?) async` (Backend/Create/OwnAvatar.swift:36)
- `func remove() async` (Backend/Create/OwnAvatar.swift:57)

### SocialFriends (enum)

Declared: `Backend/Create/SocialFriends.swift:3`

Used by 8 files: `Backend/Create/CreateService.swift` 32, `Views/Settings/BackendSettingsView.swift` 1, `Views/Social/SocialProfile.swift` 27, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialSample.swift` 5, `Views/Social/SocialSettings.swift` 6, `Views/Social/SocialView.swift` 4, `Views/Social/SongShareSheet.swift` 2

- `static let ghostForever` (Backend/Create/SocialFriends.swift:95)
- `static let friendsListeningPath` (Backend/Create/SocialFriends.swift:96)
- `static func date(_ text: String) -> Date?` (Backend/Create/SocialFriends.swift:98)
- `static func ghostToSend(choice: String, until: String, now: Date) -> String?` (Backend/Create/SocialFriends.swift:104)
- `static func stamp(_ date: Date) -> String` (Backend/Create/SocialFriends.swift:111)
- `static func ago(_ started: Date, now: Date) -> String` (Backend/Create/SocialFriends.swift:115)
- `static let searchLimit` (Backend/Create/SocialFriends.swift:123)
- `static let baseFields` (Backend/Create/SocialFriends.swift:124)
- `static func fields(avatar: Bool) -> String` (Backend/Create/SocialFriends.swift:126)
- `static func cleaned(_ text: String) -> String` (Backend/Create/SocialFriends.swift:130)
- `static func searchPath(for text: String, me: String, avatar: Bool = true) -> String?` (Backend/Create/SocialFriends.swift:137)
- `static func isAvatarPath(_ text: String) -> Bool` (Backend/Create/SocialFriends.swift:150)
- `static func checkedID(_ text: String) -> String?` (Backend/Create/SocialFriends.swift:155)
- `static func profilesPath(ids: [String], avatar: Bool = true) -> String?` (Backend/Create/SocialFriends.swift:166)
- `static func profilePath(id: String, avatar: Bool = true) -> String?` (Backend/Create/SocialFriends.swift:175)
- `static func ownRowPath(_ table: String, column: String, me: String) -> String?` (Backend/Create/SocialFriends.swift:180)
- `static func acceptPath(from requester: String, me: String) -> String?` (Backend/Create/SocialFriends.swift:185)
- `static func profileChange(favorites: [Song]) -> [String: Any]` (Backend/Create/SocialFriends.swift:193)
- `static func settingsPath(me: String) -> String?` (Backend/Create/SocialFriends.swift:197)
- `static func pairPath(me: String, other: String) -> String?` (Backend/Create/SocialFriends.swift:205)
- `static func state(of other: String, me: String, in rows: [Friendship]) -> State` (Backend/Create/SocialFriends.swift:211)
- `static func others(me: String, in rows: [Friendship]) -> [String]` (Backend/Create/SocialFriends.swift:219)
- `static func userID(fromAccessToken token: String) -> String?` (Backend/Create/SocialFriends.swift:223)
- `static func expiry(fromAccessToken token: String) -> Date?` (Backend/Create/SocialFriends.swift:227)

### SocialFriends.Friendship (struct)

Declared: `Backend/Create/SocialFriends.swift:41`

Used by 2 files: `Backend/Create/CreateService.swift` 1, `Views/Social/SocialProfile.swift` 2

Uses: SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person, SocialFriends.State

- `let requester: String` (Backend/Create/SocialFriends.swift:42)
- `let addressee: String` (Backend/Create/SocialFriends.swift:43)
- `let status: String` (Backend/Create/SocialFriends.swift:44)

### SocialFriends.Listen (struct)

Declared: `Backend/Create/SocialFriends.swift:82`

Used by 1 files: `Backend/Create/CreateService.swift` 2

Uses: SocialFriends.Friendship, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person, SocialFriends.State

- `let userID: String` (Backend/Create/SocialFriends.swift:83)
- `let title: String` (Backend/Create/SocialFriends.swift:84)
- `let artist: String` (Backend/Create/SocialFriends.swift:85)
- `let startedAt: String` (Backend/Create/SocialFriends.swift:86)

### SocialFriends.Listen.CodingKeys (enum)

Declared: `Backend/Create/SocialFriends.swift:88`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person, SocialFriends.State

Cases: title, artist, userID, startedAt

### SocialFriends.Lossy (struct)

Declared: `Backend/Create/SocialFriends.swift:33`

Used by: no other file.

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialFriends.State

- `let value: Value?` (Backend/Create/SocialFriends.swift:34)
- `init(from decoder: Decoder) throws` (Backend/Create/SocialFriends.swift:36)

### SocialFriends.People (struct)

Declared: `Backend/Create/SocialFriends.swift:25`

Used by 1 files: `Backend/Create/CreateService.swift` 2

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.Person, SocialFriends.State

- `let list: [Person]` (Backend/Create/SocialFriends.swift:26)
- `init(from decoder: Decoder) throws` (Backend/Create/SocialFriends.swift:28)

### SocialFriends.Person (struct)

Declared: `Backend/Create/SocialFriends.swift:9`; extended: `Backend/Create/SocialFriends.swift:243`

Used by 6 files: `Backend/Create/CreateService.swift` 4, `Views/Settings/BackendSettingsView.swift` 1, `Views/Social/SocialProfile.swift` 9, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialSample.swift` 2, `Views/Social/SocialView.swift` 1

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.State

- `let id: String` (Backend/Create/SocialFriends.swift:10)
- `let handle: String?` (Backend/Create/SocialFriends.swift:11)
- `let displayName: String?` (Backend/Create/SocialFriends.swift:12)
- `var favorites: [Song]?` (Backend/Create/SocialFriends.swift:13)
- `var avatarPath: String?` (Backend/Create/SocialFriends.swift:14)
- `var name: String` (Backend/Create/SocialFriends.swift:22)
- `init(from decoder: Decoder) throws` (Backend/Create/SocialFriends.swift:244)

### SocialFriends.Person.CodingKeys (enum)

Declared: `Backend/Create/SocialFriends.swift:16`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.State

Cases: id, handle, favorites, avatarPath, displayName

### SocialFriends.Settings (struct)

Declared: `Backend/Create/SocialFriends.swift:51`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person, SocialFriends.State

- `var friendRequests: Bool` (Backend/Create/SocialFriends.swift:52)
- `var messagesFromNobody: Bool` (Backend/Create/SocialFriends.swift:53)
- `var schoolRankings: Bool` (Backend/Create/SocialFriends.swift:54)
- `init(friendRequests: Bool, messagesFromNobody: Bool, schoolRankings: Bool)` (Backend/Create/SocialFriends.swift:62)
- `init(from decoder: Decoder) throws` (Backend/Create/SocialFriends.swift:68)
- `var row: [String: Any]` (Backend/Create/SocialFriends.swift:75)

### SocialFriends.Settings.CodingKeys (enum)

Declared: `Backend/Create/SocialFriends.swift:56`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person, SocialFriends.State

Cases: friendRequests, whoCanMessage, schoolRankings

### SocialFriends.Song (struct)

Declared: `Backend/Create/SocialFriends.swift:4`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person, SocialFriends.State

- `let title: String` (Backend/Create/SocialFriends.swift:5)
- `let artist: String` (Backend/Create/SocialFriends.swift:6)

### SocialFriends.State (enum)

Declared: `Backend/Create/SocialFriends.swift:47`

Used by 93 files: `App/BackroomApp.swift` 3, `App/ContentView.swift` 8, `Backend/Artwork/ArtworkDownload.swift` 3, `Backend/Playback/StreamAssetLoader.swift` 2, `Backend/Settings/FileDefaults.swift` 2, `Backend/Store/AppDataRegistry.swift` 4, `Backend/Store/ImageStore.swift` 2, `Backend/Store/SavedFile.swift` 4, `Backend/Store/SavedFolder.swift` 2, `Backend/Support/WorkActivity.swift` 2, `Debug/CornersView.swift` 3, `Debug/FreezeLog.swift` 1, `Debug/ScreenPictureSections.swift` 3, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumActionRow.swift` 7, `Views/Album/AlbumBackdrop.swift` 2, `Views/Album/AlbumDetailPieces.swift` 3, `Views/Album/AlbumDetailView.swift` 25, `Views/Album/AlbumEditPanel.swift` 3, `Views/Album/AlbumMergerView.swift` 6, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Album/AlbumSongRow.swift` 1, `Views/Album/LocalAlbumView.swift` 21, `Views/Album/OnlineAlbumView.swift` 11, `Views/Album/TagEditorPopoverView.swift` 12, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/ArtistPhotoView.swift` 1, `Views/Artist/ArtistShelves.swift` 4, `Views/Artist/OnlineArtistView.swift` 33, `Views/Create/CreateView.swift` 27, `Views/Create/ReportSheet.swift` 4, `Views/History/HistorySessionPlays.swift` 8, `Views/History/LibraryChangesView.swift` 12, `Views/History/PlaylistHistoryView.swift` 19, `Views/History/SessionDetailView.swift` 10, `Views/History/SessionsHeader.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 4, `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 8, `Views/Library/LibraryView.swift` 8, `Views/Library/LocalArtistCatalogView.swift` 12, `Views/Library/OnlinePlaylistView.swift` 4, `Views/Library/PinHistoryView.swift` 1, `Views/Library/PlaylistsView.swift` 5, `Views/Lyrics/AttachLyricsSheet.swift` 9, `Views/Lyrics/LyricsPane.swift` 16, `Views/Lyrics/LyricsPopovers.swift` 5, `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 2, `Views/NowPlaying/MarqueeText.swift` 4, `Views/NowPlaying/NativeBackdrop.swift` 1, `Views/NowPlaying/NowPlayingProgressBars.swift` 8, `Views/NowPlaying/NowPlayingView.swift` 29, `Views/NowPlaying/PlaybackMenuContent.swift` 1, `Views/NowPlaying/QueueListView.swift` 4, `Views/NowPlaying/SongCommentsViews.swift` 6, `Views/NowPlaying/TrackInfoPopoverView.swift` 11, `Views/NowPlaying/UpNextList.swift` 10, `Views/Onboarding/OnboardingView.swift` 5, `Views/Onboarding/Tips.swift` 1, `Views/Onboarding/Tour.swift` 1, `Views/QueueTab/DuplicatesView.swift` 5, `Views/QueueTab/QueueFileRows.swift` 5, `Views/QueueTab/QueueTabView.swift` 3, `Views/Search/SearchView.swift` 41, `Views/Settings/ArchiveView.swift` 6, `Views/Settings/ArtworkManagerView.swift` 6, `Views/Settings/BackendSettingsView.swift` 12, `Views/Settings/DirectoryListingView.swift` 2, `Views/Settings/ImportLibraryView.swift` 1, `Views/Settings/LegalView.swift` 1, `Views/Settings/ModulesView.swift` 6, `Views/Settings/TrimManagerView.swift` 9, `Views/Shared/AnimatedCover.swift` 6, `Views/Shared/ArtworkView.swift` 2, `Views/Shared/AvatarImage.swift` 1, `Views/Shared/SheetHeights.swift` 3, `Views/Shared/StatsLook.swift` 2, `Views/Shared/SwipeDeckCard.swift` 4, `Views/Shared/SwipePager.swift` 7, `Views/Shared/UniversalButton.swift` 3, `Views/Social/SocialChatPage.swift` 5, `Views/Social/SocialInbox.swift` 3, `Views/Social/SocialProfile.swift` 22, `Views/Social/SocialProfileCode.swift` 7, `Views/Social/SocialRecapReveal.swift` 2, `Views/Social/SocialView.swift` 5, `Views/Social/SongShareSheet.swift` 7, `Views/Stats/RadioView.swift` 15, `Views/Stats/StatsGraph.swift` 3, `Views/Stats/StatsPageDots.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 16, `Views/Trackers/HomeExploreView.swift` 6

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person

Cases: none, requested, incoming, friends

### SocialSongFinder (enum)

Declared: `Backend/Create/SocialSongFinder.swift:6`

Used by 1 files: `Views/Social/SocialSample.swift` 4

Uses: ITunesProvider, ImportedSong, LocalSearchIndex, MediaItem, SocialSongFind, Store, StorePolicy

- `static func ready(_ song: ImportedSong) -> MediaItem?` (Backend/Create/SocialSongFinder.swift:14)
- `static func item(for song: ImportedSong) async -> MediaItem?` (Backend/Create/SocialSongFinder.swift:18)
- `static func warm(_ songs: [ImportedSong]) async` (Backend/Create/SocialSongFinder.swift:22)

## Extensions here of types from elsewhere

### Store (from Backend-Store)

Extended in: `Backend/Create/SocialSongFinder.swift:3`


## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### artist (20 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:71`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:236`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### avatarPath (2 types)

- SocialFriends.Person: `Backend/Create/SocialFriends.swift:14`
- SocialPerson: `Views/Social/SocialSample.swift:13`

### code (3 types)

- AppleStorefront: `Backend/Search/AppleStorefront.swift:4`, `Backend/Search/AppleStorefront.swift:6`
- BackroomLink: `Core/Create/BackroomLink.swift:52`
- CreateService.APIError: `Backend/Create/CreateService.swift:41`

### count (17 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:195`
- LRUCache: `Backend/Store/LRUCache.swift:15`
- LibraryListsMemo.ArtistRow: `Views/Library/LibraryListsView.swift:14`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- ShowAllButton: `Views/History/HistoryPieces.swift:68`
- SongComments: `Views/NowPlaying/SongComments.swift:94`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### date (2 types)

- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:7`
- SocialFriends: `Backend/Create/SocialFriends.swift:98`

### displayName (2 types)

- SearchProviderID: `Backend/Search/SearchProvider.swift:13`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:12`

### errorDescription (8 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:42`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:18`
- ModuleError: `Backend/Modules/ModuleEngine.swift:772`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:16`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- SearchError: `Backend/Search/SearchProvider.swift:188`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:246`

### expiry (2 types)

- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:156`
- SocialFriends: `Backend/Create/SocialFriends.swift:227`

### fades (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:830`
- CleanPlan: `Core/Clean/CleanPlan.swift:31`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:6`

### failed (5 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- DatabaseStore.LinkCache: `Backend/Library/DatabaseStore.swift:242`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:23`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:93`

### favorites (4 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:236`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:115`

### fields (3 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:85`
- FLACTags: `Core/AudioFiles/FLACTags.swift:46`
- SocialFriends: `Backend/Create/SocialFriends.swift:126`

### item (19 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:91`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:118`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:670`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:97`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:270`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:18`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`

### largestBytes (2 types)

- AvatarPhoto: `Backend/Create/OwnAvatar.swift:6`
- SoundMatchLimits: `Core/Albums/SoundMatchLimits.swift:5`

### list (5 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:40`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:101`
- RecentSearches: `Backend/Search/RecentSearches.swift:9`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:74`
- SocialFriends.People: `Backend/Create/SocialFriends.swift:26`

### listVersion (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:833`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:9`
- LibraryState: `Backend/State/LibraryState.swift:233`

### message (21 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:13`
- CreateService.APIError: `Backend/Create/CreateService.swift:38`
- HistoryStore.Outcome: `Backend/History/HistoryStore.swift:24`
- LibraryScanner.EmptiedFolder: `Backend/Library/LibraryScanner.swift:121`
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
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:142`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:135`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:100`
- TipCard: `Views/Onboarding/Tips.swift:183`
- TourStep: `Views/Onboarding/Tour.swift:34`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:86`

### path (8 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:21`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:70`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:418`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### people (2 types)

- CreateService: `Backend/Create/CreateService.swift:711`
- SocialFaces: `Views/Social/SocialProfile.swift:609`

### ready (5 types)

- CatalogRegroup.Output: `Views/Trackers/ArtistCatalogRegroup.swift:29`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:122`
- SocialSongFind: `Core/Create/SocialSongFind.swift:36`, `Core/Create/SocialSongFind.swift:67`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:14`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:17`

### refresh (8 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:263`
- AlbumEdits: `Views/Album/AlbumEditPanel.swift:58`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:35`
- Lantern: `Backend/Support/Lantern+Device.swift:93`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:99`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:297`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:27`

### remember (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:41`
- CreateService: `Backend/Create/CreateService.swift:266`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:112`
- Lantern: `Backend/Support/Lantern+Device.swift:177`
- LibraryWriter: `Backend/State/LibraryState.swift:66`

### remove (13 types)

- AlbumOfflineCopies: `Views/Album/AlbumActionMenu.swift:229`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Store/ImageStore.swift:226`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:57`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/Store/SavedFile.swift:123`
- SavedFolder: `Backend/Store/SavedFolder.swift:149`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### report (3 types)

- CreateService: `Backend/Create/CreateService.swift:496`
- PlainReason: `Core/Playback/PlainReason.swift:11`
- SavedFiles: `Backend/Store/SavedFile.swift:45`

### row (6 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- ImageStore: `Backend/Store/ImageStore.swift:175`
- SocialChartRow: `Views/Social/SocialProfile.swift:690`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### searchLimit (2 types)

- SocialFriends: `Backend/Create/SocialFriends.swift:123`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:49`

### session (3 types)

- CreateService: `Backend/Create/CreateService.swift:93`
- HistoryStore: `Backend/History/HistoryStore.swift:563`
- SearchHTTP: `Backend/Search/SearchProvider.swift:218`

### signOut (2 types)

- CreateService: `Backend/Create/CreateService.swift:287`
- LastFMClient: `Backend/LastFM/LastFMClient.swift:79`

### stamp (6 types)

- FreezeEntry: `Debug/FreezeEntry.swift:34`
- HistoryText: `Core/History/HistoryText.swift:20`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:45`
- SocialFriends: `Backend/Create/SocialFriends.swift:111`
- SocialReaction: `Views/Social/SocialSample.swift:46`
- SocialStampView: `Views/Social/SocialSample.swift:296`

### startedAt (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:31`
- SessionHeader: `Core/History/ListeningSession.swift:55`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:86`

### state (8 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:451`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`

### status (7 types)

- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:9`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:6`
- ArtworkDownload.Answer: `Backend/Artwork/ArtworkDownload.swift:6`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### store (3 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:67`
- CreateService: `Backend/Create/CreateService.swift:446`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:172`

### trackCount (3 types)

- CreateService.Drop: `Backend/Create/CreateService.swift:24`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:76`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:11`

### tracks (16 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:645`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:107`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:522`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:306`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:263`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:330`
- SocialRecap: `Views/Social/SocialSample.swift:78`
- SocialRecapArtist: `Views/Social/SocialSample.swift:64`

### userID (2 types)

- SocialFriends: `Backend/Create/SocialFriends.swift:223`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:83`

### value (15 types)

- LRUCache: `Backend/Store/LRUCache.swift:17`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/Store/SavedFile.swift:90`
- SavedFolder: `Backend/Store/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Store.swift:112`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Store.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Support/Work.swift:105`

### warm (4 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:825`
- CoverColors: `Backend/Library/CoverColors.swift:23`
- SocialPlay: `Views/Social/SocialSample.swift:93`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:22`

### wordCount (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:831`
- CleanPlan: `Core/Clean/CleanPlan.swift:32`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:7`
