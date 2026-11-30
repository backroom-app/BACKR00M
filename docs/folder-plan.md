# Folder plan (Nov 30)

Moves made Nov 30. Goal and rules: `docs/briefs/organize-folders.md`.

## Summary

- 139 of the app's 317 Swift files move; 178 stay, plus one shader file moves with Now Playing. No file is renamed and no code changes.
- All paths below are inside `AppleMusicReplica/` unless they start with `scripts/` or `docs/`.
- Counted at commit 870cc2d2 plus the files other chats had not committed yet. Files added later are placed when the move is made.

## What exists now

| Folder | Swift files | Holds |
|---|---|---|
| (top) | 10 | app start, tab screen, debug hooks, colors, basic models, Now Playing backdrop data |
| Views | 86 | nearly every screen, all features mixed together |
| Views/MCUI | 62 | port of Apple's Now Playing (Now Playing chat) |
| Views/MCUIHost | 5 | connects that port to the app |
| Views/Settings | 8 | settings screens |
| Views/Settings/Chroma | 8 | literal port of Chroma's settings |
| Views/Social | 7 | Social screens |
| Vitrine | 3 (plus ObjC) | fullscreen lyrics port, Debug builds only |
| Backend (loose) | 6 | settings, app wiring, small helpers |
| Backend/Local | 36 | library, albums, downloads, duplicates, artwork, audio files, all mixed |
| Backend/Audio | 1 | lock screen lyrics |
| Backend/Artwork, Create, LastFM, Lyrics, Models, Modules, Playback, Search, State, Store, Support, Tracker | 83 | one area each |
| Resources, Assets.xcassets, Backroom.icon | 0 | shader data, pictures, app icon |

Outside the app folder: AppleMusicReplicaTests (flat), MenuLabUITests, Packages, Stubs, scripts, docs, supabase, website.

## New layout

```
AppleMusicReplica/
  App/  Debug/
  Views/    Library  Album  Artist  Trackers  NowPlaying  Lyrics  Search  Stats
            QueueTab  Create  Onboarding  Social  Settings  Shared
            MCUI  MCUIHost                                      (unchanged)
  Backend/  Library  Albums  Downloads  Duplicates  AudioFiles  Settings   (new)
            Artwork  Create  LastFM  Lyrics  Models  Modules  Playback
            Search  State  Store  Support  Tracker                         (as now)
  Vitrine/  Resources/  Assets.xcassets  Backroom.icon                     (unchanged)
```

`Backend/Local` and `Backend/Audio` disappear.

## Moves (old → new)

One group is one commit.

### App start (3)
```
BackroomApp.swift → App/BackroomApp.swift
ContentView.swift → App/ContentView.swift
BuildStamp.swift → App/BuildStamp.swift
```

### Debug tools (6)
```
LaunchHooks.swift → Debug/LaunchHooks.swift
Views/TouchLog.swift → Debug/TouchLog.swift
Views/FrameHitchMeter.swift → Debug/FrameHitchMeter.swift
Views/MenuHealth.swift → Debug/MenuHealth.swift
Views/MenuLabView.swift → Debug/MenuLabView.swift
Views/AlbumPageClosing.swift → Debug/AlbumPageClosing.swift
```

### Library (12)
```
Views/LibraryView.swift → Views/Library/LibraryView.swift
Views/LibraryHome.swift → Views/Library/LibraryHome.swift
Views/LibraryListsView.swift → Views/Library/LibraryListsView.swift
Views/LibraryAlbumOrdering.swift → Views/Library/LibraryAlbumOrdering.swift
Views/LibraryPins.swift → Views/Library/LibraryPins.swift
Views/LibraryJump.swift → Views/Library/LibraryJump.swift
Views/HomePage.swift → Views/Library/HomePage.swift
Views/FloatingCircle.swift → Views/Library/FloatingCircle.swift
Views/PageDotsPlacement.swift → Views/Library/PageDotsPlacement.swift
Views/FavoritesView.swift → Views/Library/FavoritesView.swift
Views/PlaylistsView.swift → Views/Library/PlaylistsView.swift
Views/OnlinePlaylistView.swift → Views/Library/OnlinePlaylistView.swift
```

