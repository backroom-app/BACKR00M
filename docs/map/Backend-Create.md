# Backend-Create

Folder `Backroom/Backend/Create`: 4 files, 28 types, 176 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (9), Backend-Playback (3), Backend-Support (3), Core-Shared (3), Backend-Library (2), Backend-State (2), Backend-Work (2), Backend-Artwork (1), Backend-Downloads (1), Backend-LastFM (1), Backend-Search (1), Backend-Store (1), Core-Clean (1), Core-Create (1), Core-Import (1), Core-Scrobble (1), Core-Stats (1).

Its types are used from: Views-Social (26), Backend-Support (6), Views-Create (5), Views-Settings (5), Backend-LastFM (3), Backend-Clean (2), Backend-Comments (2), Backend-Playback (2), App (1), Views-Shared (1).

## Files

- `Backend/Create/CreateService.swift`: AccountStorage, AccountStorage.CodingKeys, CleanMapRow, CleanMapRow.CodingKeys, CreateService, CreateService (extension), CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, CreateService.Session, CreateService.Track, PastRecapRow, PastRecapRow.Payload
- `Backend/Create/OwnAvatar.swift`: AvatarPhoto, OwnAvatar
- `Backend/Create/SocialFriends.swift`: SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Listen.CodingKeys, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person, SocialFriends.Person (extension), SocialFriends.Person.CodingKeys, SocialFriends.Settings, SocialFriends.Settings.CodingKeys, SocialFriends.Song, SocialFriends.State
- `Backend/Create/SocialSongFinder.swift`: SocialSongFinder, Store (extension)

## Types

### AccountStorage (struct)

Declared: `Backend/Create/CreateService.swift:683`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `let usedBytes: Int64` (Backend/Create/CreateService.swift:684)
- `let limitBytes: Int64` (Backend/Create/CreateService.swift:685)
- `var text: String?` (Backend/Create/CreateService.swift:692)

### AccountStorage.CodingKeys (enum)

Declared: `Backend/Create/CreateService.swift:687`

Used by: not traced (another type has the same name).

Uses: AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

Cases: usedBytes, limitBytes

### AvatarPhoto (enum)

Declared: `Backend/Create/OwnAvatar.swift:4`

Used by: no other file.

Uses: Covers, CreateService, OwnAvatar, Work

- `static let side` (Backend/Create/OwnAvatar.swift:5)
- `static let largestBytes` (Backend/Create/OwnAvatar.swift:6)

### CleanMapRow (struct)

Declared: `Backend/Create/CreateService.swift:906`

Used by 1 files: `Backend/Clean/CleanPipeline.swift` 2

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `let id: String` (Backend/Create/CreateService.swift:907)
- `let lengthMs: Int` (Backend/Create/CreateService.swift:908)
- `let print: String` (Backend/Create/CreateService.swift:909)
- `let fades: [CleanFade]` (Backend/Create/CreateService.swift:910)
- `let wordCount: Int` (Backend/Create/CreateService.swift:911)
- `let confirmations: Int` (Backend/Create/CreateService.swift:912)
- `let listVersion: Int` (Backend/Create/CreateService.swift:913)

### CleanMapRow.CodingKeys (enum)

Declared: `Backend/Create/CreateService.swift:915`

Used by: not traced (another type has the same name).

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

Cases: id, print, fades, confirmations, lengthMs, wordCount, listVersion

### CreateService (class)

Declared: `Backend/Create/CreateService.swift:6`; extended: `Backend/Create/CreateService.swift:703`, `Backend/Create/CreateService.swift:923`, `Backend/Create/CreateService.swift:966`

