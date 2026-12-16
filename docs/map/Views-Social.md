# Views-Social

Folder `Backroom/Views/Social`: 17 files, 112 types, 390 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (90), Core-Shared (45), Core-Models (31), Backend-Create (26), Backend-Settings (6), Core-Stats (6), Backend-Search (5), Views-Library (5), Core-Library (4), Backend-Playback (3), Core-Support (3), Backend-History (2), Backend-Support (2), Core-Comments (2), Core-History (2), Views-Album (2), Views-Artist (2), Views-Onboarding (2), Backend-Artwork (1), Backend-Comments (1), Backend-Library (1), Backend-SavedData (1), Backend-State (1), Core-Artwork (1), Core-Create (1), Core-Import (1), Debug (1), Views-NowPlaying (1).

Its types are used from: Debug (16), Views-Library (5), App (3), Views-Settings (1), Views-Shared (1).

## Files

- `Views/Social/CommentNoticeRows.swift`: CommentNoticeRow, CommentNoticeRows, CommentNoticeSamples
- `Views/Social/InboxNoticeRows.swift`: InboxFriendRow, InboxNoticeRows, InboxNoticeRows.LiveDay
- `Views/Social/PastRecapSync.swift`: PastRecapSync
- `Views/Social/SocialChatPage.swift`: SocialChatPage, SocialMessage, SocialMessageRow, SocialPersonTitle, SocialRepliedCard, SocialSample (extension)
- `Views/Social/SocialChats.swift`: SocialChats
- `Views/Social/SocialInbox.swift`: SocialInbox, SocialReactionRow, SocialRecapCard, SocialReply, View (extension)
- `Views/Social/SocialPictureOpen.swift`: EnvironmentValues (extension), View (extension)
- `Views/Social/SocialProfile.swift`: FriendSymbol, SocialChartRow, SocialChips, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialGhost, SocialIcon, SocialIconButton, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageTitle, SocialPerson (extension), SocialProfileHeader, SocialProfilePage, SocialRank, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialTop50Page, SocialTopArtistsPage, View (extension)
- `Views/Social/SocialProfileCode.swift`: BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, ProfileQR, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialShareProfileButton
- `Views/Social/SocialRecapReveal.swift`: SocialMedal, SocialRecap (extension), SocialRecapAlbum, SocialRecapPage, SocialRecapPodium, SocialRecapReveal, SocialRecapTracks
- `Views/Social/SocialReportStore.swift`: SocialReportMenu, SocialReportStore
- `Views/Social/SocialSample.swift`: ProfileColor (extension), SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialProfile (extension), SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSong (extension), SocialStamp, SocialStampView
- `Views/Social/SocialSchoolSearch.swift`: SchoolFinder, SocialSchoolSearchPage
- `Views/Social/SocialSettings.swift`: SocialFavoriteFourPage, SocialFriendRequests, SocialMessagesFrom, SocialSettingsSections, SocialSettingsSync
- `Views/Social/SocialView.swift`: EnvironmentValues (extension), SocialChatRow, SocialFeed, SocialInboxArrow, SocialInboxState, SocialNotesRow, SocialPage, SocialPageHost, SocialProfileTap, SocialPush, SocialRoute, SocialRouteDestination, SocialSheetPush, SocialView, View (extension)
- `Views/Social/SocialZoom.swift`: EnvironmentValues (extension), SocialZoom, View (extension)
- `Views/Social/SongShareSheet.swift`: BackroomShareTile, SocialSentSongCard, SongCodeCard, SongOutbox, SongSendFace, SongShareSheet

## Types

### BackroomCodeCard (struct)

Declared: `Views/Social/SocialProfileCode.swift:30`

Used by 1 files: `Views/Social/SongShareSheet.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SocialProfileCode.swift:31)
- `let title: String` (Views/Social/SocialProfileCode.swift:32)
- `let caption: String` (Views/Social/SocialProfileCode.swift:33)
- `let label: String` (Views/Social/SocialProfileCode.swift:34)
- `let middle: Middle` (Views/Social/SocialProfileCode.swift:35)
- `static var codeSide: CGFloat` (Views/Social/SocialProfileCode.swift:36)
- `static var width: CGFloat` (Views/Social/SocialProfileCode.swift:37)
- `var body: some View` (Views/Social/SocialProfileCode.swift:39)

### BackroomCodeImage (enum)

Declared: `Views/Social/SocialProfileCode.swift:122`

Used by 1 files: `Views/Social/SongShareSheet.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `static func share(_ card: some View, link: URL)` (Views/Social/SocialProfileCode.swift:123)

### BackroomCodeSheetBody (struct)

Declared: `Views/Social/SocialProfileCode.swift:97`

Used by 1 files: `Views/Social/SongShareSheet.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SocialProfileCode.swift:98)
- `let label: String` (Views/Social/SocialProfileCode.swift:99)
- `let card: Card` (Views/Social/SocialProfileCode.swift:100)
- `let share: () -> Void` (Views/Social/SocialProfileCode.swift:101)
- `var body: some View` (Views/Social/SocialProfileCode.swift:103)

### BackroomShareTile (struct)

Declared: `Views/Social/SongShareSheet.swift:192`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, ChatSend, Covers, CreateService, Design, Design.Social, Design.Space, Haptics, MediaItem, MessageBar, ModSettings, Palette, PictureCard, PictureCardLook, ProfileColor, SentKeys, ShareKit, SocialAvatar, SocialChats, SocialFriends, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongOutbox, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `let title: String` (Views/Social/SongShareSheet.swift:193)
- `let icon: String` (Views/Social/SongShareSheet.swift:194)
- `let run: () -> Void` (Views/Social/SongShareSheet.swift:195)
- `var body: some View` (Views/Social/SongShareSheet.swift:197)

### CommentNoticeRow (struct)

Declared: `Views/Social/CommentNoticeRows.swift:39`

Used by: no other file.

Uses: CommentNotice, CommentNoticeRows, CommentNoticeSamples, CommentNoticeText, CommentsService, Design, Design.Social, Design.Space, InboxGroups, InitialPicture, Palette, SongCommentAvatar, TileGrid, TrailingSwipeMarker.View

- `let notice: CommentNotice` (Views/Social/CommentNoticeRows.swift:40)
- `var body: some View` (Views/Social/CommentNoticeRows.swift:42)

### CommentNoticeRows (struct)

Declared: `Views/Social/CommentNoticeRows.swift:4`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: CommentNotice, CommentNoticeRow, CommentNoticeSamples, CommentNoticeText, CommentsService, Design, Design.Social, Design.Space, InboxGroups, InitialPicture, Palette, SongCommentAvatar, TileGrid, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/CommentNoticeRows.swift:7)

### CommentNoticeSamples (enum)

Declared: `Views/Social/CommentNoticeRows.swift:70`

Used by: no other file.

Uses: CommentNotice, CommentNoticeRow, CommentNoticeRows, CommentNoticeText, CommentsService, Design, Design.Social, Design.Space, InboxGroups, InitialPicture, Palette, SongCommentAvatar, TileGrid, TrailingSwipeMarker.View

- `static let rows: [CommentNotice]` (Views/Social/CommentNoticeRows.swift:71)

### FriendSymbol (enum)

Declared: `Views/Social/SocialProfile.swift:5`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `static func icon(_ state: SocialFriends.State) -> String` (Views/Social/SocialProfile.swift:6)
- `static func label(_ state: SocialFriends.State) -> String` (Views/Social/SocialProfile.swift:14)

### InboxFriendRow (struct)

Declared: `Views/Social/InboxNoticeRows.swift:75`

Used by: no other file.

Uses: CreateService, Design, Design.Social, Design.Space, InboxNotice, InboxNoticeRows, InboxNoticeRows.LiveDay, InboxNotices, Palette, ProfileColor, SocialAvatar, SocialFriends, SocialPerson, SocialReaction, SocialReactionDay, SocialSample, SocialSong, TileGrid, TrailingSwipeMarker.View

- `let notice: InboxNotice` (Views/Social/InboxNoticeRows.swift:76)
- `let person: SocialPerson` (Views/Social/InboxNoticeRows.swift:77)
- `var body: some View` (Views/Social/InboxNoticeRows.swift:79)

### InboxNoticeRows (struct)

Declared: `Views/Social/InboxNoticeRows.swift:4`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: CreateService, Design, Design.Social, Design.Space, InboxFriendRow, InboxNotice, InboxNotices, Palette, ProfileColor, SocialAvatar, SocialFriends, SocialPerson, SocialReaction, SocialReactionDay, SocialSample, SocialSong, TileGrid, TrailingSwipeMarker.View

- `let reactions: (SocialReactionDay) -> Reactions` (Views/Social/InboxNoticeRows.swift:5)
- `var body: some View` (Views/Social/InboxNoticeRows.swift:16)

### InboxNoticeRows.LiveDay (struct)

Declared: `Views/Social/InboxNoticeRows.swift:9`

Used by: no other file.

Uses: CreateService, Design, Design.Social, Design.Space, InboxFriendRow, InboxNotice, InboxNotices, Palette, ProfileColor, SocialAvatar, SocialFriends, SocialPerson, SocialReaction, SocialReactionDay, SocialSample, SocialSong, TileGrid, TrailingSwipeMarker.View

- `let title: String` (Views/Social/InboxNoticeRows.swift:10)
- `let reactions: [SocialReaction]` (Views/Social/InboxNoticeRows.swift:11)
- `let friends: [(notice: InboxNotice, person: SocialPerson)]` (Views/Social/InboxNoticeRows.swift:12)
- `var id: String` (Views/Social/InboxNoticeRows.swift:13)

### PastRecapSync (struct)

Declared: `Views/Social/PastRecapSync.swift:3`

Used by 1 files: `App/ContentView.swift` 1

Uses: CreateService, TrailingSwipeMarker.View, WeeklyRecapNotifier

- `var body: some View` (Views/Social/PastRecapSync.swift:6)

### ProfileQR (enum)

Declared: `Views/Social/SocialProfileCode.swift:6`

Used by: no other file.

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `static func image(_ text: String, pixels: CGFloat) -> UIImage?` (Views/Social/SocialProfileCode.swift:7)

### SchoolFinder (class)

Declared: `Views/Social/SocialSchoolSearch.swift:6`

Used by: no other file.

Uses: Design, Design.List, Design.Space, Palette, SchoolPlace, SchoolSearch, SearchService.Section, SocialSchoolSearchPage, TileLabel, TrailingSwipeMarker.View

- `private(set) var rows: [SchoolPlace]` (Views/Social/SocialSchoolSearch.swift:7)
- `private(set) var failed` (Views/Social/SocialSchoolSearch.swift:8)
- `private(set) var asked` (Views/Social/SocialSchoolSearch.swift:9)
- `override init()` (Views/Social/SocialSchoolSearch.swift:12)
- `func search(_ text: String)` (Views/Social/SocialSchoolSearch.swift:20)
- `nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter)` (Views/Social/SocialSchoolSearch.swift:32)
- `nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error)` (Views/Social/SocialSchoolSearch.swift:39)

### SocialAvatar (struct)

Declared: `Views/Social/SocialSample.swift:294`

Used by 8 files: `Debug/CornersView.swift` 2, `Views/Social/InboxNoticeRows.swift` 1, `Views/Social/SocialChatPage.swift` 2, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialPictureOpen.swift` 1, `Views/Social/SocialProfile.swift` 7, `Views/Social/SocialView.swift` 2, `Views/Social/SongShareSheet.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let person: SocialPerson` (Views/Social/SocialSample.swift:295)
- `let side: CGFloat` (Views/Social/SocialSample.swift:296)
- `var fit: PictureFit` (Views/Social/SocialSample.swift:297)
- `var body: some View` (Views/Social/SocialSample.swift:299)

