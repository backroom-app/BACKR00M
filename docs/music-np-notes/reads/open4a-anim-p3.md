# open4a anim-p3: Now Playing motion, Queue and Lyrics animator helpers

Source: `/home/user/ghidra-out/batches/open4a/anim-p3.c` (Ghidra decompile of Apple's iOS 27 Music.app). Six functions, in file order.

Reading notes:
- `unaff_x20` is Swift self (`NowPlayingViewController`, "NPVC" below). `_TtC5Music...::name` is a field offset. `objc_stub::sel` is an ObjC send.
- Ghidra artifacts to keep in mind: `SUB81(double, 0)` truncates a double to its low byte, so constants passed through it are not reliable. Some registers are reused for unrelated values (for example `IVar16` in `FUN_1006ab080` holds a logger copy, then `self`). `extraout_*` and `DAT_*` values are unknown.
- Anything not directly visible in the file is marked "inferred".
- The file has no spring mass, stiffness or damping values. The only curve is `Animation.easeInOut`.

---

## 0x10069fd10 FUN_10069fd10 (set animationData callback)

- **Does:** Reads `NPVC::animationData`. If it is nil, it logs "Setting animationData to nil" and does nothing else. If it is set, it appends one callback to `animationData`'s list at `+0x18`. The callback is closure `FUN_1006c38f0` with a weak box on self (the box's weak slot is initialized empty here and never set in this function). It then logs "Setting new animationData %{public}s", where `%s` is a description of the value (inferred). Each non-nil call adds one more callback; nothing is removed.
- **Fields:** `NPVC::animationData` (read). `animationData +0x18` (callback array, exclusive access, flags `0x21`). Weak box at `+0x10` of the closure context.
- **Calls:** `FUN_100005f84` (Logger accessor, category `&DAT_1014d3378`), `FUN_10077dbbc` via `_swift_once` (lazy static guard), `FUN_10077e670` (value description), `FUN_100012840` (String to C string), `FUN_100008748` and `FUN_100005f84` helpers, `FUN_10085891c` (array grow), `thunk_FUN_10004d6c4` (array element thunk), `FUN_1006c38f0` (callback body, not in file), `__os_log_impl`, `_os_log_type_enabled`, plus retain, release and alloc runtime helpers.
- **Values:** Log strings "Setting animationData to nil" and "Setting new animationData %{public}s". No animation numbers. `0x8220102` is an os_log format descriptor, not a value. Allocation sizes `0x18` and `0x20` are object layout.
- **Unsure:** What `FUN_1006c38f0` does when run (not in file; probably runs on animation progress or completion, inferred). Whether `%s` prints the whole record (inferred).

## 0x1006a1d30 FUN_1006a1d30 (motion keyframe subscription)

- **Does:** Keeps the motion-background subscription in step with `NPVC::currentMotionData`.
  - If `currentMotionData` is nil: calls `FUN_1006a28bc(1,0,0)` (refresh with motion off), clears `motionKeyframeObserver`, then clears `observedMotionData` and releases the old one.
  - If it is set and already observed (`observedMotionData` is the same object): returns early.
  - If it is set and not yet observed: stores it as `observedMotionData`, takes the Combine `@Published` projection of `MotionData._keyframeData`, and subscribes with `receive(on: DispatchQueue.main)` (options nil) and `sink` (closure `FUN_1006c5868`, weak self box). The `AnyCancellable` goes into `motionKeyframeObserver`.
  - If it is set and the published value is present (`local_70 != -1`, inferred meaning of `-1` as "no value yet"): runs `FUN_100049454` on the value. If `controlsViewController` exists, calls `FUN_1006a28bc(1,0,0)`, clears `motionKeyframeObserver` and `observedMotionData`.