Used by 27 files: `App/BackroomApp.swift` 1, `Backend/Clean/CleanPipeline.swift` 3, `Backend/Comments/CommentsService.swift` 10, `Backend/Create/OwnAvatar.swift` 3, `Backend/LastFM/BackroomScrobbleAccount.swift` 2, `Backend/LastFM/LastFMClient.swift` 2, `Backend/LastFM/Scrobblers.swift` 1, `Backend/Playback/PlaybackCoordinator+Engine.swift` 1, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 1, `Backend/Support/Lantern+Device.swift` 5, `Backend/Support/Lantern+Store.swift` 7, `Backend/Support/PushDevices.swift` 3, `Backend/Support/WeeklyRecapNotifier.swift` 1, `Views/Create/CreateView.swift` 23, `Views/Create/ReportSheet.swift` 2, `Views/Settings/BackendSettingsView.swift` 3, `Views/Shared/AvatarImage.swift` 1, `Views/Social/InboxNoticeRows.swift` 1, `Views/Social/PastRecapSync.swift` 1, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialChats.swift` 3, `Views/Social/SocialProfile.swift` 12, `Views/Social/SocialProfileCode.swift` 2, `Views/Social/SocialReportStore.swift` 1, `Views/Social/SocialSettings.swift` 3, `Views/Social/SocialView.swift` 1, `Views/Social/SongShareSheet.swift` 1

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `static let shared` (Backend/Create/CreateService.swift:7)
- `nonisolated static let server` (Backend/Create/CreateService.swift:9)
- `static func friendlyMessage(for error: Error, action: AuthAction) -> Notice?` (Backend/Create/CreateService.swift:75)
- `private(set) var session: Session?` (Backend/Create/CreateService.swift:94)
- `init(keychainPrefix: String = "create.", protocolClasses: [AnyClass] = [])` (Backend/Create/CreateService.swift:138)
- `var isSignedIn: Bool` (Backend/Create/CreateService.swift:166)
- `func sendCode(to email: String, create: Bool = true) async throws` (Backend/Create/CreateService.swift:168)
- `static let callback` (Backend/Create/CreateService.swift:174)
- `var callbackError: Notice?` (Backend/Create/CreateService.swift:175)
- `private(set) var avatarsAvailable` (Backend/Create/CreateService.swift:176)
- `func noteLinkRequested(for email: String, at time: Date = Date())` (Backend/Create/CreateService.swift:183)
- `func handleCallback(_ url: URL) -> Task<Void, Never>?` (Backend/Create/CreateService.swift:197)
- `func verify(email: String, code: String) async throws` (Backend/Create/CreateService.swift:247)
- `func signIn(email: String, password: String) async throws` (Backend/Create/CreateService.swift:254)
- `var savedEmail: String` (Backend/Create/CreateService.swift:261)
- `var savedPassword: String` (Backend/Create/CreateService.swift:262)
- `func remember(email: String, password: String? = nil)` (Backend/Create/CreateService.swift:270)
- `func signUp(email: String, password: String) async throws` (Backend/Create/CreateService.swift:277)
- `func sendPasswordReset(to email: String) async throws` (Backend/Create/CreateService.swift:287)
- `func signOut(purge: Bool = true, everywhere: Bool = false)` (Backend/Create/CreateService.swift:291)
- `func endServerSessions() async` (Backend/Create/CreateService.swift:339)
- `func purgeLocalCreateData()` (Backend/Create/CreateService.swift:393)
- `func deleteAccount() async throws` (Backend/Create/CreateService.swift:427)
- `func store(tokenResponse data: Data, email: String?) throws` (Backend/Create/CreateService.swift:438)
- `func drops() async throws -> [Drop]` (Backend/Create/CreateService.swift:479)
- `func renameDrop(_ id: String, to title: String) async throws` (Backend/Create/CreateService.swift:484)
- `func report(trackID: String, reason: String) async throws` (Backend/Create/CreateService.swift:488)
- `func report(_ person: SocialReportCall) async throws` (Backend/Create/CreateService.swift:492)
- `nonisolated static let reportLimit` (Backend/Create/CreateService.swift:499)
- `nonisolated static func reportReason(_ text: String) -> String` (Backend/Create/CreateService.swift:501)
- `func createDrop(title: String) async throws -> Drop` (Backend/Create/CreateService.swift:512)
- `func tracks(in dropID: String) async throws -> [Track]` (Backend/Create/CreateService.swift:521)
- `static let mimeByExtension` (Backend/Create/CreateService.swift:526)
- `func upload(fileAt url: URL, to dropID: String) async throws` (Backend/Create/CreateService.swift:530)
- `static let lanternLimit: Duration` (Backend/Create/CreateService.swift:571)
- `func lanternPass(device: String, nonce: String) async throws -> String?` (Backend/Create/CreateService.swift:573)
- `func lanternClaim(jws: String, device: String, nonce: String) async throws -> String?` (Backend/Create/CreateService.swift:577)
- `func scrobbleSession() async throws -> BackroomScrobbleSession` (Backend/Create/CreateService.swift:598)
- `func playURL(trackID: String) async throws -> URL` (Backend/Create/CreateService.swift:606)
- `func mediaItem(_ track: Track, dropTitle: String) -> MediaItem` (Backend/Create/CreateService.swift:612)
- `func myStorage() async throws -> AccountStorage?` (Backend/Create/CreateService.swift:704)
- `var socialUserID: String?` (Backend/Create/CreateService.swift:709)
- `func findPeople(_ text: String) async throws -> [SocialFriends.Person]` (Backend/Create/CreateService.swift:713)
- `func people(ids: [String]) async throws -> [SocialFriends.Person]` (Backend/Create/CreateService.swift:718)
- `func socialProfile(_ id: String) async throws -> SocialFriends.Person?` (Backend/Create/CreateService.swift:722)
- `func saveSocialProfile(favorites: [SocialFriends.Song]) async throws` (Backend/Create/CreateService.swift:740)
- `func shareListening(title: String, artist: String) async throws` (Backend/Create/CreateService.swift:746)
- `func chatRows(with person: String? = nil) async throws -> [ChatRow]` (Backend/Create/CreateService.swift:753)
- `func send(_ message: ChatOutgoing) async throws` (Backend/Create/CreateService.swift:769)
- `func inboxNotices() async throws -> [InboxNotice]` (Backend/Create/CreateService.swift:787)
- `func inboxSeen(_ ids: [Int]) async throws` (Backend/Create/CreateService.swift:801)
- `func sharePlay(_ play: PlayShare.Row) async throws` (Backend/Create/CreateService.swift:808)
- `func pastRecaps() async throws -> [PastRecap]` (Backend/Create/CreateService.swift:814)
- `func savePastRecaps(_ recaps: [PastRecap]) async throws` (Backend/Create/CreateService.swift:819)
- `func clearListening() async throws` (Backend/Create/CreateService.swift:826)
- `func saveGhost(until: String?) async throws` (Backend/Create/CreateService.swift:832)
- `func socialSettings() async throws -> SocialFriends.Settings?` (Backend/Create/CreateService.swift:838)
- `func saveSocialSettings(_ settings: SocialFriends.Settings) async throws` (Backend/Create/CreateService.swift:844)
- `func friendsListening() async throws -> [SocialFriends.Listen]` (Backend/Create/CreateService.swift:849)
- `func friendships() async throws -> [SocialFriends.Friendship]` (Backend/Create/CreateService.swift:855)
- `func requestFriend(_ id: String) async throws` (Backend/Create/CreateService.swift:859)
- `func acceptFriend(_ id: String) async throws` (Backend/Create/CreateService.swift:863)
- `func endFriendship(_ id: String) async throws` (Backend/Create/CreateService.swift:870)
- `func avatarURL(_ path: String) -> URL?` (Backend/Create/CreateService.swift:875)
- `func uploadAvatar(_ jpeg: Data) async throws -> String` (Backend/Create/CreateService.swift:880)
- `func deleteAvatar(_ path: String) async throws` (Backend/Create/CreateService.swift:889)
- `func clearAvatarPath() async throws` (Backend/Create/CreateService.swift:894)
- `var canShareCleanMaps: Bool` (Backend/Create/CreateService.swift:924)
- `func findCleanMaps(isrc: String?, titleKey: String, lengthMs: Int) async throws -> [CleanMapRow]` (Backend/Create/CreateService.swift:926)
- `func submitCleanMap(id: String?, isrc: String?, titleKey: String, lengthMs: Int, print: String, fades: [CleanFade], wordCount: Int, listVersion: Int) async throws` (Backend/Create/CreateService.swift:932)
- `func rpc(_ name: String, body: [String: Any], signedIn: Bool = true) async throws -> Data` (Backend/Create/CreateService.swift:974)

### CreateService.APIError (struct)

Declared: `Backend/Create/CreateService.swift:38`

Used by 3 files: `Backend/Comments/CommentsService.swift` 1, `Backend/Support/Lantern+Device.swift` 1, `Backend/Support/Lantern+Store.swift` 4

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `let message: String` (Backend/Create/CreateService.swift:39)
- `var status: Int?` (Backend/Create/CreateService.swift:40)
- `var serverText: String?` (Backend/Create/CreateService.swift:41)
- `var code: String?` (Backend/Create/CreateService.swift:42)
- `var errorDescription: String?` (Backend/Create/CreateService.swift:43)
- `static let signInFirst` (Backend/Create/CreateService.swift:45)
- `static let somethingWentWrong` (Backend/Create/CreateService.swift:47)
- `static func httpFailure(status: Int, body: Data) -> APIError` (Backend/Create/CreateService.swift:49)
- `static func httpFailure(status: Int, serverText: String?) -> APIError` (Backend/Create/CreateService.swift:60)

### CreateService.AuthAction (enum)

Declared: `Backend/Create/CreateService.swift:73`

Used by 1 files: `Views/Create/CreateView.swift` 2

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService.APIError, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

Cases: signIn, signUp, reset

### CreateService.Drop (struct)

Declared: `Backend/Create/CreateService.swift:20`

Used by 1 files: `Views/Create/CreateView.swift` 7

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService.APIError, CreateService.AuthAction, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `let id: String` (Backend/Create/CreateService.swift:21)
- `var title: String` (Backend/Create/CreateService.swift:22)
- `var tracks: [Count]?` (Backend/Create/CreateService.swift:23)
- `var trackCount: Int` (Backend/Create/CreateService.swift:25)

### CreateService.Drop.Count (struct)

Declared: `Backend/Create/CreateService.swift:24`

Used by: no other file.

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService.APIError, CreateService.AuthAction, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `let count: Int` (Backend/Create/CreateService.swift:24)

### CreateService.Session (struct)

Declared: `Backend/Create/CreateService.swift:13`

Used by: not traced (another type has the same name).

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `var accessToken: String` (Backend/Create/CreateService.swift:14)
- `var refreshToken: String` (Backend/Create/CreateService.swift:15)
- `var expiresAt: Date` (Backend/Create/CreateService.swift:16)
- `var email: String?` (Backend/Create/CreateService.swift:17)

### CreateService.Track (struct)

Declared: `Backend/Create/CreateService.swift:28`

Used by: not traced (another type has the same name).

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PastRecapRow, PastRecapRow.Payload, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `let id: String` (Backend/Create/CreateService.swift:29)
- `let drop_id: String` (Backend/Create/CreateService.swift:30)
- `let title: String` (Backend/Create/CreateService.swift:31)
- `let artist_text: String?` (Backend/Create/CreateService.swift:32)
- `let duration_s: Double?` (Backend/Create/CreateService.swift:33)
- `var itemID: String` (Backend/Create/CreateService.swift:35)

### OwnAvatar (class)

Declared: `Backend/Create/OwnAvatar.swift:10`

Used by 3 files: `Views/Create/CreateView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1, `Views/Social/SocialProfile.swift` 2

