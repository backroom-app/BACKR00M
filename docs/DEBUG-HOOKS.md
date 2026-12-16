# Debug hooks

Launch-time switches for hands-off testing and measurement. None of them has a
UI; all are inert unless set. Written from the code on Nov 10 2026: grep the
hook name to find the implementation.

Where they live: hooks that drive the tab, the player or the Now Playing popup
are all in `LaunchHooks.swift` (`LaunchHooks.tab` and
`LaunchHooks.runPlayerProbes`, which ContentView calls once from its launch
task; its doc comment gives the order they run in). Process-level
hooks are in `BackroomApp.swift`. A hook that only flips one screen's
own state stays in that screen. Add a new hook to the matching place and to
this file.

## How to pass them on a device

`devicectl` forwards any variable prefixed `DEVICECTL_CHILD_` into the app's
environment (prefix stripped). Use that for the `AMR_*` hooks:

    DEVICECTL_CHILD_AMR_PLAYTEST="rodeo" \
    xcrun devicectl device process launch --device <id> \
        --terminate-existing --console com.thirdparty.musicreplica

`--console` keeps the launch attached and prints the app's NSLog lines.
`com.thirdparty.musicreplica` is the Debug bundle id (see project.yml).

Launch ARGUMENTS (`-AMR-...`) go after the bundle id. `devicectl` has been
seen to swallow a leading-dash argument as one of its own options (see the note
at `bleedReferenceFill` in BackdropTuning.swift), so prefer the environment
form where one exists (that is why `AMR_AUTOALBUM` exists). Otherwise try them
after a `--` separator (not verified here), or set them in the Xcode scheme:

    xcrun devicectl device process launch --device <id> --terminate-existing \
        com.thirdparty.musicreplica -- -AMR-openplayer YES -AMR-album "rodeo"

Arguments written `-name value` are read through `UserDefaults` (the argument
domain), so `-AMR-volume 0.3` is `UserDefaults.standard.double(forKey: "AMR-volume")`.

Several hooks can be combined in one launch, for example
`AMR_STALLS=1` with `AMR_SEARCHTEST`.

## Environment hooks

All Debug builds only (`#if DEBUG` or `LaunchHooks.enabled`).

