# Hand-off 2026-12-06: bug sweep, cleanup and file splits

Branch `claude/weekly-usage-cleanup-5jsojs`, started from `create-backend` at f8bbca8a (the newest branch, Dec 1). `git log f8bbca8a..` lists every commit; each message lists its fixes in plain words.

## Before anything else

Nothing on this branch was compiled for iOS. The session ran on Linux, so every changed Swift file was only parsed (Swift 6.3) and linted (the project's SwiftLint rules and baseline), and only the gate steps that run on Linux were rerun. Steps that need SwiftUI, CoreGraphics, CryptoKit, AVFoundation, PlistBuddy, lockf or BSD sed fail here and were not counted.

On the Mac:

1. `./gate.sh`. It runs `scripts/app-typecheck.sh`, which compiles the whole app. Fix any compile error first; the commit list below says where each change came from.
2. `scripts/sign-install.sh`.
3. Walk the owner through the phone checks in TODO.md, under "Bug sweep".

## How the work was done

- **Bug sweep.** The app, the TrackerKit package, the tests, the gate scripts, the Supabase backend and the website were read in chunks of about 4,000 lines. Each chunk had three fast explorers (crashes and logic; async and state; half-done patches). A verifier traced each report and threw out the weak ones. A fixer could touch only the chunk's files. A separate reviewer then read every hunk against the definitions it uses. Fixes that needed files outside a chunk were saved and applied later in batches, with the same verify, fix and review steps.
- **Bug fixes with a test.** These carry `Closes-bug:` and a red proof in `.tdd/red/`. The rest carry `No-test:` with the reason, usually that no iOS test runner exists here.
- **File splits.** Whole declarations were moved verbatim. A script compared the code lines before and after (0 differing, apart from `extension X {` wrappers). Only the `private` markers that cross-file use needed were dropped. Each split updated the project file, the SwiftLint baseline, every gate script that names the old file, PROJECT.md and docs/ARCHITECTURE.md.
- **Compile check.** After the sweep, every Swift-changing commit was re-read against HEAD by an agent acting as the compiler. A second agent then tried to refute each finding, and only the findings it could not refute were fixed (see the last section).

## Done

- **Gate.** Three checks failed at the start:
  - the Social reaction cover was tinted;
  - the chat page did not let the music bar shrink;
  - the page-dots test was not executable.

  All three are fixed. `.gate-passed` is now written after the last check. The mcui-no-shell-writes and mcui-port-guards tests now run in the gate. About 50 gate-script bugs were fixed: checks that passed when their target file was missing, comment and string handling, and tests that used a fixed temp folder.
- **Bug fixes.** About 340 across:
  - Backend: Library, Playback, Search, Store, Albums, Artwork, AudioFiles, Create, Downloads, Last.fm, Lyrics, Models, Modules, Tracker;
  - Views: Album, Artist, Library, Lyrics, Now Playing, MCUIHost, Search, Settings, Shared, Social, Stats, Trackers, Onboarding, Vitrine, Debug;
  - App, TrackerKit, unit and UI tests;
  - the website, the legal pages and the Supabase backend.
- **Cleanup.** Removed 4,330 committed leftovers and added them to `.gitignore`:
  - DONE_* markers;
  - remote-work.diff;
  - Xcode user state;
  - stale ota copies;
  - 146 MB of generated screenshots.
- **Dead code removed:**
  - ImpressionistPalette.swift (790 lines);
  - AlbumPageClosing.swift, AlbumPinStore, GlassPane and ToolbarVideoHost;
  - the -AMR-stall watchdog, whose signal handler replaced HangStack's;
  - the empty artist-logo table;
  - EdgePickerHitTests, which tested a deleted type;
  - many unused parameters and always-false flags.
- **Album page Pin Album.** It now uses the Library pins (`PinMenuItem`). Pins whose album, playlist or artist is gone no longer fill the 8-pin limit, and reordering pins in edit mode keeps the pins that are hidden.
- **Supabase.** Five new migrations (`supabase/migrations/20261206220*`), tested on a local Postgres only. They are not live: applying them needs the owner's OK.
- **Website and legal pages.** The footer heading was fixed. The legal pages now use support@joinbackroom.app and have a Paid plans section. The terms version is unchanged; bump it at release.

## File splits

| File | Lines before → after | New files |
|---|---|---|
| PopupTransition.swift | 3625 → 1653 | GlassMorph, SharedGlassController, ArtMorphController, TransitionVisibility, ChoreographedBackdrop, TransitionFrameCapture |
| AlbumDetailView.swift | 3005 → 1751 | AlbumSongRow, AlbumDetailPieces, AlbumRowDownloads, AlbumBackdrop, AlbumLight, AlbumDrawClock, AlbumEditPieces |
| BackdropEngine.swift | 2783 → 1616 | AppleBackdropView, BackdropTimingFunction, BackdropTuning, BackdropRenderer+Analysis |
| NowPlayingView.swift | 2263 → 1540 | NowPlayingProgressBars, MarqueeText, PressStyles, AirPlayRoutePicker, AnimatedArtworkBackground, TrackDestination |
| DatabaseStore.swift | 1649 → 667 | OfflineDownloadManager |
| PlaybackCoordinator.swift | 1550 → 1389 | PlaybackCoordinator+MissingTracks, +StreamURL, +QueueNeighbours |
| LyricVideoRenderer.swift | 1266 → 751 | LyricVideoStore |
| QueueListView.swift | 1100 → 554 | UpNextList, ListFadeMask |
| NativeMorphDriver.swift | 993 → 834 | FlightVideo |
| AlbumZoomPush.swift | 990 → 505 | AlbumPageHost, AlbumPageLink, ZoomCoverHost |
| RadioView.swift | 961 → 771 | HorizontalPageSwipe, StatsPageDots |
| LyricsPane.swift | 947 → 609 | LyricsPopovers, AttachLyricsSheet |
| LibraryListsView.swift | 865 → 440 | LocalArtistCatalogView |

SearchView.swift (1442 lines) stays whole on purpose, because six gate scripts read that one file. AlbumDetailView, NowPlayingView, PlaybackCoordinator and the rest of BackdropRenderer are each one big type. Moving more of them into extension files would mean making 30-44 of their private members (mostly `@State` and stored state) internal and spreading one feature over several files, so they were left as they are.

## Left for the owner

- Where the website's Download button points before release (TODO.md, Website).
- The five Supabase migrations (above).
- The terms version bump at release.
- Not taken: removing the album page's gray Music Videos, Featured On and You Might Also Like placeholder rails. The code says they are a deliberate layout scaffold.

## Compile check

Every Swift-changing commit on the branch was re-read against HEAD by an agent acting as the Swift 6 compiler. The commits were taken in 17 groups: the fix commits, the deletions and each split. For each finding, a second agent tried to refute it.

- **Real break found: one.** Commit 3a37bbb4 made `Store.swift` use the shared `hex` helper, but four gate tests compile `Store.swift` without `Hex.swift`: apple-store-lookup, lyric-late, lyric-retry and saved-match. They would stop the gate on the Mac. Fixed in 034643e6.
- **Everything else is clean:**
  - every name, label, type and actor rule the changes use;
  - removed declarations, which have no users left;
  - imports and access in the split files;
  - `#if DEBUG` placement;
  - project file entries.

This lowers the risk but does not replace the Mac build. Run `./gate.sh` there first.

## Gate on Linux at the end

157 steps pass and 23 fail. Each failure is down to the Linux machine, not to the code:

- **Missing Apple frameworks or tools:**
  - SwiftUI, CoreGraphics, CryptoKit, AVFoundation, Combine and `os`;
  - FoundationNetworking;
  - PlistBuddy, `lockf` and `xcrun`;
  - the private-symbols export file.
- **`mcui-strict-check.sh`:** it used to pass silently when the compiler could not run. Since 1b211ac2 it reports that instead.
- **`library-jump.test.sh`:** it needs BSD `sed`.
- **`lyric-sidecar.test.sh`:** Linux Foundation ignores `.producesRelativePathURLs`, so moved files land at a different path. Apple's Foundation honours it, and `LyricSidecar.swift` is unchanged on this branch.

The Mac runs all of them.