Uses: AvatarPhoto, Covers, CreateService, Work

- `static let shared` (Backend/Create/OwnAvatar.swift:11)
- `private(set) var path: String?` (Backend/Create/OwnAvatar.swift:13)
- `private(set) var busy` (Backend/Create/OwnAvatar.swift:14)
- `private(set) var failed` (Backend/Create/OwnAvatar.swift:15)
- `func refresh() async` (Backend/Create/OwnAvatar.swift:19)
- `func choose(_ picked: Data?) async` (Backend/Create/OwnAvatar.swift:28)
- `func remove() async` (Backend/Create/OwnAvatar.swift:49)

### PastRecapRow (struct)

Declared: `Backend/Create/CreateService.swift:942`

Used by: no other file.

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `let client_id: String?` (Backend/Create/CreateService.swift:950)
- `let ready_at: String?` (Backend/Create/CreateService.swift:951)
- `let payload: Payload?` (Backend/Create/CreateService.swift:952)
- `var recap: PastRecap?` (Backend/Create/CreateService.swift:954)
- `static func body(_ recap: PastRecap) -> [String: Any]` (Backend/Create/CreateService.swift:959)

### PastRecapRow.Payload (struct)

Declared: `Backend/Create/CreateService.swift:943`

Used by: no other file.