### Album (12)
```
Views/AlbumDetailView.swift → Views/Album/AlbumDetailView.swift
Views/AlbumActionMenu.swift → Views/Album/AlbumActionMenu.swift
Views/AlbumActionRow.swift → Views/Album/AlbumActionRow.swift
Views/AlbumArtistsPopover.swift → Views/Album/AlbumArtistsPopover.swift
Views/AlbumEditPanel.swift → Views/Album/AlbumEditPanel.swift
Views/AlbumMergerView.swift → Views/Album/AlbumMergerView.swift
Views/AlbumPresentation.swift → Views/Album/AlbumPresentation.swift
Views/AlbumZoomPush.swift → Views/Album/AlbumZoomPush.swift
Views/LocalAlbumView.swift → Views/Album/LocalAlbumView.swift
Views/OnlineAlbumView.swift → Views/Album/OnlineAlbumView.swift
Views/TagEditorPopoverView.swift → Views/Album/TagEditorPopoverView.swift
Views/SongVideoSwitch.swift → Views/Album/SongVideoSwitch.swift
```

### Artist (5)
```
Views/OnlineArtistView.swift → Views/Artist/OnlineArtistView.swift
Views/LocalArtistSections.swift → Views/Artist/LocalArtistSections.swift
Views/AppleSeeAllViews.swift → Views/Artist/AppleSeeAllViews.swift
Views/ArtistPhotoView.swift → Views/Artist/ArtistPhotoView.swift
Views/ArtistSectionHeader.swift → Views/Artist/ArtistSectionHeader.swift
```

### Trackers (3)
```
Views/HomeExploreView.swift → Views/Trackers/HomeExploreView.swift
Views/ArtistCatalogView.swift → Views/Trackers/ArtistCatalogView.swift
Views/ArtistCatalogRegroup.swift → Views/Trackers/ArtistCatalogRegroup.swift
```

### Now Playing (17)
```
Views/NowPlayingView.swift → Views/NowPlaying/NowPlayingView.swift
Views/NowPlayingHost.swift → Views/NowPlaying/NowPlayingHost.swift
Views/NativeNowPlaying.swift → Views/NowPlaying/NativeNowPlaying.swift
Views/NativeMorphDriver.swift → Views/NowPlaying/NativeMorphDriver.swift
Views/PopupTransition.swift → Views/NowPlaying/PopupTransition.swift
Views/PopupBar.swift → Views/NowPlaying/PopupBar.swift
Views/LNPopupSkipInstaller.swift → Views/NowPlaying/LNPopupSkipInstaller.swift
Views/PlaybackMenuContent.swift → Views/NowPlaying/PlaybackMenuContent.swift
Views/QueueListView.swift → Views/NowPlaying/QueueListView.swift
Views/TrackInfoPopoverView.swift → Views/NowPlaying/TrackInfoPopoverView.swift
Views/NativeBackdrop.swift → Views/NowPlaying/NativeBackdrop.swift
Views/BackdropEngine.swift → Views/NowPlaying/BackdropEngine.swift
Views/PanacheDirect.swift → Views/NowPlaying/PanacheDirect.swift
BackdropLUT.swift → Views/NowPlaying/BackdropLUT.swift
BackdropBlurMask.swift → Views/NowPlaying/BackdropBlurMask.swift
ImpressionistPalette.swift → Views/NowPlaying/ImpressionistPalette.swift
Views/BackdropShaders.metal → Views/NowPlaying/BackdropShaders.metal
```

### Lyrics (1)
```
Views/LyricsPane.swift → Views/Lyrics/LyricsPane.swift
```

### Search (4)
```
Views/SearchView.swift → Views/Search/SearchView.swift
Views/SearchGlassModel.swift → Views/Search/SearchGlassModel.swift
Views/SearchSwipeModel.swift → Views/Search/SearchSwipeModel.swift
Views/PullDownToOpen.swift → Views/Search/PullDownToOpen.swift
```

### Stats (1)
```
Views/RadioView.swift → Views/Stats/RadioView.swift
```

