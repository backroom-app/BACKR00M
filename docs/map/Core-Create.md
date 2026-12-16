# Core-Create

Folder `Backroom/Core/Create`: 6 files, 15 types, 55 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (3), Core-Import (2), Core-Models (1), Core-Search (1).

Its types are used from: Views-Create (9), Backend-Create (4), Debug (1), Views-Shared (1), Views-Social (1).

## Files

- `Core/Create/AccountForm.swift`: AccountEmail, AccountField, AccountFlow, AccountMode, AuthProblem, PasswordRule, PasswordRule.State, SignUpReply
- `Core/Create/BackroomLink.swift`: BackroomLink
- `Core/Create/DropUpload.swift`: DropUpload
- `Core/Create/EmailCode.swift`: EmailCode
- `Core/Create/PausingClock.swift`: PausingClock
- `Core/Create/SocialSongFind.swift`: SocialSongFind, SocialSongFind.Shelf, SocialSongFind.Source

## Types

### AccountEmail (enum)

Declared: `Core/Create/AccountForm.swift:101`

Used by 1 files: `Views/Create/CreateView.swift` 4

Uses: AccountField, AccountFlow, AccountMode, AuthProblem, Notice, PasswordRule, SignUpReply

- `static func plain(_ text: String) -> String` (Core/Create/AccountForm.swift:102)
- `static func looksValid(_ text: String) -> Bool` (Core/Create/AccountForm.swift:106)

### AccountField (enum)

Declared: `Core/Create/AccountForm.swift:115`

Used by 1 files: `Views/Create/CreateView.swift` 2

Uses: AccountEmail, AccountFlow, AccountMode, AuthProblem, Notice, PasswordRule, SignUpReply

Cases: email, password

### AccountFlow (enum)

Declared: `Core/Create/AccountForm.swift:119`

Used by 1 files: `Views/Create/CreateView.swift` 2

Uses: AccountEmail, AccountField, AccountMode, AuthProblem, Notice, PasswordRule, SignUpReply

- `static func fields(usePassword: Bool) -> [AccountField]` (Core/Create/AccountForm.swift:120)
- `static func next(after field: AccountField, usePassword: Bool) -> AccountField?` (Core/Create/AccountForm.swift:124)
- `static func canSubmit(email: String, password: String, usePassword: Bool, mode: AccountMode) -> Bool` (Core/Create/AccountForm.swift:130)

### AccountMode (enum)

Declared: `Core/Create/AccountForm.swift:3`

Used by 2 files: `Backend/Create/CreateService.swift` 1, `Views/Create/CreateView.swift` 2

Uses: AccountEmail, AccountField, AccountFlow, AuthProblem, Notice, PasswordRule, SignUpReply

Cases: signIn, signUp, reset, newPassword

### AuthProblem (enum)

Declared: `Core/Create/AccountForm.swift:7`

Used by 2 files: `Backend/Create/CreateService.swift` 2, `Views/Create/CreateView.swift` 1

Uses: AccountEmail, AccountField, AccountFlow, AccountMode, Notice, PasswordRule, SignUpReply

Cases: accountExists, passwordTooShort, passwordKnown, passwordNeedsMix, wrongPassword, emailNotConfirmed, invalidEmail, signUpsClosed, tooManyEmails, tooManyTries, codeExpired, samePassword, emailNotSent, offline, other

- `static func of(status: Int?, code: String?, reasons: [String] = [], offline: Bool = false, mode: AccountMode) -> AuthProblem` (Core/Create/AccountForm.swift:24)
- `var offersSignIn: Bool` (Core/Create/AccountForm.swift:49)
- `var offersReset: Bool` (Core/Create/AccountForm.swift:50)
- `var message: Notice` (Core/Create/AccountForm.swift:52)

### BackroomLink (enum)

Declared: `Core/Create/BackroomLink.swift:3`

Used by 3 files: `Debug/CornersView.swift` 2, `Views/Shared/ShareKit.swift` 1, `Views/Social/SocialProfileCode.swift` 4

- `static let site` (Core/Create/BackroomLink.swift:4)
- `static let appScheme` (Core/Create/BackroomLink.swift:5)
- `static let profileFolder` (Core/Create/BackroomLink.swift:6)
- `static let songFolder` (Core/Create/BackroomLink.swift:7)
- `static func profile(_ id: String) -> URL?` (Core/Create/BackroomLink.swift:11)
- `static func appProfile(code: String) -> URL?` (Core/Create/BackroomLink.swift:15)
- `static func text(_ url: URL) -> String` (Core/Create/BackroomLink.swift:19)
- `static func song(_ catalogID: String) -> URL?` (Core/Create/BackroomLink.swift:23)
- `static func appSong(id: String) -> URL?` (Core/Create/BackroomLink.swift:27)
- `static func songID(from url: URL) -> String?` (Core/Create/BackroomLink.swift:31)
- `static func profileID(from url: URL) -> String?` (Core/Create/BackroomLink.swift:42)
- `static func profileID(fromScanned text: String) -> String?` (Core/Create/BackroomLink.swift:48)
- `static func code(for id: String) -> String?` (Core/Create/BackroomLink.swift:52)
- `static func id(fromCode code: String) -> String?` (Core/Create/BackroomLink.swift:61)

