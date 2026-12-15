# Owner requests: done or not (checked against claude/build-dec14 dc5c742e)

Totals: DONE 140 · PARTIAL 123 · NOT DONE 116 · PHONE (judge on phone) 122 · OBSOLETE 20 · not a code request 23 · of 544

## 1. Now Playing, lyrics, queue, backend
Code checked: branch claude/build-dec14 at dc5c742e. List: origin/claude/wizardly-allen-z1pay2:docs/owner-requests/check-1.txt (102 lines). Read-only; nothing changed or pushed. The lines were checked by a subagent; I have not re-verified its file:line evidence.

1 | Inbox/Social up-down swipe feels like left/right | PHONE: Social uses the shared SwipePager on the vertical axis (Views/Social/SocialView.swift:33; Views/Shared/SwipePager.swift:18). Feel not judgeable from code.
2 | Loading ring spins 3D like a corn wheel | PHONE: Core/Shared/LoadingRing.swift:54-62 (transform on time/date); Views/Shared/LoadingRingView.swift:3. Look is for the phone.
3 | Ad revenue to streaming provider, simple API | NOT DONE: grep ads/advert/revenue in Backroom and supabase finds nothing relevant (only money_ledger migration, unrelated).
4 | Answer "Pro." for clean-song feature | DONE: CleanAccess gated by Lantern.allows(.extras) at Backend/Clean/CleanLibrary.swift:96-102.
5 | Apply shared clean map only for same recording (length + duplicate checker) | PARTIAL: server find_clean_maps matches title and length tolerance (supabase/tests/clean_maps.sql:79-83); app never calls it (no find_clean_maps in Backroom); SongCopies used only locally (CleanPipeline.swift:134).
6 | Shazam-like: identify song first, then place fades | NOT DONE: grep Shazam, fingerprint, identif in Backroom Swift finds no identification path.
7 | Clean maps go live | PARTIAL: supabase/migrations/20261208120000_clean_maps.sql exists; TODO.md says not applied; app has no client. Live state not checkable from repo.
8 | Comments never tied to local file or provider | NOT DONE: no comments tables in supabase/migrations; SongComments.swift:124 uses in-memory samples only.
9 | Comments carry optional start_ms/end_ms, advisory | NOT DONE: grep start_ms, end_ms finds nothing; only one optional time value (SongComments.swift:180).
10 | Cost controls (batching, first 20-30, cursor paging, caching) | NOT DONE: no backend or cursor code for comments; grep cursor finds only FramedAudioCut.swift.
11 | Versions share discussion, not timestamps | PARTIAL: SongComment has optional version and time (SongComments.swift:10-11); no discussion backend.
12 | Share only the clean map, not the song | NOT DONE: no upload or download of maps in Backroom (grep submit_clean_map, find_clean_maps empty); CleanPipeline works locally.
13 | Curator-only merge, reversible audit | NOT DONE: no merge, curator or audit code (grep merge in comments/supabase; no migration).
14 | Jev gets context; user text untrusted | NOT DONE: grep Jev finds nothing.
15 | Lazy post creation, DB uniqueness for source IDs | NOT DONE: no songs, recordings or discussions migration in supabase/migrations.
16 | Let people stream with ads | NOT DONE: no ad code (grep ads, advert, revenue in Backroom).
17 | Moderation examples | NOT DONE: grep moderat in Backroom and supabase finds nothing.
18 | Moderation order; publish vs reward separate | NOT DONE: no moderation or reward code (grep moderat, reward).
19 | No duplicate audio copies of same quality/length | PARTIAL: DuplicateFinder (Core/Duplicates/DuplicateFinder.swift) and SongCopies (Backend/Duplicates/SongCopies.swift:4); no universal song-duplicate handling.
20 | Another app has a 100 MB AI model (reference) | NOT DONE: reference note, no code asked; app model is Resources/VocalSplit.mlpackage (53 MB per TODO.md).
21 | One universal discussion per song, permanent song ID | NOT DONE: no discussion or recording model; BackroomLink (Core/Create/BackroomLink.swift) keys only on Apple catalog number.
22 | Rename keeps comments; join without playable copy | NOT DONE: no song-to-comment association or file rename hook in code.
23 | Server-side rules (RLS, timestamp checks, one reaction per type) | NOT DONE: no comments schema or policies in supabase/migrations.
24 | Comment tables (songs, recordings, comment_reactions, ...) | NOT DONE: none of those tables in supabase/migrations (grep create table for song, recording, comment).
25 | Where to source audio for an ad-supported plan | NOT DONE: a question, no code.
26 | Clean filter censors strictest word list | PARTIAL: Core/Clean/WorkSafeWords.swift:3-47 holds a word list; strictness and coverage not verifiable from code.
27 | Use Demucs (HTDemucs) to separate vocals | DONE: Backend/Clean/CleanAudio.swift:161-187 (VocalSplitter, DemucsLayout); Resources/VocalSplit.mlpackage. Model name not confirmed as HTDemucs.
28 | Owner OK to apply migrations 20261208100000 and 20261208110000 | PARTIAL: both files exist (supabase/migrations/20261208100000_my_storage.sql, 20261208110000_profile_photos.sql); app calls my_storage (Backend/Create/CreateService.swift:684). Live apply unverified.
29 | No second source of truth for songs, playlists, queues, stats | PARTIAL: library writes funnel through LibraryState.apply (Backend/State/LibraryState.swift:186); listening stats not checked for duplicates.
30 | Do not duplicate audio files for history versions | DONE: no copy calls in Backend/History or OfflineDownloadManager (grep copyItem, copy(to:) empty); history stores references.
31 | Do not re-serialize whole library on one change | PARTIAL: incremental LibraryState.apply exists; whole-library rewrite paths (DatabaseStore) not ruled out.
32 | Do not rebuild history or load all at launch | PARTIAL: month files load on demand (Backend/History/LibraryLedger.swift:88 hasLoaded); TODO.md says Play History loads in background; full launch path not traced.
33 | No replaced persistence, no unneeded third-party deps | DONE: Package.swift has only swift-crypto; project.yml:14 packages are existing ones; no new persistence library.
34 | Playback checkpoints not every fraction of a second | DONE: SessionRecorder.checkpoint called only on pause/play and queue changes (PlaybackCoordinator.swift:253, 937).
35 | Split history into small files | DONE: month-based library history (Backend/History/LibraryLedger.swift:31,41); HistoryChunks per store (Backend/History/HistoryStore.swift:42-46).
36 | Indexed history, not thousands of files | PARTIAL: ledger keeps an operation index (LibraryLedger.swift:41-77); chunk file count not measured.
37 | History durable across restarts and crashes | DONE: writes via SavedFile/SavedFolder with .atomic (Backend/SavedData/AppDataRegistry.swift:174, 232); HistoryChunks persist per update (Backend/History/HistoryChunks.swift:41-92).
38 | Measure real storage before retention decisions | NOT DONE: no measurement code or script found for history storage.
39 | Sync-ready model (stable IDs, schema versions) | PARTIAL: stable operation IDs (LibraryLedger.swift:31-41); schema version only on session file (Backend/History/SessionRecorder.swift:13).
40 | Divergent revisions held; no conflict popover | DONE: revision chunks keep revisions (HistoryStore.swift:43-44); grep conflict in Views finds no popover.
41 | Indexing, pagination, lazy loading for history | PARTIAL: Library Changes pages 50 (Views/History/LibraryChangesView.swift:7-10, 84); lazy month load (LibraryLedger.swift:88); other history views not checked.
42 | Cache and state handling and threads are the real problem | PARTIAL: cache in Backend/Store (Cache.swift, StoreAdopt.swift, StoreDisk.swift); threads in Backend/Work (Work.swift, Waits.swift, Locked.swift); TODO.md still counts 3 old-style places.
43 | Three files: cache, threads, metadata | PARTIAL: cache (3 files) and threads (3 files) exist; no single metadata file (grep SongDisplay, SongMetadata, SongFacts, SongState, SongStatus finds nothing).
44 | Make everything an API, backend separate from UI | PARTIAL: docs/API.md lists backend APIs; views still call singletons directly. Not complete.
45 | Strict split: views show state, logic in Foundation-only types with Linux tests | PARTIAL: Backroom/Core has 0 files importing SwiftUI, UIKit, Combine or AVFoundation; views still hold logic (e.g. Views/Lyrics/LyricsPane.swift:126).
46 | App feels disconnected | PHONE: a judgment about overall app feel.
47 | One shared way to display song metadata and state on every screen | NOT DONE: grep SongDisplay, SongMetadata, SongFacts, SongState, SongStatus in Backroom finds nothing.
48 | Wikipedia module: artist images, artist and album descriptions | PARTIAL: built in, not as a module (none in Backend/Modules). Backend/Search/ArtistPhotos.swift:159-164 and DescriptionLookup.swift cover descriptions and photos.
49 | Lyrics keep original words while cleaning | PHONE: CleanPipeline.swift:104,199 reads lyrics for planning only; display of original lyrics on the clean copy not traced.
50 | Time-synced lyrics from another source, legally | PARTIAL: clean planning uses synced lyrics (CleanPipeline.swift:199); sources are LRC files and modules (Core/Lyrics/LRCParser.swift). No license check in code.
51 | Attached-lyrics box placeholder "Paste lyrics" | NOT DONE: Views/Lyrics/AttachLyricsSheet.swift:42-44 TextEditor has no placeholder; grep "Paste lyrics" finds nothing.
52 | Lyric timing offset buttons glass like attached lyrics | NOT DONE: Views/Lyrics/LyricsPopovers.swift:134 uses PopoverStepButtonStyle (flat fill, Views/Shared/ArrowPopover.swift:26-36); attached lyrics use .glassPill (AttachLyricsSheet.swift:49-62).
53 | Stale lyrics after playing SS | PHONE: cause not traceable from code; lyrics load keyed per track (Views/Lyrics/LyricsPane.swift, LyricsService.adoptCandidate).
54 | Favorite button moves into attached lyrics toolbar | NOT DONE: star still in LyricsPane (LyricsPane.swift:99, 169-184); AttachLyricsSheet.swift toolbar has only Cancel (127-128).
55 | Reload lyrics: X when none found, check when found, crossfade back | NOT DONE: LyricsPane.swift:150-163 reload only dims (.opacity 0.4); grep xmark or checkmark in Views/Lyrics finds nothing.
56 | Remove Cancel on attached lyrics screen | NOT DONE: Views/Lyrics/AttachLyricsSheet.swift:127-128 still has Cancel.
57 | Comments button next to Lyrics and Queue | PARTIAL: comments pane opened from count button in title row (NowPlayingView.swift:639-640, showPane(.comments)); gated by SongComments.enabled (Debug only).
58 | Draft Now Playing comments UI for owner review first | PHONE: a Debug-built draft exists (Views/NowPlaying/SongComments.swift, SongCommentsViews.swift); owner review is a process step.
59 | Busy songs: clusters, top per cluster, load near playback | PARTIAL: time clustering with top per cluster (SongComments.swift:208-227); samples only, no load near playback.
60 | Comments screen: V1-V3 chips, sort, rows, Attach timestamp composer | PARTIAL: chips (SongComments.swift:77), sort Top/Newest/Friends/Timeline (SongComments.swift:35-45); composer reads "Attach the current time" (SongCommentsViews.swift:381), not "Attach timestamp · V2 · 1:24".
61 | Default feed shows all versions | DONE: SongComments.swift:99 shows all when filter is nil.
62 | One level of reply nesting; deeper reply names user | DONE: reply indent SongCommentsViews.swift:436-438; mention of replied user SongComments.swift:174.
63 | Four buttons with comment count | PARTIAL: count button in title row (NowPlayingView.swift:639-640); no four-button row found.
64 | Like counts: heart with count | DONE: heart with count SongCommentsViews.swift:101-106.
65 | Hide volume and buttons; comments from arrow popover; 3 buttons | PARTIAL: showsComments passed to waveform (NowPlayingView.swift:1122); hide behaviour and popover not confirmed; 3-button layout not found.
66 | Dots-only option deleted | OBSOLETE: line 68 chooses the waveform-arrow option and states no dots.
67 | Plain bar option deleted | OBSOLETE: line 68 chose the waveform-arrow option.
68 | Waveform arrow popover above waveform, no dots | OBSOLETE: line 74 moves the comment under the waveform.
69 | Volume and buttons hide while comments open | PARTIAL: showsComments and commentsArtLift (NowPlayingView.swift:125-127, 1122); runtime hide not verified.
70 | Comment count in title row | DONE: SongCommentCountButton in title row (NowPlayingView.swift:639-640).
71 | Popover must not overlap or push other UI | PHONE: layout check only on phone.
72 | Show popular moments only when they exist | DONE: SongComments.swift:226-227 uses popular only if any.
73 | Option A above waveform rejected | OBSOLETE: line 74 chooses option B (under waveform).
74 | Under waveform, taller waveform, iMessage bubble | PARTIAL: bubble with tail in SongCommentsViews.swift:39-63, 85-120; taller waveform not found in comment code.
75 | Sort not purely by likes | DONE: score mixes likes, replies, friend boost, freshness (SongComments.swift:21).
76 | Tap timestamp seeks; never replaces queue | PARTIAL: onSeek (SongCommentsViews.swift:482); the switch-recording prompt is missing (filter mismatch only at SongComments.swift:155-156).
77 | Comments stay mounted when swiping recordings | NOT DONE: grep recording in SongComments*.swift finds nothing; no recording swipe.
78 | General, version and timestamped comments in one discussion | PARTIAL: one model with optional version and time (SongComments.swift:10-11); no backend.
79 | Waveform markers, subtle preview when reached | PARTIAL: current moment lookup (SongComments.swift:131-135, moments at 81); preview display not verified.
80 | Album art corner radius matches older build | PHONE: corner rules in Core/Shared/Picture.swift; visual match needs the phone.
81 | Make Clean stops immediately | PHONE: menu at NowPlayingView.swift:403; gating in Backend/Clean/CleanJobs.swift:53. Cause not traced.
82 | Song pauses by itself at start | PHONE: Backend/Playback/PlaybackCoordinator.swift; cause not identified in code.
83 | Playing song gets paused by the app | PHONE: no cause found by code; check PlaybackCoordinator.swift pause paths on phone.
84 | Tapping Play re-pauses a song | PHONE: setPlaying at PlaybackCoordinator.swift:937; behaviour needs the phone.
85 | Settings explicit/clean toggle uses the Now Playing control | PARTIAL: Settings has only "Clean Explicit Songs Ahead" (Views/Settings/BackendSettingsView.swift:181), a different feature.
86 | Artist name in lyrics or queue header opens menu | PARTIAL: queue artist uses TileLabel tapMenu (Views/NowPlaying/QueueListView.swift:105); lyrics header not found.
87 | Waveform press makes bars taller, not wider | PHONE: Views/MCUI/MCUIWaveform.swift (pressed state); look needs the phone.
88 | Add-to-library label should read "add to library" | OBSOLETE: line 94 renames it to add to playlist.
89 | Lock-screen play/pause reliable; favorite on lock screen | PARTIAL: lock-screen favorite exists (Backend/Playback/PlaybackCoordinator.swift:1513-1516 likeCommand); play/pause reliability is PHONE.
90 | Speed marks toggle in progress bar | NOT DONE: grep speed in Views/NowPlaying/NowPlayingProgressBars.swift finds nothing; no speed-mark code.
91 | Comment bar matches Messages bar | DONE: comments use shared MessageBar (Views/NowPlaying/SongCommentsViews.swift:328; Views/Shared/MessageBar.swift).
92 | Speed and sleep off by default, behind a new setting | DONE: ModSettings.swift:150 default false; Toggle "Speed and Sleep Timer" in BackendSettingsView.swift:134; hidden at PlaybackMenuContent.swift:296.
93 | 3-dot Add grayed out; remove duplicate Add to Playlist | PARTIAL: one "Add" entry in menu strip (PlaybackMenuContent.swift:133-135); grayed-out cause not found; PHONE for the look.
94 | Add to library becomes add to playlist | PARTIAL: menu entry titled "Add" calls AddToPlaylist.present (PlaybackMenuContent.swift:133-135, 282); label is not "Add to Playlist".
95 | Reuse same album art, no placeholder flash | PHONE: AppleBackdropView.swift:187-190 reuses matching covers; flash needs the phone.
96 | Top padding too big in Now Playing and Lyrics/Queue | PHONE: layout judged on phone.
97 | Song title jumps right when playing or loading | PHONE: layout judged on phone.
98 | Comment-to-favorite spacing matches favorite-to-3-dot | PHONE: spacing judged on phone.
99 | Queue keeps light recently-played list and History shortcut | PARTIAL: Recent section exists (Views/QueueTab/QueueTabView.swift:140-143); no History shortcut found (grep history in QueueTabView.swift empty).
100 | History page buttons in Queue cut off | PHONE: layout judged on phone.
101 | Remove captured network traffic from repo | PARTIAL: no captured-traffic file found by name in tracked files (git ls-files, excluding .tdd); git history and account sign-outs not checked.
102 | Comment bubble two-line layout B | PHONE: bubble layout in SongCommentsViews.swift:85-120; look judged on phone.

