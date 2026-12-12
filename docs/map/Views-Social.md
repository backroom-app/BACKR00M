# Views-Social

Folder `Backroom/Views/Social`: 9 files, 102 types, 345 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (60), Core-Shared (33), Backend-Create (25), Backend-Settings (5), Backend-Search (3), Core-Library (3), Core-Models (3), Views-Library (3), Backend-Playback (2), Core-Support (2), Views-Artist (2), Backend-Artwork (1), Backend-Duplicates (1), Core-Create (1), Core-Import (1), Views-Onboarding (1).

Its types are used from: Debug (16), Views-Library (5), App (3), Views-Settings (1), Views-Shared (1).

## Files

- `Views/Social/SocialChatPage.swift`: SocialChatPage, SocialComposer, SocialMessage, SocialMessageRow, SocialPersonTitle, SocialRepliedCard, SocialSample (extension)
- `Views/Social/SocialInbox.swift`: SocialInbox, SocialReactionRow, SocialRecapCard, SocialReply, View (extension)
- `Views/Social/SocialProfile.swift`: FriendSymbol, SocialChartRow, SocialChips, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialGhost, SocialIcon, SocialIconButton, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageTitle, SocialPerson (extension), SocialProfileHeader, SocialProfilePage, SocialRank, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialTop50Page, SocialTopArtistsPage, View (extension)
- `Views/Social/SocialProfileCode.swift`: BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, ProfileQR, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialShareProfileButton
- `Views/Social/SocialRecapReveal.swift`: SocialConfetti, SocialMedal, SocialRecapAlbum, SocialRecapPodium, SocialRecapReveal, SocialRecapStep, SocialRecapTracks
- `Views/Social/SocialSample.swift`: SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialProfile (extension), SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSong (extension), SocialStamp, SocialStampView
- `Views/Social/SocialSettings.swift`: SocialFavoriteFourPage, SocialFriendRequests, SocialMessagesFrom, SocialSettingsSections, SocialSettingsSync
- `Views/Social/SocialView.swift`: EnvironmentValues (extension), SocialChatRow, SocialFeed, SocialInboxState, SocialNotesRow, SocialPage, SocialPageHost, SocialProfileTap, SocialPush, SocialRoute, SocialRouteDestination, SocialSheetPush, SocialSoon, SocialView, View (extension)
- `Views/Social/SongShareSheet.swift`: BackroomShareTile, CoverPicture, SocialSentSongCard, SongCodeCard, SongOutbox, SongSendFace, SongShareSheet

## Types

### BackroomCodeCard (struct)

Declared: `Views/Social/SocialProfileCode.swift:30`

Used by 1 files: `Views/Social/SongShareSheet.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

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

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `static func share(_ card: some View, link: URL)` (Views/Social/SocialProfileCode.swift:123)

### BackroomCodeSheetBody (struct)

Declared: `Views/Social/SocialProfileCode.swift:97`

Used by 1 files: `Views/Social/SongShareSheet.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SocialProfileCode.swift:98)
- `let label: String` (Views/Social/SocialProfileCode.swift:99)
- `let card: Card` (Views/Social/SocialProfileCode.swift:100)
- `let share: () -> Void` (Views/Social/SocialProfileCode.swift:101)
- `var body: some View` (Views/Social/SocialProfileCode.swift:103)

### BackroomShareTile (struct)

Declared: `Views/Social/SongShareSheet.swift:191`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtworkCache, ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, CoverPicture, CreateService, Design, Design.Page, Design.Social, Design.Space, Haptics, MediaItem, ModSettings, Palette, PictureCard, PictureCardLook, ShareKit, SocialAvatar, SocialComposer, SocialFriends, SocialFriends.State, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongOutbox, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `let title: String` (Views/Social/SongShareSheet.swift:192)
- `let icon: String` (Views/Social/SongShareSheet.swift:193)
- `let run: () -> Void` (Views/Social/SongShareSheet.swift:194)
- `var body: some View` (Views/Social/SongShareSheet.swift:196)

### CoverPicture (enum)

Declared: `Views/Social/SongShareSheet.swift:240`

Used by: no other file.

Uses: ArtworkCache, ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, CreateService, Design, Design.Page, Design.Social, Design.Space, Haptics, MediaItem, ModSettings, Palette, PictureCard, PictureCardLook, ShareKit, SocialAvatar, SocialComposer, SocialFriends, SocialFriends.State, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongOutbox, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `static func load(_ url: URL?, side: CGFloat) async -> UIImage?` (Views/Social/SongShareSheet.swift:242)

### FriendSymbol (enum)

Declared: `Views/Social/SocialProfile.swift:5`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `static func icon(_ state: SocialFriends.State) -> String` (Views/Social/SocialProfile.swift:6)
- `static func label(_ state: SocialFriends.State) -> String` (Views/Social/SocialProfile.swift:14)

### ProfileQR (enum)

Declared: `Views/Social/SocialProfileCode.swift:6`

Used by: no other file.

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `static func image(_ text: String, pixels: CGFloat) -> UIImage?` (Views/Social/SocialProfileCode.swift:7)

### SocialAvatar (struct)

Declared: `Views/Social/SocialSample.swift:271`

Used by 6 files: `Debug/CornersView.swift` 2, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialProfile.swift` 7, `Views/Social/SocialView.swift` 2, `Views/Social/SongShareSheet.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialSample.swift:272)
- `let side: CGFloat` (Views/Social/SocialSample.swift:273)
- `var body: some View` (Views/Social/SocialSample.swift:275)

### SocialChartRow (struct)

Declared: `Views/Social/SocialProfile.swift:688`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let rank: Int` (Views/Social/SocialProfile.swift:689)
- `let row: SocialChartSong` (Views/Social/SocialProfile.swift:690)
- `let showsMove: Bool` (Views/Social/SocialProfile.swift:691)
- `var extraOnly` (Views/Social/SocialProfile.swift:692)
- `var body: some View` (Views/Social/SocialProfile.swift:694)

### SocialChartSong (struct)

Declared: `Views/Social/SocialSample.swift:141`

Used by 1 files: `Views/Social/SocialProfile.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let song: SocialSong` (Views/Social/SocialSample.swift:142)
- `let move: Int?` (Views/Social/SocialSample.swift:143)
- `let listeners: [SocialPerson]` (Views/Social/SocialSample.swift:144)
- `let plays: Int` (Views/Social/SocialSample.swift:145)
- `var id: String` (Views/Social/SocialSample.swift:146)

### SocialChatPage (struct)

Declared: `Views/Social/SocialChatPage.swift:37`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: Design, Design.Control, Design.Social, Design.Space, MediaItem, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialComposer, SocialCover, SocialFriends.State, SocialMessage, SocialMessageRow, SocialPerson, SocialPersonTitle, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialChatPage.swift:38)
- `var fromProfile` (Views/Social/SocialChatPage.swift:39)
- `static let timesWidth: CGFloat` (Views/Social/SocialChatPage.swift:45)
- `init(person: SocialPerson, fromProfile: Bool = false)` (Views/Social/SocialChatPage.swift:47)
- `var body: some View` (Views/Social/SocialChatPage.swift:53)

### SocialChatRow (struct)

Declared: `Views/Social/SocialView.swift:275`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let chat: SocialChatSummary` (Views/Social/SocialView.swift:276)
- `var body: some View` (Views/Social/SocialView.swift:278)

### SocialChatSummary (struct)

Declared: `Views/Social/SocialSample.swift:32`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialSample.swift:33)
- `let preview: String` (Views/Social/SocialSample.swift:34)
- `let time: String` (Views/Social/SocialSample.swift:35)
- `var id: String` (Views/Social/SocialSample.swift:36)

### SocialChips (struct)

Declared: `Views/Social/SocialProfile.swift:861`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let songs: [SocialSong]` (Views/Social/SocialProfile.swift:862)
- `var body: some View` (Views/Social/SocialProfile.swift:864)

### SocialComposer (struct)

Declared: `Views/Social/SocialChatPage.swift:119`

Used by 2 files: `Views/Social/SocialInbox.swift` 1, `Views/Social/SongShareSheet.swift` 1

Uses: Design, Design.Control, Design.Social, Design.Space, MediaItem, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialCover, SocialFriends.State, SocialMessage, SocialMessageRow, SocialPerson, SocialPersonTitle, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let placeholder: String` (Views/Social/SocialChatPage.swift:120)
- `var draft: String` (Views/Social/SocialChatPage.swift:121)
- `let send: () -> Void` (Views/Social/SocialChatPage.swift:122)
- `var body: some View` (Views/Social/SocialChatPage.swift:124)

### SocialConfetti (struct)

Declared: `Views/Social/SocialRecapReveal.swift:112`

Used by: no other file.

