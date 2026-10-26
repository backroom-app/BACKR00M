# Worker 3 — Now Playing, Queue, Playback menus

Slice: `Views/NowPlayingView.swift`, `Views/QueueListView.swift`, `Views/PlaybackMenuContent.swift`.
Read in full. Supporting files read only to confirm behaviour: `Backend/Playback/PlaybackCoordinator.swift`,
`Backend/Playback/AudioEnvelope.swift`, `Backend/Local/PlayHistoryStore.swift`,
`Backend/ModSettings.swift`, `ContentView.swift`, `Views/MenuLabView.swift`.

What this repo does: A SwiftUI iPhone app that rebuilds the Apple Music player:
local library scanning, catalog search and streaming, synced lyrics, animated
artwork, and a popup Now Playing screen. Load assumed: one user, one phone, a
library of thousands of tracks, playing in the foreground and background.

## Must fix

1. **Lyrics from the previous song can appear under the new one** (`Views/QueueListView.swift:L1624-1637`, `:L1296-1315`)
   - **What this is:** `LyricsPane.load()` starts a network lookup for the current track, then writes the answer into `lyrics`.
   - **Problem:** The lookup is not checked against the track that is on screen when it finishes. Open a slow track, swipe to a fast/cached one: the slow answer lands last and replaces the correct lyrics. The refresh button's `Task` has the same hole.
   - **Fix:** After every `await`, `guard !Task.isCancelled else { return }`; in the refresh `Task` also compare `MusicBackend.shared.player.currentTrack?.id` to the captured track id before assigning.
   - **If we skip it:** The pane confidently shows another song's words, and tapping a line seeks to a timestamp that does not exist in this track.

2. **The pitch slider changes the playback speed when it should not** (`Views/PlaybackMenuContent.swift:L347-348`, `:L395-398`)
   - **What this is:** The menu's Pitch slider is meant to cover ±12 semitones (the same range as 0.5×–2.0× speed).
   - **Problem:** It is built with `minimumValue = -6`, `maximumValue = 6`, and `currentSemitones` clamps to ±6. Set Speed to 2.0×, reopen the menu: Pitch reads `+6 st` while the real rate is +12. Dragging pitch then sets the rate to 1.41×, silently halving playback speed.
   - **Fix:** Use `-12` and `12` in both places, matching the doc comment on the struct.
   - **If we skip it:** Speed and pitch disagree, and a small pitch drag changes how fast the song plays.

3. **Speed and Pitch rows show stale values after either one changes** (`Views/PlaybackMenuContent.swift:L435-475`)
   - **What this is:** The Speed and Pitch sliders both drive one value (`player.playbackRate`), and each has its own label.
   - **Problem:** `speedChanged` updates only the speed label; `pitchChanged`/`applyPitchSemitones` update only the pitch label and `player.playbackRate`. Drag Speed to 1.5× and the Pitch row still shows the old semitones; drag Pitch and the Speed row still shows the old rate. `refreshLabels()` exists but is not called from either handler.
   - **Fix:** Call `refreshLabels()` at the end of `speedChanged`, `speedCommit`, `pitchChanged` and `pitchCommit` (it re-reads all three values from the player).
   - **If we skip it:** The menu lies until it is closed and reopened, and the user cannot tell what speed they are about to commit.

## Should fix

4. **Deleting an up-next row can remove a different song** (`Views/QueueListView.swift:L700-716`, `Backend/Playback/PlaybackCoordinator.swift:L888-896`)
   - **What this is:** The swipe-delete finds the row's position in the local `queueRows` and calls `player.removeFromUpNext(at: i)`.
   - **Problem:** Positions are from the last render. If the current track ends between the render and the tap, `queuePosition` advances, the same `i` now points one song further down, and the wrong track leaves the queue. The count can still match, so nothing detects it.
   - **Fix:** Remove by the item's identity (e.g. `removeFromUpNext(itemID:)`) or re-resolve the row's id inside `player.queue` at tap time; skip if it moved.
   - **If we skip it:** A song the user wanted disappears from the queue, and the song they swiped stays.

5. **Reorder can commit against a queue that changed during the drag** (`Views/QueueListView.swift:L526-543`)
   - **What this is:** On release the drag sends one `moveUpNext(from:start,to:end)` using indices captured at drag start.
   - **Problem:** The only guard is `queueRows.count == playerUpNextCount`. An auto-advance replaces the first up-next entry and appends a new one at the end, keeping the count identical; the old `start`/`end` then move the wrong entries.
   - **Fix:** Snapshot the up-next item ids at drag start and, on release, apply the move only if the player's up-next still holds the same multiset; otherwise just `syncQueueRows()`.
   - **If we skip it:** A track ending mid-drag reshuffles the queue into an order nobody chose.

