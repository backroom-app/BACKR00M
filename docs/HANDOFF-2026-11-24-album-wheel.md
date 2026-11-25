# Handoff: album button wheel (Nov 24 2026, night)

Read this first in the next chat about the album page buttons.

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
- Glass in the wheel is not interactive (interactive glass swelled on press and pulled away from the white).
- Swipe = half rotation (next cart). Hard flick (over 2200 pt/s) = exactly one full rotation. Touching mid-spin catches it.
- Soft haptic from Stats (`PageSwipeHaptic`, shared with Stats and swipe pages) when a swipe takes, and when a cart swings to the front during a spin.
- Spin is driven by `FrameDriver` (display link), not SwiftUI animation, so it can be caught.

## Gate rules added
- Page swipes (files using `PageSwipeDrag()`) may not make their own haptic; use `PageSwipeHaptic` (`scripts/page-swipe-one-path.sh` + `scripts/tests/page-swipe-guard.test.sh`).

## State at handoff
- Last commit: "a swipe turns half a rotation, a hard flick turns exactly one full rotation". NOT on the phone yet: the phone build failed on another chat's unfinished library change (`AutoLibraryDownloader.swift:50`, Sendable key path, ab-e4's work). Install with `./scripts/sign-install.sh` once the app builds; phone currently has build 22:39.
- Debug helper: launch with env `AMR_WHEELSPIN=-60` to freeze the wheel mid-spin for a screenshot (`pymobiledevice3 developer dvt screenshot`). Relaunch without it afterwards, and don't relaunch while the owner is using the phone.

## Owner preferences learned
- No wobble/bounce, no ratchet clicks beyond the front-cart tick.
- Maybe later: free drag that follows the finger the whole way round.