Counts: DONE 16 | PARTIAL 35 | NOT DONE 27 | PHONE 19 | OBSOLETE 5 | Total 102 (matches the 102 list lines).

## 2. Library, album, artist, import, create
Code: branch claude/build-dec14 at dc5c742e (read-only, nothing changed or pushed). List: claude/wizardly-allen-z1pay2 docs/owner-requests/check-2.txt, 111 lines, in order.

1 DONE | Keep carousel for album action buttons | AlbumDetailView.swift:307-349 docked shuffle/edit/download
2 OBSOLETE | Side header while scrolling; regular/deluxe swipe off on scroll down | side header deleted by 5 and 6; swipe-off part DONE: AlbumDetailView.swift:493-496 pagerGate closes past 40 pt
3 DONE | Wheel buttons fly into shared top-bar pill | AlbumDetailView.swift:307-349 sharedBackgroundVisibility; AlbumDockPath.swift
4 DONE | Wheel buttons actually move place to place | AlbumDetailView.swift:430-460 flightLive/wheelDocked; AlbumDockPath.point/glass
5 DONE | Scrolled-away header and side header+play deleted | no side or scroll header in AlbumDetailView
6 DONE | Carousel buttons move into toolbar on scroll | AlbumDetailView.swift:307-349, 440/448
7 PARTIAL | Explain the "+" in album view | AlbumDetailView.swift:368-369 plus button, label "Add to Library" (accessibility only); no visible explanation found
8 PHONE | Album art two corner sizes | Picture corners; AlbumSongRow.swift:78 Picture.corner(40); look on phone
9 PHONE | Song Info opened for album not in library | LocalAlbumView.swift:346-349 takes the track from the album's own tracks; cause not proven
10 PHONE | Song Info quarter popover and freeze | LocalAlbumView.swift:523-525 fittedSheetHeights; freeze not proven
11 PHONE | Album pages keep opening fast | speed, phone
12 DONE | Album description lookup runs as designed | AlbumDetailView.swift:645-646 DescriptionLookup.album (not for playlists), shown 617-619
13 PHONE | More Chaos description, animated tall cover | lookup runs (645-646), tall cover loads (251-252, 887); cause unknown
14 NOT DONE | Don't scrape Apple's background when web module enabled | no web-module check in AlbumBackdrop.swift or AlbumDetailView; owner wording unclear
15 PARTIAL | Animated full-screen covers in album view with fade | tall cover loads in album view (AlbumDetailView.swift:251-252, 887); no fade found
16 DONE | Swipe left queues, right deletes songs, everywhere | ToolbarChrome.swift:31-51 songSwipeActions (trailing add, leading delete); AlbumDetailView.swift:1533; no direct swipeActions outside ToolbarChrome

17 DONE | Year index on the right | LocalArtistCatalogView.swift:217-249 ArtistYearIndex, used 417-418
18 DONE | Opens on All, tabs stay | LocalArtistCatalogView.swift:273 default .all; pages 297
19 DONE | Tabs Albums, Singles &amp; EPs, Compilations, Features | LocalArtistCatalogView.swift:347-353
20 DONE | No + after the tabs | no plus in the page list; one New Group TopBarButton at :462
21 DONE | Tabs layout with different tabs | as 19 (custom groups added after)
22 DONE | Drop Side Projects tab | no "Side Projects" anywhere
23 PHONE | Downloaded album shows twice (deluxe and non-deluxe) | AlbumEditions grouping exists; artist-page duplication not traced
24 PHONE | Deluxe and non-deluxe listed even when none exists | as 23; phone
25 DONE | Wikipedia at bottom, only if wanted | OnlineArtistView.swift:970-971 bio inside About (expands on tap)

