# Worker 2 — popup transition, native morph, own sheet

What this repo does: It is an iOS 26 SwiftUI clone of Apple Music. The part in
this slice carries the mini player bar into the fullscreen Now Playing screen:
one shared liquid-glass surface grows or shrinks, the album art flies between
the bar thumbnail and the big art slot, and the music bar's contents ride the
same motion. A display-link driver computes progress every frame; a newer path
hands the artwork and glass to the system animator instead.

Assumed load: one person, one app instance in the foreground, on an iPhone or
iPad at 60–120 Hz, opening and closing the player a few times a minute. There is
no server, no shared state, and no multi-user load. "Slow" here means dropped
frames and battery use, not throughput.

## Must fix

1. **Rotating the device leaves the transition stuck mid-flight**
   (`Views/PopupTransition.swift:L1232-1242`, `L1413-1415`, `L1937-1941`)
   - **What this is:** The driver learns two screen positions once: where the
     sheet sits when closed and when open. Progress is computed from the gap
     between them.
   - **Problem:** Those two numbers are only re-learned while the sheet is
     closed. Open the player in portrait, rotate to landscape (the app declares
     landscape support), then dismiss: the closed position is still the portrait
     one (~705) while the real dock is ~250. Progress stops at about 0.65, so the
     "landed" test never fires. The art overlay, the glass state and the
     transition flag stay live, the bar thumbnail stays hidden, and later
     gestures are ignored. The cached capsule rect used by the glass is stale
     for the same reason.
   - **Fix:** Track the content view's window size in `tick()`. On a change,
     reset `calibrated`, `openMinY`, `closedMinY` and `restCapsule`, end any open
     flight cleanly (retire art and glass, restore the bar chrome), then learn
     the closed endpoint again at closed rest. If that is too much for this
     pass, close the player before allowing rotation.
   - **If we skip it:** Rotating while the player is open leaves the art
     overlay and the transition state stuck, with the bar's capsule and
     thumbnail still hidden, until the app is restarted.

