What this repo does: An iPhone/iPad app that recreates Apple Music over the user's own audio files: it scans the app's Documents folder, searches Apple's public catalog, plays local and streaming tracks, and draws the Now Playing screen, popup bar, animated artwork and backdrop effects. The assumed load is one person with a library of hundreds to a few thousand tracks; a play queue of a few thousand entries is realistic, and everything runs in one app process on the phone.

## Must fix

1. **A fresh clone cannot build** (`AppleMusicReplica.xcodeproj/project.pbxproj:L16,L152,L725`)
   - **What this is:** The app target compiles `Backend/Local/SilenceTrimmer.swift`.
   - **Problem:** That file is not in the repository — this round's file inventory lists it as untracked — while the checked-in project still names it as a build input, so a new clone fails with "Build input file cannot be found".
   - **Fix:** `git add AppleMusicReplica/Backend/Local/SilenceTrimmer.swift`. If the file is not wanted, delete its build file, file reference and group entry instead.
   - **If we skip it:** Only this working copy builds; CI and every other machine fail before compiling a line.

2. **The album footer says "0 minutes" while the tracklist loads** (`Models.swift:L53-58`, `Views/AlbumPresentation.swift:L68-80`, `Views/OnlineAlbumView.swift:L56`)
   - **What this is:** An online album paints one placeholder row per track before the tracklist arrives; each placeholder has duration 0.
   - **Problem:** `Album.footerText` counts every row, so opening an album shows "12 songs, 0 minutes" until the real tracks land.
   - **Fix:** Ignore `pending` rows in `footerText`; when no row is real yet, return an empty string so the footer is hidden until it has something true to say.
   - **If we skip it:** Every online album briefly displays a wrong duration, and a slow network makes it last.

## Should fix

3. **Every album row gets a new identity on each render** (`Models.swift:L4`, `Views/MusicViews.swift:L49-56`, `Views/AlbumDetailView.swift:L459`)
   - **What this is:** `Song.id` is a fresh `UUID()`. The album screen rebuilds its `Album` and all its songs inside `body`, and `ForEach` uses `id: \.element.id`.
   - **Problem:** The screen observes the player, so pressing play or changing track re-evaluates it, every row gets a new id, and SwiftUI tears down and rebuilds the whole list — row state and animations restart on each playback change.
   - **Fix:** Derive the id from stable data: `sourceID ?? "\(discNumber ?? 0)-\(number)-\(title)"`. Rebuilding the same album then produces the same identities.
   - **If we skip it:** The album list flickers and loses row state whenever playback changes.

4. **Dragging the volume rebuilds every popup item** (`ContentView.swift:L63-66,L138-140`, `Backend/Playback/PlaybackCoordinator.swift:L36,L747`)
   - **What this is:** `ContentView` observes the player. `volume` is `@Published`, the volume slider writes it on every drag tick, and each body evaluation copies the rest of the queue into `upNext` and builds one `PopupItem` per queue entry.
   - **Problem:** With a 2,000-track queue, one drag event copies 2,000 items and constructs 2,000 popup items plus images on the main thread, so the slider and the player stutter.
   - **Fix:** Take `volume` off the coordinator's published surface (its own small observable object), and pass the queue plus a start index instead of the copied `upNext` array.
   - **If we skip it:** Large libraries make the volume bar and track changes visibly janky.

5. **The search-tab setting is read but not observed** (`ContentView.swift:L177`, `Backend/ModSettings.swift:L68`)
   - **What this is:** `connectedSearchTab` is `@Published` on `ModSettings`, but `ContentView` reads `ModSettings.shared.connectedSearchTab` directly without observing the object.
   - **Problem:** Toggling "Hide iOS 27 merged tab bar" does not invalidate `ContentView`, so the tab bar keeps its old style until an unrelated change (tab switch, track change) re-renders it.
   - **Fix:** `@StateObject private var mod = ModSettings.shared` (or `@ObservedObject`) and read `mod.connectedSearchTab`.
   - **If we skip it:** The setting looks broken until the next redraw.