### SocialChartRow (struct)

Declared: `Views/Social/SocialProfile.swift:732`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let rank: Int` (Views/Social/SocialProfile.swift:733)
- `let row: SocialChartSong` (Views/Social/SocialProfile.swift:734)
- `let showsMove: Bool` (Views/Social/SocialProfile.swift:735)
- `var extraOnly` (Views/Social/SocialProfile.swift:736)
- `var body: some View` (Views/Social/SocialProfile.swift:738)

### SocialChartSong (struct)

Declared: `Views/Social/SocialSample.swift:164`

Used by 1 files: `Views/Social/SocialProfile.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let song: SocialSong` (Views/Social/SocialSample.swift:165)
- `let move: Int?` (Views/Social/SocialSample.swift:166)
- `let listeners: [SocialPerson]` (Views/Social/SocialSample.swift:167)
- `let plays: Int` (Views/Social/SocialSample.swift:168)
- `var id: String` (Views/Social/SocialSample.swift:169)

### SocialChatPage (struct)

Declared: `Views/Social/SocialChatPage.swift:44`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ChatGap, ChatSend, CreateService, Design, Design.Social, Design.Space, MediaItem, MessageBar, ModSettings, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChats, SocialCover, SocialMessage, SocialMessageRow, SocialPerson, SocialPersonTitle, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialChatPage.swift:45)
- `var fromProfile` (Views/Social/SocialChatPage.swift:46)
- `static let timesWidth: CGFloat` (Views/Social/SocialChatPage.swift:53)
- `init(person: SocialPerson, fromProfile: Bool = false)` (Views/Social/SocialChatPage.swift:55)
- `var body: some View` (Views/Social/SocialChatPage.swift:62)

### SocialChatRow (struct)

Declared: `Views/Social/SocialView.swift:337`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let chat: SocialChatSummary` (Views/Social/SocialView.swift:338)
- `var body: some View` (Views/Social/SocialView.swift:340)

### SocialChatSummary (struct)

Declared: `Views/Social/SocialSample.swift:51`

Used by 2 files: `Views/Social/SocialChats.swift` 2, `Views/Social/SocialView.swift` 3

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let person: SocialPerson` (Views/Social/SocialSample.swift:52)
- `let preview: String` (Views/Social/SocialSample.swift:53)
- `let time: String` (Views/Social/SocialSample.swift:54)
- `var id: String` (Views/Social/SocialSample.swift:55)

### SocialChats (enum)

Declared: `Views/Social/SocialChats.swift:5`

Used by 4 files: `Views/Social/SocialChatPage.swift` 2, `Views/Social/SocialInbox.swift` 2, `Views/Social/SocialView.swift` 1, `Views/Social/SongShareSheet.swift` 2

Uses: ChatLine, ChatOutgoing, ChatSong, ChatThreads, CreateService, ITunesProvider, MediaItem, Notice, ProfileColor, ShareKit, SocialChatSummary, SocialFriends, SocialFriends.Person, SocialMessage, SocialPerson, SocialSong, Toast

- `static func thread(with person: SocialPerson) async -> [SocialMessage]?` (Views/Social/SocialChats.swift:6)
- `static func list() async -> [SocialChatSummary]?` (Views/Social/SocialChats.swift:15)
- `static func person(_ live: SocialFriends.Person) -> SocialPerson` (Views/Social/SocialChats.swift:27)
- `static func send(_ message: ChatOutgoing?) async -> Bool` (Views/Social/SocialChats.swift:32)
- `static func song(_ item: MediaItem) -> ChatSong` (Views/Social/SocialChats.swift:43)
- `static func message(_ line: ChatLine, person: SocialPerson, items: [String: MediaItem]) -> SocialMessage` (Views/Social/SocialChats.swift:47)

### SocialChips (struct)

Declared: `Views/Social/SocialProfile.swift:905`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let songs: [SocialSong]` (Views/Social/SocialProfile.swift:906)
- `var body: some View` (Views/Social/SocialProfile.swift:908)

### SocialCover (struct)

Declared: `Views/Social/SocialSample.swift:306`

Used by 5 files: `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialInbox.swift` 2, `Views/Social/SocialProfile.swift` 3, `Views/Social/SocialSettings.swift` 1, `Views/Social/SocialView.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let song: SocialSong` (Views/Social/SocialSample.swift:307)
- `let side: CGFloat` (Views/Social/SocialSample.swift:308)
- `var fit: PictureFit` (Views/Social/SocialSample.swift:309)
- `var body: some View` (Views/Social/SocialSample.swift:311)

### SocialFaces (struct)

Declared: `Views/Social/SocialProfile.swift:645`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let people: [SocialPerson]` (Views/Social/SocialProfile.swift:646)
- `let side: CGFloat` (Views/Social/SocialProfile.swift:647)
- `var body: some View` (Views/Social/SocialProfile.swift:649)

### SocialFavoriteFourPage (struct)

Declared: `Views/Social/SocialSettings.swift:164`

Used by: no other file.

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, ListeningShare, Palette, SafeLog, SearchService.Section, SocialCover, SocialFriendRequests, SocialFriends, SocialListening, SocialMessagesFrom, SocialSample, SocialSchoolSearchPage, SocialSettingsSections, SocialSettingsSync, SocialSong, TrailingSwipeMarker.View

- `var saved: String` (Views/Social/SocialSettings.swift:165)
- `var body: some View` (Views/Social/SocialSettings.swift:169)

### SocialFeed (struct)

Declared: `Views/Social/SocialView.swift:213`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialView.swift:231)

### SocialFindButton (struct)

Declared: `Views/Social/SocialProfile.swift:76`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:79)

### SocialFindFriends (struct)

Declared: `Views/Social/SocialProfile.swift:108`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:130)

### SocialFlow (struct)

Declared: `Views/Social/SocialProfile.swift:924`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let spacing: CGFloat` (Views/Social/SocialProfile.swift:925)
- `func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize` (Views/Social/SocialProfile.swift:927)
- `func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ())` (Views/Social/SocialProfile.swift:935)

### SocialFriendButton (struct)

Declared: `Views/Social/SocialProfile.swift:49`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let state: SocialFriends.State` (Views/Social/SocialProfile.swift:50)
- `let action: () -> Void` (Views/Social/SocialProfile.swift:51)
- `var body: some View` (Views/Social/SocialProfile.swift:53)

### SocialFriendRequests (enum)

Declared: `Views/Social/SocialSettings.swift:4`

Used by: no other file.

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, ListeningShare, Palette, SafeLog, SearchService.Section, SocialCover, SocialFavoriteFourPage, SocialFriends, SocialListening, SocialMessagesFrom, SocialSample, SocialSchoolSearchPage, SocialSettingsSections, SocialSettingsSync, SocialSong, TrailingSwipeMarker.View

Cases: needOK, off

- `var id: String` (Views/Social/SocialSettings.swift:6)
- `var title: String` (Views/Social/SocialSettings.swift:7)

### SocialGhost (enum)

Declared: `Views/Social/SocialProfile.swift:275`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

Cases: off, hour, day, twoDays, untilOff

- `var id: String` (Views/Social/SocialProfile.swift:277)
- `var title: String` (Views/Social/SocialProfile.swift:279)
- `var length: TimeInterval?` (Views/Social/SocialProfile.swift:289)
- `static func current(choice: String, until: String, now: Date = Date()) -> SocialGhost` (Views/Social/SocialProfile.swift:298)

### SocialIcon (struct)

Declared: `Views/Social/SocialProfile.swift:24`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let icon: String` (Views/Social/SocialProfile.swift:25)
- `var body: some View` (Views/Social/SocialProfile.swift:27)

### SocialIconButton (struct)

Declared: `Views/Social/SocialProfile.swift:37`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let icon: String` (Views/Social/SocialProfile.swift:38)
- `let label: String` (Views/Social/SocialProfile.swift:39)
- `let action: () -> Void` (Views/Social/SocialProfile.swift:40)
- `var body: some View` (Views/Social/SocialProfile.swift:42)

### SocialInbox (struct)

Declared: `Views/Social/SocialInbox.swift:4`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: AppRouter, ArtworkView, ChatSend, ChatSong, CommentNoticeRows, Design, Design.Social, Design.Space, Haptics, HistoryText, InboxEvent, InboxGroups, InboxNoticeRows, MessageBar, Palette, PastRecap, PictureCard, PictureCardLook, PlayHistory, SheetBottomStack, SocialAvatar, SocialChats, SocialCover, SocialInboxState, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialReaction, SocialReactionRow, SocialRecap, SocialRecapCard, SocialRecapReveal, SocialReply, SocialSample, SocialSong, SocialStamp, SocialStampView, TileGrid, TrailingSwipeMarker.View, WeeklyRecapNotice, WeeklyRecapNotifier

- `static func grouped(_ reactions: [SocialReaction]) -> [(reaction: SocialReaction, others: Int)]` (Views/Social/SocialInbox.swift:33)
- `var body: some View` (Views/Social/SocialInbox.swift:43)

### SocialInboxArrow (struct)

Declared: `Views/Social/SocialView.swift:277`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialView.swift:280)

### SocialInboxState (class)

Declared: `Views/Social/SocialView.swift:5`

Used by 3 files: `Debug/ScreenLaunch.swift` 1, `Views/Library/LibraryView.swift` 5, `Views/Social/SocialInbox.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SocialView.swift:6)
- `private(set) var open` (Views/Social/SocialView.swift:7)
- `private(set) var unread` (Views/Social/SocialView.swift:8)
- `func toggle()` (Views/Social/SocialView.swift:10)
- `func set(_ shown: Bool, animated: Bool = true)` (Views/Social/SocialView.swift:14)
- `func close()` (Views/Social/SocialView.swift:24)