26 NOT DONE | New Drop button centered horizontally | UniversalButton.swift:164-173: button sits beside a full-width Color.clear spacer, so it stays left
27 NOT DONE | Account popover compact, Import Audio at bottom | CreateView.swift:411-416 account button is a menu (email, photo, sign out, delete); no popover; no Import Audio in Create
28 PHONE | Popover must not break when toolbar resizes | no popover exists to test; phone

29 NOT DONE | Carousel and Share button in toolbar | CreateView.swift:532-537 AlbumDetailView with editCart .drop; toolbar has Upload and Edit only, no Share
30 NOT DONE | Edit does more than rename | CreateView.swift:537 onEdit only opens the Rename alert
31 NOT DONE | Own drop opens with carousel | AlbumEditPieces.swift:19-20 drop starts on edit side; AlbumDetailView.swift:307-321 shows Upload and Edit
32 NOT DONE | Share opens Files; should share | AlbumDetailView.swift:311 square.and.arrow.up button calls pickFiles (CreateView.swift:537 onUpload)
33 NOT DONE | Share wired to upload tracks | same as 32

34 NOT DONE | Same recording MP3/FLAC, renamed file keeps link, alias spellings, same-named songs apart | no fingerprint or timeline matching in Backend/Import or Core/Import; ImportMatch (LibraryImportFile.swift:320-326) compares title and artist only
35 PARTIAL | Edge cases: verse/feature separate, clean vs explicit, slowed/pitched derived, remixes, silence offset | version words in Core/Search/CatalogIdentity.swift; clean vs explicit exists; no slowed/sped-up/pitched or timeline offset
36 NOT DONE | Trimmed sessions, whole-session links, unknown recording, community post | none of these in code
37 PARTIAL | Matching hierarchy, seven steps in order | ImportMatch.best (LibraryImportFile.swift:320-326) is step 5 only (title and artist); no steps 1-4, 6, 7
38 NOT DONE | "Community match found" sheet only when reviewing | no "Community match", "Link Recording" or "None of these match" in Backroom
39 NOT DONE | Tracker and provider IDs namespaced by source | no source-prefixed ID scheme found
40 PHONE | Import Audio file button delay | LibraryView.swift:256, 408 AudioImportPicker; TODO says fixed in d80603f6; phone
41 DONE | Settings Import Audio becomes two buttons, right imports library | BackendSettingsView.swift:62 floatingUniversalButton("Import Audio", and: "Import Library")
42 NOT DONE | Start with Tune My Music | no TMM connection; only a CSV reader in LibraryImportFile.swift
43 NOT DONE | $2 pay-once import charge | no purchase or charge code in Settings import views or Backend/Import (searched charge, purchase, StoreKit)
44 PARTIAL | No pasted CSV for Spotify and TMM; connect via API | Spotify web-session read (ImportLibraryView.swift:85, SpotifySession.swift); CSV still offered (ImportLibraryView.swift:100); TMM none
45 PARTIAL | Spotify 500-track cap, within ToS | SpotifySession.swift:5-6 pageCap 60, playlistCap 300 (caps in code); no ToS-safe answer found
46 PHONE | Import fast | SpotifySession pages read in sequence; speed on phone
47 PARTIAL | Tap Spotify, log in on its site, done (no dev app) | ImportLibraryView.swift:85, 110-111 web sign-in sheet; login-to-done flow unverified
48 NOT DONE | Is cookie-based login OK on App Store (question) | no code decides it
49 NOT DONE | Don't automate service websites unofficially; keep official | code does the opposite: Backend/Import/WebSessionImport/ reads logged-in sessions of Spotify, Tidal, Deezer, YouTube Music, SoundCloud
50 PARTIAL | Log in, all data loads with no manual steps; explain how it works | WebSession readers load lists after sign-in; Exportify and CSV steps stay manual; no explanation text found
51 PARTIAL | Login for Spotify, SoundCloud, Tidal, Deezer; no Amazon | sessions exist for all four (WebSessionImport/); Amazon still listed at LibraryImportFile.swift:66
52 NOT DONE | Find open-source on-device tool | research task, no code
53 NOT DONE | App Store risk, secure handling | judgment, no code
54 NOT DONE | Exportify-style scraper in an updatable module | Exportify flow is app code (Views/Settings/ExportifyImportView.swift); no module in ModuleRegistry
55 PARTIAL | Automate Exportify site, show in app UI | ImportLibraryView.swift:89, 113-115 "Use Exportify" opens ExportifyImportSheet in-app; automation steps unverified
56 PARTIAL | YouTube Music without Takeout or Google Cloud | WebSessionImport/YouTubeMusicSession.swift reads without Takeout; "Choose Export File" still offered (ImportLibraryView.swift:100)

57 OBSOLETE | See-all button for old pins | replaced by 6 (context menu)
58 DONE | Import Audio button below empty message | LibraryView.swift:405-412
59 DONE | Text-and-button layout; see-all slot becomes make-playlist | LibraryView.swift:405-422 New Playlist
60 DONE | Message and shuffle-style buttons (Import Audio, New Playlist) | LibraryView.swift:405-422 (three buttons now, Import Library per 39)
61 OBSOLETE | New Playlist square tile not wanted | reversed by 60; no tile in code
62 DONE | Old pins as "History" in context menu | LibraryPins.swift:102 Label("Pin History")
63 PHONE | Pinned items show playing bars instead of song number, with test | AlbumSongRow.swift:278 equalizer bars exist; pin use and test not checked
64 DONE | Pinned: first tap plays, second opens; no play button | LibraryHome.swift:352-358 tapped(); caveat: checks global now-playing, not this pin
65 PHONE | First tap plays, no bars on the cover | LibraryHome.swift:345-350 still derives playing state for the tile; phone
66 PHONE | Full-detail rows: length trailing next to status | phone
67 PHONE | Full-detail rows also for playlists; art only in playlists | phone
68 PHONE | Library home A not see-through | phone
69 PHONE | Library home shelves not cut off so soon | phone
70 DONE | "Heading and link" pins option deleted | no such entry in LibraryPins/LibraryHome
71 NOT DONE | Album Edit button in album context menu | AlbumActionMenu.swift:260-300 LocalAlbumMenu has Play, Play Next, Shuffle, Add to Playlist; no Edit
72 OBSOLETE | Empty Library looks cluttered | replaced by the simplified state (60)
73 DONE | Empty-Library text says swipe down opens Search | LibraryView.swift:402
74 DONE | Import Audio opens file picker on empty Library | LibraryView.swift:256, 371, 408 AudioImportPicker
75 DONE | Pulling down in Library opens Search | LibraryView.swift:360 pullDownToOpen → openSearch (375)
76 PHONE | Bottom row above tab bar when music bar hidden | UniversalButton.swift:188-232 FloatingBottomRow on BottomStack; phone
77 NOT DONE | Two empty-Library buttons red | they use .buttonStyle(.universal); accent is blue (Theme.swift:4, 0x285FF4); red is DestructiveButton
78 DONE | Dedicated playlist history screen | Views/History/PlaylistHistoryView.swift (from PlaylistsView.swift:179)
79 PHONE | Drag reorder records only final position | reorder via LibraryState.swift:392 reorderPlaylist; per-step vs final not traced
80 PARTIAL | 30 added = one revision; five moved = one op | move takes several IDs (PlaylistStore.swift:84, LibraryState.swift:179); add-30 path not traced
81 DONE | Auto-record meaningful playlist changes | HistoryStore.swift:225 records delete, remove, move, reorder, restore, rename
82 DONE | No empty Connections or Collaboration sections | none found
83 PARTIAL | Undo only for reliable reversals | HistoryStore.swift:389-413 undo; reliability limits not verified
84 DONE | Move A→B atomic; undo restores both | PlaylistStore.swift:84 move; HistoryStore.swift:411 undo applies a target list
85 PARTIAL | Named snapshots reference an existing revision | "Name This Version…" PlaylistHistoryView.swift:83-92, 249-258; reference vs copy not verified
86 DONE | No Commit, Checkout, Rebase or Merge Request buttons | none in Backroom (one comment at UpNextList.swift:135)
87 PARTIAL | Open/scroll/search/sort/play create no revision | history records only operation kinds (HistoryStore.swift:225); exclusions not traced
88 DONE | Restore creates a new revision | .restore kind (HistoryStore.swift:225); "Restore This Version" PlaylistHistoryView.swift:334
89 PHONE | Several fields in one sheet = one action | not traced
90 PARTIAL | Light Undo, no confirmation alerts | undo toasts HistoryPieces.swift:62; "Delete Playlist?" alert remains (PlaylistsView.swift:189)
91 OBSOLETE | Add-a-playlist button opens half-screen popover | reversed by 97 (+ makes a new playlist)
92 PARTIAL | Unavailable recordings kept as unavailable entries | "Unavailable" row PlaylistHistoryView.swift:219-220; preservation in old versions not traced
93 PARTIAL | Open old version, inspect, play, restore, recover single songs | inspect and restore present (PlaylistHistoryView.swift:334); play-old and recover-single-song not found
94 PHONE | Add to Playlist opens half-screen, not pop-up | AddToPlaylist.present one presenter per TODO; phone
95 DONE | Import-library option in empty Library | LibraryView.swift:414
96 PARTIAL | 1 or 4 covers also animated (Favorites/playlist) | PlaylistsView.swift:322 animatedCover per tile; mosaic animation not traced
97 DONE | Playlist "+" creates new playlist; Favorites default | PlaylistsView.swift:47 AddToPlaylist.presentNew(); Favorites tile PlaylistsView.swift:75-77
98 PHONE | "It's only a year icon in library" | unclear note; owner to say what it means
99 PARTIAL | Favorites in Library animated cover also when opened | PlaylistsView.swift:75 opens FavoritesView; its cover not traced

100 DONE | Liquid glass half-width floating button | UniversalButton.swift:164-174 floatingHalfUniversalButton (centering is 26)

101 NOT DONE | Not focusing on launch screen | scope note; no launch-screen code
102 NOT DONE | Onboarding explains use (out of agent scope) | scope note; no code
103 NOT DONE | High school picker needs real search | Views/Social/SocialSettings.swift:83-84 Picker over SocialSample.schools (fixed list), no search

