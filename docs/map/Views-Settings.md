# Views-Settings

Folder `Backroom/Views/Settings`: 14 files, 29 types, 86 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (42), Core-Shared (39), Backend-Search (13), Core-Import (12), Backend-Modules (9), Backend-Import (8), Backend-Settings (6), Views-Album (6), Backend-Create (5), Backend-State (5), Backend-Support (5), Debug (5), Core-Support (4), Backend-AudioFiles (3), Backend-History (3), Backend-Library (3), Backend-Work (3), Core-Models (3), Backend-Artwork (2), Backend-Clean (2), Backend-LastFM (2), Backend-Playback (2), Core-History (2), Core-Modules (2), App (1), Core-Library (1), Views-Create (1), Views-History (1), Views-Social (1), Views-Trackers (1).

Its types are used from: Views-QueueTab (4), Debug (3), Views-Library (3), Views-Album (2), Views-Onboarding (2), Backend-Library (1), Backend-Playback (1), Views-Create (1), Views-NowPlaying (1), Views-Stats (1), Views-Trackers (1).

## Files

- `Views/Settings/ArchiveView.swift`: ArchiveView
- `Views/Settings/ArtworkManagerView.swift`: ArtworkManagerView
- `Views/Settings/BackendSettingsView.swift`: AudioImportPicker, BackendSettingsView, BackendSettingsView (extension), CleanSongs, SettingsSearch
- `Views/Settings/DirectoryListingView.swift`: DirectoryListingView
- `Views/Settings/ExportifyImportView.swift`: ExportifyImportSheet, ExportifyWebView, ExportifyWebView.Catcher
- `Views/Settings/ImportLibraryView.swift`: ImportLibrarySheet, ImportLibraryView
- `Views/Settings/LegalView.swift`: LegalDoc, LegalDocView, LegalLine, LegalListView
- `Views/Settings/ModuleReviewSheet.swift`: ModuleReviewSheet
- `Views/Settings/ModuleServersAsk.swift`: View (extension)
- `Views/Settings/ModulesView.swift`: ModuleInfo (extension), ModuleRole (extension), ModulesScreen, ModulesView
- `Views/Settings/RoadmapView.swift`: RoadmapView
- `Views/Settings/SettingRow.swift`: RowChevron, SettingRow, SettingsArtRow, SettingsArtRow (extension), SettingsSongRow, SettingsSongRow (extension)
- `Views/Settings/TrimManagerView.swift`: TrimManagerView, TrimManagerView.TrimRowState, View (extension)
- `Views/Settings/UnlockSheet.swift`: UnlockCompareView, UnlockSheet, UnlockSheetKey

## Types

### ArchiveView (struct)

Declared: `Views/Settings/ArchiveView.swift:4`

Used by 1 files: `Views/QueueTab/QueueFileRows.swift` 1

Uses: ArchivedSong, BoxRowPlace, Design.List, LibraryState, MediaItem, ModSettings, SearchService.Section, SettingsSongRow, SongSwipeAdd, TrailingSwipeMarker.View

- `var body: some View` (Views/Settings/ArchiveView.swift:13)

### ArtworkManagerView (struct)

Declared: `Views/Settings/ArtworkManagerView.swift:10`

Used by 1 files: `Views/QueueTab/QueueFileRows.swift` 1

Uses: ArtworkView, Covers, Design, Design.List, Design.Space, LibraryState, MediaLibrary, ModSettings, SearchService.Section, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/Settings/ArtworkManagerView.swift:17)

### AudioImportPicker (struct)