Uses: ArtistPhotoView, Design, Design.Social, Design.Space, Haptics, Palette, ShareText, SocialCover, SocialFriends.State, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapPodium, SocialRecapReveal, SocialRecapStep, SocialRecapTracks, TileGrid, TopBarButton, TrailingSwipeMarker.View

- `let colors: [Color]` (Views/Social/SocialRecapReveal.swift:113)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:116)

### SocialCover (struct)

Declared: `Views/Social/SocialSample.swift:282`

Used by 6 files: `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialInbox.swift` 3, `Views/Social/SocialProfile.swift` 3, `Views/Social/SocialRecapReveal.swift` 2, `Views/Social/SocialSettings.swift` 1, `Views/Social/SocialView.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let song: SocialSong` (Views/Social/SocialSample.swift:283)
- `let side: CGFloat` (Views/Social/SocialSample.swift:284)
- `var fit: PictureFit` (Views/Social/SocialSample.swift:285)
- `var body: some View` (Views/Social/SocialSample.swift:287)

### SocialFaces (struct)

Declared: `Views/Social/SocialProfile.swift:608`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let people: [SocialPerson]` (Views/Social/SocialProfile.swift:609)
- `let side: CGFloat` (Views/Social/SocialProfile.swift:610)
- `var body: some View` (Views/Social/SocialProfile.swift:612)

### SocialFavoriteFourPage (struct)

Declared: `Views/Social/SocialSettings.swift:154`

Used by: no other file.

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, Palette, SafeLog, SearchService.Section, SocialCover, SocialFriendRequests, SocialFriends, SocialMessagesFrom, SocialSample, SocialSettingsSections, SocialSettingsSync, SocialSong, TrailingSwipeMarker.View

- `var saved: String` (Views/Social/SocialSettings.swift:155)
- `var body: some View` (Views/Social/SocialSettings.swift:159)

### SocialFeed (struct)

Declared: `Views/Social/SocialView.swift:177`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialView.swift:190)

### SocialFindButton (struct)

Declared: `Views/Social/SocialProfile.swift:75`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:78)

### SocialFindFriends (struct)

Declared: `Views/Social/SocialProfile.swift:105`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:127)

### SocialFlow (struct)

Declared: `Views/Social/SocialProfile.swift:880`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let spacing: CGFloat` (Views/Social/SocialProfile.swift:881)
- `func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize` (Views/Social/SocialProfile.swift:883)
- `func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ())` (Views/Social/SocialProfile.swift:891)

### SocialFriendButton (struct)

Declared: `Views/Social/SocialProfile.swift:49`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let state: SocialFriends.State` (Views/Social/SocialProfile.swift:50)
- `let action: () -> Void` (Views/Social/SocialProfile.swift:51)
- `var body: some View` (Views/Social/SocialProfile.swift:53)

### SocialFriendRequests (enum)

Declared: `Views/Social/SocialSettings.swift:4`

Used by: no other file.

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, Palette, SafeLog, SearchService.Section, SocialCover, SocialFavoriteFourPage, SocialFriends, SocialMessagesFrom, SocialSample, SocialSettingsSections, SocialSettingsSync, SocialSong, TrailingSwipeMarker.View

Cases: needOK, off

- `var id: String` (Views/Social/SocialSettings.swift:6)
- `var title: String` (Views/Social/SocialSettings.swift:7)

### SocialGhost (enum)

Declared: `Views/Social/SocialProfile.swift:272`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

Cases: off, hour, day, twoDays, untilOff

- `var id: String` (Views/Social/SocialProfile.swift:274)
- `var title: String` (Views/Social/SocialProfile.swift:276)
- `var length: TimeInterval?` (Views/Social/SocialProfile.swift:286)
- `static func current(choice: String, until: String, now: Date = Date()) -> SocialGhost` (Views/Social/SocialProfile.swift:295)

### SocialIcon (struct)

Declared: `Views/Social/SocialProfile.swift:24`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let icon: String` (Views/Social/SocialProfile.swift:25)
- `var body: some View` (Views/Social/SocialProfile.swift:27)

### SocialIconButton (struct)

Declared: `Views/Social/SocialProfile.swift:37`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let icon: String` (Views/Social/SocialProfile.swift:38)
- `let label: String` (Views/Social/SocialProfile.swift:39)
- `let action: () -> Void` (Views/Social/SocialProfile.swift:40)
- `var body: some View` (Views/Social/SocialProfile.swift:42)

### SocialInbox (struct)

Declared: `Views/Social/SocialInbox.swift:4`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: Design, Design.Social, Design.Space, Haptics, Palette, PictureCard, PictureCardLook, SheetBottomStack, SocialAvatar, SocialComposer, SocialCover, SocialFriends.State, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialReaction, SocialReactionRow, SocialRecap, SocialRecapCard, SocialRecapReveal, SocialReply, SocialSample, SocialSong, SocialStamp, SocialStampView, TileGrid, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialInbox.swift:8)

### SocialInboxState (class)

Declared: `Views/Social/SocialView.swift:5`

Used by 2 files: `Debug/ScreenLaunch.swift` 1, `Views/Library/LibraryView.swift` 5

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SocialView.swift:6)
- `private(set) var open` (Views/Social/SocialView.swift:7)
- `private(set) var unread` (Views/Social/SocialView.swift:8)
- `func toggle()` (Views/Social/SocialView.swift:10)
- `func set(_ shown: Bool, animated: Bool = true)` (Views/Social/SocialView.swift:14)
- `func close()` (Views/Social/SocialView.swift:24)

### SocialLinkAlert (struct)

Declared: `Views/Social/SocialProfileCode.swift:240`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Social/SocialProfileCode.swift:243)

### SocialLinkBar (struct)

Declared: `Views/Social/SocialProfileCode.swift:181`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SocialProfileCode.swift:182)
- `let label: String` (Views/Social/SocialProfileCode.swift:183)
- `let copy: () -> Void` (Views/Social/SocialProfileCode.swift:184)
- `var body: some View` (Views/Social/SocialProfileCode.swift:187)

### SocialLinkOpener (class)

Declared: `Views/Social/SocialProfileCode.swift:215`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SocialProfileCode.swift:216)
- `var songMissing` (Views/Social/SocialProfileCode.swift:217)
- `func open(_ url: URL) -> Bool` (Views/Social/SocialProfileCode.swift:219)

### SocialLinkProfile (struct)

Declared: `Views/Social/SocialProfileCode.swift:253`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `let id: String` (Views/Social/SocialProfileCode.swift:254)
- `var body: some View` (Views/Social/SocialProfileCode.swift:260)

### SocialListener (struct)

Declared: `Views/Social/SocialSample.swift:149`

Used by 1 files: `Views/Social/SocialProfile.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialSample.swift:150)
- `let plays: Int` (Views/Social/SocialSample.swift:151)
- `let time: String` (Views/Social/SocialSample.swift:152)
- `let songs: [SocialSong]` (Views/Social/SocialSample.swift:153)
- `var id: String` (Views/Social/SocialSample.swift:154)

### SocialListenersPage (struct)

Declared: `Views/Social/SocialProfile.swift:814`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let artist: SocialSchoolArtist` (Views/Social/SocialProfile.swift:815)
- `var body: some View` (Views/Social/SocialProfile.swift:817)

### SocialListening (enum)

Declared: `Views/Social/SocialProfile.swift:304`

Used by 1 files: `App/BackroomApp.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `static func start()` (Views/Social/SocialProfile.swift:308)
- `static func signedIn(_ me: String)` (Views/Social/SocialProfile.swift:326)
- `static var ghostOn: Bool` (Views/Social/SocialProfile.swift:336)
- `static func ghostChanged(_ picked: SocialGhost)` (Views/Social/SocialProfile.swift:358)

### SocialLiveFriendButton (struct)

Declared: `Views/Social/SocialProfile.swift:558`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let id: String` (Views/Social/SocialProfile.swift:559)
- `let person: SocialPerson` (Views/Social/SocialProfile.swift:560)
- `var fromChat` (Views/Social/SocialProfile.swift:561)
- `var body: some View` (Views/Social/SocialProfile.swift:572)

### SocialLiveProfile (struct)

Declared: `Views/Social/SocialProfile.swift:535`

Used by 1 files: `Views/Social/SocialView.swift` 2

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialFriends.Person` (Views/Social/SocialProfile.swift:536)
- `var body: some View` (Views/Social/SocialProfile.swift:539)

### SocialMeButton (struct)

Declared: `Views/Social/SocialProfile.swift:92`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:97)

### SocialMedal (enum)

Declared: `Views/Social/SocialRecapReveal.swift:4`

Used by 1 files: `Views/Social/SocialProfile.swift` 1

Uses: ArtistPhotoView, Design, Design.Social, Design.Space, Haptics, Palette, ShareText, SocialConfetti, SocialCover, SocialFriends.State, SocialRecap, SocialRecapAlbum, SocialRecapPodium, SocialRecapReveal, SocialRecapStep, SocialRecapTracks, TileGrid, TopBarButton, TrailingSwipeMarker.View