### Queue tab (3)
```
Views/QueueTabView.swift → Views/QueueTab/QueueTabView.swift
Views/QueueFileRows.swift → Views/QueueTab/QueueFileRows.swift
Views/DuplicatesView.swift → Views/QueueTab/DuplicatesView.swift
```

### Create (2)
```
Views/CreateView.swift → Views/Create/CreateView.swift
Views/ReportSheet.swift → Views/Create/ReportSheet.swift
```

### Onboarding and tips (4)
```
Views/OnboardingView.swift → Views/Onboarding/OnboardingView.swift
Views/Tour.swift → Views/Onboarding/Tour.swift
Views/Tips.swift → Views/Onboarding/Tips.swift
Views/BarFollow.swift → Views/Onboarding/BarFollow.swift
```

### Settings (1)
```
Views/ModulesView.swift → Views/Settings/ModulesView.swift
```

### Shared pieces (21)
```
Theme.swift → Views/Shared/Theme.swift
Views/AnimatedCover.swift → Views/Shared/AnimatedCover.swift
Views/ArrowPopover.swift → Views/Shared/ArrowPopover.swift
Views/ArtworkView.swift → Views/Shared/ArtworkView.swift
Views/BottomStack.swift → Views/Shared/BottomStack.swift
Views/FavoriteSymbol.swift → Views/Shared/FavoriteSymbol.swift
Views/IconBox.swift → Views/Shared/IconBox.swift
Views/NativeDotsMenu.swift → Views/Shared/NativeDotsMenu.swift
Views/PageSwipeLanding.swift → Views/Shared/PageSwipeLanding.swift
Views/ShareKit.swift → Views/Shared/ShareKit.swift
Views/ShareText.swift → Views/Shared/ShareText.swift
Views/SheetHeights.swift → Views/Shared/SheetHeights.swift
Views/SongLength.swift → Views/Shared/SongLength.swift
Views/SongPages.swift → Views/Shared/SongPages.swift
Views/StatsLook.swift → Views/Shared/StatsLook.swift
Views/SwipeDeckCard.swift → Views/Shared/SwipeDeckCard.swift
Views/SwipePager.swift → Views/Shared/SwipePager.swift
Views/TabBarStripBlocker.swift → Views/Shared/TabBarStripBlocker.swift
Views/ToolbarChrome.swift → Views/Shared/ToolbarChrome.swift
Views/TrailingFade.swift → Views/Shared/TrailingFade.swift
Views/UniversalButton.swift → Views/Shared/UniversalButton.swift
```

### Backend: library (19)
```
Backend/Local/DatabaseStore.swift → Backend/Library/DatabaseStore.swift
Backend/Local/MediaLibrary.swift → Backend/Library/MediaLibrary.swift
Backend/Local/LibraryScanner.swift → Backend/Library/LibraryScanner.swift
Backend/Local/LibraryAlbumIndex.swift → Backend/Library/LibraryAlbumIndex.swift
Backend/Local/LocalSearchIndex.swift → Backend/Library/LocalSearchIndex.swift
Backend/Local/LibraryPinList.swift → Backend/Library/LibraryPinList.swift
Backend/Local/FavoritesFile.swift → Backend/Library/FavoritesFile.swift
Backend/Local/FavoritesStore.swift → Backend/Library/FavoritesStore.swift
Backend/Local/PlaylistStore.swift → Backend/Library/PlaylistStore.swift
Backend/Local/PlayHistoryStore.swift → Backend/Library/PlayHistoryStore.swift
Backend/Local/MusicFolderChange.swift → Backend/Library/MusicFolderChange.swift
Backend/Local/MusicFolderWatch.swift → Backend/Library/MusicFolderWatch.swift
Backend/Local/ScanQueue.swift → Backend/Library/ScanQueue.swift
Backend/Local/VersionedMemo.swift → Backend/Library/VersionedMemo.swift
Backend/Local/TagFold.swift → Backend/Library/TagFold.swift
Backend/Local/ArchiveTitle.swift → Backend/Library/ArchiveTitle.swift
Backend/Local/TrackOrder.swift → Backend/Library/TrackOrder.swift
Backend/Local/AlbumOrder.swift → Backend/Library/AlbumOrder.swift
Backend/Local/CoverColors.swift → Backend/Library/CoverColors.swift
```