### DropUpload (enum)

Declared: `Core/Create/DropUpload.swift:4`; extended: `Views/Create/CreateView.swift:647`

Used by: no other file.

Uses: AccountEmail, AccountField, AccountFlow, AccountMode, AlbumDetailView, AlbumEditCart, AlbumMenuAction, AlbumPresentation, AlbumZoomGrid, AppleSignInFlag, ArtworkView, AuthProblem, CreateAction, CreateService, CreateService.Drop, CreateView, Design, Design.Corner, Design.Create, Design.List, Design.Space, Design.TextSize, EmailCode, FilePicker, IconBox, LegalAgreementText, MediaItem, ModSettings, MusicBackend, NewPasswordSheet, Notice, OwnAvatar, Palette, PasswordRule, PausingClock, ReportSheet, SearchService.Section, ShareKit, ShareText, SheetBottomStack, SolidGlassButtonStyle, StartPlayback, Toast, Toast.Action, TopBarMenu, TrailingSwipeMarker.View

- `static func send(_ picked: [URL], with upload: (URL) async throws -> Void) async -> Notice?` (Core/Create/DropUpload.swift:5)
- `static let types: [UTType]` (Views/Create/CreateView.swift:648)

### EmailCode (enum)

Declared: `Core/Create/EmailCode.swift:3`

Used by 1 files: `Views/Create/CreateView.swift` 5

- `static let shortest` (Core/Create/EmailCode.swift:4)
- `static let longest` (Core/Create/EmailCode.swift:5)
- `static func digits(in text: String) -> String` (Core/Create/EmailCode.swift:8)
- `static func canSubmit(_ code: String) -> Bool` (Core/Create/EmailCode.swift:12)
- `static func submits(from old: String, to new: String) -> Bool` (Core/Create/EmailCode.swift:16)
- `static func boxes(for code: String) -> Int` (Core/Create/EmailCode.swift:24)

### PasswordRule (enum)

Declared: `Core/Create/AccountForm.swift:76`

Used by 2 files: `Views/Create/CreateView.swift` 2, `Views/Create/NewPasswordSheet.swift` 3

Uses: AccountEmail, AccountField, AccountFlow, AccountMode, AuthProblem, Notice, SignUpReply

- `static let shortest` (Core/Create/AccountForm.swift:77)
- `static func state(_ password: String) -> State` (Core/Create/AccountForm.swift:94)

### PasswordRule.State (enum)

Declared: `Core/Create/AccountForm.swift:79`

Used by: not traced (another type has the same name).

Uses: AccountEmail, AccountField, AccountFlow, AccountMode, AuthProblem, Notice, SignUpReply

Cases: empty, short, ready

- `var met: Bool` (Core/Create/AccountForm.swift:84)
- `var hint: String` (Core/Create/AccountForm.swift:86)

### PausingClock (struct)

Declared: `Core/Create/PausingClock.swift:3`

Used by 1 files: `Views/Create/CreateView.swift` 1

- `func time(at now: TimeInterval) -> TimeInterval` (Core/Create/PausingClock.swift:7)
- `mutating func run(_ on: Bool, at now: TimeInterval)` (Core/Create/PausingClock.swift:11)

### SignUpReply (enum)

Declared: `Core/Create/AccountForm.swift:137`

Used by 1 files: `Backend/Create/CreateService.swift` 2

Uses: AccountEmail, AccountField, AccountFlow, AccountMode, AuthProblem, Notice, PasswordRule

Cases: signedIn, confirmEmail

- `static func outcome(hasSession: Bool) -> SignUpReply` (Core/Create/AccountForm.swift:141)

### SocialSongFind (enum)

Declared: `Core/Create/SocialSongFind.swift:3`

Used by 1 files: `Backend/Create/SocialSongFinder.swift` 4

Uses: CatalogMerge, ImportMatch, ImportedSong, MediaItem, StoreLookup