- `static let colors: [Color]` (Views/Social/SocialRecapReveal.swift:5)
- `static let stage` (Views/Social/SocialRecapReveal.swift:6)

### SocialMessage (struct)

Declared: `Views/Social/SocialChatPage.swift:4`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/Social/SongShareSheet.swift` 3

Uses: Design, Design.Control, Design.Social, Design.Space, MediaItem, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialComposer, SocialCover, SocialFriends.State, SocialMessageRow, SocialPerson, SocialPersonTitle, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let id` (Views/Social/SocialChatPage.swift:5)
- `let fromMe: Bool` (Views/Social/SocialChatPage.swift:6)
- `let text: String` (Views/Social/SocialChatPage.swift:7)
- `let time: String` (Views/Social/SocialChatPage.swift:8)
- `var day: String?` (Views/Social/SocialChatPage.swift:9)
- `var repliedTo: SocialSong?` (Views/Social/SocialChatPage.swift:10)
- `var song: MediaItem?` (Views/Social/SocialChatPage.swift:11)

### SocialMessageButton (struct)

Declared: `Views/Social/SocialProfile.swift:545`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialProfile.swift:546)
- `let fromChat: Bool` (Views/Social/SocialProfile.swift:547)
- `var body: some View` (Views/Social/SocialProfile.swift:551)

### SocialMessageRow (struct)

Declared: `Views/Social/SocialChatPage.swift:134`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: Design, Design.Control, Design.Social, Design.Space, MediaItem, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialComposer, SocialCover, SocialFriends.State, SocialMessage, SocialPerson, SocialPersonTitle, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let message: SocialMessage` (Views/Social/SocialChatPage.swift:135)
- `let person: SocialPerson` (Views/Social/SocialChatPage.swift:136)
- `let reveal: CGFloat` (Views/Social/SocialChatPage.swift:137)
- `let onTap: () -> Void` (Views/Social/SocialChatPage.swift:138)
- `let onPlay: (SocialSong) -> Void` (Views/Social/SocialChatPage.swift:139)
- `static let bubble` (Views/Social/SocialChatPage.swift:140)
- `var body: some View` (Views/Social/SocialChatPage.swift:142)

### SocialMessagesFrom (enum)

Declared: `Views/Social/SocialSettings.swift:10`

Used by: no other file.

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, Palette, SafeLog, SearchService.Section, SocialCover, SocialFavoriteFourPage, SocialFriendRequests, SocialFriends, SocialSample, SocialSettingsSections, SocialSettingsSync, SocialSong, TrailingSwipeMarker.View

Cases: friends, nobody

- `var id: String` (Views/Social/SocialSettings.swift:12)
- `var title: String` (Views/Social/SocialSettings.swift:13)

### SocialMoveLabel (struct)

Declared: `Views/Social/SocialProfile.swift:731`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `func makeBody(configuration: Configuration) -> some View` (Views/Social/SocialProfile.swift:732)

### SocialMyProfile (struct)

Declared: `Views/Social/SocialProfile.swift:391`

Used by 2 files: `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialView.swift` 2

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:405)

### SocialNote (struct)

Declared: `Views/Social/SocialSample.swift:25`

Used by 2 files: `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialView.swift` 5

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialSample.swift:26)
- `let song: SocialSong` (Views/Social/SocialSample.swift:27)
- `let time: String` (Views/Social/SocialSample.swift:28)
- `var id: String` (Views/Social/SocialSample.swift:29)

### SocialNotesRow (struct)

Declared: `Views/Social/SocialView.swift:228`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let notes: [SocialNote]` (Views/Social/SocialView.swift:229)
- `let onTap: (SocialNote) -> Void` (Views/Social/SocialView.swift:230)
- `let onSoon: (SocialSoon) -> Void` (Views/Social/SocialView.swift:231)
- `static let side: CGFloat` (Views/Social/SocialView.swift:232)
- `static let avatar: CGFloat` (Views/Social/SocialView.swift:233)
- `static let hang: CGFloat` (Views/Social/SocialView.swift:234)
- `var body: some View` (Views/Social/SocialView.swift:236)

### SocialPage (enum)

Declared: `Views/Social/SocialView.swift:53`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

Cases: me, person, live, link, chat, school, top50, topArtists, listeners

- `var id: Self` (Views/Social/SocialView.swift:64)
- `var page: some View` (Views/Social/SocialView.swift:66)

### SocialPageHost (struct)

Declared: `Views/Social/SocialView.swift:132`

Used by 1 files: `Views/Social/SocialProfile.swift` 2

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let page: SocialPage` (Views/Social/SocialView.swift:133)
- `var body: some View` (Views/Social/SocialView.swift:136)

### SocialPageTitle (struct)

Declared: `Views/Social/SocialProfile.swift:652`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let title: String` (Views/Social/SocialProfile.swift:653)
- `let subtitle: String` (Views/Social/SocialProfile.swift:654)
- `var body: some View` (Views/Social/SocialProfile.swift:656)

### SocialPerson (struct)

Declared: `Views/Social/SocialSample.swift:9`; extended: `Views/Social/SocialProfile.swift:84`

Used by 5 files: `Views/Social/SocialChatPage.swift` 6, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialProfileCode.swift` 5, `Views/Social/SocialView.swift` 5, `Views/Social/SongShareSheet.swift` 6

Uses: ArtistPhotoView, AvatarImage, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, ImportedSong, InitialPicture, LibrarySectionHeader, MediaItem, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, PictureFit, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChatSummary, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialNote, SocialPageHost, SocialPageTitle, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, SocialTop50Page, SocialTopArtistsPage, StartPlayback, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `static func myself(photo: String?) -> SocialPerson` (Views/Social/SocialProfile.swift:85)
- `let name: String` (Views/Social/SocialSample.swift:10)
- `let color: Color` (Views/Social/SocialSample.swift:11)
- `var live: SocialFriends.Person?` (Views/Social/SocialSample.swift:12)
- `var avatarPath: String?` (Views/Social/SocialSample.swift:13)
- `var id: String` (Views/Social/SocialSample.swift:14)
- `var firstName: String` (Views/Social/SocialSample.swift:15)

### SocialPersonTitle (struct)

Declared: `Views/Social/SocialChatPage.swift:26`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: Design, Design.Control, Design.Social, Design.Space, MediaItem, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialComposer, SocialCover, SocialFriends.State, SocialMessage, SocialMessageRow, SocialPerson, SocialPlay, SocialRepliedCard, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialChatPage.swift:27)
- `var body: some View` (Views/Social/SocialChatPage.swift:29)

### SocialPlay (enum)

Declared: `Views/Social/SocialSample.swift:84`

Used by 5 files: `Views/Social/SocialChatPage.swift` 2, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialProfile.swift` 5, `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialView.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `static func play(_ song: SocialSong)` (Views/Social/SocialSample.swift:85)
- `static func warm(_ songs: [SocialSong]) async` (Views/Social/SocialSample.swift:93)
- `static func item(for song: SocialSong) async -> MediaItem?` (Views/Social/SocialSample.swift:97)
- `static func play(_ item: MediaItem)` (Views/Social/SocialSample.swift:101)

### SocialProfile (struct)

Declared: `Views/Social/SocialSample.swift:110`; extended: `Views/Social/SocialSample.swift:131`

Used by 2 files: `Views/Social/SocialProfile.swift` 2, `Views/Social/SocialProfileCode.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialSample.swift:111)
- `let knownFor: String` (Views/Social/SocialSample.swift:112)
- `let shared: [SocialPerson]` (Views/Social/SocialSample.swift:113)
- `let sharedMore: Int` (Views/Social/SocialSample.swift:114)
- `let favorites: [SocialSong]` (Views/Social/SocialSample.swift:115)
- `let isFriend: Bool` (Views/Social/SocialSample.swift:116)
- `var liveID: String?` (Views/Social/SocialSample.swift:117)
- `var opensSchool` (Views/Social/SocialSample.swift:118)
- `init(live person: SocialFriends.Person)` (Views/Social/SocialSample.swift:132)

### SocialProfileCodeCard (struct)

Declared: `Views/Social/SocialProfileCode.swift:70`

Used by: no other file.

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SocialProfileCode.swift:71)
- `let person: SocialPerson` (Views/Social/SocialProfileCode.swift:72)
- `let face: UIImage?` (Views/Social/SocialProfileCode.swift:73)
- `let caption: String` (Views/Social/SocialProfileCode.swift:74)
- `static let faceSide: CGFloat` (Views/Social/SocialProfileCode.swift:75)
- `var body: some View` (Views/Social/SocialProfileCode.swift:77)

### SocialProfileCodeSheet (struct)

Declared: `Views/Social/SocialProfileCode.swift:134`

Used by: no other file.

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfilePage, SocialRoute, SocialShareProfileButton, TopBarButton, TrailingSwipeMarker.View