104 PHONE | Genre cards 3 across; keyboard behavior on scroll and pull | SearchView.swift:324 genre cards; keyboard behavior not traced; phone
105 DONE | Show cards before typing | SearchView.swift:324 and 196 genreCards from SearchGenres.peek
106 DONE | Can't swipe down to open search | LibraryView.swift:360 pullDownToOpen (Library); phone check
107 DONE | Opaque circle behind rotating loader removed | LoadingRingView.swift:25-40 draws only the rings
108 PHONE | Edit button above everything in search | phone

109 DONE | Trackers 3x3 grid like Library, synced | HomeExploreView.swift:93 TileGridView; TileGrid.side (148) shared with Library
110 DONE | Search bar pinned while scrolling | HomeExploreView.swift:55 searchable, navigationBarDrawer always
111 PHONE | Tracker text centered when scrolling like Queue | phone

COUNTS: DONE 38 · PARTIAL 20 · NOT DONE 24 · PHONE 24 · OBSOLETE 5 · total 111
NEXT (me): nothing; read-only job finished.
NEED (user): nothing from the owner for this check. The phone checks (PHONE lines) need one install from the IPA job.

## 3. History, stats, map, recap, watermark
Code: branch claude/build-dec14 (dc5c742e), read-only (extracted to a scratch copy). List: docs/owner-requests/check-3.txt on claude/wizardly-allen-z1pay2 (120 lines, numbered in order below). Most Recap and History items are judged on the phone too, and the whole Recap reveal screen is #if DEBUG with sample data (Views/Social/SocialRecapReveal.swift:1, SocialInbox.swift:83).