Uses: AccountStorage, AlbumDownloads, BackroomScrobbleAccount, BackroomScrobbleSession, ChatOutgoing, ChatRow, CleanFade, CleanMapRow, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateService.Drop.Count, Hashing, InboxNotice, InboxNoticeRow, InboxNotices, KeychainStore, Lantern, LibraryState, MediaItem, MusicBackend, Notice, PastRecap, PlayHistoryStore, PlayShare, PlaybackSessionStore, PlaylistStore, PreloadStore, PushDevices, SocialFriends, SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person, SocialReportCall, SongLength, Work

- `let album: String` (Backend/Create/CreateService.swift:944)
- `let artist: String` (Backend/Create/CreateService.swift:945)
- `let plays: Int` (Backend/Create/CreateService.swift:946)
- `let time: String` (Backend/Create/CreateService.swift:947)

### SocialFriends (enum)

Declared: `Backend/Create/SocialFriends.swift:3`

Used by 10 files: `Backend/Create/CreateService.swift` 37, `Views/Settings/BackendSettingsView.swift` 1, `Views/Social/InboxNoticeRows.swift` 1, `Views/Social/SocialChats.swift` 2, `Views/Social/SocialProfile.swift` 27, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialSample.swift` 5, `Views/Social/SocialSettings.swift` 6, `Views/Social/SocialView.swift` 4, `Views/Social/SongShareSheet.swift` 2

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

Uses: SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person

- `let requester: String` (Backend/Create/SocialFriends.swift:42)
- `let addressee: String` (Backend/Create/SocialFriends.swift:43)
- `let status: String` (Backend/Create/SocialFriends.swift:44)

### SocialFriends.Listen (struct)

Declared: `Backend/Create/SocialFriends.swift:82`

Used by 1 files: `Backend/Create/CreateService.swift` 2

Uses: SocialFriends.Friendship, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person

- `let userID: String` (Backend/Create/SocialFriends.swift:83)
- `let title: String` (Backend/Create/SocialFriends.swift:84)
- `let artist: String` (Backend/Create/SocialFriends.swift:85)
- `let startedAt: String` (Backend/Create/SocialFriends.swift:86)

### SocialFriends.Listen.CodingKeys (enum)

Declared: `Backend/Create/SocialFriends.swift:88`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person

Cases: title, artist, userID, startedAt

### SocialFriends.Lossy (struct)

Declared: `Backend/Create/SocialFriends.swift:33`

Used by: no other file.

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.People, SocialFriends.Person

- `let value: Value?` (Backend/Create/SocialFriends.swift:34)
- `init(from decoder: Decoder) throws` (Backend/Create/SocialFriends.swift:36)

### SocialFriends.People (struct)

Declared: `Backend/Create/SocialFriends.swift:25`

Used by 1 files: `Backend/Create/CreateService.swift` 2

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.Person

- `let list: [Person]` (Backend/Create/SocialFriends.swift:26)
- `init(from decoder: Decoder) throws` (Backend/Create/SocialFriends.swift:28)

### SocialFriends.Person (struct)

Declared: `Backend/Create/SocialFriends.swift:9`; extended: `Backend/Create/SocialFriends.swift:243`

Used by 7 files: `Backend/Create/CreateService.swift` 4, `Views/Settings/BackendSettingsView.swift` 1, `Views/Social/SocialChats.swift` 1, `Views/Social/SocialProfile.swift` 9, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialSample.swift` 2, `Views/Social/SocialView.swift` 1

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People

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

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People