Declared: `Views/Settings/BackendSettingsView.swift:498`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AccountStorage, AvatarImage, BackendSettingsView, BuildStamp, CleanJobs, CleanLibrary, CleanSongs, CornersView, Covers, CreateService, CreateView, Design, Design.Space, DestructiveButton, EdgeGlassSections, ErrorNotice, FreezeLogSections, ImportLibrarySheet, InitialLetter, InitialPicture, Lantern, LanternShop, LastFMClient, LastFMSettings, LegalListView, LibraryState, ListActionSection, MapColorBy, ModSettings, ModulesScreen, MusicBackend, NetworkActivity, NetworkActivityView, NetworkLedger, NoteRingSections, OwnAvatar, PictureCardLook, RoadmapView, RowChevron, ScreenPictureSections, SearchService.Section, SessionPlaceFinder, SettingRow, SettingsSearch, SocialFriends, SocialFriends.Person, SocialSettingsSections, SpotifyClient, SpotifySettings, TrailRecorder, TrailingSwipeMarker.View, UnlockSheet

- `var isPresented: Bool` (Views/Settings/BackendSettingsView.swift:499)
- `func body(content: Content) -> some View` (Views/Settings/BackendSettingsView.swift:502)

### BackendSettingsView (struct)

Declared: `Views/Settings/BackendSettingsView.swift:11`; extended: `Views/Settings/BackendSettingsView.swift:396`

Used by 3 files: `Views/Library/LibraryView.swift` 1, `Views/Stats/RadioView.swift` 1, `Views/Trackers/HomeExploreView.swift` 1

Uses: AccountStorage, AudioImportPicker, AvatarImage, BuildStamp, CleanJobs, CleanLibrary, CleanSongs, CornersView, Covers, CreateService, CreateView, Design, Design.Space, DestructiveButton, EdgeGlassSections, ErrorNotice, FreezeLogSections, ImportLibrarySheet, InitialLetter, InitialPicture, Lantern, LanternShop, LastFMClient, LastFMSettings, LegalListView, LibraryState, ListActionSection, MapColorBy, ModSettings, ModulesScreen, MusicBackend, NetworkActivity, NetworkActivityView, NetworkLedger, NoteRingSections, OwnAvatar, PictureCardLook, RoadmapView, RowChevron, ScreenPictureSections, SearchService.Section, SessionPlaceFinder, SettingRow, SettingsSearch, SocialFriends, SocialFriends.Person, SocialSettingsSections, SpotifyClient, SpotifySettings, TrailRecorder, TrailingSwipeMarker.View, UnlockSheet

- `var body: some View` (Views/Settings/BackendSettingsView.swift:32)

### CleanSongs (enum)

Declared: `Views/Settings/BackendSettingsView.swift:526`

Used by: no other file.

Uses: AccountStorage, AudioImportPicker, AvatarImage, BackendSettingsView, BuildStamp, CleanJobs, CleanLibrary, CornersView, Covers, CreateService, CreateView, Design, Design.Space, DestructiveButton, EdgeGlassSections, ErrorNotice, FreezeLogSections, ImportLibrarySheet, InitialLetter, InitialPicture, Lantern, LanternShop, LastFMClient, LastFMSettings, LegalListView, LibraryState, ListActionSection, MapColorBy, ModSettings, ModulesScreen, MusicBackend, NetworkActivity, NetworkActivityView, NetworkLedger, NoteRingSections, OwnAvatar, PictureCardLook, RoadmapView, RowChevron, ScreenPictureSections, SearchService.Section, SessionPlaceFinder, SettingRow, SettingsSearch, SocialFriends, SocialFriends.Person, SocialSettingsSections, SpotifyClient, SpotifySettings, TrailRecorder, TrailingSwipeMarker.View, UnlockSheet

- `static func playAll(clean: Bool)` (Views/Settings/BackendSettingsView.swift:527)

### DirectoryListingView (struct)

Declared: `Views/Settings/DirectoryListingView.swift:5`

Used by 1 files: `Views/QueueTab/QueueFileRows.swift` 1

Uses: AlbumActionRow, DatabaseStore, Design, Design.List, Design.Space, LibraryState, ListActionSection, MediaItem, MusicFolderWatch, Palette, SearchService.Section, SettingsSongRow, StartPlayback, TrailingSwipeMarker.View