### SocialLinkBar (struct)

Declared: `Views/Social/SocialProfileCode.swift:181`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SocialProfileCode.swift:182)
- `let label: String` (Views/Social/SocialProfileCode.swift:183)
- `let copy: () -> Void` (Views/Social/SocialProfileCode.swift:184)
- `var body: some View` (Views/Social/SocialProfileCode.swift:187)

### SocialLinkOpener (class)

Declared: `Views/Social/SocialProfileCode.swift:215`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SocialProfileCode.swift:216)
- `func open(_ url: URL) -> Bool` (Views/Social/SocialProfileCode.swift:218)

### SocialLinkProfile (struct)

Declared: `Views/Social/SocialProfileCode.swift:241`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkOpener, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `let id: String` (Views/Social/SocialProfileCode.swift:242)
- `var body: some View` (Views/Social/SocialProfileCode.swift:248)

### SocialListener (struct)

Declared: `Views/Social/SocialSample.swift:172`

Used by 1 files: `Views/Social/SocialProfile.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let person: SocialPerson` (Views/Social/SocialSample.swift:173)
- `let plays: Int` (Views/Social/SocialSample.swift:174)
- `let time: String` (Views/Social/SocialSample.swift:175)
- `let songs: [SocialSong]` (Views/Social/SocialSample.swift:176)
- `var id: String` (Views/Social/SocialSample.swift:177)

### SocialListenersPage (struct)

Declared: `Views/Social/SocialProfile.swift:858`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let artist: SocialSchoolArtist` (Views/Social/SocialProfile.swift:859)
- `var body: some View` (Views/Social/SocialProfile.swift:861)

### SocialListening (enum)

Declared: `Views/Social/SocialProfile.swift:307`

Used by 2 files: `App/BackroomApp.swift` 1, `Views/Social/SocialSettings.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `static func start()` (Views/Social/SocialProfile.swift:312)
- `static func signedIn(_ me: String)` (Views/Social/SocialProfile.swift:332)
- `static var ghostOn: Bool` (Views/Social/SocialProfile.swift:342)
- `static func sharePlay(_ entry: PlayHistoryEntry)` (Views/Social/SocialProfile.swift:355)
- `static var sharingOn: Bool` (Views/Social/SocialProfile.swift:364)
- `static func sharingChanged(_ on: Bool)` (Views/Social/SocialProfile.swift:368)
- `static func ghostChanged(_ picked: SocialGhost)` (Views/Social/SocialProfile.swift:389)

### SocialLiveFriendButton (struct)

Declared: `Views/Social/SocialProfile.swift:595`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let id: String` (Views/Social/SocialProfile.swift:596)
- `let person: SocialPerson` (Views/Social/SocialProfile.swift:597)
- `var fromChat` (Views/Social/SocialProfile.swift:598)
- `var body: some View` (Views/Social/SocialProfile.swift:609)

### SocialLiveProfile (struct)

Declared: `Views/Social/SocialProfile.swift:572`

Used by 1 files: `Views/Social/SocialView.swift` 2

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialFriends.Person` (Views/Social/SocialProfile.swift:573)
- `var body: some View` (Views/Social/SocialProfile.swift:576)

### SocialMeButton (struct)

Declared: `Views/Social/SocialProfile.swift:93`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:97)

### SocialMedal (enum)

Declared: `Views/Social/SocialRecapReveal.swift:4`

Used by 1 files: `Views/Social/SocialProfile.swift` 1

Uses: AlbumBackdrop, ArtistPhotoView, ArtworkView, Design, Design.Social, Design.Space, Haptics, HistoryText, Palette, PlayHistory, ShareText, SocialRecap, SocialRecapAlbum, SocialRecapPage, SocialRecapPodium, SocialRecapReveal, SocialRecapTracks, StartPlayback, SwipePager, TileGrid, TileLabel, TrailingSwipeMarker.View, WeeklyRecapCard, WeeklyRecapData, WeeklyRecapData.Sign

- `static let colors: [Color]` (Views/Social/SocialRecapReveal.swift:5)
- `static let stage` (Views/Social/SocialRecapReveal.swift:6)

### SocialMessage (struct)

Declared: `Views/Social/SocialChatPage.swift:4`

Used by 3 files: `Debug/CornersView.swift` 1, `Views/Social/SocialChats.swift` 3, `Views/Social/SongShareSheet.swift` 3

Uses: ChatGap, ChatSend, CreateService, Design, Design.Social, Design.Space, MediaItem, MessageBar, ModSettings, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialChats, SocialCover, SocialMessageRow, SocialPerson, SocialPersonTitle, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `var id` (Views/Social/SocialChatPage.swift:5)
- `let fromMe: Bool` (Views/Social/SocialChatPage.swift:6)
- `let text: String` (Views/Social/SocialChatPage.swift:7)
- `let time: String` (Views/Social/SocialChatPage.swift:8)
- `var day: String?` (Views/Social/SocialChatPage.swift:9)
- `var repliedTo: SocialSong?` (Views/Social/SocialChatPage.swift:10)
- `var song: MediaItem?` (Views/Social/SocialChatPage.swift:11)
- `var caption: String?` (Views/Social/SocialChatPage.swift:12)

### SocialMessageButton (struct)

Declared: `Views/Social/SocialProfile.swift:582`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialProfile.swift:583)
- `let fromChat: Bool` (Views/Social/SocialProfile.swift:584)
- `var body: some View` (Views/Social/SocialProfile.swift:588)

### SocialMessageRow (struct)

Declared: `Views/Social/SocialChatPage.swift:150`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ChatGap, ChatSend, CreateService, Design, Design.Social, Design.Space, MediaItem, MessageBar, ModSettings, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialChats, SocialCover, SocialMessage, SocialPerson, SocialPersonTitle, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let message: SocialMessage` (Views/Social/SocialChatPage.swift:151)
- `let person: SocialPerson` (Views/Social/SocialChatPage.swift:152)
- `let reveal: CGFloat` (Views/Social/SocialChatPage.swift:153)
- `let onTap: () -> Void` (Views/Social/SocialChatPage.swift:154)
- `let onPlay: (SocialSong) -> Void` (Views/Social/SocialChatPage.swift:155)
- `static let bubble` (Views/Social/SocialChatPage.swift:156)
- `var body: some View` (Views/Social/SocialChatPage.swift:158)

### SocialMessagesFrom (enum)

Declared: `Views/Social/SocialSettings.swift:10`

Used by: no other file.

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, ListeningShare, Palette, SafeLog, SearchService.Section, SocialCover, SocialFavoriteFourPage, SocialFriendRequests, SocialFriends, SocialListening, SocialSample, SocialSchoolSearchPage, SocialSettingsSections, SocialSettingsSync, SocialSong, TrailingSwipeMarker.View

Cases: friends, nobody

- `var id: String` (Views/Social/SocialSettings.swift:12)
- `var title: String` (Views/Social/SocialSettings.swift:13)

### SocialMoveLabel (struct)

Declared: `Views/Social/SocialProfile.swift:775`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `func makeBody(configuration: Configuration) -> some View` (Views/Social/SocialProfile.swift:776)

### SocialMyProfile (struct)

Declared: `Views/Social/SocialProfile.swift:422`

Used by 2 files: `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialView.swift` 2

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:436)

### SocialNote (struct)

Declared: `Views/Social/SocialSample.swift:44`

Used by 2 files: `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialView.swift` 5

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let person: SocialPerson` (Views/Social/SocialSample.swift:45)
- `let song: SocialSong` (Views/Social/SocialSample.swift:46)
- `let time: String` (Views/Social/SocialSample.swift:47)
- `var id: String` (Views/Social/SocialSample.swift:48)

### SocialNotesRow (struct)

Declared: `Views/Social/SocialView.swift:289`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let notes: [SocialNote]` (Views/Social/SocialView.swift:290)
- `let onTap: (SocialNote) -> Void` (Views/Social/SocialView.swift:291)
- `static let side: CGFloat` (Views/Social/SocialView.swift:292)
- `static let avatar: CGFloat` (Views/Social/SocialView.swift:293)
- `static let hang: CGFloat` (Views/Social/SocialView.swift:294)
- `var body: some View` (Views/Social/SocialView.swift:296)

### SocialPage (enum)

Declared: `Views/Social/SocialView.swift:71`

Used by 1 files: `Views/Social/SocialZoom.swift` 2

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

Cases: me, person, live, link, chat, school, top50, topArtists, listeners

- `var id: Self` (Views/Social/SocialView.swift:82)
- `var page: some View` (Views/Social/SocialView.swift:84)

### SocialPageHost (struct)

Declared: `Views/Social/SocialView.swift:150`

Used by 2 files: `Views/Social/SocialProfile.swift` 2, `Views/Social/SocialZoom.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let page: SocialPage` (Views/Social/SocialView.swift:151)
- `var body: some View` (Views/Social/SocialView.swift:154)

### SocialPageTitle (struct)

Declared: `Views/Social/SocialProfile.swift:689`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let title: String` (Views/Social/SocialProfile.swift:690)
- `let subtitle: String` (Views/Social/SocialProfile.swift:691)
- `var body: some View` (Views/Social/SocialProfile.swift:693)

### SocialPerson (struct)

Declared: `Views/Social/SocialSample.swift:28`; extended: `Views/Social/SocialProfile.swift:85`