2. **The tap-close glass "dip" is removed before it can play**
   (`Views/NativeMorphDriver.swift:L336-356`, `Views/PopupTransition.swift:L1452-1455`)
   - **What this is:** On a tap-close the glass is supposed to overshoot the
     capsule, then spring back (the owner's "boomerang"). `finish(completed:)`
     starts a two-spring tail on the live glass view.
   - **Problem:** `finish` clears `glassOwned` before the tail starts. On the
     next frame the tick sees `artInFlight == false` and `glassActiveThisFlight
     == false`, so it calls `SharedGlassController.end()`, which removes the
     container the tail is animating. The tail runs on a view that is no longer
     on screen, so the dip is never visible.
   - **Fix:** Keep ownership until the tail finishes: set `glassOwned = false`
     in the tail's completion instead of at the top of `finish`, or expose a
     `glassFinishing` flag that makes the tick skip `end()` while a dip is
     running.
   - **If we skip it:** Tap-close always lands flat, which is the exact "stiff"
     behaviour the tail was written to remove.

3. **Landscape uses portrait screen sizes for art and backdrop geometry**
   (`Views/PopupTransition.swift:L518-527`, `L3337-3338`,
   `Views/NativeMorphDriver.swift:L182-183`)
   - **What this is:** `UIScreen.main.bounds` reports the screen in its natural
     (portrait) orientation. The app supports landscape and iPad.
   - **Problem:** In landscape the window is 844×390 but `UIScreen` still says
     390×844. The `npArtFrame` setter rejects any art frame whose right edge
     passes 390, so a landscape art slot in the right half of the screen is
     refused and the open morph keeps the stale portrait endpoint.
     `ChoreographedBackdrop` is sized `UIScreen` + 80, so it stays ~470pt wide
     on an 844pt screen and leaves the sides uncovered. The bar-thumb sanity
     checks use the wrong height for the same reason.
   - **Fix:** Use the popup's own window bounds (`liveContentView?.window?.bounds`)
     for all of these checks and for the backdrop frame.
   - **If we skip it:** Landscape shows an undersized blur and the art flies to
     the wrong place; the app looks broken in a supported orientation.

## Should fix

4. **Debug tracing writes files on the main thread on every flight**
   (`Views/PopupTransition.swift:L1384,L1396` and `L1123-1210`,
   `L916,L1489`, `L3463`, `ContentView.swift:L363-380`)
   - **What this is:** The driver contains an on-device tracing harness: a
     furniture dump of the bar/window view tree, a per-flight frame log, and
     backstops that save the log when the player closes.
   - **Problem:** Most of it is not gated in release. `dumpFlightFurniture` runs
     at every flight begin and end and builds strings plus writes
     `amr-furniture.log`. `TransitionFrameCapture.begin` is explicitly armed for
     every dismissal (`guard enabled || !opening`), records a line per tick and
     writes `flight-frames.log` into Documents when the sheet lands. This is
     main-thread disk I/O and string building during the animation it is
     measuring, and it ships in every build.
   - **Fix:** Put the whole harness behind `#if DEBUG` or a single launch flag,
     and make the dismiss path stop self-recording when the flag is absent.
   - **If we skip it:** Every transition does avoidable main-thread work and
     leaves debugging logs in the user's Documents folder.

5. **The display link never pauses, and probes the bar every tick at rest**
   (`Views/PopupTransition.swift:L1029-1042`, `L1223`, `L1476`)
   - **What this is:** `attach()` creates a CADisplayLink at up to 120 Hz and
     adds it to the main run loop. At closed rest `tick()` also calls
     `captureRestCapsule()`, which asks the bar for its glass frame.
   - **Problem:** The link is never invalidated or paused. Once the popup
     content view is attached (when a track is loaded), the driver runs for as
     long as the app is in the foreground, even when nothing moves, and at
     closed rest it performs an Objective-C geometry query every 8 ms. On a
     music app that is battery spent on a still image.
   - **Fix:** Pause the link when `!transitioning && !artInFlight && isAtRest`,
     and resume it on the early-announce and interactive-drag notifications
     (both already observed). Capture the rest capsule at most once a second.
   - **If we skip it:** The app keeps a 120 Hz wake-up and a view query running
     whenever music is loaded.

6. **The horizontal "kick" can never apply, so the width never dips**
   (`Views/PopupTransition.swift:L2359-2371`)
   - **What this is:** The dismissal is supposed to narrow the box by ~4pt per
     side near the bar, then spring back (the "plastic bag" read).
   - **Problem:** `kick` is added to `inset` and then `inset = min(inset,
     capsuleInset)` clamps it away: at that point `inset` is already at or above
     the capsule inset, so the extra points are always removed. The comment
     beside the clamp says "only the kick can push past it", but the clamp is
     exactly what stops it. The width stays at the capsule width instead of
     dipping and snapping back.
   - **Fix:** Clamp to `capsuleInset + 4` (the kick's maximum), or apply the kick
     after the clamp. One line changes.
   - **If we skip it:** A spec'd part of the bounce is silently dead, and the
     code and its comment disagree about what it does.

7. **Every overlay is placed in the first scene's window**
   (`Views/NativeMorphDriver.swift:L202-203`, `Views/PopupTransition.swift:L2051-2053`,
   `L3081-3084`)
   - **What this is:** The art overlay, the detached shadow and the glass
     container are added to `UIApplication.shared.connectedScenes.first?.keyWindow`.
   - **Problem:** The app supports iPad multitasking and external displays
     (`UIRequiresFullScreen NO`). When the player is in a second window, the art
     overlay and shadow appear in the first window; the glass container is
     reparented into the right strip but is sized from the first window's
     `screenRect`, so the active window morphs with no art and a mis-sized
     surface.
   - **Fix:** Use the window that owns the popup
     (`PopupTransitionProgress.shared.liveContentView?.window`), falling back to
     the first scene only if that is nil.
   - **If we skip it:** Opening the player in a secondary iPad window shows the
     art and glass in the other window's coordinates.

8. **Four "own sheet" files are compiled but never used** (`Views/OwnSheet/*.swift`,
   348 lines; `ContentView.swift:L281` says "MiniBar/SheetContainer are out")
   - **What this is:** `SheetContainer`, `SheetState`, `MiniBarView` and
     `GlassLayout` are a second, self-contained mini-player sheet implementation.
   - **Problem:** Nothing references them outside the folder and
     `project.pbxproj`. They duplicate the glass envelopes with a different
     progress model, so they will drift from the shipped values; `MiniBarView`
     also nests its play and next buttons inside the outer tap button, which
     SwiftUI does not route separately. The target still compiles all four.
   - **Fix:** Delete the four files and their `project.pbxproj` entries. The live
     popup path does not import them.
   - **If we skip it:** ~350 lines keep being read, compiled and mistaken for the
     current implementation.

9. **`GlassPane` is an invisible view that still re-renders every tick**
   (`Views/PopupTransition.swift:L3216-3270`, `Views/NowPlayingView.swift:L841`)
   - **What this is:** `GlassPane` used to draw the SwiftUI glass. It now returns
     `Color.clear` with padding and opacity, but it still observes
     `PopupTransitionProgress`.
   - **Problem:** Because it observes the shared object, SwiftUI re-evaluates its
     body on every progress publish (about 120 times a second during a flight),
     while it draws nothing. Its `morphShaped`/`morphRadius` helpers exist only
     to feed that empty view; `morphRadius` is not used at all.
   - **Fix:** Delete the `GlassPane()` call and the struct.
   - **If we skip it:** Every frame of every transition invalidates a view that
     cannot show anything.

10. **The tuned transition geometry has no tests**
    (no test file covers `GlassMorph`, `GlassLayout` or `PopupTransitionProgress`)
    - **What this is:** Dozens of hand-tuned curves (`shaped`, `landing`,
      `settleX`, `stretch`, `boxMix`, `widthKick`) decide how a flight looks.
    - **Problem:** No test fails when one of them changes. A test that pins the
      endpoints and monotonicity would have caught finding 6 immediately.
    - **Fix:** Add a small pure test file: p=1 gives full width/height and the
      fullscreen radius; p=0 gives the capsule; the open bottom never moves up;
      `widthKick` is positive inside its tail window; `boxMix` is 0 at the start
      and 1 at the end. No UI needed.
    - **If we skip it:** Every future retune is checked only by looking at the
      phone, and regressions like the clipped kick survive.

## Nice to have

11. **Dead throw machinery from earlier rounds**
    (`Views/PopupTransition.swift:L186,L240,L471-474,L1971-1980,L2645-2705`)
    - **What this is:** The code for making the bar ride the glass throw is
      still present but its only call is commented out; `dismissThrow` is 0, so
      `overreach()` always returns 0; `widthCollapseDoneScreenH` is mentioned
      only in a comment; `morphImage` and `lastBarArtFrame` are written and never
      read.
    - **Problem:** It is ~70 lines plus long comments that describe behaviour the
      code no longer performs, which makes the real path harder to follow.
    - **Fix:** Delete `applyBarThrow`, `liftBar`, `barLiftedZPosition`,
      `barAppliedThrow`, `barThrow`, `overreach`, `dismissThrow`,
      `widthCollapseDoneScreenH`, `morphImage` and `lastBarArtFrame`, and the
      `topRide` local that ends in `_ = topRide`.
    - **If we skip it:** Readers keep looking for a bar throw that never runs.

12. **`debugLogging` is never set to true, so its trace branches are dead**
    (`Views/PopupTransition.swift:L573`; 27 call sites in this slice)
    - **What this is:** Most of the detailed tracing is gated on
      `PopupTransitionProgress.shared.debugLogging`, declared `false` with no
      assignment anywhere in the target.
    - **Problem:** Those branches can never run in any build, while the ungated
      ones (finding 4) do. The result is both dead code and noise that ships.
    - **Fix:** Either set the flag from an existing launch argument (for example
      `-AMR-capture`) or delete the gated traces and keep one switch for the
      whole harness.
    - **If we skip it:** 3,600 lines keep looking like they have a working debug
      mode that does not exist.

13. **Unused capture helpers and a dead OS-version branch**
    (`Views/PopupTransition.swift:L3589-3602`, `L2033-2036`)
    - **What this is:** `snapshotImage`, `drawHierarchyImage`, `write` and
      `renderer` remain from the pixel-capture attempt, and
      `SharedGlassController.begin` still checks `#available(iOS 26.0, *)` even
      though the deployment target is iOS 26.
    - **Problem:** Neither can run: the pixel path is no longer called, and the
      OS check is always true.
    - **Fix:** Delete the four helpers and the availability branch.
    - **If we skip it:** Small, but they are exactly the kind of leftovers that
      make a 3,600-line file feel longer than it is.

Verdict: fix 1–3 first; they are the ones that make the animation visibly wrong
or stuck. The rest is tuning debt and debug scaffolding, not user-facing breakage.

Lean: -600 lines, -0 dependencies possible by deleting the dead own-sheet,
throw, debug and no-op view code.

Not checked: no build, tests or device run (read-only audit, no terminal). I did
not read the LNPopupController Objective-C seam or its patches, `NowPlayingView`
beyond the `GlassPane` call site, or `ContentView` beyond the transition
backstops. Landscape and multi-window behaviour are reasoned from the code, not
observed on a device.