- `let directoryURL: URL` (Views/Settings/DirectoryListingView.swift:6)
- `let isRoot: Bool` (Views/Settings/DirectoryListingView.swift:7)
- `var body: some View` (Views/Settings/DirectoryListingView.swift:12)

### ExportifyImportSheet (struct)

Declared: `Views/Settings/ExportifyImportView.swift:4`

Used by 1 files: `Views/Settings/ImportLibraryView.swift` 2

Uses: Design, Design.List, Design.Space, ExportifyWebView, ExportifyWebView.Catcher, ImportBatch, ImportCapture, ImportedList, Notice, SearchService.Section, SheetBottomStack, SoundCloudSession, SpotifySession, TidalSession, Toast, TrailingSwipeMarker.View, WebImportSite, WebSessionImport, WebSignIn, WebSignIn.Stop, WebViewHandle, Work

- `let site: WebImportSite` (Views/Settings/ExportifyImportView.swift:5)
- `let onLists: ([ImportedList]) -> Void` (Views/Settings/ExportifyImportView.swift:6)
- `var body: some View` (Views/Settings/ExportifyImportView.swift:102)

### ExportifyWebView (struct)

Declared: `Views/Settings/ExportifyImportView.swift:188`

Used by: no other file.

Uses: Design, Design.List, Design.Space, ExportifyImportSheet, ImportBatch, ImportCapture, ImportedList, Notice, SearchService.Section, SheetBottomStack, SoundCloudSession, SpotifySession, TidalSession, Toast, TrailingSwipeMarker.View, WebImportSite, WebSessionImport, WebSignIn, WebSignIn.Stop, WebViewHandle, Work

- `let address: URL` (Views/Settings/ExportifyImportView.swift:189)
- `let site: WebImportSite` (Views/Settings/ExportifyImportView.swift:190)
- `let handle: WebViewHandle` (Views/Settings/ExportifyImportView.swift:191)
- `let onLoaded: (WKWebView) -> Void` (Views/Settings/ExportifyImportView.swift:192)
- `let onStop: (WebSignIn.Stop) -> Void` (Views/Settings/ExportifyImportView.swift:193)
- `let onFile: (Data, String) -> Void` (Views/Settings/ExportifyImportView.swift:194)
- `func makeCoordinator() -> Catcher` (Views/Settings/ExportifyImportView.swift:196)
- `func makeUIView(context: Context) -> WKWebView` (Views/Settings/ExportifyImportView.swift:198)
- `func updateUIView(_ view: WKWebView, context: Context)` (Views/Settings/ExportifyImportView.swift:211)

### ExportifyWebView.Catcher (class)

Declared: `Views/Settings/ExportifyImportView.swift:213`

Used by: no other file.

Uses: Design, Design.List, Design.Space, ExportifyImportSheet, ImportBatch, ImportCapture, ImportedList, Notice, SearchService.Section, SheetBottomStack, SoundCloudSession, SpotifySession, TidalSession, Toast, TrailingSwipeMarker.View, WebImportSite, WebSessionImport, WebSignIn, WebSignIn.Stop, WebViewHandle, Work

- `let onFile: (Data, String) -> Void` (Views/Settings/ExportifyImportView.swift:214)
- `let onLoaded: (WKWebView) -> Void` (Views/Settings/ExportifyImportView.swift:215)
- `let onStop: (WebSignIn.Stop) -> Void` (Views/Settings/ExportifyImportView.swift:216)
- `init(onFile: (Data, String) -> Void, onLoaded: (WKWebView) -> Void, onStop: (WebSignIn.Stop) -> Void)` (Views/Settings/ExportifyImportView.swift:220)
- `func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!)` (Views/Settings/ExportifyImportView.swift:227)
- `func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy` (Views/Settings/ExportifyImportView.swift:229)
- `func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView?` (Views/Settings/ExportifyImportView.swift:237)
- `func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error)` (Views/Settings/ExportifyImportView.swift:247)
- `func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error)` (Views/Settings/ExportifyImportView.swift:251)
- `func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse) async -> WKNavigationResponsePolicy` (Views/Settings/ExportifyImportView.swift:261)
- `func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload)` (Views/Settings/ExportifyImportView.swift:268)
- `func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload)` (Views/Settings/ExportifyImportView.swift:269)
- `func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String) async -> URL?` (Views/Settings/ExportifyImportView.swift:271)
- `func downloadDidFinish(_ download: WKDownload)` (Views/Settings/ExportifyImportView.swift:281)
- `func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?)` (Views/Settings/ExportifyImportView.swift:290)