Used by 10 files: `Views/Social/InboxNoticeRows.swift` 4, `Views/Social/SocialChatPage.swift` 6, `Views/Social/SocialChats.swift` 4, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialPictureOpen.swift` 4, `Views/Social/SocialProfileCode.swift` 5, `Views/Social/SocialReportStore.swift` 3, `Views/Social/SocialView.swift` 5, `Views/Social/SocialZoom.swift` 5, `Views/Social/SongShareSheet.swift` 6

Uses: ArtistPhotoView, AvatarImage, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, ImportedSong, InitialPicture, LibrarySectionHeader, ListeningShare, MediaItem, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PictureFit, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChatSummary, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialNote, SocialPageHost, SocialPageTitle, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, SocialTop50Page, SocialTopArtistsPage, StartPlayback, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View, WeeklyRecapCard

- `static func myself(photo: String?) -> SocialPerson` (Views/Social/SocialProfile.swift:86)
- `let name: String` (Views/Social/SocialSample.swift:29)
- `let color: Color` (Views/Social/SocialSample.swift:30)
- `var live: SocialFriends.Person?` (Views/Social/SocialSample.swift:31)
- `var avatarPath: String?` (Views/Social/SocialSample.swift:32)
- `var id: String` (Views/Social/SocialSample.swift:33)
- `var firstName: String` (Views/Social/SocialSample.swift:34)

### SocialPersonTitle (struct)

Declared: `Views/Social/SocialChatPage.swift:27`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: ChatGap, ChatSend, CreateService, Design, Design.Social, Design.Space, MediaItem, MessageBar, ModSettings, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialChats, SocialCover, SocialMessage, SocialMessageRow, SocialPerson, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialChatPage.swift:28)
- `var anchored` (Views/Social/SocialChatPage.swift:29)
- `var body: some View` (Views/Social/SocialChatPage.swift:31)

### SocialPlay (enum)

Declared: `Views/Social/SocialSample.swift:107`

Used by 5 files: `Views/Social/SocialChatPage.swift` 3, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialProfile.swift` 5, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialView.swift` 2

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `static func play(_ song: SocialSong)` (Views/Social/SocialSample.swift:108)
- `static func warm(_ songs: [SocialSong]) async` (Views/Social/SocialSample.swift:116)
- `static func item(for song: SocialSong) async -> MediaItem?` (Views/Social/SocialSample.swift:120)
- `static func play(_ item: MediaItem)` (Views/Social/SocialSample.swift:124)

### SocialProfile (struct)

Declared: `Views/Social/SocialSample.swift:133`; extended: `Views/Social/SocialSample.swift:154`

Used by 2 files: `Views/Social/SocialProfile.swift` 2, `Views/Social/SocialProfileCode.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let person: SocialPerson` (Views/Social/SocialSample.swift:134)
- `let knownFor: String` (Views/Social/SocialSample.swift:135)
- `let shared: [SocialPerson]` (Views/Social/SocialSample.swift:136)
- `let sharedMore: Int` (Views/Social/SocialSample.swift:137)
- `let favorites: [SocialSong]` (Views/Social/SocialSample.swift:138)
- `let isFriend: Bool` (Views/Social/SocialSample.swift:139)
- `var liveID: String?` (Views/Social/SocialSample.swift:140)
- `var opensSchool` (Views/Social/SocialSample.swift:141)
- `init(live person: SocialFriends.Person)` (Views/Social/SocialSample.swift:155)

### SocialProfileCodeCard (struct)

Declared: `Views/Social/SocialProfileCode.swift:70`

Used by: no other file.

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SocialProfileCode.swift:71)
- `let person: SocialPerson` (Views/Social/SocialProfileCode.swift:72)
- `let face: UIImage?` (Views/Social/SocialProfileCode.swift:73)
- `let caption: String` (Views/Social/SocialProfileCode.swift:74)
- `static let faceSide: CGFloat` (Views/Social/SocialProfileCode.swift:75)
- `var body: some View` (Views/Social/SocialProfileCode.swift:77)

### SocialProfileCodeSheet (struct)

Declared: `Views/Social/SocialProfileCode.swift:134`

Used by: no other file.

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfilePage, SocialRoute, SocialShareProfileButton, Toast, TopBarButton, TrailingSwipeMarker.View

- `let id: String` (Views/Social/SocialProfileCode.swift:135)
- `init(id: String, person: SocialPerson)` (Views/Social/SocialProfileCode.swift:140)
- `var body: some View` (Views/Social/SocialProfileCode.swift:149)

### SocialProfileHeader (struct)

Declared: `Views/Social/SocialProfile.swift:58`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialProfile.swift:59)
- `let info: () -> Info` (Views/Social/SocialProfile.swift:60)
- `let trailing: () -> Trailing` (Views/Social/SocialProfile.swift:61)
- `var body: some View` (Views/Social/SocialProfile.swift:63)

### SocialProfilePage (struct)

Declared: `Views/Social/SocialProfile.swift:469`

Used by 2 files: `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let profile: SocialProfile` (Views/Social/SocialProfile.swift:470)
- `var fromChat` (Views/Social/SocialProfile.swift:471)
- `var body: some View` (Views/Social/SocialProfile.swift:477)

### SocialProfileTap (struct)

Declared: `Views/Social/SocialView.swift:173`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialView.swift:174)
- `var fromChat` (Views/Social/SocialView.swift:175)
- `var zoomsFromHere` (Views/Social/SocialView.swift:176)
- `func body(content: Content) -> some View` (Views/Social/SocialView.swift:181)

### SocialPush (struct)

Declared: `Views/Social/SocialView.swift:116`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let open: (SocialPage) -> Void` (Views/Social/SocialView.swift:117)
- `func callAsFunction(_ page: SocialPage)` (Views/Social/SocialView.swift:119)
- `static var root: SocialPush` (Views/Social/SocialView.swift:123)

### SocialRank (struct)

Declared: `Views/Social/SocialProfile.swift:722`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let rank: Int` (Views/Social/SocialProfile.swift:723)
- `var body: some View` (Views/Social/SocialProfile.swift:725)

### SocialReaction (struct)

Declared: `Views/Social/SocialSample.swift:62`

Used by 2 files: `Views/Social/InboxNoticeRows.swift` 2, `Views/Social/SocialInbox.swift` 4

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let person: SocialPerson` (Views/Social/SocialSample.swift:63)
- `let song: SocialSong` (Views/Social/SocialSample.swift:64)
- `let stamp: String` (Views/Social/SocialSample.swift:65)
- `let time: String` (Views/Social/SocialSample.swift:66)
- `var id: String` (Views/Social/SocialSample.swift:67)

### SocialReactionDay (struct)

Declared: `Views/Social/SocialSample.swift:70`

Used by 1 files: `Views/Social/InboxNoticeRows.swift` 2

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let title: String` (Views/Social/SocialSample.swift:71)
- `let reactions: [SocialReaction]` (Views/Social/SocialSample.swift:72)
- `var id: String` (Views/Social/SocialSample.swift:73)

### SocialReactionRow (struct)

Declared: `Views/Social/SocialInbox.swift:259`

Used by: no other file.

Uses: AppRouter, ArtworkView, ChatSend, ChatSong, CommentNoticeRows, Design, Design.Social, Design.Space, Haptics, HistoryText, InboxEvent, InboxGroups, InboxNoticeRows, MessageBar, Palette, PastRecap, PictureCard, PictureCardLook, PlayHistory, SheetBottomStack, SocialAvatar, SocialChats, SocialCover, SocialInbox, SocialInboxState, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialReaction, SocialRecap, SocialRecapCard, SocialRecapReveal, SocialReply, SocialSample, SocialSong, SocialStamp, SocialStampView, TileGrid, TrailingSwipeMarker.View, WeeklyRecapNotice, WeeklyRecapNotifier

- `let reaction: SocialReaction` (Views/Social/SocialInbox.swift:260)
- `var others` (Views/Social/SocialInbox.swift:261)
- `static let cover: CGFloat` (Views/Social/SocialInbox.swift:262)
- `var body: some View` (Views/Social/SocialInbox.swift:264)

### SocialRecap (struct)

Declared: `Views/Social/SocialSample.swift:92`; extended: `Views/Social/SocialRecapReveal.swift:9`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: AlbumBackdrop, ArtistPhotoView, ArtworkView, AvatarImage, Design, Design.Social, Design.Space, Haptics, HistoryText, ImportedSong, InitialPicture, MediaItem, Palette, PictureFit, PlayHistory, ProfileColor, ShareText, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialMedal, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecapAlbum, SocialRecapArtist, SocialRecapPage, SocialRecapPodium, SocialRecapReveal, SocialRecapTrack, SocialRecapTracks, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, SwipePager, TileGrid, TileLabel, TrailingSwipeMarker.View, WeeklyRecapCard, WeeklyRecapData, WeeklyRecapData.Sign

- `var week: DateInterval` (Views/Social/SocialRecapReveal.swift:10)
- `let days: String` (Views/Social/SocialSample.swift:93)
- `let song: SocialSong` (Views/Social/SocialSample.swift:94)
- `var plays` (Views/Social/SocialSample.swift:95)
- `var time` (Views/Social/SocialSample.swift:96)
- `var tracks: [SocialRecapTrack]` (Views/Social/SocialSample.swift:97)
- `var artists: [SocialRecapArtist]` (Views/Social/SocialSample.swift:98)
- `var sign` (Views/Social/SocialSample.swift:99)
- `var weekStarted` (Views/Social/SocialSample.swift:100)
- `var card: WeeklyRecapCard` (Views/Social/SocialSample.swift:103)

### SocialRecapAlbum (struct)

Declared: `Views/Social/SocialRecapReveal.swift:86`

Used by: no other file.

Uses: AlbumBackdrop, ArtistPhotoView, ArtworkView, Design, Design.Social, Design.Space, Haptics, HistoryText, Palette, PlayHistory, ShareText, SocialMedal, SocialRecap, SocialRecapPage, SocialRecapPodium, SocialRecapReveal, SocialRecapTracks, StartPlayback, SwipePager, TileGrid, TileLabel, TrailingSwipeMarker.View, WeeklyRecapCard, WeeklyRecapData, WeeklyRecapData.Sign

- `let album: WeeklyRecapData.Album` (Views/Social/SocialRecapReveal.swift:87)
- `let landed: Bool` (Views/Social/SocialRecapReveal.swift:88)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:90)

### SocialRecapArtist (struct)

Declared: `Views/Social/SocialSample.swift:81`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let name: String` (Views/Social/SocialSample.swift:82)
- `let tracks: Int` (Views/Social/SocialSample.swift:83)

### SocialRecapCard (struct)

Declared: `Views/Social/SocialInbox.swift:230`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AppRouter, ArtworkView, ChatSend, ChatSong, CommentNoticeRows, Design, Design.Social, Design.Space, Haptics, HistoryText, InboxEvent, InboxGroups, InboxNoticeRows, MessageBar, Palette, PastRecap, PictureCard, PictureCardLook, PlayHistory, SheetBottomStack, SocialAvatar, SocialChats, SocialCover, SocialInbox, SocialInboxState, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialReaction, SocialReactionRow, SocialRecap, SocialRecapReveal, SocialReply, SocialSample, SocialSong, SocialStamp, SocialStampView, TileGrid, TrailingSwipeMarker.View, WeeklyRecapNotice, WeeklyRecapNotifier

- `let recap: SocialRecap` (Views/Social/SocialInbox.swift:231)
- `var body: some View` (Views/Social/SocialInbox.swift:233)

### SocialRecapPage (enum)

Declared: `Views/Social/SocialRecapReveal.swift:16`

Used by: no other file.

Uses: AlbumBackdrop, ArtistPhotoView, ArtworkView, Design, Design.Social, Design.Space, Haptics, HistoryText, Palette, PlayHistory, ShareText, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapPodium, SocialRecapReveal, SocialRecapTracks, StartPlayback, SwipePager, TileGrid, TileLabel, TrailingSwipeMarker.View, WeeklyRecapCard, WeeklyRecapData, WeeklyRecapData.Sign

