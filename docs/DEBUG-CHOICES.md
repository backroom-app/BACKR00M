# Debug choices waiting on the owner

Every Debug-only picker, toggle or launch switch that shows the owner more than one way of doing something, and what to delete once the owner picks. `python3 scripts/debug-choices.py` (gate, `scripts/tests/debug-choices.test.sh`) fails when a file under `Backroom/Debug/` has a `Picker(` or `Toggle(`, a file elsewhere has one inside `#if DEBUG`, or any file makes a `LaunchSwitch(`, and its file name is not on this page. Add a new picker here in the same commit that adds it.

## Picks (one of several looks or behaviors)

### Picture edge: `EdgeGlassPick.swift`

Settings › Debug › Picture edge swaps the rim over every picture for one of five Liquid Glass rims (owner, Dec 16; CLAUDE.md's picture row says "temporary until the owner picks"). Release always draws `GlassRim`'s stock rim (1, "Clear glass, ring up to 2 pt").

Once the owner picks:
- If 1 (today): delete `Backroom/Debug/EdgeGlassPick.swift`, the `EdgeGlassSections()` line in `Backroom/Views/Settings/BackendSettingsView.swift`, and the `#if DEBUG EdgeGlassPickRim(...) #else ... #endif` in `GlassRim` (`Backroom/Views/Shared/ArtworkView.swift`), keeping the `#else` body.
- If 2-5: move that rim's drawing from `EdgeGlassPickRim` into `GlassRim` as its only body, then the same deletes. Update `scripts/tests/one-picture.test.sh` if it pins the rim's shape, and `Design.Shared.pictureGlassRim` if the width changes (3 is 3 pt).
- Both: drop "temporary until the owner picks (Dec 16): Debug builds let Settings › Debug › Picture edge ..." from the picture row of CLAUDE.md. The saved key `amr.debug.pictureEdge` in settings.json can stay (nothing reads it).

### Whole Note loading ring: `NoteRingSections.swift`

Settings › Debug › Loading ring shows the ring that morphs into a whole note, and its switch (Whole Note Loading Ring, key `AMRWholeNoteLoadingRing`) turns every loading ring into it, in Debug only (TODO, "Whole note loading ring", Dec 16).

- If the owner keeps the plain ring: delete `Backroom/Debug/NoteRingSections.swift`, the `NoteRingSections()` line in BackendSettingsView.swift, `WholeNoteRingView` and its shapes and the `showsNote` switch in `Backroom/Views/Shared/LoadingRingView.swift`, `Backroom/Core/Shared/NoteMorph.swift`, `Tests/BackroomCoreTests/NoteMorphTests.swift` and the three `NoteMorph` rows of `scripts/mutations.tsv` (the commit carries a `Test-edit:` naming NoteMorphTests.swift and mutations.tsv).
- If the owner takes the whole note: make `LoadingRingView` draw `WholeNoteRingView` always (drop `showsNote` and the `@FileStorage`), delete NoteRingSections.swift and its line, and update the loading ring row of CLAUDE.md ("a clear glass ring that spins flat like a pinwheel ...") and `scripts/tests/loading-ring.test.sh` to the note.

### Now Playing host: `NowPlayingHost.swift`

Debug builds pick the Now Playing screen at launch with `AMR_NP_HOST` (`lnPopup`, the default and the only one in Release; `native`; `mcui`, Apple's MediaCoreUI port, only in builds with `MCUI_LIVE`), or the older `AMR_NATIVE_NP=1` for `native`; the pick is kept in UserDefaults (`AMRNowPlayingHost`, `AMRNativeNowPlaying`). TODO (Now Playing): the owner to decide whether the MediaCoreUI port goes on.

- If the owner keeps LNPopup only: make `NowPlayingHost.current` return `.lnPopup` (or delete `NowPlayingHost` and `LaunchSwitch` and their `NowPlayingHost.current == ...` branches in `Backroom/App/ContentView.swift` and `Backroom/Views/Library/LibraryJump.swift`), delete `Backroom/Views/MCUI/` (62 files), `Backroom/Views/MCUIHost/`, `Backroom/Views/NowPlaying/NativeNowPlaying.swift` and `NativeMorphDriver.swift`, the `AMR_NATIVE_OPEN` / `AMR_NATIVE_CLOSE` / `AMR_FLIGHTREC` hooks in `Backroom/Debug/LaunchHooks.swift`, and the `MCUI_LIVE MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL` conditions in project.yml. Then the MCUI exemptions in CLAUDE.md, `.swiftlint.yml` and the guard scripts (grep `MCUI`) can go.
- If the owner wants the port: no delete; it needs its own plan (TODO: none in the repo).

## Debug-only features (waiting on a go, not a pick)

These are whole features kept in Debug until the owner says they ship. Nothing to delete when they ship: remove the `#if DEBUG` around them.

- `SocialSettings.swift`, `SocialProfile.swift`: Social and Inbox (Settings › Social, profiles with ghost mode) are Debug only (TODO, Social; "the privacy policy does not mention Social or plays yet").
- `BackendSettingsView.swift`: Settings › General's Play Clean Versions and Clean Explicit Songs Ahead (Clean songs is Debug only while the owner tests it, and Pro's server side must be live first; TODO, Clean songs), and the Settings › Debug and Corners pages themselves.

## Debug tools (not picks)

- `ScreenPictureSections.swift`: Keep Screen Pictures and Share Screen Pictures (CLAUDE.md: Debug builds keep a picture of each screen). A tool for reading the phone, not a look the owner picks; stays.

Launch-argument and environment hooks read only in Debug (`AMR_TOUR`, `AMR_ZOOM_OPEN`, `AMR_WHEELSPIN`, `AMR_HOLD_PAGER` and the rest in `Backroom/Debug/LaunchHooks.swift`) are test hooks for driving the app, not owner picks; `scripts/amr-env-debug-only.sh` keeps them out of Release.
