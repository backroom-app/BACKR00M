# Debug choices waiting on the owner

Every Debug-only picker, toggle or launch switch that shows the owner more than one way of doing something, and what to delete once the owner picks. `python3 scripts/debug-choices.py` (gate, `scripts/tests/debug-choices.test.sh`) fails when a file under `Backroom/Debug/` has a `Picker(` or `Toggle(`, a file elsewhere has one inside `#if DEBUG`, or any file makes a `LaunchSwitch(`, and its file name is not on this page. Add a new picker here in the same commit that adds it.

## Picks (one of several looks or behaviors)

### Whole Note loading ring: `NoteRingSections.swift`

Settings › Debug › Loading ring shows the ring that morphs into a whole note, and its switch (Whole Note Loading Ring, key `AMRWholeNoteLoadingRing`) turns every loading ring into it, in Debug only (TODO, "Whole note loading ring", Dec 16).

- If the owner keeps the plain ring: delete `Backroom/Debug/NoteRingSections.swift`, the `NoteRingSections()` line in BackendSettingsView.swift, `WholeNoteRingView` and its shapes and the `showsNote` switch in `Backroom/Views/Shared/LoadingRingView.swift`, `Backroom/Core/Shared/NoteMorph.swift`, `Tests/BackroomCoreTests/NoteMorphTests.swift` and the three `NoteMorph` rows of `scripts/mutations.tsv` (the commit carries a `Test-edit:` naming NoteMorphTests.swift and mutations.tsv).
- If the owner takes the whole note: make `LoadingRingView` draw `WholeNoteRingView` always (drop `showsNote` and the `@FileStorage`), delete NoteRingSections.swift and its line, and update the loading ring row of CLAUDE.md ("a clear glass ring that spins flat like a pinwheel ...") and `scripts/tests/loading-ring.test.sh` to the note.

### Now Playing host: `NowPlayingHost.swift`

Debug builds pick the Now Playing screen at launch with `AMR_NP_HOST` (`lnPopup`, the default and the only one in Release; `native`; `mcui`, Apple's MediaCoreUI port, only in builds with `MCUI_LIVE`; `musicnp`, the Music.app port in `Backroom/Views/MusicNP/`), or the older `AMR_NATIVE_NP=1` for `native`; the pick is kept in settings.json (`AMRNowPlayingHost`, `AMRNativeNowPlaying`), and Settings › Debug › Now Playing switches between `lnPopup` and `musicnp` for the next launch (`Backroom/Debug/NowPlayingHostSections.swift`). TODO (Now Playing): the owner to decide whether the MediaCoreUI port goes on.

- If the owner keeps LNPopup only: make `NowPlayingHost.current` return `.lnPopup` (or delete `NowPlayingHost` and `LaunchSwitch` and their `NowPlayingHost.current == ...` branches in `Backroom/App/ContentView.swift` and `Backroom/Views/Library/LibraryJump.swift`), delete `Backroom/Views/MCUI/` (62 files), `Backroom/Views/MCUIHost/`, `Backroom/Views/NowPlaying/NativeNowPlaying.swift` and `NativeMorphDriver.swift`, the `AMR_NATIVE_OPEN` / `AMR_NATIVE_CLOSE` / `AMR_FLIGHTREC` hooks in `Backroom/Debug/LaunchHooks.swift`, and the `MCUI_LIVE MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL` conditions in project.yml. Then the MCUI exemptions in CLAUDE.md, `.swiftlint.yml` and the guard scripts (grep `MCUI`) can go.
- If the owner wants the port: no delete; it needs its own plan (TODO: none in the repo).

## Debug-only features (waiting on a go, not a pick)

These are whole features kept in Debug until the owner says they ship. Nothing to delete when they ship: remove the `#if DEBUG` around them.

- `SocialSettings.swift`, `SocialProfile.swift`: Social and Inbox (Settings › Social, profiles with ghost mode) are Debug only (TODO, Social; "the privacy policy does not mention Social or plays yet").
- `BackendSettingsView.swift`: Settings › General's Play Clean Versions and Clean Explicit Songs Ahead (Clean songs is Debug only while the owner tests it, and Pro's server side must be live first; TODO, Clean songs), and the Settings › Debug and Corners pages themselves.

## Debug tools (not picks)

- `ScreenPictureSections.swift`: Keep Screen Pictures and Share Screen Pictures (CLAUDE.md: Debug builds keep a picture of each screen). A tool for reading the phone, not a look the owner picks; stays.

Launch-argument and environment hooks read only in Debug (`AMR_TOUR`, `AMR_ZOOM_OPEN`, `AMR_WHEELSPIN`, `AMR_HOLD_PAGER` and the rest in `Backroom/Debug/LaunchHooks.swift`) are test hooks for driving the app, not owner picks; `scripts/amr-env-debug-only.sh` keeps them out of Release.