Cases: album, tracks, artists

### SocialRecapPodium (struct)

Declared: `Views/Social/SocialRecapReveal.swift:161`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AlbumBackdrop, ArtistPhotoView, ArtworkView, Design, Design.Social, Design.Space, Haptics, HistoryText, Palette, PlayHistory, ShareText, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapPage, SocialRecapReveal, SocialRecapTracks, StartPlayback, SwipePager, TileGrid, TileLabel, TrailingSwipeMarker.View, WeeklyRecapCard, WeeklyRecapData, WeeklyRecapData.Sign

- `let artists: [(name: String, plays: Int)]` (Views/Social/SocialRecapReveal.swift:162)
- `let sign: WeeklyRecapData.Sign?` (Views/Social/SocialRecapReveal.swift:163)
- `init(artists: [(name: String, plays: Int)], sign: WeeklyRecapData.Sign?)` (Views/Social/SocialRecapReveal.swift:165)
- `init(recap: SocialRecap)` (Views/Social/SocialRecapReveal.swift:170)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:175)

### SocialRecapReveal (struct)

Declared: `Views/Social/SocialRecapReveal.swift:20`

Used by 1 files: `Views/Social/SocialInbox.swift` 2

Uses: AlbumBackdrop, ArtistPhotoView, ArtworkView, Design, Design.Social, Design.Space, Haptics, HistoryText, Palette, PlayHistory, ShareText, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapPage, SocialRecapPodium, SocialRecapTracks, StartPlayback, SwipePager, TileGrid, TileLabel, TrailingSwipeMarker.View, WeeklyRecapCard, WeeklyRecapData, WeeklyRecapData.Sign

- `let recap: SocialRecap` (Views/Social/SocialRecapReveal.swift:21)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:27)

### SocialRecapTrack (struct)

Declared: `Views/Social/SocialSample.swift:76`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let song: SocialSong` (Views/Social/SocialSample.swift:77)
- `let plays: Int` (Views/Social/SocialSample.swift:78)

### SocialRecapTracks (struct)

Declared: `Views/Social/SocialRecapReveal.swift:135`

Used by: no other file.

Uses: AlbumBackdrop, ArtistPhotoView, ArtworkView, Design, Design.Social, Design.Space, Haptics, HistoryText, Palette, PlayHistory, ShareText, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapPage, SocialRecapPodium, SocialRecapReveal, StartPlayback, SwipePager, TileGrid, TileLabel, TrailingSwipeMarker.View, WeeklyRecapCard, WeeklyRecapData, WeeklyRecapData.Sign

- `let tracks: [WeeklyRecapData.Track]` (Views/Social/SocialRecapReveal.swift:136)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:138)

### SocialReference (enum)

Declared: `Views/Social/SocialSample.swift:4`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `static let stills` (Views/Social/SocialSample.swift:5)
- `static let decisions` (Views/Social/SocialSample.swift:6)

### SocialRepliedCard (struct)

Declared: `Views/Social/SocialChatPage.swift:209`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ChatGap, ChatSend, CreateService, Design, Design.Social, Design.Space, MediaItem, MessageBar, ModSettings, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialChats, SocialCover, SocialMessage, SocialMessageRow, SocialPerson, SocialPersonTitle, SocialPlay, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let song: SocialSong` (Views/Social/SocialChatPage.swift:210)
- `let person: SocialPerson` (Views/Social/SocialChatPage.swift:211)
- `var caption: String?` (Views/Social/SocialChatPage.swift:212)
- `var body: some View` (Views/Social/SocialChatPage.swift:214)

### SocialReply (enum)

Declared: `Views/Social/SocialInbox.swift:114`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: AppRouter, ArtworkView, ChatSend, ChatSong, CommentNoticeRows, Design, Design.Social, Design.Space, Haptics, HistoryText, InboxEvent, InboxGroups, InboxNoticeRows, MessageBar, Palette, PastRecap, PictureCard, PictureCardLook, PlayHistory, SheetBottomStack, SocialAvatar, SocialChats, SocialCover, SocialInbox, SocialInboxState, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialReaction, SocialReactionRow, SocialRecap, SocialRecapCard, SocialRecapReveal, SocialSample, SocialSong, SocialStamp, SocialStampView, TileGrid, TrailingSwipeMarker.View, WeeklyRecapNotice, WeeklyRecapNotifier

Cases: note, reaction

- `var id: String` (Views/Social/SocialInbox.swift:118)

### SocialReportMenu (struct)

Declared: `Views/Social/SocialReportStore.swift:54`

Used by 2 files: `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialView.swift` 1

Uses: CreateService, Haptics, SavedFile, SocialPerson, SocialReport, SocialReport.Reason, SocialReportStore, SocialReports, Toast, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialReportStore.swift:55)
- `let subject: String` (Views/Social/SocialReportStore.swift:56)
- `var title: String?` (Views/Social/SocialReportStore.swift:57)
- `var artist: String?` (Views/Social/SocialReportStore.swift:58)
- `var body: some View` (Views/Social/SocialReportStore.swift:60)

### SocialReportStore (class)

Declared: `Views/Social/SocialReportStore.swift:5`

Used by 1 files: `Views/Social/SocialView.swift` 2

Uses: CreateService, Haptics, SavedFile, SocialPerson, SocialReport, SocialReport.Reason, SocialReportMenu, SocialReports, Toast, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SocialReportStore.swift:6)
- `private(set) var reports: [SocialReport]` (Views/Social/SocialReportStore.swift:8)
- `func hides(_ person: SocialPerson) -> Bool` (Views/Social/SocialReportStore.swift:15)
- `func report(_ person: SocialPerson, subject: String, reason: SocialReport.Reason, title: String? = nil, artist: String? = nil)` (Views/Social/SocialReportStore.swift:19)
- `func send() async` (Views/Social/SocialReportStore.swift:32)

### SocialRoute (class)

Declared: `Views/Social/SocialView.swift:133`

Used by 1 files: `Views/Social/SocialProfileCode.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SocialView.swift:134)
- `var page: SocialPage?` (Views/Social/SocialView.swift:135)
- `func open(_ page: SocialPage)` (Views/Social/SocialView.swift:137)

### SocialRouteDestination (struct)

Declared: `Views/Social/SocialView.swift:142`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Social/SocialView.swift:145)

### SocialSample (enum)

Declared: `Views/Social/SocialSample.swift:186`; extended: `Views/Social/SocialChatPage.swift:15`

Used by 7 files: `Debug/CornersView.swift` 15, `Views/Social/InboxNoticeRows.swift` 1, `Views/Social/SocialInbox.swift` 8, `Views/Social/SocialProfile.swift` 12, `Views/Social/SocialSettings.swift` 3, `Views/Social/SocialView.swift` 6, `Views/Social/SongShareSheet.swift` 1

Uses: AvatarImage, ChatGap, ChatSend, CreateService, Design, Design.Social, Design.Space, ImportedSong, InitialPicture, MediaItem, MessageBar, ModSettings, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatPage, SocialChatSummary, SocialChats, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialMessage, SocialMessageRow, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialRepliedCard, SocialSchoolArtist, SocialSentSongCard, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, SongOutbox, StartPlayback, TileGrid, TopBarSize, TrailingSwipeMarker.View, WeeklyRecapCard

- `static func messages(with person: SocialPerson) -> [SocialMessage]` (Views/Social/SocialChatPage.swift:16)
- `static let me` (Views/Social/SocialSample.swift:187)
- `static let myFriends` (Views/Social/SocialSample.swift:188)
- `static let nora` (Views/Social/SocialSample.swift:189)
- `static let eli` (Views/Social/SocialSample.swift:190)
- `static let friends: Set<SocialPerson>` (Views/Social/SocialSample.swift:191)
- `static let school` (Views/Social/SocialSample.swift:192)
- `static let schools` (Views/Social/SocialSample.swift:193)
- `static let defaultFavorites` (Views/Social/SocialSample.swift:194)
- `static var pickable: [SocialSong]` (Views/Social/SocialSample.swift:195)
- `static let schoolSize` (Views/Social/SocialSample.swift:196)
- `static let week` (Views/Social/SocialSample.swift:197)
- `static let hotToGo` (Views/Social/SocialSample.swift:198)
- `static let pinkPony` (Views/Social/SocialSample.swift:199)
- `static let femininomenon` (Views/Social/SocialSample.swift:200)
- `static func profile(_ person: SocialPerson) -> SocialProfile` (Views/Social/SocialSample.swift:202)
- `static let top50` (Views/Social/SocialSample.swift:211)
- `static let artists` (Views/Social/SocialSample.swift:221)
- `static let maya` (Views/Social/SocialSample.swift:239)
- `static let jordan` (Views/Social/SocialSample.swift:240)
- `static let priya` (Views/Social/SocialSample.swift:241)
- `static let sam` (Views/Social/SocialSample.swift:242)
- `static let leo` (Views/Social/SocialSample.swift:243)
- `static let ava` (Views/Social/SocialSample.swift:244)
- `static let birds` (Views/Social/SocialSample.swift:246)
- `static let notLikeUs` (Views/Social/SocialSample.swift:247)
- `static let saturn` (Views/Social/SocialSample.swift:248)
- `static let tooSweet` (Views/Social/SocialSample.swift:249)
- `static let goodLuck` (Views/Social/SocialSample.swift:250)
- `static let espresso` (Views/Social/SocialSample.swift:251)
- `static let sos` (Views/Social/SocialSample.swift:252)
- `static let notes` (Views/Social/SocialSample.swift:254)
- `static let chats` (Views/Social/SocialSample.swift:263)
- `static var unread: Int` (Views/Social/SocialSample.swift:272)
- `static let recap` (Views/Social/SocialSample.swift:274)
- `static let reactionDays` (Views/Social/SocialSample.swift:281)

### SocialSchoolArtist (struct)

Declared: `Views/Social/SocialSample.swift:180`

Used by 1 files: `Views/Social/SocialProfile.swift` 2

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let name: String` (Views/Social/SocialSample.swift:181)
- `let listeners: [SocialListener]` (Views/Social/SocialSample.swift:182)
- `var id: String` (Views/Social/SocialSample.swift:183)

### SocialSchoolArtistRow (struct)

Declared: `Views/Social/SocialProfile.swift:784`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `let rank: Int` (Views/Social/SocialProfile.swift:785)
- `let artist: SocialSchoolArtist` (Views/Social/SocialProfile.swift:786)
- `var body: some View` (Views/Social/SocialProfile.swift:790)

### SocialSchoolList (enum)

