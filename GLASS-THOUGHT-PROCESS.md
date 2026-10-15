# Glass morph: thought process (round 46)

How the liquid-glass music-bar settle was reasoned through on 2026-10-14.
Code: `AppleMusicReplica/Views/PopupTransition.swift`,
`AppleMusicReplica/Views/NativeMorphDriver.swift`.

## What you reported

1. Slow interactive dismiss: the glass bottom edge rises too high too early,
   then gets taller. The choreography itself looks right, but it reads
   disconnected from the music bar's final position — "as if the music bar
   was higher up".
2. Tap-close collapse looks stiff ("set animation"). Apple Music's version
   dips too far down past the bar and springs back, with the top edge pinned
   at its resting position — the boomerang.
3. Priority: the glass bar first.

## What the code already was

45 rounds of tuning, converging on: pinned top edge, bottom overshoot via
`stretch` only. The relevant history:

- Round 32 built the boomerang as a **whole-box translation**
  (`overreach = dismissThrow · sin(πx)`).
- Round 39/40 killed it: the owner twice rejected the whole-box dive
  ("should hit the final position and then increase in height further down,
  then reverse"). `dismissThrow` is **0** to this day; only `stretch`
  (bottom-edge extension, peak ~38pt) survived.
- So on **drag releases** (tick path) the design already is: top pinned at
  the capsule, bottom dips past the bar, springs back. That's the animation
  you called right.
- But two things undermined it:
  - `barThrow` (= 0.25 · stretch) displaced the **bar UI itself** up to
    ~10pt downward mid-settle. The glass landed at rest while the bar sat
    below rest → the glass read as parked "higher up" than the bar.
  - **Tap-closes never went through any of this.** Taps are native-owned
    glass (`NativeMorphDriver`: taps → native, drag releases → tick), and
    the native `animateGlass()` just sets `view.frame = capsule` inside the
    framework animator — linear interpolation, zero overshoot by
    construction. That's the stiff collapse.

## Diagnosis per observation

**Disconnect on slow drags.** Two contributors, both small:
- The bar displacement above (glass at rest, bar 10pt low).
- The landing window started at p = 0.20 — with the sheet still ~100pt
  above the dock — so on a slow drag you watch the glass park at the
  capsule while the sheet is visibly still up. "Too high too early" is the
  window starting early, not the target being wrong: the capsule measurement
  (`currentCapsuleFrame`, guarded + fallback) checked out, so it was left
  alone. Per-tick re-measuring was considered and rejected (jitter risk for
  no proven gain).

**Stiff tap-close.** Structural, not a tuning constant: the native path had
no overshoot term at all. The tick path couldn't just take over (taps don't
produce progress ticks the same way, and routing them back would undo the
native spike's whole point — zero SwiftUI rebuilds).

## What changed and why it's safe

1. **`barThrow` → 0** (`GlassMorph.barThrow`). Pins the bar at rest through
   the settle. Endpoints are provably unchanged — the old envelope was zero
   at both ends anyway — so only mid-flight displacement disappears. All
   three call sites (`applyBarThrow`, cutoff path) go through the one
   function.
2. **Tail window 0.20 → 0.14** (`dismissOvershootTail`). Every tail consumer
   (`settleX`, `stretch`, `overreach`, `boxMix`, width latch/kick) derives
   from this one constant — verified, no literal `0.2`s — so the whole
   choreography shifts later coherently instead of one curve drifting from
   the rest. Trace data says the settle still spans ~4–5 samples (enough to
   read the dip); the old comment's "~100pt above the dock" still holds at
   0.14. `dismissThrow` stays 0 — the rejected whole-box dive stays dead.
3. **Native tap-close boomerang tail** (`NativeMorphDriver.finish`):
   framework animator lands on the capsule as before (synced with the
   sheet — untouched), then a two-spring tail plays on the live view: dip
   32pt past the bar (top edge pinned — origin.y never moves), spring back,
   then the usual `end()` handoff. Gated on close-only via a direction flag
   (opens keep the plain landing; defaults to open so a stray finish can
   never dip). Cancellation-safe: `resetNow` stops the tail animator (it
   lands on its end value, which the new flight interpolates from — no
   frame jump) and the token check skips a stale `end()`.

## Deliberately not touched

- Capsule measurement / fallbacks (no evidence of staleness found).
- Stretch amplitude (96) and the tick choreography curves.
- Tap-open (no dip wanted going up).
- `StreamAssetLoader` lengths, scrobble queue, `DatabaseStore` memo (checked
  during the backend pass; already correct).

## Tuning knobs (all in the two files)

| Knob | Now | Effect |
|---|---|---|
| Native dip depth | 32pt | How far past the bar the tap-close dips |
| Native down / back springs | 0.22s @ 0.65 / 0.34s @ 0.55 | Down speed vs return wobble |
| `dismissOvershootTail` | 0.14 | When the whole settle starts (lower = later) |
| `dismissOvershoot` | 96 | Tick-path dip amplitude (~0.4× reads on screen) |
| `barThrow` | 0 | Bar displacement during settle (was 0.25 · stretch) |

## Still needs your eyes (on device)

- Whether the tap-close dip reads as one motion with the sheet's arrival
  or as a separate second hop (tune the two spring durations).
- Whether the pinned bar + later tail fully removes the "higher up" read
  on very slow drags, or the landing wants to start later still.
- Dip depth parity between tap-close (32) and drag-release (~38): whether
  they feel like the same animation.