6. **Every tap on the progress bar issues a seek** (`Views/NowPlayingView.swift:L1200-1245`, `:L1470-1495`)
   - **What this is:** The 44pt grab area runs a zero-distance `DragGesture`; `onEnded` always calls `commit?(progress)`.
   - **Problem:** A tap with no movement still goes through `commitScrub` → `onScrub` → `PlaybackCoordinator.seek`, which cancels any crossfade, repins the clock and seeks to the nearest whole second (up to 0.5s away). Tapping the bar to grab it can cause an audible hitch.
   - **Fix:** Track whether the drag moved (e.g. `didMove` once `abs(location.x - dragStartX) > 2`); only commit when it did. Apply the same change in `WaveformScrubBarView`, which duplicates the gesture.
   - **If we skip it:** Taps on the scrubber keep interrupting playback for a seek that was not asked for.

7. **The whole audio file is decoded even when the waveform bar is off** (`Views/NowPlayingView.swift:L1323-1330`)
   - **What this is:** `PlaybackBarRow.task(id: songKey)` always calls `AudioEnvelope.load`, which reads the entire file and computes three band envelopes.
   - **Problem:** `ModSettings.waveformScrubber` defaults to false (`Backend/ModSettings.swift:L149`), and the bars are only used by `WaveformScrubBarView`. So every local track still gets a full sample-by-sample decode on a utility thread, competing with playback, for a control that is not on screen.
   - **Fix:** Return early when `!modSettings.waveformScrubber`, and include the setting in the task id so turning it on later loads the real bars.
   - **If we skip it:** Playing a long album decodes every file in the background for nothing (CPU, disk, battery).

8. **Now Playing observes the whole player without using it** (`Views/NowPlayingView.swift:L84`)
   - **What this is:** `@ObservedObject private var player` is declared, but the view never reads it (the one use shadows it with a local `let player` at `L232`).
   - **Problem:** Any `@Published` change in the coordinator — volume, queue, repeat mode, the sleep-timer countdown (5×/second) — invalidates the entire Now Playing tree: art, title, transport, backdrop. The file's own comments say the screen is deliberately insulated from the 0.2s tick.
   - **Fix:** Delete the property (one line). `ContentView` already observes the player and re-supplies every value this view uses.
   - **If we skip it:** The screen rebuilds several times a second for changes it does not display.

9. **Sleep timer publishes five times a second** (`Backend/Playback/PlaybackCoordinator.swift:L1242-1250`, outside this slice)
   - **What this is:** While a sleep timer runs, the 0.2s tick assigns `sleepTimerRemainingSeconds` every time.
   - **Problem:** `@Published` fires even for a value that changed by 0.2s, so every observer (`QueueHeaderOverlay`, `ContentView`, the menus, and Now Playing before fix 8) re-renders 5×/second for the whole timer. The code already value-guards `isPlaying` and `volume` for exactly this reason.
   - **Fix:** Publish only when the displayed minute changes (the menus show minutes): compute a whole-minute value and guard the assignment.
   - **If we skip it:** Turning on "Sleep in 30m" makes the queue screen redraw 9,000 times.

10. **The title marquee keeps running while the popup is closed** (`Views/NowPlayingView.swift:L1700-1745`)
    - **What this is:** `MarqueeText` starts an endless task that rests 4s, scrolls, snaps back, and repeats whenever the text overflows.
    - **Problem:** `ContentView` always supplies the popup content and only `isOpen` gates it; the marquee uses `resetTrigger` solely to restart. A long title keeps animating (and the task keeps sleeping/waking) with the player minimized.
    - **Fix:** In `restart()`, stop when the popup is closed (`guard resetTrigger else { isOverflowing = false; return }`); the existing `onChange(of: resetTrigger)` restarts it on open.
    - **If we skip it:** A paused, closed player still animates forever in the background.

11. **A long lyrics sheet re-renders every line five times a second** (`Views/QueueListView.swift:L1173`, `:L1224-1236`, `:L1401`)
    - **What this is:** `LyricsPane` observes `PlaybackClock`; each 0.2s tick rebuilds the whole pane, including `ForEach(Array(lyrics.lines.enumerated()))` and every line view.
    - **Problem:** Only the active line needs sub-second updates for the word fill; the other 100+ lines are static but are re-evaluated (and the enumerated array re-allocated) 5×/second while the pane is open. On a long song that is continuous main-thread work during scrolling.
    - **Fix:** Move the word-fill line into a small subview that observes the clock; the parent computes `activeIndex` and passes it, so inactive lines change only when the line changes.
    - **If we skip it:** Scrolling lyrics on a long track stutters and burns battery.