- `static let searchSize` (Core/Create/SocialSongFind.swift:19)
- `static let warmMost` (Core/Create/SocialSongFind.swift:20)
- `static func key(_ song: ImportedSong) -> String` (Core/Create/SocialSongFind.swift:22)
- `static func query(_ song: ImportedSong) -> String` (Core/Create/SocialSongFind.swift:26)
- `static func onPhone(_ song: ImportedSong, among songs: [MediaItem]) -> MediaItem?` (Core/Create/SocialSongFind.swift:30)
- `static func ready(_ asked: ImportedSong, phone: [MediaItem], shelf: some Shelf) -> MediaItem?` (Core/Create/SocialSongFind.swift:36)
- `static func item(_ asked: ImportedSong, phone: [MediaItem], shelf: some Shelf, search: (String, Int) async throws -> [MediaItem]) async -> MediaItem?` (Core/Create/SocialSongFind.swift:41)
- `static func source(_ asked: ImportedSong, onPhone: Bool, kept: (title: String, artist: String)?) -> Source` (Core/Create/SocialSongFind.swift:53)
- `static func pick(_ asked: ImportedSong, among hits: [(title: String, artist: String)]) -> Int?` (Core/Create/SocialSongFind.swift:59)
- `static func chosen(_ asked: ImportedSong, among hits: [MediaItem]) -> MediaItem?` (Core/Create/SocialSongFind.swift:63)
- `static func ready(_ asked: ImportedSong, onPhone: MediaItem?, kept: MediaItem?) -> MediaItem?` (Core/Create/SocialSongFind.swift:67)
- `static func item(_ asked: ImportedSong, onPhone: MediaItem?, kept: MediaItem?, drop: () -> Void, search: () async -> MediaItem?) async -> MediaItem?` (Core/Create/SocialSongFind.swift:76)
- `static func warming(_ asked: [ImportedSong], ready: (ImportedSong) -> Bool) -> [ImportedSong]` (Core/Create/SocialSongFind.swift:92)

### SocialSongFind.Shelf (protocol)

Declared: `Core/Create/SocialSongFind.swift:12`

Used by: not traced (another type has the same name).

Uses: CatalogMerge, ImportMatch, ImportedSong, MediaItem, StoreLookup

- `func cached(_ key: String) -> StoreLookup<MediaItem>` (Core/Create/SocialSongFind.swift:13)
- `func restore(_ key: String) async -> MediaItem?` (Core/Create/SocialSongFind.swift:14)
- `func put(_ value: MediaItem, for key: String)` (Core/Create/SocialSongFind.swift:15)
- `func invalidate(_ key: String)` (Core/Create/SocialSongFind.swift:16)

### SocialSongFind.Source (enum)

Declared: `Core/Create/SocialSongFind.swift:4`

Used by: not traced (another type has the same name).

Uses: CatalogMerge, ImportMatch, ImportedSong, MediaItem, StoreLookup

Cases: phone, kept, doubted, catalog

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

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

### canSubmit (2 types)

- AccountFlow: `Core/Create/AccountForm.swift:130`
- EmailCode: `Core/Create/EmailCode.swift:12`

### chosen (2 types)

- SocialSongFind: `Core/Create/SocialSongFind.swift:63`
- SongCover.Facts: `Core/Artwork/SongCover.swift:41`

### code (3 types)

- AppleStorefront: `Backend/Search/AppleStorefront.swift:4`, `Backend/Search/AppleStorefront.swift:6`
- BackroomLink: `Core/Create/BackroomLink.swift:52`
- CreateService.APIError: `Backend/Create/CreateService.swift:41`

### fields (5 types)

- AccountFlow: `Core/Create/AccountForm.swift:120`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:59`
- ChatOutgoing: `Core/Models/ChatThreads.swift:52`
- FLACTags: `Core/AudioFiles/FLACTags.swift:46`
- SocialFriends: `Backend/Create/SocialFriends.swift:126`

### hint (2 types)

- HistorySongMark: `Views/History/HistorySongSection.swift:11`
- PasswordRule.State: `Core/Create/AccountForm.swift:86`

### invalidate (2 types)

- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:16`
- Store: `Backend/Store/Cache.swift:180`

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

### longest (4 types)

- CleanFadeCheck: `Backend/Clean/CleanPipeline.swift:223`
- EmailCode: `Core/Create/EmailCode.swift:5`
- SongLength: `Core/Shared/SongLength.swift:4`
- TagText: `Core/Support/TagText.swift:4`

### message (25 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- AuthProblem: `Core/Create/AccountForm.swift:52`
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

### next (12 types)

- AccountFlow: `Core/Create/AccountForm.swift:124`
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

### of (20 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- AuthProblem: `Core/Create/AccountForm.swift:24`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentMatch: `Core/Comments/CommentMatch.swift:28`
- CommentSource: `Core/Comments/CommentWire.swift:14`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- ModuleReview: `Core/Modules/ModuleReview.swift:15`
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

