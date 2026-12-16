# Views-Create

Folder `Backroom/Views/Create`: 3 files, 5 types, 8 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (14), Core-Shared (12), Backend-Create (7), Core-Create (7), Views-Album (5), Backend-Playback (2), Backend-Search (2), Backend-Settings (1), Core-Models (1), Views-Onboarding (1), Views-Settings (1).

Its types are used from: App (1), Views-Settings (1).

## Files

- `Views/Create/CreateView.swift`: AppleSignInFlag, CreateAction, CreateView, DropUpload (extension)
- `Views/Create/NewPasswordSheet.swift`: NewPasswordSheet
- `Views/Create/ReportSheet.swift`: ReportSheet

## Types

### AppleSignInFlag (enum)

Declared: `Views/Create/CreateView.swift:38`

Used by: no other file.

Uses: AccountEmail, AccountField, AccountFlow, AlbumDetailView, AlbumEditCart, AlbumMenuAction, AlbumPresentation, AlbumZoomGrid, ArtworkView, CreateAction, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateView, Design, Design.Corner, Design.Create, Design.List, Design.Space, Design.TextSize, DropUpload, EmailCode, FilePicker, IconBox, LegalAgreementText, MediaItem, ModSettings, MusicBackend, NewPasswordSheet, Notice, OwnAvatar, Palette, PasswordRule, PausingClock, ReportSheet, SearchService.Section, ShareKit, ShareText, SheetBottomStack, SolidGlassButtonStyle, StartPlayback, Toast, Toast.Action, TopBarMenu, TrailingSwipeMarker.View, UnlockSheet

- `static let enabled` (Views/Create/CreateView.swift:39)

### CreateAction (enum)

Declared: `Views/Create/CreateView.swift:26`

Used by: no other file.

Uses: AccountEmail, AccountField, AccountFlow, AlbumDetailView, AlbumEditCart, AlbumMenuAction, AlbumPresentation, AlbumZoomGrid, AppleSignInFlag, ArtworkView, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, CreateView, Design, Design.Corner, Design.Create, Design.List, Design.Space, Design.TextSize, DropUpload, EmailCode, FilePicker, IconBox, LegalAgreementText, MediaItem, ModSettings, MusicBackend, NewPasswordSheet, Notice, OwnAvatar, Palette, PasswordRule, PausingClock, ReportSheet, SearchService.Section, ShareKit, ShareText, SheetBottomStack, SolidGlassButtonStyle, StartPlayback, Toast, Toast.Action, TopBarMenu, TrailingSwipeMarker.View, UnlockSheet

Cases: newDrop

- `var id: Self` (Views/Create/CreateView.swift:29)
- `var title: String` (Views/Create/CreateView.swift:31)

### CreateView (struct)

Declared: `Views/Create/CreateView.swift:9`

Used by 2 files: `App/ContentView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: AccountEmail, AccountField, AccountFlow, AlbumDetailView, AlbumEditCart, AlbumMenuAction, AlbumPresentation, AlbumZoomGrid, AppleSignInFlag, ArtworkView, CreateAction, CreateService, CreateService.APIError, CreateService.AuthAction, CreateService.Drop, Design, Design.Corner, Design.Create, Design.List, Design.Space, Design.TextSize, DropUpload, EmailCode, FilePicker, IconBox, LegalAgreementText, MediaItem, ModSettings, MusicBackend, NewPasswordSheet, Notice, OwnAvatar, Palette, PasswordRule, PausingClock, ReportSheet, SearchService.Section, ShareKit, ShareText, SheetBottomStack, SolidGlassButtonStyle, StartPlayback, Toast, Toast.Action, TopBarMenu, TrailingSwipeMarker.View, UnlockSheet

- `var inSheet` (Views/Create/CreateView.swift:10)
- `var body: some View` (Views/Create/CreateView.swift:13)

### NewPasswordSheet (struct)

Declared: `Views/Create/NewPasswordSheet.swift:4`

Used by 1 files: `Views/Create/CreateView.swift` 1

Uses: CreateService, Design, Design.Create, Design.Space, PasswordRule, Toast, TrailingSwipeMarker.View

- `var body: some View` (Views/Create/NewPasswordSheet.swift:11)

### ReportSheet (struct)

Declared: `Views/Create/ReportSheet.swift:4`

Used by 1 files: `Views/Create/CreateView.swift` 1

Uses: CreateService, Notice, SearchService.Section, TrailingSwipeMarker.View

- `let track: CreateService.Track` (Views/Create/ReportSheet.swift:5)
- `var body: some View` (Views/Create/ReportSheet.swift:14)

## Extensions here of types from elsewhere

### DropUpload (from Core-Create)

Extended in: `Views/Create/CreateView.swift:659`

- `static let types: [UTType]` (Views/Create/CreateView.swift:660)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### enabled (9 types)

- AppleSignInFlag: `Views/Create/CreateView.swift:39`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:58`
- HeaderArtToy: `Views/Album/HeaderArtToy.swift:4`
- LaunchHooks: `Debug/LaunchHooks.swift:17`
- MiniBarTipAnchor: `Views/Onboarding/Tips.swift:401`
- NativeMiniPlayerAccessory: `Views/NowPlaying/NativeNowPlaying.swift:106`
- SongComments: `Views/NowPlaying/SongComments.swift:80`, `Views/NowPlaying/SongComments.swift:82`
- SwipePager: `Views/Shared/SwipePager.swift:22`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:17`

### inSheet (2 types)

- CreateView: `Views/Create/CreateView.swift:10`
- DuplicateOverview: `Views/QueueTab/DuplicatesView.swift:56`

### track (18 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:73`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:349`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:69`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:201`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:7`
- SongStats: `Core/Stats/PlayStats.swift:62`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:83`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`