- `let id: String` (Views/Social/SocialProfileCode.swift:135)
- `init(id: String, person: SocialPerson)` (Views/Social/SocialProfileCode.swift:140)
- `var body: some View` (Views/Social/SocialProfileCode.swift:149)

### SocialProfileHeader (struct)

Declared: `Views/Social/SocialProfile.swift:58`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialProfile.swift:59)
- `let info: () -> Info` (Views/Social/SocialProfile.swift:60)
- `let trailing: () -> Trailing` (Views/Social/SocialProfile.swift:61)
- `var body: some View` (Views/Social/SocialProfile.swift:63)

### SocialProfilePage (struct)

Declared: `Views/Social/SocialProfile.swift:438`

Used by 2 files: `Views/Social/SocialProfileCode.swift` 1, `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let profile: SocialProfile` (Views/Social/SocialProfile.swift:439)
- `var fromChat` (Views/Social/SocialProfile.swift:440)
- `var body: some View` (Views/Social/SocialProfile.swift:446)

### SocialProfileTap (struct)

Declared: `Views/Social/SocialView.swift:155`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialView.swift:156)
- `var fromChat` (Views/Social/SocialView.swift:157)
- `func body(content: Content) -> some View` (Views/Social/SocialView.swift:160)

### SocialPush (struct)

Declared: `Views/Social/SocialView.swift:98`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let open: (SocialPage) -> Void` (Views/Social/SocialView.swift:99)
- `func callAsFunction(_ page: SocialPage)` (Views/Social/SocialView.swift:101)
- `static var root: SocialPush` (Views/Social/SocialView.swift:105)

### SocialRank (struct)

Declared: `Views/Social/SocialProfile.swift:678`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let rank: Int` (Views/Social/SocialProfile.swift:679)
- `var body: some View` (Views/Social/SocialProfile.swift:681)

### SocialReaction (struct)

Declared: `Views/Social/SocialSample.swift:43`

Used by 1 files: `Views/Social/SocialInbox.swift` 2

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SocialSample.swift:44)
- `let song: SocialSong` (Views/Social/SocialSample.swift:45)
- `let stamp: String` (Views/Social/SocialSample.swift:46)
- `let time: String` (Views/Social/SocialSample.swift:47)
- `var id: String` (Views/Social/SocialSample.swift:48)

### SocialReactionDay (struct)

Declared: `Views/Social/SocialSample.swift:51`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let title: String` (Views/Social/SocialSample.swift:52)
- `let reactions: [SocialReaction]` (Views/Social/SocialSample.swift:53)
- `var id: String` (Views/Social/SocialSample.swift:54)

### SocialReactionRow (struct)

Declared: `Views/Social/SocialInbox.swift:170`

Used by: no other file.

Uses: Design, Design.Social, Design.Space, Haptics, Palette, PictureCard, PictureCardLook, SheetBottomStack, SocialAvatar, SocialComposer, SocialCover, SocialFriends.State, SocialInbox, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialReaction, SocialRecap, SocialRecapCard, SocialRecapReveal, SocialReply, SocialSample, SocialSong, SocialStamp, SocialStampView, TileGrid, TrailingSwipeMarker.View

- `let reaction: SocialReaction` (Views/Social/SocialInbox.swift:171)
- `static let cover: CGFloat` (Views/Social/SocialInbox.swift:172)
- `var body: some View` (Views/Social/SocialInbox.swift:174)

### SocialRecap (struct)

Declared: `Views/Social/SocialSample.swift:73`

Used by 2 files: `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialRecapReveal.swift` 4

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let days: String` (Views/Social/SocialSample.swift:74)
- `let song: SocialSong` (Views/Social/SocialSample.swift:75)
- `var plays` (Views/Social/SocialSample.swift:76)
- `var time` (Views/Social/SocialSample.swift:77)
- `var tracks: [SocialRecapTrack]` (Views/Social/SocialSample.swift:78)
- `var artists: [SocialRecapArtist]` (Views/Social/SocialSample.swift:79)
- `var sign` (Views/Social/SocialSample.swift:80)

### SocialRecapAlbum (struct)

Declared: `Views/Social/SocialRecapReveal.swift:76`

Used by: no other file.

Uses: ArtistPhotoView, Design, Design.Social, Design.Space, Haptics, Palette, ShareText, SocialConfetti, SocialCover, SocialFriends.State, SocialMedal, SocialRecap, SocialRecapPodium, SocialRecapReveal, SocialRecapStep, SocialRecapTracks, TileGrid, TopBarButton, TrailingSwipeMarker.View

- `let recap: SocialRecap` (Views/Social/SocialRecapReveal.swift:77)
- `let landed: Bool` (Views/Social/SocialRecapReveal.swift:78)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:80)

### SocialRecapArtist (struct)

Declared: `Views/Social/SocialSample.swift:62`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let name: String` (Views/Social/SocialSample.swift:63)
- `let tracks: Int` (Views/Social/SocialSample.swift:64)

### SocialRecapCard (struct)

Declared: `Views/Social/SocialInbox.swift:139`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: Design, Design.Social, Design.Space, Haptics, Palette, PictureCard, PictureCardLook, SheetBottomStack, SocialAvatar, SocialComposer, SocialCover, SocialFriends.State, SocialInbox, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialReaction, SocialReactionRow, SocialRecap, SocialRecapReveal, SocialReply, SocialSample, SocialSong, SocialStamp, SocialStampView, TileGrid, TrailingSwipeMarker.View

- `let recap: SocialRecap` (Views/Social/SocialInbox.swift:140)
- `var body: some View` (Views/Social/SocialInbox.swift:142)

### SocialRecapPodium (struct)

Declared: `Views/Social/SocialRecapReveal.swift:165`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtistPhotoView, Design, Design.Social, Design.Space, Haptics, Palette, ShareText, SocialConfetti, SocialCover, SocialFriends.State, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapReveal, SocialRecapStep, SocialRecapTracks, TileGrid, TopBarButton, TrailingSwipeMarker.View

- `let recap: SocialRecap` (Views/Social/SocialRecapReveal.swift:166)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:168)

### SocialRecapReveal (struct)

Declared: `Views/Social/SocialRecapReveal.swift:15`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: ArtistPhotoView, Design, Design.Social, Design.Space, Haptics, Palette, ShareText, SocialConfetti, SocialCover, SocialFriends.State, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapPodium, SocialRecapStep, SocialRecapTracks, TileGrid, TopBarButton, TrailingSwipeMarker.View

- `let recap: SocialRecap` (Views/Social/SocialRecapReveal.swift:16)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:20)

### SocialRecapStep (enum)

Declared: `Views/Social/SocialRecapReveal.swift:9`

Used by: no other file.

Uses: ArtistPhotoView, Design, Design.Social, Design.Space, Haptics, Palette, ShareText, SocialConfetti, SocialCover, SocialFriends.State, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapPodium, SocialRecapReveal, SocialRecapTracks, TileGrid, TopBarButton, TrailingSwipeMarker.View

Cases: hidden, album, tracks, artists

- `var next: SocialRecapStep?` (Views/Social/SocialRecapReveal.swift:12)

### SocialRecapTrack (struct)

Declared: `Views/Social/SocialSample.swift:57`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let song: SocialSong` (Views/Social/SocialSample.swift:58)
- `let plays: Int` (Views/Social/SocialSample.swift:59)

### SocialRecapTracks (struct)

Declared: `Views/Social/SocialRecapReveal.swift:142`

Used by: no other file.

Uses: ArtistPhotoView, Design, Design.Social, Design.Space, Haptics, Palette, ShareText, SocialConfetti, SocialCover, SocialFriends.State, SocialMedal, SocialRecap, SocialRecapAlbum, SocialRecapPodium, SocialRecapReveal, SocialRecapStep, TileGrid, TopBarButton, TrailingSwipeMarker.View

- `let recap: SocialRecap` (Views/Social/SocialRecapReveal.swift:143)
- `var body: some View` (Views/Social/SocialRecapReveal.swift:145)

### SocialReference (enum)

Declared: `Views/Social/SocialSample.swift:4`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `static let stills` (Views/Social/SocialSample.swift:5)
- `static let decisions` (Views/Social/SocialSample.swift:6)

### SocialRepliedCard (struct)

Declared: `Views/Social/SocialChatPage.swift:185`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: Design, Design.Control, Design.Social, Design.Space, MediaItem, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, SocialAvatar, SocialChatPage, SocialComposer, SocialCover, SocialFriends.State, SocialMessage, SocialMessageRow, SocialPerson, SocialPersonTitle, SocialPlay, SocialSample, SocialSentSongCard, SocialSong, SongOutbox, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `let song: SocialSong` (Views/Social/SocialChatPage.swift:186)
- `let person: SocialPerson` (Views/Social/SocialChatPage.swift:187)
- `var body: some View` (Views/Social/SocialChatPage.swift:189)