Declared: `Views/Social/SocialProfile.swift:718`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `static let shown` (Views/Social/SocialProfile.swift:719)

### SocialSchoolName (enum)

Declared: `Views/Social/SocialProfile.swift:711`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `static var shown: String` (Views/Social/SocialProfile.swift:712)

### SocialSchoolPage (struct)

Declared: `Views/Social/SocialProfile.swift:670`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:671)

### SocialSchoolSearchPage (struct)

Declared: `Views/Social/SocialSchoolSearch.swift:49`

Used by 1 files: `Views/Social/SocialSettings.swift` 1

Uses: Design, Design.List, Design.Space, Palette, SchoolFinder, SchoolPlace, SchoolSearch, SearchService.Section, TileLabel, TrailingSwipeMarker.View

- `var school: String` (Views/Social/SocialSchoolSearch.swift:50)
- `var body: some View` (Views/Social/SocialSchoolSearch.swift:55)

### SocialSentSongCard (struct)

Declared: `Views/Social/SongShareSheet.swift:262`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/Social/SocialChatPage.swift` 1

Uses: ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, ChatSend, Covers, CreateService, Design, Design.Social, Design.Space, Haptics, MediaItem, MessageBar, ModSettings, Palette, PictureCard, PictureCardLook, ProfileColor, SentKeys, ShareKit, SocialAvatar, SocialChats, SocialFriends, SocialMessage, SocialPerson, SocialSample, SongCodeCard, SongOutbox, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `let item: MediaItem` (Views/Social/SongShareSheet.swift:263)
- `var body: some View` (Views/Social/SongShareSheet.swift:265)

### SocialSettingsSections (struct)

Declared: `Views/Social/SocialSettings.swift:63`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, ListeningShare, Palette, SafeLog, SearchService.Section, SocialCover, SocialFavoriteFourPage, SocialFriendRequests, SocialFriends, SocialListening, SocialMessagesFrom, SocialSample, SocialSchoolSearchPage, SocialSettingsSync, SocialSong, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialSettings.swift:76)

### SocialSettingsSync (enum)

Declared: `Views/Social/SocialSettings.swift:17`

Used by 1 files: `Views/Social/SocialProfile.swift` 1

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, ListeningShare, Palette, SafeLog, SearchService.Section, SocialCover, SocialFavoriteFourPage, SocialFriendRequests, SocialFriends, SocialListening, SocialMessagesFrom, SocialSample, SocialSchoolSearchPage, SocialSettingsSections, SocialSong, TrailingSwipeMarker.View

- `static let rankingsKey` (Views/Social/SocialSettings.swift:18)
- `static let requestsKey` (Views/Social/SocialSettings.swift:19)
- `static let messagesKey` (Views/Social/SocialSettings.swift:20)
- `static let sentForKey` (Views/Social/SocialSettings.swift:21)
- `static func settings(requests: String, messages: String, rankings: String) -> SocialFriends.Settings` (Views/Social/SocialSettings.swift:23)
- `static var local: SocialFriends.Settings` (Views/Social/SocialSettings.swift:29)
- `static func needsSending(for me: String) -> Bool` (Views/Social/SocialSettings.swift:36)
- `static func accountChanged(to me: String?)` (Views/Social/SocialSettings.swift:40)
- `static func send(_ wanted: SocialFriends.Settings, for me: String) async -> Bool` (Views/Social/SocialSettings.swift:50)

### SocialShareProfileButton (struct)

Declared: `Views/Social/SocialProfileCode.swift:19`

Used by 1 files: `Views/Social/SocialProfile.swift` 2

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, PresentedSheets, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, Toast, TopBarButton, TrailingSwipeMarker.View

- `let id: String` (Views/Social/SocialProfileCode.swift:20)
- `let person: SocialPerson` (Views/Social/SocialProfileCode.swift:21)
- `var body: some View` (Views/Social/SocialProfileCode.swift:24)

### SocialSheetPush (struct)

Declared: `Views/Social/SocialView.swift:161`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Social/SocialView.swift:165)

### SocialSign (struct)

Declared: `Views/Social/SocialSample.swift:86`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let emoji: String` (Views/Social/SocialSample.swift:87)
- `let title: String` (Views/Social/SocialSample.swift:88)
- `let detail: String` (Views/Social/SocialSample.swift:89)

### SocialSong (struct)

Declared: `Views/Social/SocialSample.swift:37`; extended: `Views/Social/SocialSample.swift:129`, `Views/Social/SocialSample.swift:144`

Used by 7 files: `Views/Social/InboxNoticeRows.swift` 1, `Views/Social/SocialChatPage.swift` 3, `Views/Social/SocialChats.swift` 1, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialSettings.swift` 1, `Views/Social/SocialView.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let title: String` (Views/Social/SocialSample.swift:38)
- `let artist: String` (Views/Social/SocialSample.swift:39)
- `let colors: [Color]` (Views/Social/SocialSample.swift:40)
- `var id: String` (Views/Social/SocialSample.swift:41)
- `var asked: ImportedSong` (Views/Social/SocialSample.swift:130)
- `init(_ song: SocialFriends.Song)` (Views/Social/SocialSample.swift:145)
- `var backend: SocialFriends.Song` (Views/Social/SocialSample.swift:151)

### SocialStamp (enum)

Declared: `Views/Social/SocialSample.swift:58`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `static let picks: [String]` (Views/Social/SocialSample.swift:59)

### SocialStampView (struct)

Declared: `Views/Social/SocialSample.swift:319`

Used by 1 files: `Views/Social/SocialInbox.swift` 3

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, ProfileColor, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

- `let stamp: String` (Views/Social/SocialSample.swift:320)
- `let font: Font` (Views/Social/SocialSample.swift:321)
- `var body: some View` (Views/Social/SocialSample.swift:323)

### SocialTop50Page (struct)

Declared: `Views/Social/SocialProfile.swift:827`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:828)

### SocialTopArtistsPage (struct)

Declared: `Views/Social/SocialProfile.swift:843`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, ListeningShare, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PlayHistoryEntry, PlayHistoryStore, PlayShare, ProfileColor, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReportMenu, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolName, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, TileGrid, TileLabel, TopBarButton, TopBarMenu, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:844)

### SocialView (struct)

Declared: `Views/Social/SocialView.swift:29`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, FrameHitchMeter, GridTile, HomePage, HomeScrollFade, LibraryChromeState, LibraryState, ListeningRow, PageSwipeLanding, PageTitleSwipe, PagerArrow, Palette, ProfileColor, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialChats, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialInbox, SocialInboxArrow, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialReportMenu, SocialReportStore, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SongMenu, SwipeMeasure, SwipePager, TileGrid, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialView.swift:32)

### SocialZoom (enum)

Declared: `Views/Social/SocialZoom.swift:8`

Used by: no other file.

Uses: AlbumZoomGrid, SocialPage, SocialPageHost, SocialPerson, TrailingSwipeMarker.View

- `static func anchor(_ person: SocialPerson) -> String` (Views/Social/SocialZoom.swift:9)

### SongCodeCard (struct)

Declared: `Views/Social/SongShareSheet.swift:216`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, ChatSend, Covers, CreateService, Design, Design.Social, Design.Space, Haptics, MediaItem, MessageBar, ModSettings, Palette, PictureCard, PictureCardLook, ProfileColor, SentKeys, ShareKit, SocialAvatar, SocialChats, SocialFriends, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongOutbox, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SongShareSheet.swift:217)
- `let item: MediaItem` (Views/Social/SongShareSheet.swift:218)
- `let cover: UIImage?` (Views/Social/SongShareSheet.swift:219)
- `static let coverSide: CGFloat` (Views/Social/SongShareSheet.swift:220)
- `var body: some View` (Views/Social/SongShareSheet.swift:222)

### SongOutbox (class)

Declared: `Views/Social/SongShareSheet.swift:242`

Used by 1 files: `Views/Social/SocialChatPage.swift` 1

Uses: ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, ChatSend, Covers, CreateService, Design, Design.Social, Design.Space, Haptics, MediaItem, MessageBar, ModSettings, Palette, PictureCard, PictureCardLook, ProfileColor, SentKeys, ShareKit, SocialAvatar, SocialChats, SocialFriends, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SongShareSheet.swift:243)
- `private(set) var sent: [String: [SocialMessage]]` (Views/Social/SongShareSheet.swift:244)
- `func send(_ item: MediaItem, to people: [SocialPerson], text: String, key: String)` (Views/Social/SongShareSheet.swift:247)
- `func messages(for person: SocialPerson) -> [SocialMessage]` (Views/Social/SongShareSheet.swift:257)

### SongSendFace (struct)

Declared: `Views/Social/SongShareSheet.swift:163`

Used by: no other file.

Uses: ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, ChatSend, Covers, CreateService, Design, Design.Social, Design.Space, Haptics, MediaItem, MessageBar, ModSettings, Palette, PictureCard, PictureCardLook, ProfileColor, SentKeys, ShareKit, SocialAvatar, SocialChats, SocialFriends, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongOutbox, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SongShareSheet.swift:164)
- `let picked: Bool` (Views/Social/SongShareSheet.swift:165)
- `static let side: CGFloat` (Views/Social/SongShareSheet.swift:166)
- `var body: some View` (Views/Social/SongShareSheet.swift:168)

### SongShareSheet (struct)

Declared: `Views/Social/SongShareSheet.swift:5`

Used by 1 files: `Views/Shared/ShareKit.swift` 1

Uses: ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, ChatSend, Covers, CreateService, Design, Design.Social, Design.Space, Haptics, MediaItem, MessageBar, ModSettings, Palette, PictureCard, PictureCardLook, ProfileColor, SentKeys, ShareKit, SocialAvatar, SocialChats, SocialFriends, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongOutbox, SongSendFace, TileLabel, TrailingSwipeMarker.View

- `let item: MediaItem` (Views/Social/SongShareSheet.swift:6)
- `let close: () -> Void` (Views/Social/SongShareSheet.swift:7)
- `var body: some View` (Views/Social/SongShareSheet.swift:21)

## Extensions here of types from elsewhere

### EnvironmentValues (a system type)

Extended in: `Views/Social/SocialPictureOpen.swift:4`, `Views/Social/SocialView.swift:128`, `Views/Social/SocialZoom.swift:4`

- `var socialPictureOpen: ((SocialPerson, CGRect) -> Void)?` (Views/Social/SocialPictureOpen.swift:5)
- `var socialPush: SocialPush` (Views/Social/SocialView.swift:129)
- `var socialZoom: AlbumZoomGrid?` (Views/Social/SocialZoom.swift:5)

### ProfileColor (from Core-Models)

Extended in: `Views/Social/SocialSample.swift:9`

- `var color: Color` (Views/Social/SocialSample.swift:10)

### View (a system type)

Extended in: `Views/Social/SocialInbox.swift:126`, `Views/Social/SocialPictureOpen.swift:8`, `Views/Social/SocialProfile.swift:701`, `Views/Social/SocialView.swift:203`, `Views/Social/SocialZoom.swift:14`

- `func socialReply(_ reply: Binding<SocialReply?>) -> some View` (Views/Social/SocialInbox.swift:127)
- `func picturesOpen() -> some View` (Views/Social/SocialPictureOpen.swift:9)
- `func opensPicture(_ person: SocialPerson) -> some View` (Views/Social/SocialPictureOpen.swift:13)
- `func socialPageTitle(_ title: String, subtitle: String) -> some View` (Views/Social/SocialProfile.swift:702)
- `func opensProfile(_ person: SocialPerson, fromChat: Bool = false, zoomsFromHere: Bool = true) -> some View` (Views/Social/SocialView.swift:204)
- `func pushesSocialPagesFromSheet() -> some View` (Views/Social/SocialView.swift:208)
- `func socialZoomAnchor(_ person: SocialPerson, side: CGFloat) -> some View` (Views/Social/SocialZoom.swift:15)
- `func opensProfileWithZoom(_ person: SocialPerson, page: SocialPage) -> some View` (Views/Social/SocialZoom.swift:19)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### action (22 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:158`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:25`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:295`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:137`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:48`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SettingsTopBarButton: `Views/Shared/ToolbarChrome.swift:100`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:90`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:112`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:151`
- TourStep: `Views/Onboarding/Tour.swift:52`

### anchor (3 types)

- BackroomAnchorView: `Views/MCUIHost/BackroomAccessories.swift:160`
- MapBubblePlace: `Core/History/MapBubble.swift:13`
- SocialZoom: `Views/Social/SocialZoom.swift:9`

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

### asked (2 types)

- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:9`
- SocialSong: `Views/Social/SocialSample.swift:130`