Cases: id, handle, favorites, avatarPath, displayName

### SocialFriends.Settings (struct)

Declared: `Backend/Create/SocialFriends.swift:51`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person

- `var friendRequests: Bool` (Backend/Create/SocialFriends.swift:52)
- `var messagesFromNobody: Bool` (Backend/Create/SocialFriends.swift:53)
- `var schoolRankings: Bool` (Backend/Create/SocialFriends.swift:54)
- `init(friendRequests: Bool, messagesFromNobody: Bool, schoolRankings: Bool)` (Backend/Create/SocialFriends.swift:62)
- `init(from decoder: Decoder) throws` (Backend/Create/SocialFriends.swift:68)
- `var row: [String: Any]` (Backend/Create/SocialFriends.swift:75)

### SocialFriends.Settings.CodingKeys (enum)

Declared: `Backend/Create/SocialFriends.swift:56`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person

Cases: friendRequests, whoCanMessage, schoolRankings

### SocialFriends.Song (struct)

Declared: `Backend/Create/SocialFriends.swift:4`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person

- `let title: String` (Backend/Create/SocialFriends.swift:5)
- `let artist: String` (Backend/Create/SocialFriends.swift:6)

### SocialFriends.State (enum)

Declared: `Backend/Create/SocialFriends.swift:47`