### SocialReply (enum)

Declared: `Views/Social/SocialInbox.swift:33`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: Design, Design.Social, Design.Space, Haptics, Palette, PictureCard, PictureCardLook, SheetBottomStack, SocialAvatar, SocialComposer, SocialCover, SocialFriends.State, SocialInbox, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialReaction, SocialReactionRow, SocialRecap, SocialRecapCard, SocialRecapReveal, SocialSample, SocialSong, SocialStamp, SocialStampView, TileGrid, TrailingSwipeMarker.View

Cases: note, reaction

- `var id: String` (Views/Social/SocialInbox.swift:37)

### SocialRoute (class)

Declared: `Views/Social/SocialView.swift:115`

Used by 1 files: `Views/Social/SocialProfileCode.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SocialView.swift:116)
- `var page: SocialPage?` (Views/Social/SocialView.swift:117)
- `func open(_ page: SocialPage)` (Views/Social/SocialView.swift:119)

### SocialRouteDestination (struct)

Declared: `Views/Social/SocialView.swift:124`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Social/SocialView.swift:127)

### SocialSample (enum)

Declared: `Views/Social/SocialSample.swift:163`; extended: `Views/Social/SocialChatPage.swift:14`

Used by 6 files: `Debug/CornersView.swift` 15, `Views/Social/SocialInbox.swift` 3, `Views/Social/SocialProfile.swift` 16, `Views/Social/SocialSettings.swift` 5, `Views/Social/SocialView.swift` 7, `Views/Social/SongShareSheet.swift` 2

Uses: AvatarImage, Design, Design.Control, Design.Social, Design.Space, ImportedSong, InitialPicture, MediaItem, PageSwipeDrag, PageSwipeLanding, Palette, PictureCard, PictureCardLook, PictureFit, SocialAvatar, SocialChartSong, SocialChatPage, SocialChatSummary, SocialComposer, SocialCover, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialListener, SocialMessage, SocialMessageRow, SocialNote, SocialPerson, SocialPersonTitle, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialRepliedCard, SocialSchoolArtist, SocialSentSongCard, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, SongOutbox, StartPlayback, TileGrid, TopBarSize, TrailingSwipeMarker.View

- `static func messages(with person: SocialPerson) -> [SocialMessage]` (Views/Social/SocialChatPage.swift:15)
- `static let me` (Views/Social/SocialSample.swift:164)
- `static let myFriends` (Views/Social/SocialSample.swift:165)
- `static let nora` (Views/Social/SocialSample.swift:166)
- `static let eli` (Views/Social/SocialSample.swift:167)
- `static let friends: Set<SocialPerson>` (Views/Social/SocialSample.swift:168)
- `static let school` (Views/Social/SocialSample.swift:169)
- `static let schools` (Views/Social/SocialSample.swift:170)
- `static let defaultFavorites` (Views/Social/SocialSample.swift:171)
- `static var pickable: [SocialSong]` (Views/Social/SocialSample.swift:172)
- `static let schoolSize` (Views/Social/SocialSample.swift:173)
- `static let week` (Views/Social/SocialSample.swift:174)
- `static let hotToGo` (Views/Social/SocialSample.swift:175)
- `static let pinkPony` (Views/Social/SocialSample.swift:176)
- `static let femininomenon` (Views/Social/SocialSample.swift:177)
- `static func profile(_ person: SocialPerson) -> SocialProfile` (Views/Social/SocialSample.swift:179)
- `static let top50` (Views/Social/SocialSample.swift:188)
- `static let artists` (Views/Social/SocialSample.swift:198)
- `static let maya` (Views/Social/SocialSample.swift:216)
- `static let jordan` (Views/Social/SocialSample.swift:217)
- `static let priya` (Views/Social/SocialSample.swift:218)
- `static let sam` (Views/Social/SocialSample.swift:219)
- `static let leo` (Views/Social/SocialSample.swift:220)
- `static let ava` (Views/Social/SocialSample.swift:221)
- `static let birds` (Views/Social/SocialSample.swift:223)
- `static let notLikeUs` (Views/Social/SocialSample.swift:224)
- `static let saturn` (Views/Social/SocialSample.swift:225)
- `static let tooSweet` (Views/Social/SocialSample.swift:226)
- `static let goodLuck` (Views/Social/SocialSample.swift:227)
- `static let espresso` (Views/Social/SocialSample.swift:228)
- `static let sos` (Views/Social/SocialSample.swift:229)
- `static let notes` (Views/Social/SocialSample.swift:231)
- `static let chats` (Views/Social/SocialSample.swift:240)
- `static var unread: Int` (Views/Social/SocialSample.swift:249)
- `static let recap` (Views/Social/SocialSample.swift:251)
- `static let reactionDays` (Views/Social/SocialSample.swift:258)

### SocialSchoolArtist (struct)

Declared: `Views/Social/SocialSample.swift:157`

Used by 1 files: `Views/Social/SocialProfile.swift` 2

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let name: String` (Views/Social/SocialSample.swift:158)
- `let listeners: [SocialListener]` (Views/Social/SocialSample.swift:159)
- `var id: String` (Views/Social/SocialSample.swift:160)

### SocialSchoolArtistRow (struct)

Declared: `Views/Social/SocialProfile.swift:740`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `let rank: Int` (Views/Social/SocialProfile.swift:741)
- `let artist: SocialSchoolArtist` (Views/Social/SocialProfile.swift:742)
- `var body: some View` (Views/Social/SocialProfile.swift:746)

### SocialSchoolList (enum)

Declared: `Views/Social/SocialProfile.swift:674`

Used by: no other file.

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `static let shown` (Views/Social/SocialProfile.swift:675)

### SocialSchoolPage (struct)

Declared: `Views/Social/SocialProfile.swift:633`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:634)

### SocialSentSongCard (struct)

Declared: `Views/Social/SongShareSheet.swift:269`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/Social/SocialChatPage.swift` 1

Uses: ArtworkCache, ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, CoverPicture, CreateService, Design, Design.Page, Design.Social, Design.Space, Haptics, MediaItem, ModSettings, Palette, PictureCard, PictureCardLook, ShareKit, SocialAvatar, SocialComposer, SocialFriends, SocialFriends.State, SocialMessage, SocialPerson, SocialSample, SongCodeCard, SongOutbox, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `let item: MediaItem` (Views/Social/SongShareSheet.swift:270)
- `var body: some View` (Views/Social/SongShareSheet.swift:272)

### SocialSettingsSections (struct)

Declared: `Views/Social/SocialSettings.swift:63`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, Palette, SafeLog, SearchService.Section, SocialCover, SocialFavoriteFourPage, SocialFriendRequests, SocialFriends, SocialMessagesFrom, SocialSample, SocialSettingsSync, SocialSong, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialSettings.swift:75)

### SocialSettingsSync (enum)

Declared: `Views/Social/SocialSettings.swift:17`

Used by 1 files: `Views/Social/SocialProfile.swift` 1

Uses: CreateService, Design, Design.Space, FileDefaults, FileStorage, Palette, SafeLog, SearchService.Section, SocialCover, SocialFavoriteFourPage, SocialFriendRequests, SocialFriends, SocialMessagesFrom, SocialSample, SocialSettingsSections, SocialSong, TrailingSwipeMarker.View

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

Uses: AppRouter, AvatarPicture, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomLink, CreateService, Design, Design.Control, Design.Social, Design.Space, Haptics, ITunesProvider, InitialPicture, NowPlayingClose, PictureCardLook, ProfileQR, ShareKit, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialLinkAlert, SocialLinkBar, SocialLinkOpener, SocialLinkProfile, SocialMyProfile, SocialPerson, SocialPlay, SocialProfile, SocialProfileCodeCard, SocialProfileCodeSheet, SocialProfilePage, SocialRoute, TopBarButton, TrailingSwipeMarker.View

- `let id: String` (Views/Social/SocialProfileCode.swift:20)
- `let person: SocialPerson` (Views/Social/SocialProfileCode.swift:21)
- `var body: some View` (Views/Social/SocialProfileCode.swift:24)

### SocialSheetPush (struct)

Declared: `Views/Social/SocialView.swift:143`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Social/SocialView.swift:147)

### SocialSign (struct)

Declared: `Views/Social/SocialSample.swift:67`

Used by: no other file.

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let emoji: String` (Views/Social/SocialSample.swift:68)
- `let title: String` (Views/Social/SocialSample.swift:69)
- `let detail: String` (Views/Social/SocialSample.swift:70)

### SocialSong (struct)

Declared: `Views/Social/SocialSample.swift:18`; extended: `Views/Social/SocialSample.swift:106`, `Views/Social/SocialSample.swift:121`