| Variable | What it does | Where |
|---|---|---|
| `AMR_PLAYTEST="<album substring>"` | Plays that library album's first 6 songs muted, 5 s apart, as if tapped. Read tap-to-audible from the `[AMR][timing]` lines. Also starts a main-thread stall watchdog (`[AMR][stall]`). Logs `[AMR-PLAYTEST]`. | LaunchHooks.swift |
| `AMR_SEARCHTEST="query\|query"` | Searches each query, logs time to results and the final top 3, times a fresh album-facts fetch, then plays the top song muted for 9 s. Logs `[AMR-SEARCHTEST]`. | LaunchHooks.swift |
| `AMR_ONBOARDING=1` (Debug) | Shows the first-launch onboarding on every launch, even after it was completed. | OnboardingView.swift (`shouldShow`) |
| `AMR_TOUR=1` (Debug) | Starts the guided tour 2 s after launch (when onboarding isn't showing). | Tour.swift (`TourController.forcedAtLaunch`) |
| `AMR_TAB=home\|radio\|library\|create` | Opens that tab at launch (hands-off screenshots). Same as `-snapshotTab`. | LaunchHooks.swift (`tab`) |
| `AMR_HOME_PAGE=library\|social` | Opens the Library tab on that page (Social exists only in Debug). `-AMR-screen` wins over it. | LaunchHooks.swift (`homePage`) |
| `AMR_STALLS=1` | Also prints `[AMR][stall] main blocked Nms at +Nms` for any gap over 120 ms (`AMR_STALLS=25`: over 25 ms). The watchdog itself always runs in Debug and saves every freeze over a second to `Documents/amr-freezes.log` (see below). | BackroomApp.swift (`LaunchProbe`) |
| `AMR_SHOW=recents` | Seeds three recent searches if there are none and focuses the search field after 1 s. | Views/SearchView.swift |
| `AMR_PERF="<artist name>"` | Times the artist page data 3 times in a row (first = network, rest = remembered) and the file-info lookup for the first 5 albums (lookup, scan, lookup again). Logs `[AMR-PERF]`. Run it on two launches: the second launch shows the saved copy. | LaunchHooks.swift |
| `AMR_AUTOALBUM="<album substring>"` | Opens that album page full screen, waits 2.5 s, writes `Documents/snapshots/auto-latest.png` (snapshot is Debug only). Same as `-AMR-autoalbum`. | LaunchHooks.swift |
| `AMR_NPCAPTURE="<album substring>"` | Plays the album's first track muted, pauses at 0:00 and opens Now Playing, ready for a screenshot. Replaces the queue. | LaunchHooks.swift |
| `AMR_FREEZEOPEN=1` | Opens Now Playing on the restored track 5 s after launch (flight freeze test). | LaunchHooks.swift |
| `AMR_HOLD_PAGER=<0...1>` | Album version pages: holds the swipe that share of the way to the next version (0.5 = mid-swipe), for a still of the zoom-out. Combine with `AMR_AUTOALBUM`. | Views/SwipePager.swift |
| `AMR_SAMPLE_DUPLICATES=1`, or a file `Documents/sample-duplicates-flag.txt` | Fills the Duplicate Finder (launch sheet, Queue › Duplicates, swipe review) with 3 sample songs saved 2 or 3 times. Keep Selected / Keep Best / swipes only remove the samples; no file is touched. Delete the flag file to go back to real duplicates. | Backend/Local/DuplicateLibrary.swift |
| `AMR_RESET_TIPS=1` | Resets TipKit so every tip shows again. | Views/Tips.swift |
| `AMR_ZOOM_OPEN=1` | A/B switch for the alternative zoom-open choreography. Also `defaults write <bundle> zoomOpen -bool YES`. | Views/NativeMorphDriver.swift |
| `AMR_BLEED_REFERENCE_FILL=1` | Draws black in place of the backdrop, to isolate the artwork bleed in a capture. | Views/NowPlaying/BackdropTuning.swift |

## Launch arguments

Release builds compile all of them out (`#if DEBUG`), so no Release build reads them.
`AMR_NP_HOST` and `AMR_NATIVE_NP` (the Now Playing host switches) are Debug-only too;
in Release the host is chosen only by the defaults keys `AMRNowPlayingHost` and
`AMRNativeNowPlaying`.

| Argument | What it does | Where |
|---|---|---|
| `-AMR-autoalbum "<substring>"` | Argument form of `AMR_AUTOALBUM`. | LaunchHooks.swift |
| `-AMR-openplayer YES` | Loads the first library track and opens Now Playing. Volume is `-AMR-volume` (default 0, muted). | LaunchHooks.swift |
| `-AMR-album "<substring>"` | With `-AMR-openplayer`: which album to pick. | LaunchHooks.swift |
| `-AMR-volume <0...1>` | With `-AMR-openplayer`: playback volume. | LaunchHooks.swift |
| `-AMR-resume YES` | With `-AMR-openplayer`: make sure playback is running. | LaunchHooks.swift |
| `-AMR-cycle` | Runs open, dismiss, open, dismiss, open on Now Playing (muted) to exercise the transition unattended. Logs `[AMR-CYCLE]`. | LaunchHooks.swift |
| `-AMR-capture` | Turns on transition frame capture (`TransitionFrameCapture`). | Views/PopupTransition.swift |
| `-AMR-slowmo` | Runs key-window animations at quarter speed. | Views/PopupTransition.swift |
| `-AMR-crash` | Installs a crash handler that writes the backtrace into the container's tmp. | BackroomApp.swift |
| `-AMR-screen <name>` (Debug) | Starts on one named screen of `NamedScreen` (Core/Support/NamedScreen.swift: terms, library-empty, social, settings, inbox): sets the start page, the Settings push and whether the terms show, hides tips, and writes `SCREEN-READY <name> top=<pt> scale=<x>` or `SCREEN-FAIL <name> <reason> <facts>` to stderr once the screen is still. Used by the Screens job (`scripts/screens/take.py`). | LaunchHooks.swift (`screen`), Debug/ScreenLaunch.swift |
| `-AMR-menu-lab` | Shows `MenuLabView` instead of the app (used by MenuLabUITests). | BackroomApp.swift |
| `-AMR-instrument YES` | Enables the backdrop's per-frame UserDefaults override channel and GPU probe. | Views/BackdropEngine.swift |
| `-AMR-nopanache YES` | With `-AMR-instrument`: skips the Panache direct path. | Views/BackdropEngine.swift |
| `-AMR-bd*` (`bdmask`, `bdnointensity`, `bdlegib`, `bdoverscan`, `bdnogradient`, `bdfx`, `bdsize N`, `bdpinch`, `bdwarp`, `bdspec [secs]`, `bddump`, `bdlayer`, `bdmem`, `bdsyms`, `bdaddrs`) | A/B switches and diagnostics for the hosted Apple backdrop. Each is documented at its read site. | Views/NativeBackdrop.swift |
| `-snapshotTab <tab>` (Debug) | Argument form of `AMR_TAB`. | LaunchHooks.swift (`tab`) |
| `-snapshotQuery "<text>"` (Debug) | Types a search query at launch. | Views/SearchView.swift |
| `-snapshotSuggestions "a,b,c"` (Debug) | Poses the suggestion rows. | Views/SearchView.swift |
| `-snapshotRows "<spec>"` (Debug) | Poses the result rows and keeps them posed. | Views/SearchView.swift |
| `-snapshotHideKinds "playlist"` (Debug) | Leaves ranked kinds out of the results. | Views/SearchView.swift |
| `-dumpRows 1` (Debug) | Prints every result row's kind, title and explicitness to stderr. | Views/SearchView.swift |

## Log channels

| Prefix | Meaning | Build |
|---|---|---|
| `[AMR][timing]` | Tap to URL, engine start, audible; search laps; album facts. All go through `amrTimingLog`. | Debug only |
| `[AMR][launch]` | Launch milestones in ms since process start (`LaunchProbe.mark`). | Debug only |
| `[AMR][stall]` | Main thread blocked over 120 ms (`AMR_STALLS`, `AMR_PLAYTEST`). | Debug only |
| `[AMR][preload]`, `[AMR][autodl]`, `[AMR][volume]`, `[AMR]` | Preload cache, auto-download, volume sync, misc. | All builds |
| `Documents/amr-freezes.log` | Every main-thread freeze over a second: when, the main thread's stack (where the code was stuck), the last touch log lines (what was going on), then how long it lasted and the screen. iOS's own hang reports (MetricKit) land beside it as `Documents/amr-hang-<time>.json` (newest 10). Settings › Debug › Share Freeze Log shares them all. | Debug only |
| `Documents/amr-tx.log` | Transition flight trace plus `COVER` lines from `amrCoverLog`. Pull it with `devicectl device copy from`. | Debug only for `COVER` lines |
