# Handoff: album button wheel (Nov 24 2026, night)

Hand-off for the next chat about the album page buttons.

## What it is
The album page's button row is a wheel of glass carts (local albums only, when they have the third button).
- Cart 1: Shuffle / Play / Download-check (as before).
- Cart 2: Artwork / Edit / Merge. Artwork opens the album tag editor with the photo picker already open; Edit opens the tag editor; Merge opens the merge sheet.
- Code: `ActionWheel`, `WheelSlot`, `TiltedCapsule` at the bottom of `AppleMusicReplica/Views/AlbumActionRow.swift`; wired in `AlbumDetailView.pillsRow` via `AlbumEditCart`; `LocalAlbumView` passes the actions.
- Online albums and anything without a third button keep the old plain row.

## How it behaves (owner approved each of these)
- Still: identical to the old row (48 circles, 160 pill, 14.33 gaps, centered, same height). Back carts hidden.
- Carts ride a flat circle seen in perspective (farther = smaller and pulled toward the middle).
- Each cart turns with the wheel in real 3D; the tilt is flattened into one 2D outline (`TiltedCapsule`) used by the glass AND the white fill, and the icon/text use the same projection and are clipped to it. System glass cannot be 3D-rotated, so never put `rotation3DEffect` or `scaleEffect` on the glass itself.
- Backs show while spinning (mirrored icon/text), carts fade out toward the back.
- Glass in the wheel is interactive (press and drag to fiddle like system liquid glass); the main cart's glass is tinted white so the white swells with it (owner, Nov 24 night).
- Swipe = half rotation (200pt drag) landing with the original spring (response 0.55, damping 0.8, run by FrameDriver so it can be caught). Flick = first fidget version: extra half turns for every 700 pt/s over 400, up to 6 total, cubic ease-out. Owner rejected faster defaults and the capped one-rotation version.
- Haptics: only the firm tick (`PageSwipeHaptic.tick`): 1 per half turn on normal swipes, 5 per half turn on fast spins. The soft swipe/landing tap was removed from the wheel (owner felt it as a second tap); don't re-add it. Flick needs 850 pt/s per extra half turn over 400.
- Spin is driven by `FrameDriver` (display link), not SwiftUI animation, so it can be caught.

## Gate rules added
- Page swipes (files using `PageSwipeDrag()`) may not make their own haptic; use `PageSwipeHaptic` (`scripts/page-swipe-one-path.sh` + `scripts/tests/page-swipe-guard.test.sh`).

## State at handoff
- Done (owner, Nov 24 night). Latest build has everything above.
- Debug helper: launch with env `AMR_WHEELSPIN=-60` to freeze the wheel mid-spin for a screenshot (`pymobiledevice3 developer dvt screenshot`). Relaunch without it afterwards, and don't relaunch while the owner is using the phone.

## Owner preferences learned
- No wobble/bounce, no ratchet clicks beyond the front-cart tick.
- Maybe later: free drag that follows the finger the whole way round.