Used by 5 files: `Views/Social/SocialChatPage.swift` 3, `Views/Social/SocialInbox.swift` 1, `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialSettings.swift` 1, `Views/Social/SocialView.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `let title: String` (Views/Social/SocialSample.swift:19)
- `let artist: String` (Views/Social/SocialSample.swift:20)
- `let colors: [Color]` (Views/Social/SocialSample.swift:21)
- `var id: String` (Views/Social/SocialSample.swift:22)
- `var asked: ImportedSong` (Views/Social/SocialSample.swift:107)
- `init(_ song: SocialFriends.Song)` (Views/Social/SocialSample.swift:122)
- `var backend: SocialFriends.Song` (Views/Social/SocialSample.swift:128)

### SocialSoon (struct)

Declared: `Views/Social/SocialView.swift:304`

Used by: no other file.

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialTop50Page, SocialTopArtistsPage, SocialView, SwipePager, TileGrid, TrailingSwipeMarker.View

- `let title: String` (Views/Social/SocialView.swift:305)
- `var id: String` (Views/Social/SocialView.swift:306)

### SocialStamp (enum)

Declared: `Views/Social/SocialSample.swift:39`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStampView, StartPlayback, TrailingSwipeMarker.View

- `static let picks: [String]` (Views/Social/SocialSample.swift:40)

### SocialStampView (struct)

Declared: `Views/Social/SocialSample.swift:295`

Used by 1 files: `Views/Social/SocialInbox.swift` 3

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, StartPlayback, TrailingSwipeMarker.View

- `let stamp: String` (Views/Social/SocialSample.swift:296)
- `let font: Font` (Views/Social/SocialSample.swift:297)
- `var body: some View` (Views/Social/SocialSample.swift:299)

### SocialTop50Page (struct)

Declared: `Views/Social/SocialProfile.swift:783`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTopArtistsPage, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:784)

### SocialTopArtistsPage (struct)

Declared: `Views/Social/SocialProfile.swift:799`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: ArtistPhotoView, CreateService, Design, Design.List, Design.Search, Design.Social, Design.Space, DuplicateLibrary.Info, ErrorNotice, FileDefaults, FileStorage, FriendSymbol, GlassField, GridTile, Haptics, HomePage, HomePage.TopButton, LibrarySectionHeader, MusicBackend, OwnAvatar, Palette, PickList, PickListPopover, PictureCard, PictureCardLook, SafeLog, SearchService.Section, SocialAvatar, SocialChartRow, SocialChartSong, SocialChips, SocialCover, SocialFaces, SocialFindButton, SocialFindFriends, SocialFlow, SocialFriendButton, SocialFriends, SocialFriends.Friendship, SocialFriends.Person, SocialFriends.State, SocialGhost, SocialIcon, SocialIconButton, SocialListener, SocialListenersPage, SocialListening, SocialLiveFriendButton, SocialLiveProfile, SocialMeButton, SocialMedal, SocialMessageButton, SocialMoveLabel, SocialMyProfile, SocialPageHost, SocialPageTitle, SocialPerson, SocialPlay, SocialProfile, SocialProfileHeader, SocialProfilePage, SocialRank, SocialSample, SocialSchoolArtist, SocialSchoolArtistRow, SocialSchoolList, SocialSchoolPage, SocialSettingsSync, SocialShareProfileButton, SocialSong, SocialTop50Page, TileGrid, TileLabel, TopBarButton, TopBarSize, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialProfile.swift:800)

### SocialView (struct)

Declared: `Views/Social/SocialView.swift:29`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, CreateService, Design, Design.Social, Design.Space, FavoriteSymbol, GridTile, HomePage, PageSwipeLanding, PageTitleSwipe, Palette, ShareText, SocialAvatar, SocialChatPage, SocialChatRow, SocialChatSummary, SocialCover, SocialFeed, SocialFriends, SocialFriends.Person, SocialFriends.State, SocialInbox, SocialInboxState, SocialLinkProfile, SocialListenersPage, SocialLiveProfile, SocialMyProfile, SocialNote, SocialNotesRow, SocialPage, SocialPageHost, SocialPerson, SocialPlay, SocialProfilePage, SocialProfileTap, SocialPush, SocialReply, SocialRoute, SocialRouteDestination, SocialSample, SocialSchoolPage, SocialSheetPush, SocialSong, SocialSoon, SocialTop50Page, SocialTopArtistsPage, SwipePager, TileGrid, TrailingSwipeMarker.View

- `var body: some View` (Views/Social/SocialView.swift:32)

### SongCodeCard (struct)

Declared: `Views/Social/SongShareSheet.swift:215`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: ArtworkCache, ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, CoverPicture, CreateService, Design, Design.Page, Design.Social, Design.Space, Haptics, MediaItem, ModSettings, Palette, PictureCard, PictureCardLook, ShareKit, SocialAvatar, SocialComposer, SocialFriends, SocialFriends.State, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongOutbox, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `let link: URL` (Views/Social/SongShareSheet.swift:216)
- `let item: MediaItem` (Views/Social/SongShareSheet.swift:217)
- `let cover: UIImage?` (Views/Social/SongShareSheet.swift:218)
- `static let coverSide: CGFloat` (Views/Social/SongShareSheet.swift:219)
- `var body: some View` (Views/Social/SongShareSheet.swift:221)

### SongOutbox (class)

Declared: `Views/Social/SongShareSheet.swift:254`

Used by 1 files: `Views/Social/SocialChatPage.swift` 1

Uses: ArtworkCache, ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, CoverPicture, CreateService, Design, Design.Page, Design.Social, Design.Space, Haptics, MediaItem, ModSettings, Palette, PictureCard, PictureCardLook, ShareKit, SocialAvatar, SocialComposer, SocialFriends, SocialFriends.State, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongSendFace, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `static let shared` (Views/Social/SongShareSheet.swift:255)
- `private(set) var sent: [String: [SocialMessage]]` (Views/Social/SongShareSheet.swift:256)
- `func send(_ item: MediaItem, to people: [SocialPerson], text: String)` (Views/Social/SongShareSheet.swift:258)
- `func messages(for person: SocialPerson) -> [SocialMessage]` (Views/Social/SongShareSheet.swift:264)

### SongSendFace (struct)

Declared: `Views/Social/SongShareSheet.swift:162`

Used by: no other file.

Uses: ArtworkCache, ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, CoverPicture, CreateService, Design, Design.Page, Design.Social, Design.Space, Haptics, MediaItem, ModSettings, Palette, PictureCard, PictureCardLook, ShareKit, SocialAvatar, SocialComposer, SocialFriends, SocialFriends.State, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongOutbox, SongShareSheet, TileLabel, TrailingSwipeMarker.View

- `let person: SocialPerson` (Views/Social/SongShareSheet.swift:163)
- `let picked: Bool` (Views/Social/SongShareSheet.swift:164)
- `static let side: CGFloat` (Views/Social/SongShareSheet.swift:165)
- `var body: some View` (Views/Social/SongShareSheet.swift:167)

### SongShareSheet (struct)

Declared: `Views/Social/SongShareSheet.swift:5`

Used by 1 files: `Views/Shared/ShareKit.swift` 1

Uses: ArtworkCache, ArtworkView, BackroomCodeCard, BackroomCodeImage, BackroomCodeSheetBody, BackroomShareTile, CoverPicture, CreateService, Design, Design.Page, Design.Social, Design.Space, Haptics, MediaItem, ModSettings, Palette, PictureCard, PictureCardLook, ShareKit, SocialAvatar, SocialComposer, SocialFriends, SocialFriends.State, SocialMessage, SocialPerson, SocialSample, SocialSentSongCard, SongCodeCard, SongOutbox, SongSendFace, TileLabel, TrailingSwipeMarker.View

- `let item: MediaItem` (Views/Social/SongShareSheet.swift:6)
- `let close: () -> Void` (Views/Social/SongShareSheet.swift:7)
- `var body: some View` (Views/Social/SongShareSheet.swift:20)

## Extensions here of types from elsewhere

### EnvironmentValues (a system type)

Extended in: `Views/Social/SocialView.swift:110`

- `var socialPush: SocialPush` (Views/Social/SocialView.swift:111)

### View (a system type)

Extended in: `Views/Social/SocialInbox.swift:45`, `Views/Social/SocialProfile.swift:664`, `Views/Social/SocialView.swift:167`, `Views/Social/SocialView.swift:309`

- `func socialReply(_ reply: Binding<SocialReply?>) -> some View` (Views/Social/SocialInbox.swift:46)
- `func socialPageTitle(_ title: String, subtitle: String) -> some View` (Views/Social/SocialProfile.swift:665)
- `func opensProfile(_ person: SocialPerson, fromChat: Bool = false) -> some View` (Views/Social/SocialView.swift:168)
- `func pushesSocialPagesFromSheet() -> some View` (Views/Social/SocialView.swift:172)
- `func socialSoonSheet(_ soon: Binding<SocialSoon?>) -> some View` (Views/Social/SocialView.swift:310)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### action (21 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:159`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:57`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:323`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:138`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:81`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:89`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:81`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:120`
- TourStep: `Views/Onboarding/Tour.swift:39`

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

### artists (13 types)

- Album: `Backend/Models/Models.swift:78`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView.swift:1723`
- LibraryListsMemo: `Views/Library/LibraryListsView.swift:62`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:79`
- SocialSample: `Views/Social/SocialSample.swift:198`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Views/Stats/StatsGraph.swift:14`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`

### avatarPath (2 types)

- SocialFriends.Person: `Backend/Create/SocialFriends.swift:14`
- SocialPerson: `Views/Social/SocialSample.swift:13`

### callAsFunction (2 types)

- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:29`
- SocialPush: `Views/Social/SocialView.swift:101`