### ImportLibrarySheet (struct)

Declared: `Views/Settings/ImportLibraryView.swift:4`

Used by 2 files: `Views/Library/LibraryView.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: ArtworkView, DeezerClient, DeezerProfile, Design, Design.Space, ExportifyImportSheet, FilePicker, GlassField, ImportAppIcons, ImportLibraryView, ImportPace, ImportService, ImportedList, LibraryImportFile, LibraryImporter, ListActionSection, SearchService.Section, SpotifyClient, SpotifyImportProblem, SpotifySettings, Toast, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/Settings/ImportLibraryView.swift:5)

### ImportLibraryView (struct)

Declared: `Views/Settings/ImportLibraryView.swift:15`

Used by: no other file.

Uses: ArtworkView, DeezerClient, DeezerProfile, Design, Design.Space, ExportifyImportSheet, FilePicker, GlassField, ImportAppIcons, ImportLibrarySheet, ImportPace, ImportService, ImportedList, LibraryImportFile, LibraryImporter, ListActionSection, SearchService.Section, SpotifyClient, SpotifyImportProblem, SpotifySettings, Toast, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/Settings/ImportLibraryView.swift:16)

### LegalDoc (enum)

Declared: `Views/Settings/LegalView.swift:4`

Used by 1 files: `Views/Onboarding/OnboardingView.swift` 2

Uses: Design, Design.List, Design.Space, LegalDocView, LegalLine, LegalListView, TrailingSwipeMarker.View

Cases: terms, privacy, copyright, guidelines

- `var id: String` (Views/Settings/LegalView.swift:6)
- `var title: String` (Views/Settings/LegalView.swift:8)
- `var link: URL` (Views/Settings/LegalView.swift:18)
- `init?(link: URL)` (Views/Settings/LegalView.swift:19)

### LegalDocView (struct)

Declared: `Views/Settings/LegalView.swift:53`

Used by 1 files: `Views/Onboarding/OnboardingView.swift` 1

Uses: Design, Design.List, Design.Space, LegalDoc, LegalLine, LegalListView, TrailingSwipeMarker.View

- `let doc: LegalDoc` (Views/Settings/LegalView.swift:54)
- `static func unwrap(_ block: String) -> String` (Views/Settings/LegalView.swift:65)
- `var body: some View` (Views/Settings/LegalView.swift:76)

### LegalLine (enum)

Declared: `Views/Settings/LegalView.swift:25`

Used by: no other file.

Uses: Design, Design.List, Design.Space, LegalDoc, LegalDocView, LegalListView, TrailingSwipeMarker.View

Cases: title, heading, dated, body

- `init(_ block: String)` (Views/Settings/LegalView.swift:28)
- `var secondary: Bool` (Views/Settings/LegalView.swift:40)

### LegalListView (struct)

Declared: `Views/Settings/LegalView.swift:43`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: Design, Design.List, Design.Space, LegalDoc, LegalDocView, LegalLine, TrailingSwipeMarker.View

- `var body: some View` (Views/Settings/LegalView.swift:44)

### ModuleReviewSheet (struct)

Declared: `Views/Settings/ModuleReviewSheet.swift:3`

Used by 2 files: `Views/Settings/ModuleServersAsk.swift` 1, `Views/Settings/ModulesView.swift` 1

Uses: Design, Design.Space, ModuleRegistry, ModuleRegistry.PendingModule, ModuleReview, SheetBottomStack, TrailingSwipeMarker.View

- `let module: ModuleRegistry.PendingModule` (Views/Settings/ModuleReviewSheet.swift:4)
- `let onInstall: () -> Void` (Views/Settings/ModuleReviewSheet.swift:5)
- `var body: some View` (Views/Settings/ModuleReviewSheet.swift:7)

### ModulesScreen (struct)

Declared: `Views/Settings/ModulesView.swift:13`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: Design, Design.List, Design.Space, DestructiveButton, ErrorNotice, GlassField, GlassFieldBox, ListActionSection, ModSettings, ModuleEngine, ModuleHosts, ModuleInfo, ModuleRegistry, ModuleRegistry.CatalogEntry, ModuleRegistry.PendingModule, ModuleReviewSheet, ModuleRole, ModuleRoles, ModuleSetting, ModulesView, SearchService.Section, TopBarButton, TrailingSwipeMarker.View

- `init(onContentHeight: ((Double) -> Void)? = nil, focusRequest: Int = 0)` (Views/Settings/ModulesView.swift:28)
- `var body: some View` (Views/Settings/ModulesView.swift:41)

### ModulesView (struct)

Declared: `Views/Settings/ModulesView.swift:3`

Used by 2 files: `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: Design, Design.List, Design.Space, DestructiveButton, ErrorNotice, GlassField, GlassFieldBox, ListActionSection, ModSettings, ModuleEngine, ModuleHosts, ModuleInfo, ModuleRegistry, ModuleRegistry.CatalogEntry, ModuleRegistry.PendingModule, ModuleReviewSheet, ModuleRole, ModuleRoles, ModuleSetting, ModulesScreen, SearchService.Section, TopBarButton, TrailingSwipeMarker.View