Used by: not traced (another type has the same name).

Uses: SocialFriends.Friendship, SocialFriends.Listen, SocialFriends.Lossy, SocialFriends.People, SocialFriends.Person

Cases: none, requested, incoming, friends

### SocialSongFinder (enum)

Declared: `Backend/Create/SocialSongFinder.swift:6`

Used by 1 files: `Views/Social/SocialSample.swift` 4

Uses: ITunesProvider, ImportedSong, LibraryState, MediaItem, SocialSongFind, Store, StorePolicy

- `static func ready(_ song: ImportedSong) -> MediaItem?` (Backend/Create/SocialSongFinder.swift:19)
- `static func item(for song: ImportedSong) async -> MediaItem?` (Backend/Create/SocialSongFinder.swift:23)
- `static func warm(_ songs: [ImportedSong]) async` (Backend/Create/SocialSongFinder.swift:27)

## Extensions here of types from elsewhere

### Store (from Backend-Store)

Extended in: `Backend/Create/SocialSongFinder.swift:3`


## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### avatarPath (2 types)

- SocialFriends.Person: `Backend/Create/SocialFriends.swift:14`
- SocialPerson: `Views/Social/SocialSample.swift:32`

### choose (4 types)

- AlbumHeaderLayout: `Core/Album/AlbumHeaderLayout.swift:7`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:78`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:28`
- SongComments: `Views/NowPlaying/SongComments.swift:402`

### code (3 types)

- AppleStorefront: `Backend/Search/AppleStorefront.swift:4`, `Backend/Search/AppleStorefront.swift:6`
- BackroomLink: `Core/Create/BackroomLink.swift:52`
- CreateService.APIError: `Backend/Create/CreateService.swift:42`

### count (19 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:24`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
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

### date (3 types)

- CommentAge: `Core/Comments/CommentWire.swift:194`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:7`
- SocialFriends: `Backend/Create/SocialFriends.swift:98`

### displayName (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:117`
- CommentRow: `Core/Comments/CommentWire.swift:79`
- SearchProviderID: `Backend/Search/SearchProvider.swift:13`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:12`

### errorDescription (11 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:43`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:24`
- ModuleError: `Backend/Modules/ModuleEngine.swift:819`
- OverpassFailure: `Core/History/RoadLimits.swift:34`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:17`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- PreviewRefused: `Core/Playback/PlayedSource.swift:51`
- SearchError: `Backend/Search/SearchProvider.swift:176`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:240`
- StallError: `Core/Playback/StallWatch.swift:41`

### expiry (2 types)

- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:157`
- SocialFriends: `Backend/Create/SocialFriends.swift:227`

### fades (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:910`
- CleanPlan: `Core/Clean/CleanPlan.swift:31`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:6`

### failed (8 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- LibraryImport: `Core/Library/LibraryArchive.swift:37`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:15`
- PushDevices: `Backend/Support/PushDevices.swift:36`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:8`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:95`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:7`

### favorites (7 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:240`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:540`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:138`
- SongShown.State: `Core/SongState/SongState.swift:23`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:57`

### fields (4 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:59`
- ChatOutgoing: `Core/Models/ChatThreads.swift:52`
- FLACTags: `Core/AudioFiles/FLACTags.swift:46`
- SocialFriends: `Backend/Create/SocialFriends.swift:126`