### caption (4 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:33`
- Design.TextSize: `Core/Shared/Design.swift:54`
- PickListPopover: `Views/Shared/ArrowPopover.swift:45`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:74`

### card (4 types)

- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:100`
- Design.Corner: `Core/Shared/Design.swift:49`
- Picture: `Core/Shared/Picture.swift:41`
- ShareText: `Core/Shared/ShareText.swift:4`

### close (5 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:26`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

### color (7 types)

- AlbumRowRule: `Views/Album/AlbumLight.swift:90`
- FittedMarquee: `Views/Library/LibraryListsView.swift:432`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:16`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:30`
- SocialPerson: `Views/Social/SocialSample.swift:11`
- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:141`
- TileLabel: `Views/Shared/StatsLook.swift:203`

### colors (4 types)

- ImageStore: `Backend/Store/ImageStore.swift:296`
- SocialConfetti: `Views/Social/SocialRecapReveal.swift:113`
- SocialMedal: `Views/Social/SocialRecapReveal.swift:5`
- SocialSong: `Views/Social/SocialSample.swift:21`

### cover (5 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:181`
- SocialReactionRow: `Views/Social/SocialInbox.swift:172`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:550`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Store/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialGhost: `Views/Social/SocialProfile.swift:295`
- StoreLoad: `Backend/Store/Store.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:147`

### day (4 types)

- HistoryText: `Core/History/HistoryText.swift:4`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:27`
- SessionCalendar: `Core/History/ListeningSession.swift:248`
- SocialMessage: `Views/Social/SocialChatPage.swift:9`

### days (3 types)

- SocialRecap: `Views/Social/SocialSample.swift:74`
- StatsDaily: `Views/Stats/StatsGraph.swift:40`
- StatsGraphView: `Views/Stats/StatsGraph.swift:89`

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

### draft (2 types)

- AlbumEditPanel: `Views/Album/AlbumEditPanel.swift:212`
- SocialComposer: `Views/Social/SocialChatPage.swift:121`

### face (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:268`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:73`

### favorites (4 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:236`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:115`

### fit (3 types)

- ArtworkView: `Views/Shared/ArtworkView.swift:155`
- PictureEdge: `Views/Shared/ArtworkView.swift:121`
- SocialCover: `Views/Social/SocialSample.swift:285`

### font (3 types)

- IconBox: `Views/Shared/IconBox.swift:15`
- SocialStampView: `Views/Social/SocialSample.swift:297`
- TileLabel: `Views/Shared/StatsLook.swift:202`

### fromChat (4 types)

- SocialLiveFriendButton: `Views/Social/SocialProfile.swift:561`
- SocialMessageButton: `Views/Social/SocialProfile.swift:547`
- SocialProfilePage: `Views/Social/SocialProfile.swift:440`
- SocialProfileTap: `Views/Social/SocialView.swift:157`

### icon (18 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:156`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:153`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:193`
- ChangeCover: `Views/History/LibraryChangesView.swift:401`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:137`
- FilterPill: `Views/History/SessionsHeader.swift:56`
- FriendSymbol: `Views/Social/SocialProfile.swift:6`
- HistorySongAction: `Views/History/HistorySongSection.swift:25`
- HistorySongMark: `Views/History/HistorySongSection.swift:9`
- LibraryChangesView: `Views/History/LibraryChangesView.swift:209`
- ModuleRole: `Backend/Modules/ModuleRoles.swift:7`
- SocialIcon: `Views/Social/SocialProfile.swift:25`
- SocialIconButton: `Views/Social/SocialProfile.swift:38`
- StatsRow: `Views/Shared/StatsLook.swift:62`
- StorageCategory: `Backend/Support/StorageBreakdown.swift:12`
- Toast.Item: `Views/Shared/Toast.swift:20`
- UIImage: `Views/Shared/HandIcons.swift:92`, `Views/Shared/HandIcons.swift:97`
- VersionRow: `Views/History/PlaylistHistoryView.swift:143`

### image (19 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:24`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Store/ImageStore.swift:58`
- ImageStore: `Backend/Store/ImageStore.swift:179`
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

### info (3 types)

- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:21`
- ModuleEngine.Prepared: `Backend/Modules/ModuleEngine.swift:318`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:60`

### isFriend (2 types)

- SocialProfile: `Views/Social/SocialSample.swift:116`
- SongComment: `Views/NowPlaying/SongComments.swift:6`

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

### label (23 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:646`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Store/ImageStore.swift:13`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:682`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:180`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:78`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:119`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:109`

### landed (2 types)

- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:164`
- SocialRecapAlbum: `Views/Social/SocialRecapReveal.swift:78`

### length (3 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:9`
- PageSwipeShift: `Views/Shared/SwipePager.swift:257`
- SocialGhost: `Views/Social/SocialProfile.swift:286`

### link (8 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:31`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:98`
- LegalDoc: `Views/Settings/LegalView.swift:18`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:150`
- SheetSpike: `Debug/LaunchHooks.swift:403`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:182`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:71`
- SongCodeCard: `Views/Social/SongShareSheet.swift:216`

### listeners (2 types)

- SocialChartSong: `Views/Social/SocialSample.swift:144`
- SocialSchoolArtist: `Views/Social/SocialSample.swift:159`

### live (3 types)

- AppDataRegistry: `Backend/Store/AppDataRegistry.swift:17`
- SealedPlace: `Core/Store/SealedPlace.swift:6`
- SocialPerson: `Views/Social/SocialSample.swift:12`

### load (15 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:155`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- CoverPicture: `Views/Social/SongShareSheet.swift:242`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Store/ImageStore.swift:241`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:10`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/Store/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### makeBody (7 types)

- CenteredIconTipStyle: `Views/Onboarding/Tips.swift:107`
- DimPressStyle: `Views/NowPlaying/PressStyles.swift:37`
- GlassPillButtonStyle: `Views/Shared/UniversalButton.swift:45`
- PlayCirclePressStyle: `Views/NowPlaying/PressStyles.swift:18`
- PopoverStepButtonStyle: `Views/Shared/ArrowPopover.swift:27`
- SocialMoveLabel: `Views/Social/SocialProfile.swift:732`
- SolidGlassButtonStyle: `Views/Shared/UniversalButton.swift:16`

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

### messages (2 types)

- SocialSample: `Views/Social/SocialChatPage.swift:15`
- SongOutbox: `Views/Social/SongShareSheet.swift:264`

### move (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- BarWatch: `Core/Shared/BarMotion.swift:47`, `Core/Shared/BarMotion.swift:72`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:143`

### next (6 types)

- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- LyricTurn: `Backend/Lyrics/LyricLookup.swift:19`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- ScreenSettle: `Core/Support/NamedScreen.swift:152`
- SocialRecapStep: `Views/Social/SocialRecapReveal.swift:12`
- TourController: `Views/Onboarding/Tour.swift:116`

### notes (3 types)

- AppleSearchSuggestions.AlbumFacts: `Backend/Search/AppleSearchSuggestions.swift:112`
- SocialNotesRow: `Views/Social/SocialView.swift:229`
- SocialSample: `Views/Social/SocialSample.swift:231`

### onPlay (4 types)

- AlbumActionRow: `Views/Album/AlbumActionRow.swift:7`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:29`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:9`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:139`

### onTap (3 types)

- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:390`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:138`
- SocialNotesRow: `Views/Social/SocialView.swift:230`

### open (9 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:131`, `Views/Album/AlbumZoomPush.swift:161`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1606`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:219`
- SocialPush: `Views/Social/SocialView.swift:99`
- SocialRoute: `Views/Social/SocialView.swift:119`