12. **The queue overlay carries an entire menu implementation nothing calls** (`Views/QueueListView.swift:L95-100`, `:L133-161`, `:L395-424`, `:L431-583`, `:L634-641`, `:L834-843`, `:L1600-1612`)
    - **What this is:** The old shuffle-pill track menu was relocated to the header 3-dot, but its machinery is still here.
    - **Problem:** `albumSheet`, `localArtistSheet`, `onlineArtistSheet`, `artistGridSheet`, `currentAlbum`, `canGoToArtistGrid`, `canDeleteCurrent`, `openArtistGridForCurrentTrack`, `openArtistForCurrentTrack`, `deleteCurrentFromLibrary`, `backToQueueButton`, `pill(icon:…)` and `LyricsPane.backButton` are referenced nowhere (checked the whole app and tests); the four `.sheet` modifiers can never present. `LyricsPane.onBack` exists only for the dead back button.
    - **Fix:** Delete them and the four unused sheets, and drop the `onBack` parameter.
    - **If we skip it:** About 250 lines of menu code have to be read and maintained, and they can drift silently from the real menu.

13. **Four unused menu/popover views remain** (`Views/PlaybackMenuContent.swift:L69-133`, `:L134-178`, `:L491-559`, `:L561-626`, `Views/NowPlayingView.swift:L1516-1599`)
    - **What this is:** Before the UIKit-slider menu, the app had SwiftUI popovers and menu sections for speed, pitch and sleep.
    - **Problem:** `SpeedPitchPopoverContent`, `StarMenuButton`, `SleepTimerPopoverContent`, `SleepTimerMenuContent` and `SpeedPitchPopoverView` are referenced nowhere. Production uses `DotMenuButton` + `SliderMenuBuilder` + `MenuSlidersView`; the only remaining use of the old style is the hidden `MenuLabView` rendering lab, which uses `SpeedPitchMenuContent` (not one of these).
    - **Fix:** Delete the five views; keep `SpeedPitchMenuContent` only while the menu lab test exists.
    - **If we skip it:** Roughly 300 lines duplicate the same controls with different ranges and labels, inviting the next fix to land in the wrong copy.

14. **Dead swap state in Now Playing** (`Views/NowPlayingView.swift:L142`, `:L149`, `:L180-190`, `:L944-1043`, `:L1095-1097`)
    - **What this is:** `swapEdge` selects a slide direction for the title crossfade, and `newSlide` positions the incoming drag card.
    - **Problem:** `swapEdge` is never assigned a value, so the asymmetric transition branch and the delayed reset never do anything. `newSlide` is written in six places and read nowhere; the incoming card uses `oldSlide` only.
    - **Fix:** Delete both properties, the `if let edge` branch, the six `newSlide` writes and the delayed `swapEdge` reset.
    - **If we skip it:** Twenty lines of drag math look live and will be preserved by future edits.

15. **`onDismiss` is unused** (`Views/NowPlayingView.swift:L28`, call site `ContentView.swift:L95`)
    - **What this is:** A closure parameter for dismissing the popup.
    - **Problem:** Nothing in `NowPlayingView` calls it; dismissal is entirely the popup's own pan. Remembering it is dead costs a call-site edit and makes the view's API look like it owns dismissal.
    - **Fix:** Remove the property and the `onDismiss:` argument.
    - **If we skip it:** Small confusion, no runtime cost.

16. **The scrubber gesture is copied twice** (`Views/NowPlayingView.swift:L1180-1245`, `:L1440-1495`)
    - **What this is:** `ProgressBarView` and `WaveformScrubBarView` share the same 44pt catcher, delta drag, first-touch deferral and commit path, written out twice.
    - **Problem:** Fix 6 has to be made in two places, and a future change (e.g. a tap-vs-drag rule) will drift between the two bars, which are visually identical by design.
    - **Fix:** One `DragGesture`-building helper (or a shared `modifier`) used by both; each keeps only its own drawing.
    - **If we skip it:** The plain and waveform bars behave differently over time.

Verdict: fix the stale-lyrics race and the pitch range first; the queue index races and the full-file decode come next.

Lean: -~600 lines, -0 dependencies possible.

Not checked: no build, tests or device run (read-only audit, no terminal). Read only the three slice files plus the supporting files named above; the rest of the app, and every performance number, is unmeasured.