- **Fields:** `NPVC::currentMotionData`, `observedMotionData`, `motionKeyframeObserver`, `controlsViewController`. `MotionData._keyframeData`.
- **Calls:** `FUN_1006a28bc`, `FUN_100049454` (value handler, not in file), `FUN_100005760` (generic metadata), `FUN_100005e48` (OS_dispatch_queue class), `FUN_100027454` (Publisher generic), `FUN_1000f5e60` (destroy), `FUN_10002d750`, `FUN_1006c5868` (sink receiveValue closure), two `swift_getKeyPath` calls, Combine `Published.projectedValue`, `receive(on:options:)`, `sink(receiveValue:)`, `DispatchQueue.main`.
- **Values:** No numeric animation values. The `(1,1)` passed to the Optional tag store is `nil` for `SchedulerOptions`. Access flag `0x21` (modify). Published sentinel `-1` (inferred).
- **Unsure:** What `FUN_100049454` does with the value. Why the "value present" branch calls `FUN_1006a28bc(1,0,0)` and then clears the subscription (inferred: a one-shot refresh). The two `SoftwareBreakpoint` lines are ownership checks, not logic.

## 0x1006a28bc FUN_1006a28bc (motion background refresh)

- **Does:** Refreshes the motion background on Now Playing's artwork view (`controls.artworkView`) from `currentMotionData`. Order of work:
  1. Returns 0 if `controlsViewController` is nil, or if predicate `FUN_100198444(FUN_1006a21f4())` is true (inferred: "can't show now").
  2. Calls the animator `FUN_1006a3314(0,0,0,1)`, with duration argument `0`. If it returns true and `param_7` bit 0 is set, returns it.
  3. If `currentMotionData` is nil: `FUN_1006a4944(1,1)`, sets `artworkView.motionData = nil`, calls `FUN_100773738` (layout or refresh), returns 0.
  4. Otherwise compares `previousMotionVideoArtwork` with the new `MotionData.videoArtwork` (optional `==`, bounds from the controls view via `FUN_10025ac18`). If they differ, it stores the new one and sets the artwork view's `freezeSquareMotion` from `artworkTransitionData`: high byte `2` and low byte `0` sets it to false; otherwise it is `(low byte == 1)`. If `needsSquareMotionUpdate` is set, it removes `squareMotionKeyframeView` and `squareMotionSnapshot` from their superviews, nils them, and calls `FUN_100770b58(0,1)`.
  5. Sets `artworkView.motionData` to `currentMotionData` and calls `FUN_100773738`.
  6. Calls `FUN_1006a4ae4(param5 & 1, param6 & 1)`.
  7. If the `mode` payload tag is 1 and the controls' `mode` byte is in range: calls `FUN_10069f494(1)`, then checks feature key `0xd`. If the feature is off, calls `FUN_1006b3ec4(1)` and returns `FUN_1006b5290(1)`. If it is on and `artworkView` exists, calls `FUN_100770b58(1,0)` and returns 0.
