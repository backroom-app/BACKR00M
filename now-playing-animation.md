# Now Playing Open/Dismiss Animation — Spec v2 (LOCKED via owner quiz)

Owner-reviewed and quiz-locked choreography for the popup bar → full player
transition. This document is the implementation contract. Every choice below
was answered explicitly by the owner (Q1–Q38). All interpretation points were
ACCEPTED by the owner; none remain open.

## Elements

| Element | Meaning |
|---|---|
| **Bar** | The mini bar: liquid-glass capsule with art thumb + song/artist + 2 playback buttons, docked at the bottom over the tab bar |
| **Glass** | The liquid-glass surface — during the transition it IS the expanding fullscreen popover |
| **Background blur** | A SEPARATE square layer behind the NP UI; NOT masked by the glass, but timed to appear connected to it |
| **NP UI** | Everything in the full player EXCEPT the album art — permanently connected to the background blur ("the ui always goes up and down with the background blur since they are connected") |
| **Album art** | ONE continuous element that physically travels bar ⇄ fullscreen |

## Z-stacks (owner-locked)

- **Opening:** liquid glass → background blur → NP UI. Album art is its own
  separate element ABOVE both glass and blur, always at 100% opacity, never
  clipped by anything.
- **Dismissing:** liquid glass → background blur → music-bar UI. Album art is
  the music-bar's art portion, beneath the song/artist name.

## OPEN (one shared progress p: 0 → 1)

Tap and swipe-up run EXACTLY the same animation and timing (no velocity
adjustment). A tap plays the whole thing as one animation; a swipe tracks the
finger over the same progress range.

**Glass:**
- Expands from the docked bar capsule into the fullscreen rounded popover,
  perfectly synced with the square background blur (both line up at the top
  edge).
- Stays at 100% opacity for the ENTIRE transition, then switches to 0% exactly
  when fullscreen is reached. No fade — a switch. (On dismiss this is
  reversed: glass jumps to 100% the moment the drag starts; it sits BELOW the
  blur, so the switch is imperceptible.)

**Background blur:**
- Slides up from the bottom connected to the glass, at exactly the same
  speed/progress as the glass and the NP UI (Q11: A).
- It is NOT masked inside the glass, but APPEARS to be, because it fades in
  shortly before the glass is halfway to the top.
- Opacity: one continuous easing curve across the whole transition — owner's
  estimate: 0→25% over the first half, 25→100% over the second half (Q36/37:
  the estimates are not hard breakpoints; one big easing).
- Shape: ALWAYS square/rectangular while visibly transitioning. When it
  reaches fullscreen coverage its corners become rounded with no visible
  corner animation (Q34: A).
- End state: the blur STAYS. It is the fullscreen Now Playing background.

**Album art:**
- Moves and scales as a SINGLE continuous element from its exact bar
  position/size to its exact fullscreen position/size (Q1: A).
- Path: curved — like dismissing an iOS app to its Home Screen icon —
  "100% curved on dismissal and opening like the golden ratio" (Q27: B).
- Scale: continuous through the entire trajectory (Q28: A). Corner radius
  adjusts linearly with the transition, no crossfade (Q29).
- Opacity: 100% for the entire transition (Q30: A). Never clipped by glass or
  blur (Q24: A). Arrives at its final position exactly when the background
  blur becomes fullscreen (Q25).

**Bar contents:**
- Song/artist + the 2 playback buttons disappear ALMOST IMMEDIATELY when
  opening starts (Q5/Q32) — art is the exception and keeps traveling.
- The bar container itself continues moving upward with the glass/blur after
  its contents are gone (Q33: A).

**NP UI:**
- Everything except the art slides upward from below, synchronized with the
  blur — one connected layer with it.

**End state (Q12):** only the liquid glass and the music bar disappear. The
background blur remains as the fullscreen background. NP UI remains. Album art
settled.

## DISMISS (reverse spatial transition, with owner-specified timings)

- The moment the drag starts, the liquid glass is at 100% opacity (Q19) —
  below the blur, so this is effectively invisible.
- Background blur + NP UI slide DOWN together at exactly the same speed
  (Q13/Q14: A). Blur fades 100→75% over the first half, 75→0% over the second
  half — one continuous easing — reaching 0 exactly when dismissal finishes
  (Q18: A).
- At ¼ of the dismissal, the music-bar UI appears IMMEDIATELY with no fade
  (Q15) — WITHOUT the liquid-glass part of the bar — above the blur (z: glass
  → blur → bar UI). It then moves down with the background blur, hanging from
  the blur's top edge (Q16: B).
- Album art continuously scales down and moves along the curved trajectory
  into its exact bar position, no fade, ending UNDERNEATH the song/artist name
  (Q17: A).
- The glass shrinks from the fullscreen popover back into the docked capsule,
  below the blur, so the blur dominates what the user sees during dismissal
  ("the liquid glass isn't very visible when dismissing since the background
  blur takes a while to fade out").

## Invariants

1. Tap ≡ swipe — same animation, same timing.
2. Album art only ever moves/scales — 100% opacity, never clipped, both
   directions.
3. Background blur is square during every visible transition moment; corners
   round only at fullscreen coverage, invisibly.
4. Glass is 100% during motion and switches 0/1 exactly at the fullscreen
   boundary — never a gradual fade.
5. NP UI and background blur are one connected moving layer in both
   directions.
6. The bar never teleports: on open its container rides the transition (with
   content vanishing immediately); on dismiss its UI appears at ¼ riding the
   blur's top edge.

## Baseline violations (owner device report, current build)

1. Tap-open uses a different animation than swipe-up.
2. No art morph at all.
3. Bar text/buttons do not vanish on open.
4. Blur/glass shapes don't line up (blur timing + shape wrong on open).
5. Glass doesn't switch off at fullscreen.
6. NP elements don't ride with the blur.
7. Bar teleports (0 opacity + reposition) on open.