### outcome (6 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:8`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:5`
- CommentOutbox: `Core/Comments/CommentWire.swift:274`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:46`
- LyricsService: `Backend/Lyrics/LyricsService.swift:40`
- SignUpReply: `Core/Create/AccountForm.swift:141`

### pick (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:140`
- RecordingPick: `Core/Search/CatalogIdentity.swift:334`
- SocialSongFind: `Core/Create/SocialSongFind.swift:59`
- SongCover: `Core/Artwork/SongCover.swift:47`
- TrackerArtistMatch: `Backend/Tracker/TrackerArtistMatch.swift:7`

### plain (4 types)

- AccountEmail: `Core/Create/AccountForm.swift:102`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:63`
- HTMLText: `Core/Search/HTMLText.swift:8`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:283`

### profile (4 types)

- BackroomLink: `Core/Create/BackroomLink.swift:11`
- DeezerClient: `Backend/Import/DeezerClient.swift:7`
- SocialProfilePage: `Views/Social/SocialProfile.swift:470`
- SocialSample: `Views/Social/SocialSample.swift:202`

### put (5 types)

- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:18`
- ImageStore: `Backend/Artwork/ImageStore.swift:200`
- Shelf: `Backend/Store/Cache.swift:345`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:15`
- Store: `Backend/Store/Cache.swift:164`

### query (5 types)

- RoadTile: `Core/History/RoadLimits.swift:170`
- SchoolSearch: `Core/Models/SchoolSearch.swift:14`
- SearchSession: `Views/Search/SearchView.swift:9`
- SearchView: `Views/Search/SearchView.swift:45`
- SocialSongFind: `Core/Create/SocialSongFind.swift:26`

### ready (5 types)

- CatalogRegroup.Output: `Views/Trackers/ArtistCatalogRegroup.swift:29`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:122`
- SocialSongFind: `Core/Create/SocialSongFind.swift:36`, `Core/Create/SocialSongFind.swift:67`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:19`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:17`

### restore (8 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:146`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:39`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:159`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Cache.swift:143`

### run (13 types)

- AMRFileListDump: `App/BackroomApp.swift:306`
- BackdropDump: `Views/NowPlaying/NativeBackdrop.swift:127`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:195`
- CleanBook: `Core/Clean/CleanRun.swift:42`
- CleanJobs: `Backend/Clean/CleanJobs.swift:15`
- CleanPipeline: `Backend/Clean/CleanPipeline.swift:48`
- FrameDriver: `Views/Shared/SwipePager.swift:352`
- PageSlideDriver: `Views/Shared/SwipePager.swift:155`
- PausingClock: `Core/Create/PausingClock.swift:11`
- Retry: `Core/Work/Retry.swift:6`
- SongMenu: `Views/Shared/SongMenu.swift:10`
- Toast.Action: `Views/Shared/Toast.swift:14`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:109`

### send (8 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:99`
- CreateService: `Backend/Create/CreateService.swift:779`
- DropUpload: `Core/Create/DropUpload.swift:5`
- MessageBar: `Views/Shared/MessageBar.swift:6`
- SocialChats: `Views/Social/SocialChats.swift:32`
- SocialReportStore: `Views/Social/SocialReportStore.swift:32`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:50`
- SongOutbox: `Views/Social/SongShareSheet.swift:247`

### shortest (3 types)

- EmailCode: `Core/Create/EmailCode.swift:4`
- PasswordRule: `Core/Create/AccountForm.swift:77`
- PlayCount: `Core/Library/PlayHistoryList.swift:15`

### site (3 types)

- BackroomLink: `Core/Create/BackroomLink.swift:4`
- ExportifyImportSheet: `Views/Settings/ExportifyImportView.swift:5`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:189`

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
- SongLoading: `Backend/Playback/StartPlayback.swift:89`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- SpeedingMark: `Core/History/Speeding.swift:9`
- StartPlayback: `Backend/Playback/StartPlayback.swift:17`, `Backend/Playback/StartPlayback.swift:28`

### songID (7 types)

- BackroomLink: `Core/Create/BackroomLink.swift:31`
- ChatLine: `Core/Models/ChatThreads.swift:35`
- ChatRow: `Core/Models/ChatThreads.swift:11`
- CommentNotice: `Core/Comments/CommentNotice.swift:13`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:40`
- PendingComment: `Core/Comments/CommentWire.swift:206`
- ResolvedSong: `Core/Comments/CommentWire.swift:141`

### source (6 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:14`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:15`
- ImageKey: `Backend/Artwork/ImageStore.swift:41`
- Lyrics: `Core/Models/MusicModels.swift:175`
- MediaItem: `Core/Models/MusicModels.swift:30`
- SocialSongFind: `Core/Create/SocialSongFind.swift:53`

### state (12 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- LockScreenSync: `Core/Playback/LockScreenSync.swift:16`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:291`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:65`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- PasswordRule: `Core/Create/AccountForm.swift:94`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`
- SongCommentVersionSwipe: `Views/NowPlaying/SongCommentsViews.swift:151`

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
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:957`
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