### Backend: albums (4)
```
Backend/Local/AlbumVersions.swift → Backend/Albums/AlbumVersions.swift
Backend/Local/SoundMatch.swift → Backend/Albums/SoundMatch.swift
Backend/Local/AlbumMergeSuggestions.swift → Backend/Albums/AlbumMergeSuggestions.swift
Backend/Local/AlbumQuality.swift → Backend/Albums/AlbumQuality.swift
```

### Backend: downloads (4)
```
Backend/Local/AlbumDownloads.swift → Backend/Downloads/AlbumDownloads.swift
Backend/Local/AlbumDownloadSummary.swift → Backend/Downloads/AlbumDownloadSummary.swift
Backend/Local/AutoLibraryDownloader.swift → Backend/Downloads/AutoLibraryDownloader.swift
Backend/Local/DownloadReuse.swift → Backend/Downloads/DownloadReuse.swift
```

### Backend: duplicates (2)
```
Backend/Local/DuplicateFinder.swift → Backend/Duplicates/DuplicateFinder.swift
Backend/Local/DuplicateLibrary.swift → Backend/Duplicates/DuplicateLibrary.swift
```

### Backend: audio files (4)
```
Backend/Local/AudioFileFormat.swift → Backend/AudioFiles/AudioFileFormat.swift
Backend/Local/FLACTags.swift → Backend/AudioFiles/FLACTags.swift
Backend/Local/FramedAudioCut.swift → Backend/AudioFiles/FramedAudioCut.swift
Backend/Local/SilenceTrimmer.swift → Backend/AudioFiles/SilenceTrimmer.swift
```

### Backend: artwork (2)
```
Backend/Local/ArtworkStore.swift → Backend/Artwork/ArtworkStore.swift
Backend/Local/RegistryPrune.swift → Backend/Artwork/RegistryPrune.swift
```

### Backend: settings (2)
```
Backend/Local/FileDefaults.swift → Backend/Settings/FileDefaults.swift
Backend/ModSettings.swift → Backend/Settings/ModSettings.swift
```

### Backend: lyrics (1)
```
Backend/Audio/LyricLockScreenService.swift → Backend/Lyrics/LyricLockScreenService.swift
```

### Backend: loose files (7)
```
Models.swift → Backend/Models/Models.swift
PrivateSymbol.swift → Backend/Support/PrivateSymbol.swift
Backend/Hex.swift → Backend/Support/Hex.swift
Backend/WarningToast.swift → Backend/Support/WarningToast.swift
Backend/MusicBackend.swift → Backend/Playback/MusicBackend.swift
Backend/PlainReason.swift → Backend/Playback/PlainReason.swift
Backend/LRUCache.swift → Backend/Store/LRUCache.swift
```

## Staying where they are

Views/MCUI, Views/MCUIHost, Views/Settings (and Chroma), Views/Social, Vitrine, Resources, Assets.xcassets, Backroom.icon, PrivacyInfo.xcprivacy, and the files already in Backend/Artwork, Create, LastFM, Lyrics, Models, Modules, Playback, Search, State, Store, Support and Tracker. Tests stay flat.

## Questions

Each has the choice used if nobody says otherwise.

1. Apple's Now Playing port (Views/MCUI, MCUIHost): move under Views/NowPlaying? Default: stay (about 15 checks and the Now Playing chat point there).
2. Tracker pages: their own folder, or inside Artist? Default: own folder, Views/Trackers.
3. SocialFriends.swift (new, Social chat) sits in Backend/Create. New Backend/Social folder? Default: leave it.
4. Confusing file names: RadioView is Stats; HomeExploreView is the tracker artist list; QueueTabView (the tab) vs QueueListView (up next); AlbumPageClosing only holds a logging helper nothing calls. Default: no renames here.
5. Some files hold shared pieces besides their main job (AlbumActionRow, AlbumActionMenu). Default: no splitting; they go by main job.
6. Clutter at the top of the project, all saved in git and on the private GitHub project: 190 saved web-traffic files (one contains sign-in words such as token, cookie or password; not opened), 26 build marker files, old notes, and about 4,500 files under scripts/toolbar-video, mostly tool cache. Default: untouched; separate cleanup if the owner wants it.
7. About 60 handoff notes loose in docs/: move to docs/handoffs? Default: untouched.