### avatarPath (2 types)

- SocialFriends.Person: `Backend/Create/SocialFriends.swift:14`
- SocialPerson: `Views/Social/SocialSample.swift:32`

### callAsFunction (2 types)

- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:29`
- SocialPush: `Views/Social/SocialView.swift:119`

### caption (6 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:33`
- Design.TextSize: `Core/Shared/Design.swift:54`
- PickListPopover: `Views/Shared/ArrowPopover.swift:45`
- SocialMessage: `Views/Social/SocialChatPage.swift:12`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:74`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:212`

### card (5 types)

- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:100`
- Design.Corner: `Core/Shared/Design.swift:49`
- Picture: `Core/Shared/Picture.swift:49`
- ShareText: `Core/Shared/ShareText.swift:4`
- SocialRecap: `Views/Social/SocialSample.swift:103`

### close (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:25`
- PresentedSheets: `Views/Shared/PresentedSheets.swift:5`
- SearchView: `Views/Search/SearchView.swift:46`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

### color (10 types)

- AlbumRowRule: `Views/Album/AlbumLight.swift:90`
- FittedMarquee: `Views/Library/LibraryListsView.swift:299`
- HistoryMapView.Stroke: `Views/History/HistoryMapView.swift:37`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:16`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:30`
- ProfileColor: `Views/Social/SocialSample.swift:10`
- SocialPerson: `Views/Social/SocialSample.swift:30`
- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:142`
- TileLabel: `Views/Shared/StatsLook.swift:205`
- TrailPaint: `Views/History/HistoryMapView.swift:213`

### colors (3 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:292`, `Backend/Artwork/ImageStore.swift:296`
- SocialMedal: `Views/Social/SocialRecapReveal.swift:5`
- SocialSong: `Views/Social/SocialSample.swift:40`

### copy (3 types)

- FavoriteMove: `Core/Library/FavoriteMove.swift:29`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:184`
- SongShown: `Core/SongState/SongState.swift:46`

### cover (8 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:184`
- DiscCover.Track: `Core/Artwork/DiscCover.swift:6`
- PlaySessions: `Core/History/PlaySessions.swift:108`
- SocialReactionRow: `Views/Social/SocialInbox.swift:262`
- SongCodeCard: `Views/Social/SongShareSheet.swift:219`
- SongShown: `Core/SongState/SongState.swift:39`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### current (19 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:566`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:42`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:72`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### day (5 types)

- ChatLine: `Core/Models/ChatThreads.swift:32`
- HistoryText: `Core/History/HistoryText.swift:4`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:27`
- SessionCalendar: `Core/History/ListeningSession.swift:248`
- SocialMessage: `Views/Social/SocialChatPage.swift:9`

### days (7 types)

- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:5`
- InboxNotices: `Core/Models/InboxNotices.swift:84`
- MapDays: `Core/History/MapDays.swift:34`
- PlayStats: `Core/Stats/PlayStats.swift:115`
- SocialRecap: `Views/Social/SocialSample.swift:93`
- StatsDaily: `Backend/History/StatsDaily.swift:22`
- StatsGraphView: `Views/Stats/StatsGraph.swift:8`

### detail (14 types)

- ActivityItem: `Core/Support/ActivityItem.swift:34`
- ActivityRow: `Backend/Support/WorkActivity.swift:158`
- ActivityScan: `Backend/Support/WorkActivity.swift:13`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:9`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:89`
- SongCommentMatchPicker: `Views/NowPlaying/SongCommentsViews.swift:231`
- StatsRow: `Views/Shared/StatsLook.swift:66`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:26`

### emoji (2 types)

- SocialSign: `Views/Social/SocialSample.swift:87`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:24`

### face (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:267`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:73`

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

### fit (5 types)

- ArtworkView: `Views/Shared/ArtworkView.swift:182`
- AvatarImage: `Views/Shared/AvatarImage.swift:6`
- InitialPicture: `Views/Shared/AvatarImage.swift:33`
- SocialAvatar: `Views/Social/SocialSample.swift:297`
- SocialCover: `Views/Social/SocialSample.swift:309`

### font (3 types)

- IconBox: `Views/Shared/IconBox.swift:15`
- SocialStampView: `Views/Social/SocialSample.swift:321`
- TileLabel: `Views/Shared/StatsLook.swift:204`

### friends (2 types)

- InboxNoticeRows.LiveDay: `Views/Social/InboxNoticeRows.swift:12`
- SocialSample: `Views/Social/SocialSample.swift:191`

### fromChat (4 types)

- SocialLiveFriendButton: `Views/Social/SocialProfile.swift:598`
- SocialMessageButton: `Views/Social/SocialProfile.swift:584`
- SocialProfilePage: `Views/Social/SocialProfile.swift:471`
- SocialProfileTap: `Views/Social/SocialView.swift:175`

### fromMe (2 types)

- ChatLine: `Core/Models/ChatThreads.swift:27`
- SocialMessage: `Views/Social/SocialChatPage.swift:6`

### grouped (3 types)

- InboxGroups: `Core/Models/InboxGroups.swift:29`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:30`
- SocialInbox: `Views/Social/SocialInbox.swift:33`

### hides (2 types)

- SocialReportStore: `Views/Social/SocialReportStore.swift:15`
- SocialReports: `Core/Models/SocialReport.swift:54`

### icon (20 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:155`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:153`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:194`
- ChangeCover: `Views/History/LibraryChangesView.swift:401`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:136`
- FilterPill: `Views/History/SessionsHeader.swift:56`
- FriendSymbol: `Views/Social/SocialProfile.swift:6`
- HistorySongAction: `Views/History/HistorySongSection.swift:25`
- HistorySongMark: `Views/History/HistorySongSection.swift:9`
- LibraryChangesView: `Views/History/LibraryChangesView.swift:209`
- ModuleRole: `Backend/Modules/ModuleRoles.swift:7`
- PagerArrow: `Views/Shared/PagerArrow.swift:4`
- SocialIcon: `Views/Social/SocialProfile.swift:25`
- SocialIconButton: `Views/Social/SocialProfile.swift:38`
- SongSwipeAdd: `Views/Shared/ToolbarChrome.swift:56`
- StatsRow: `Views/Shared/StatsLook.swift:64`
- StorageCategory: `Backend/Support/StorageBreakdown.swift:12`
- Toast.Item: `Views/Shared/Toast.swift:20`
- UIImage: `Views/Shared/HandIcons.swift:93`, `Views/Shared/HandIcons.swift:98`
- VersionRow: `Views/History/PlaylistHistoryView.swift:138`

### image (20 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:22`
- Covers: `Backend/Artwork/Covers.swift:43`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Artwork/ImageStore.swift:60`
- ImageStore: `Backend/Artwork/ImageStore.swift:146`
- LongPressTip: `Views/Onboarding/Tips.swift:80`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:43`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:73`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:66`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:52`
- LyricsStarTip: `Views/Onboarding/Tips.swift:59`
- MiniBarTip: `Views/Onboarding/Tips.swift:15`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:22`
- ProfileQR: `Views/Social/SocialProfileCode.swift:7`
- QualityTip: `Views/Onboarding/Tips.swift:94`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:36`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:101`
- TipCard: `Views/Onboarding/Tips.swift:181`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:87`

### info (4 types)

- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:21`
- ModuleEngine.Prepared: `Backend/Modules/ModuleEngine.swift:339`
- ModuleRegistry.PendingModule: `Backend/Modules/ModuleRegistry.swift:60`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:60`

### isFriend (3 types)

- CommentRow: `Core/Comments/CommentWire.swift:88`
- SocialProfile: `Views/Social/SocialSample.swift:139`
- SongComment: `Views/NowPlaying/SongComments.swift:6`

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

### landed (4 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+LightPage.swift:9`
- ImportWindow: `Core/Import/ImportWindow.swift:10`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:164`
- SocialRecapAlbum: `Views/Social/SocialRecapReveal.swift:88`

### length (5 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:9`
- PageSwipeShift: `Views/Shared/SwipePager.swift:257`
- SocialGhost: `Views/Social/SocialProfile.swift:289`
- SongComments: `Views/NowPlaying/SongComments.swift:428`
- SongShown: `Core/SongState/SongState.swift:36`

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

### list (8 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:44`, `Views/Shared/ExplicitBadge.swift:48`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:101`
- ListPlayOrigin: `Core/Playback/ListBackdrop.swift:4`
- RecentSearches: `Backend/Search/RecentSearches.swift:9`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:74`
- SocialChats: `Views/Social/SocialChats.swift:15`
- SocialFriends.People: `Backend/Create/SocialFriends.swift:26`
- SongShown: `Core/SongState/SongState.swift:72`

### listeners (2 types)

- SocialChartSong: `Views/Social/SocialSample.swift:167`
- SocialSchoolArtist: `Views/Social/SocialSample.swift:182`

### live (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:18`
- LanternHolds: `Core/Support/LanternOffer.swift:23`
- SealedPlace: `Core/Store/SealedPlace.swift:6`
- SocialPerson: `Views/Social/SocialSample.swift:31`