### page (11 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:347`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:479`
- SocialPage: `Views/Social/SocialView.swift:66`
- SocialPageHost: `Views/Social/SocialView.swift:133`
- SocialRoute: `Views/Social/SocialView.swift:117`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:23`

### people (2 types)

- CreateService: `Backend/Create/CreateService.swift:711`
- SocialFaces: `Views/Social/SocialProfile.swift:609`

### person (18 types)

- SocialAvatar: `Views/Social/SocialSample.swift:272`
- SocialChatPage: `Views/Social/SocialChatPage.swift:38`
- SocialChatSummary: `Views/Social/SocialSample.swift:33`
- SocialListener: `Views/Social/SocialSample.swift:150`
- SocialLiveFriendButton: `Views/Social/SocialProfile.swift:560`
- SocialLiveProfile: `Views/Social/SocialProfile.swift:536`
- SocialMessageButton: `Views/Social/SocialProfile.swift:546`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:136`
- SocialNote: `Views/Social/SocialSample.swift:26`
- SocialPersonTitle: `Views/Social/SocialChatPage.swift:27`
- SocialProfile: `Views/Social/SocialSample.swift:111`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:72`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:59`
- SocialProfileTap: `Views/Social/SocialView.swift:156`
- SocialReaction: `Views/Social/SocialSample.swift:44`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:187`
- SocialShareProfileButton: `Views/Social/SocialProfileCode.swift:21`
- SongSendFace: `Views/Social/SongShareSheet.swift:163`

### picked (2 types)

- SongSendFace: `Views/Social/SongShareSheet.swift:164`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:7`

### placeSubviews (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:106`
- SocialFlow: `Views/Social/SocialProfile.swift:891`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:51`

### play (5 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:77`
- MusicVideoPlayer: `Backend/Search/CatalogProviders.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:314`
- SavedMatches: `Backend/Search/SavedMatches.swift:18`
- SocialPlay: `Views/Social/SocialSample.swift:85`, `Views/Social/SocialSample.swift:101`

### plays (10 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:23`
- PlaySession: `Core/History/PlaySessions.swift:6`
- PlaySessions.Key: `Core/History/PlaySessions.swift:23`
- SocialChartSong: `Views/Social/SocialSample.swift:145`
- SocialListener: `Views/Social/SocialSample.swift:151`
- SocialRecap: `Views/Social/SocialSample.swift:76`
- SocialRecapTrack: `Views/Social/SocialSample.swift:59`
- StatsRanked: `Views/Stats/StatsGraph.swift:5`

### preview (2 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:33`
- SocialChatSummary: `Views/Social/SocialSample.swift:34`

### profile (3 types)

- BackroomLink: `Core/Create/BackroomLink.swift:11`
- SocialProfilePage: `Views/Social/SocialProfile.swift:439`
- SocialSample: `Views/Social/SocialSample.swift:179`

### rank (5 types)

- CoverShade: `Core/Library/AlbumOrder.swift:71`
- SearchService: `Backend/Search/SearchService.swift:720`
- SocialChartRow: `Views/Social/SocialProfile.swift:689`
- SocialRank: `Views/Social/SocialProfile.swift:679`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:741`

### recap (7 types)

- PictureCardLook: `Views/Shared/PictureCardLooks.swift:37`
- SocialRecapAlbum: `Views/Social/SocialRecapReveal.swift:77`
- SocialRecapCard: `Views/Social/SocialInbox.swift:140`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:166`
- SocialRecapReveal: `Views/Social/SocialRecapReveal.swift:16`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:143`
- SocialSample: `Views/Social/SocialSample.swift:251`

### row (6 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- ImageStore: `Backend/Store/ImageStore.swift:175`
- SocialChartRow: `Views/Social/SocialProfile.swift:690`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### run (11 types)

- AMRFileListDump: `App/BackroomApp.swift:304`
- BackdropDump: `Views/NowPlaying/NativeBackdrop.swift:127`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:194`
- CleanBook: `Core/Clean/CleanRun.swift:42`
- CleanJobs: `Backend/Clean/CleanJobs.swift:15`
- CleanPipeline: `Backend/Clean/CleanPipeline.swift:48`
- FrameDriver: `Views/Shared/SwipePager.swift:352`
- PageSlideDriver: `Views/Shared/SwipePager.swift:155`
- PausingClock: `Core/Create/PausingClock.swift:11`
- SongMenu: `Views/Shared/SongMenu.swift:10`
- Toast.Action: `Views/Shared/Toast.swift:14`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:79`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### send (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:125`
- DropUpload: `Core/Create/DropUpload.swift:5`
- SocialComposer: `Views/Social/SocialChatPage.swift:122`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:50`
- SongOutbox: `Views/Social/SongShareSheet.swift:258`

### sent (2 types)

- Lantern.Ask: `Backend/Support/Lantern+Device.swift:26`
- SongOutbox: `Views/Social/SongShareSheet.swift:256`

### set (10 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Backend/Store/LRUCache.swift:28`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Store/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### settings (4 types)

- ModuleEngine: `Backend/Modules/ModuleEngine.swift:745`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:42`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:85`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:23`

### share (4 types)

- BackroomCodeImage: `Views/Social/SocialProfileCode.swift:123`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:101`
- StatsShareBar: `Views/Shared/StatsLook.swift:105`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:30`

### shown (16 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:69`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:389`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Store/ImageStore.swift:69`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### sign (2 types)

- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:94`
- SocialRecap: `Views/Social/SocialSample.swift:80`

### sizeThatFits (3 types)

- PictureColumnInset: `Views/Shared/ArtworkView.swift:98`
- SocialFlow: `Views/Social/SocialProfile.swift:883`
- SongCommentBubbleLane: `Views/NowPlaying/SongCommentsViews.swift:47`

### song (21 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:480`
- LibraryState: `Backend/State/LibraryState.swift:274`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:247`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:142`
- SocialCover: `Views/Social/SocialSample.swift:283`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:27`
- SocialReaction: `Views/Social/SocialSample.swift:45`
- SocialRecap: `Views/Social/SocialSample.swift:75`
- SocialRecapTrack: `Views/Social/SocialSample.swift:58`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:186`
- SongLoading: `Backend/Playback/StartPlayback.swift:68`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- StartPlayback: `Backend/Playback/StartPlayback.swift:14`, `Backend/Playback/StartPlayback.swift:19`

### songs (22 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:54`
- AlbumSection: `Backend/Models/Models.swift:133`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:78`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:103`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:10`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:129`, `Views/Artist/LocalArtistSections.swift:165`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:230`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:344`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:153`
- StatsDay: `Views/Stats/StatsGraph.swift:16`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### spacing (3 types)

- PictureCardLook: `Views/Shared/PictureCardLooks.swift:6`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:102`
- SocialFlow: `Views/Social/SocialProfile.swift:881`

### stamp (6 types)

- FreezeEntry: `Debug/FreezeEntry.swift:34`
- HistoryText: `Core/History/HistoryText.swift:20`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:45`
- SocialFriends: `Backend/Create/SocialFriends.swift:111`
- SocialReaction: `Views/Social/SocialSample.swift:46`
- SocialStampView: `Views/Social/SocialSample.swift:296`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:188`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Store/ImageStore.swift:249`
- Lantern: `Backend/Support/Lantern+Device.swift:59`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:40`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:8`
- LyricWord: `Core/Models/MusicModels.swift:156`
- NetworkPath: `Backend/Playback/NetworkPath.swift:51`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:6`
- PlaySession: `Core/History/PlaySessions.swift:7`
- ScreenLaunch: `Debug/ScreenLaunch.swift:54`
- ScreenPictures: `Debug/ScreenPictures.swift:23`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:9`
- SocialListening: `Views/Social/SocialProfile.swift:308`
- StatsDay: `Views/Stats/StatsGraph.swift:11`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

### state (8 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:451`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`

### subtitle (18 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:516`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:85`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:239`
- ContentView: `App/ContentView.swift:541`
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

### time (18 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:37`
- ActivityRow: `Backend/Support/WorkActivity.swift:208`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:35`
- SocialListener: `Views/Social/SocialSample.swift:152`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:28`
- SocialReaction: `Views/Social/SocialSample.swift:47`
- SocialRecap: `Views/Social/SocialSample.swift:77`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:87`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:51`

### toggle (4 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:99`
- SessionFolds: `Core/History/PlaySessions.swift:162`
- SocialInboxState: `Views/Social/SocialView.swift:10`
- SongVideoChoice: `Views/Album/SongVideoSwitch.swift:25`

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

### trailing (7 types)

- BottomStack.Insets: `Core/Shared/BottomStack.swift:12`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:21`
- PictureCard: `Views/Shared/ArtworkView.swift:69`
- SettingsArtRow: `Views/Settings/SettingRow.swift:57`
- SettingsSongRow: `Views/Settings/SettingRow.swift:25`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:61`
- StatsRow: `Views/Shared/StatsLook.swift:65`

### unread (2 types)

- SocialInboxState: `Views/Social/SocialView.swift:8`
- SocialSample: `Views/Social/SocialSample.swift:249`

### warm (4 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:825`
- CoverColors: `Backend/Library/CoverColors.swift:23`
- SocialPlay: `Views/Social/SocialSample.swift:93`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:22`

### width (7 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:35`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:37`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:382`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:15`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:10`
- TrailingFade: `Views/Shared/TrailingFade.swift:4`