## How the move is made

1. Work only in a separate copy: `git worktree add ../amr-folders -b folders`. The main folder is not touched.
2. First prove the untouched copy compiles. An earlier chat found a separate copy would not compile (missing LNPopupController header, `docs/HANDOFF-2026-11-29-social-rework.md`), and `scripts/app-typecheck.sh` uses one build folder for every copy.
3. One commit per group, each naming its files: `git mv`, update the paths that name those files, `xcodegen generate`, `./gate.sh`.
4. Merge only when the relay says "move" (every other chat committed and idle). Bring the branch up to date first, scan again for new files and new path references, and check nothing is left in an old folder.
5. In the main folder run `git status --short`; if any tracked source file is modified, stop and tell the relay.
6. `git merge --no-ff folders`, then `./gate.sh`. If anything breaks, revert the merge.

## What the move must update

- `.swiftlint.yml`: `one_library_publish` and `settings_in_settings_file` name Backend/Local; `one_success_haptic` and `one_sheet_footer` name Views/SheetHeights and Views/UniversalButton.
- A stale path can switch a rule or check off without any error, so each one with a changed path is shown to still catch a planted bad line.
- Files that newly fall under a folder rule (ModulesView in Settings; Hex, WarningToast, PrivateSymbol in Support; MusicBackend, PlainReason in Playback; Models in Models) have no violations today.
- Backend/Store is exempt from several checks, so only LRUCache.swift (used only by the Store) moves into it.
- `.swiftlint-baseline.json`, `scripts/one-work.baseline`, `scripts/toolbar-no-tint.baseline`, `scripts/lnpopup-allowed.txt`: old paths rewritten.
- Test scripts that get new paths count as changed tests: each move commit carries `Test-edit: file paths only`, or the gate rejects it.
- CLAUDE.md rule table: paths only.
- No change needed: `project.yml` takes the whole app folder, and the bridging header, Resources and Vitrine stay.

Files that name a moving path today (70):

- `.swiftlint-baseline.json`, `.swiftlint.yml`, `CLAUDE.md`
- scripts: album-snapshots/match_reference.py, album-snapshots/test_workflow.py, album-snapshots/workflow.py, artist-photo-one-path.sh, download-status-one-path.sh, favorite-symbol-one-path.sh, header-icon-glass-search-only.sh, header-trailing-icon-one-path.sh, home-grid-one-path.sh, home-page-by-name.sh, library-jump-one-path.sh, lnpopup-allowed.txt, mcui-strict-check.sh, mcui-typecheck.sh, np-host-fence.sh, one-local-id.sh, one-song-length.sh, one-state.sh, one-work.baseline, page-swipe-one-path.sh, private-symbols.sh, search-field-one-path.sh, search-glass-one-path.sh, search-one-row.sh, selection-one-path.sh, share-text-one-path.sh, tap-zone-one-path.sh, tile-grid-one-path.sh, toolbar-no-tint.baseline, toolbar-video/capture.py, top-bar-one-button.sh
- scripts/tests (`.test.sh`): album-order, archive-title, artist-photo-one-path, bar-follow, bottom-stack, catalog-identity, download-phase, download-reuse, downloaded-videos, duplicate-finder, duplicate-library, favorite-symbol, favorites-file, floating-circle, lead-credit, library-jump, library-pins, library-twin, mcui-add-to-playlist-sheet, meaning-pages, music-folder-change, one-local-id, one-song-length, page-dots, page-swipe-guard, page-swipe, pin-menu, registry-prune, search-glass, search-swipe, share-text, song-row-badge, tab-bar-follows-page, tile-grid-one-path, version-duplicates, versioned-memo