### makeBody (7 types)

- CenteredIconTipStyle: `Views/Onboarding/Tips.swift:107`
- DimPressStyle: `Views/NowPlaying/PressStyles.swift:37`
- GlassPillButtonStyle: `Views/Shared/UniversalButton.swift:45`
- PlayCirclePressStyle: `Views/NowPlaying/PressStyles.swift:18`
- PopoverStepButtonStyle: `Views/Shared/ArrowPopover.swift:27`
- SocialMoveLabel: `Views/Social/SocialProfile.swift:776`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:16`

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

### messages (2 types)

- SocialSample: `Views/Social/SocialChatPage.swift:16`
- SongOutbox: `Views/Social/SongShareSheet.swift:257`

### move (7 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtToy: `Core/Album/ArtToy.swift:42`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:166`

### notes (4 types)

- AppleSearchSuggestions.AlbumFacts: `Backend/Search/AppleSearchSuggestions.swift:112`
- ListeningRow: `Core/Shared/ListeningRow.swift:4`
- SocialNotesRow: `Views/Social/SocialView.swift:290`
- SocialSample: `Views/Social/SocialSample.swift:254`

### notice (9 types)

- CommentNoticeRow: `Views/Social/CommentNoticeRows.swift:40`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:38`
- InboxFriendRow: `Views/Social/InboxNoticeRows.swift:76`
- LanternAsk: `Core/Support/LanternOffer.swift:63`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:7`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:29`
- WebSignIn: `Core/Import/WebSignIn.swift:45`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:7`

### onPlay (4 types)

- AlbumActionRow: `Views/Album/AlbumActionRow.swift:7`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:28`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:9`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:155`

### onTap (3 types)

- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:362`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:154`
- SocialNotesRow: `Views/Social/SocialView.swift:291`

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

### others (4 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:19`
- InboxGroup: `Core/Models/InboxGroups.swift:23`
- SocialFriends: `Backend/Create/SocialFriends.swift:219`
- SocialReactionRow: `Views/Social/SocialInbox.swift:261`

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

### people (5 types)

- ChatThreads: `Core/Models/ChatThreads.swift:102`
- CreateService: `Backend/Create/CreateService.swift:765`
- InboxGroup: `Core/Models/InboxGroups.swift:18`
- InboxNotices: `Core/Models/InboxNotices.swift:79`
- SocialFaces: `Views/Social/SocialProfile.swift:646`

### picked (2 types)

- SongSendFace: `Views/Social/SongShareSheet.swift:165`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:7`

### picks (2 types)

- ProfileColor: `Core/Models/ProfileColor.swift:6`
- SocialStamp: `Views/Social/SocialSample.swift:59`

### placeSubviews (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:106`
- SocialFlow: `Views/Social/SocialProfile.swift:935`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:52`

### play (6 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:77`
- MusicVideoPlayer: `Backend/Search/CatalogProviders.swift:181`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:288`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:226`
- SavedMatches: `Backend/Search/SavedMatches.swift:18`
- SocialPlay: `Views/Social/SocialSample.swift:108`, `Views/Social/SocialSample.swift:124`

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

### preview (3 types)

- ChatSummary: `Core/Models/ChatThreads.swift:40`
- HistorySongSection: `Views/History/HistorySongSection.swift:33`
- SocialChatSummary: `Views/Social/SocialSample.swift:53`

### profile (4 types)

- BackroomLink: `Core/Create/BackroomLink.swift:11`
- DeezerClient: `Backend/Import/DeezerClient.swift:7`
- SocialProfilePage: `Views/Social/SocialProfile.swift:470`
- SocialSample: `Views/Social/SocialSample.swift:202`

### rank (6 types)

- CoverShade: `Core/Library/AlbumOrder.swift:71`
- DownloadJobRows: `Core/Downloads/DownloadJobSnapshot.swift:36`
- SearchService: `Backend/Search/SearchService.swift:775`
- SocialChartRow: `Views/Social/SocialProfile.swift:733`
- SocialRank: `Views/Social/SocialProfile.swift:723`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:785`

### reaction (4 types)

- ChatRow: `Core/Models/ChatThreads.swift:8`
- ChatSend: `Core/Models/ChatThreads.swift:171`
- InboxNoticeRow.Message: `Core/Models/InboxNotices.swift:6`
- SocialReactionRow: `Views/Social/SocialInbox.swift:260`

### reactions (3 types)

- InboxNoticeRows: `Views/Social/InboxNoticeRows.swift:5`
- InboxNoticeRows.LiveDay: `Views/Social/InboxNoticeRows.swift:11`
- SocialReactionDay: `Views/Social/SocialSample.swift:72`

### recap (5 types)

- PastRecapRow: `Backend/Create/CreateService.swift:1001`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:37`
- SocialRecapCard: `Views/Social/SocialInbox.swift:231`
- SocialRecapReveal: `Views/Social/SocialRecapReveal.swift:21`
- SocialSample: `Views/Social/SocialSample.swift:274`

### report (6 types)

- CommentsService: `Backend/Comments/CommentsService.swift:106`
- CreateService: `Backend/Create/CreateService.swift:527`, `Backend/Create/CreateService.swift:531`
- PlainReason: `Core/Playback/PlainReason.swift:12`
- SavedFiles: `Backend/SavedData/SavedFile.swift:45`
- SocialReportStore: `Views/Social/SocialReportStore.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:316`

### reports (2 types)

- FreezeLog.Saved: `Debug/FreezeLog.swift:20`
- SocialReportStore: `Views/Social/SocialReportStore.swift:8`

### row (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Row.swift:9`
- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- PlayShare: `Core/Models/PlayShare.swift:15`
- SocialChartRow: `Views/Social/SocialProfile.swift:734`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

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
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:50`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:67`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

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
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:116`

### saved (11 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:24`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:53`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:165`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:21`

### school (2 types)

- SocialSample: `Views/Social/SocialSample.swift:192`
- SocialSchoolSearchPage: `Views/Social/SocialSchoolSearch.swift:50`

### search (10 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LibraryFiles: `Backend/State/LibraryFiles.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:890`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:437`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:20`
- SearchProvider: `Backend/Search/SearchProvider.swift:156`
- SearchService: `Backend/Search/SearchService.swift:126`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:14`

### send (8 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:99`
- CreateService: `Backend/Create/CreateService.swift:816`
- DropUpload: `Core/Create/DropUpload.swift:5`
- MessageBar: `Views/Shared/MessageBar.swift:6`
- SocialChats: `Views/Social/SocialChats.swift:32`
- SocialReportStore: `Views/Social/SocialReportStore.swift:32`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:50`
- SongOutbox: `Views/Social/SongShareSheet.swift:247`

### sent (3 types)

- Lantern.Ask: `Backend/Support/Lantern+Device.swift:27`
- SocialReport: `Core/Models/SocialReport.swift:22`
- SongOutbox: `Views/Social/SongShareSheet.swift:244`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:102`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Core/Shared/LRUCache.swift:39`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Work/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:93`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### settings (4 types)

- ModuleEngine: `Backend/Modules/ModuleEngine.swift:781`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:42`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:88`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:23`

### share (6 types)

- BackroomCodeImage: `Views/Social/SocialProfileCode.swift:123`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:101`
- MapBubble: `Core/History/MapBubble.swift:29`
- NoteMorph: `Core/Shared/NoteMorph.swift:34`
- StatsShareBar: `Views/Shared/StatsLook.swift:107`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:30`

### sharePlay (2 types)

- CreateService: `Backend/Create/CreateService.swift:855`
- SocialListening: `Views/Social/SocialProfile.swift:355`

### sign (4 types)

- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:94`
- SocialRecap: `Views/Social/SocialSample.swift:99`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:163`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:32`

### sizeThatFits (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:98`
- SocialFlow: `Views/Social/SocialProfile.swift:927`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:48`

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

### spacing (4 types)

- PictureCardLook: `Views/Shared/PictureCardLooks.swift:6`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:81`
- SocialFlow: `Views/Social/SocialProfile.swift:925`
- TrailFilter: `Core/History/TrailFilter.swift:34`

### stamp (7 types)

- FreezeEntry: `Debug/FreezeEntry.swift:34`
- HistoryText: `Core/History/HistoryText.swift:20`
- InboxNotice: `Core/Models/InboxNotices.swift:44`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:45`
- SocialFriends: `Backend/Create/SocialFriends.swift:111`
- SocialReaction: `Views/Social/SocialSample.swift:65`
- SocialStampView: `Views/Social/SocialSample.swift:320`

### state (12 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:10`
- LockScreenSync: `Core/Playback/LockScreenSync.swift:16`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:291`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:65`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`
- SongCommentVersionSwipe: `Views/NowPlaying/SongCommentsViews.swift:151`

### subject (6 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:30`
- ImageSource: `Backend/Artwork/ImageStore.swift:22`
- InboxEvent: `Core/Models/InboxGroups.swift:10`
- InboxGroup: `Core/Models/InboxGroups.swift:17`
- SocialReport: `Core/Models/SocialReport.swift:19`
- SocialReportMenu: `Views/Social/SocialReportStore.swift:56`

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

### time (23 types)

- ActivityItem: `Core/Support/ActivityItem.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:160`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:14`
- ChatLine: `Core/Models/ChatThreads.swift:31`
- ChatSummary: `Core/Models/ChatThreads.swift:41`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:29`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:994`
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

### toggle (4 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:106`
- SessionFolds: `Core/History/PlaySessions.swift:172`
- SocialInboxState: `Views/Social/SocialView.swift:10`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:25`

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

### trailing (8 types)

- BottomStack.Insets: `Core/Shared/BottomStack.swift:12`
- MessageBar: `Views/Shared/MessageBar.swift:7`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:21`
- PictureCard: `Views/Shared/ArtworkView.swift:69`
- SettingsArtRow: `Views/Settings/SettingRow.swift:57`
- SettingsSongRow: `Views/Settings/SettingRow.swift:25`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:61`
- StatsRow: `Views/Shared/StatsLook.swift:67`

### unread (2 types)

- SocialInboxState: `Views/Social/SocialView.swift:8`
- SocialSample: `Views/Social/SocialSample.swift:272`

### warm (4 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:882`
- CoverColors: `Backend/Library/CoverColors.swift:34`
- SocialPlay: `Views/Social/SocialSample.swift:116`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:27`

### week (2 types)

- SocialRecap: `Views/Social/SocialRecapReveal.swift:10`
- SocialSample: `Views/Social/SocialSample.swift:197`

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
