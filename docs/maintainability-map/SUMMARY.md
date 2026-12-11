# Backroom guard/logic-split map: SUMMARY (HEAD 47224973, read-only; inputs: all 9 maps present; gate list from input/all-steps.txt, 370 steps; no swiftc here, nothing compiled; [unverified] = from a map or from Swift knowledge, not checked here)

## 0. Spot-checks (21) and corrections
- .swiftlint-baseline.json has 162 entries (the swiftlint headline's 327 is wrong); no_raw_font_size is 15 (not 180); the other 13 per-rule counts match. Fixed in swiftlint.tsv.
- 61 custom rules confirmed.
- favorites-one-path, header-trailing-icon and header-icon-glass have 0 live hits; DELETE confirmed. mcui-single-types: PlayerStyle is nested (MCUINowPlayingViewModel.swift:386), so DELETE holds for top-level enums only.
- one-search-paint: buildRows has 1 declaration and 1 call, both in SearchService.swift; making it private works.
- CORRECTED private-symbols: privateSymbol already takes StaticString (PrivateSymbol.swift:3).
- CORRECTED lnpopup: the allow list has 8 files, not 3.
- CORRECTED one_tracker_row_filter: keeps() is in TrackerRules.swift and isLowQuality() in TrackerRules+Text.swift.
- Guard baselines match (one-state 0, toolbar-no-tint 13, release-nslog 3, one-start-path 7, social-look 13, sheet-heights 5): 97 entries in 20 files.
- search-swipe and bottom-stack are Foundation-only (confirms the 00 correction). Blocker imports confirmed: DotRing SwiftUI, SongLoudness Combine, PageSwipeLanding SwiftUI, pin-menu SwiftUI+AppKit, DuplicateLibrary AVFoundation, HistoryHash/Store CryptoKit, Locked os.
- find-friends-search has 2 asserts; LastFM is 3 NEAR files; views: 102 files / 624 .shared occurrences on 622 lines; BackroomTests 83 of 85 use @testable import; themeRed/storedAccent 0 hits.

## 1. Numbers
- Guards (101 steps): type_fix 74, NONE-TEXT 18, DELETE 9.
  - DELETE: mcui-parse, mcui-single-types, favorites-one-path, header-trailing-icon-one-path, header-icon-glass-search-only, action-pill-one-path (count half), design-map, shared-pieces-left, mcui-strict-check.
  - 12 type_fix rows say a lint or grep remains: np-host-fence, swipe-delete-destructive, delete-swipe-one-way, no-press-shrink, amr-env-debug-only, search-field, text-button-universal, sheet-heights, lantern, one-design-file, swiftlint, one-picture.
- SwiftLint (61 rules): type_fix 35, KEEP-LINT 26, NONE-TEXT 0.
  - Baseline 162: task_sleep 57, settings 26, font_size 15, raw_color 14, number_offset 11, delayed_call 9, cover_artist 8, force_cast 5, others 17. 82 of the 162 are under KEEP-LINT rules.
- Swift tests (134): Linux-ready 121, blocked 13.
  - Blockers by tests blocked: SwiftUI 6 (search-glass, page-swipe, meaning-pages, dot-ring, pin-menu, song-row-badge) > CryptoKit 4 (lyric-retry, lyric-late, saved-match, history-core) > Combine 3 (dead-link, real-playing-bars, duplicate-library) = os 3 (lyric-retry, lyric-late, saved-match, all also CryptoKit) > AVFoundation 2 (dead-link, duplicate-library) = AppKit 2 (test mains of pin-menu and song-row-badge).
  - Extra needs: python3 (2 tests), node (module-fetch-bridge), swift-crypto (lantern), helper guard scripts (5 tests).
  - 30 ready tests rewrite source; 65 tests also grep. BackroomTests has 83 XCTest files that run on an iOS host only.
- Grep tests (135): GUARD-TEST 68, SOURCE-TEXT 40 (205 asserts), MIXED 12 (69 asserts), TOOL-TEST 15.
- Imports (450 files / 109,758 lines): FOUNDATION 140 / 13,824; NEAR 31 / 6,006; UI 239 / 78,496; MEDIA 19 / 6,058; OTHER 21 / 5,374.

## 2. Guard families (S=1, M=2, L=4 units; ratio = rules per unit; the swiftlint umbrella row is left out)
- F, shadow as unavailable: 2 rules / 2 units = 1.00.
  - Rules: release-nslog, one_timing_log.
  - Design: #if !DEBUG @available(*, unavailable) func NSLog in the app module, plus an AppLog type over Logger.
  - Risk none. Whether shadowing works for methods and initializers is [unverified].
- A, access control in the blessed file: 22 rules / 26 units = 0.85, risk none.
  - Guards: one-search-paint, floating-row-one-layout, search-glass-one-path, one-sliding-title, song-menu-one-path, song-pages-one-path, tip-anchor-one-path, np-host-fence, one-toast.
  - Lint: one_mediaitem_copy, one_stream_check, one_cover_artist, one_tracker_row_filter, one_feature_credit_pattern, one_player_volume, one_library_publish, one_timeout_race, one_module_quality, one_module_rows, no_fixed_nonce, one_accent_name, no_hand_provider_list.
  - Design: raw members become private or fileprivate next to the one blessed entry point. Works only when the blessed code is in one file: true for buildRows, false for TrackerRules, others [unverified]. 15 baseline sites must migrate first.
- E, component owns the look: 28 rules / 47 units = 0.60. Risk low; high for text-button-universal, sheet-no-accent, one-picture.
  - 27 guards: delete-all-floating, swipe-delete-destructive, delete-swipe-one-way, no-press-shrink, settings-dropdown x2, preview-no-divider, home-grid, search-field, native-segmented, text-button-universal, sheet-no-accent, lone-button-section, button-outside-box, sheet-heights, search-one-row, list-action-row, popover-no-universal, toolbar-button-plain, top-bar-one-button, tile-grid, np-no-touch-trackers, one-picture, selection-border-only, toast-top-bar, social-look, one-file-picker. Lint: one_destructive_settings_button.
  - Design: components and builders (AppToolbar, AppSection(rows:), DeleteButton, appSheet) that take enums. Raw SwiftUI stays callable, so every row keeps a residual lint.
- C, module boundary: 20 rules / 35 units plus package setup = 0.57. Risk none; high for lnpopup.
  - Guards: download-status, one-store, one-file-store, tests-no-live-signin, one-state, one-work, one-keychain, lantern, lnpopup, amr-env-debug-only, mcui-no-raw-memory, mcui-unread-stops, private-symbols.
  - Lint: settings_in_settings_file, tracked_file_write, stable_saved_json, one_documents_folder, one_free_space_read, one_key_window, module_search_through_registry.
  - Design: Store, State, Keychain, Lantern, MCUI and Debug targets with internal mutators. A package dependency (LNPopup) can be fenced to one target; a system framework is importable anywhere on iOS [unverified].
- B, blessed constructor / newtype: 24 rules / 43 units = 0.56, risk none.
  - Guards: artist-credit-one-splitter, one-start-playback, one-playlist-diff, sealed-store, create-own-session, one-song-length, one-local-id, one-memo, one-start-path, no-secret-in-settings, artist-photo, db-flush-outside-lock, artwork-download.
  - Lint: one_track_order, one_shuffle_order, no_inline_regex_compile, one_search_address, cut_artist_only_for_matching, one_js_text_read, one_artwork_template, one_html_text, no_public_personal_log, one_range_header, no_leak_wording.
  - Design: a value type whose only init is the blessed function (SortedTracks, LocalSongID, VerifiedFileURL, PlayRequest, Secret<T>); consumers take that type. Full compile-time fix.
- D, closed design enums: 12 rules / 32 units = 0.38. Risk high for toolbar-no-tint and no_raw_font_size, medium for no_raw_color.
  - Guards: download-menu-symbol, selection-one-path, artist-play, hand-icons, top-bar-icons, menu-icons, artist-header, one-design-file, toolbar-no-tint, one-destructive-button. Lint: no_raw_font_size, no_raw_color.
  - Design: Icon enum generated from Assets, AppTextStyle, Spacing/Corner tokens, Palette split into accent and chrome. Raw APIs stay reachable. Baselines: 50 guard entries plus 29 lint entries.

## 3. Test families
- 32 tests a SwiftPM target absorbs as is: download-phase, downloaded-videos, download-reuse, track-downloader-file, registry-prune, album-order, module-moves, lyric-match, backroom-link, flac-cut-short, track-downloader-size, tracker-length, title-feature, artist-credits, safe-log, search-swipe, search-repeat, artist-page-kept, album-facts-kept, archive-title, favorite-symbol, music-folder-change, music-models, tracker-text, share-text, versioned-memo, clean-run, clean-words, clean-print, demucs-layout, duplicate-finder, picture-nest. Their hand-rolled mains must become XCTest or swift-testing cases.
- 59 tests: compile half absorbed as is; grep half dropped or retyped.
- 43 tests (30 rewrite source, 13 blocked) need a source change first:
  - Store.swift CryptoKit and Locked.swift os imports: 7 tests.
  - Move AlbumEditionKey out of LibraryAlbumIndex.swift: 4.
  - Move DatabaseStore.canonicalLocalPath and canonicalOverrideKey into a Foundation file: 4.
  - Move VersionDuplicates out of AlbumVersions.swift: 3.
  - Move the URLComponents extension out of SearchProvider.swift: 2. SheetFit out of SheetHeights.swift: 2.
  - MediaLibrary, AppleSearchSuggestions, LegalLine, ArtistSongIndex, LyricsService LRC, CatalogProviders, SearchService rows: 1-3 each.
  - Lantern clock injection and StoreKit split: 1.
  - PageSwipeLanding, DotRing and SearchGlassModel drop SwiftUI; SongLoudness drops Combine; DeadLinkRecovery and DuplicateLibrary drop AVFoundation: 9.
- Source-text grep tests: the 68 GUARD-TEST go with their guards. Of 52 SOURCE-TEXT/MIXED, by my read of the behavior_alternative column:
  - 19 replaced by a type: create-song-length, artwork-download-one-path, boot-time-reason, find-friends-search, add-to-playlist-one-path, settings-push, tab-bar-follows-page, mini-bar-menu, np-glass-buttons, sheet-button-glass, top-bar-icons, menu-icons, one-toast, create-backdrop, artist-hold-menu, artist-album-hold, hand-icons-one-path, social-look, song-menu-one-path.
  - 29 need a Foundation model plus a behavior test.
  - 4 have no replacement: np-close-window-watchers, artist-chips, album-description-see-through, lantern-key (needs codegen).
  - The 65 swiftc tests that also grep add about 400 asserts [unverified total]. The 15 TOOL-TEST stay.

## 4. Cheapest module boundary
- Today: no Package.swift; project.yml has one app target (iOS 26, Swift 6.0); TrackerKit is the only tested package.
- Same-path option: a root Package.swift target with path: Backroom and an explicit sources: list of FOUNDATION files, tested on Linux. The app compiles the same paths, so no moves and no public. 121 tests already dual-compile this way. It fails only on Linux, because macOS SwiftPM resolves SwiftUI [unverified].
- Import option: the app imports the package, so public is needed on every symbol views use (package access does not reach an Xcode app target) [unverified count]. This is the only option that gives internal fences for families A and C.
- Candidates: 140 FOUNDATION files. Only Backend/Models is 100% (3 files). Mostly FOUNDATION: History 12/15, Search 14/23, Library 15/25, Downloads 3/4, Albums 3/5, Clean 5/10, Support 9/17, Store 6/12, Views 35 files.
- 11 FOUNDATION files call non-Foundation singletons: AlbumVersions, AlbumDownloads, SongCopies, SessionRecorder, MusicFolderWatch, ModuleRoles, AppleSearchSuggestions, ArtistPhotos, CatalogProviders, Lantern+Device, LocalArtistSections. Type references from these files into UI files were not checked [unverified].
- Remaining blockers by files: Combine 18 > os 9 = TrackerKit 9 > CryptoKit 6 (swift-crypto works on Linux) > Observation 4 > Security 2 = JavaScriptCore 2 > StoreKit 1 = Network 1. MEDIA files stay in the app. CGFloat exists in Linux Foundation.
- Views: 622 .shared lines in 102 of 179 files; 0 injection; 32 model classes in view files; one reducer (LibraryState.apply, 16 view call sites, init(writer:)).

## 5. Open questions
1. Same-path (Linux-only enforcement, no public) or import (internal fences, needs public)? Evidence: no Package.swift; 121 tests already dual-compile.
2. Can system frameworks be fenced per target on iOS? one-keychain, lantern, tip-anchor and one-work assume so [unverified].
3. Accept SwiftLint as the residual for families D and E plus the 26 KEEP-LINT rules? 82 of the 162 baseline entries are under KEEP-LINT.
4. Extend shadowing to Task.sleep (57), asyncAfter (9), Timer (5), Image(systemName:)? [unverified]
5. Migrate baselines (97 guard entries, 162 lint entries, 8 LNPopup files) before typing, or let typing force it? Largest: one-design-file 35, social-look 13.
6. Where does UI state end and testable state start (CGFloat and Animation machines in SearchView, RadioView, artist catalogs)? SearchSwipeModel is the precedent.
7. Protocol or closure-struct injection for singletons? LibraryState(writer:) is the only precedent; 622 sites.
8. Should MCUI (62 files, 25,718 lines) get its own target? app-typecheck downgrades MCUI errors to warnings.
9. Convert the 134 hand-rolled mains to swift-testing, and what happens to the 83 iOS-host BackroomTests?