- `var body: some View` (Views/Settings/ModulesView.swift:4)

### RoadmapView (struct)

Declared: `Views/Settings/RoadmapView.swift:3`

Used by 1 files: `Views/Settings/BackendSettingsView.swift` 1

Uses: Design, Design.List, Design.Space, SearchService.Section, TrailingSwipeMarker.View

- `var body: some View` (Views/Settings/RoadmapView.swift:20)

### RowChevron (struct)

Declared: `Views/Settings/SettingRow.swift:102`

Used by 2 files: `Views/QueueTab/QueueFileRows.swift` 1, `Views/Settings/BackendSettingsView.swift` 2

Uses: ArtworkView, BoxRowPlace, Design, Design.Space, ModSettings, Palette, PictureCardLook, PictureFit, SettingRow, SettingsArtRow, SettingsSongRow, TrailingSwipeMarker.View

- `var body: some View` (Views/Settings/SettingRow.swift:103)

### SettingRow (struct)

Declared: `Views/Settings/SettingRow.swift:3`

Used by 3 files: `Debug/NoteRingSections.swift` 1, `Debug/ScreenPictureSections.swift` 1, `Views/Settings/BackendSettingsView.swift` 15

Uses: ArtworkView, BoxRowPlace, Design, Design.Space, ModSettings, Palette, PictureCardLook, PictureFit, RowChevron, SettingsArtRow, SettingsSongRow, TrailingSwipeMarker.View

- `var title: String?` (Views/Settings/SettingRow.swift:5)
- `var content: Content` (Views/Settings/SettingRow.swift:6)
- `var body: some View` (Views/Settings/SettingRow.swift:8)

### SettingsArtRow (struct)

Declared: `Views/Settings/SettingRow.swift:51`; extended: `Views/Settings/SettingRow.swift:90`

Used by: no other file.

Uses: ArtworkView, BoxRowPlace, Design, Design.Space, ModSettings, Palette, PictureCardLook, PictureFit, RowChevron, SettingRow, SettingsSongRow, TrailingSwipeMarker.View