- **Fields:** `NPVC::controlsViewController`, `currentMotionData`, `previousMotionVideoArtwork`, `artworkTransitionData` (16-bit), `mode` (tag in the top two bits of word 3), `previousMotionVideoArtwork`. `MusicNowPlayingControlsViewController::artworkView`, `::mode`. `NowPlayingContentView::motionData`, `freezeSquareMotion`, `needsSquareMotionUpdate`, `squareMotionKeyframeView`, `squareMotionSnapshot`. `MotionData::videoArtwork`.
- **Calls:** `FUN_1006a21f4`, `FUN_100198444` (predicate), `FUN_1006a3314` (animator), `FUN_1006a4944`, `FUN_1006a4ae4`, `FUN_1006a0910`-style helpers via the animator, `FUN_10025ac18` (bounds or equality), `FUN_100112ac4` and `FUN_1000f5e60` (Optional copy and destroy), `FUN_1006c55bc` (observation registrar), `FUN_100770b58(0,1)` and `FUN_100770b58(1,0)`, `FUN_100773738`, `FUN_10069f494(1)`, `FUN_1000288a0` (feature key builder), `FeatureFlags isEnabled`, `FUN_1006b3ec4(1)`, `FUN_1006b5290(1)`, ObjC `view`, `bounds`, `removeFromSuperview`. Plus retain, release and alloc helpers.
- **Values:** Caller args `(1,0,0)` (from `FUN_1006a1d30`). Animator duration `0`. `FUN_1006a4944(1,1)`. `FUN_1006a4ae4(param5&1, param6&1)`. `FUN_10069f494(1)`. Feature key `0xd` (13, `local_89`). `artworkTransitionData` tests: `0x0200` (high byte 2, low byte 0) and low byte `1`. Mode tag `>> 0x3e == 1`. Return values 0 and `FUN_1006b5290(1)`.
- **Unsure:** The meaning of each `param_*` (Ghidra's signature is messy). What feature `0xd` is. What `FUN_100198444` tests. Whether the `freezeSquareMotion` logic is inverted (inferred from the `== 1` test). The mode-byte range test: Ghidra's signed compare `1 < (byte - 1)` returns only for byte 3 and up, so the in-range set is not clear.

## 0x1006a3314 FUN_1006a3314 (motion background animator)

- **Does:** The animated update for the motion background and morphing artwork. `param_1` is the base duration `t` in seconds. Order of work, as in the code:
  1. Returns 0 if controls exist and predicate `FUN_100198444` is true.
  2. Stores the old `shouldShowMotionBackground` (`local_10c`). Recomputes `viewSupportsMotionBackground` from `FUN_1006a0910()`. Recomputes `shouldShowMotionBackground`: 0 if `currentMotionData` is nil; otherwise `FUN_10025ac18(...)`; if that is false, 0; otherwise the `viewSupportsMotionBackground` value.
  3. Writes it to `NPVC::shouldShowMotionBackground`, then to `controls.nowPlayingShouldShowMotionBackground` and `artworkView.nowPlayingShouldShowMotionBackground`. If the controls value changed, calls `setNeedsLayout` on the controls view.
  4. If `FUN_1006a0e1c` is true: checks feature `0xd`. If the feature is off and `shouldShowMotionBackground != 1`, sets `controls.artworkView.alpha = 1.0` and the inner `artworkView.alpha = 0`. Otherwise sets `controls.artworkView.alpha = 0` and the inner `artworkView.alpha = 1.0`. These are set in code, outside any animation block (inferred: immediate).
  5. If `shouldShowMotionBackground` changed: updates `morphingMotionArtwork` (optional, fed from `currentMotionData.videoArtwork`'s URL, inferred) using Optional copies and `==`, with the `(x, x, x)` comparison.
  6. Builds the animation: `Animation.easeInOut(duration: t * 0.7)`, with `delay(t * 0.3)` when `viewSupportsMotionBackground == 0`, and `delay(0)` otherwise.
  7. Morphing container `state` (`MorphingMotionArtworkContainer.state`, fields `+0x18`, `+0x20`, `+0x28`): if `shouldShowMotionBackground == 0`, sets it to `MusicCoreUI.Corner.large` (value `(large, -1 if any, 0)` pattern, inferred). Otherwise sets it to `(extraout_d0, -1, 0)`. The write goes through the observation registrar's `withMutation`. The `(-1)` value is probably a "not set" marker (inferred).
  8. `withAnimation(animation, completionCriteria: .removed) { FUN_1006c5624 } completion: FUN_1006c5650`. Also `FUN_10069f494(0)`, `FUN_10101b2e0(traitCollection)` (unknown).
  9. If the controls view is loaded: `UIView.animate` via `FUN_1010175c0(UIView, t, 0, 0, block, completion)`, returns 1. Otherwise releases and returns 0.
- **Fields:** `NPVC::shouldShowMotionBackground`, `viewSupportsMotionBackground`, `currentMotionData`, `morphingMotionArtwork`, `morphingMotionArtworkContainer` (`.state`), `controlsViewController`. Controls: `nowPlayingShouldShowMotionBackground`, `artworkView`. `NowPlayingContentView::nowPlayingShouldShowMotionBackground`. `MorphingMotionArtworkState.__observationRegistrar`.
- **Calls:** `FUN_1006a4090`, `FUN_1006a0910`, `FUN_10025ac18`, `FUN_1006a31f0`, `FUN_1006a0e1c`, `FUN_1000288a0`, feature check, `FUN_1006c0470`, `FUN_1006c55bc`, `FUN_100112ac4`, `FUN_1000f5e60`, `FUN_1006c560c` and `FUN_1006c87cc` (observation mutations), `FUN_1006c5624` and `FUN_1006c5650` (withAnimation body and completion), `FUN_10069f494(0)`, `FUN_10101b2e0`, `FUN_1010175c0` (UIView.animate), `FUN_1006c1378`, `FUN_1006c5868`-style closures. ObjC: `setAlpha:`, `setNeedsLayout`, `traitCollection`, `view`, `isViewLoaded`. `Corner.large` getter. Plus runtime helpers.
- **Values:**
  - `0.7`: SwiftUI easeInOut duration factor.
  - `0.3`: delay factor, used only when `viewSupportsMotionBackground == 0`.
  - `0`: delay when `viewSupportsMotionBackground != 0`.
  - `1.0` (`0x3ff0000000000000`) and `0`: alpha values for the two artwork layers.
  - `t` is passed unchanged to `UIView.animate` as its duration. Delay and options given to the UIView call are `0` and `0` (inferred: delay 0, options 0 = ease-in-out default).
  - Curve: `Animation.easeInOut`. Completion criteria: `.removed`.
  - Feature key `0xd`. Return values 1 (animated) and 0 (not).
  - `0x42000000` in the block descriptors is the ObjC block ABI flags, not a value.
  - Caller in this file (`FUN_1006a28bc`) passes `t = 0`, so both SwiftUI and UIKit durations are 0 there (inferred: refresh only).
- **Unsure:** Whether the callers outside this file pass a nonzero `t` (not visible). Whether the morph-corner observation mutation animates, given it runs before `withAnimation` (inferred: it probably animates through SwiftUI's next update, not this transaction). What `FUN_1006c5624`, `FUN_1006c5650`, `FUN_10101b2e0` and `FUN_1006c0470` do. Whether `(extraout_d0, -1, 0)` is a radius (inferred). Whether `artworkView` alpha changes are inside the UIKit animation.

## 0x1006aa3f8 FUN_1006aa3f8 (scene background, lyrics teardown)

- **Does:** A scene-background handler for Now Playing (the caller `FUN_1006c806c` is not in this file; the log says "Did Enter Background", inferred to be a scene did-enter-background notification). It reads the weak self box at `param_2+0x10`. If the notification object is a `UIWindowScene` equal to `self.view.window.windowScene`:
  - logs "Did Enter Background scene state %{public}s" with the scene's `activationState` description;
  - gets the lyrics background view (`FUN_10069ca20`). If its `renderer` is set, it sets `CompositeRenderer.analyzer` to nil (audio spectrum analyzer detached);
  - invalidates `lyricsFullScreenTimer` if set, then nils it;
  - calls `FUN_10069f494(old timer, 0)`.
  - Returns 0. If the notification object is not a matching scene, it returns 0 with nothing done.
- **Fields:** weak self box at `param_2+0x10`. `NPVC::lyricsFullScreenTimer`. `MusicLyricsBackgroundView::renderer`, `CompositeRenderer.analyzer` (`MPCAudioSpectrumAnalyzer`, set to nil).
- **Calls:** `Notification.object` getter, `swift_unknownObjectWeakLoadStrong`, dynamic cast to `UIWindowScene`, ObjC `view`, `window`, `windowScene`, `activationState`, `invalidate`, `FUN_10069ca20` (lyrics background view getter), `FUN_10069f494(…, 0)`, `FUN_100049c28` (Logger lazy init, `once` guard), `os_log` helpers.
- **Values:** Log string "Did Enter Background scene state %{public}s". Analyzer set to `0` (nil). Flag `0` to `FUN_10069f494`. No animation numbers.
- **Unsure:** The caller and which notification is observed (inferred). What `FUN_10069f494`'s flag means (here 0; in the motion code it is 1 or 0). The `if` path that returns the uVar5 value after the cast failure.

## 0x1006ab080 FUN_1006ab080 (Queue presentation: reveal, reverse, reduce motion)

- **Does:** Presents or reveals the Queue (Up Next) over Now Playing. Parameters (inferred): `param_3`, `param_4` = container width and height; `param_5` bit 0 = animated; `param_6` bit 0 = persist the Int preference. Order of work:
  1. If the `mode` payload's tag (top two bits of word 3, `>> 0x3e`) is 0, returns (nothing presented).
  2. If animated and `UIAccessibilityIsReduceMotionEnabled()`: calls `UIView.transition` on `controls.view` with options `0x500000` (CrossDissolve, inferred), block closure `FUN_1006c577c` (captures self and the persist bit), completion nil. Returns 0. No duration is visible here (the first stub arg is `0x33`, unknown).
  3. Otherwise reads an Int preference (`FUN_1006aafc8(standardUserDefaults)`, low byte kept as `local_210`). Packs a layout number from `layoutType` (see Values).
  4. **Reversal branch:** if `animationData` is set and its 7-field record is valid (`+0x50` has its top two bits clear, and the three doubles are not the sentinel `0xF000000000000007` AND-mask, inferred): logs "presentQueue reversing %{public}s". Swaps the 7-field `mode` payload with `animationData`'s record, attaches a new callback (`FUN_1006c573c`) to the new record, runs the geometry animation `FUN_1006c35bc` (after `FUN_10077eab4`), persists the Int if `param_6`, returns.
  5. **Normal branch:** logs "presentQueue not reversing %{public}s". Then:
     - hides `controls.backdropView` (`setHidden: 0`);
     - creates a container view (`translatesAutoresizingMaskIntoConstraints = 0`, `clipsToBounds = 1`, `layer.allowsGroupOpacity = 0`), and the queue controller via `FUN_1002fbefc(nowPlaying)`. Sets its prefetching `cachingReference` from `self.artworkCachingReference`, `bottomContentInset = 64.0`;
     - creates the queue view controller `FUN_1002dc178`, sets its `delegate` (weak, self), `addChildViewController`, `didMoveToParentViewController`, inserts its view into the container, and adds the container above the backdrop (`FUN_10101f520`);
     - creates two `BackdropView`s: A with `gradientMaskType = 2`, B with `gradientMaskType = 1`. Sets A's `isEnabled = !P(controls, …)`;
     - pins: 4 constraints (container to frame, with leading and trailing constants), 4 for the queue view to the frame, and 12 for the two backdrops (fill). Activates them;
     - if not animated: sets `controls.contentView` to the container (weak), `FUN_1001b4204`, `layoutIfNeeded`;
     - if animated: takes the 7-field geometry from `FUN_1006b85bc` (the existing record for the controls), writes the new values (top inset, layout number, `0`, bottom inset, backdrop A, backdrop B, constraint), calls `FUN_1006c35bc` on the old values, creates a new callback `FUN_1006c5730` (weak self plus the record), stores the record as `self.animationData`, then calls `FUN_10069fd10` to attach the global callback and log "Setting new animationData".
  6. Button state: if `controls.queueButton` is not selected: sets `queueButton.selected = 1`, `lyricsButton.selected = 0`, calls `FUN_1001be738`, `FUN_1001bec88`, `FUN_1001bf054` (unknown), `FUN_1006c56b0`. If it is already selected, only calls `FUN_1006c56b0`.
  7. If `param_6` is set: writes the Int back to `NSUserDefaults` under key `DAT_1013332e0`.
- **Fields:** `NPVC::mode` (payload, 7 words, tag in word 3). `NPVC::controlsViewController`, `nowPlaying`, `animationData` (`+0x18` callbacks; `+0x38`, `+0x40`, `+0x48`, `+0x50`, `+0x58`, `+0x60`, `+0x68` for the 7 fields), `artworkCachingReference`, `layoutType` (byte). Controls: `backdropView`, `queueButton`, `lyricsButton`, `contentView`. `NowPlayingQueueViewController`: `prefetchingController` (`old_ArtworkPrefetchingController.cachingReference`), `bottomContentInset`, `delegate`. `BackdropView`: `gradientMaskType`, `isEnabled`.
- **Calls:** `FUN_1006aafc8`, `FUN_1006c3838` (retain 7 fields), `FUN_1006c35bc` (animate or release 7 fields), `FUN_1006c5678` and `FUN_1006c56b0` (state helpers), `FUN_1006b26c0`, `FUN_1001cf940`, `FUN_1001b4fe0(layout, animated)`, `FUN_1001b4204`, `FUN_1006b9ed8(layout)` (only when `layoutType` byte != 1), `FUN_1006b85bc`, `FUN_1006b19a8`, `FUN_10069a140` (constraint activation helper, with `FUN_1006c3d8c`), `FUN_100198444`, `FUN_1002a7cf0` and `FUN_100008ed8` (defaults write), `FUN_10077eab4`, `FUN_1001be738`, `FUN_1001bec88`, `FUN_1001bf054`, `FUN_100482468` and `FUN_10048284c` and `FUN_100482d88` (BackdropView). ObjC: `UIView.transition` stub `FUN_10102f500`, `UIAccessibilityIsReduceMotionEnabled`, `addChildViewController`, `didMoveToParentViewController`, `addSubview`, `constraintEqualToAnchor`, `activateConstraints`, `layoutIfNeeded`, `setNeedsLayout`, `setSelected`, `isSelected`, `standardUserDefaults`.
- **Values:**
  - Option `0x500000` = `UIViewAnimationOptionTransitionCrossDissolve` (5 shifted by 20; inferred).
  - `0x33` as the first arg to the transition stub: unknown (probably a selector index, inferred). Its duration is in a register Ghidra does not show.
  - Packed layout table `0x4020302 >> ((layoutType & 3) * 8)`. The decompile has no `0xFF` mask, so the stored values are `0x04020302` (layoutType 0), `0x00040203` (1), `0x00000402` (2), `0x00000004` (3). If the consumer reads only the low byte, they are `2, 3, 2, 4` (inferred intent).
  - Size tests: `852.0`, `600.0`, ratio `2.0`, ratio `1.25`, height `669.0`.
  - Insets when the size test passes: all zero (`NSDirectionalEdgeInsetsZero`). Otherwise top `0.0`, leading `8.0` (`0x4020000000000000`), bottom `0.0`, trailing `42.0`. The constraint constants from these go through `SUB81` in the decompile, so the exact constants are unclear.
  - `bottomContentInset = 64.0` (`0x4050000000000000`).
  - Constraint counts: 4, 4, 12 (array counts `0x4`, `0x4`, `0xc`; capacities `9`, `9`, `0x19` are allocation sizes).
  - Gradient mask types 2 (backdrop A) and 1 (backdrop B). `isEnabled` = inverse of predicate `P`.
  - Mode tag test `>> 0x3e == 0`. Reversal validity test: `>> 0x3e == 0` on `+0x50` and AND-mask `0xf000000000000007`.
  - Defaults key `DAT_1013332e0` (an Int).
  - Log strings: "presentQueue reversing %{public}s" and "presentQueue not reversing %{public}s".
- **Unsure:**
  - Pixel meaning of the thresholds `852`, `600`, `669` and the ratios. Whether `param_3` is width (inferred).
  - The layout number's meaning (2, 3, 4). Whether the leading `8` and trailing `42` are deliberate (asymmetric).
  - The Int persisted: probably a counter or a direction preference (inferred).
  - The reversal branch's direction (inferred: it reverses the last presentation).
  - Which of the `IVar16` values is self after the logger call (Ghidra reuses the register).
  - Whether `UIView.transition` (reduce motion) uses a duration (not visible).

---

## Summary

**Animations in this file.** No spring values. Only `Animation.easeInOut`, `UIView.animate`, and a CrossDissolve transition option.

1. **Motion background and morph (`FUN_1006a3314`, driven by `FUN_1006a28bc` and `FUN_1006a1d30`).**
   - What moves: the Now Playing artwork's motion background (shown or hidden as `shouldShowMotionBackground` flips), the morphing artwork container's corner state (set to `Corner.large` when motion is off, to a value with a `-1` marker when on), and the two artwork layers, which cross-fade by alpha (`controls.artworkView` 0 to 1 and its inner `artworkView` 1 to 0, or the reverse).
   - From and to: motion off to on, or on to off.
   - Timing: SwiftUI `easeInOut` with duration `0.7 * t`, delay `0.3 * t` when `viewSupportsMotionBackground` is 0, otherwise delay 0. UIKit `UIView.animate` with duration `t`, delay 0, options 0 (inferred). `t` comes from the caller. The only caller in this file passes `t = 0`, so a refresh from there is instant.
   - Alpha is set in code outside the animation block (inferred: immediate).

2. **Queue presentation (`FUN_1006ab080`).**
   - What moves: the Queue container (`NowPlayingQueueViewController`'s view) reveals over Now Playing. Backdrop A (gradient mask 2) and backdrop B (gradient mask 1) are pinned to the frame. The 7-field geometry state (top inset, layout number, bottom inset, two backdrops, a constraint) is interpolated by `FUN_1006c35bc`, with completion closures `FUN_1006c5730` (new) or `FUN_1006c573c` (reversed).
   - From and to: the old presentation geometry (the `mode` payload or `animationData`) to the new geometry computed from the container size (top inset 0 or 0, leading 8, trailing 42, bottom 0; queue bottom content inset 64).
   - Reversed case: when `animationData` holds a valid record, the function logs "presentQueue reversing" and reruns the stored geometry in reverse (inferred).
   - Reduce Motion: `UIView.transition` with CrossDissolve (`0x500000`) on `controls.view`, instead of the geometry animation.
   - Timing: the duration comes from the caller through `FUN_1001b4fe0`, `FUN_10077eab4` and `FUN_1006c35bc` (not visible here). No numeric duration is set in this file for the Queue.
   - Button state: `queueButton` selected, `lyricsButton` deselected.

3. **Lyrics.** No lyrics open or close animation is in this file. The only lyrics-related code here is:
   - `lyricsButton` is deselected when the Queue opens (`FUN_1006ab080`);
   - on scene background, the spectrum analyzer is detached and `lyricsFullScreenTimer` is invalidated (`FUN_1006aa3f8`).
   The lyrics animator is probably in another batch file (inferred).

4. **Animation record (`FUN_10069fd10`).** Not a visual animation. It appends a completion callback to `animationData` for each new presentation.

**Most important addresses:**
- `0x1006a3314`: motion animator. `0.7` and `0.3` timing factors, `UIView.animate` with `t`, corner state, alpha swap.
- `0x1006ab080`: Queue presentation. Size thresholds `852`, `600`, `669`, insets (`8.0`, `42.0`), bottom inset `64.0`, Reduce Motion CrossDissolve `0x500000`, reversal path.
- `0x1006a28bc`: motion refresh. Calls the animator with duration `0`; freeze flags for the square-motion layer.
- `0x1006a1d30`: keyframe subscription for `currentMotionData`.
- `0x10069fd10`: `animationData` callback list.
- `0x1006aa3f8`: scene background handler, lyrics timer and analyzer teardown.