### handle (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:116`
- CommentRow: `Core/Comments/CommentWire.swift:78`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:190`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:11`

### isSignedIn (3 types)

- CommentsService: `Backend/Comments/CommentsService.swift:12`
- CreateService: `Backend/Create/CreateService.swift:166`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:29`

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
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:524`
- PlayArt.Cover: `Core/History/PlayArt.swift:19`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:120`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:263`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:64`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:14`

### largestBytes (2 types)

- AvatarPhoto: `Backend/Create/OwnAvatar.swift:6`
- SoundMatchLimits: `Core/Albums/SoundMatchLimits.swift:5`

### lengthMs (5 types)

- CleanMapRow: `Backend/Create/CreateService.swift:908`
- CommentRecording: `Core/Comments/CommentVersions.swift:6`
- CommentVersion: `Core/Comments/CommentVersions.swift:20`
- PendingComment.NewSong: `Core/Comments/CommentWire.swift:218`
- ResolvedSong: `Core/Comments/CommentWire.swift:146`

### list (7 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:44`, `Views/Shared/ExplicitBadge.swift:48`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:101`
- RecentSearches: `Backend/Search/RecentSearches.swift:9`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:74`
- SocialChats: `Views/Social/SocialChats.swift:15`
- SocialFriends.People: `Backend/Create/SocialFriends.swift:26`
- SongShown: `Core/SongState/SongState.swift:72`

### listVersion (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:913`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:9`
- LibraryState: `Backend/State/LibraryState.swift:237`

### message (24 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- ChatSend: `Core/Models/ChatThreads.swift:155`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:13`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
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

### others (4 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:19`
- InboxGroup: `Core/Models/InboxGroups.swift:23`
- SocialFriends: `Backend/Create/SocialFriends.swift:219`
- SocialReactionRow: `Views/Social/SocialInbox.swift:261`

### path (10 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- GlassRimRing: `Views/Shared/ArtworkView.swift:147`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:13`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:71`
- SongKey.Place: `Core/Library/SongKey.swift:37`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:417`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### payload (3 types)

- CoverPicture: `Backend/Artwork/Covers.swift:6`
- ImageResult: `Backend/Artwork/ImageStore.swift:80`
- PastRecapRow: `Backend/Create/CreateService.swift:952`

### people (5 types)

- ChatThreads: `Core/Models/ChatThreads.swift:102`
- CreateService: `Backend/Create/CreateService.swift:718`
- InboxGroup: `Core/Models/InboxGroups.swift:18`
- InboxNotices: `Core/Models/InboxNotices.swift:79`
- SocialFaces: `Views/Social/SocialProfile.swift:646`

### plays (16 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:28`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:946`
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

### ready (5 types)

- CatalogRegroup.Output: `Views/Trackers/ArtistCatalogRegroup.swift:29`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:122`
- SocialSongFind: `Core/Create/SocialSongFind.swift:36`, `Core/Create/SocialSongFind.swift:67`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:19`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:17`

### recap (5 types)

- PastRecapRow: `Backend/Create/CreateService.swift:954`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:37`
- SocialRecapCard: `Views/Social/SocialInbox.swift:231`
- SocialRecapReveal: `Views/Social/SocialRecapReveal.swift:21`
- SocialSample: `Views/Social/SocialSample.swift:274`

### refresh (7 types)

- ActivityFeed: `Backend/Support/WorkActivity.swift:263`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:40`
- Lantern: `Backend/Support/Lantern+Device.swift:119`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:124`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:51`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:298`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:19`

### remember (7 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:39`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:66`
- CreateService: `Backend/Create/CreateService.swift:270`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:128`
- Lantern: `Backend/Support/Lantern+Device.swift:209`
- LibraryWriter: `Backend/State/LibraryState.swift:40`
- WeeklyRecapNotifier: `Backend/Support/WeeklyRecapNotifier.swift:12`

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

### report (6 types)

- CommentsService: `Backend/Comments/CommentsService.swift:106`
- CreateService: `Backend/Create/CreateService.swift:488`, `Backend/Create/CreateService.swift:492`
- PlainReason: `Core/Playback/PlainReason.swift:12`
- SavedFiles: `Backend/SavedData/SavedFile.swift:45`
- SocialReportStore: `Views/Social/SocialReportStore.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:316`

### row (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Row.swift:9`
- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- PlayShare: `Core/Models/PlayShare.swift:15`
- SocialChartRow: `Views/Social/SocialProfile.swift:734`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### searchLimit (2 types)