- `static var artSide: CGFloat` (Views/Settings/SettingRow.swift:52)
- `let title: String` (Views/Settings/SettingRow.swift:53)
- `let subtitle: String` (Views/Settings/SettingRow.swift:54)
- `var place: BoxRowPlace?` (Views/Settings/SettingRow.swift:55)
- `let art: () -> Art` (Views/Settings/SettingRow.swift:56)
- `var trailing: () -> Trailing` (Views/Settings/SettingRow.swift:57)
- `var body: some View` (Views/Settings/SettingRow.swift:59)
- `static var artFit: PictureFit` (Views/Settings/SettingRow.swift:87)
- `init(title: String, subtitle: String, place: BoxRowPlace? = .middle, art: () -> Art)` (Views/Settings/SettingRow.swift:91)

### SettingsSearch (enum)

Declared: `Views/Settings/BackendSettingsView.swift:539`

Used by: no other file.

Uses: AccountStorage, AudioImportPicker, AvatarImage, BackendSettingsView, BuildStamp, CleanJobs, CleanLibrary, CleanSongs, CornersView, Covers, CreateService, CreateView, Design, Design.Space, DestructiveButton, EdgeGlassSections, ErrorNotice, FreezeLogSections, ImportLibrarySheet, InitialLetter, InitialPicture, Lantern, LanternShop, LastFMClient, LastFMSettings, LegalListView, LibraryState, ListActionSection, MapColorBy, ModSettings, ModulesScreen, MusicBackend, NetworkActivity, NetworkActivityView, NetworkLedger, NoteRingSections, OwnAvatar, PictureCardLook, RoadmapView, RowChevron, ScreenPictureSections, SearchService.Section, SessionPlaceFinder, SettingRow, SocialFriends, SocialFriends.Person, SocialSettingsSections, SpotifyClient, SpotifySettings, TrailRecorder, TrailingSwipeMarker.View, UnlockSheet

- `static let pages: [String: [String]]` (Views/Settings/BackendSettingsView.swift:540)
- `static func matches(_ query: String, page: String) -> Bool` (Views/Settings/BackendSettingsView.swift:554)

### SettingsSongRow (struct)

Declared: `Views/Settings/SettingRow.swift:20`; extended: `Views/Settings/SettingRow.swift:96`