HISTORY (2026-12-10 to 12-15)
1 PARTIAL | session saves ID, times, origin, queue, order, position, shuffle, repeat, parent | ListeningSession fields Core/History/ListeningSession.swift:29-49; no group info, transitions or inserted recommendations
2 PARTIAL | explicit erase respected, no new records keep erased info | eraseSessions/eraseLibraryHistory/erasePlaylistHistory Backend/History/HistoryStore.swift:477,497,581; no check that new records skip erased data
3 PARTIAL | ancestry text "Continued from X." / "Continued twice." / "View original session." | Core/History/HistoryText.swift:58-64 says "Resumed from ..."; no "Continued"/"View original"; related rows Views/History/SessionDetailView.swift:134-158
4 DONE | automatic descriptions from operation data | Core/History/OperationText.swift:29,53 ("Added N songs to X")
5 PARTIAL | calendar/graph scroll sync with a visible-box check | jumpTo + proxy.scrollTo Views/History/HistorySessionPlays.swift; no visible-box check; calendar view gone
6 DONE | chronological main view, no Git-style tree | SessionsHeader list Views/History/HistorySessionPlays.swift; ancestry only in SessionDetailView
7 DONE | content hash = membership, order-free | Backend/History/HistoryHash.swift:12-14 (sorted keys, sha256)
8 DONE | sequence hash = exact order | HistoryHash.swift:16-18 (unsorted)
9 DONE | no AI processing | no AI/network calls in Backend/History, Core/History, Views/History
10 DONE | no replacement backend | History is local files (HistoryStore, SavedFile)
11 PARTIAL | each change records op ID, type, time, affected IDs, before/after, related ops, revision, device, actor | Core/History/HistoryModels.swift:61-82 has id, operation, at, playlistID, parent, counts; no device/actor
12 DONE | restoring A creates linked continuation C, B stays | Backend/History/SessionRecorder.swift:158-172 (checkpoint, continueFrom with parent)
13 DONE | sessions grouped by playback and inactivity, short pauses don't split | Core/History/ListeningSession.swift:101 (30 min idleGap), :126-127
14 PARTIAL | group sessions restore locally, no reconnect | no group session code exists; nothing reconnects
15 DONE | identical playlist content does not imply same ownership | playlistID stored per revision, HistoryModels.swift:61-62
16 DONE | historical undo adds a new operation | HistoryStore.swift:389 undo(operationID); not tested against later unrelated edits
17 DONE | history stays understandable after rename/removal | revision headers keep name and oldName, HistoryModels.swift:68,80
18 DONE | do not build AutoMix (none exists) | no AutoMix code found
19 DONE | if AutoMix exists, keep transitions (not applicable: no AutoMix) | no AutoMix code found
20 DONE | implement everything locally, no external APIs | History uses local files only
21 PARTIAL | non-destructive restore, atomic changes, recoverable failures | restore checkpoints first (SessionRecorder.swift:158); atomicity and failure recovery not evidenced
22 DONE | no arbitrary history expiration | no age-based deletion in Backend/History
23 DONE | no cross-user similarity, Bloom filters | none found
24 DONE | playlist content change keeps permanent identity | HistoryModels.swift:61-62 (UUID playlistID)
25 PARTIAL | one shared engine for library, playlist and session history | library and playlist share HistoryStore; sessions use SessionRecorder/SessionIndex with separate persistence
26 PARTIAL | restoring must not rerun the recommender | no recommender in code; inserted recommendations not recorded
27 DONE | restored shuffled session keeps its real order, no new shuffle | SessionRecorder.swift:52 (listOrder), :188 (resume with listOrder, shuffled)
28 DONE | restore auto-saves the current session | SessionRecorder.swift:158-172 (checkpoint, store.saveActive)
29 DONE | standard, deterministic hashing | HistoryHash.swift (Hashing.sha256)
30 DONE | duplicate entries handled in hash | HistoryHash.digest counts and includes each key
31 DONE | session grouping centralized and testable | Core/History/ListeningSession.swift, PlaySessions.swift; Tests/BackroomCoreTests/HistorySessionsTests.swift
32 DONE | abandoned session stays available | checkpoint saves it, SessionRecorder.swift:158
33 PHONE | Apple-Music-style look, not developer software | Views/History/*
34 PHONE | mockup phone-sized and contained | no mockup in code (Views/History/*)
35 PHONE | reversible edits vs permanent deletion; wording on deleted audio | Views/History/*
36 PHONE | sessions list back to its earlier style (12-11) | Views/History/SessionsHeader.swift, owner's old look not in code
37 NOT DONE | cover art animated in History (12-15) | Views/History/HistoryPieces.swift:11 uses plain ArtworkView; no animated path in Views/History
38 PHONE | no padding above the session date header (12-15) | Views/History/SessionDetailView.swift:165-170
39 PHONE | songs in one session: gap half the gap between sessions (12-15) | sessionGap 10 at HistorySessionPlays.swift:91; row gap in HistorySongSection.swift; actual px unverified
40 PHONE | song gap matches "Yesterday" to first session gap (12-15) | HistorySessionPlays.swift:83-91
41 NOT DONE | graph scrolls with the list (12-15) | graph sits above the ScrollView in the same VStack, Views/Stats/RadioView.swift ~202-209
42 NOT DONE | no toggle button for the graph (12-15) | RadioView.swift:47 TopBarButton "Show Chart"/"Hide Chart"
STATS (2026-12-07 to 12-15)
43 DONE | Library Changes readable ops grouped by day | OperationText.swift:29; LibraryChangesView.swift:33,68 day sections
44 PARTIAL | sessions have three modes: list (default), calendar, graph | list and graph exist; calendar view removed (no calendar UI in Views/History)
45 NOT DONE | calendar shows days with listening, DST handling | no calendar view
46 PARTIAL | do not render hundreds of changed songs at once | LibraryChangesView.swift:136-137 caps covers only
47 DONE | filter sessions by artist; sort recent / oldest / most listening | HistorySessionPlays.swift:33-35; Core/History/PlaySessions.swift:14-17
48 DONE | group sessions by date and time period | Core/History/ListeningSession.swift:254-260; HistoryText.day headers
49 NOT DONE | History screen titled History with Sessions / Library Changes segmented sections | Library Changes is a separate page from a Stats top-bar button (RadioView.swift:49; LibraryChangesView.swift:90)
50 PARTIAL | one control per operation, no per-operation buttons | operation rows in LibraryChangesView; button count judged on phone
51 PARTIAL | operation details, old/new, undo or restore; large changes summarized and expandable | PlaylistHistoryView.swift:329-334 (restore), HistoryStore.swift:389 (undo); expansion not found
52 PHONE | restoring an old session does not count its songs as newly played | SessionRecorder.swift:188 calls player.resume; play counting needs a device check
53 PARTIAL | session detail: date/time, duration, songs, queue, remaining, artists, origin, original/continuations, restore | SessionDetailView.swift:104-168 covers most; saved queue and remaining not confirmed
54 PARTIAL | session row: title or description, date, artwork, count, duration, continuation note, quick play | artwork HistorySessionPlays.swift:11; continuation note :126-127; title is not the date (see 66)
55 PHONE | no sixth top-level tab, History entry in Stats | Views/Stats/RadioView.swift:49,244-250; tab count on phone
56 PARTIAL | everything opens on a separate screen, not side by side | graph shows inline on the Stats page (RadioView.swift:204-206)
57 DONE | graph lets you select a range to see its sessions | StatsGraphView onHold to HistoryJump (RadioView.swift:206), HistorySessionPlays.swift:3-14 and jumpTo
58 DONE | unavailable songs stay visible and greyed out | HistoryPieces.swift:15,30
59 DONE | clear restore action on a session | SessionDetailView.swift:205-208 (resume)
60 NOT DONE | remove the Stats toolbar toggle (12-11) | RadioView.swift:47
61 PARTIAL | hovering the graph jumps to that point in history (12-11) | hold, not hover: RadioView.swift:206
62 PHONE | Stats page dots not so round (12-11) | Views/Stats/StatsPageDots.swift
63 PHONE | 2x vertical spacing between sessions (12-14) | sessionGap 10 vs historyRowGap 11 (Design.swift:594,603); ratio judged on phone
64 DONE | chart not always visible (12-14) | RadioView.swift:65 graphShown = false
65 DONE | session image = most-played album (12-14) | Core/History/PlaySessions.swift:108-118, used at HistorySessionPlays.swift:11
66 NOT DONE | session title = date, not album name (12-14) | Core/History/ListeningSession.swift:242-246 uses origin name or period name
67 DONE | location consent prompt the second time Stats opens (12-14) | RadioView.swift:183 with Backend/Settings/ModSettings.swift statsOpened()
68 NOT DONE | "Scrobbles" becomes "Listens" (12-15) | RadioView.swift:449 still says "Scrobbles"
69 PHONE | bigger stat numbers, reusing an existing number style (12-15) | StatNumberRow in Views/Shared/StatsLook.swift:23
70 PARTIAL | no switcher in Stats, swipe between Artists/Albums/Songs (12-07) | swipe pages exist; List/Grid segmented Picker stays at RadioView.swift:336-341
71 PARTIAL | graph button without duplicate text; hold on graph shows arrow card (12-07) | label "Show Chart" RadioView.swift:47; hold card via onHold :206
72 OBSOLETE | overview B: toolbar toggle opens graph (12-07) | reversed by 12-11 "remove stats toggle in toolbar"
MAP (2026-12-14): no map code exists (no MapKit, no road/speed-limit/region/VPN code in Backroom/, Packages/)
73 NOT DONE | album art floats on the path with glass arrow, at center
74 NOT DONE | album art size scales with zoom; fades without room
75 NOT DONE | path color by artist or album, in Settings
76 NOT DONE | default path color source = artist
77 NOT DONE | default range past month; range arrow (all time, past year), not Pro
78 NOT DONE | download region data in advance (e.g. Georgia)
79 NOT DONE | keep downloaded data, disconnect listening sends after a long pause
80 PARTIAL | ask before sending location to Apple for a better estimate | consent exists for Stats place names (RadioView.swift:183, PlaceLookup); not for a map
81 NOT DONE | overlapping paths: floating glass bar with timeline scrubber
82 NOT DONE | path color from album-view blur; day color from most-listened artist or album
83 NOT DONE | show a mockup of the map screen
84 NOT DONE | speed-limit data works outside the US and not broken by VPN
85 NOT DONE | speed-limit: download a whole region (e.g. Florida), no per-road requests
86 NOT DONE | speed-limit downloads in background with a Settings line (requests, file size)
87 NOT DONE | progress bar ends at right now
88 NOT DONE | VPN-caused locations (e.g. Norway) not shown, privacy kept
89 NOT DONE | toolbar map button opens full-screen map with glass UI, a path per day
90 NOT DONE | defined behavior when leaving a downloaded region
91 NOT DONE | ask whether someone else can host the speed-limit packs (question, no code)
RECAP (2026-12-14, code in Views/Social/SocialRecapReveal.swift and Core/Stats/WeeklyRecapCard.swift)
92 DONE | 4th and 5th runner-ups in a VStack | SocialRecapReveal.swift:147-152
93 PARTIAL | card before a full week: "X more days until weekly recap" | text in WeeklyRecapCard.swift:17-19; not shown on the recap screen
94 NOT DONE | when ready, screen dims with recap button focused | no dim or focus code in SocialRecapReveal.swift
95 PARTIAL | locked state: gray background, "?" placeholder | "?" title :94 only; background is album gradient :37-45, not gray
96 NOT DONE | no hint of top album before opening | background gradient from recap.song.colors :40 and blurred cover show before reveal
97 PHONE | remove date text | SocialRecapReveal.swift:98
98 PARTIAL | notifications cloud synced | past recaps only, CreateService.swift:732-740, PastRecapSync.swift
99 DONE | past recaps kept in notification history, uncensored | Backend/Support/WeeklyRecapNotifier.swift:5-13; Views/Social/SocialInbox.swift:41 "Past Recaps"
100 PARTIAL | push notification when ready, app writes text | local notice only (WeeklyRecapNotifier, WeeklyRecapCard.swift:9); no push
101 DONE | remove dots | SocialRecapReveal.swift:20-21 (no dots; SwipePager.swift:23 default off)
102 DONE | album-view gradient background | SocialRecapReveal.swift:37-45
103 PARTIAL | share button uses share icon like the universal button | icon SocialRecapReveal.swift:58; uses .glassPill (:60), not .universal
104 DONE | swipe arrow below Share, replaces "Tap for your top tracks" | chevron.up after ShareLink :57-67; old text absent
105 DONE | TikTok-style vertical paging, forward and back | SwipePager axis .vertical, SocialRecapReveal.swift:21
106 DONE | top artists: border only around the number | medal strokeBorder on badge only, SocialRecapReveal.swift:180-190
107 PARTIAL | TDD tests for the recap | Tests/BackroomCoreTests/WeeklyRecapCardTests.swift and WeeklyRecapNoticeTests.swift cover Core only; no view test
108 PHONE | X becomes back; dismiss like album view | SocialInbox.swift:19 zoom.open; no X in SocialRecapReveal.swift
RECAP (2026-12-15)
109 NOT DONE | "night owl" 62% line: see-through like album-view track numbers | no .seeThrough in SocialRecapReveal.swift (:162-163 use Palette.secondaryText)
110 NOT DONE | album of the week not tilted | SocialRecapReveal.swift:91 rotationEffect(-3 when landed)
111 NOT DONE | arrow indicator above Share; Share stops jumping when arrow disappears | arrow below Share, shown only after reveal (:57-67)
112 NOT DONE | liquid glass on night-owl item reacts to touch | glassEffect(.regular) without .interactive(), SocialRecapReveal.swift:168
113 PARTIAL | runner-ups 4-5 in song-list proportions, name left aligned, dividers | VStack and left-aligned rows :147-160; no dividers, not the song-list layout
114 NOT DONE | stat text see-through like album view, not flat gray | Palette.secondaryText at :116, :140, :152, :163, :196
115 PHONE | "Your album of the week" size matches the app | SocialRecapReveal.swift:85-87 (.headline)
116 NOT DONE | no placeholder album art on the recap screen | recap is SocialSample.recap (SocialInbox.swift:83), album colors drive background
117 NOT DONE | year/week tags same text style | "Your week" labels use Palette.secondaryText, SocialRecapReveal.swift:116,140
WATERMARK (2026-12-14, 12-15)
118 PARTIAL | watermark under the Dynamic Island reads "BACKROOM" in caps | Views/Shared/BackroomWatermark.swift:5-7 text caps; overlay at Views/App ContentView.swift:212; spelling and placement need phone check
119 NOT DONE | watermark in IBM Mono | .caption2 system font; no IBM Plex or IBM Mono in code
120 NOT DONE | watermark only appears when a screenshot is taken | always shown (opacity 0.35); no screenshot observer in code

COUNTS: DONE 39 | PARTIAL 28 | NOT DONE 37 | PHONE 15 | OBSOLETE 1 | total 120

NEXT (me): nothing further unless you want the same check on another list.
NEED (user): nothing.

## 4. Social, inbox, profile, settings
Source: origin/claude/wizardly-allen-z1pay2:docs/owner-requests/check-4.txt (80 lines). Code: origin/claude/build-dec14 (dc5c742e), paths under Backroom/. Read only.
Totals: DONE 33, PARTIAL 9, NOT DONE 9, PHONE 27, OBSOLETE 2 (80).

1 | NOT DONE | Inbox: group comment replies/mentions/reactions so no 200 alerts | No grouping code; only WeeklyRecapNotifier local notice. "group"/"coalesc" hits are ArtistCatalogRegroup only.
2 | PHONE | Exit "Your Week" stays in Inbox | Recap opens via zoom.open in Views/Social/SocialInbox.swift:15-24; exit landing needs a phone check.
3 | PHONE | Inbox to Library and back stays on Inbox | Views/Social/SocialView.swift:33 SwipePager(axis: .vertical); home pager is separate.
4 | DONE | Messages 2x gap between opposing senders | Core/Shared/ChatGap.swift:3-7; Views/Social/SocialChatPage.swift:73.
5 | DONE | Long-press a song in messages | Views/Social/SocialChatPage.swift:144, 149 (.songMenu).
6 | DONE | Now Playing comment bar matches Messages bar | Views/NowPlaying/SongCommentsViews.swift:328 and SocialChatPage.swift:118 both use MessageBar.
7 | DONE | Last message to music bar gap = music bar to tab bar | SocialChatPage.swift:89 floatingRowBelowContent (same modifier as Import Audio, Views/Shared/UniversalButton.swift:183). Measured gap: PHONE.
8 | DONE | Own bubbles use app accent | SocialChatPage.swift:157 background ModSettings.accent when fromMe.
9 | PARTIAL | Local history private by default; revision IDs, no hash as access proof | Backend/History uses UUID revision IDs (HistoryStore.swift:343). No publishing path exists. No privacy-default code found.
10 | PARTIAL | Friend's favorite plays instantly | Views/Social/SocialProfile.swift:462-466 tap calls SocialPlay.play; warm on appear at :477. Tap falls back to a lookup when not ready (Views/Social/SocialSample.swift:89-95). Feel: PHONE.
11 | DONE | Auto pfp 25% darker | Core/Shared/InitialLetter.swift:4 darken 0.25; Views/Shared/AvatarImage.swift:38 black overlay.
12 | DONE | Messages to profile uses album-view animation | Views/Social/SocialChatPage.swift:105 opensProfileWithZoom (AlbumZoomGrid).
13 | DONE | Pfp opens full profile slide-over, shared code | SocialProfile.swift:100-102 socialZoomAnchor/opensProfileWithZoom; Views/Social/SocialZoom.swift. Note: whole file is #if DEBUG.
14 | PHONE | Tap pfp in someone's profile expands to Now Playing art size | SocialProfile.swift:66 opensPicture; SocialPictureOpen.swift grows with a spring. Size vs NP art not checked.
15 | DONE | Toolbar pfp is a circle (only exception) | fit: .topBar at SocialChatPage.swift:33, 36 and SocialProfile.swift:99.
16 | DONE | Opening/closing profiles uses library-to-album animation | SocialChatPage.swift:105, SocialProfile.swift:102 (same zoom as 12). Feel: PHONE.
17 | PARTIAL | Any image press uses that animation and a slide-over | opensPicture is used only at SocialProfile.swift:66 (someone's profile picture). Other images not wired.
18 | NOT DONE | Profile gradients use Apple system colors | Views/Social/SocialSample.swift:168-225 custom hex (0xB5683A, 0x4B6EAF...); InitialPicture fill person.color.gradient at SocialProfileCode.swift:92.
19 | PARTIAL | Settings home keeps its layout (search + groups), account card on top only | Account card at top: Views/Settings/BackendSettingsView.swift:32. No search field found on Settings home (no .searchable in Views/Settings home).
20 | DONE | Account card: name, username line, storage line | BackendSettingsView.swift:349-407 SettingsAccountCard; storage text "X GB of Y GB used" at Backend/Create/CreateService.swift:673 (owner's wording "0.4 of 1 GBs" not matched exactly; format: PHONE).
21 | DONE | Toggles stay toggles, no context menus in Settings | No contextMenu in Views/Settings.
22 | DONE | Accent color customizable | BackendSettingsView.swift:195 ColorPicker("Accent Color"); Backend/Settings/ModSettings.swift:128.
23 | NOT DONE | Spotify sign-in hidden unless owner set it up, with reason | BackendSettingsView.swift:292-315 Spotify section and Connect button always shown; footer at :315 only explains.
24 | DONE | Settings opens full-screen push, not half popover | Views/Library/LibraryView.swift:301 navigationDestination BackendSettingsView. Freeze gone: PHONE.
25 | PHONE | Opening Debug crashes app | No crash fix found by search; needs phone log.
26 | PARTIAL | Settings toggle to choose explicit vs clean songs | Only "Clean Explicit Songs Ahead" at BackendSettingsView.swift:181, inside #if DEBUG. It is not an explicit/clean choice.
27 | DONE | Links and QR codes on social profiles (non-Supabase parts) | Views/Social/SocialProfileCode.swift; BackroomLink (Core). Supabase parts later per TODO.
28 | NOT DONE | Idempotency key so double tap or drop creates no duplicates | No idempotency key in Social or comment posting (grep hits are animation code only).
29 | PARTIAL | Comment cases: username change, deleted placeholder, edited mark, timestamp check | "Comment deleted" placeholder at Views/NowPlaying/SongCommentsViews.swift:407-408. No edited mark, username update or timestamp check found. Sample data only.
30 | NOT DONE | Comment cases: block both ways, unfollow, report to queue + local hide, suspended users, no-account read-only | No block, unfollow, moderation or suspension code in Views/Social or Views/NowPlaying.
31 | DONE | Discord preview: add more text | website/functions/lib/song-preview.js:1, 32 description = facts + "Play it in Backroom..." text.
32 | DONE | Discord preview: no person's name | song-preview.js uses track title, artist facts and a fixed about line; no user name.
33 | PHONE | Discord preview like iMessage with big art, description so the link is not overshadowed | website/functions/s/[id].js:19-22 sets description and og:image. Look: PHONE.
34 | PHONE | Discord preview: remove redundant double labels | website/functions/s/[id].js:18 title "&lt;song&gt; - Backroom" plus description. Judge on phone.
35 | PARTIAL | Send songs to friends; recipient gets Backroom song link with refinable embed | Send exists (SongShareSheet.swift:136 SongOutbox.send) but in memory only, no backend. Link + embed exist (s/ link, song-preview.js).
36 | OBSOLETE | Link preview A (cover only) approved | Reversed by items 31-34 and 37 (add text, do not shrink B).
37 | PHONE | Link preview B card not smaller | Card size in website/functions/s/[id].js and s.html. Not measured.
38 | NOT DONE | Private listening sessions do not publish listening activity | SocialGhost default is off (Views/Social/SocialProfile.swift:275-299), so listening is shared by default; no private-session mode found.
39 | DONE | Profile code A: hold the link for a Safari-style menu | Views/Social/SocialProfileCode.swift:204-207 contextMenu (Open Link, Copy Link, Share).
40 | DONE | Profile code B: one Share button, link not part of the QR | SocialProfileCode.swift:111-112 one Share button; link is a separate SocialLinkBar.
41 | DONE | Share via Apple's share sheet (Save to Photos / Files) | SocialProfileCode.swift:123-129 BackroomCodeImage.share -&gt; ShareKit.present(image:); Apple sheet provides save options.
42 | PHONE | QR code bigger | Design values at Core/Shared/Design.swift:526-528 and SocialProfileCode.swift. Size not judged.
43 | PHONE | Profile code buttons better | SocialProfileCode.swift buttons. Look: PHONE.
44 | PHONE | Profile code card cut off | Card layout SocialProfileCode.swift. Look: PHONE.
45 | PHONE | Profile link in Messages approved, keep | Keep as is; check on phone.
46 | PHONE | Profile link web page matches site design | website/u.html uses site styles. Look: PHONE.
47 | PHONE | Remove duplicate element on profile web page | Element not identifiable from list pin; judge on phone.
48 | PHONE | Remove element at 51%,10% on profile web page | Same; judge on phone.
49 | DONE | Profile web page shows the real site, not an empty open page | website/u.html:45-55 hero "Add me on Backroom." with Open and Get the App buttons.
50 | PHONE | Bold vs body text on one phrase looks odd | website/u.html:47 h1. Look: PHONE.
51 | PHONE | Link opens the hero page | u.html:54 href="/index.html" replaced by JS at :120-122 with backroom://u/&lt;code&gt;. Intended behaviour unclear: PHONE.
52 | PHONE | Open button bigger | u.html:54 class action-open. Size: PHONE.
53 | OBSOLETE | "Won't use Apple's share sheet" | Reversed later (item 67).
54 | DONE | Remove "Listen on Apple Music" from draft web page | No occurrence in website/, Backroom/ or docs/. (The Claude artifact draft itself is outside the repo.)
55 | DONE | Send A uses the same message bar as DMs | Views/Social/SongShareSheet.swift uses MessageBar.
56 | PHONE | Send A: keyboard pushes content, no send button, four odd buttons, checkmark cutout, drag bar | MessageBar has send closure. No presentationDragIndicator in SongShareSheet. Keyboard layout and buttons: PHONE.
57 | DONE | Send B: one tap sends, no Undo | SongShareSheet.swift:136 sends directly; no Undo in Views/Social.
58 | DONE | Show draft UI for QR codes and sharing | SongShareSheet.swift:116-118 QR Code and Other Apps tiles; SocialProfileCode.swift.
59 | DONE | Song code: half-screen or height that fits content | BackroomCodeSheetBody .fittedSheetHeights() at SocialProfileCode.swift:169, used by SongShareSheet.swift:23.
60 | PARTIAL | Song code bigger, and two-phone touch share | Bigger: size PHONE. Two-phone share NOT DONE: no NFC, Multipeer, AirDrop or NearbyInteraction code anywhere.
61 | DONE | Remove label on song code sheet | "Song link" is only accessibilityLabel (SocialProfileCode.swift:~205), not visible.
62 | PHONE | Odd bottom padding on song code sheet | Design.Social.codeSheetGap, SocialProfileCode.swift:104. Look: PHONE.
63 | PHONE | Button labels not helpful | SongShareSheet.swift:116-118 labels "QR Code", "Other Apps". Judge on phone.
64 | PHONE | Song link web page matches app design | website/s.html. Look: PHONE.
65 | NOT DONE | Song in chat: smaller and to the left of the text | SocialChatPage.swift:141-160: song card sits in a VStack above the text bubble, not beside it. Size: PHONE.
66 | PHONE | Song card corner radius clean | SocialSentSongCard corner. Look: PHONE.
67 | DONE | Use Apple's share sheet too, Backroom's own sheet first | SongShareSheet.swift Other Apps tile after Backroom sheet; SocialProfileCode ShareKit.
68 | DONE | Do not implement artist communities | No ArtistCommunity code found.
69 | DONE | Find Friends uses the regular iOS search bar | Views/Social/SocialProfile.swift:152-153 .searchable(placement: .navigationBarDrawer).
70 | PHONE | Chat list chips need more padding or corner radius | PictureCardLook chips. Look: PHONE.
71 | DONE | Social to Inbox cross-fades titles | Views/Social/SocialView.swift:34 PageTitleSwipe.library.crossfade; Views/Shared/SwipePager.swift:411.
72 | PARTIAL | Pixelated name and play count in school view | b3d7c38a fixed rank numbers and initials only (per TODO). Name and plays labels unchanged.
73 | PHONE | Add-friend icon cropped (school, Top Artists, add button) | Hand-drawn copies traced (TODO); cropping fix needs a phone check.
74 | DONE | One reply screen with the message bar | SocialReplySheet in Views/Social/SocialInbox.swift; single .socialReply route; reaction-sheet test.
75 | DONE | Social-to-Inbox arrow reuses the deluxe/regular PagerArrow | SocialView.swift:231-241 SocialInboxArrow uses PagerArrow (Views/Shared/PagerArrow.swift).
76 | PHONE | Toolbar disappears in Social and Library | Arrow fades on LibraryChromeState.hidden (SocialView.swift:236-239). Toolbar fix not located: PHONE.
77 | PHONE | Social to Inbox title nudges then snaps back | SocialView.swift:33-34 SwipePager + crossfade. Judge on phone.
78 | NOT DONE | Settings-style menus with under 5 options show in the context menu | "Messages from" is still a Picker at Views/Social/SocialSettings.swift:99.
79 | PHONE | Inbox arrow sits too low, overlaps content (repeat) | SocialView.swift:235-237 padding top Design.Page.side. Position: PHONE.
80 | NOT DONE | Report button "coming in a later build" | SocialView.swift:281 Report -&gt; socialSoonSheet; "Coming in a later build" text at SocialView.swift:330.

## 5. Toolbar, glass, icons, other
List: docs/owner-requests/check-5.txt on origin/claude/wizardly-allen-z1pay2 (131 lines; the file is not on build-dec14, so read from that branch ref). Code: origin/claude/build-dec14 at dc5c742e, read-only.

GLASS AND ICONS (lines 1-35)
PARTIAL | Connecting buttons into one glass group should change only appearance | no tap-then-tap grouping found; GlassSwitcher (ToolbarChrome.swift:269-279) is a selection bubble, not this
NOT DONE | Connect = tap one button, then a second button | no connect flow in ToolbarChrome.swift or UniversalButton.swift
PHONE | Corner radius depends on context (square some places, rounded others) | Picture.corner(_:_:) takes a fit context (Core/Shared/Picture.swift:20)
PHONE | Is the glass real Liquid Glass now | glassEffect used (SharedGlassController.swift:239; ToolbarChrome.swift:199) plus private _UIViewGlass (NativeNowPlaying.swift:379)
PHONE | Pictures (album and profile art) become real Liquid Glass | ArtworkView.swift:58-70 (.glass default fill)
PHONE | Spotify's glass edge is the reference | SharedGlassController.swift:246-250 (custom 1pt dark rim)
PHONE | Liquid Glass warps the image underneath | ArtworkView.swift:58-59 (.interactive() glass on art); no distortion guard found
PHONE | Current effect is not Liquid Glass | SharedGlassController.swift:239, ArtworkView.swift:58 use the real API
PARTIAL | Toolbar glass always present regardless of carousel state | ToolbarChrome.swift:199 glass unconditional for .clearGlass; carousel-state link not found
PARTIAL | Album glass should not change while albums move | .interactive() on card glass (ArtworkView.swift:58-59; AlbumActionRow.swift:198); no steadying fix found
PHONE | Glass effect on album art, as other apps do | ArtworkView.swift:58-70
PHONE | Wants real glass, not the current edge effect | SharedGlassController.swift:246-250 (edge rim still present)
OBSOLETE | Liquid glass on edges, consistent look | reversed by line 15 (remove glass edge effect everywhere)
PARTIAL | Loading animation should be liquid glass | LoadingRingView.swift:19-38 draws white gradient strokes, no glassEffect
NOT DONE | Remove the glass edge effect everywhere | no removal found; dark edge rim still at SharedGlassController.swift:246-250
PHONE | Universal button press: glass grow animation clipped | UniversalButton.swift:24-25 (clipShape before glassEffect); no grow code found
NOT DONE | No liquid glass on items the owner called plain (scope unclear) | glassEffect used in about 40 places (e.g. ToolbarChrome.swift:199, Toast.swift:152); no scope limit found
DONE | Keep existing SF Symbols, make them hand-drawn | HandDrawnB asset set routed via Image(icon:) at Views/Shared/HandIcons.swift:46-53
PHONE | Hand-drawn icons messier (rougher strokes) | stroke content of Assets.xcassets/HandDrawnB not verifiable from code
PHONE | Repeat: hand-drawn style, indie vibe | routing at HandIcons.swift:46-53; vibe is visual
PARTIAL | Some hand-drawn looks bad; deploy to device via GitHub Actions | .github/workflows/ipa.yml exists; no device-install step confirmed
PARTIAL | Icons that are not SF should be hidden for now | no hide logic in HandIcons.swift or HandIconSize.swift; missing assets fall back to SF (HandIcons.swift:48-51)
PARTIAL | All menu icons should be scribbled | menuIcon route at HandIcons.swift:81-97; 2 of 125 icon names lack an asset (microphone.dynamic.on.stand, xmark.circle.fill)
PHONE | Favorite (star) and thumbs-down not scribbled | star and hand.thumbsdown in HandDrawnB; routed at FavoritesView.swift:65, AlbumDetailView.swift:737
NOT DONE | Only one icon style in Settings General &gt; Icons | no Icons section; General has only Accent Color (BackendSettingsView.swift:192-200)
PHONE | Plus and shuffle not scribbled-looking | assets in HandDrawnB; routed at AlbumDetailView.swift:408,416 and AlbumActionRow.swift:14
PHONE | Some hand-drawn icons barely scribbled | HandDrawnB asset strength; no code
PHONE | Favorite also needs the scribble | star assets exist; routed at FavoritesView.swift:65
PHONE | Trash, thumbs down, pin not scribbled | in HandDrawnB; routed at LibraryPins.swift:121, AlbumActionMenu.swift:244
PARTIAL | Play, back, forward should not be scribbled | plain at transport size (NowPlayingView.swift:335,347,377 via HandIconSize.swift:3-7); still hand-drawn at PopupBar.swift:45-51, NativeNowPlaying.swift:71-78, UniversalButton.swift:87
PHONE | Big icons about 75% less scribbled | HandDrawnBig used at size &gt;= 28 (HandIcons.swift:12-14; Design.swift:479); reduction amount not set in code
PHONE | Icons micro-animate on playback (scribble regenerates) | NowPlayingView.swift:358 symbolEffect replace on play/pause; no regen limit found
NOT DONE | Design review page: deleting one concept hid all concepts, no preview | no concept or design-review screen in Swift code
PHONE | Menus must not get a row of 4 icons at top | no "row of 4" or IconRow code found
PARTIAL | Which screen the song row changes on (Pin 1 at 12%/18%) | SongRow at AlbumDetailView.swift:1437-1464 and ArtistCatalogView.swift:542; no Pin 1 positioning found
Glass and Icons counts: DONE 1, PARTIAL 7, NOT DONE 7, PHONE 19, OBSOLETE 1 (35)

OTHER (lines 36-80)
NOT A CODE REQUEST | Don't we have an arrow to open section headers | question; title is a NavigationLink (Views/Library/LibraryHome.swift:21)
NOT A CODE REQUEST | Page switching: chips better than dots | remark; dots at Core/Library/PageDotsPlacement.swift:3
NOT A CODE REQUEST | Sliding titles also work for page switching | remark; slidingTitleEdgeFade at Core/Shared/Design.swift:502
OBSOLETE | Remove text-size and device-name picker from review page | review page retired (line 27); no picker code
OBSOLETE | Comment box per option on review page | review page retired (line 27)
OBSOLETE | Delete button to remove one concept | review page retired (line 27)
OBSOLETE | Show 4 screens at a time on review page | review page retired (line 27)
PHONE | Item menu header with grid of 4 items | no "Item menu" in code; nearest is Views/Album/AlbumActionMenu.swift
NOT A CODE REQUEST | Is the Sheet A (Today) button a second press | question; no Today sheet button found
PARTIAL | Explicit songs playable as "rated Everyone" clean version | clean-copy code in Backend/Clean/CleanAudio.swift and C badge (Tests/BackroomCoreTests/SongShownTests.swift:122); no Everyone label; Debug-only and Pro-gated (TODO.md:131)
NOT A CODE REQUEST | Do not lower volume by a few dB | answer; no volume-drop code
NOT A CODE REQUEST | IBM Plex Mono numbered answer | answer; item 3 is the dot-in-zero (NOT DONE, line 21)
NOT A CODE REQUEST | Would a 30s Apple Music preview be legal | question; app already skips preview-only music videos (DownloadPlanTests.swift:15,27)
PARTIAL | SF for most of the app, IBM for accents | SF is default (Views/Onboarding/OnboardingView.swift:139); no IBM Plex font in repo; TODO.md:86 "not in the app yet"
NOT A CODE REQUEST | Give Backroom a personality; plan first | plan doc at docs/BACKROOM-PERSONALITY-PLAN.md, no code
NOT DONE | Own-upload web page: add upload date | no upload form or date in website/
PARTIAL | Own-upload web page: remove (cookies point) | no upload form in website/; u.html and s.html remain; unclear which page is meant
PARTIAL | Own-upload web page: remove (freeloaders point) | same as previous line
NOT A CODE REQUEST | Proton address is the app contact email | website mailto is support@joinbackroom.app (website/index.html:108); CLAUDE.md:206 records backr00m@proton.me
NOT A CODE REQUEST | Owner will test clean-song feature on own phone | answer; feature Debug-only (TODO.md:131)
NOT DONE | Put a dot in zeros in SF | TODO.md:86; no zero-dot feature
NOT A CODE REQUEST | IBM font only for titles (repeat) | restatement of line 26
PARTIAL | Remove "Apple Music replica" and "Apple" from comments | no "Apple Music replica" in *.swift; "Apple" still in comments (Views/Album/AlbumPresentation.swift:145, Views/NowPlaying/BackdropEngine.swift:1009)
PARTIAL | Rename everything to Backroom; list leftovers in TODO.md | app is Backroom (App/BackroomApp.swift:5); TODO.md:97-103 lists leftovers; "back door" remains in TODO.md and two docs/HANDOFF files
NOT A CODE REQUEST | App name is Backroom (answer) | matches BackroomApp.swift:5
NOT DONE | Titles in IBM, everything else in SF | no IBM Plex font files in git; TODO.md:86
NOT A CODE REQUEST | Artifact review page retired | remark; no code refers to it; TODO.md still links artifact pages (lines 119, 142, 176)
OBSOLETE | Remove Articles link from website header (cancelled) | reversed by line 29
NOT DONE | Add Articles link to website header on every page | no "Articles" text in website/
NOT DONE | Website blocked by content filter as audio/video; classify like articles | nothing in website/ sets a category; classification is external
DONE | Accent color blue, not red | Core/Shared... Views/Shared/Theme.swift:4 accent 0x285FF4
NOT A CODE REQUEST | Should buttons of different colors but same padding be connected | question
PHONE | Covers screen: owner doesn't know the first item | explainer text at Views/Settings/ArtworkManagerView.swift:66
NOT A CODE REQUEST | Excluded-for-now scope list | scope list
NOT A CODE REQUEST | Keep precise padding where Apple defaults look wrong | guidance rule
PHONE | Recover the listening-sessions experience | resume at Views/History/SessionDetailView.swift:205
DONE | Accent blue hex 285FF4 | Views/Shared/Theme.swift:4
PARTIAL | Padding follows Apple values; others banned unless edge case | raw-literal guard in scripts/tests/one-design-file.test.sh; nothing checks values equal Apple's
NOT A CODE REQUEST | Box edge fix was padding, not corner radius | remark
PARTIAL | One universal file holds font sizes, button widths, list padding, list corner radius | Core/Shared/Design.swift holds font sizes (:68), widths (:70), List.side (:12); list corner radius not found
DONE | Guard so the corner/picture rule cannot regress | Tests/BackroomCoreTests/PictureShapeTests.swift:1-30 (22.37% cap, same share at every size)
PHONE | Album art blurs when a popover opens | no popover-to-blur wiring found; blur in Views/MCUI/MCUIArtwork.swift
PARTIAL | Anything at 20% becomes 22% | element not named; 0.20 literals are opacities (Views/Album/AlbumBackdrop.swift:87)
NOT A CODE REQUEST | Squircle corners right? | question; .continuous at Views/MCUI/MCUIArtwork.swift:1019
PARTIAL | Delete buttons solid red, not transparent | solidRed style at UniversalButton.swift:38 (used :78); other delete tints use .red (ToolbarChrome.swift:25,47), not verified solid
Other 36-80 counts: DONE 3, PARTIAL 10, NOT DONE 5, PHONE 4, OBSOLETE 5, NOT A CODE REQUEST 18 (45)
OTHER (lines 81-119)
PHONE | Elements sit snug with accurate spacing everywhere | spacing tokens in Core/Shared/Design.swift:27-37; no layout check in code
OBSOLETE | Same padding around every image | reversed by file line 87 (padding scales with size); Core/Shared/Picture.swift:55-57
PARTIAL | Every new UI element takes corner, size, padding from one shared file | Design.swift:45-50 Corner enum; 34 hand RoundedRectangle(cornerRadius:) outside Debug/; scripts/one-design-file.sh has no CI caller found
DONE | Half-screen sheets grow to full only when content does not fit | Core/Shared/SheetFit.swift:56-62; wired at Views/Shared/SheetHeights.swift:20-55, used by ~25 callers
PARTIAL | Every screen follows the picture corner principles | 77 lines use .continuous; 34 hand RoundedRectangle(cornerRadius:) remain; PictureCardLook used in 12 view files
NOT A CODE REQUEST | Picks corner option C for boxes, confirmed at 100% | choice; no option C label or variant in code
NOT DONE | Picture padding should scale with picture size | Picture.swift:55-57 pads 8 * sqrt(side/44), the 0.5x scaling the owner objected to; docs/PICTURE-CARDS.md states it
NOT DONE | Double left padding on album art (chips, chat cards, rows, account, recap) | no leading-pad parameter in PictureCardLooks.swift:3-13 or Picture.swift:55-57
NOT DONE | Delete red should be the app's own red, not Apple Music red | Views/Shared/Theme.swift:7 destructive = Color.red (stock); also UIColor.systemRed at Views/Album/AlbumActionMenu.swift:245; no custom red found
PHONE | Sheets open squashed and freeze (Song Info, New Group), regression | wired at Views/Album/LocalAlbumView.swift:521-526 and Views/Library/LocalArtistCatalogView.swift:141; judge in app
PHONE | Some element is far too small (not named) | judge in app
PHONE | Use an image instead of a gradient (screen not named) | only gradient in code is sample art at Debug/CornersView.swift:170
PARTIAL | Option C must show on the screens the owner complained about | Debug/CornersView.swift:136-149 shows picture pieces; no option C label; screens not named
DONE | Box corner radius matches image corner (Apple nesting) | Core/Shared/Picture.swift:26-28 (box corner = max(own, boxCorner - inset)); Picture.swift:44-49 card(); used by PictureCardLooks.swift:12
DONE | Page dot indicator cropped to white circle, visible only inside circles | Views/Stats/StatsPageDots.swift:34 mask on the white active Circle (line 29)
PHONE | Picture corners still look bad; corner radius should cascade from the box | cascade logic Core/Shared/Picture.swift:44-49; judge in app
PARTIAL | Same scaled-card rule applies to all cards | every look goes through Picture.card (PictureCardLooks.swift:12), but padding is sqrt-scaled, not constant-factor
PARTIAL | One file listing every corner radius, font size, padding for picture items | docs/PICTURE-CARDS.md (generated by scripts/picture-cards.py); no visualizer artifact in repo
PARTIAL | Every element that sets a corner radius shown in the real UI in one view | Debug/CornersView.swift:21-151 covers several areas; not all 34 hand uses
NOT DONE | Squircle corner options shown side by side, three to compare | Debug/ has no variants, only a caption at CornersView.swift:23
NOT A CODE REQUEST | Asks whether something is cut off (IMG_0671 not inspected) | question
PHONE | Comments are cut off (screen not named) | judge in app
NOT A CODE REQUEST | Picture cards done and approved, leave as they are | remark; file at Views/Shared/PictureCardLooks.swift:1-48
NOT DONE | Location wrong because of VPN; should not pollute data | no VPN handling in Backroom/ or Packages/; Backend/History/SessionPlaceFinder.swift:52-61 names place with no VPN check
PARTIAL | Location title shows wrong place and has no location icon | icon present at Views/History/HistorySessionPlays.swift:121; wrong-place source unchanged (SessionPlaceFinder.swift:52-61)
NOT A CODE REQUEST | Owner's view: app is closed source, anyone can add content | remark
NOT A CODE REQUEST | Haiku review for "backdoor" names | no backdoor identifiers in Backroom/, Packages/, website/; quote only at docs/HANDOFF-2026-11-26-icons-onboarding.md:6
PARTIAL | Library, Social, Settings top bar and swiping must match Stats exactly | Stats uses native ToolbarItemGroup (Views/Stats/RadioView.swift:45-53); Library uses custom sliding glass (Views/Library/LibraryView.swift:172-175)
PHONE | Stats top-bar buttons show no icons | icons passed at RadioView.swift:47-53; Image(barIcon:) at ToolbarChrome.swift:115-117 not verified on device
PARTIAL | Toolbar buttons really liquid glass, not styled like glass | glass only on .sliding/.clearGlass/.blueGlass (ToolbarChrome.swift:124, 199-202); Stats default look has no glassEffect (ToolbarChrome.swift:115-117)
DONE | Padding for toolbar buttons universal (one shared value) | Views/Shared/ToolbarChrome.swift:85-88 TopBarSize used by TopBarButton (line 122) and SwipePager.swift:500-501
PHONE | Dot indicator for mini tabs sits with right padding above tab bar | StatsPageDots.swift; Core/Library/PageDotsPlacement.swift:9-11; judge in app
PHONE | Favorite button must sit above tab bar even when music bar invisible | no favorite placement found in App/ContentView.swift, Core/Shared/BottomStack.swift; judge in app
PHONE | Glass should change X and Y with height during state change | Core/Shared/BottomStack.swift:73-75 computes glass rect; animation not verifiable in code
Other 81-119 counts: DONE 7, PARTIAL 10, PHONE 11, NOT DONE 5, NOT A CODE REQUEST 5, OBSOLETE 1 (39)

TOOLBAR (lines 120-131)
PARTIAL | Swipe: toolbar glass shows with no icon; crossfade; glass moves in X and Y | SwipePager.swift:479-497 offsets clusters in X only; only .transition(.opacity) at LibraryView.swift:163
PHONE | Album scroll-back: glass already there moved up with buttons (bug) | AlbumDetailView.swift:424-460; judge on device
DONE | If Edit not visible (carousel flipped), Edit should not move to toolbar | AlbumDetailView.swift:293 dockOnEditSide gates docking (dockFace == 1)
PHONE | Big centre Edit should move with carousel and fade out | AlbumDetailView.swift:1261; AlbumRowDownloads.swift:85; AlbumActionRow.swift:251 only toggles glass; motion needs device check
DONE | Import-audio buttons fit collapsed tab bar on the left too | BottomStack.swift:81-91; Tips.swift:336-352; UniversalButton.swift:200-201
PARTIAL | Album: buttons move to toolbar; real buttons replace them without duplicate flash; glass adapts icon colour | duplicate guard AlbumDetailView.swift:348; icon colour fixed white (ToolbarChrome.swift:111, 116, 120-121), no adaptive style
PARTIAL | Gear only on top screen of 5 main tabs; filter/sort stay on own screen | Library hides gear when scrolled (HomePage.swift:48-55); Stats hides by opacity (RadioView.swift:46-53); Trackers never hides (HomeExploreView.swift:57-59); sort stays (LibraryAlbumOrdering.swift:14)
NOT DONE | Map button in toolbar opening full-screen map with floating glass | no Map/MapKit/map screen in Backroom/
DONE | Settings button should be a gear | HomePage.swift:33 "gearshape"; ToolbarChrome.swift:98-103 SettingsTopBarButton
NOT DONE | Profile button on left; move to right | CreateView.swift:411-412 account menu still .topBarLeading; trailing SocialMeButton (LibraryView.swift:179-180) is #if DEBUG
PHONE | Scroll does not adjust when toolbar gets smaller | HomeScrollFade (LibraryView.swift contentInsets) only link found; judge on device
PARTIAL | Custom toolbar with big fading title on all 5 main tabs, always | fading title on Library (LibraryTitleItem, SwipePager.swift:426) and Stats (RadioView.swift:18-23); Trackers HomeExploreView.swift:54, Create CreateView.swift:402, Queue QueueTabView.swift:28 use system title
Toolbar counts: DONE 3, PARTIAL 4, NOT DONE 2, PHONE 3 (12)

TOTALS (all 131 lines)
DONE 14 | PARTIAL 31 | NOT DONE 19 | PHONE 37 | OBSOLETE 7 | NOT A CODE REQUEST 23 | Total 131

NEXT (me): nothing on this list; code-checks are read-only and nothing was pushed or changed.
NEED (user): nothing. Note: the list file is not on build-dec14, so I read it from origin/claude/wizardly-allen-z1pay2; a bare FETCH_HEAD path did not find it.

## 7. Your bug list #1-46 (Dec 14-15) — ALL PENDING

The build hasn't changed since you reported these (build-dec14 is still at dc5c742e), so every one of them is still pending. Haiku's code notes:
- 1-2 Favorites/History animated covers: NOT DONE (they use plain covers, FavoritesView.swift:31)
- 5 Graph pinned, toggle removed: NOT DONE (RadioView.swift:47 toggle still there)
- 6 Scrobbles → Listens: NOT DONE (RadioView.swift:449)
- 7 Watermark IBM Plex Mono: NOT DONE (BackroomWatermark.swift:6 system font)
- 12 Report: NOT DONE ("Coming in a later build", SocialView.swift:281,330)
- 29 Stats numbers bigger: NOT DONE
- 30 Custom big title on all 5 tabs: NOT DONE (Queue/Trackers use the system title)
- 31 Create compact popover: NOT DONE
- 34 Create profile button right: NOT DONE
- 35 Social settings under 5 options → menu: NOT DONE (Pickers, no Forward option)
- 36 High School search: NOT DONE (sample list, SocialSettings.swift:83)
- 37 Status bar over white cover: NOT DONE (always light, MCUINowPlayingViewController.swift:415)
- 38 Album header too tall: NOT DONE
- 40 Artist About merge + "From Wikipedia" link: NOT DONE (no such string)
- 41 Raw <i> tags: NOT DONE
- 44 Source error: wording exists (PlainReason.swift:21), tap-to-Modules NOT DONE
- 45-46 Apple preview / seek stall: NOT DONE (you saw it on this build)
- 3-4, 8-11, 13-28, 32-33, 39, 42-43: NOT DONE (you saw them on this build; need the phone to confirm a fix)

## 8. Leftovers from the last readers
- Import Library sheet, Search close swipe, Inbox/album lag, account card height, Import row placement: PHONE (check on phone)
- YouTube Music + trackers on by default: PARTIAL (on in debug, Release installs none)
- Favorite star size: you said fixed