- SocialFriends: `Backend/Create/SocialFriends.swift:123`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:50`

### send (8 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:99`
- CreateService: `Backend/Create/CreateService.swift:769`
- DropUpload: `Core/Create/DropUpload.swift:5`
- MessageBar: `Views/Shared/MessageBar.swift:6`
- SocialChats: `Views/Social/SocialChats.swift:32`
- SocialReportStore: `Views/Social/SocialReportStore.swift:32`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:50`
- SongOutbox: `Views/Social/SongShareSheet.swift:247`

### session (4 types)

- CreateService: `Backend/Create/CreateService.swift:94`
- HistoryStore: `Backend/History/HistoryStore.swift:563`
- SearchHTTP: `Backend/Search/SearchProvider.swift:207`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:20`

### sharePlay (2 types)

- CreateService: `Backend/Create/CreateService.swift:808`
- SocialListening: `Views/Social/SocialProfile.swift:355`

### signOut (2 types)

- CreateService: `Backend/Create/CreateService.swift:291`
- LastFMClient: `Backend/LastFM/LastFMClient.swift:85`

### stamp (7 types)

- FreezeEntry: `Debug/FreezeEntry.swift:34`
- HistoryText: `Core/History/HistoryText.swift:20`
- InboxNotice: `Core/Models/InboxNotices.swift:44`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:45`
- SocialFriends: `Backend/Create/SocialFriends.swift:111`
- SocialReaction: `Views/Social/SocialSample.swift:65`
- SocialStampView: `Views/Social/SocialSample.swift:320`

### startedAt (3 types)

- ListeningSession: `Core/History/ListeningSession.swift:31`
- SessionHeader: `Core/History/ListeningSession.swift:55`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:86`

### state (11 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- LockScreenSync: `Core/Playback/LockScreenSync.swift:16`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:291`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:65`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`
- SongCommentVersionSwipe: `Views/NowPlaying/SongCommentsViews.swift:151`

### status (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:12`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CommentRow: `Core/Comments/CommentWire.swift:84`
- CreateService.APIError: `Backend/Create/CreateService.swift:40`
- FMResponse: `Backend/LastFM/LastFMClient.swift:201`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:257`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### store (3 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:67`
- CreateService: `Backend/Create/CreateService.swift:438`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:86`

### time (23 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:37`
- ActivityRow: `Backend/Support/WorkActivity.swift:208`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:14`
- ChatLine: `Core/Models/ChatThreads.swift:31`
- ChatSummary: `Core/Models/ChatThreads.swift:41`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:29`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:947`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:54`
- SocialListener: `Views/Social/SocialSample.swift:175`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:47`
- SocialReaction: `Views/Social/SocialSample.swift:66`
- SocialRecap: `Views/Social/SocialSample.swift:96`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:88`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:60`

### trackCount (4 types)

- CreateService.Drop: `Backend/Create/CreateService.swift:25`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:61`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:11`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:40`

### tracks (21 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:651`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:521`
- CreateService.Drop: `Backend/Create/CreateService.swift:23`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:400`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:249`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:13`
- SocialRecap: `Views/Social/SocialSample.swift:97`
- SocialRecapArtist: `Views/Social/SocialSample.swift:83`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:136`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:30`

### userID (4 types)

- DeezerProfile: `Core/Import/ImportBatch.swift:43`
- SocialFriends: `Backend/Create/SocialFriends.swift:223`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:83`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:49`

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

### warm (4 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:882`
- CoverColors: `Backend/Library/CoverColors.swift:34`
- SocialPlay: `Views/Social/SocialSample.swift:116`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:27`

### wordCount (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:911`
- CleanPlan: `Core/Clean/CleanPlan.swift:32`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:7`