Used by 5 files: `Debug/CornersView.swift` 2, `Views/Album/AlbumEditPanel.swift` 1, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/DirectoryListingView.swift` 1, `Views/Settings/TrimManagerView.swift` 1

Uses: ArtworkView, BoxRowPlace, Design, Design.Space, ModSettings, Palette, PictureCardLook, PictureFit, RowChevron, SettingRow, SettingsArtRow, TrailingSwipeMarker.View

- `let artwork: URL?` (Views/Settings/SettingRow.swift:21)
- `let title: String` (Views/Settings/SettingRow.swift:22)
- `let subtitle: String` (Views/Settings/SettingRow.swift:23)
- `let place: BoxRowPlace?` (Views/Settings/SettingRow.swift:24)
- `let trailing: Trailing` (Views/Settings/SettingRow.swift:25)
- `init(artwork: URL?, title: String, subtitle: String, place: BoxRowPlace? = .middle, trailing: () -> Trailing)` (Views/Settings/SettingRow.swift:27)
- `var body: some View` (Views/Settings/SettingRow.swift:35)
- `init(artwork: URL?, title: String, subtitle: String, place: BoxRowPlace? = .middle)` (Views/Settings/SettingRow.swift:97)

### TrimManagerView (struct)

Declared: `Views/Settings/TrimManagerView.swift:9`

Used by 1 files: `Views/Album/AlbumEditPanel.swift` 1

Uses: BoxRowPlace, Design, Design.List, Design.Space, LibraryState, ListActionSection, MediaItem, SearchService.Section, SettingsSongRow, SilenceScans, SilenceTrimmer, SilenceTrimmer.TrimResult, TrailingSwipeMarker.View

- `var scope: [String]?` (Views/Settings/TrimManagerView.swift:10)
- `var title` (Views/Settings/TrimManagerView.swift:11)
- `var body: some View` (Views/Settings/TrimManagerView.swift:83)

### TrimManagerView.TrimRowState (enum)

Declared: `Views/Settings/TrimManagerView.swift:33`

Used by: no other file.

Uses: BoxRowPlace, Design, Design.List, Design.Space, LibraryState, ListActionSection, MediaItem, SearchService.Section, SettingsSongRow, SilenceScans, SilenceTrimmer, SilenceTrimmer.TrimResult, TrailingSwipeMarker.View

Cases: analyzing, ready, trimming, trimmed, failed

### UnlockCompareView (struct)

Declared: `Views/Settings/UnlockSheet.swift:229`

Used by: no other file.

Uses: Design, Design.Space, Design.Unlock, FileDefaults, Haptics, HostedSheet, Lantern, Lantern.Offer, LanternAsk, LanternOfferText, LanternPlan, LanternShop, Notice, Palette, SelectionMark, SheetBottomStack, TrailingSwipeMarker.View, UnlockMoment, UnlockSheet, UnlockSheetKey

- `let column: String` (Views/Settings/UnlockSheet.swift:230)
- `var body: some View` (Views/Settings/UnlockSheet.swift:250)

### UnlockSheet (struct)

Declared: `Views/Settings/UnlockSheet.swift:7`

Used by 3 files: `Views/Create/CreateView.swift` 2, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: Design, Design.Space, Design.Unlock, FileDefaults, Haptics, HostedSheet, Lantern, Lantern.Offer, LanternAsk, LanternOfferText, LanternPlan, LanternShop, Notice, Palette, SelectionMark, SheetBottomStack, TrailingSwipeMarker.View, UnlockCompareView, UnlockMoment, UnlockSheetKey

- `static func show(_ moment: UnlockMoment)` (Views/Settings/UnlockSheet.swift:16)
- `var body: some View` (Views/Settings/UnlockSheet.swift:23)

### UnlockSheetKey (enum)

Declared: `Views/Settings/UnlockSheet.swift:3`

Used by: no other file.

Uses: Design, Design.Space, Design.Unlock, FileDefaults, Haptics, HostedSheet, Lantern, Lantern.Offer, LanternAsk, LanternOfferText, LanternPlan, LanternShop, Notice, Palette, SelectionMark, SheetBottomStack, TrailingSwipeMarker.View, UnlockCompareView, UnlockMoment, UnlockSheet

- `static let askedAfterSignUp` (Views/Settings/UnlockSheet.swift:4)

## Extensions here of types from elsewhere

### ModuleInfo (from Backend-Modules)

Extended in: `Views/Settings/ModulesView.swift:253`

- `var roles: [ModuleRole]` (Views/Settings/ModulesView.swift:255)

### ModuleRole (from Backend-Modules)

Extended in: `Views/Settings/ModulesView.swift:242`


### View (a system type)

Extended in: `Views/Settings/ModuleServersAsk.swift:3`, `Views/Settings/TrimManagerView.swift:369`

- `func moduleServersAsk() -> some View` (Views/Settings/ModuleServersAsk.swift:4)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### address (4 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:124`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:189`
- PlayedSource: `Core/Playback/PlayedSource.swift:14`
- WebImportSite: `Core/Import/LibraryImportFile.swift:19`

### art (4 types)

- GridTile: `Views/Shared/StatsLook.swift:161`
- PictureCard: `Views/Shared/ArtworkView.swift:71`
- SettingsArtRow: `Views/Settings/SettingRow.swift:56`
- SongCover.Shown: `Core/Artwork/SongCover.swift:11`

### artSide (2 types)

- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:45`
- SettingsArtRow: `Views/Settings/SettingRow.swift:52`

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:508`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:165`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:92`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:10`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### content (10 types)