6. **The crash and stall dumps can deadlock** (`AppleMusicReplicaApp.swift:L172-190,L202-220`)
   - **What this is:** The signal handlers build Swift strings, call `Thread.callStackSymbols` and write files with Foundation.
   - **Problem:** Those calls allocate and take locks. A crash that happens while the allocator lock is held makes the handler hang, so `amr-crash.txt` and `amr-stall.txt` are never written — exactly when they are needed.
   - **Fix:** Open the file when the handler is installed and use `write(2)` with a fixed buffer inside the handler, then re-raise. Or drop the signal handlers and keep only `NSSetUncaughtExceptionHandler`.
   - **If we skip it:** The diagnostic tools fail on the crashes they exist to explain.

7. **The 790-line palette engine is dead code** (`ImpressionistPalette.swift:L26`, histogram seed at `L195`)
   - **What this is:** A full k-means/octree colour-palette port with histogram sampling, Lab conversion and determinism comments.
   - **Problem:** Nothing calls it — the only mentions outside the file are two comments. It is also not deterministic if revived: its histogram is a Swift `Dictionary`, whose order is random per process, and that order seeds the RNG, so the same cover can get different accents on different launches.
   - **Fix:** Delete the file and its project entries (‑790 lines). If it is meant to come back, sort the histogram entries by colour before seeding the RNG.
   - **If we skip it:** 790 lines are read, compiled and maintained for nothing, with a nondeterminism trap waiting.

## Nice to have

8. **`-vitrinePlay` runs the same search twice** (`AppleMusicReplicaApp.swift:L112,L125`)
   - **What this is:** The headless autoplay hook searches, waits for a song row, then searches again under a comment about warming lyrics.
   - **Problem:** The second call only repeats the catalog search; it does not fetch lyrics, so each probe sends a duplicate request and can reorder the rows being polled.
   - **Fix:** Delete the second call. If lyrics were the intent, call `LyricsService.prefetch` instead.
   - **If we skip it:** A wasted request on every recorded probe.

9. **Two declarations no code uses** (`PlaybackState.swift:L7`, `Theme.swift:L4`)
   - **What this is:** `PlaybackState` (10 lines) and `Palette.accent` are never referenced; the real state lives on `PlaybackCoordinator`.
   - **Problem:** They are compiled and named like live code, so a reader can follow the wrong object. `PlaybackState.swift` is also still in the app target.
   - **Fix:** Delete both and remove the file from the project (and from PROJECT.md's table).
   - **If we skip it:** Small, but it is exactly the stale code that misleads the next change.

10. **Two files nobody reads ship in the app** (`project.pbxproj:L674,L676`)
    - **What this is:** `Views/MusicViews2.txt` (a scratch copy of `MusicViews.swift`; the project notes say its edits are already merged) and the Vitrine `README.md` are in Copy Bundle Resources.
    - **Problem:** No code opens them at runtime, so they add bundle size and put developer notes in the shipped app.
    - **Fix:** Remove both from Resources and from their groups; delete `MusicViews2.txt`.
    - **If we skip it:** Dead weight in every install.

11. **The MusicKit entitlements file is never applied** (`AppleMusicReplica.entitlements:L5`, `project.yml:L89-90`)
    - **What this is:** The entitlements file declares `com.apple.developer.music-kit`.
    - **Problem:** No build setting points at it (`CODE_SIGN_ENTITLEMENTS` is commented out) and no source imports MusicKit, so it grants nothing and reads as a capability the app does not have.
    - **Fix:** Delete the file and the stale comment, or wire it and use MusicKit deliberately.
    - **If we skip it:** A future reader will assume MusicKit is available when it is not.

Verdict: Fix 1 first: without it a fresh clone does not build. Then 2 and 3, which touch every album screen. The rest is cleanup.

Lean: -801 Swift lines, -0 dependencies possible.

Not checked: I read all twelve files in this slice in full:
`AppleMusicReplicaApp.swift`, `ContentView.swift`, `Models.swift`, `PlaybackState.swift`,
`Theme.swift`, `BackdropBlurMask.swift`, `BackdropLUT.swift`, `ImpressionistPalette.swift`,
`project.yml`, `Info.plist`, `AppleMusicReplica.entitlements`,
`AppleMusicReplica.xcodeproj/project.pbxproj`.
I also opened the neighbours each finding names (`PlaybackCoordinator`, `ModSettings`,
`MusicViews`, `AlbumPresentation`, `AlbumDetailView`, `OnlineAlbumView`, and LNPopupUI's
customizer) to confirm the cases. I did not read or audit the other 17 slices, and I did not
build or run the app — this is a read-only report.
