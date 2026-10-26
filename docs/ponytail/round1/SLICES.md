# Ponytail audit round 1 — slices

Read-only audit of the live app sources. Vendored `Packages/LNPopupController`,
`ota/`, `re/`, `reverse/`, `scripts/`, build output and captured proxy dumps are
out of scope.

Skill fetched by URL on 2026-10-25:

- `skills/ponytail-audit/SKILL.md` → `docs/ponytail/PONYTAIL-AUDIT.md`
  sha256 `2b3223a02c386d1263e1b08343cb8eb3a53e444cdafb1d79e26c8ec2a8fcad28`
- `skills/ponytail/SKILL.md` → `docs/ponytail/PONYTAIL-SKILL.md`
  sha256 `9badd22a32e19cb884e46dfa8d3aae82bb81dfa5484105b8b4f0262df823a509`

Each worker reads every file listed for its slice, in full, then writes one
report in the audit skill's format to `docs/ponytail/round1/worker-N.md`.

| Worker | Area | Files |
|---|---|---|
| 1 | App shell, palette, build config | `AppleMusicReplicaApp.swift`, `ContentView.swift`, `Models.swift`, `PlaybackState.swift`, `Theme.swift`, `BackdropBlurMask.swift`, `BackdropLUT.swift`, `ImpressionistPalette.swift`, `project.yml`, `Info.plist`, `AppleMusicReplica.entitlements`, `AppleMusicReplica.xcodeproj/project.pbxproj` |
| 2 | Popup transition, morph, own sheet | `Views/PopupTransition.swift`, `Views/NativeMorphDriver.swift`, `Views/OwnSheet/*.swift` |
| 3 | Now playing, queue, playback menu | `Views/NowPlayingView.swift`, `Views/QueueListView.swift`, `Views/PlaybackMenuContent.swift` |
| 4 | Music views and album screens | `Views/MusicViews.swift`, `Views/AlbumDetailView.swift`, `Views/AlbumPresentation.swift` |
| 5 | Explore, online catalogs, library, playlists | `Views/HomeExploreView.swift`, `Views/OnlineAlbumView.swift`, `Views/OnlineArtistView.swift`, `Views/OnlinePlaylistView.swift`, `Views/AppleSeeAllViews.swift`, `Views/LibraryListsView.swift`, `Views/PlaylistsView.swift` |
| 6 | Placeholder views, modules, chrome, misc | `Views/PlaceholderViews.swift`, `Views/ModulesView.swift`, `Views/MenuLabView.swift`, `Views/ToolbarChrome.swift`, `Views/ArrowPopover.swift`, `Views/LNPopupSkipInstaller.swift`, `Views/PanacheDirect.swift` |
| 7 | Backdrop engine and shaders | `Views/BackdropEngine.swift`, `Views/BackdropShaders.metal` |
| 8 | Playback backend | `Backend/Playback/*.swift` |
| 9 | Database, scanner, media library | `Backend/Local/DatabaseStore.swift`, `Backend/Local/LibraryScanner.swift`, `Backend/Local/MediaLibrary.swift`, `Backend/Local/LocalSearchIndex.swift`, `Backend/Local/SilenceTrimmer.swift` |
| 10 | Local stores and backend root | `Backend/Local/ArtworkStore.swift`, `Backend/Local/FavoritesStore.swift`, `Backend/Local/PlayHistoryStore.swift`, `Backend/Local/PlaylistStore.swift`, `Backend/LRUCache.swift`, `Backend/ModSettings.swift`, `Backend/MusicBackend.swift` |
| 11 | Catalog search and ranking | `Backend/Search/CatalogProviders.swift`, `Backend/Search/CatalogMerge.swift`, `Backend/Search/ApplePlaylist.swift`, `Backend/Search/AppleStoreLookup.swift`, `Backend/Search/AppleSearchRanking.swift`, `Backend/Search/AppleSearchSuggestions.swift` |
| 12 | Search services and Spotify | `Backend/Search/SearchService.swift`, `Backend/Search/SearchProvider.swift`, `Backend/Search/PlaybackResolver.swift`, `Backend/Search/SpotifyClient.swift`, `Backend/Search/SpotifySettings.swift` |
| 13 | Lyrics | `Backend/Lyrics/LyricsService.swift`, `Backend/Lyrics/TTMLParser.swift`, `Backend/Audio/LyricLockScreenService.swift` |
| 14 | Artwork renderers | `Backend/Artwork/LyricVideoRenderer.swift`, `Backend/Artwork/LyricClipRenderer.swift`, `Backend/Artwork/AnimatedArtworkService.swift`, `Backend/Artwork/ArtworkCache.swift`, `Backend/Artwork/BakeSelfTest.swift` |
| 15 | LastFM, modules, bundled JS module | `Backend/LastFM/*.swift`, `Backend/Modules/*.swift`, `Resources/BundledModules/youtubeMusicDirect.js` |
| 16 | Vitrine (Swift and ObjC) | `Vitrine/*.swift`, `Vitrine/*.m`, `Vitrine/*.h` |
| 17 | LNPopupUI package | `Packages/LNPopupUI/Package.swift`, `Packages/LNPopupUI/Sources/LNPopupUI/**` |
| 18 | ArtistGridKit, tests, UI test | `Packages/ArtistGridKit/Sources/**`, `Packages/ArtistGridKit/Tests/**`, `AppleMusicReplicaTests/*.swift`, `MenuLabUITests/*.swift` |
| 19 | Persisted models | `Backend/Models/MusicModels.swift` |