- BackroomHostedView: `Views/MCUIHost/BackroomAccessories.swift:176`
- HistoryHash: `Backend/History/HistoryHash.swift:9`
- ListActionSection: `Views/Album/AlbumActionRow.swift:83`
- PictureCard: `Views/Shared/ArtworkView.swift:72`
- PictureColumnCard: `Views/Shared/ArtworkView.swift:89`
- SettingRow: `Views/Settings/SettingRow.swift:6`
- SheetBottomStack: `Views/Shared/SheetHeights.swift:72`
- SwipePager: `Views/Shared/SwipePager.swift:28`
- TileGridView: `Views/Shared/StatsLook.swift:147`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:141`

### download (6 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:271`, `Views/Settings/ExportifyImportView.swift:290`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:318`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- RoadPacks: `Backend/History/RoadPacks.swift:90`
- SongShown: `Core/SongState/SongState.swift:43`

### handle (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:116`
- CommentRow: `Core/Comments/CommentWire.swift:78`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:191`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:11`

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

### module (3 types)

- ModuleReviewSheet: `Views/Settings/ModuleReviewSheet.swift:4`
- NetworkLedger: `Core/History/NetworkLedger.swift:23`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:88`

### onFile (2 types)

- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:194`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:214`

### onLoaded (2 types)

- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:192`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:215`

### onStop (2 types)

- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:193`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:216`

### pages (3 types)

- ScreenFacts: `Debug/ScreenFacts.swift:8`
- SettingsSearch: `Views/Settings/BackendSettingsView.swift:540`
- SongPages: `Views/Shared/SongPages.swift:8`

### place (13 types)

- ArtistMenu.From: `Views/Library/LibraryPins.swift:163`
- HomeScrollFade: `Views/Library/LibraryView.swift:113`
- MapBubble: `Core/History/MapBubble.swift:33`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:20`
- SchoolPlace: `Core/Models/SchoolSearch.swift:5`
- SchoolSearch: `Core/Models/SchoolSearch.swift:19`
- SessionCalendar: `Core/History/ListeningSession.swift:231`
- SessionRecorder: `Backend/History/SessionRecorder.swift:106`
- SessionTracker: `Core/History/ListeningSession.swift:170`
- SettingsArtRow: `Views/Settings/SettingRow.swift:55`
- SettingsSongRow: `Views/Settings/SettingRow.swift:24`
- SongShown: `Core/SongState/SongState.swift:42`
- Toast: `Views/Shared/Toast.swift:63`

### roles (2 types)

- ModuleInfo: `Views/Settings/ModulesView.swift:255`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:69`

### scope (2 types)

- SearchView: `Views/Search/SearchView.swift:41`
- TrimManagerView: `Views/Settings/TrimManagerView.swift:10`

### show (6 types)

- HomeChrome: `Core/Library/HomePage.swift:97`
- LibraryChromeState: `Views/Library/LibraryView.swift:68`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:143`
- SongComments: `Views/NowPlaying/SongComments.swift:231`
- Toast: `Views/Shared/Toast.swift:31`, `Views/Shared/Toast.swift:35`
- UnlockSheet: `Views/Settings/UnlockSheet.swift:16`

### site (4 types)

- BackroomLink: `Core/Create/BackroomLink.swift:4`
- ExportifyImportSheet: `Views/Settings/ExportifyImportView.swift:5`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:190`
- WebViewHandle: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:6`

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

### trailing (8 types)

- BottomStack.Insets: `Core/Shared/BottomStack.swift:12`
- MessageBar: `Views/Shared/MessageBar.swift:7`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:21`
- PictureCard: `Views/Shared/ArtworkView.swift:69`
- SettingsArtRow: `Views/Settings/SettingRow.swift:57`
- SettingsSongRow: `Views/Settings/SettingRow.swift:25`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:61`
- StatsRow: `Views/Shared/StatsLook.swift:67`
